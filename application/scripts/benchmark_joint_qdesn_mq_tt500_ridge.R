#!/usr/bin/env Rscript
# Generated-data timing and parity only; no production plan or model artifacts.
source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
source("application/scripts/_joint_qdesn_functional_coverage_v1_bootstrap.R")
source("application/R/joint_qdesn_mq1300_review.R")
source("application/R/joint_qdesn_mq_tt500_preflight.R")

args <- commandArgs(trailingOnly = TRUE)
stopifnot(getRversion() == "4.6.0", length(args) == 2L)
output <- normalizePath(args[[1L]], mustWork = FALSE)
job <- match.arg(args[[2L]], c("T1300_parity", "T500_84", "T500_512", "T500_2000"))
stopifnot(!file.exists(output))
app_ensure_dir(output)
old <- app_joint_sw_read_contract()
execution <- app_joint_aoa_read_execution_contract()
size <- if (job == "T1300_parity") "T1300" else "T500"
width <- if (size == "T1300") 12L else as.integer(sub("^T500_", "", job))
window <- app_joint_mq_window(size)
base <- modifyList(old, window)
base$inner_calibration_rows <- length(window$validation)
origins <- if (size == "T1300") old$r1a_origins else 1:3
registry <- app_joint_sw_read_registry()
info <- registry[registry$scenario_id == "persistent_heavy_tail", , drop = FALSE]
row <- app_joint_sw_derived_dgp_registry(registry = info)
if (size == "T500") row <- app_joint_mq_tt500_dgp_row(row)
row$seed <- info$selector_seed_base + 850000L
row$seed_role <- "generated_size_benchmark_only"
fixture <- app_joint_qdesn_fixture_from_registry_row(row)
fixture$registry_row <- row
selector <- if (size == "T500") app_joint_mq_tt500_selector(fixture,
  info$article_seed) else app_joint_aoa_selector_fixture(fixture, base)
map <- app_joint_aoa_forecast_map(selector, base, origins)
candidate <- data.frame(scenario_id = fixture$scenario_id, candidate_id = job,
  architecture_signature = sprintf("generated_width_%d", width), D = 1L,
  n = as.character(width), n_tilde = "", retained_state_budget = width,
  response_lags = 24L, exogenous_lags = 0L, alpha = 0.55, rho = 0.8,
  pi_w = min(1, 16 / width), pi_in = 0.4, input_scale = 0.15,
  reservoir_seed = 25429L, dgp_seed = row$seed)
raw <- app_joint_recursive_dgp_shard(fixture, map, 256L, 81971L)$response
sorted <- apply(raw, 2L, sort)
oracle <- list(forecast_map = map, sorted_response = sorted,
  prefix_response = apply(sorted, 2L, cumsum),
  observed_y = fixture$y[map$full_time_index],
  true_q = t(apply(sorted, 2L, quantile, probs = fixture$tau, names = FALSE)))

result <- app_joint_aoa_score_ridge_mixture(selector, candidate, base, origins,
  execution, oracle)
stopifnot(result$summary$n_train == length(window$inner),
  result$summary$n_calibration_scored == 90L,
  result$summary$protected_rows_loaded == 0L,
  result$summary$ridge_backend == if (width + 1L >= length(window$inner)) "dual" else "primal",
  is.finite(result$summary$origin_marginal_dgp_integrated_acrps),
  identical(app_joint_review_map(result$detail), app_joint_review_map(map)))
if (size == "T1300") {
  untouched <- app_joint_aoa_selector_fixture(fixture, old)
  original <- app_joint_aoa_score_ridge_mixture(untouched, candidate, old, origins,
    execution, oracle)
  stopifnot(identical(selector, untouched), identical(result$design, original$design),
    identical(result$fit, original$fit), identical(result$detail, original$detail))
}
report <- cbind(result$summary, window_size = size, job = job,
  numerical_parity_checked = size == "T1300", eligibility = "generated_benchmark_only",
  r_version = as.character(getRversion()),
  source_head = system2("git", c("rev-parse", "HEAD"), stdout = TRUE))
print(report[c("job", "ridge_backend", "n_train", "n_features", "runtime_seconds",
  "peak_rss_kib", "numerical_parity_checked")], row.names = FALSE)
app_write_csv(report, file.path(output, "summary.csv"))
app_write_csv(app_joint_fc_output_manifest(output), file.path(output, "output_manifest.csv"))
app_joint_review_manifest(output, "output_manifest.csv")
writeLines("PASS_GENERATED_ONLY", file.path(output, "DONE"))
