app_joint_fc_require <- function(value, message) {
  if (!isTRUE(value)) stop(message, call. = FALSE)
  invisible(TRUE)
}

app_joint_fc_read_csv <- function(path) {
  app_joint_fc_require(file.exists(path), paste("Missing CSV:", path))
  connection <- if (grepl("[.]gz$", path)) gzfile(path, open = "rt") else
    file(path, open = "rt")
  on.exit(close(connection), add = TRUE)
  utils::read.csv(connection, stringsAsFactors = FALSE, check.names = FALSE)
}

app_joint_fc_sha256 <- function(path) {
  app_joint_fc_require(file.exists(path), paste("Missing source artifact:", path))
  tolower(unname(tools::sha256sum(path)))
}

app_joint_fc_read_contract <- function(path) {
  tab <- app_joint_fc_read_csv(path)
  app_joint_fc_require(identical(names(tab), c("name", "value")) &&
    !anyDuplicated(tab$name), "Functional-coverage contract is malformed.")
  value <- function(name) {
    row <- tab[tab$name == name, , drop = FALSE]
    app_joint_fc_require(nrow(row) == 1L,
      sprintf("Functional-coverage contract lacks '%s'.", name))
    as.character(row$value[[1L]])
  }
  numbers <- function(name) as.numeric(strsplit(value(name), ";", fixed = TRUE)[[1L]])
  out <- list(table = tab, version = value("contract_version"),
    run_tag = value("run_tag"), nominal = as.numeric(value("nominal_coverage")),
    lower = as.numeric(value("credible_interval_lower")),
    upper = as.numeric(value("credible_interval_upper")),
    primary_window = as.integer(value("primary_rolling_window")),
    rolling_windows = as.integer(numbers("rolling_windows")),
    origins = as.integer(value("forecast_origins")),
    horizons = as.integer(value("forecast_horizons")),
    tau = numbers("quantile_grid"), weights = numbers("trapezoidal_weights"),
    functional_target = value("functional_target"),
    fit_truth_contract = value("fit_truth_contract"),
    forecast_truth_contract = value("forecast_truth_contract"),
    pointwise_band_contract = value("pointwise_band_contract"),
    pooled_contract = value("pooled_contract"),
    simultaneous_band_claim = app_as_bool_vec(value("simultaneous_band_claim")),
    rolling_interval_contract = value("rolling_interval_contract"),
    model_refit_required = app_as_bool_vec(value("model_refit_required")),
    selection_forbidden = app_as_bool_vec(value("selection_or_promotion_use_forbidden")),
    article_assets_modified = app_as_bool_vec(value("article_assets_modified")))
  app_joint_fc_require(identical(out$version, "joint_qdesn_functional_coverage_v1") &&
    identical(out$tau, c(.05, .10, .25, .50, .75, .90, .95)) &&
    identical(out$weights, c(.025, .100, .200, .250, .200, .100, .025)) &&
    out$nominal == .95 && out$lower == .025 && out$upper == .975 &&
    out$origins == 33L && out$horizons == 30L &&
    !out$simultaneous_band_claim && !out$model_refit_required &&
    out$selection_forbidden && !out$article_assets_modified,
    "Functional-coverage scientific contract is invalid.")
  out
}

app_joint_fc_read_registry <- function(path,
    runtime_parent = "/data/jaguir26/local/src") {
  registry <- app_joint_fc_read_csv(path)
  required <- c("scenario_id", "scenario_label", "scenario_order",
    "mq_packet_kind", "mq_status", "mq_runtime_locator", "mq_runtime_relative",
    "mq_source_branch", "mq_source_head", "rnnc_status", "rnnc_runtime_locator",
    "rnnc_runtime_relative", "rnnc_source_branch", "rnnc_source_head")
  app_joint_fc_require(identical(names(registry), required) &&
    nrow(registry) == 8L && !anyDuplicated(registry$scenario_id) &&
    identical(as.integer(registry$scenario_order), 1:8),
    "Functional-coverage source registry is malformed.")
  app_joint_fc_require(all(registry$mq_status %in%
      c("complete", "pending_final_packet")) &&
    all(registry$rnnc_status == "complete") &&
    all(registry$mq_packet_kind %in% c("standard", "persistent_replay")),
    "Functional-coverage source statuses are invalid.")
  build_root <- function(locator, relative, status) {
    if (status != "complete") return(NA_character_)
    normalizePath(file.path(runtime_parent, locator, relative), mustWork = TRUE)
  }
  registry$mq_root <- mapply(build_root, registry$mq_runtime_locator,
    registry$mq_runtime_relative, registry$mq_status, USE.NAMES = FALSE)
  registry$rnnc_root <- mapply(build_root, registry$rnnc_runtime_locator,
    registry$rnnc_runtime_relative, registry$rnnc_status, USE.NAMES = FALSE)
  registry
}

app_joint_fc_model_label <- function(model_id, inference_method = NULL) {
  labels <- c(independent_qdesn_rhs = "Independent AL",
    joint_qdesn_rhs = "Joint AL",
    independent_exqdesn_rhs = "Independent exAL",
    joint_exqdesn_rhs = "Joint exAL", rnnc = "RNNC")
  label <- unname(labels[[model_id]])
  if (is.null(label)) label <- model_id
  if (!is.null(inference_method) && model_id != "rnnc") {
    paste(label, toupper(inference_method))
  } else label
}

app_joint_fc_pava <- function(y) {
  y <- as.numeric(y); n <- length(y)
  app_joint_fc_require(n > 0L && all(is.finite(y)),
    "PAVA input must be finite and nonempty.")
  level <- weight <- numeric(n); first <- last <- integer(n); blocks <- 0L
  for (i in seq_len(n)) {
    blocks <- blocks + 1L
    level[[blocks]] <- y[[i]]; weight[[blocks]] <- 1
    first[[blocks]] <- i; last[[blocks]] <- i
    while (blocks > 1L && level[[blocks - 1L]] > level[[blocks]]) {
      total_weight <- weight[[blocks - 1L]] + weight[[blocks]]
      level[[blocks - 1L]] <- (weight[[blocks - 1L]] * level[[blocks - 1L]] +
        weight[[blocks]] * level[[blocks]]) / total_weight
      weight[[blocks - 1L]] <- total_weight
      last[[blocks - 1L]] <- last[[blocks]]
      blocks <- blocks - 1L
    }
  }
  output <- numeric(n)
  for (block in seq_len(blocks)) {
    output[first[[block]]:last[[block]]] <- level[[block]]
  }
  output
}

