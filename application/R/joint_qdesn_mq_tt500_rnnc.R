# Sourced after the separately pinned native RNNC adapter and module.
app_tt500_rnnc_development <- function(input, configuration, p, budget, seed) {
  selector <- input$selector
  w <- p$base
  stopifnot(isTRUE(selector$selector_fixture), selector$protected_rows_persisted == 0L,
    identical(selector$detailed_split$full_time_index, c(w$washout, w$fit)),
    length(selector$y_history) == max(w$fit),
    identical(input$oracle$forecast_map, app_joint_mq_window_map(w$validation)),
    identical(input$oracle$observed_y, selector$y_history[w$validation]),
    identical(as.numeric(input$oracle$tau), p$science$tau),
    app_joint_review_equal(input$oracle$weights, p$science$weights, 1e-13))
  y <- selector$y_history
  fit <- app_rnnc_v2_fit_ensemble(y[w$washout], y[w$inner], configuration,
    budget$members, budget$draws, budget$warmup, seed)
  stopifnot(all(vapply(fit, function(f) identical(f$training$y, y[w$inner]) &&
    length(f$provenance$marginal_rows) == 410L, logical(1))))
  fit_paths <- app_rnnc_ensemble_fit_paths(fit, budget$paths, seed + 30000000L)
  fit_q <- app_rnnc_quantiles(fit_paths, p$science$tau, 1L)
  truth <- selector$true_q[match(w$inner, selector$detailed_split$full_time_index),
    , drop = FALSE]
  forecast <- app_rnnc_v2_recursive(fit, matrix(y[w$validation], 3L, byrow = TRUE),
    30L, budget$paths, p$science$tau, seed + 60000000L)
  action <- forecast$plugin_type1
  stopifnot(identical(dim(action), c(90L, 7L)), identical(dim(fit_q), dim(truth)))
  score <- app_joint_review_score(input$oracle, action, p$science$tau, p$science$weights)
  stopifnot(all(is.finite(c(fit_q, action))), score$crossings == 0L)
  list(fit_rmse = sqrt(mean((fit_q - truth)^2)), expected_acrps = score$acrps,
    realized_acrps = score$realized_acrps,
    fit_rmse_by_tau = sqrt(colMeans((fit_q - truth)^2)), action = action)
}

app_tt500_rnnc_plan <- function(control_root, scenario) {
  # The frozen broad registry's named projections are candidate specs only:
  # no archived fits/scores enter this selection.
  broad <- app_rnnc_all_architecture_grid(control_root, scenario)
  calibration <- app_rnnc_all_calibration_settings()
  stopifnot(nrow(broad) == 96L, nrow(calibration) == 12L)
  list(broad = broad, boundary_expansion = app_rnnc_all_architecture_grid(
    control_root, scenario, optional = TRUE), calibration = calibration)
}
