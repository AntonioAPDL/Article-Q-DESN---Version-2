#!/usr/bin/env Rscript

source(file.path(dirname(sub("^--file=", "", grep("^--file=",
  commandArgs(FALSE), value = TRUE)[1L])),
  "_joint_qdesn_functional_coverage_v1_bootstrap.R"))
args <- commandArgs(trailingOnly = TRUE)
source(app_path("application", "R", "single_quantile_functional_coverage_v1.R"))

root <- if (length(args)) normalizePath(args[[1L]], mustWork = TRUE) else
  app_path("local_trackers", "single_quantile_functional_coverage_v1_20261210")
status <- app_ind_fc_read_csv(file.path(root,
  "single_quantile_functional_coverage_status.csv"))
summary <- app_ind_fc_read_csv(file.path(root,
  "single_quantile_functional_coverage_summary.csv"))
chain <- app_ind_fc_read_csv(file.path(root,
  "single_quantile_functional_coverage_by_chain.csv"))
plan <- app_ind_fc_read_csv(file.path(root,
  "single_quantile_functional_coverage_authority_plan.csv"))
inventory <- app_ind_fc_read_csv(file.path(root,
  "single_quantile_functional_coverage_source_inventory.csv"))
manifest <- app_ind_fc_read_csv(file.path(root,
  "single_quantile_functional_coverage_manifest.csv"))

app_ind_fc_require(identical(status$status,
    "CANDIDATE_SUPPLEMENTARY_FUNCTIONAL_COVERAGE_COMPLETE") &&
  nrow(plan) == 152L && nrow(summary) == 152L &&
  all(summary$coverage_95 >= 0 & summary$coverage_95 <= 1) &&
  all(summary$chain_min_coverage_95 <= summary$coverage_95) &&
  all(summary$chain_max_coverage_95 >= summary$coverage_95) &&
  all(summary$n_chains == ifelse(summary$inference == "vb", 1L, 3L)) &&
  identical(status$refit_performed, FALSE) &&
  identical(status$article_write_performed, FALSE) &&
  identical(status$selection_or_promotion_performed, FALSE),
  "Single-quantile functional coverage semantic checks failed.")
app_ind_fc_require(all(file.exists(inventory$path)) &&
  all(vapply(inventory$path, app_ind_fc_sha256, character(1L)) ==
    inventory$sha256), "Single-quantile source inventory verification failed.")
manifest_paths <- file.path(root, manifest$relative_path)
app_ind_fc_require(all(file.exists(manifest_paths)) &&
  all(vapply(manifest_paths, app_ind_fc_sha256, character(1L)) ==
    manifest$sha256), "Single-quantile output manifest verification failed.")
app_ind_fc_require(nrow(chain) == 312L,
  "Single-quantile chain-summary geometry is not the frozen 312 rows.")
cat(sprintf(paste0("single-quantile functional coverage PASS: %d authority ",
  "rows, %d chain rows, %d summary rows\n"), nrow(plan), nrow(chain),
  nrow(summary)))
