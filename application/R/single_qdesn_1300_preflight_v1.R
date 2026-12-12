sq1300_require <- function(ok, what) {
  if (!isTRUE(ok)) stop(what, call. = FALSE)
  invisible(TRUE)
}

sq1300_verify <- function(path, sha) {
  sq1300_require(file.exists(path) && identical(unname(tools::sha256sum(path)), sha),
    paste("Missing or changed source:", path))
  invisible(path)
}

sq1300_contract <- function(path) {
  ct <- jsonlite::read_json(path, simplifyVector = TRUE)
  h <- unlist(ct[endsWith(names(ct), "_sha256")])
  stopifnot(identical(ct$schema, "single_qdesn_1300_preflight_v1"),
    length(h) == 9L, all(grepl("^[0-9a-f]{64}$", h)),
    identical(names(ct$historical_library_sha256),
      c("libs/exdqlm.so", "R/exdqlm.rdb", "R/exdqlm.rdx")),
    identical(ct$families, c("normal", "laplace", "gausmix")),
    identical(ct$tau, c(.05, .10, .25, .50, .75, .90, .95)),
    identical(ct$historical_tau, c(.05, .25, .50)),
    identical(ct$models, c("qdesn_al", "qdesn_exal", "dqlm", "exdqlm")),
    identical(ct$inference, c("vb", "mcmc")),
    ct$cutoff == 9000L, ct$context == 500L, ct$fit == 1300L,
    ct$inner_fit == 1000L, ct$inner_calibration == 300L,
    ct$fit == ct$inner_fit + ct$inner_calibration,
    ct$stride == 30L, ct$lead == ct$stride,
    ct$primary_targets == 990L, ct$source_rows == 10000L,
    identical(ct$legacy_prefixes, c(300L, 500L)), ct$band_mass == .95,
    identical(ct$rolling_origin_windows, c(1L, 3L, 5L)),
    ct$common_observed_history_start == ct$cutoff - ct$fit - ct$context + 1L,
    identical(ct$comparison_output, "separate_quantile_check_loss_no_cross_level_crps"),
    isFALSE(ct$launch_authorized))
  ct
}

sq1300_map <- function(cutoff, targets, lead) {
  stopifnot(targets > 0L, lead > 0L)
  i <- seq_len(targets) - 1L
  origin <- i %/% lead + 1L
  data.frame(origin_id = origin, origin_index = as.integer(cutoff + (origin - 1L) * lead),
    lead = i %% lead + 1L, target_index = cutoff + seq_len(targets))
}

sq1300_windows <- function(ct) {
  first <- ct$cutoff - ct$fit + 1L
  dev <- sq1300_map(first + ct$inner_fit - 1L, ct$inner_calibration, ct$lead)
  test <- sq1300_map(ct$cutoff, ct$primary_targets, ct$lead)
  list(context = seq.int(first - ct$context, first - 1L),
    internal_fit = seq.int(first, length.out = ct$inner_fit),
    final_fit = seq.int(first, ct$cutoff), validation = dev, evaluation = test,
    unused = seq.int(max(test$target_index) + 1L, ct$source_rows))
}

sq1300_state <- function(family, generation) {
  f <- generation$family_profiles[[family]]
  stopifnot(generation$period == 90L, identical(as.integer(generation$harmonics), 1:2),
    identical(generation$initial_state_mode, "deterministic_m0"))
  s <- f$seasonal
  angles <- unlist(generation$harmonics) * 2 * pi / generation$period
  theta0 <- c(f$level0, f$slope0,
    s$harmonic1$amplitude * c(cos(s$harmonic1$phase), sin(s$harmonic1$phase)),
    s$harmonic2$amplitude * c(cos(s$harmonic2$phase), sin(s$harmonic2$phase)))
  G <- diag(6L)
  G[1L, 2L] <- 1
  for (j in 1:2) {
    i <- 2L * j + 1:2
    a <- angles[[j]]
    G[i, i] <- matrix(c(cos(a), -sin(a), sin(a), cos(a)), 2L)
  }
  sd <- as.numeric(unlist(generation$state_noise_sd))
  list(m0 = theta0, C0 = matrix(0, 6L, 6L), GG = G,
    FF = c(1, 0, 1, 0, 1, 0), W = diag(sd^2), W_sd = sd)
}

