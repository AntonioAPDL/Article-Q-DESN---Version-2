# Same frequency and daily clock as the reservoir-input annual arm.
app_glofas_seasonal_annual_readout <- function(dates) {
  period <- app_glofas_seasonal_basis("annual")[[1L]]
  cbind(calendar_annual_sin = app_qdesn_calendar_value(dates, period, "sin"),
        calendar_annual_cos = app_qdesn_calendar_value(dates, period, "cos"))
}

app_glofas_seasonal_direct_fit <- function(packet, row) {
  app_glofas_seasonal_validate_packet(packet, row)
  design <- app_glofas_oracle_build_part1_design(
    app_glofas_search2_base_cfg(), row, packet$panel_bundle
  )
  stopifnot(nrow(design$X) == row$control_n_train, ncol(design$X) == row$control_p,
    design$design_meta$m_input == row$input_dimension)
  extra <- app_glofas_seasonal_annual_readout(design$dates)
  raw <- cbind(design$X_raw, extra)
  scaler <- design$readout_scaler
  # Preserve the original training scaling exactly; scale only the new pair.
  scaler$center <- c(scaler$center, unname(colMeans(extra)))
  scaler$scale <- c(scaler$scale, unname(apply(extra, 2L, stats::sd)))
  scaler$columns <- colnames(raw)
  stopifnot(all(is.finite(scaler$scale) & scaler$scale > 0),
    identical(scaler$mode, "train_zscore"))
  design$readout_scaler <- scaler
  design$X_raw <- raw
  design$X <- cbind(design$X, sweep(sweep(extra, 2L, utils::tail(scaler$center, 2), "-"),
    2L, utils::tail(scaler$scale, 2), "/"))
  design$feature_info <- app_bind_rows_fill(list(design$feature_info, data.frame(
    column_index = row$control_p + 1:2, column_name = colnames(extra),
    block = "direct_calendar", is_intercept = FALSE
  )))
  ridge <- app_glofas_normal_ridge_fit(design$X, design$y,
    ridge_tau2 = row$ridge_tau2, intercept_var = row$intercept_var,
    sigma_a = row$sigma_a, sigma_b = row$sigma_b)
  inputs <- list(design = design, ridge_fit = ridge,
    ridge_warm_start = app_glofas_search2_compact_warm_start(row, design, ridge),
    fixed_slope_precision = stats::setNames(rep(16, 2L), colnames(extra)),
    direct_readout = list(dates = as.Date(packet$future_dates),
      values = app_glofas_seasonal_annual_readout(packet$future_dates)))
  result <- app_glofas_search3_fit_and_forecast(packet, row, "r", inputs)
  result$summary$direct_calendar_prior_sd <- .25
  stopifnot(isTRUE(result$summary$fit_completed), result$summary$fit_iterations == 200L,
    all(is.finite(result$trace$max_delta)))
  result
}

app_glofas_seasonal_hydrology_columns <- function(timeline, dates) {
  dates <- as.Date(dates)
  timeline_dates <- as.Date(timeline$date)
  positions <- match(dates, timeline_dates)
  if (anyNA(positions) || any(positions < 8L) ||
      !isTRUE(all(timeline_dates == min(timeline_dates) + seq_len(nrow(timeline)) - 1L))) {
    stop("Hydrology benchmark needs aligned, contiguous weather and seven antecedent days.")
  }
  ppt <- as.numeric(timeline$ppt)
  soil <- as.numeric(timeline$soil)
  stopifnot(all(is.finite(ppt) & ppt >= 0), all(is.finite(soil)))
  preceding <- c(0, cumsum(ppt))
  cbind(ppt_current_log1p = log1p(ppt[positions]), soil_current = soil[positions],
    ppt_previous_7d_log1p = log1p(pmax(0, preceding[positions] - preceding[positions - 7L])))
}

app_glofas_seasonal_hydrology_fit <- function(packet, row) {
  app_glofas_seasonal_validate_packet(packet, row)
  started <- Sys.time()
  origin <- as.Date(packet$origin_date)
  horizon <- length(packet$future_dates)
  panel <- packet$panel_bundle$panel
  train_dates <- as.Date(panel$target_date)
  history <- as.numeric(panel$y_transformed)
  n <- length(history)
  stopifnot(n >= row$control_n_train + 7L, all(is.finite(history)),
    all(train_dates == origin - rev(seq_len(n) - 1L)))
  use_dates <- utils::tail(train_dates, row$control_n_train)
  dates <- c(use_dates, as.Date(packet$future_dates))
  timeline <- app_panel_covariate_timeline(panel, required = TRUE)
  weather <- app_glofas_seasonal_hydrology_columns(timeline, dates)
  if (identical(row$variant, "hydro_annual")) {
    weather <- cbind(weather, app_glofas_seasonal_annual_readout(dates))
  }
  lag <- c(1L, 3L, 7L)
  indexes <- seq.int(n - length(use_dates) + 1L, n)
  response <- c(history, rep(NA_real_, horizon))
  history_lags <- vapply(lag, function(l) history[indexes - l], numeric(length(indexes)))
  colnames(history_lags) <- paste0("response_lag_", lag)
  raw <- cbind(readout_intercept = 1, history_lags, weather[seq_along(indexes), , drop = FALSE])
  scaler <- app_glofas_normal_readout_scaler_fit(raw, "train_zscore")
  X <- app_glofas_normal_readout_scaler_apply(raw, scaler)
  # Deliberately a small Normal Ridge benchmark, not a same-prior RHS ablation.
  fit <- app_glofas_normal_ridge_fit(X, history[indexes], ridge_tau2 = row$ridge_tau2,
    intercept_var = row$intercept_var, sigma_a = row$sigma_a, sigma_b = row$sigma_b)
  sd <- numeric(horizon)
  for (h in seq_len(horizon)) {
    future <- matrix(c(1, response[n + h - lag], weather[nrow(raw) + h, ]), nrow = 1L,
                     dimnames = list(NULL, colnames(raw)))
    pred <- app_glofas_normal_predict(fit, app_glofas_normal_readout_scaler_apply(future, scaler))
    response[n + h] <- pred$mean
    sd[h] <- pred$sd
  }
  list(
    summary = cbind(row, data.frame(status = "forecast_completed_unscored",
      n_train = nrow(X), p = ncol(X), fit_completed = TRUE, fit_iterations = 0L,
      terminal_certificate_pass = NA, forecast_backend = "r_hydrology_plugin_recursive",
      runtime_seconds = as.numeric(difftime(Sys.time(), started, units = "secs")))),
    path = data.frame(job_id = row$job_id, candidate_id = row$candidate_id,
      fold_id = row$fold_id, target = row$target, method = row$method, prior_id = row$prior_id,
      origin_date = origin, date = as.Date(packet$future_dates), horizon = seq_len(horizon),
      pred_mean = utils::tail(response, horizon), pred_sd = sd),
    trace = data.frame(iteration = integer())
  )
}
