#!/usr/bin/env Rscript

local({
  root <- if (dir.exists(file.path(getwd(), "application", "R"))) {
    normalizePath(getwd())
  } else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  old <- getwd(); on.exit(setwd(old), add = TRUE); setwd(root)
  source("application/scripts/_joint_qdesn_functional_coverage_v1_bootstrap.R",
    local = environment())
  checks <- 0L
  check <- function(value, label) {
    stopifnot(isTRUE(value)); checks <<- checks + 1L
  }
  reject <- function(expr, label) {
    error <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(error, "error")); checks <<- checks + 1L
  }

  contract <- app_joint_fc_read_contract(
    "application/config/joint_qdesn_functional_coverage_v1.csv")
  check(contract$nominal == .95 && !contract$simultaneous_band_claim &&
    !contract$model_refit_required && contract$selection_forbidden,
    "scientific interpretation is frozen")
  registry <- app_joint_fc_read_csv(
    "application/config/joint_qdesn_functional_coverage_registry_v1.csv")
  check(nrow(registry) == 8L && sum(registry$mq_status == "complete") == 7L &&
    all(registry$rnnc_status == "complete"), "registry distinguishes pending MQ")

  tau <- c(.25, .75); weights <- c(.25, .75)
  truth <- matrix(0, nrow = 4L, ncol = 2L)
  draws <- array(rep(c(-1, -.5, 0, .5, 1), each = 8L), c(4L, 2L, 5L))
  draws[3L, 1L, ] <- 1
  draws[4L, 1L, ] <- 1
  row_meta <- data.frame(full_time_index = 101:104,
    origin_index = c(1L, 1L, 2L, 2L), horizon = c(1L, 2L, 1L, 2L))
  points <- app_joint_fc_point_summary(draws, truth, tau, row_meta, contract)
  by_tau <- app_joint_fc_tau_summary(points, contract)
  check(identical(by_tau$n_time, c(4L, 4L)) &&
    identical(by_tau$coverage_95, c(.5, 1)),
    "per-quantile functional coverage is exact")
  check(by_tau$lower_miss_rate[[1L]] == .5 &&
    by_tau$upper_miss_rate[[1L]] == 0,
    "miss direction is preserved")
  pooled <- app_joint_fc_pooled_summary(points, tau, weights, contract)
  check(abs(pooled$coverage_95[pooled$level_type == "pooled_equal_tau"] - .75) <
      1e-12 && abs(pooled$coverage_95[
        pooled$level_type == "pooled_acrps_weighted"] - .875) < 1e-12,
    "equal and trapezoid-weighted pooling differ correctly")

  boundary_draws <- array(0, c(2L, 1L, 4L))
  boundary_draws[1L, 1L, ] <- c(0, 1, 2, 3)
  boundary_draws[2L, 1L, ] <- c(-3, -2, -1, 0)
  boundary_truth <- matrix(c(stats::quantile(boundary_draws[1L, 1L, ], .025),
    stats::quantile(boundary_draws[2L, 1L, ], .975)), ncol = 1L)
  boundary <- app_joint_fc_point_summary(boundary_draws, boundary_truth, .5,
    data.frame(full_time_index = 1:2), contract)
  check(all(boundary$covered_95), "credible-band endpoints are inclusive")

  rolling <- app_joint_fc_rolling_summary(points, tau, weights, c(2L),
    c("full_time_index", "origin_index", "horizon"))
  equal <- rolling[rolling$level_type == "pooled_equal_tau", , drop = FALSE]
  check(all(is.na(equal$rolling_coverage_95[1L])) &&
    identical(equal$coverage_interval_type, rep("none_descriptive_rate", 4L)) &&
    abs(equal$rolling_coverage_95[[4L]] - .50) < 1e-12,
    "rolling coverage is trailing and not mislabeled credible")
  horizon <- app_joint_fc_grouped_forecast(points, tau, weights, "horizon",
    contract)
  check(setequal(horizon$group_value, c(1L, 2L)) &&
    all(c("tau", "pooled_equal_tau", "pooled_acrps_weighted") %in%
      horizon$level_type), "forecast horizon diagnostics are complete")

  z <- matrix(c(-1, 0, 1), ncol = 1L)
  beta <- matrix(c(1, -1, 1, -1), nrow = 2L, byrow = TRUE)
  alpha <- matrix(0, nrow = 2L, ncol = 2L)
  action <- app_joint_fc_fit_actions(z, beta, alpha, tau)
  check(identical(dim(action), c(3L, 2L, 2L)) &&
    all(action[, 1L, ] <= action[, 2L, ]),
    "fit actions use the same drawwise monotone contract")
  set.seed(20261210)
  parity <- replicate(100L, {
    probe <- stats::rnorm(7L)
    max(abs(app_joint_fc_pava(probe) -
      app_isotonic_quantiles(contract$tau, probe)))
  })
  check(max(parity) < 1e-12,
    "fast coverage PAVA matches the repository isotonic contract")
  reject(app_joint_fc_point_summary(draws[, 1L, , drop = FALSE], truth,
    tau, row_meta, contract), "dimension mismatch is rejected")

  independent <- app_joint_fc_cell_metadata(data.frame(
      scenario_id = "probe", scenario_label = "Probe", scenario_order = 1L),
    "independent_qdesn_rhs", "independent", "AL", "vb")
  joint <- app_joint_fc_cell_metadata(data.frame(
      scenario_id = "probe", scenario_label = "Probe", scenario_order = 1L),
    "joint_qdesn_rhs", "joint", "AL", "mcmc")
  check(independent$model_class == "single_quantile" &&
    joint$model_class == "multi_quantile",
    "single- and multi-quantile interpretations remain distinct")

  fallback_root <- tempfile("rnnc_source_fallback_")
  dir.create(fallback_root, recursive = TRUE)
  action_path <- file.path(fallback_root, "posterior_quantile_actions.rds")
  design_path <- file.path(fallback_root, "source_design.rds")
  oracle_path <- file.path(fallback_root, "source_oracle.rds")
  saveRDS(list(tau = tau), action_path)
  saveRDS(list(tau = tau), design_path)
  saveRDS(list(tau = tau), oracle_path)
  final_source <- data.frame(source_id = c("final_design", "final_oracle"),
    path = c(design_path, oracle_path),
    sha256 = vapply(c(design_path, oracle_path), app_joint_fc_sha256,
      character(1L)), stringsAsFactors = FALSE)
  saveRDS(list(final_source = final_source),
    file.path(fallback_root, "runtime_metadata.rds"))
  fallback <- app_joint_fc_rnnc_sources(fallback_root, require_oracle = TRUE)
  check(identical(fallback$design_path, normalizePath(design_path)) &&
    identical(fallback$oracle_path, normalizePath(oracle_path)) &&
    nzchar(fallback$metadata_path),
    "legacy RNNC packets resolve through verified runtime source receipts")
  first_hash_digit <- substring(final_source$sha256[[1L]], 1L, 1L)
  final_source$sha256[[1L]] <- paste0(
    if (first_hash_digit == "0") "1" else "0",
    substring(final_source$sha256[[1L]], 2L))
  saveRDS(list(final_source = final_source),
    file.path(fallback_root, "runtime_metadata.rds"))
  reject(app_joint_fc_rnnc_sources(fallback_root, require_oracle = TRUE),
    "legacy RNNC source hash mismatch is rejected")
  unlink(fallback_root, recursive = TRUE, force = TRUE)

  full <- app_joint_fc_evaluate_cell(fit_draws = draws,
    forecast_draws = draws, fit_truth = truth, forecast_truth = truth,
    tau = tau, weights = weights,
    fit_meta = data.frame(full_time_index = 1:4, role = "fit",
      role_index = 1:4),
    forecast_meta = data.frame(full_time_index = 5:8,
      origin_index = c(1L, 1L, 2L, 2L), horizon = c(1L, 2L, 1L, 2L)),
    metadata = joint, contract = contract)
  check(all(c("role", "origin_index", "horizon") %in% names(full$rolling)) &&
    nrow(full$aggregate) == 8L,
    "fit and forecast rolling metadata bind without semantic loss")

  cat(sprintf("joint functional coverage tests passed: %d checks\n", checks))
})
