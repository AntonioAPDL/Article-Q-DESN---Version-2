# Native RNNC fitting sees only the context and the 500 likelihood rows.
app_tt500_rnnc_fit_view <- function(fixture, window) {
  tr <- match(window$fit, fixture$detailed_split$full_time_index)
  stopifnot(length(tr) == 500L, !anyNA(tr),
    identical(fixture$detailed_split$full_time_index[tr], window$fit))
  list(y_context = fixture$y[window$washout], y_fit = fixture$y[window$fit],
    meta = fixture$detailed_split[tr, , drop = FALSE],
    truth = fixture$true_q[tr, , drop = FALSE])
}

app_tt500_rnnc_final_fits <- function(out, view, spec, ct, binding, cpus) {
  stopifnot(length(view$y_context) == 500L, length(view$y_fit) == 500L,
    all(is.finite(c(view$y_context, view$y_fit))), nrow(spec) == 1L,
    ct$members %% ct$shards == 0L)
  groups <- split(seq_len(ct$members), rep(seq_len(ct$shards), each = ct$members %/% ct$shards))
  fit <- function(i) {
    path <- file.path(out, "fit", sprintf("shard_%02d", i))
    ids <- groups[[i]]
    pin <- list(run = binding, member_ids = ids)
    if (!dir.exists(path)) app_tt500_publish(path, function(tmp) {
      started <- proc.time()[[3L]]
      fits <- lapply(ids, function(j) app_rnnc_v2_fit_member(view$y_context, view$y_fit, spec,
        ct$lambda_draws, ct$warmup, binding$seed + 1009L * j))
      for (j in seq_along(fits)) {
        f <- fits[[j]]
        stopifnot(identical(f$training$y, view$y_fit),
          identical(f$provenance$marginal_rows, 1:500),
          f$provenance$context_rows_excluded_from_margin == 500L,
          nrow(f$readout$beta_draws) == ct$lambda_draws,
          length(f$readout$lambda_draws) == ct$lambda_draws,
          all(is.finite(f$readout$beta_draws)), all(is.finite(f$readout$lambda_draws)),
          all(f$readout$lambda_draws > 0))
      }
      saveRDS(pin, file.path(tmp, "binding.rds"))
      saveRDS(fits, file.path(tmp, "fits.rds"))
      d <- do.call(rbind, lapply(seq_along(fits), function(j)
        cbind(member_id = ids[[j]], summarize_copula_chain(fits[[j]]$readout))))
      app_write_csv(d, file.path(tmp, "lambda_diagnostics.csv"))
      app_write_csv(data.frame(seconds = proc.time()[[3L]] - started,
        peak_rss_kib = app_joint_sw_vm_hwm_kib(), protected_rows = 0L),
        file.path(tmp, "timing.csv"))
    })
    manifest <- app_tt500_packet(path, c("binding.rds", "fits.rds",
      "lambda_diagnostics.csv", "timing.csv"))
    stopifnot(identical(readRDS(file.path(path, "binding.rds")), pin))
    message(binding$scenario, " RNNC final fit shard ", i, "/", length(groups), " verified")
    list(manifest = manifest, fits = readRDS(file.path(path, "fits.rds")))
  }
  values <- app_tt500_dispatch_map(seq_along(groups), fit, cpus)
  list(fits = unlist(lapply(values, `[[`, "fits"), recursive = FALSE, use.names = FALSE),
    manifests = vapply(values, `[[`, character(1L), "manifest"))
}

app_tt500_rnnc_uq_cache <- function(fits, observed, ct) {
  # All members use the same y, bandwidth and pinned KDE construction.
  ref <- fits[[1L]]
  stopifnot(ct$action_quantile_type == 1L,
    all(vapply(fits, function(f) identical(f$training$y, ref$training$y) &&
      identical(f$margin, ref$margin, ignore.environment = TRUE), logical(1L))))
  lapply(seq_along(fits), function(m) {
    f <- fits[[m]]
    state <- f$state
    origins <- lapply(seq_len(ct$origins), function(o) {
      saved <- state
      state <<- app_rnnc_advance_state(f, state, observed[o, ])
      saved
    })
    list(origins = origins, fit_norm = rowSums(f$training$features^2),
      fit_innovations = app_rnnc_uq_antithetic(ct$fit_rows, ct$inner_paths_per_member,
        ct$innovation_seed + m * 1009L),
      forecast_innovations = lapply(seq_len(ct$origins), function(o)
        t(app_rnnc_uq_antithetic(ct$horizon, ct$inner_paths_per_member,
          ct$innovation_seed + o * 100003L + m * 1009L))))
  })
}

