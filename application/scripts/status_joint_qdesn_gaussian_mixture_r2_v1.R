#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 2L) {
  stop("Usage: status_joint_qdesn_gaussian_mixture_r2_v1.R SCENARIO_ROOT CONTROL_ROOT",
    call. = FALSE)
}
control_root <- normalizePath(args[[2L]], mustWork = TRUE)
source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
source(file.path(control_root, "application", "R", "joint_qdesn_gaussian_mixture_r1b_v1.R"))
source(file.path(control_root, "application", "R",
  "joint_qdesn_gaussian_mixture_local_expansion_v1.R"))
source(file.path(control_root, "application", "R", "joint_qdesn_gaussian_mixture_r2_v1.R"))
scenario_root <- app_joint_aoa_scenario_root(args[[1L]])
if (file.exists(file.path(scenario_root, "r2_oracle_worker_plan.csv"))) {
  print(app_joint_aoa_r2_oracle_health(scenario_root), row.names = FALSE)
}
print(app_joint_aoa_r2_health(scenario_root), row.names = FALSE)