app_joint_fc_contract_array <- function(values, tau) {
  app_joint_fc_require(length(dim(values)) == 3L &&
    dim(values)[[2L]] == length(tau) && all(is.finite(values)),
    "Quantile action array is malformed.")
  for (draw in seq_len(dim(values)[[3L]])) {
    current <- values[, , draw, drop = FALSE][, , 1L]
    crossed <- rowSums(current[, -ncol(current), drop = FALSE] >
      current[, -1L, drop = FALSE]) > 0L
    if (any(crossed)) {
      current[crossed, ] <- t(apply(current[crossed, , drop = FALSE], 1L,
        app_joint_fc_pava))
    }
    values[, , draw] <- current
  }
  values
}

app_joint_fc_fit_actions <- function(z, beta, alpha, tau) {
  z <- as.matrix(z); beta <- as.matrix(beta); alpha <- as.matrix(alpha)
  p <- ncol(z); K <- length(tau); S <- nrow(beta)
  app_joint_fc_require(ncol(beta) == p * K && nrow(alpha) == S &&
    ncol(alpha) == K, "Posterior coefficient dimensions do not match the design.")
  output <- array(NA_real_, c(nrow(z), K, S))
  for (k in seq_len(K)) {
    columns <- seq.int((k - 1L) * p + 1L, k * p)
    output[, k, ] <- sweep(z %*% t(beta[, columns, drop = FALSE]), 2L,
      alpha[, k], "+")
  }
  app_joint_fc_contract_array(output, tau)
}

app_joint_fc_point_summary <- function(draws, truth, tau, row_meta, contract) {
  draws <- as.array(draws); truth <- as.matrix(truth)
  app_joint_fc_require(length(dim(draws)) == 3L &&
    identical(as.integer(dim(draws)[1:2]), as.integer(dim(truth))) &&
    ncol(truth) == length(tau) && nrow(row_meta) == nrow(truth) &&
    all(is.finite(draws)) && all(is.finite(truth)),
    "Posterior actions, truth, or row metadata are not aligned.")
  rows <- lapply(seq_along(tau), function(k) {
    values <- draws[, k, , drop = FALSE]
    dim(values) <- c(dim(draws)[[1L]], dim(draws)[[3L]])
    intervals <- matrixStats::rowQuantiles(values,
      probs = c(contract$lower, .5, contract$upper), na.rm = FALSE)
    lower <- intervals[, 1L]; upper <- intervals[, 3L]
    target <- truth[, k]
    cbind(data.frame(row = seq_len(nrow(values)), tau = tau[[k]],
      posterior_mean = rowMeans(values), posterior_median = intervals[, 2L],
      lower_95 = lower, upper_95 = upper, band_width = upper - lower,
      true_quantile = target,
      covered_95 = target >= lower & target <= upper,
      lower_miss = target < lower, upper_miss = target > upper,
      stringsAsFactors = FALSE), row_meta)
  })
  do.call(rbind, rows)
}

app_joint_fc_tau_summary <- function(points, contract) {
  rows <- lapply(sort(unique(points$tau)), function(tau) {
    x <- points[points$tau == tau, , drop = FALSE]
    coverage <- mean(x$covered_95)
    data.frame(level_type = "tau", tau = tau, n_time = nrow(x),
      n_point_tau = nrow(x), nominal_coverage = contract$nominal,
      coverage_95 = coverage, calibration_error = coverage - contract$nominal,
      absolute_calibration_error = abs(coverage - contract$nominal),
      mean_band_width = mean(x$band_width),
      median_band_width = stats::median(x$band_width),
      lower_miss_rate = mean(x$lower_miss),
      upper_miss_rate = mean(x$upper_miss), stringsAsFactors = FALSE)
  })
  do.call(rbind, rows)
}

app_joint_fc_pooled_summary <- function(points, tau, weights, contract) {
  by_tau <- app_joint_fc_tau_summary(points, contract)
  normalized <- weights / sum(weights)
  tau_weight <- normalized[match(points$tau, tau)]
  summarize <- function(type, point_weights, interpretation) {
    point_weights <- point_weights / sum(point_weights)
    coverage <- sum(point_weights * points$covered_95)
    data.frame(level_type = type, tau = NA_real_,
      n_time = length(unique(points$row)), n_point_tau = nrow(points),
      nominal_coverage = contract$nominal, coverage_95 = coverage,
      calibration_error = coverage - contract$nominal,
      absolute_calibration_error = abs(coverage - contract$nominal),
      mean_band_width = sum(point_weights * points$band_width),
      median_band_width = stats::median(points$band_width),
      lower_miss_rate = sum(point_weights * points$lower_miss),
      upper_miss_rate = sum(point_weights * points$upper_miss),
      worst_tau_coverage = min(by_tau$coverage_95),
      mean_absolute_tau_calibration_error =
        mean(by_tau$absolute_calibration_error),
      pooling_interpretation = interpretation, stringsAsFactors = FALSE)
  }
  rbind(summarize("pooled_equal_tau", rep(1, nrow(points)),
      "Equal-cell descriptive aggregation of marginal pointwise bands."),
    summarize("pooled_acrps_weighted", tau_weight,
      "Trapezoid-weighted descriptive aggregation of marginal pointwise bands."))
}

app_joint_fc_roll_mean <- function(x, window) {
  n <- length(x); output <- rep(NA_real_, n)
  if (window > n) return(output)
  cumulative <- c(0, cumsum(as.numeric(x)))
  output[seq.int(window, n)] <-
    (cumulative[seq.int(window + 1L, n + 1L)] -
      cumulative[seq_len(n - window + 1L)]) / window
  output
}