app_tt500_rnnc_latent_paths <- function(f, state, noise, lambda, beta) {
  paths <- nrow(noise)
  horizon <- ncol(noise)
  r <- f$reservoir
  W <- t(r$W)
  U <- t(r$U)
  h <- matrix(state$h, paths, length(state$h), byrow = TRUE)
  history <- matrix(state$z_history, paths, length(state$z_history), byrow = TRUE)
  z <- matrix(NA_real_, paths, horizon)
  for (j in seq_len(horizon)) {
    input <- cbind(1, history[, r$lags, drop = FALSE])
    h <- (1 - r$leak) * h + r$leak * tanh(h %*% W + input %*% U)
    features <- cbind(h, h * h)
    scale <- 1 / sqrt(1 + lambda * rowSums(features * features))
    location <- if (is.matrix(beta)) rowSums(features * beta) else drop(features %*% beta)
    z[, j] <- scale * (location + noise[, j])
    history <- cbind(z[, j], history[, -ncol(history), drop = FALSE])
  }
  z
}

app_tt500_rnnc_inverse_action <- function(z, fits, tau) {
  q <- app_rnnc_uq_quantiles(z, tau, 1L)
  matrix(margin_from_z(fits[[1L]]$margin, as.vector(q)), nrow(q), ncol(q))
}

app_tt500_rnnc_uq_action <- function(fits, cache, index, ct) {
  inner <- ct$inner_paths_per_member
  pool <- ct$members * inner
  fit <- matrix(NA_real_, ct$fit_rows, pool)
  forecast <- matrix(NA_real_, ct$evaluation_rows, pool)
  for (m in seq_along(fits)) {
    f <- fits[[m]]
    c <- cache[[m]]
    lambda <- f$readout$lambda_draws[[index[[m]]]]
    beta <- f$readout$beta_draws[index[[m]], ]
    at <- seq.int((m - 1L) * inner + 1L, m * inner)
    a <- 1 / sqrt(1 + lambda * c$fit_norm)
    mu <- a * drop(f$training$features %*% beta)
    fit[, at] <- sweep(sweep(c$fit_innovations, 1L, a, `*`), 1L, mu, `+`)
    for (o in seq_len(ct$origins)) {
      rows <- (o - 1L) * ct$horizon + seq_len(ct$horizon)
      forecast[rows, at] <- t(app_tt500_rnnc_latent_paths(f, c$origins[[o]],
        c$forecast_innovations[[o]], lambda, beta))
    }
  }
  # A monotone map commutes with a type-1 empirical quantile.
  list(fit = app_tt500_rnnc_inverse_action(fit, fits, ct$tau),
    forecast = app_tt500_rnnc_inverse_action(forecast, fits, ct$tau))
}

