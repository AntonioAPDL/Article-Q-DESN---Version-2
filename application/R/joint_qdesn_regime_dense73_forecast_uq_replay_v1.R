# Read-only reconstruction of K73 pointwise posterior forecast uncertainty.

app_joint_d73_uq_contract_path <- function(control_root = app_path()) {
  file.path(control_root, "application", "config",
    "joint_qdesn_regime_dense73_forecast_uq_replay_v1.csv")
}

app_joint_d73_uq_sources_path <- function(control_root = app_path()) {
  file.path(control_root, "application", "config",
    "joint_qdesn_regime_dense73_forecast_uq_replay_v1_sources.csv")
}

app_joint_d73_uq_require <- function(ok, message) {
  if (!isTRUE(ok)) stop(paste("JOINT_D73_FORECAST_UQ:", message), call. = FALSE)
}

app_joint_d73_uq_read_contract <- function(control_root = app_path()) {
  table <- app_read_csv(app_joint_d73_uq_contract_path(control_root))
  app_check_required_columns(table, c("section", "name", "value", "type", "description"),
    "K73 forecast UQ replay contract")
  app_joint_d73_uq_require(!anyDuplicated(table$name), "contract names are duplicated")
  value <- function(name) {
    row <- table[table$name == name, , drop = FALSE]
    app_joint_d73_uq_require(nrow(row) == 1L, paste("contract field", name, "is not unique"))
    as.character(row$value[[1L]])
  }
  bool <- function(name) identical(tolower(value(name)), "true")
  out <- list(
    table = table,
    version = value("contract_version"),
    run_tag = value("run_tag"),
    source_branch = value("required_source_branch"),
    source_head = value("required_source_head"),
    source_runtime_relative = value("source_runtime_relative"),
    baseline_branch = value("required_baseline_branch"),
    baseline_head = value("required_baseline_head"),
    baseline_uq_sha256 = value("required_action_uq_sha256"),
    baseline_window_sha256 = value("required_window_plot_sha256"),
    posterior_draws = as.integer(value("posterior_draws")),
    inner_paths = as.integer(value("inner_paths_per_draw")),
    quantile_type = as.integer(value("quantile_type")),
    tolerance = as.numeric(value("reproduction_tolerance")),
    maximum_workers = as.integer(value("maximum_workers")),
    model_refit_forbidden = bool("model_refit_forbidden"),
    retuning_forbidden = bool("retuning_forbidden"),
    source_mutation_forbidden = bool("source_mutation_forbidden"),
    article_changes_forbidden = bool("article_changes_forbidden")
  )
  valid <- identical(out$version, "joint_qdesn_regime_dense73_forecast_uq_replay_v1") &&
    grepl("^[0-9a-f]{40}$", out$source_head) &&
    grepl("^[0-9a-f]{40}$", out$baseline_head) &&
    grepl("^[0-9a-f]{64}$", out$baseline_uq_sha256) &&
    grepl("^[0-9a-f]{64}$", out$baseline_window_sha256) &&
    out$posterior_draws == 126L && out$inner_paths == 16L &&
    out$quantile_type == 8L && out$tolerance <= 1e-10 &&
    out$maximum_workers >= 1L && out$maximum_workers <= 8L &&
    out$model_refit_forbidden && out$retuning_forbidden &&
    out$source_mutation_forbidden && out$article_changes_forbidden
  app_joint_d73_uq_require(valid, "contract is malformed")
  out
}

app_joint_d73_uq_git_state <- function(root) {
  root <- normalizePath(root, mustWork = TRUE)
  git <- function(...) {
    result <- system2("git", c("-C", root, ...), stdout = TRUE, stderr = TRUE)
    app_joint_d73_uq_require(is.null(attr(result, "status")), "could not inspect Git state")
    trimws(result)
  }
  status <- git("status", "--porcelain", "--untracked-files=no")
  data.frame(branch = git("branch", "--show-current")[[1L]],
    head = git("rev-parse", "HEAD")[[1L]], tracked_dirty = length(status) > 0L,
    stringsAsFactors = FALSE)
}

