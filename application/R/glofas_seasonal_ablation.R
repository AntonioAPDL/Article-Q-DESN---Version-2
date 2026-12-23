# Fixed before any challenger scoring; no use of fitted river-study states.
app_glofas_seasonal_basis <- function(variant) {
  periods <- c(annual = 363.5854, semiannual = 363.5854 / 2, slow = 363.5854 * 6.8068493)
  size <- match(variant, c("control", "annual", "annual_semi", "annual_semi_slow")) - 1L
  if (length(size) != 1L || is.na(size)) stop("Unknown seasonal ablation variant.", call. = FALSE)
  periods[seq_len(size)]
}

app_glofas_seasonal_validate_packet <- function(packet, row) {
  app_glofas_search2_validate_model_packet(packet)
  origin <- as.Date(row$origin_date)
  dates <- as.Date(packet$future_dates)
  stopifnot(identical(packet$target, row$target), identical(packet$fold_id, row$fold_id),
    as.Date(packet$origin_date) == origin, length(dates) == 30L,
    all(dates == origin + seq_len(30L)),
    max(dates) <= app_glofas_search2_final_origin())
  invisible(TRUE)
}

app_glofas_seasonal_fit <- function(packet, row, backend = "r") {
  app_glofas_seasonal_validate_packet(packet, row)
  cfg <- app_glofas_search2_base_cfg()
  cfg$feature_contract <- list(reservoir_input = list(
    calendar_periods_days = app_glofas_seasonal_basis(row$variant)
  ))
  inputs <- app_glofas_search2_prepare_fit_inputs(packet, row, cfg)
  stopifnot(nrow(inputs$design$X) == row$control_n_train,
    ncol(inputs$design$X) == row$control_p,
    inputs$design$design_meta$m_input == row$input_dimension)
  out <- app_glofas_search3_fit_and_forecast(packet, row, backend, inputs)
  stopifnot(isTRUE(out$summary$fit_completed), out$summary$fit_iterations == 200L,
    all(is.finite(out$trace$max_delta)), all(is.finite(out$path$pred_mean)),
    all(is.finite(out$path$pred_sd) & out$path$pred_sd > 0))
  out
}
