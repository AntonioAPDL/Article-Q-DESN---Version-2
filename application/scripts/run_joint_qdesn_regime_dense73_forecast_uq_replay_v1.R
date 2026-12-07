#!/usr/bin/env Rscript

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 4L) {
  stop("Usage: run...R SOURCE_K73_ROOT BASELINE_AUDIT_DIR OUTPUT_ROOT WORKERS",
    call. = FALSE)
}
control_root <- normalizePath(getwd(), mustWork = TRUE)
source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_regime_dense73_forecast_uq_replay_v1_bootstrap.R"), local = TRUE)
output <- app_joint_d73_uq_run(args[[1L]], args[[2L]], args[[3L]],
  as.integer(args[[4L]]), control_root)
cat(normalizePath(output, mustWork = TRUE), "\n")