app_joint_d73_uq_verify_inputs <- function(source_root, baseline_audit_dir,
    control_root = app_path()) {
  contract <- app_joint_d73_uq_read_contract(control_root)
  source_root <- normalizePath(source_root, mustWork = TRUE)
  baseline_audit_dir <- normalizePath(baseline_audit_dir, mustWork = TRUE)
  state <- app_joint_d73_uq_git_state(source_root)
  app_joint_d73_uq_require(state$branch[[1L]] == contract$source_branch &&
    state$head[[1L]] == contract$source_head && !state$tracked_dirty[[1L]],
    "frozen K73 source worktree identity changed")

  manifest <- app_read_csv(app_joint_d73_uq_sources_path(control_root))
  app_check_required_columns(manifest, c("label", "relative_path", "sha256"),
    "K73 forecast UQ source manifest")
  app_joint_d73_uq_require(!anyDuplicated(manifest$label) &&
    all(grepl("^[0-9a-f]{64}$", manifest$sha256)), "source manifest is malformed")
  paths <- file.path(source_root, manifest$relative_path)
  app_joint_d73_uq_require(all(file.exists(paths)), "one or more frozen K73 inputs are absent")
  observed <- vapply(paths, app_sha256_file, character(1L))
  receipt <- transform(manifest, absolute_path = paths, observed_sha256 = observed,
    verified = tolower(observed) == tolower(sha256))
  app_joint_d73_uq_require(all(receipt$verified), "one or more frozen K73 hashes changed")

  runtime <- file.path(source_root, contract$source_runtime_relative)
  worker <- file.path(runtime, "worker_0001")
  worker_receipt <- app_joint_shared_verify_manifest(worker,
    file.path(worker, "artifact_manifest.csv"))
  final_receipt <- app_joint_shared_verify_manifest(file.path(runtime, "final"),
    file.path(runtime, "final", "final_manifest.csv"))
  app_joint_d73_uq_require(all(worker_receipt$verified) && all(final_receipt$verified),
    "frozen K73 artifact manifests do not verify")

  baseline_state <- app_joint_d73_uq_git_state(dirname(dirname(baseline_audit_dir)))
  app_joint_d73_uq_require(baseline_state$branch[[1L]] == contract$baseline_branch &&
    baseline_state$head[[1L]] == contract$baseline_head &&
    !baseline_state$tracked_dirty[[1L]], "K7/K19/K37 audit carrier identity changed")
  baseline_uq <- file.path(baseline_audit_dir, "action_uq_summary.csv")
  baseline_window <- file.path(baseline_audit_dir, "window_plot_data.csv")
  app_joint_d73_uq_require(file.exists(baseline_uq) && file.exists(baseline_window) &&
    app_sha256_file(baseline_uq) == contract$baseline_uq_sha256 &&
    app_sha256_file(baseline_window) == contract$baseline_window_sha256,
    "K7/K19/K37 baseline audit inputs changed")
  list(contract = contract, runtime = runtime, source_receipt = receipt,
    worker_receipt = worker_receipt, final_receipt = final_receipt,
    baseline_uq = baseline_uq, baseline_window = baseline_window)
}

app_joint_d73_uq_origin_groups <- function(origin_index, workers) {
  origins <- unique(as.integer(origin_index))
  workers <- max(1L, min(as.integer(workers), length(origins)))
  group <- ceiling(seq_along(origins) * workers / length(origins))
  unname(split(origins, group))
}

