#!/usr/bin/env Rscript

repo_root <- normalizePath(getwd())
source(file.path(repo_root, "application", "scripts",
  "_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R"))
args <- commandArgs(TRUE)
root <- if (length(args)) args[[1L]] else app_joint_aoa_default_root()
result <- app_joint_aoa_check(root)
print(result$sentinel, row.names = FALSE)
print(result$scenario, row.names = FALSE)
if (any(!result$preparation$verified) || result$sentinel$failed[[1L]] > 0L) quit(status = 1L)