app_joint_fc_rolling_summary <- function(points, tau, weights, windows,
    row_meta_names) {
  base_meta <- unique(points[c("row", row_meta_names)])
  base_meta <- base_meta[order(base_meta$row), , drop = FALSE]
  normalized <- weights / sum(weights)
  blocks <- list()
  add_level <- function(level_type, level_tau, hit, width) {
    for (window in windows) {
      frame <- base_meta
      frame$level_type <- level_type; frame$tau <- level_tau
      frame$window <- window
      frame$rolling_coverage_95 <- app_joint_fc_roll_mean(hit, window)
      frame$rolling_mean_band_width <- app_joint_fc_roll_mean(width, window)
      frame$coverage_interval_type <- "none_descriptive_rate"
      blocks[[length(blocks) + 1L]] <<- frame
    }
  }
  for (k in seq_along(tau)) {
    x <- points[points$tau == tau[[k]], , drop = FALSE]
    x <- x[order(x$row), , drop = FALSE]
    add_level("tau", tau[[k]], x$covered_95, x$band_width)
  }
  hit_matrix <- width_matrix <- matrix(NA_real_, nrow(base_meta), length(tau))
  for (k in seq_along(tau)) {
    x <- points[points$tau == tau[[k]], , drop = FALSE]
    x <- x[match(base_meta$row, x$row), , drop = FALSE]
    hit_matrix[, k] <- x$covered_95; width_matrix[, k] <- x$band_width
  }
  add_level("pooled_equal_tau", NA_real_, rowMeans(hit_matrix),
    rowMeans(width_matrix))
  add_level("pooled_acrps_weighted", NA_real_,
    as.numeric(hit_matrix %*% normalized),
    as.numeric(width_matrix %*% normalized))
  do.call(rbind, blocks)
}

app_joint_fc_grouped_forecast <- function(points, tau, weights, group_name,
    contract) {
  app_joint_fc_require(group_name %in% names(points),
    paste("Forecast points lack", group_name))
  groups <- sort(unique(points[[group_name]])); normalized <- weights / sum(weights)
  rows <- list()
  for (group in groups) {
    block <- points[points[[group_name]] == group, , drop = FALSE]
    for (k in seq_along(tau)) {
      x <- block[block$tau == tau[[k]], , drop = FALSE]
      rows[[length(rows) + 1L]] <- data.frame(group_type = group_name,
        group_value = group, level_type = "tau", tau = tau[[k]],
        n_point_tau = nrow(x), coverage_95 = mean(x$covered_95),
        mean_band_width = mean(x$band_width), stringsAsFactors = FALSE)
    }
    hit <- matrix(NA_real_, nrow = length(unique(block$row)), ncol = length(tau))
    width <- hit
    base_rows <- sort(unique(block$row))
    for (k in seq_along(tau)) {
      x <- block[block$tau == tau[[k]], , drop = FALSE]
      x <- x[match(base_rows, x$row), , drop = FALSE]
      hit[, k] <- x$covered_95; width[, k] <- x$band_width
    }
    rows[[length(rows) + 1L]] <- data.frame(group_type = group_name,
      group_value = group, level_type = "pooled_equal_tau", tau = NA_real_,
      n_point_tau = length(hit), coverage_95 = mean(hit),
      mean_band_width = mean(width), stringsAsFactors = FALSE)
    rows[[length(rows) + 1L]] <- data.frame(group_type = group_name,
      group_value = group, level_type = "pooled_acrps_weighted", tau = NA_real_,
      n_point_tau = length(hit), coverage_95 =
        mean(as.numeric(hit %*% normalized)), mean_band_width =
        mean(as.numeric(width %*% normalized)), stringsAsFactors = FALSE)
  }
  out <- do.call(rbind, rows)
  out$nominal_coverage <- contract$nominal
  out$calibration_error <- out$coverage_95 - contract$nominal
  out
}

app_joint_fc_cell_metadata <- function(scenario, model_id, fit_structure,
    likelihood_family, inference_method) {
  model_class <- if (model_id == "rnnc") "rnnc" else if (
    fit_structure == "independent") "single_quantile" else "multi_quantile"
  data.frame(scenario_id = scenario$scenario_id,
    scenario_label = scenario$scenario_label,
    scenario_order = scenario$scenario_order, model_id = model_id,
    model_label = app_joint_fc_model_label(model_id),
    fit_structure = fit_structure, likelihood_family = likelihood_family,
    inference_method = inference_method, model_class = model_class,
    stringsAsFactors = FALSE)
}

app_joint_fc_add_metadata <- function(frame, metadata, scope) {
  out <- cbind(metadata[rep(1L, nrow(frame)), , drop = FALSE],
    data.frame(scope = scope, stringsAsFactors = FALSE), frame)
  rownames(out) <- NULL
  out
}

app_joint_fc_evaluate_cell <- function(fit_draws, forecast_draws, fit_truth,
    forecast_truth, tau, weights, fit_meta, forecast_meta, metadata, contract) {
  fit_points <- app_joint_fc_point_summary(fit_draws, fit_truth, tau,
    fit_meta, contract)
  forecast_points <- app_joint_fc_point_summary(forecast_draws, forecast_truth,
    tau, forecast_meta, contract)
  summarize <- function(points, scope) {
    by_tau <- app_joint_fc_tau_summary(points, contract)
    pooled <- app_joint_fc_pooled_summary(points, tau, weights, contract)
    pooled$pooling_interpretation <- if (metadata$model_class == "single_quantile") {
      paste(pooled$pooling_interpretation,
        "The component bands arise from separately fitted single-quantile models.")
    } else paste(pooled$pooling_interpretation,
      "This is not a simultaneous 95% quantile-function band.")
    by_tau$worst_tau_coverage <- NA_real_
    by_tau$mean_absolute_tau_calibration_error <- NA_real_
    by_tau$pooling_interpretation <- "Marginal per-quantile pointwise coverage."
    app_joint_fc_add_metadata(rbind(by_tau, pooled), metadata, scope)
  }
  fit_row_names <- intersect(c("full_time_index", "role", "role_index"),
    names(fit_meta))
  forecast_row_names <- intersect(c("full_time_index", "origin_index", "horizon"),
    names(forecast_meta))
  aggregate <- rbind(summarize(fit_points, "fit"),
    summarize(forecast_points, "forecast"))
  rolling <- app_bind_rows_fill(list(
    app_joint_fc_add_metadata(app_joint_fc_rolling_summary(fit_points, tau,
      weights, contract$rolling_windows, fit_row_names), metadata, "fit"),
    app_joint_fc_add_metadata(app_joint_fc_rolling_summary(forecast_points,
      tau, weights, contract$rolling_windows, forecast_row_names), metadata,
      "forecast")))
  horizon <- app_joint_fc_add_metadata(app_joint_fc_grouped_forecast(
    forecast_points, tau, weights, "horizon", contract), metadata, "forecast")
  origin <- app_joint_fc_add_metadata(app_joint_fc_grouped_forecast(
    forecast_points, tau, weights, "origin_index", contract), metadata,
    "forecast")
  list(aggregate = aggregate, rolling = rolling, horizon = horizon,
    origin = origin, fit_points = fit_points, forecast_points = forecast_points)
}

