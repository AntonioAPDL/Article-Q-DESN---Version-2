#!/usr/bin/env Rscript

repo_root <- normalizePath(getwd())
source(file.path(repo_root, "application", "scripts",
  "_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R"))
args <- commandArgs(TRUE)
root <- if (length(args)) args[[1L]] else app_joint_aoa_default_root()
result <- app_joint_aoa_prepare(root)
cat(sprintf("AOA_PREPARED root=%s reused=%s\n", normalizePath(result$root),
  isTRUE(result$reused %||% FALSE)))