sq1300_replay <- function(family, ct, generation, helper) {
  profile <- generation$family_profiles[[family]]
  model <- sq1300_state(family, generation)
  old_kind <- RNGkind()
  had_seed <- exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
  if (had_seed) old_seed <- get(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
  on.exit({
    do.call(RNGkind, as.list(old_kind))
    if (had_seed) assign(".Random.seed", old_seed, envir = .GlobalEnv) else
      if (exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE))
        rm(".Random.seed", envir = .GlobalEnv)
  })
  RNGkind("Mersenne-Twister", "Inversion", "Rejection")
  latent <- helper$simulate_dynamic_dgp_latent_path(model, generation$TT_total,
    model$W_sd, profile$seeds$latent, "deterministic_m0")
  error <- do.call(helper$simulate_dynamic_family_errors, c(list(family = family,
    n = generation$TT_main, taus = ct$tau, seed = profile$seeds$noise),
    profile$observation))
  list(mu = tail(latent$mu, generation$TT_main), raw = error$raw_noise,
    shifts = setNames(as.numeric(error$quantile_shifts), sprintf("%.2f", ct$tau)))
}

sq1300_kalman <- function(history, map, state, obs_sd, prior_steps = 0L) {
  # history starts at the declared observation boundary, not at the latent start.
  G <- state$GG; F <- state$FF; W <- state$W
  m <- state$m0; C <- state$C0
  stopifnot(all(is.finite(history)), obs_sd > 0, prior_steps >= 0L,
    nrow(map) > 0L, !anyDuplicated(map$target_index),
    all(map$target_index == map$origin_index + map$lead),
    all(diff(map$origin_index) >= 0L), min(map$origin_index) >= 1L,
    max(map$origin_index) == length(history), min(map$lead) >= 1L)
  advance <- function() {
    m <<- drop(G %*% m)
    C <<- G %*% C %*% t(G) + W
  }
  for (i in seq_len(prior_steps)) advance()
  result <- matrix(NA_real_, nrow(map), 2L, dimnames = list(NULL, c("mean", "sd")))
  pending <- split(seq_len(nrow(map)), map$origin_index)
  for (i in seq_along(history)) {
    advance()
    CF <- drop(C %*% F)
    V <- sum(F * CF) + obs_sd^2
    m <- m + CF / V * (history[[i]] - sum(F * m))
    C <- C - tcrossprod(CF) / V
    C <- (C + t(C)) / 2
    j <- pending[[as.character(i)]]
    if (length(j)) {
      a <- m; P <- C
      for (h in seq_len(max(map$lead[j]))) {
        a <- drop(G %*% a); P <- G %*% P %*% t(G) + W
        result[j[map$lead[j] == h], ] <- c(sum(F * a),
          sqrt(sum(F * drop(P %*% F)) + obs_sd^2))
      }
    }
  }
  stopifnot(all(is.finite(result)), all(result[, "sd"] > 0))
  result
}

sq1300_check <- function(y, q, tau) {
  stopifnot(length(tau) == 1L, is.finite(tau), tau > 0, tau < 1)
  u <- y - q
  u * (tau - (u < 0))
}

sq1300_normal_risk <- function(q, mean, sd, tau) {
  stopifnot(all(is.finite(c(q, mean, sd))), all(sd > 0),
    length(tau) == 1L, tau > 0, tau < 1)
  z <- (q - mean) / sd
  sd * stats::dnorm(z) + (q - mean) * (stats::pnorm(z) - tau)
}

