app_ind_fc_require <- function(value, message) {
  if (!isTRUE(value)) stop(message, call. = FALSE)
  invisible(TRUE)
}

app_ind_fc_read_csv <- function(path) {
  app_ind_fc_require(file.exists(path), paste("Missing required CSV:", path))
  utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE)
}

app_ind_fc_sha256 <- function(path) {
  app_ind_fc_require(file.exists(path), paste("Missing hash input:", path))
  unname(tools::sha256sum(path))
}

app_ind_fc_read_contract <- function(path, repo_root = normalizePath(getwd())) {
  tab <- app_ind_fc_read_csv(path)
  app_ind_fc_require(all(c("name", "value") %in% names(tab)) &&
    !anyDuplicated(tab$name), "Single-quantile coverage contract is malformed.")
  value <- function(name) {
    out <- tab$value[tab$name == name]
    app_ind_fc_require(length(out) == 1L,
      sprintf("Single-quantile coverage contract lacks '%s'.", name))
    out[[1L]]
  }
  resolve <- function(path, root = repo_root) {
    if (grepl("^/", path)) path else file.path(root, path)
  }
  validation_root <- value("validation_root")
  out <- list(version = value("version"),
    nominal = as.numeric(value("nominal_coverage")),
    lower = as.numeric(value("lower_probability")),
    upper = as.numeric(value("upper_probability")),
    rolling_windows = as.integer(strsplit(value("rolling_windows"), ";",
      fixed = TRUE)[[1L]]),
    primary_window = as.integer(value("primary_rolling_window")),
    authority_summary = resolve(value("authority_summary")),
    validation_root = validation_root,
    imi_job_audit = resolve(value("imi_job_audit"), validation_root),
    imi_bundle_root = value("imi_bundle_root"),
    idol_request_root = resolve(value("idol_request_root"), validation_root),
    idol_runtime_jobs_root = value("idol_runtime_jobs_root"),
    rolling_runtime_root = value("rolling_runtime_root"),
    fit_band_contract = value("fit_band_contract"),
    mcmc_aggregation_contract = value("mcmc_aggregation_contract"),
    selection_contract = value("selection_contract"),
    refit_performed = value("refit_performed"),
    article_write_allowed = value("article_write_allowed"),
    selection_or_promotion_allowed = value("selection_or_promotion_allowed"),
    contract_path = normalizePath(path, mustWork = TRUE))
  app_ind_fc_require(identical(out$version,
      "single_quantile_functional_coverage_v1") &&
    out$nominal == .95 && out$lower == .025 && out$upper == .975 &&
    out$primary_window %in% out$rolling_windows &&
    identical(out$refit_performed, "false") &&
    identical(out$article_write_allowed, "false") &&
    identical(out$selection_or_promotion_allowed, "false"),
    "Single-quantile coverage contract violates its frozen scientific scope.")
  out
}

app_ind_fc_model_label <- function(model) {
  labels <- c(dqlm = "DQLM", exdqlm = "exDQLM",
    qdesn_al_rhs_ns = "Q-DESN AL-RHS",
    qdesn_exal_rhs_ns = "Q-DESN exAL-RHS")
  unname(labels[model])
}

app_ind_fc_family_label <- function(family) {
  labels <- c(normal = "Gaussian", laplace = "Laplace",
    gausmix = "Gaussian mixture")
  unname(labels[family])
}

