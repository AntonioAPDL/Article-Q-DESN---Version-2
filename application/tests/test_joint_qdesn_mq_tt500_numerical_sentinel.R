#!/usr/bin/env Rscript
source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
source("application/scripts/_joint_qdesn_functional_coverage_v1_bootstrap.R")
source("application/R/joint_qdesn_mq1300_review.R")
source("application/R/joint_qdesn_mq_tt500_preflight.R")
source("application/R/joint_qdesn_stronger_window_quantile.R")
stopifnot(getRversion() == "4.6.0")

window <- app_joint_mq_window("T500")
base <- modifyList(app_joint_sw_read_contract(), window)
base$inner_calibration_rows <- length(window$validation)
base$rhs_min_iter <- 2L
base$rhs_max_iter <- 12L
base$rhs_tolerance <- 1e-3
rows <- app_joint_sw_derived_dgp_registry()
reference <- rows[rows$scenario_id == "persistent_heavy_tail", , drop = FALSE]
row <- app_joint_mq_tt500_dgp_row(reference)
row$seed <- reference$seed + 7643L
row$seed_role <- "generated_preflight_sentinel_only"
fixture <- app_joint_qdesn_fixture_from_registry_row(row)
fixture$registry_row <- row
selector <- app_joint_mq_tt500_selector(fixture, reference$seed)
candidate <- data.frame(scenario_id = row$scenario_id, candidate_id = "generated_sentinel",
  architecture_signature = "generated_sentinel_D2_4x3", D = 2L,
  n = "4;3", n_tilde = "4", retained_state_budget = 7L, response_lags = 5L,
  exogenous_lags = 0L, alpha = "0.4;0.6", rho = "0.7;0.8", pi_w = "1;1",
  pi_in = "1;1", input_scale = 0.1, reservoir_seed = 86549L, rhs_tau0 = 0.03,
  dgp_seed = row$seed)
origins <- 1:3
started <- proc.time()[[3L]]
map <- app_joint_aoa_forecast_map(selector, window, origins)
target <- app_joint_review_map(app_joint_mq_window_map(window$validation))
stopifnot(identical(app_joint_review_map(map), target))
oracle <- function(input, map, seed) {
  raw <- app_joint_recursive_dgp_shard(input, map, 32L, seed)$response
  sorted <- apply(raw, 2L, sort)
  list(forecast_map = map, sorted_response = sorted,
    prefix_response = apply(sorted, 2L, cumsum),
    true_q = t(apply(sorted, 2L, stats::quantile, probs = input$tau, names = FALSE)),
    observed_y = input$y[map$full_time_index])
}
ridge <- app_joint_aoa_score_ridge_mixture(selector, candidate, base, origins,
  app_joint_aoa_read_execution_contract(), oracle(fixture, map, 81709L))
rhs <- app_joint_sw_score_rhs(selector, candidate, base, origins)
design <- rhs$design
for (result in list(ridge, rhs)) {
  stopifnot(result$summary$status == "completed", result$summary$n_train == 410L,
    result$summary$protected_rows_loaded == 0L,
    result$summary$n_calibration_scored == 90L,
    is.finite(result$summary$calibration_acrps_mean),
    identical(app_joint_review_map(result$detail), target))
}
stopifnot(identical(design$row_meta$full_time_index[design$train_local], window$inner),
  ncol(design$X) == 8L, ncol(design$Z) == 7L,
  identical(design$reservoir$Q_is_identity, TRUE),
  identical(design$reservoir$Q[[1L]], diag(4L)), !design$raw_inputs_in_readout)

controls <- app_joint_swq_controls(base)
controls$vb_tolerance <- 1e-3
normal <- app_joint_swq_fit_normal_initializer(design, candidate, base, controls)
median <- app_joint_swq_fit_al(design, normal, controls, 0.5,
  app_joint_swq_single_init(normal, 0.5, design), 12L)
pred <- app_joint_swq_recursive_quantile(design, selector, median, median, base, origins)
median_loss <- mean(app_check_loss(design$y[pred$score_local], pred$qhat, 0.5))
stopifnot(is.finite(median_loss), identical(app_joint_review_map(as.data.frame(
  pred[c("origin_index", "horizon", "full_time_index")])), target))

