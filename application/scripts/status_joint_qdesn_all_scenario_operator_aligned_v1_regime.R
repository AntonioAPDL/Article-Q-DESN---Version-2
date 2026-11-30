#!/usr/bin/env Rscript

repo_root <- normalizePath(getwd())
source(file.path(repo_root, "application", "scripts",
  "_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R"))
args <- commandArgs(TRUE)
root <- if (length(args)) args[[1L]] else app_joint_aoa_default_root()
scenario_root <- app_joint_aoa_scenario_root(root)
for (stage in c("oracle", "r1a_baseline", "r1a", "r1b", "r2")) {
  print(app_joint_aoa_health(scenario_root, stage), row.names = FALSE)
}