sq1300_bands <- function(draws, truth, mass = .95) {
  stopifnot(is.matrix(draws), ncol(draws) >= 2L, nrow(draws) == length(truth),
    all(is.finite(c(draws, truth))), mass > 0, mass < 1)
  tail <- (1 - mass) / 2
  ends <- t(apply(draws, 1L, stats::quantile, c(tail, 1 - tail), type = 7L, names = FALSE))
  data.frame(lower = ends[, 1L], upper = ends[, 2L], width = ends[, 2L] - ends[, 1L],
    covered = truth >= ends[, 1L] & truth <= ends[, 2L],
    lower_miss = truth < ends[, 1L], upper_miss = truth > ends[, 2L])
}

sq1300_forecast_metrics <- function(action, observed, train, tau, map,
    draws = NULL, oracle = NULL, windows = c(1L, 3L, 5L)) {
  stopifnot(nrow(map) == length(action), length(observed) == length(action),
    length(train) >= 2L, all(is.finite(c(action, observed, train))),
    identical(map, sq1300_map(map$origin_index[[1L]], nrow(map), max(map$lead))))
  reference <- as.numeric(stats::quantile(train, tau, type = 8L))
  point <- cbind(map, loss = sq1300_check(observed, action, tau),
    baseline_loss = sq1300_check(observed, reference, tau),
    hit = observed <= action, tie = observed == action)
  if (!is.null(oracle)) {
    stopifnot(is.matrix(oracle), identical(dim(oracle), c(nrow(map), 2L)),
      identical(colnames(oracle), c("mean", "sd")))
    truth <- stats::qnorm(tau, oracle[, "mean"], oracle[, "sd"])
    point$expected_loss <- sq1300_normal_risk(action, oracle[, "mean"], oracle[, "sd"], tau)
    point$baseline_expected_loss <- sq1300_normal_risk(reference, oracle[, "mean"], oracle[, "sd"], tau)
    point$oracle_expected_loss <- sq1300_normal_risk(truth, oracle[, "mean"], oracle[, "sd"], tau)
    point$quantile_squared_error <- (action - truth)^2
    if (!is.null(draws)) point <- cbind(point, sq1300_bands(draws, truth))
  }
  ratio <- function(a, b) if (b > 1e-10) 1 - a / b else NA_real_
  summarize <- function(i, type, key) {
    x <- point[i, , drop = FALSE]
    get <- function(name) if (name %in% names(x)) mean(x[[name]]) else NA_real_
    a <- get("expected_loss"); b <- get("baseline_expected_loss"); floor <- get("oracle_expected_loss")
    data.frame(scope = type, key = key, n_targets = nrow(x), tau = tau,
      nominal_pointwise_coverage = .95, realized_loss = mean(x$loss),
      empirical_reference_loss = mean(x$baseline_loss),
      realized_skill = ratio(mean(x$loss), mean(x$baseline_loss)),
      hit_rate = mean(x$hit), hit_minus_tau = mean(x$hit) - tau, tie_rate = mean(x$tie),
      expected_loss = a, expected_skill = if (is.null(oracle)) NA_real_ else ratio(a, b),
      oracle_regret = a - floor,
      oracle_gap_closed = if (is.null(oracle)) NA_real_ else ratio(a - floor, b - floor),
      quantile_rmse = sqrt(get("quantile_squared_error")),
      pointwise_truth_coverage = get("covered"), mean_band_width = get("width"),
      lower_miss_rate = get("lower_miss"), upper_miss_rate = get("upper_miss"))
  }
  all <- summarize(seq_len(nrow(point)), "overall", "all")
  lead <- do.call(rbind, lapply(split(seq_len(nrow(point)), map$lead), function(i)
    summarize(i, "lead", as.character(map$lead[i[[1L]]]))))
  last <- max(map$origin_id)
  roll <- do.call(rbind, lapply(windows[windows <= last], function(w)
    do.call(rbind, lapply(seq.int(w, last), function(j)
      summarize(which(map$origin_id %in% seq.int(j - w + 1L, j)),
        paste0("rolling_", w, "_origins"), as.character(j))))))
  list(point = point, summary = rbind(all, lead, roll),
    truth_kind = if (is.null(oracle)) "unavailable" else "observed_history_gaussian")
}