app_tt500_rnnc_point_actions <- function(fits, cache, observed, ct, seed, paths) {
  plugin <- integrated <- matrix(NA_real_, ct$evaluation_rows, length(ct$tau))
  q <- function(x) app_tt500_rnnc_inverse_action(x, fits, ct$tau)
  for (o in seq_len(ct$origins)) {
    streams <- lapply(seq_along(fits), function(m) {
      f <- fits[[m]]
      state <- cache[[m]]$origins[[o]]
      stream <- seed + o * 100003L + m * 1009L
      set.seed(stream)
      z <- app_tt500_rnnc_latent_paths(f, state,
        matrix(stats::rnorm(paths * ct$horizon), paths, ct$horizon),
        mean(f$readout$lambda_draws), colMeans(f$readout$beta_draws))
      set.seed(stream + 50000000L)
      fit <- f$readout
      index <- sample.int(length(fit$lambda_draws), paths, replace = TRUE)
      lambda <- fit$lambda_draws[index]
      mu <- fit$conditional_beta_means[index, , drop = FALSE]
      var <- 1 / outer(1 / lambda, fit$eig$values, "+")
      beta <- mu + (matrix(stats::rnorm(length(mu)), nrow(mu), ncol(mu)) *
        sqrt(var)) %*% t(fit$eig$vectors)
      b <- app_tt500_rnnc_latent_paths(f, state,
        matrix(stats::rnorm(paths * ct$horizon), paths, ct$horizon), lambda, beta)
      list(plugin = z, integrated = b)
    })
    rows <- (o - 1L) * ct$horizon + seq_len(ct$horizon)
    plugin[rows, ] <- q(t(do.call(rbind, lapply(streams, `[[`, "plugin"))))
    integrated[rows, ] <- q(t(do.call(rbind, lapply(streams, `[[`, "integrated"))))
    if (o == 1L) {
      ref <- app_rnnc_ensemble_recursive(fits, observed[1L, , drop = FALSE],
        ct$horizon, paths, ct$tau, seed)
      stopifnot(app_joint_review_equal(ref$plugin_type1, plugin[rows, ], 1e-12),
        app_joint_review_equal(ref$integrated_type1, integrated[rows, ], 1e-12))
    }
  }
  zfit <- lapply(seq_along(fits), function(m) {
    f <- fits[[m]]
    F <- f$training$features
    set.seed(seed - 30000000L + m * 2017L)
    a <- 1 / sqrt(1 + mean(f$readout$lambda_draws) * cache[[m]]$fit_norm)
    b <- a * drop(F %*% colMeans(f$readout$beta_draws))
    z <- matrix(stats::rnorm(paths * nrow(F)), nrow(F), paths, byrow = TRUE)
    sweep(sweep(z, 1L, a, `*`), 1L, b, `+`)
  })
  fitted <- q(do.call(cbind, zfit))
  list(plugin_type1 = plugin, integrated_type1 = integrated, fit = fitted)
}

app_tt500_rnnc_score_files <- function() c("binding.rds", "actions.rds", "coverage.rds",
  "summary.csv", "skill.csv", "check_intervals.csv", "acrps_intervals.csv",
  "probability_hits.csv", "forecast_score_draws.csv", "fit_score_draws.csv")