app_joint_d73_uq_forecast_sharded <- function(design, fixture, selected, beta, alpha,
    propagation_uniforms, inner_paths_per_draw, tail_rule, report_uniforms,
    cap_multiplier, workers = 1L, forecast_fn = app_joint_qmix_particle_forecast) {
  groups <- app_joint_d73_uq_origin_groups(design$forecast_map$origin_index, workers)
  run_one <- function(origins) {
    rows <- which(design$forecast_map$origin_index %in% origins)
    local_design <- design
    local_design$forecast_map <- design$forecast_map[rows, , drop = FALSE]
    result <- forecast_fn(local_design, fixture, selected, beta, alpha,
      propagation_uniforms[, rows, drop = FALSE], inner_paths_per_draw,
      tail_rule, report_uniforms, cap_multiplier)
    list(rows = rows, result = result)
  }
  shards <- if (length(groups) == 1L) {
    lapply(groups, run_one)
  } else {
    parallel::mclapply(groups, run_one, mc.cores = length(groups),
      mc.preschedule = TRUE, mc.set.seed = FALSE)
  }
  n <- nrow(design$forecast_map)
  K <- ncol(alpha)
  S <- nrow(beta)
  canonical <- mean_conditional <- empirical <- matrix(NA_real_, n, K)
  posterior <- array(NA_real_, c(n, K, S))
  for (shard in shards) {
    rows <- shard$rows
    canonical[rows, ] <- shard$result$canonical_q
    mean_conditional[rows, ] <- shard$result$mean_conditional_q
    empirical[rows, ] <- shard$result$empirical_response_q
    posterior[rows, , ] <- shard$result$posterior_q
  }
  app_joint_d73_uq_require(all(is.finite(c(canonical, mean_conditional, empirical,
    posterior))), "sharded replay produced nonfinite values")
  diagnostics <- do.call(rbind, lapply(seq_along(shards), function(i) {
    cbind(shard = i, origins = length(groups[[i]]), rows = length(shards[[i]]$rows),
      shards[[i]]$result$diagnostics)
  }))
  list(canonical_q = canonical, posterior_q = posterior,
    mean_conditional_q = mean_conditional, empirical_response_q = empirical,
    shard_diagnostics = diagnostics)
}

app_joint_d73_uq_qv <- function(x, probability, type = 8L) {
  unname(stats::quantile(x, probability, names = FALSE, type = type, na.rm = TRUE))
}

app_joint_d73_uq_array_interval <- function(x, type = 8L) {
  q <- function(y, probability) app_joint_d73_uq_qv(y, probability, type)
  list(lower = apply(x, c(1L, 2L), q, probability = .025),
    median = apply(x, c(1L, 2L), q, probability = .5),
    upper = apply(x, c(1L, 2L), q, probability = .975))
}

app_joint_d73_uq_summary <- function(x, type = 8L) {
  q <- function(probability) app_joint_d73_uq_qv(x, probability, type)
  data.frame(n = length(x), mean = mean(x), median = stats::median(x),
    q25 = q(.25), q75 = q(.75), q025 = q(.025), q975 = q(.975),
    stringsAsFactors = FALSE)
}

app_joint_d73_uq_archived_paths <- function(path, map, tau) {
  paths <- app_read_csv(path)
  paths <- paths[paths$action_id == "dense_k73_full73", , drop = FALSE]
  key <- paste(map$origin_index, map$horizon, sep = ":")
  qhat <- truth <- matrix(NA_real_, nrow(map), length(tau))
  for (k in seq_along(tau)) {
    one <- paths[abs(paths$tau - tau[[k]]) < 1e-12, , drop = FALSE]
    index <- match(key, paste(one$origin_index, one$horizon, sep = ":"))
    app_joint_d73_uq_require(nrow(one) == nrow(map) && !anyNA(index) &&
      !anyDuplicated(index), "archived K73 path keys do not align")
    qhat[, k] <- one$qhat[index]
    truth[, k] <- one$true_quantile[index]
  }
  list(qhat = qhat, truth = truth)
}

