script_arg <- commandArgs(FALSE)[grep("^--file=", commandArgs(FALSE))]
script_path <- sub("^--file=", "", script_arg[[1L]])
control_root <- normalizePath(file.path(dirname(script_path), "..", ".."),
  mustWork = TRUE)
sys.source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_regime_rnnc_calibration_v2_bootstrap.R"),
  envir = environment())
sys.source(file.path(control_root, "application", "R",
  "joint_qdesn_regime_rnnc_winner_final_comparison_v1.R"),
  envir = environment())
sys.source(file.path(control_root, "application", "R",
  "joint_qdesn_regime_rnnc_posterior_uq_v1.R"),
  envir = environment())

contract <- app_rnnc_uq_contract()
stopifnot(contract$selected_id == "rnnc_sf_13__cal_07")
stopifnot(contract$members == 100L, contract$posterior_draws == 100L)
stopifnot(contract$inner_paths_per_member == 2L)
stopifnot(contract$fit_workers == 10L, contract$uq_workers == 20L)
stopifnot(identical(contract$tau, c(.05, .10, .25, .50, .75, .90, .95)))

innovations <- app_rnnc_uq_antithetic(17L, 2L, 123L)
stopifnot(identical(dim(innovations), c(17L, 2L)))
stopifnot(max(abs(rowSums(innovations))) < 1e-15)
stopifnot(identical(innovations, app_rnnc_uq_antithetic(17L, 2L, 123L)))

particles <- rbind(c(1, 2, 3, 4), c(4, 3, 2, 1))
quantiles <- app_rnnc_uq_quantiles(particles, c(.25, .5, .75), 1L)
stopifnot(identical(dim(quantiles), c(2L, 3L)))
stopifnot(all(diff(quantiles[1L, ]) >= 0), all(diff(quantiles[2L, ]) >= 0))

summary <- app_rnnc_uq_summary(c(-100, rep(0, 98), 1))
stopifnot(summary$mean < summary$lower_95)
stopifnot(!summary$mean_inside_95)
# Equal-tail credible intervals need not contain a posterior mean in general.

tau <- c(.25, .75)
weights <- c(.25, .25)
response <- rbind(c(-1, 0), c(0, 1), c(1, 2), c(2, 3))
sorted <- apply(response, 2L, sort)
prefix <- apply(sorted, 2L, cumsum)
oracle <- list(sorted_response = sorted, prefix_response = prefix,
  observed_y = c(0, 1), true_q = matrix(c(0, 1, 1, 2), 2L, 2L,
    byrow = TRUE))
q <- array(c(-.1, .9, .9, 1.9,
  0, 1, 1, 2,
  .1, 1.1, 1.1, 2.1), dim = c(2L, 2L, 3L))
scored <- app_rnnc_uq_score_draws(q, oracle, tau, weights)
stopifnot(nrow(scored) == 3L, all(is.finite(scored$dgp_integrated_acrps)))
stopifnot(identical(dim(attr(scored, "expected_check")), c(3L, 2L)))

temporary <- tempfile("rnnc_uq_status_")
dir.create(temporary)
app_rnnc_write_csv(data.frame(worker_id = 1:10),
  file.path(temporary, "fit_plan.csv"))
app_rnnc_write_csv(data.frame(worker_id = 1:20),
  file.path(temporary, "uq_plan.csv"))
app_rnnc_write_csv(data.frame(status = "PREPARED_NOT_LAUNCHED"),
  file.path(temporary, "workflow_state.csv"))
status <- app_rnnc_uq_status(temporary)
stopifnot(nrow(status) == 2L, status$expected[[1L]] == 10L,
  status$expected[[2L]] == 20L, all(status$completed == 0L),
  identical(status$remaining, c(10L, 20L)))
unlink(temporary, recursive = TRUE)

cat("RNNC posterior UQ focused test: PASS\n")
