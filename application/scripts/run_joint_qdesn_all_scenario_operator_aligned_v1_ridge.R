#!/usr/bin/env Rscript

repo_root <- normalizePath(getwd())
source(file.path(repo_root, "application", "scripts",
  "_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R"))
args <- commandArgs(TRUE)
if (length(args) != 3L) {
  stop("Usage: ridge ROOT STAGE WORKER_ID", call. = FALSE)
}
app_joint_aoa_run_ridge_stage(args[[1L]], args[[2L]], as.integer(args[[3L]]))