app_joint_fc_standard_mcmc_draws <- function(root, row, design,
    posterior_draws) {
  plan <- app_joint_fc_read_csv(file.path(root, "mcmc_plan.csv"))
  jobs <- plan[plan$model_id == row$model_id[[1L]], , drop = FALSE]
  jobs <- jobs[order(jobs$chain_id), , drop = FALSE]
  app_joint_fc_require(nrow(jobs) == 3L && posterior_draws %% nrow(jobs) == 0L,
    "Standard MCMC score allocation is malformed.")
  per_chain <- posterior_draws %/% nrow(jobs)
  source_paths <- file.path(root, "mcmc_workers",
    sprintf("worker_%04d", jobs$worker_id), "posterior_draws.csv.gz")
  blocks <- lapply(seq_len(nrow(jobs)), function(i) {
    worker <- file.path(root, "mcmc_workers",
      sprintf("worker_%04d", jobs$worker_id[[i]]))
    draws <- app_joint_fc_read_csv(file.path(worker, "posterior_draws.csv.gz"))
    selected <- app_joint_qdesn_postscore_even_indices(nrow(draws), per_chain)
    beta <- app_joint_recursive_select_block(draws, "beta")[selected, , drop = FALSE]
    alpha <- app_joint_recursive_select_block(draws, "alpha")[selected, , drop = FALSE]
    if (row$fit_structure[[1L]] == "independent") {
      coupled <- app_joint_recursive_couple_independent(beta, alpha,
        ncol(design$Z), row$product_seed[[1L]] + 1009L * i)
      beta <- coupled$beta; alpha <- coupled$alpha
    }
    list(beta = beta, alpha = alpha)
  })
  list(beta = do.call(rbind, lapply(blocks, `[[`, "beta")),
    alpha = do.call(rbind, lapply(blocks, `[[`, "alpha")),
    source_paths = source_paths)
}

app_joint_fc_standard_cells <- function(root, scenario, contract) {
  required <- file.path(root, c("design.rds", "oracle_bank.rds", "vb_packet.rds",
    "score_plan.csv", "mcmc_plan.csv", "final_score_summary.csv"))
  app_joint_fc_require(all(file.exists(required)),
    sprintf("Standard MQ packet is incomplete for %s.", scenario$scenario_id))
  design <- readRDS(file.path(root, "design.rds"))
  oracle <- readRDS(file.path(root, "oracle_bank.rds"))
  packet <- readRDS(file.path(root, "vb_packet.rds"))
  score_plan <- app_joint_fc_read_csv(file.path(root, "score_plan.csv"))
  app_joint_fc_require(nrow(score_plan) == 8L &&
    !anyDuplicated(score_plan[, c("model_id", "inference_method")]) &&
    identical(as.numeric(design$tau), contract$tau) &&
    identical(as.numeric(oracle$tau), contract$tau),
    "Standard MQ packet violates the coverage contract.")
  train <- design$train_local %||% design$fit_local
  fit_meta <- design$row_meta[train, , drop = FALSE]
  forecast_meta <- as.data.frame(design$forecast_map)
  cells <- lapply(seq_len(nrow(score_plan)), function(i) {
    row <- score_plan[i, , drop = FALSE]
    worker <- file.path(root, "score_workers",
      sprintf("worker_%04d", row$worker_id[[1L]]))
    action_path <- file.path(worker, "posterior_quantile_action.rds")
    app_joint_fc_require(file.exists(action_path),
      paste("Missing posterior quantile action:", action_path))
    forecast_draws <- readRDS(action_path)
    draws <- if (row$inference_method[[1L]] == "vb") {
      out <- app_joint_swscore_vb_draws(packet, row$model_id[[1L]],
        dim(forecast_draws)[[3L]], row$draw_seed[[1L]])
      out$source_paths <- file.path(root, "vb_packet.rds")
      out
    } else app_joint_fc_standard_mcmc_draws(root, row, design,
      dim(forecast_draws)[[3L]])
    fit_draws <- app_joint_fc_fit_actions(design$Z[train, , drop = FALSE],
      draws$beta, draws$alpha, contract$tau)
    list(model_id = row$model_id[[1L]],
      fit_structure = row$fit_structure[[1L]],
      likelihood_family = row$likelihood_family[[1L]],
      inference_method = row$inference_method[[1L]],
      fit_draws = fit_draws, forecast_draws = forecast_draws,
      action_path = action_path, draw_source_paths = draws$source_paths)
  })
  list(cells = cells, tau = contract$tau, weights = contract$weights,
    fit_truth = as.matrix(design$true_q[train, , drop = FALSE]),
    forecast_truth = as.matrix(oracle$true_q), fit_meta = fit_meta,
    forecast_meta = forecast_meta, design = design,
    source_paths = unique(c(required,
      vapply(cells, `[[`, character(1L), "action_path"),
      unlist(lapply(cells, `[[`, "draw_source_paths"), use.names = FALSE))))
}

app_joint_fc_copy_replay <- function(source, destination) {
  app_joint_fc_require(file.exists(source), paste("Missing replay:", source))
  app_ensure_dir(dirname(destination))
  if (!file.exists(destination) || app_joint_fc_sha256(source) !=
      app_joint_fc_sha256(destination)) {
    app_joint_fc_require(file.copy(source, destination, overwrite = TRUE),
      paste("Could not copy replay:", source))
  }
  app_joint_fc_require(app_joint_fc_sha256(source) == app_joint_fc_sha256(destination),
    "Copied replay hash does not match its source.")
  destination
}

