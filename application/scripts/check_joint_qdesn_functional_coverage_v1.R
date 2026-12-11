#!/usr/bin/env Rscript

source(file.path(dirname(sub("^--file=", "", grep("^--file=",
  commandArgs(FALSE), value = TRUE)[1L])),
  "_joint_qdesn_functional_coverage_v1_bootstrap.R"))

args <- commandArgs(trailingOnly = TRUE)
output_dir <- if (length(args)) normalizePath(args[[1L]], mustWork = TRUE) else
  file.path(repo_root, "local_trackers",
    "joint_qdesn_functional_coverage_v1_20261210")

required <- c("FINAL_STATUS.csv", "coverage_completion.csv",
  "functional_coverage_summary.csv", "rolling_functional_coverage.csv.gz",
  "forecast_horizon_functional_coverage.csv",
  "forecast_origin_functional_coverage.csv", "source_inventory.csv",
  "output_manifest.csv", "joint_qdesn_functional_coverage_atlas.pdf",
  "joint_qdesn_functional_coverage_per_tau.pdf",
  "joint_qdesn_functional_coverage_pooled.pdf", "DONE")
app_joint_fc_require(all(file.exists(file.path(output_dir, required))),
  "Functional-coverage output is incomplete.")

manifest <- app_joint_fc_read_csv(file.path(output_dir, "output_manifest.csv"))
manifest_paths <- file.path(output_dir, manifest$relative_path)
app_joint_fc_require(all(file.exists(manifest_paths)) &&
  identical(as.numeric(file.info(manifest_paths)$size),
    as.numeric(manifest$size_bytes)) &&
  identical(unname(vapply(manifest_paths, app_joint_fc_sha256, character(1L))),
    as.character(manifest$sha256)), "Output manifest verification failed.")

sources <- app_joint_fc_read_csv(file.path(output_dir, "source_inventory.csv"))
app_joint_fc_require(all(file.exists(sources$source_path)) &&
  identical(as.numeric(file.info(sources$source_path)$size),
    as.numeric(sources$size_bytes)) &&
  identical(unname(vapply(sources$source_path, app_joint_fc_sha256,
      character(1L))),
    as.character(sources$sha256)), "Source inventory verification failed.")

completion <- app_joint_fc_read_csv(file.path(output_dir,
  "coverage_completion.csv"))
summary <- app_joint_fc_read_csv(file.path(output_dir,
  "functional_coverage_summary.csv"))
rolling <- app_joint_fc_read_csv(file.path(output_dir,
  "rolling_functional_coverage.csv.gz"))
final <- app_joint_fc_read_csv(file.path(output_dir, "FINAL_STATUS.csv"))

app_joint_fc_require(nrow(completion) == 8L &&
  sum(completion$mq_status == "complete") == 7L &&
  sum(completion$mq_cells) == 56L && sum(completion$rnnc_cells) == 8L,
  "Coverage completion counts are wrong.")
app_joint_fc_require(nrow(summary) == 64L * 18L &&
  all(is.finite(summary$coverage_95)) &&
  all(summary$coverage_95 >= 0 & summary$coverage_95 <= 1) &&
  all(summary$nominal_coverage == .95),
  "Coverage summary dimensions or values are invalid.")
app_joint_fc_require(sum(summary$level_type == "tau") == 64L * 14L &&
  sum(summary$level_type == "pooled_equal_tau") == 64L * 2L &&
  sum(summary$level_type == "pooled_acrps_weighted") == 64L * 2L,
  "Per-quantile or pooled coverage rows are incomplete.")
app_joint_fc_require(all(rolling$coverage_interval_type ==
    "none_descriptive_rate") &&
  !any(grepl("credible", rolling$coverage_interval_type, ignore.case = TRUE)),
  "Rolling empirical coverage was mislabeled as a credible band.")
app_joint_fc_require(final$model_refits == 0L &&
  !app_as_bool_vec(final$simultaneous_band_claim) &&
  !app_as_bool_vec(final$rolling_coverage_credible_band) &&
  !app_as_bool_vec(final$selection_or_promotion_use) &&
  !app_as_bool_vec(final$article_assets_modified),
  "Final scientific-boundary declaration is invalid.")
app_joint_fc_require(all(file.info(file.path(output_dir, c(
    "joint_qdesn_functional_coverage_atlas.pdf",
    "joint_qdesn_functional_coverage_per_tau.pdf",
    "joint_qdesn_functional_coverage_pooled.pdf")))$size > 10000),
  "Coverage PDFs are unexpectedly small.")

cat(sprintf(paste0("JOINT_FUNCTIONAL_COVERAGE_CHECK_PASS mq_scenarios=%d ",
  "mq_cells=%d rnnc_scenarios=%d rnnc_cells=%d model_refits=0\n"),
  sum(completion$mq_status == "complete"), sum(completion$mq_cells),
  sum(completion$rnnc_status == "complete"), sum(completion$rnnc_cells)))
