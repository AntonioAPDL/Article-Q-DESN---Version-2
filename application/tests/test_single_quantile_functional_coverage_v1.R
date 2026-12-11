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
source("application/R/single_quantile_functional_coverage_v1.R",
  local = environment())

checks <- 0L
expect <- function(value, message) {
  checks <<- checks + 1L
  if (!isTRUE(value)) stop(message, call. = FALSE)
}

base <- expand.grid(inference = c("vb", "mcmc"),
  model_variant = c("dqlm", "exdqlm", "qdesn_al_rhs_ns",
    "qdesn_exal_rhs_ns"), family = c("normal", "laplace", "gausmix"),
  tau = c(.05, .25, .5), stringsAsFactors = FALSE)
base$model_label <- app_ind_fc_model_label(base$model_variant)
base$fit_replay_id <- paste0("fit_", seq_len(nrow(base)))
base$forecast_mae_replay_id <- paste0("forecast_", seq_len(nrow(base)))
base$forecast_check_replay_id <- base$forecast_mae_replay_id
base$forecast_check_replay_id[1:8] <- paste0("check_", 1:8)
expanded <- app_ind_fc_authority_plan(base)
expect(nrow(expanded) == 152L,
  "Criterion-specific authority expansion changed geometry.")
expect(sum(expanded$scope == "fit") == 72L,
  "Fit authority expansion changed geometry.")
expect(any(expanded$authority_role == "forecast_mae+forecast_check"),
  "Equal forecast authorities were not collapsed.")

x <- c(TRUE, FALSE, TRUE, TRUE, FALSE)
expect(identical(app_ind_fc_roll_mean(x, 3L),
  c(NA_real_, NA_real_, 2 / 3, 2 / 3, 2 / 3)),
  "Trailing coverage calculation changed.")
expect(all(is.na(app_ind_fc_roll_mean(x, 6L))),
  "Oversized rolling windows must remain unavailable.")

contract <- list(nominal = .95,
  mcmc_aggregation_contract = "mean_chainwise_coverage")
points <- data.frame(inference = rep("mcmc", 8),
  model_variant = "dqlm", model_label = "DQLM", family = "normal",
  tau = .5, authority_role = "fit_rmse", replay_id = "r",
  source_index = rep(1:4, 2), true_quantile = 0,
  posterior_center = 0, lower_95 = -1, upper_95 = 1, band_width = 2,
  covered_95 = c(TRUE, TRUE, FALSE, FALSE, TRUE, FALSE, TRUE, FALSE),
  lower_miss = FALSE, upper_miss = FALSE, chain_id = rep(1:2, each = 4),
  scope = "fit", band_source_contract = "chain_specific", check.names = FALSE)
summary <- app_ind_fc_summarize_points(points, contract)
expect(nrow(summary$chain) == 2L && nrow(summary$cell) == 1L,
  "Chain and cell aggregation changed geometry.")
expect(abs(summary$cell$coverage_95 - .5) < 1e-12,
  "Mean chainwise coverage is incorrect.")
expect(summary$cell$chain_min_coverage_95 == .5 &&
  summary$cell$chain_max_coverage_95 == .5,
  "Chain coverage range is incorrect.")
expect(identical(summary$cell$aggregation_contract,
  "mean_chainwise_coverage"), "MCMC aggregation contract was lost.")

cat(sprintf("single-quantile functional coverage tests passed: %d checks\n",
  checks))
})