app_joint_fc_persistent_replay <- function(root, row, contract, replay_dir,
    existing_mcmc_replay_root = NULL) {
  parent <- dirname(root)
  frozen <- app_joint_ptoa_read_contract(file.path(parent, "frozen_contract.csv"))
  output <- file.path(replay_dir, paste0("persistent_heavy_tail__",
    row$model_id[[1L]], "__", row$inference_method[[1L]],
    "__posterior_quantile_action.rds"))
  receipt <- sub("[.]rds$", "_receipt.csv", output)
  if (file.exists(output) && file.exists(receipt)) return(output)
  app_ensure_dir(replay_dir)
  if (row$inference_method[[1L]] == "mcmc" &&
      !is.null(existing_mcmc_replay_root)) {
    source <- file.path(existing_mcmc_replay_root, paste0(
      "persistent_heavy_tail__", row$model_id[[1L]],
      "__posterior_quantile_action.rds"))
    if (file.exists(source)) {
      app_joint_fc_copy_replay(source, output)
      receipt_row <- data.frame(scenario_id = "persistent_heavy_tail",
        model_id = row$model_id, inference_method = row$inference_method,
        replay_mode = "verified_existing_mcmc_replay",
        source_path = source, source_sha256 = app_joint_fc_sha256(source),
        output_sha256 = app_joint_fc_sha256(output), model_refit = FALSE,
        stringsAsFactors = FALSE)
      app_write_csv(receipt_row, receipt)
      return(output)
    }
  }
  context <- readRDS(file.path(root, "context.rds"))
  draws <- if (row$inference_method[[1L]] == "vb") {
    packet <- readRDS(file.path(root, "vb_workers", "worker_00001",
      "vb_packet.rds"))
    app_joint_ptoa_vb_draws(packet, row$model_id[[1L]], frozen,
      row$draw_seed[[1L]])
  } else app_joint_ptoa_mcmc_draws(parent, row, frozen)
  set.seed(as.integer(row$uniform_seed[[1L]]))
  uniforms <- matrix(runif(frozen$posterior_particles * frozen$final_score_rows),
    nrow = frozen$posterior_particles)
  report_uniforms <- (seq_len(frozen$final_report_uniforms) - .5) /
    frozen$final_report_uniforms
  forecast <- app_joint_qmix_particle_forecast(context$design, context$fixture,
    context$candidate, draws$beta, draws$alpha, uniforms, frozen$inner_paths,
    frozen$tail_rule, report_uniforms, frozen$tail_cap_multiplier)
  app_joint_fc_require(identical(dim(forecast$posterior_q),
    c(frozen$final_score_rows, length(frozen$tau), frozen$posterior_draws)),
    "Persistent replay dimensions violate the frozen contract.")
  saveRDS(forecast$posterior_q, output, version = 3L, compress = "xz")
  receipt_row <- data.frame(scenario_id = "persistent_heavy_tail",
    model_id = row$model_id, inference_method = row$inference_method,
    replay_mode = "deterministic_forecast_only_replay",
    score_worker_id = row$worker_id, draw_seed = row$draw_seed,
    uniform_seed = row$uniform_seed, product_seed = row$product_seed,
    output_sha256 = app_joint_fc_sha256(output), model_refit = FALSE,
    stringsAsFactors = FALSE)
  app_write_csv(receipt_row, receipt)
  output
}

app_joint_fc_persistent_cells <- function(root, scenario, contract, replay_dir,
    existing_mcmc_replay_root = NULL) {
  parent <- dirname(root)
  frozen <- app_joint_ptoa_read_contract(file.path(parent, "frozen_contract.csv"))
  context_path <- file.path(root, "context.rds")
  score_plan_path <- file.path(root, "score_plan.csv")
  app_joint_fc_require(all(file.exists(c(context_path, score_plan_path))),
    "Persistent MQ packet is incomplete.")
  context <- readRDS(context_path); design <- context$design
  score_plan <- app_joint_fc_read_csv(score_plan_path)
  app_joint_fc_require(nrow(score_plan) == 8L &&
    identical(as.numeric(frozen$tau), contract$tau),
    "Persistent MQ score plan violates the coverage contract.")
  train <- design$train_local %||% design$fit_local
  cells <- lapply(seq_len(nrow(score_plan)), function(i) {
    row <- score_plan[i, , drop = FALSE]
    action_path <- app_joint_fc_persistent_replay(root = root,
      row = row, contract = contract, replay_dir = replay_dir,
      existing_mcmc_replay_root = existing_mcmc_replay_root)
    forecast_draws <- readRDS(action_path)
    draws <- if (row$inference_method[[1L]] == "vb") {
      packet <- readRDS(file.path(root, "vb_workers", "worker_00001",
        "vb_packet.rds"))
      app_joint_ptoa_vb_draws(packet, row$model_id[[1L]], frozen,
        row$draw_seed[[1L]])
    } else app_joint_ptoa_mcmc_draws(parent, row, frozen)
    list(model_id = row$model_id[[1L]],
      fit_structure = row$fit_structure[[1L]],
      likelihood_family = row$likelihood_family[[1L]],
      inference_method = row$inference_method[[1L]],
      fit_draws = app_joint_fc_fit_actions(
        design$Z[train, , drop = FALSE], draws$beta, draws$alpha, contract$tau),
      forecast_draws = forecast_draws, action_path = action_path)
  })
  first_paths <- app_joint_fc_read_csv(file.path(root, "score_workers",
    sprintf("worker_%05d", score_plan$worker_id[[1L]]), "canonical_paths.csv.gz"))
  forecast_context <- app_joint_exal_diag_path_context(first_paths,
    cells[[1L]]$forecast_draws)
  mcmc_plan_path <- file.path(root, "mcmc_plan.csv")
  mcmc_plan <- app_joint_fc_read_csv(mcmc_plan_path)
  mcmc_draw_paths <- file.path(root, "mcmc_workers",
    sprintf("worker_%05d", mcmc_plan$worker_id), "posterior_draws.csv.gz")
  vb_packet_path <- file.path(root, "vb_workers", "worker_00001",
    "vb_packet.rds")
  app_joint_fc_require(all(file.exists(c(mcmc_draw_paths, vb_packet_path))),
    "Persistent posterior source artifacts are incomplete.")
  list(cells = cells, tau = contract$tau, weights = contract$weights,
    fit_truth = as.matrix(design$true_q[train, , drop = FALSE]),
    forecast_truth = forecast_context$truth,
    fit_meta = design$row_meta[train, , drop = FALSE],
    forecast_meta = forecast_context$row_meta, design = design,
    source_paths = unique(c(file.path(parent, "frozen_contract.csv"),
      context_path, score_plan_path, mcmc_plan_path, vb_packet_path,
      mcmc_draw_paths,
      vapply(cells, `[[`, character(1L), "action_path"))))
}