app_ind_fc_authority_plan <- function(summary) {
  keys <- c("inference", "model_variant", "model_label", "family", "tau")
  app_ind_fc_require(nrow(summary) == 72L && all(c(keys,
      "fit_replay_id", "forecast_mae_replay_id",
      "forecast_check_replay_id") %in% names(summary)),
    "TT500 authority summary violates the expected 72-cell contract.")
  blocks <- list()
  for (i in seq_len(nrow(summary))) {
    base <- summary[i, keys, drop = FALSE]
    fit <- base
    fit$scope <- "fit"
    fit$authority_role <- "fit_rmse"
    fit$replay_id <- summary$fit_replay_id[[i]]
    blocks[[length(blocks) + 1L]] <- fit
    forecast <- rbind(
      transform(base, scope = "forecast", authority_role = "forecast_mae",
        replay_id = summary$forecast_mae_replay_id[[i]]),
      transform(base, scope = "forecast", authority_role = "forecast_check",
        replay_id = summary$forecast_check_replay_id[[i]]))
    for (replay_id in unique(forecast$replay_id)) {
      x <- forecast[forecast$replay_id == replay_id, , drop = FALSE]
      x <- x[1L, , drop = FALSE]
      role_order <- c("forecast_mae", "forecast_check")
      present <- unique(forecast$authority_role[
        forecast$replay_id == replay_id])
      x$authority_role <- paste(role_order[role_order %in% present],
        collapse = "+")
      blocks[[length(blocks) + 1L]] <- x
    }
  }
  out <- do.call(rbind, blocks)
  rownames(out) <- NULL
  app_ind_fc_require(nrow(out) == 152L && !anyDuplicated(out[c(keys,
      "scope", "replay_id")]),
    "TT500 criterion-specific authority expansion is not unique.")
  out
}

app_ind_fc_json <- function(path) {
  app_ind_fc_require(file.exists(path), paste("Missing required JSON:", path))
  jsonlite::read_json(path, simplifyVector = TRUE)
}

app_ind_fc_imi_paths <- function(replay_id, contract) {
  audit <- app_ind_fc_read_csv(contract$imi_job_audit)
  rows <- audit[audit$replay_id == replay_id, , drop = FALSE]
  app_ind_fc_require(nrow(rows) %in% c(1L, 3L) && all(rows$checks_pass),
    paste("Incomplete IMI replay authority:", replay_id))
  rows <- rows[order(rows$chain_id), , drop = FALSE]
  paths <- lapply(seq_len(nrow(rows)), function(i) {
    config_path <- file.path(contract$imi_bundle_root, rows$job_id[[i]],
      "config.json")
    config <- app_ind_fc_json(config_path)
    job_root <- config$job_root
    fit <- config$fit_path_summary_path
    forecast <- config$forecast_path_summary_path
    if (is.null(fit)) fit <- file.path(job_root, "tables",
      "fit_quantile_path_train.csv")
    if (is.null(forecast)) forecast <- file.path(job_root, "tables",
      "forecast_rolling_origin_paths.csv")
    data.frame(chain_id = rows$chain_id[[i]], fit_path = fit,
      forecast_path = forecast, config_path = config_path,
      stringsAsFactors = FALSE)
  })
  out <- do.call(rbind, paths)
  app_ind_fc_require(all(file.exists(out$fit_path)) &&
    all(file.exists(out$forecast_path)),
    paste("Retained IMI pointwise summaries are incomplete:", replay_id))
  out
}

app_ind_fc_idol_paths <- function(contract) {
  requests <- sort(list.files(contract$idol_request_root,
    pattern = "^interval_replay_chain_[0-9]+[.]json$", full.names = TRUE))
  app_ind_fc_require(length(requests) == 3L,
    "The IDOL three-chain replay request set is incomplete.")
  rows <- lapply(requests, function(path) {
    request <- app_ind_fc_json(path)
    job_root <- file.path(contract$idol_runtime_jobs_root, request$job_id)
    data.frame(chain_id = request$chain_id,
      fit_path = file.path(job_root, "tables", "fit_quantile_path_train.csv"),
      forecast_path = file.path(job_root, "tables",
        "forecast_rolling_origin_paths.csv"), config_path = path,
      stringsAsFactors = FALSE)
  })
  out <- do.call(rbind, rows)
  out <- out[order(out$chain_id), , drop = FALSE]
  app_ind_fc_require(all(file.exists(out$fit_path)) &&
    all(file.exists(out$forecast_path)),
    "The retained IDOL pointwise summaries are incomplete.")
  out
}