app_joint_d73_uq_score_verification <- function(reconstructed, archived, tolerance) {
  actions <- c("dense_k73_shared7", "dense_k73_shared19", "dense_k73_full73")
  reconstructed <- reconstructed[reconstructed$action_id %in% actions, , drop = FALSE]
  archived <- archived[archived$action_id %in% actions, , drop = FALSE]
  key <- function(x) paste(x$action_id, x$posterior_draw_index, sep = "::")
  reconstructed <- reconstructed[order(key(reconstructed)), , drop = FALSE]
  archived <- archived[order(key(archived)), , drop = FALSE]
  app_joint_d73_uq_require(identical(key(reconstructed), key(archived)),
    "replayed score keys do not align with the archive")
  metrics <- c("dgp_integrated_acrps", "realized_acrps", "oracle_quantile_mae",
    "oracle_quantile_rmse", "raw_crossing_rate")
  receipt <- do.call(rbind, lapply(metrics, function(metric) {
    difference <- abs(reconstructed[[metric]] - archived[[metric]])
    data.frame(scope = "posterior_score_draws", metric = metric,
      rows = length(difference), max_abs_difference = max(difference),
      tolerance = tolerance, verified = max(difference) <= tolerance,
      stringsAsFactors = FALSE)
  }))
  integer_metrics <- c("raw_crossing_pairs", "raw_crossing_opportunities",
    "contract_crossing_pairs", "adjusted_quantiles")
  integer_receipt <- do.call(rbind, lapply(integer_metrics, function(metric) {
    equal <- identical(as.integer(reconstructed[[metric]]), as.integer(archived[[metric]]))
    data.frame(scope = "posterior_score_draws", metric = metric,
      rows = nrow(reconstructed), max_abs_difference = if (equal) 0 else Inf,
      tolerance = 0, verified = equal, stringsAsFactors = FALSE)
  }))
  receipt <- rbind(receipt, integer_receipt)
  app_joint_d73_uq_require(all(receipt$verified),
    "replayed posterior score draws differ from the archive")
  receipt
}