app_joint_fc_rnnc_sources <- function(root, require_oracle = FALSE) {
  action_path <- file.path(root, "posterior_quantile_actions.rds")
  design_path <- file.path(root, "protected_design.rds")
  oracle_path <- file.path(root, "protected_oracle.rds")
  metadata_path <- character()
  if (!file.exists(design_path)) {
    metadata_path <- file.path(root, "runtime_metadata.rds")
    app_joint_fc_require(file.exists(metadata_path),
      "RNNC packet lacks both a protected design and runtime source metadata.")
    metadata <- readRDS(metadata_path)
    sources <- metadata$final_source
    app_joint_fc_require(is.data.frame(sources) &&
      all(c("source_id", "path", "sha256") %in% names(sources)),
      "RNNC runtime source metadata is malformed.")
    resolve <- function(source_id) {
      row <- sources[sources$source_id == source_id, , drop = FALSE]
      app_joint_fc_require(nrow(row) == 1L && file.exists(row$path[[1L]]) &&
        identical(tolower(app_joint_fc_sha256(row$path[[1L]])),
          tolower(row$sha256[[1L]])),
        paste("RNNC runtime source receipt failed for", source_id))
      normalizePath(row$path[[1L]])
    }
    design_path <- resolve("final_design")
    oracle_rows <- sources[sources$source_id == "final_oracle", , drop = FALSE]
    if (nrow(oracle_rows)) oracle_path <- resolve("final_oracle")
  }
  app_joint_fc_require(all(file.exists(c(action_path, design_path))) &&
    (!require_oracle || file.exists(oracle_path)),
    "RNNC posterior action, design, or required oracle source is incomplete.")
  list(action_path = action_path, design_path = design_path,
    oracle_path = oracle_path, metadata_path = metadata_path)
}

app_joint_fc_rnnc_cell <- function(root, scenario, contract,
    matched_forecast_truth = NULL, matched_forecast_meta = NULL) {
  sources <- app_joint_fc_rnnc_sources(root,
    require_oracle = is.null(matched_forecast_truth))
  action_path <- sources$action_path
  design_path <- sources$design_path
  oracle_path <- sources$oracle_path
  actions <- readRDS(action_path); design <- readRDS(design_path)
  app_joint_fc_require(identical(as.numeric(actions$tau), contract$tau) &&
    identical(as.numeric(design$tau), contract$tau),
    "RNNC quantile grid violates the coverage contract.")
  fit_truth <- as.matrix(design$true_q[design$fit_local, , drop = FALSE])
  fit_time <- if (!is.null(design$retained_full_time_index)) {
    design$retained_full_time_index[design$fit_local]
  } else {
    app_joint_fc_require(is.data.frame(design$row_meta) &&
      "full_time_index" %in% names(design$row_meta),
      "RNNC source design lacks fit-time provenance.")
    design$row_meta$full_time_index[design$fit_local]
  }
  fit_meta <- data.frame(full_time_index =
      fit_time,
    role = "fit", role_index = seq_along(design$fit_local),
    stringsAsFactors = FALSE)
  if (is.null(matched_forecast_truth)) {
    app_joint_fc_require(file.exists(oracle_path),
      "RNNC packet lacks its protected forecast oracle.")
    oracle <- readRDS(oracle_path)
    forecast_truth <- as.matrix(oracle$true_q)
    forecast_meta <- as.data.frame(design$forecast_map)
    oracle_source <- oracle_path
  } else {
    forecast_truth <- as.matrix(matched_forecast_truth)
    forecast_meta <- as.data.frame(matched_forecast_meta)
    app_joint_fc_require(identical(names(as.data.frame(design$forecast_map)),
        names(forecast_meta)) && isTRUE(all.equal(
          unname(as.matrix(design$forecast_map)),
          unname(as.matrix(forecast_meta)), tolerance = 0)),
      "RNNC and MQ forecast maps are not identical.")
    oracle_source <- character()
  }
  app_joint_fc_require(identical(as.integer(dim(actions$fit_q)[1:2]),
      as.integer(dim(fit_truth))) &&
    identical(as.integer(dim(actions$forecast_q)[1:2]),
      as.integer(dim(forecast_truth))),
    "RNNC posterior actions and DGP truths are not aligned.")
  list(cell = list(model_id = "rnnc", fit_structure = "joint",
      likelihood_family = "RNNC", inference_method = "rnnc_posterior",
      fit_draws = actions$fit_q, forecast_draws = actions$forecast_q,
      action_path = action_path), fit_truth = fit_truth,
    forecast_truth = forecast_truth, fit_meta = fit_meta,
    forecast_meta = forecast_meta,
    source_paths = c(action_path, design_path, oracle_source,
      sources$metadata_path))
}

app_joint_fc_write_gzip_csv <- function(x, path) {
  app_ensure_dir(dirname(path))
  temporary <- paste0(path, ".tmp_", Sys.getpid())
  connection <- gzfile(temporary, open = "wt")
  on.exit({
    try(close(connection), silent = TRUE)
    if (file.exists(temporary)) unlink(temporary, force = TRUE)
  }, add = TRUE)
  utils::write.csv(x, connection, row.names = FALSE, na = "")
  close(connection)
  app_joint_fc_require(file.rename(temporary, path),
    paste("Could not finalize gzip CSV:", path))
  path
}

app_joint_fc_source_inventory <- function(paths, scenario_id, source_family) {
  paths <- unique(paths[nzchar(paths) & file.exists(paths)])
  data.frame(scenario_id = scenario_id, source_family = source_family,
    source_path = normalizePath(paths), size_bytes = file.info(paths)$size,
    sha256 = vapply(paths, app_joint_fc_sha256, character(1L)),
    stringsAsFactors = FALSE)
}