app_ind_fc_rolling_paths <- function(replay_id, contract) {
  suffix <- sub("^rolling_state_v1_", "", replay_id)
  pieces <- strsplit(suffix, "_", fixed = TRUE)[[1L]]
  tau_label <- tail(pieces, 1L)
  family <- paste(head(pieces, -1L), collapse = "_")
  pattern <- sprintf("__%s_%s_c[0-9][0-9]$", family, tau_label)
  job_dirs <- list.dirs(contract$rolling_runtime_root, recursive = TRUE,
    full.names = TRUE)
  job_dirs <- job_dirs[grepl(pattern, basename(job_dirs))]
  app_ind_fc_require(length(job_dirs) == 3L,
    paste("Incomplete rolling-state replay authority:", replay_id))
  rows <- lapply(job_dirs, function(job_root) {
    chain_id <- as.integer(sub(".*_c([0-9][0-9])$", "\\1",
      basename(job_root)))
    fit <- list.files(file.path(job_root, "fit_path_summaries"),
      pattern = "fit_path_summary[.]csv$", full.names = TRUE)
    forecast <- list.files(file.path(job_root, "forecast_path_summaries"),
      pattern = "forecast_path_summary[.]csv$", full.names = TRUE)
    data.frame(chain_id = chain_id, fit_path = fit,
      forecast_path = forecast, config_path = NA_character_,
      stringsAsFactors = FALSE)
  })
  out <- do.call(rbind, rows)
  out <- out[order(out$chain_id), , drop = FALSE]
  app_ind_fc_require(nrow(out) == 3L && all(file.exists(out$fit_path)) &&
    all(file.exists(out$forecast_path)),
    paste("Retained rolling-state pointwise summaries are incomplete:",
      replay_id))
  out
}

app_ind_fc_source_paths <- function(replay_id, contract) {
  if (grepl("^imi_v1_source_", replay_id)) {
    app_ind_fc_imi_paths(replay_id, contract)
  } else if (identical(replay_id, "idolp_v2_winner_three_chain_pool")) {
    app_ind_fc_idol_paths(contract)
  } else if (grepl("^rolling_state_v1_", replay_id)) {
    app_ind_fc_rolling_paths(replay_id, contract)
  } else stop(paste("Unsupported TT500 replay authority:", replay_id),
    call. = FALSE)
}

app_ind_fc_standardize_path <- function(path, scope, chain_id, metadata) {
  x <- app_ind_fc_read_csv(path)
  if (scope == "fit" && "effective_train" %in% names(x) &&
      any(x$effective_train %in% TRUE)) {
    x <- x[x$effective_train %in% TRUE, , drop = FALSE]
  }
  if (scope == "fit" && nrow(x) != 500L &&
      "source_index" %in% names(x)) {
    x <- x[x$source_index >= 8501L & x$source_index <= 9000L, , drop = FALSE]
  }
  lower_name <- if ("qhat_p0025" %in% names(x)) "qhat_p0025" else "lo"
  upper_name <- if ("qhat_p0975" %in% names(x)) "qhat_p0975" else "hi"
  center_name <- if ("qhat" %in% names(x)) "qhat" else if (
    "q_pred" %in% names(x)) "q_pred" else "mu"
  app_ind_fc_require(all(c("q_true", "source_index", lower_name,
      upper_name, center_name) %in% names(x)) && nrow(x) == if (
        scope == "fit") 500L else 1000L,
    paste("Retained TT500 path summary violates its geometry:", path))
  out <- data.frame(source_index = as.integer(x$source_index),
    true_quantile = as.numeric(x$q_true),
    posterior_center = as.numeric(x[[center_name]]),
    lower_95 = as.numeric(x[[lower_name]]),
    upper_95 = as.numeric(x[[upper_name]]), stringsAsFactors = FALSE)
  app_ind_fc_require(all(is.finite(as.matrix(out))) &&
    all(out$lower_95 <= out$upper_95),
    paste("Retained TT500 path summary has invalid intervals:", path))
  out$band_width <- out$upper_95 - out$lower_95
  out$covered_95 <- out$true_quantile >= out$lower_95 &
    out$true_quantile <= out$upper_95
  out$lower_miss <- out$true_quantile < out$lower_95
  out$upper_miss <- out$true_quantile > out$upper_95
  out$chain_id <- as.integer(chain_id)
  out$scope <- scope
  out$band_source_contract <- if (metadata$inference[[1L]] == "vb") {
    "single_variational_posterior_band"
  } else "chain_specific_mcmc_posterior_band"
  cbind(metadata[rep(1L, nrow(out)), , drop = FALSE], out)
}