sq1300_fit_metrics <- function(action, draws, latent_reference, rows) {
  stopifnot(length(action) == length(rows), !anyDuplicated(rows),
    all(is.finite(action)), length(latent_reference) == length(rows))
  b <- sq1300_bands(draws, latent_reference)
  stopifnot(nrow(b) == length(rows))
  points <- cbind(data.frame(source_index = rows, latent_reference = latent_reference,
    squared_error = (action - latent_reference)^2), b)
  list(points = points, rmse = sqrt(mean(points$squared_error)),
    pointwise_coverage = mean(points$covered),
    truth_kind = "state_conditional_fit_recovery")
}

sq1300_score_draws <- function(observed, draws, tau) {
  stopifnot(is.matrix(draws), nrow(draws) == length(observed), ncol(draws) >= 2L,
    all(is.finite(c(draws, observed))))
  loss <- colMeans(sq1300_check(observed, draws, tau))
  b <- stats::quantile(loss, c(.025, .975), type = 7L, names = FALSE)
  list(draws = loss, summary = data.frame(score_mean = mean(loss),
    score_median = stats::median(loss), lower_95 = b[[1L]], upper_95 = b[[2L]],
    mean_inside_95 = mean(loss) >= b[[1L]] && mean(loss) <= b[[2L]]))
}

sq1300_source_audit <- function(bundle, validation, oracle_ledger, ct) {
  config <- file.path(validation, "config/validation/qdesn_dynamic_fitforecast_v2_candidate_dataset_manifest.yaml")
  helper_path <- file.path(validation, "tools/merge_reports/20260305_dynamic_dgp_model_helpers.R")
  manifest <- file.path(bundle, "000__bundle_manifest.json")
  inv <- file.path(bundle, "000__full_root_inventory.csv")
  sq1300_verify(config, ct$generator_config_sha256)
  sq1300_verify(helper_path, ct$generator_helper_sha256)
  sq1300_verify(manifest, ct$source_manifest_sha256)
  sq1300_verify(inv, ct$source_inventory_sha256)
  sq1300_verify(oracle_ledger, ct$historical_oracle_ledger_sha256)
  gen <- yaml::read_yaml(config)$generation
  mf <- jsonlite::read_json(manifest, simplifyVector = TRUE)
  stopifnot(gen$TT_main == ct$source_rows, gen$TT_total - gen$TT_warmup == gen$TT_main,
    gen$TT_total == mf$TT_total, gen$TT_warmup == mf$TT_warmup,
    identical(mf$git_sha, ct$source_revision),
    setequal(mf$families, ct$families), setequal(mf$taus, ct$historical_tau))
  ledger <- read.csv(inv, stringsAsFactors = FALSE)
  old <- read.csv(oracle_ledger, stringsAsFactors = FALSE)
  old <- old[old$metric_role == "forecast_check", ]
  stopifnot(nrow(ledger) == 9L, nrow(old) == 9L,
    !anyDuplicated(ledger[c("family", "tau")]), !anyDuplicated(old[c("family", "tau")]),
    setequal(ledger$family, ct$families), setequal(ledger$tau, ct$historical_tau))
  helper <- new.env(parent = baseenv())
  sys.source(helper_path, envir = helper)
  out <- lapply(ct$families, function(family) {
    f <- ledger[ledger$family == family, , drop = FALSE]
    stopifnot(setequal(f$tau, ct$historical_tau))
    r <- sq1300_replay(family, ct, gen, helper)
    now <- gen$family_profiles[[family]]$seeds
    family_out <- lapply(seq_len(nrow(f)), function(j) {
      tau <- f$tau[[j]]
      label <- sub(".", "p", sprintf("%.2f", tau), fixed = TRUE)
      path <- file.path(bundle, family, paste0("tau_", label), "series_wide.csv")
      prior <- old[old$family == family & old$tau == tau, , drop = FALSE]
      stopifnot(nrow(prior) == 1L, identical(prior$source_series_sha256, f$series_wide_sha256[[j]]),
        f$latent_seed[[j]] == now$latent, f$noise_seed[[j]] == now$noise)
      sq1300_verify(path, prior$source_series_sha256)
      s <- read.csv(path)
      shift <- r$shifts[[sprintf("%.2f", tau)]]
      e <- c(y = max(abs(s$y - (r$mu + (r$raw - shift)))),
        mu = max(abs(s$mu - r$mu)), truth = max(abs(s$q_target - r$mu)),
        shift = abs(shift - f$quantile_shift[[j]]))
      stopifnot(identical(s$t, seq_len(ct$source_rows)), all(is.finite(e)), max(e) < 1e-9)
      data.frame(family = family, tau = tau, series_sha256 = f$series_wide_sha256[[j]],
        y_max_abs = e[["y"]], latent_max_abs = e[["truth"]], shift_abs = e[["shift"]])
    })
    expanded <- lapply(ct$tau, function(tau) {
      shift <- r$shifts[[sprintf("%.2f", tau)]]
      data.frame(family = family, tau = tau, shift = shift, latent_seed = now$latent,
        noise_seed = now$noise, archived = tau %in% ct$historical_tau)
    })
    list(audit = do.call(rbind, family_out), shifts = do.call(rbind, expanded))
  })
  list(audit = do.call(rbind, lapply(out, `[[`, "audit")),
    shifts = do.call(rbind, lapply(out, `[[`, "shifts")), generation = gen)
}