app_tt500_rnnc_final_score <- function(out, view, final, oracle, ct, binding, cpus) {
  p <- ct$uq
  map <- oracle$forecast_map
  observed <- matrix(oracle$observed_y, nrow = p$origins, byrow = TRUE)
  fits <- final$fits
  stopifnot(length(fits) == ct$members, nrow(map) == p$evaluation_rows,
    p$posterior_draws %% ct$uq_shards == 0L,
    identical(as.numeric(oracle$tau), p$tau),
    app_joint_review_equal(oracle$weights, p$weights, 1e-13))
  set.seed(binding$seed + 77000000L)
  index <- vapply(fits, function(f) sample.int(nrow(f$readout$beta_draws),
    p$posterior_draws, replace = TRUE), integer(p$posterior_draws))
  groups <- split(seq_len(p$posterior_draws),
    rep(seq_len(ct$uq_shards), each = p$posterior_draws %/% ct$uq_shards))
  closeout <- file.path(out, "closeout")
  cache <- if (!dir.exists(closeout)) app_tt500_rnnc_uq_cache(fits, observed, p)
  uq <- function(i) {
    path <- file.path(out, "uq", sprintf("shard_%02d", i))
    ids <- groups[[i]]
    pin <- list(run = binding, fit_manifests = final$manifests, draw_ids = ids,
      index = index[ids, , drop = FALSE])
    if (dir.exists(closeout)) stopifnot(dir.exists(path))
    if (!dir.exists(path)) app_tt500_publish(path, function(tmp) {
      started <- proc.time()[[3L]]
      fit <- array(NA_real_, c(p$fit_rows, length(p$tau), length(ids)))
      forecast <- array(NA_real_, c(nrow(map), length(p$tau), length(ids)))
      for (j in seq_along(ids)) {
        take <- index[ids[[j]], ]
        x <- app_tt500_rnnc_uq_action(fits, cache, take, p)
        fit[, , j] <- x$fit
        forecast[, , j] <- x$forecast
        if (i == 1L && j == 1L) {
          stopifnot(app_joint_review_equal(app_rnnc_uq_fit_action(fits, take, p), x$fit, 1e-12),
            app_joint_review_equal(app_rnnc_uq_forecast_action(fits, take, observed, p),
              x$forecast, 1e-12))
        }
      }
      stopifnot(all(is.finite(fit)), all(is.finite(forecast)))
      saveRDS(list(fit = fit, forecast = forecast), file.path(tmp, "actions.rds"))
      saveRDS(pin, file.path(tmp, "binding.rds"))
      app_write_csv(data.frame(seconds = proc.time()[[3L]] - started,
        peak_rss_kib = app_joint_sw_vm_hwm_kib()), file.path(tmp, "timing.csv"))
    })
    manifest <- app_tt500_packet(path, c("actions.rds", "binding.rds", "timing.csv"))
    stopifnot(identical(readRDS(file.path(path, "binding.rds")), pin))
    message(binding$scenario, " RNNC quantile-UQ shard ", i, "/", length(groups), " verified")
    list(manifest = manifest, actions = readRDS(file.path(path, "actions.rds")))
  }
  # Measure and seal a real first shard before admitting parallel replay.
  first <- uq(1L)
  measured <- app_joint_review_read(file.path(out, "uq", "shard_01", "timing.csv"))
  stopifnot(nrow(measured) == 1L, is.finite(measured$seconds), measured$seconds > 0,
    is.finite(measured$peak_rss_kib), measured$peak_rss_kib > 0,
    measured$peak_rss_kib * max(1L, length(cpus)) < 12 * 1024^2)
  remaining <- setdiff(seq_along(groups), 1L)
  shards <- c(list(first), app_tt500_dispatch_map(remaining, uq, cpus))
  pin <- list(run = binding, fit = final$manifests,
    uq = vapply(shards, `[[`, character(1L), "manifest"))
  dest <- closeout
  if (!dir.exists(dest)) app_tt500_publish(dest, function(tmp) {
    assemble <- function(name, n) {
      flat <- unlist(lapply(shards, function(x) x$actions[[name]]), use.names = FALSE)
      stopifnot(length(flat) == n * length(p$tau) * p$posterior_draws)
      array(flat, c(n, length(p$tau), p$posterior_draws))
    }
    fit <- assemble("fit", p$fit_rows)
    fore <- assemble("forecast", nrow(map))
    fs <- app_rnnc_uq_fit_score_draws(fit, view$y_fit, view$truth, p$tau, p$weights)
    ps <- app_rnnc_uq_score_draws(fore, oracle, p$tau, p$weights)
    score_seed <- binding$seed + 60000000L
    action <- app_tt500_rnnc_point_actions(fits, cache, observed, p, score_seed,
      ct$paths_per_member)
    point <- app_joint_review_score(oracle, action$plugin_type1, p$tau, p$weights)
    integrated <- app_joint_review_score(oracle, action$integrated_type1, p$tau, p$weights)
    stopifnot(all(is.finite(c(point$acrps, integrated$acrps))),
      point$crossings == 0L, integrated$crossings == 0L,
      all(fs$raw_crossing_pairs == 0L), all(ps$raw_crossing_pairs == 0L))
    reference <- matrix(rep(stats::quantile(view$y_fit, p$tau, type = 8), each = nrow(map)),
      nrow(map))
    floor <- app_joint_review_score(oracle, oracle$true_q, p$tau, p$weights)
    skill <- app_joint_review_skill(point, app_joint_review_score(oracle, reference,
      p$tau, p$weights), floor, map$horizon, p$tau, p$weights)
    skill$baseline <- "common_last_500_type8"
    fit_q <- action$fit
    labels <- data.frame(scenario_id = binding$scenario, model_id = "rnnc",
      inference_method = "rnnc_posterior_action", model_class = "multi_quantile")
    ct_coverage <- app_joint_fc_read_contract("application/config/joint_qdesn_functional_coverage_v1.csv")
    coverage <- app_joint_fc_evaluate_cell(fit, fore, view$truth, oracle$true_q,
      p$tau, p$weights, view$meta, map, labels, ct_coverage)
    check <- do.call(rbind, lapply(seq_along(p$tau), function(j) {
      tab <- list(fit_realized = attr(fs, "realized_check")[, j],
        forecast_realized = attr(ps, "realized_check")[, j],
        forecast_expected = attr(ps, "expected_check")[, j])
      do.call(rbind, lapply(names(tab), function(k)
        cbind(tau = p$tau[[j]], scope = k, app_rnnc_uq_summary(tab[[k]]))))
    }))
    interval <- rbind(
      cbind(metric = "fit_realized_acrps", app_rnnc_uq_summary(fs$realized_acrps)),
      cbind(metric = "forecast_realized_acrps", app_rnnc_uq_summary(ps$realized_acrps)),
      cbind(metric = "forecast_expected_acrps", app_rnnc_uq_summary(ps$dgp_integrated_acrps)))
    saveRDS(pin, file.path(tmp, "binding.rds"))
    saveRDS(list(plugin = action$plugin_type1, integrated = action$integrated_type1,
      posterior_fit = fit, posterior_forecast = fore, fit_point = fit_q,
      fit_truth = view$truth, forecast_truth = oracle$true_q,
      map = map, tau = p$tau), file.path(tmp, "actions.rds"))
    saveRDS(coverage, file.path(tmp, "coverage.rds"))
    app_write_csv(cbind(labels, operator = "parameter_mean_plugin",
      canonical_acrps = point$acrps, canonical_realized_acrps = point$realized_acrps,
      forecast_quantile_rmse = point$rmse, fit_quantile_rmse = sqrt(mean((fit_q - view$truth)^2)),
      integrated_expected_acrps = integrated$acrps, forecast_crossings = point$crossings),
      file.path(tmp, "summary.csv"))
    app_write_csv(skill, file.path(tmp, "skill.csv"))
    app_write_csv(check, file.path(tmp, "check_intervals.csv"))
    app_write_csv(interval, file.path(tmp, "acrps_intervals.csv"))
    app_write_csv(app_joint_mq_hit_calibration(map, oracle$observed_y,
      oracle$sorted_response, action$plugin_type1, p$tau, p$weights),
      file.path(tmp, "probability_hits.csv"))
    app_write_csv(ps, file.path(tmp, "forecast_score_draws.csv"))
    app_write_csv(fs, file.path(tmp, "fit_score_draws.csv"))
  })
  stopifnot(identical(readRDS(file.path(dest, "binding.rds")), pin))
  app_tt500_packet(dest, app_tt500_rnnc_score_files())
}