app_ind_fc_roll_mean <- function(x, window) {
  n <- length(x); out <- rep(NA_real_, n)
  if (window > n) return(out)
  cumulative <- c(0, cumsum(as.numeric(x)))
  out[seq.int(window, n)] <-
    (cumulative[seq.int(window + 1L, n + 1L)] -
      cumulative[seq_len(n - window + 1L)]) / window
  out
}

app_ind_fc_summarize_points <- function(points, contract) {
  chain_key <- interaction(points$inference, points$model_variant,
    points$family, points$tau, points$scope, points$replay_id,
    points$chain_id, drop = TRUE)
  chain <- lapply(split(points, chain_key), function(x) data.frame(
    inference = x$inference[[1L]], model_variant = x$model_variant[[1L]],
    model_label = x$model_label[[1L]], family = x$family[[1L]],
    family_label = app_ind_fc_family_label(x$family[[1L]]),
    tau = x$tau[[1L]], scope = x$scope[[1L]],
    authority_role = x$authority_role[[1L]], replay_id = x$replay_id[[1L]],
    chain_id = x$chain_id[[1L]], n_time = nrow(x),
    nominal_coverage = contract$nominal,
    coverage_95 = mean(x$covered_95),
    calibration_error = mean(x$covered_95) - contract$nominal,
    absolute_calibration_error = abs(mean(x$covered_95) - contract$nominal),
    mean_band_width = mean(x$band_width),
    lower_miss_rate = mean(x$lower_miss),
    upper_miss_rate = mean(x$upper_miss), stringsAsFactors = FALSE))
  chain <- do.call(rbind, chain); rownames(chain) <- NULL
  cell_names <- setdiff(names(chain), c("chain_id", "coverage_95",
    "calibration_error", "absolute_calibration_error", "mean_band_width",
    "lower_miss_rate", "upper_miss_rate"))
  cell_key <- interaction(chain$inference, chain$model_variant, chain$family,
    chain$tau, chain$scope, chain$replay_id, drop = TRUE)
  cell <- lapply(split(chain, cell_key), function(x) {
    meta <- x[1L, cell_names, drop = FALSE]
    cbind(meta, data.frame(n_chains = nrow(x),
      coverage_95 = mean(x$coverage_95),
      chain_min_coverage_95 = min(x$coverage_95),
      chain_max_coverage_95 = max(x$coverage_95),
      calibration_error = mean(x$coverage_95) - contract$nominal,
      absolute_calibration_error = abs(mean(x$coverage_95) - contract$nominal),
      mean_band_width = mean(x$mean_band_width),
      chain_min_band_width = min(x$mean_band_width),
      chain_max_band_width = max(x$mean_band_width),
      lower_miss_rate = mean(x$lower_miss_rate),
      upper_miss_rate = mean(x$upper_miss_rate),
      aggregation_contract = if (x$inference[[1L]] == "vb") {
        "single_variational_posterior_band"
      } else contract$mcmc_aggregation_contract,
      stringsAsFactors = FALSE))
  })
  cell <- do.call(rbind, cell); rownames(cell) <- NULL
  list(chain = chain, cell = cell)
}