app_joint_fc_output_manifest <- function(output_dir,
    filename = "output_manifest.csv") {
  files <- list.files(output_dir, recursive = TRUE, full.names = TRUE,
    all.files = FALSE)
  files <- files[file.info(files)$isdir %in% FALSE]
  files <- files[basename(files) != filename]
  data.frame(relative_path = substring(normalizePath(files),
      nchar(normalizePath(output_dir)) + 2L),
    size_bytes = file.info(files)$size,
    sha256 = vapply(files, app_joint_fc_sha256, character(1L)),
    stringsAsFactors = FALSE)
}

app_joint_fc_model_order <- function() c("Independent AL", "Joint AL",
  "Independent exAL", "Joint exAL", "RNNC")

app_joint_fc_model_colors <- function() c("Independent AL" = "#0072B2",
  "Joint AL" = "#009E73", "Independent exAL" = "#D55E00",
  "Joint exAL" = "#CC79A7", "RNNC" = "#555555")

app_joint_fc_inference_label <- function(x) {
  labels <- c(vb = "VB", mcmc = "MCMC", rnnc_posterior = "RNNC posterior")
  factor(unname(labels[x]), levels = c("VB", "MCMC", "RNNC posterior"))
}

app_joint_fc_theme <- function(base_size = 9) {
  ggplot2::theme_bw(base_size = base_size, base_family = "sans") +
    ggplot2::theme(panel.grid.minor = ggplot2::element_blank(),
      panel.grid.major = ggplot2::element_line(color = "#E6E6E6", linewidth = .25),
      strip.background = ggplot2::element_rect(fill = "#F2F2F2", color = "#BDBDBD"),
      strip.text = ggplot2::element_text(face = "bold"),
      plot.title = ggplot2::element_text(face = "bold", size = base_size + 2),
      plot.subtitle = ggplot2::element_text(color = "#4D4D4D"),
      legend.position = "bottom", legend.box = "vertical")
}

app_joint_fc_prepare_plot_data <- function(x) {
  x$model_label <- factor(x$model_label, levels = app_joint_fc_model_order())
  x$inference_label <- app_joint_fc_inference_label(x$inference_method)
  x$method_label <- ifelse(x$model_id == "rnnc", "RNNC posterior",
    paste(as.character(x$model_label), as.character(x$inference_label)))
  method_levels <- c(paste(rep(app_joint_fc_model_order()[1:4], each = 2),
      rep(c("VB", "MCMC"), 4)), "RNNC posterior")
  x$method_label <- factor(x$method_label, levels = method_levels)
  x$scope <- factor(x$scope, levels = c("fit", "forecast"),
    labels = c("Training fit", "Recursive forecast"))
  x
}

app_joint_fc_heatmap_plot <- function(aggregate, scenario_label = NULL) {
  x <- aggregate[aggregate$level_type == "tau", , drop = FALSE]
  if (!is.null(scenario_label)) x <- x[x$scenario_label == scenario_label, , drop = FALSE]
  x <- app_joint_fc_prepare_plot_data(x)
  x$tau_label <- sprintf("%.2f", x$tau)
  ggplot2::ggplot(x, ggplot2::aes(tau_label, method_label,
      fill = calibration_error)) +
    ggplot2::geom_tile(color = "white", linewidth = .35) +
    ggplot2::geom_text(ggplot2::aes(label = sprintf("%.2f", coverage_95)),
      size = 2.35) +
    ggplot2::scale_fill_gradient2(low = "#B2182B", mid = "#F7F7F7",
      high = "#2166AC", midpoint = 0, limits = c(-.95, .05),
      oob = scales::squish, name = "Coverage - 0.95") +
    ggplot2::facet_grid(scope ~ scenario_label, scales = "free_y", space = "free_y") +
    ggplot2::labs(x = "Quantile level", y = NULL,
      title = if (is.null(scenario_label))
        "Pointwise 95% functional coverage by quantile" else
          paste("Pointwise 95% functional coverage:", scenario_label),
      subtitle = paste("Cells show the proportion of known DGP quantiles inside",
        "equal-tailed marginal posterior bands.")) +
    app_joint_fc_theme(8) +
    ggplot2::theme(axis.text.y = ggplot2::element_text(size = 6.8),
      legend.position = "bottom")
}

app_joint_fc_pooled_plot <- function(aggregate, scenario_label = NULL) {
  x <- aggregate[aggregate$level_type == "pooled_equal_tau", , drop = FALSE]
  if (!is.null(scenario_label)) x <- x[x$scenario_label == scenario_label, , drop = FALSE]
  x <- app_joint_fc_prepare_plot_data(x)
  ggplot2::ggplot(x, ggplot2::aes(coverage_95, method_label,
      color = scope, shape = scope)) +
    ggplot2::geom_vline(xintercept = .95, linetype = 2, color = "#555555") +
    ggplot2::geom_point(size = 2.2, position = ggplot2::position_dodge(width = .45)) +
    ggplot2::scale_color_manual(values = c("Training fit" = "#0072B2",
      "Recursive forecast" = "#D55E00")) +
    ggplot2::scale_x_continuous(limits = c(0, 1), breaks = seq(0, 1, .2)) +
    ggplot2::facet_wrap(~scenario_label, ncol = 2, scales = "free_y") +
    ggplot2::labs(x = "Equal-tau pooled marginal coverage", y = NULL,
      color = NULL, shape = NULL,
      title = if (is.null(scenario_label))
        "Pooled 95% functional coverage" else
          paste("Pooled 95% functional coverage:", scenario_label),
      subtitle = "The dashed line is 0.95; pooled marginal coverage is not simultaneous curve coverage.") +
    app_joint_fc_theme(8)
}