sq1300_interfaces <- function(validation, tarball, ct, temp) {
  sq1300_verify(tarball, ct$historical_tarball_sha256)
  get_git <- function(...) system2("git", c("-C", shQuote(validation), ...), stdout = TRUE)
  stopifnot(identical(get_git("rev-parse", "HEAD"), ct$historical_validation_head),
    identical(get_git("cat-file", "-t", ct$historical_package_head), "commit"),
    !length(get_git("status", "--porcelain")))
  files <- paste0("exdqlm/", c("DESCRIPTION", "NAMESPACE", "R/qdesn_mcmc.R",
    "R/qdesn_vb.R", "R/exdqlmMCMC.R", "R/exdqlmForecast.R", "R/exdqlmLDVB.R",
    "R/exal.R", "R/exal_mcmc_fit.R"))
  stopifnot(all(files %in% utils::untar(tarball, list = TRUE)))
  utils::untar(tarball, files = files, exdir = temp)
  src <- file.path(temp, "exdqlm")
  ver <- read.dcf(file.path(src, "DESCRIPTION"))[1L, "Version"]
  stopifnot(identical(unname(ver), ct$historical_package_version))
  namespace <- parse(file.path(src, "NAMESPACE"))
  exports <- unlist(lapply(namespace, function(x) {
    if (is.call(x) && identical(x[[1L]], as.name("export"))) as.character(x[[2L]])
  }))
  specs <- data.frame(symbol = c("qdesn_fit_mcmc", "qdesn_fit_vb",
    "forecast_lattice.qdesn_fit", "forecast_paths.qdesn_fit", "rexal", "pexal",
    "exdqlmMCMC", "exdqlmLDVB", "exdqlmForecast"),
    file = c("qdesn_mcmc", "qdesn_vb", "qdesn_vb", "qdesn_vb", "exal", "exal",
      "exdqlmMCMC", "exdqlmLDVB", "exdqlmForecast"),
    required = c("mcmc_args", "p0", "recursion_mode;origins;draws",
      "noise_draws;origin_state;y_future_obs", "p0;sigma;gamma", "p0;sigma;gamma",
      "dqlm.ind;mcmc_control;mh.proposal", "dqlm.ind", "start.t;return.draws;n.samp"))
  specs$formals <- vapply(seq_len(nrow(specs)), function(i) {
    parsed <- parse(file.path(src, "R", paste0(specs$file[[i]], ".R")))
    symbol <- specs$symbol[[i]]
    x <- Filter(function(x) is.call(x) && as.character(x[[1L]])[1L] %in% c("<-", "=") &&
      identical(x[[2L]], as.name(symbol)) && is.call(x[[3L]]) &&
      identical(x[[3L]][[1L]], as.name("function")), as.list(parsed))
    stopifnot(length(x) == 1L, symbol %in% exports)
    args <- names(x[[1L]][[3L]][[2L]])
    stopifnot(all(strsplit(specs$required[[i]], ";", fixed = TRUE)[[1L]] %in% args))
    paste(args, collapse = ";")
  }, character(1L))
  rolling <- file.path(validation, "validation/fitforecast_v2/R/exdqlm_rolling_state.R")
  state_expr <- as.list(parse(rolling))
  stopifnot(any(vapply(state_expr, function(x) is.call(x) && length(x) >= 3L &&
    identical(x[[2L]], as.name("ffv2_rolling_exdqlm_forecast_summary")), logical(1L))))
  specs$verification <- "pinned_source_signature_only"
  specs
}