app_ind_fc_rolling <- function(points, contract) {
  point_key <- interaction(points$inference, points$model_variant,
    points$family, points$tau, points$scope, points$replay_id,
    points$source_index, drop = TRUE)
  averaged <- lapply(split(points, point_key), function(x) data.frame(
    inference = x$inference[[1L]], model_variant = x$model_variant[[1L]],
    model_label = x$model_label[[1L]], family = x$family[[1L]],
    family_label = app_ind_fc_family_label(x$family[[1L]]),
    tau = x$tau[[1L]], scope = x$scope[[1L]],
    authority_role = x$authority_role[[1L]], replay_id = x$replay_id[[1L]],
    source_index = x$source_index[[1L]], n_chains = nrow(x),
    chain_fraction_covered_95 = mean(x$covered_95),
    mean_band_width = mean(x$band_width), stringsAsFactors = FALSE))
  averaged <- do.call(rbind, averaged); rownames(averaged) <- NULL
  series_key <- interaction(averaged$inference, averaged$model_variant,
    averaged$family, averaged$tau, averaged$scope, averaged$replay_id,
    drop = TRUE)
  out <- list()
  for (x in split(averaged, series_key)) {
    x <- x[order(x$source_index), , drop = FALSE]
    for (window in contract$rolling_windows) {
      frame <- x
      frame$window <- window
      frame$rolling_coverage_95 <- app_ind_fc_roll_mean(
        frame$chain_fraction_covered_95, window)
      frame$rolling_mean_band_width <- app_ind_fc_roll_mean(
        frame$mean_band_width, window)
      frame$rolling_interval_type <- "none_descriptive_rate"
      out[[length(out) + 1L]] <- frame
    }
  }
  do.call(rbind, out)
}

app_ind_fc_model_colors <- function() c(DQLM = "#8C8C8C",
  exDQLM = "#D55E00", `Q-DESN AL-RHS` = "#0072B2",
  `Q-DESN exAL-RHS` = "#009E73")

app_ind_fc_theme <- function(base_size = 9) {
  ggplot2::theme_bw(base_size = base_size) + ggplot2::theme(
    panel.grid.minor = ggplot2::element_blank(),
    panel.grid.major.y = ggplot2::element_blank(),
    legend.position = "bottom", legend.title = ggplot2::element_blank(),
    strip.background = ggplot2::element_rect(fill = "#F2F2F2", colour = NA),
    plot.title.position = "plot", plot.caption.position = "plot")
}

app_ind_fc_coverage_plot <- function(summary, family, inference, contract) {
  x <- summary[summary$family == family & summary$inference == inference,
    , drop = FALSE]
  x$model_label <- factor(x$model_label,
    levels = c("DQLM", "exDQLM", "Q-DESN AL-RHS", "Q-DESN exAL-RHS"))
  x$scope_label <- ifelse(x$scope == "fit", "Fit-selected specification",
    ifelse(x$authority_role == "forecast_mae+forecast_check",
      "Forecast-selected specification (MAE and check loss)",
      ifelse(x$authority_role == "forecast_mae",
        "Forecast-MAE-selected specification",
        "Forecast-check-loss-selected specification")))
  ggplot2::ggplot(x, ggplot2::aes(coverage_95, model_label,
      colour = model_label)) +
    ggplot2::geom_vline(xintercept = contract$nominal, linetype = 2,
      colour = "#333333", linewidth = .35) +
    ggplot2::geom_errorbar(ggplot2::aes(xmin = chain_min_coverage_95,
      xmax = chain_max_coverage_95), orientation = "y", width = .14,
      linewidth = .45) +
    ggplot2::geom_point(size = 2.1) +
    ggplot2::facet_grid(scope_label ~ paste0("p = ", tau),
      scales = "free_y", space = "free_y") +
    ggplot2::scale_colour_manual(values = app_ind_fc_model_colors(),
      drop = FALSE) +
    ggplot2::coord_cartesian(xlim = c(0, 1)) +
    ggplot2::labs(x = "True-quantile coverage by retained 95% credible band",
      y = NULL, title = paste(app_ind_fc_family_label(family),
        toupper(inference), "single-quantile functional coverage"),
      subtitle = paste("Segments show the across-chain range; for MCMC the",
        "point is mean chainwise coverage, not a reconstructed pooled-chain band."),
      caption = "The dashed line is nominal 0.95 coverage. Selection roles remain criterion-specific.") +
    app_ind_fc_theme(8.5) + ggplot2::theme(legend.position = "none")
}