app_joint_fc_rolling_plot <- function(rolling, contract, scenario_label) {
  x <- rolling[rolling$scenario_label == scenario_label &
      rolling$window == contract$primary_window &
      rolling$level_type == "pooled_equal_tau" &
      is.finite(rolling$rolling_coverage_95), , drop = FALSE]
  x <- app_joint_fc_prepare_plot_data(x)
  ggplot2::ggplot(x, ggplot2::aes(full_time_index, rolling_coverage_95,
      color = model_label, linetype = inference_label)) +
    ggplot2::geom_hline(yintercept = .95, linetype = 3, color = "#555555") +
    ggplot2::geom_line(linewidth = .55, alpha = .9) +
    ggplot2::scale_color_manual(values = app_joint_fc_model_colors(), drop = FALSE) +
    ggplot2::scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, .2)) +
    ggplot2::facet_grid(scope ~ inference_label, scales = "free_x") +
    ggplot2::labs(x = "DGP time index", y = "Rolling coverage",
      color = "Model", linetype = "Inference",
      title = paste0(scenario_label, ": rolling 95% functional coverage"),
      subtitle = paste0("Trailing ", contract$primary_window,
        "-row descriptive coverage; no secondary credible band is asserted.")) +
    app_joint_fc_theme(8)
}

app_joint_fc_horizon_plot <- function(horizon, scenario_label) {
  x <- horizon[horizon$scenario_label == scenario_label &
      horizon$level_type == "pooled_equal_tau", , drop = FALSE]
  x <- app_joint_fc_prepare_plot_data(x)
  ggplot2::ggplot(x, ggplot2::aes(group_value, coverage_95,
      color = model_label, linetype = inference_label)) +
    ggplot2::geom_hline(yintercept = .95, linetype = 3, color = "#555555") +
    ggplot2::geom_line(linewidth = .65) + ggplot2::geom_point(size = .8) +
    ggplot2::scale_color_manual(values = app_joint_fc_model_colors(), drop = FALSE) +
    ggplot2::scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, .2)) +
    ggplot2::facet_wrap(~inference_label, ncol = 3) +
    ggplot2::labs(x = "Forecast horizon", y = "Coverage across origins",
      color = "Model", linetype = "Inference",
      title = paste0(scenario_label, ": 95% functional coverage by horizon"),
      subtitle = "Truth is the origin-marginal recursive multi-step DGP quantile.") +
    app_joint_fc_theme(8)
}

app_joint_fc_width_coverage_plot <- function(aggregate, scenario_label) {
  x <- aggregate[aggregate$scenario_label == scenario_label &
      aggregate$level_type == "tau", , drop = FALSE]
  x <- app_joint_fc_prepare_plot_data(x)
  ggplot2::ggplot(x, ggplot2::aes(mean_band_width, coverage_95,
      color = model_label, shape = inference_label)) +
    ggplot2::geom_hline(yintercept = .95, linetype = 3, color = "#555555") +
    ggplot2::geom_point(ggplot2::aes(size = tau), alpha = .85) +
    ggplot2::scale_color_manual(values = app_joint_fc_model_colors(), drop = FALSE) +
    ggplot2::scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, .2)) +
    ggplot2::scale_size_continuous(range = c(1.2, 3.2), name = "Quantile") +
    ggplot2::facet_wrap(~scope, scales = "free_x") +
    ggplot2::labs(x = "Mean 95% credible-band width", y = "Functional coverage",
      color = "Model", shape = "Inference",
      title = paste0(scenario_label, ": width-calibration tradeoff")) +
    app_joint_fc_theme(8)
}

app_joint_fc_title_page <- function(completion, contract) {
  lines <- c("Functional uncertainty calibration diagnostics",
    "Known DGP quantile paths inside marginal 95% posterior credible bands",
    sprintf("MQ packets available: %d / 8", sum(completion$mq_status == "complete")),
    sprintf("RNNC packets available: %d / 8", sum(completion$rnnc_status == "complete")),
    paste("Training target:", gsub("_", " ", contract$fit_truth_contract)),
    paste("Forecast target:", gsub("_", " ", contract$forecast_truth_contract)),
    "Pooled summaries aggregate marginal bands and are not simultaneous 95% bands.",
    "Rolling rates are descriptive; no second-stage credible band is claimed.",
    "Candidate supplementary output only; no model selection or article promotion.")
  grid::grid.newpage()
  grid::grid.text(lines[[1L]], y = .88,
    gp = grid::gpar(fontfamily = "sans", fontsize = 18, fontface = "bold"))
  grid::grid.text(paste(lines[-1L], collapse = "\n\n"), y = .46,
    gp = grid::gpar(fontfamily = "sans", fontsize = 10, lineheight = 1.15))
}

app_joint_fc_render_atlas <- function(output_dir, aggregate, rolling, horizon,
    completion, contract) {
  app_joint_fc_require(requireNamespace("ggplot2", quietly = TRUE) &&
    requireNamespace("scales", quietly = TRUE) &&
    requireNamespace("grid", quietly = TRUE),
    "Coverage atlas requires ggplot2, scales, and grid.")
  atlas <- file.path(output_dir, "joint_qdesn_functional_coverage_atlas.pdf")
  grDevices::cairo_pdf(atlas, width = 11, height = 8.5, onefile = TRUE,
    family = "sans", pointsize = 9)
  on.exit(grDevices::dev.off(), add = TRUE)
  app_joint_fc_title_page(completion, contract)
  for (scenario_label in unique(completion$scenario_label)) {
    if (scenario_label %in% aggregate$scenario_label) {
      print(app_joint_fc_heatmap_plot(aggregate, scenario_label))
      print(app_joint_fc_pooled_plot(aggregate, scenario_label))
      print(app_joint_fc_width_coverage_plot(aggregate, scenario_label))
      print(app_joint_fc_rolling_plot(rolling, contract, scenario_label))
      print(app_joint_fc_horizon_plot(horizon, scenario_label))
    }
  }
  grDevices::dev.off(); on.exit(NULL, add = FALSE)
  overview_heatmap <- file.path(output_dir,
    "joint_qdesn_functional_coverage_per_tau.pdf")
  ggplot2::ggsave(overview_heatmap, app_joint_fc_heatmap_plot(aggregate),
    width = 15, height = 9, units = "in", device = grDevices::cairo_pdf)
  pooled <- file.path(output_dir, "joint_qdesn_functional_coverage_pooled.pdf")
  ggplot2::ggsave(pooled, app_joint_fc_pooled_plot(aggregate), width = 11,
    height = 9, units = "in", device = grDevices::cairo_pdf)
  c(atlas = atlas, per_tau = overview_heatmap, pooled = pooled)
}
