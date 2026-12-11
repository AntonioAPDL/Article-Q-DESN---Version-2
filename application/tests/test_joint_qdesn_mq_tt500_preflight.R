#!/usr/bin/env Rscript
source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
source("application/scripts/_joint_qdesn_functional_coverage_v1_bootstrap.R")
source("application/R/joint_qdesn_mq1300_review.R")
source("application/R/joint_qdesn_mq_tt500_preflight.R")

fails <- function(expr) inherits(try(force(expr), silent = TRUE), "try-error")
w <- app_joint_mq_window("T500")
ref <- app_joint_mq_window("T1300")
stopifnot(identical(w$inner, 10501:10910), identical(w$validation, 10911:11000),
  identical(w$fit, 10501:11000), identical(w$washout, 10001:10500),
  identical(ref$inner, 9701:10700), identical(ref$validation, 10701:11000),
  identical(ref$fit, 9701:11000), identical(w$protected, ref$protected),
  identical(w$protected, 11001:11990),
  fails(app_joint_mq_window_map(c(1:29, 31L))))
rows <- app_joint_sw_derived_dgp_registry()
row <- rows[rows$scenario_id == "normal_bridge", , drop = FALSE]
original <- row
row <- app_joint_mq_tt500_dgp_row(row)
stopifnot(row$washout_length == 10500L, row$analysis_window_length == 2000L,
  original$analysis_window_length == 2800L, original$fit_length == 1300L)
row$seed <- row$seed + 911L
row$seed_role <- "generated_preflight_test_only"
fixture <- app_joint_qdesn_fixture_from_registry_row(row)
fixture$registry_row <- row
selector <- app_joint_mq_tt500_selector(fixture, original$seed)
stopifnot(fails(app_joint_mq_tt500_selector(fixture, fixture$seed)))
mutated <- fixture
mutated$y[w$protected] <- 1e100
mutated$mu[w$protected] <- -1e100
mutated$true_q[w$protected, ] <- 1e100
stopifnot(identical(selector, app_joint_mq_tt500_selector(mutated, original$seed)),
  identical(selector$detailed_split$full_time_index[
    selector$detailed_split$role == "fit"], w$fit),
  nrow(app_joint_aoa_forecast_map(selector, w, 1:3)) == 90L,
  fails(app_joint_aoa_forecast_map(selector, w, 4L)),
  fails(app_joint_mq_tt500_selector(app_joint_qdesn_fixture_from_registry_row(
    original), original$seed + 1L)))

map <- app_joint_mq_window_map(w$validation)
oracle <- matrix(rep(c(-1, 0, 0, 2), 90L), nrow = 4L)
action <- cbind(rep(0, 90L), rep(2, 90L))
result <- app_joint_mq_hit_calibration(map, rep(0, 90L),
  oracle, action, c(0.25, 0.75), c(1, 1))
overall <- result[result$scope == "overall", ]
stopifnot(identical(overall$expected[1:2], c(0.75, 1)),
  identical(overall$expected_strict[1:2], c(0.25, 0.75)),
  identical(overall$realized[1:2], c(1, 1)),
  identical(overall$realized_strict[1:2], c(0, 1)),
  overall$expected[[3L]] == 0.375,
  all(result$n_targets[result$scope == "lead"] == 3L),
  all(result$n_targets[result$scope == "rolling_3_origins"] == 90L))
map$horizon[[1L]] <- 2L
stopifnot(fails(app_joint_mq_hit_calibration(map, rep(0, 90L),
  oracle, action, c(0.25, 0.75), c(1, 1))))
cat("MQ window geometry, selector isolation, and archived hit calibration: PASS\n")