sq1300_native_sentinel <- function(lib, ct, interfaces) {
  root <- normalizePath(file.path(lib, "exdqlm"), mustWork = TRUE)
  for (p in names(ct$historical_library_sha256))
    sq1300_verify(file.path(root, p), ct$historical_library_sha256[[p]])
  ns <- loadNamespace("exdqlm", lib.loc = lib)
  stopifnot(identical(normalizePath(getNamespaceInfo(ns, "path")), root),
    identical(as.character(getNamespaceVersion(ns)), ct$historical_package_version))
  signature <- vapply(interfaces$symbol, function(s)
    paste(names(formals(getExportedValue("exdqlm", s))), collapse = ";"), character(1L))
  stopifnot(identical(unname(signature), interfaces$formals))
  pex <- getExportedValue("exdqlm", "pexal")
  qex <- getExportedValue("exdqlm", "qexal")
  rex <- getExportedValue("exdqlm", "rexal")
  out <- expand.grid(tau = c(.05, .50, .95), gamma = c(0, .01, -.01))
  set.seed(778213L)
  out$hit_rate <- vapply(seq_len(nrow(out)), function(i) {
    t <- out$tau[[i]]
    g <- out$gamma[[i]]
    sigma <- 1.7; mu <- 3
    stopifnot(abs(pex(mu, p0 = t, mu = mu, sigma = sigma, gamma = g) - t) < 1e-10,
      abs(qex(t, p0 = t, mu = mu, sigma = sigma, gamma = g) - mu) < 1e-8)
    if (g == 0) {
      x <- seq(mu - 3, mu + 3, length.out = 11L)
      expected <- ifelse(x < mu, t * exp((1 - t) * (x - mu) / sigma),
        1 - (1 - t) * exp(-t * (x - mu) / sigma))
      stopifnot(max(abs(pex(x, p0 = t, mu = mu, sigma = sigma, gamma = g) - expected)) < 1e-10)
    }
    y <- rex(20000L, p0 = t, mu = mu, sigma = sigma, gamma = g)
    h <- mean(y <= mu)
    stopifnot(all(is.finite(y)), abs(h - t) < .018)
    h
  }, numeric(1L))
  out$package_version <- ct$historical_package_version
  out$test <- "native_response_law_not_model_forecast"
  out
}
