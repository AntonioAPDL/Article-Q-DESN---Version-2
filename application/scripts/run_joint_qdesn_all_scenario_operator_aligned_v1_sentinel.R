#!/usr/bin/env Rscript

repo_root <- normalizePath(getwd())
source(file.path(repo_root, "application", "scripts",
  "_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R"))
args <- commandArgs(TRUE)
if (length(args) != 2L) stop("Usage: sentinel ROOT WORKER_ID", call. = FALSE)
app_joint_aoa_run_sentinel(args[[1L]], as.integer(args[[2L]]))