app_joint_d73_uq_render <- function(output_dir, baseline_uq, baseline_window,
    k73_summary, pointwise, overall) {
  app_joint_d73_uq_require(requireNamespace("ggplot2", quietly = TRUE),
    "ggplot2 is required to render the review atlas")
  ggplot2 <- asNamespace("ggplot2")
  widths <- rbind(baseline_uq[baseline_uq$stage == "Forecast", ], k73_summary)
  widths$model <- factor(widths$model, c("K7", "K19", "K37", "K73"))
  base <- baseline_uq[baseline_uq$stage == "Forecast" & baseline_uq$model == "K7",
    c("tau", "median")]
  ratios <- merge(widths, base, by = "tau", suffixes = c("", "_k7"))
  ratios$ratio <- ratios$median / ratios$median_k7
  colors <- c(K7 = "#222222", K19 = "#0072B2", K37 = "#009E73", K73 = "#D55E00")
  theme <- ggplot2$theme_minimal(base_size = 12) + ggplot2$theme(
    panel.grid.minor = ggplot2$element_blank(), legend.position = "bottom",
    plot.title = ggplot2$element_text(face = "bold"))
  p1 <- ggplot2$ggplot(widths, ggplot2$aes(tau, median, color = model, group = model)) +
    ggplot2$geom_line(linewidth = .9) + ggplot2$geom_point(size = 2.3) +
    ggplot2$scale_color_manual(values = colors) + theme +
    ggplot2$labs(title = "Forecast posterior-action uncertainty on the shared grid",
      subtitle = "Median pointwise 95% interval width across 990 forecast targets",
      x = "Quantile level", y = "Median 95% interval width", color = NULL)
  p2 <- ggplot2$ggplot(ratios, ggplot2$aes(tau, ratio, color = model, group = model)) +
    ggplot2$geom_hline(yintercept = 1, color = "#666666", linewidth = .5) +
    ggplot2$geom_line(linewidth = .9) + ggplot2$geom_point(size = 2.3) +
    ggplot2$scale_color_manual(values = colors) + theme +
    ggplot2$labs(title = "Forecast interval-width ratios relative to K7",
      subtitle = sprintf("Overall K73 ratio (median over seven levels): %.6f",
        overall$relative_forecast_interval_width[overall$model == "K73"]),
      x = "Quantile level", y = "Width ratio", color = NULL)

  map_origins <- sort(unique(pointwise$origin_index))
  selected <- map_origins[c(1L, ceiling(length(map_origins) / 2), length(map_origins))]
  k73_windows <- pointwise[pointwise$origin_index %in% selected, , drop = FALSE]
  origin_order <- match(k73_windows$origin_index, selected)
  cutoff <- vapply(selected, function(origin) {
    min(pointwise$full_time_index[pointwise$origin_index == origin]) - 1L
  }, integer(1L))
  labels <- sprintf("Forecast origin %d (cutoff t = %d)", selected, cutoff)
  k73_windows$stage <- "Forecast"
  k73_windows$window_order <- origin_order
  k73_windows$window <- labels[origin_order]
  k73_windows$x <- k73_windows$horizon
  k73_windows$tau_label <- sprintf("tau = %.2f", k73_windows$tau)
  k73_windows$model <- "K73"
  k73_windows$truth <- k73_windows$true_quantile
  k73_windows$estimate <- k73_windows$canonical_q
  names(k73_windows)[names(k73_windows) == "posterior_lower_95"] <- "lower"
  names(k73_windows)[names(k73_windows) == "posterior_upper_95"] <- "upper"
  keep <- c("stage", "window", "window_order", "x", "tau", "tau_label", "model",
    "truth", "estimate", "posterior_median", "lower", "upper")
  windows <- rbind(baseline_window[baseline_window$stage == "Forecast", keep],
    k73_windows[, keep])
  windows$model <- factor(windows$model, c("K7", "K19", "K37", "K73"))
  pages <- lapply(seq_along(labels), function(i) {
    one <- windows[windows$window_order == i, , drop = FALSE]
    truth <- one[!duplicated(one[c("x", "tau_label")]), ]
    ggplot2$ggplot(one, ggplot2$aes(x = x)) +
      ggplot2$geom_ribbon(ggplot2$aes(ymin = lower, ymax = upper, fill = model),
        alpha = .055, color = NA) +
      ggplot2$geom_line(ggplot2$aes(y = estimate, color = model), linewidth = .72) +
      ggplot2$geom_line(data = truth, ggplot2$aes(x = x, y = truth),
        inherit.aes = FALSE, color = "#111111", linetype = "dotdash", linewidth = .65) +
      ggplot2$facet_wrap(~ tau_label, ncol = 2, scales = "free_y") +
      ggplot2$scale_color_manual(values = colors) +
      ggplot2$scale_fill_manual(values = colors) + theme +
      ggplot2$guides(fill = "none") +
      ggplot2$labs(title = labels[[i]],
        subtitle = "Canonical recursive forecasts and pointwise 95% posterior-action intervals",
        x = "Forecast horizon", y = "Quantile value", color = NULL,
        caption = "Black dot-dash: true DGP quantile. Bands are posterior-action intervals, not predictive intervals for future observations.")
  })
  path <- file.path(output_dir, "k7_k19_k37_k73_forecast_uq_completion_atlas.pdf")
  grDevices::pdf(path, width = 11, height = 9.5, onefile = TRUE, useDingbats = FALSE)
  for (plot in c(list(p1, p2), pages)) print(plot)
  grDevices::dev.off()
  path
}