app_ind_fc_rolling_plot <- function(rolling, family, inference, scope,
    contract) {
  x <- rolling[rolling$family == family & rolling$inference == inference &
      rolling$scope == scope & rolling$window == contract$primary_window &
      is.finite(rolling$rolling_coverage_95), , drop = FALSE]
  x$model_label <- factor(x$model_label,
    levels = c("DQLM", "exDQLM", "Q-DESN AL-RHS", "Q-DESN exAL-RHS"))
  ggplot2::ggplot(x, ggplot2::aes(source_index, rolling_coverage_95,
      colour = model_label, linetype = authority_role,
      group = interaction(model_label, authority_role))) +
    ggplot2::geom_hline(yintercept = contract$nominal, linetype = 2,
      colour = "#333333", linewidth = .35) +
    ggplot2::geom_line(linewidth = .48, alpha = .9) +
    ggplot2::facet_wrap(~ paste0("p = ", tau), ncol = 1) +
    ggplot2::scale_colour_manual(values = app_ind_fc_model_colors(),
      drop = FALSE) +
    ggplot2::coord_cartesian(ylim = c(0, 1)) +
    ggplot2::labs(x = "DGP source index", y = "Rolling functional coverage",
      title = paste(app_ind_fc_family_label(family), toupper(inference),
        if (scope == "fit") "fit" else "forecast", "rolling coverage"),
      subtitle = paste(contract$primary_window,
        "-row trailing rate; MCMC curves average chain-specific coverage indicators."),
      caption = "No second credible interval is asserted for the descriptive rolling rate.") +
    app_ind_fc_theme(8.5)
}

app_ind_fc_render_atlas <- function(output_dir, summary, rolling, contract) {
  app_ensure_dir(output_dir)
  atlas <- file.path(output_dir,
    "single_quantile_functional_coverage_atlas.pdf")
  grDevices::pdf(atlas, width = 11, height = 8.5, onefile = TRUE)
  on.exit(grDevices::dev.off(), add = TRUE)
  graphics::plot.new()
  graphics::text(.05, .90, "Single-quantile functional coverage",
    adj = c(0, .5), cex = 1.8, font = 2)
  graphics::text(.05, .80, paste(
    "Coverage asks whether the known DGP conditional quantile lies inside",
    "the retained pointwise 95% posterior credible band."), adj = c(0, .5),
    cex = 1.05)
  graphics::text(.05, .70, paste(
    "VB bands are direct variational summaries. MCMC storage retained exact",
    "chain-specific path bands but not pooled pointwise draws; MCMC summaries",
    "therefore report mean chainwise coverage and the chain range."),
    adj = c(0, .5), cex = .98)
  graphics::text(.05, .57, paste(
    "Fit, forecast-MAE, and forecast-check-loss authorities remain distinct",
    "when the article selected criterion-specific specifications."),
    adj = c(0, .5), cex = .98)
  graphics::text(.05, .44, paste(
    "These are supplementary calibration diagnostics only. They did not",
    "select, tune, refit, or promote a model."), adj = c(0, .5), cex = .98)
  for (family in c("normal", "laplace", "gausmix")) {
    for (inference in c("vb", "mcmc")) {
      print(app_ind_fc_coverage_plot(summary, family, inference, contract))
      print(app_ind_fc_rolling_plot(rolling, family, inference, "fit", contract))
      print(app_ind_fc_rolling_plot(rolling, family, inference, "forecast",
        contract))
    }
  }
  grDevices::dev.off(); on.exit(NULL, add = FALSE)
  atlas
}
