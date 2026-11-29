#!/usr/bin/env Rscript

source("application/scripts/_joint_qdesn_recursive_predictive_mixture_bootstrap.R")

tau <- c(0.05, 0.10, 0.25, 0.50, 0.75, 0.90, 0.95)
q <- matrix(c(-2, -1.5, -0.5, 0, 0.7, 1.4, 2.2), nrow = 1L)
u <- c(0.005, 0.05, 0.075, 0.50, 0.925, 0.95, 0.995)
q_rep <- q[rep(1L, length(u)), , drop = FALSE]

y_exp <- app_joint_qmix_inverse_rows(q_rep, tau, u, "exponential_tail")
u_back <- app_joint_qmix_cdf_rows(q_rep, tau, y_exp, "exponential_tail")
stopifnot(
  max(abs(u - u_back)) < 1e-10,
  all.equal(app_joint_qmix_inverse_rows(q_rep, tau, u, "endpoint_clamp")[[2L]],
    q[[1L]]),
  all.equal(app_joint_qmix_inverse_rows(q_rep, tau, u, "endpoint_clamp")[[6L]],
    q[[7L]]),
  identical(app_joint_qmix_stratified_quantiles(q, tau, tau), as.numeric(q)),
  all(diff(app_joint_qmix_contract_rows(rbind(q, rev(q)), tau)[2L, ]) >= -1e-12)
)

# A particle recursion using the exact Gaussian transition recovers the known
# AR(1) multi-step quantiles. This validates the propagation estimand without
# relying on a DESN fixture.
set.seed(881128L)
phi <- 0.72; sigma <- 0.55; y0 <- 0.4; particles <- 40000L; horizons <- 8L
paths <- rep(y0, particles)
estimated <- exact <- matrix(NA_real_, horizons, length(tau))
for (h in seq_len(horizons)) {
  paths <- phi * paths + sigma * stats::qnorm(stats::runif(particles))
  estimated[h, ] <- stats::quantile(paths, tau, names = FALSE, type = 8)
  sd_h <- sigma * sqrt(sum(phi^(2 * (0:(h - 1L)))))
  exact[h, ] <- phi^h * y0 + sd_h * stats::qnorm(tau)
}
stopifnot(max(abs(estimated - exact)) < 0.035)

ct <- app_joint_qmix_read_contract()
stopifnot(
  ct$posterior_draws == 126L,
  ct$inner_paths == 16L,
  ct$posterior_particles == 2016L,
  ct$report_uniform_count == 32L,
  identical(ct$tail_rules, c("endpoint_clamp", "exponential_tail"))
)

source_root <- Sys.getenv("JOINT_QMIX_SOURCE_ROOT", unset = "")
if (nzchar(source_root) && dir.exists(source_root)) {
  context <- readRDS(app_joint_pht8_context_path(source_root, 5L))
  aligned_oracle <- app_joint_qmix_align_oracle(
    context$oracle, context$fixture, context$design$forecast_map)
  stopifnot(length(aligned_oracle$observed_y) == nrow(context$design$forecast_map))
  teacher <- app_joint_qmix_teacher_forced_audit(
    context$design, context$fixture, context$candidate,
    score_local = context$design$calibration_local)
  stopifnot(teacher$status[[1L]] == "pass")
  snapshots <- app_joint_recursive_origin_snapshots(
    context$design, context$fixture, context$candidate)
  for (origin_pos in seq_along(snapshots$origin_index)) {
    origin_full <- snapshots$origin_full_time_index[[origin_pos]]
    row_index <- which(context$design$forecast_map$origin_index ==
      snapshots$origin_index[[origin_pos]])[[1L]]
    tt <- context$design$forecast_map$full_time_index[[row_index]]
    lag <- context$fixture$y[
      origin_full - (seq_len(context$design$response_lags) - 1L)]
    raw <- app_joint_qmix_pure_feature_matrix(
      tt, matrix(rep(lag, 3L), nrow = 3L, byrow = TRUE), context$design)
    expected_raw <- app_joint_recursive_feature_from_history(
      tt, context$fixture$y[seq_len(origin_full)], context$design)
    stopifnot(max(abs(raw[1L, ] - expected_raw)) < 1e-12)
    states <- lapply(snapshots$states[[origin_pos]], function(x) {
      matrix(rep(x, 3L), nrow = length(x), ncol = 3L)
    })
    vectorized <- app_joint_qmix_state_step(
      states, raw, context$design, snapshots$reservoir_meta)
    scalar <- t(vapply(seq_len(3L), function(i) {
      one <- lapply(snapshots$states[[origin_pos]], as.numeric)
      app_joint_recursive_readout_row(
        raw[i, ], one, context$design, snapshots$reservoir_meta)$z
    }, numeric(ncol(context$design$Z))))
    stopifnot(max(abs(vectorized$z - scalar)) < 1e-12)
  }
}

cat("test_joint_qdesn_recursive_predictive_mixture: PASS\n")
