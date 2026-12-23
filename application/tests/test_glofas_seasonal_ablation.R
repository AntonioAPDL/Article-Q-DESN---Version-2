#!/usr/bin/env Rscript

local({
  source("application/R/00_packages.R")
  app_set_repo_root(getwd())
  for (file in c("input_contract.R", "model_contract.R", "feature_contract.R",
    "covariate_design.R", "latent_path_design.R", "latent_path_vb_al.R", "discrepancy_design.R",
    "reservoir_screening.R",
    "glofas_normal_desn_part1_screening.R", "glofas_normal_oracle_forecast.R",
    "glofas_search_phase2.R", "glofas_search3_rainy_season.R", "glofas_seasonal_ablation.R",
    "glofas_seasonal_readout.R")) {
    source(app_path("application/R", file), local = TRUE)
  }
  dates <- seq(as.Date("2019-12-01"), by = "day", length.out = 160L)
  origin <- dates[[130L]]
  future <- dates[131:160]
  master <- list(data = data.frame(date = dates, usgs = 1 + sin(seq_along(dates) / 6),
    glofas = 2 + cos(seq_along(dates) / 8), ppt = abs(sin(seq_along(dates) / 8)),
    soil = cos(seq_along(dates) / 15)), sha256 = c())
  master$data$usgs_log1p <- log1p(master$data$usgs)
  master$data$glofas_log1p <- log1p(master$data$glofas)
  master$data$discrepancy_log1p <- with(master$data, glofas_log1p - usgs_log1p)
  fold <- data.frame(fold_id = "fixture", origin_date = origin,
    primary_horizon = 28L, secondary_horizon = 30L)
  packet <- app_glofas_search2_make_fold_packets(master, fold, "discrepancy")$model
  panel <- packet$panel_bundle$panel
  cfg <- function(variant) {
    base <- app_glofas_search2_base_cfg()
    base$feature_contract <- list(reservoir_input = list(
      calendar_periods_days = app_glofas_seasonal_basis(variant)))
    app_glofas_normal_part1_make_cfg(base, n = 12L, m = 3L, output_lag_max = 3L,
      covariate_lag_max = 2L, alpha = .75, rho = .6, seed = 23L, washout = 6L)
  }
  builds <- lapply(c("control", "annual", "annual_semi", "annual_semi_slow"), function(variant) {
    app_qdesn_build_article_design_full(panel, cfg(variant))
  })
  old <- builds[[1L]]
  fit <- builds[[4L]]
  spec <- fit$meta$reservoir_input_spec
  cols <- which(spec$info$input_block == "calendar")
  stopifnot(length(cols) == 6L, spec$m_input == old$meta$m_input + 6L,
    identical(old$y_fit, fit$y_fit), identical(old$meta$keep_idx, fit$meta$keep_idx),
    identical(old$reservoir$W, fit$reservoir$W),
    identical(old$meta$lag_center, head(fit$meta$lag_center, old$meta$m_input)),
    identical(old$meta$lag_scale, head(fit$meta$lag_scale, old$meta$m_input)),
    identical(old$reservoir$Win[[1]], fit$reservoir$Win[[1]][, seq_len(old$meta$m_input + 1)]),
    identical(builds[[2L]]$reservoir$Win[[1]], fit$reservoir$Win[[1]][, seq_len(old$meta$m_input + 3)]),
    identical(builds[[3L]]$reservoir$Win[[1]], fit$reservoir$Win[[1]][, seq_len(old$meta$m_input + 5)]),
    inherits(try(app_qdesn_calendar_periods(c(annual = 365, duplicate = 365)), silent = TRUE), "try-error"))
  timeline <- app_panel_covariate_timeline(panel, required = TRUE)
  compiled <- app_qdesn_compile_future_input_contract(spec, panel$target_date,
    panel$y_transformed, future, timeline)
  raw <- app_qdesn_reservoir_input_row(spec, panel$target_date, panel$y_transformed,
    future[[2]], timeline, future, rep(.5, 30), 2L)
  stopifnot(identical(unname(raw$value[cols]), unname(compiled$static_values[2, cols])),
    all(compiled$future_index[, cols] == 0L), all(raw$jacobian[cols, ] == 0),
    raw$jacobian[1, 1] == 1, all(raw$jacobian[, 2:30] == 0),
    identical(unname(compiled$future_index[2, 1]), 1L))
  historical_raw <- app_qdesn_reservoir_input_matrix(panel, cfg("annual_semi_slow"), spec)$X
  phi <- 2 * pi * as.numeric(dates - as.Date("1970-01-01")) / 363.5854
  stopifnot(max(abs(historical_raw[, cols[1L]] - sin(phi[1:130]))) < 1e-12,
    max(abs(compiled$static_values[, cols[1L]] - sin(phi[131:160]))) < 1e-12)

  row <- data.frame(candidate_id = "fixture", target = "discrepancy", fold_id = "fixture",
    job_id = "fixture", origin_date = format(origin), method = "rhs", variant = "annual_semi_slow",
    n_vector = "12", m = 3L, output_lag_max = 3L, covariate_lag_max = 2L,
    alpha = .75, rho = .6, seed = 23L, washout = 6L, input_dimension = 15L,
    ridge_tau2 = 100, intercept_var = 1e6, sigma_a = 2, sigma_b = 1,
    state_scaling = "train_zscore", prior_id = "fixed", prior_mode = "fixed_control_tau0",
    fixed_control_tau0 = .01, rhs_zeta2_fixed = 16, rhs_max_iter = 200L,
    rhs_min_iter = 200L, rhs_freeze_beta_warmup_iters = 20L,
    rhs_min_beta_updates = 180L, rhs_tol = 1e-4, control_n_train = 124L, control_p = 13L)
  observed <- app_glofas_seasonal_fit(packet, row)
  stopifnot(nrow(observed$trace) == 200L, sum(observed$trace$beta_solve_performed) == 180L,
    observed$summary$rhs_tau0_effective == .01, nrow(observed$path) == 30L)
  other <- app_glofas_seasonal_fit(packet, row, backend = "cpp")
  stopifnot(max(abs(observed$path$pred_mean - other$path$pred_mean)) < 1e-9,
    max(abs(observed$path$pred_sd - other$path$pred_sd)) < 1e-9)
  corrupted <- packet
  corrupted$panel_bundle$panel$target_date[[130L]] <- future[[1L]]
  stopifnot(inherits(try(app_glofas_seasonal_fit(corrupted, row), silent = TRUE), "try-error"))

  pair <- app_glofas_seasonal_annual_readout(future)
  stopifnot(identical(unname(pair), unname(compiled$static_values[, cols[1:2]])))
  row$variant <- "direct_annual"
  row$input_dimension <- 9L
  direct <- app_glofas_seasonal_direct_fit(packet, row)
  stopifnot(direct$summary$p == 15L, direct$summary$n_train == 124L,
    direct$summary$rhs_tau0_effective == .01, nrow(direct$trace) == 200L,
    sum(direct$trace$beta_solve_performed) == 180L, all(is.finite(direct$path$pred_mean)))

  # Hand-check a two-step readout and ensure the new prediction becomes lag 1.
  row$state_scaling <- "none"
  design <- app_glofas_oracle_build_part1_design(app_glofas_search2_base_cfg(), row, packet$panel_bundle)
  design$X <- cbind(design$X, app_glofas_seasonal_annual_readout(design$dates))
  deterministic <- list(design = design, fit = list(beta_mean = c(0, rep(0, 12), 1, 0),
    sigma2_mean = 1, beta_var_diag = rep(0, 15), p = 15L))
  paths <- app_glofas_oracle_recursive_forecast(deterministic, future,
    forecast_backend = "r", direct_readout = list(dates = future, values = pair))
  stopifnot(max(abs(paths$pred_mean - pair[, 1L])) < 1e-12,
    identical(unname(paths$input_lag_matrix[2, 1]), unname(paths$pred_mean[1])),
    inherits(try(app_glofas_oracle_recursive_forecast(deterministic, future,
      forecast_backend = "r", direct_readout = list(dates = future + 1, values = pair)),
      silent = TRUE), "try-error"))

  raw <- design$X
  warm <- app_glofas_search2_compact_warm_start(row, design,
    app_glofas_normal_ridge_fit(raw, design$y))
  fixed <- app_glofas_normal_rhs_fit(raw, design$y, warm, max_iter = 2L,
    fixed_slope_precision = c(calendar_annual_sin = 16, calendar_annual_cos = 16))
  stopifnot(identical(fixed$rhs_state$penalized, 2:13),
    all(utils::tail(fixed$rhs_state$prior_precision, 2) == 16),
    all(utils::tail(fixed$rhs_state$e_inv_lambda2, 2) == 1))

  hydro <- app_glofas_seasonal_hydrology_columns(timeline, future)
  pos <- match(future[[1L]], timeline$date)
  stopifnot(abs(hydro[1, 3] - log1p(sum(timeline$ppt[pos - 7:1]))) < 1e-12)
  row$method <- "ridge"
  row$control_n_train <- 123L
  for (v in c("hydro", "hydro_annual")) {
    row$variant <- v
    simple <- app_glofas_seasonal_hydrology_fit(packet, row)
    stopifnot(simple$summary$n_train == 123L, simple$summary$fit_iterations == 0,
      simple$summary$p == (if (v == "hydro") 7L else 9L),
      nrow(simple$path) == 30L, all(is.finite(simple$path$pred_mean)))
  }
  cat("GLOFAS_SEASONAL_ABLATION_TEST_PASS\n")
})