app_joint_d73_uq_run <- function(source_root, baseline_audit_dir, output_root,
    workers = 1L, control_root = app_path()) {
  inputs <- app_joint_d73_uq_verify_inputs(source_root, baseline_audit_dir, control_root)
  contract <- inputs$contract
  workers <- as.integer(workers)
  app_joint_d73_uq_require(workers >= 1L && workers <= contract$maximum_workers,
    "worker count is outside the replay contract")
  output_root <- normalizePath(output_root, mustWork = FALSE)
  if (file.exists(file.path(output_root, "DONE"))) return(invisible(output_root))
  app_joint_d73_uq_require(!dir.exists(output_root) ||
    !length(list.files(output_root, all.files = TRUE, no.. = TRUE)),
    "nonempty incomplete output directory exists")
  app_ensure_dir(dirname(output_root))
  tmp <- paste0(output_root, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE)
  app_ensure_dir(tmp)
  started <- Sys.time()

  runtime <- inputs$runtime
  design <- readRDS(file.path(runtime, "design_k73.rds"))
  fixture <- readRDS(file.path(runtime, "fixture_k73.rds"))
  selected <- app_read_csv(file.path(runtime, "design_spec.csv"))
  packet <- readRDS(file.path(runtime, "worker_0001", "dense73_vb_packet.rds"))
  dense_contract <- app_joint_regime_d73_read_contract(control_root)
  app_joint_d73_uq_require(contract$posterior_draws == dense_contract$posterior_draws &&
    contract$inner_paths == dense_contract$inner_paths &&
    identical(as.numeric(design$tau), dense_contract$tau73),
    "replay and frozen K73 contracts disagree")
  draws <- app_joint_swscore_vb_draws(packet, dense_contract$model_id,
    contract$posterior_draws, dense_contract$dense_seed)
  set.seed(dense_contract$propagation_seed)
  uniforms <- matrix(stats::runif(dense_contract$particles * dense_contract$evaluation_rows),
    nrow = dense_contract$particles, ncol = dense_contract$evaluation_rows)
  report_uniforms <- (seq_len(dense_contract$report_uniforms) - .5) /
    dense_contract$report_uniforms
  forecast <- app_joint_d73_uq_forecast_sharded(design, fixture, selected,
    draws$beta, draws$alpha, uniforms, dense_contract$inner_paths,
    dense_contract$tail_rule, report_uniforms, dense_contract$tail_cap, workers)

  archive <- app_joint_d73_uq_archived_paths(file.path(runtime, "worker_0001",
    "forecast_paths.csv"), design$forecast_map, dense_contract$tau73)
  canonical_difference <- max(abs(forecast$canonical_q - archive$qhat))
  canonical_receipt <- data.frame(scope = "canonical_forecast_paths", metric = "qhat",
    rows = length(forecast$canonical_q), max_abs_difference = canonical_difference,
    tolerance = contract$tolerance, verified = canonical_difference <= contract$tolerance,
    stringsAsFactors = FALSE)
  app_joint_d73_uq_require(canonical_receipt$verified[[1L]],
    "canonical forecast replay differs from the archive")

  binding <- app_read_csv(file.path(runtime, "source_binding.csv"))
  dense19_root <- binding$worktree[binding$source_role == "completed_k19"]
  score_root <- binding$worktree[binding$source_role == "finalized_oracle"]
  app_joint_d73_uq_require(length(dense19_root) == 1L && length(score_root) == 1L,
    "frozen source binding is malformed")
  dense19_state <- app_joint_d73_uq_git_state(dense19_root)
  score_state <- app_joint_d73_uq_git_state(score_root)
  app_joint_d73_uq_require(dense19_state$head[[1L]] == dense_contract$dense19_head &&
    score_state$head[[1L]] == dense_contract$score_head,
    "frozen oracle source identity changed")
  source_paths <- app_joint_regime_d73_source_paths(dense19_root, score_root, dense_contract)
  oracles <- app_joint_regime_d73_oracles(source_paths, fixture, dense_contract)
  score_rows <- vector("list", contract$posterior_draws * 3L)
  at <- 0L
  for (s in seq_len(contract$posterior_draws)) {
    q <- forecast$posterior_q[, , s]
    at <- at + 1L
    score_rows[[at]] <- app_joint_regime_d73_forecast_metrics(
      q[, dense_contract$index7in73, drop = FALSE], oracles$reference7,
      dense_contract$tau7, dense_contract$weights7, "dense_k73_shared7", s)
    at <- at + 1L
    score_rows[[at]] <- app_joint_regime_d73_forecast_metrics(
      q[, dense_contract$index19in73, drop = FALSE], oracles$source19,
      dense_contract$tau19, dense_contract$weights19, "dense_k73_shared19", s)
    at <- at + 1L
    score_rows[[at]] <- app_joint_regime_d73_forecast_metrics(q, oracles$dense73,
      dense_contract$tau73, dense_contract$weights73, "dense_k73_full73", s)
  }
  score_rows <- app_bind_rows_fill(score_rows)
  archived_scores <- app_read_csv(file.path(runtime, "worker_0001",
    "forecast_score_draws.csv"))
  score_receipt <- app_joint_d73_uq_score_verification(score_rows, archived_scores,
    contract$tolerance)
  verification <- rbind(canonical_receipt, score_receipt)

  shared <- forecast$posterior_q[, dense_contract$index7in73, , drop = FALSE]
  intervals <- app_joint_d73_uq_array_interval(shared, contract$quantile_type)
  width <- intervals$upper - intervals$lower
  k73_summary <- do.call(rbind, lapply(seq_along(dense_contract$tau7), function(k) {
    cbind(stage = "Forecast", model = "K73", tau = dense_contract$tau7[[k]],
      app_joint_d73_uq_summary(width[, k], contract$quantile_type))
  }))
  baseline_uq <- app_read_csv(inputs$baseline_uq)
  baseline_forecast <- baseline_uq[baseline_uq$stage == "Forecast", , drop = FALSE]
  k7 <- baseline_forecast[baseline_forecast$model == "K7", c("tau", "median")]
  ratios <- merge(k73_summary, k7, by = "tau", suffixes = c("_k73", "_k7"))
  ratios$relative_width <- ratios$median_k73 / ratios$median_k7
  ratios <- ratios[order(ratios$tau), ]
  grid_models <- c("K7", "K19", "K37")
  overall <- do.call(rbind, lapply(grid_models, function(model) {
    candidate <- baseline_forecast[baseline_forecast$model == model, c("tau", "median")]
    joined <- merge(candidate, k7, by = "tau", suffixes = c("", "_k7"))
    data.frame(model = model, relative_forecast_interval_width =
      stats::median(joined$median / joined$median_k7), shared_levels = nrow(joined),
      stringsAsFactors = FALSE)
  }))
  overall <- rbind(overall, data.frame(model = "K73",
    relative_forecast_interval_width = stats::median(ratios$relative_width),
    shared_levels = nrow(ratios), stringsAsFactors = FALSE))

  map <- design$forecast_map
  pointwise <- do.call(rbind, lapply(seq_along(dense_contract$tau7), function(k) {
    data.frame(origin_index = map$origin_index, horizon = map$horizon,
      full_time_index = map$full_time_index, tau = dense_contract$tau7[[k]],
      true_quantile = oracles$reference7$true_q[, k],
      canonical_q = forecast$canonical_q[, dense_contract$index7in73[[k]]],
      posterior_median = intervals$median[, k],
      posterior_lower_95 = intervals$lower[, k],
      posterior_upper_95 = intervals$upper[, k], posterior_95_width = width[, k],
      stringsAsFactors = FALSE)
  }))

  saveRDS(shared, file.path(tmp, "k73_shared7_forecast_posterior_q.rds"),
    version = 3L, compress = "xz")
  app_write_csv(pointwise, file.path(tmp, "k73_shared7_forecast_pointwise_intervals.csv"))
  app_write_csv(k73_summary, file.path(tmp, "k73_shared7_forecast_uq_summary.csv"))
  app_write_csv(ratios, file.path(tmp, "k73_relative_forecast_width_by_tau.csv"))
  app_write_csv(overall, file.path(tmp, "grid_relative_forecast_width_completion.csv"))
  app_write_csv(score_rows, file.path(tmp, "reconstructed_k73_forecast_score_draws.csv"))
  app_write_csv(verification, file.path(tmp, "replay_verification.csv"))
  app_write_csv(inputs$source_receipt, file.path(tmp, "source_hash_verification.csv"))
  app_write_csv(forecast$shard_diagnostics, file.path(tmp, "shard_diagnostics.csv"))
  baseline_window <- app_read_csv(inputs$baseline_window)
  app_joint_d73_uq_render(tmp, baseline_uq, baseline_window, k73_summary,
    pointwise, overall)

  finished <- Sys.time()
  timing <- data.frame(started_utc = format(started, tz = "UTC", usetz = TRUE),
    finished_utc = format(finished, tz = "UTC", usetz = TRUE),
    elapsed_seconds = as.numeric(difftime(finished, started, units = "secs")),
    workers = workers, posterior_draws = contract$posterior_draws,
    inner_paths_per_draw = contract$inner_paths,
    posterior_particles = dense_contract$particles, forecast_targets = nrow(map),
    dense_levels = length(dense_contract$tau73), shared_levels = length(dense_contract$tau7),
    stringsAsFactors = FALSE)
  app_write_csv(timing, file.path(tmp, "replay_timing.csv"))
  provenance <- data.frame(source_branch = contract$source_branch,
    source_head = contract$source_head, baseline_branch = contract$baseline_branch,
    baseline_head = contract$baseline_head, quantile_type = contract$quantile_type,
    model_refit_performed = FALSE, retuning_performed = FALSE,
    forecast_operator = dense_contract$operator,
    interpretation = "pointwise_95_percent_vb_posterior_action_interval_not_future_observation_predictive_interval",
    stringsAsFactors = FALSE)
  app_write_csv(provenance, file.path(tmp, "provenance.csv"))
  k73_ratio <- overall$relative_forecast_interval_width[overall$model == "K73"]
  handoff <- c("# K73 Forecast-UQ Completion Handoff", "",
    sprintf("- Frozen K73 source: `%s` at `%s`.", contract$source_branch, contract$source_head),
    sprintf("- Replayed posterior draws: %d; recursive paths per draw: %d.",
      contract$posterior_draws, contract$inner_paths),
    sprintf("- Canonical forecast maximum absolute replay difference: `%.16g`.",
      canonical_difference),
    sprintf("- All %d direct K73 posterior score rows reproduce within `%.1e`.",
      nrow(score_rows), contract$tolerance),
    sprintf("- Completed K73 relative forecast interval width: `%.15f`.", k73_ratio),
    "- The ratio is the median over the seven shared probabilities of the K73-to-K7 median pointwise 95% posterior-action width ratio.",
    "- These are posterior intervals for estimated quantile actions, not predictive intervals for future observations.",
    "- No model was refit or retuned; the frozen runtime and dissertation were not modified.", "",
    "Use `grid_relative_forecast_width_completion.csv` for Table D.5 and retain the provenance qualification above.")
  writeLines(handoff, file.path(tmp, "DISSERTATION_CODEX_HANDOFF.md"))

  files <- list.files(tmp, recursive = TRUE, full.names = TRUE)
  files <- files[file.info(files)$isdir %in% FALSE]
  inventory <- data.frame(relative_path = sub(paste0("^", tmp, "/"), "", files),
    size_bytes = file.info(files)$size,
    sha256 = vapply(files, app_sha256_file, character(1L)), stringsAsFactors = FALSE)
  inventory <- inventory[order(inventory$relative_path), ]
  app_write_csv(inventory, file.path(tmp, "transfer_inventory.csv"))
  writeLines("complete", file.path(tmp, "DONE"))
  app_joint_d73_uq_require(file.rename(tmp, output_root),
    "could not atomically publish the replay output")
  invisible(output_root)
}