# Changing later observed values must not alter estimated preprocessing or the
# first issued path. The next origin may legitimately use these observations.
mutated <- selector
mutated$y_history[window$validation] <- mutated$y_history[window$validation] + 3
mutated$y <- mutated$y_history[mutated$detailed_split$full_time_index]
design2 <- app_joint_pure_build_design(mutated, candidate, base)
pred2 <- app_joint_swq_recursive_quantile(design2, mutated, median, median, base, origins)
stopifnot(identical(design$scale_params, design2$scale_params),
  identical(design$state_center, design2$state_center),
  identical(design$state_scale, design2$state_scale),
  identical(pred$qhat[1:30], pred2$qhat[1:30]),
  any(abs(pred$qhat[31:60] - pred2$qhat[31:60]) > 1e-8))

# This view has no protected rows; final-fit preprocessing uses all 500.
final_design <- app_joint_pure_build_design(selector, candidate, base, selector = FALSE)
stopifnot(identical(final_design$row_meta$full_time_index[final_design$train_local],
  window$fit), length(final_design$calibration_local) == 0L,
  final_design$diagnostic$protected_rows_loaded == 0L)
final_fit <- app_joint_swq_fit_normal_initializer(final_design, candidate, base, controls)
stopifnot(all(is.finite(final_fit$initializer$beta_mean)))

# Use the same independent-AL adjacent warm starts and forecast operator as
# production. This tiny test is not a converged scientific fit.
continuation <- app_joint_swq_continuation_order()
levels <- list()
for (i in seq_len(nrow(continuation))) {
  tau <- continuation$tau[[i]]
  parent <- continuation$parent_tau[[i]]
  init <- app_joint_swq_single_init(final_fit, tau, final_design)
  if (!is.na(parent)) {
    prior <- levels[[sprintf("%.2f", parent)]]
    init$beta_mean <- prior$beta_mean
    init$beta_cov <- prior$beta_cov
  }
  levels[[sprintf("%.2f", tau)]] <- app_joint_swq_fit_al(final_design,
    final_fit, controls, tau, init, 12L)
}
levels <- levels[sprintf("%.2f", final_design$tau)]
beta <- matrix(unlist(lapply(levels, `[[`, "beta_mean"), use.names = FALSE), nrow = 1L)
alpha <- matrix(vapply(levels, function(x) x$alpha_mean[[1L]], numeric(1L)), nrow = 1L)
# Two generated holdout origins exercise the scoring boundary and progressive
# origin reset. No article realization is read by this test.
score_map <- app_joint_mq_window_map(head(window$protected, 60L))
stopifnot(inherits(try(app_joint_mq_tt500_score_design(fixture, candidate,
  base, score_map[-60L, ]), silent = TRUE), "try-error"))
score_design <- app_joint_mq_tt500_score_design(fixture, candidate, base, score_map)
for (name in c("scale_params", "state_center", "state_scale", "X", "Z")) {
  x <- score_design[[name]]
  if (is.matrix(x)) x <- x[seq_len(nrow(final_design[[name]])), , drop = FALSE]
  stopifnot(identical(x, final_design[[name]]))
}
forecast <- function(d, f) {
  set.seed(2903L)
  app_joint_qmix_particle_forecast(d, f, candidate, beta, alpha,
    matrix(runif(4L * nrow(score_map)), 4L), 4L, tail_rule = "exponential_tail")
}
q <- forecast(score_design, fixture)$canonical_q
changed <- fixture
changed$y[score_map$full_time_index] <- changed$y[score_map$full_time_index] + 3
changed_q <- forecast(app_joint_mq_tt500_score_design(changed, candidate, base,
  score_map), changed)$canonical_q
stopifnot(identical(q[1:30, ], changed_q[1:30, ]),
  any(abs(q[31:60, ] - changed_q[31:60, ]) > 1e-8))
contract <- app_joint_fc_read_contract(
  "application/config/joint_qdesn_functional_coverage_v1.csv")
score <- app_joint_review_score(oracle(fixture, score_map, 8893L),
  q, final_design$tau, contract$weights)
stopifnot(is.finite(score$acrps), is.finite(score$realized_acrps), score$crossings == 0L)
cat(sprintf(paste0("Generated D2 TT500 ridge, RHS VB, AL median VB, all-500 K7 ladder ",
  "and predictive-mixture scoring: PASS; elapsed %.2fs; process peak %.2f MiB\n"),
  proc.time()[[3L]] - started, app_joint_sw_vm_hwm_kib() / 1024))