app_tt500_rnnc_close_campaign <- function(root, archive, sha, source) {
  ids <- app_joint_sw_read_registry()$scenario_id
  stopifnot(length(ids) == 8L, !anyDuplicated(ids))
  dir <- file.path(root, ids, "closeout")
  seals <- vapply(dir, app_tt500_packet, character(1L), files = app_tt500_rnnc_score_files())
  read <- function(k) lapply(dir, function(x)
    app_joint_review_read(file.path(x, paste0(k, ".csv"))))
  summary <- do.call(rbind, read("summary"))
  stopifnot(identical(summary$scenario_id, ids), all(summary$forecast_crossings == 0L),
    all(is.finite(summary$canonical_acrps)))
  skill <- do.call(rbind, Map(function(x, id)
    data.frame(scenario_id = id, model_id = "rnnc", inference_method = "rnnc_point", x),
    read("skill"), ids))
  app_joint_review_manifest(archive, "output_manifest.csv", sha, "supplementary_forecast_skill.csv")
  old <- app_joint_review_read(file.path(archive, "supplementary_forecast_skill.csv"))
  old <- old[old$model_id == "rnnc", , drop = FALSE]
  compare <- app_tt500_dispatch_compare_skill(skill, old)
  dest <- file.path(root, "rnnc_campaign")
  binding <- list(source = source, archive = sha, cohorts = setNames(seals, ids))
  if (!dir.exists(dest)) app_tt500_publish(dest, function(tmp) {
    saveRDS(binding, file.path(tmp, "binding.rds"))
    app_write_csv(summary, file.path(tmp, "summary.csv"))
    app_write_csv(compare, file.path(tmp, "matched_forecast_skill.csv"))
  })
  stopifnot(identical(readRDS(file.path(dest, "binding.rds")), binding))
  app_tt500_packet(dest, c("binding.rds", "summary.csv", "matched_forecast_skill.csv"))
}
