#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 2L) {
  stop("Usage: status_joint_qdesn_gaussian_mixture_r3_v1.R CAMPAIGN_ROOT CONTROL_ROOT",
    call. = FALSE)
}
control_root <- normalizePath(args[[2L]], mustWork = TRUE)
source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
source(file.path(control_root, "application", "R", "joint_qdesn_gaussian_mixture_r1b_v1.R"))
source(file.path(control_root, "application", "R",
  "joint_qdesn_gaussian_mixture_local_expansion_v1.R"))
source(file.path(control_root, "application", "R", "joint_qdesn_gaussian_mixture_r2_v1.R"))
source(file.path(control_root, "application", "R", "joint_qdesn_gaussian_mixture_r3_v1.R"))
contract <- app_joint_aoa_r3_read_contract(control_root)
print(app_joint_aoa_r3_health(app_joint_aoa_scenario_root(args[[1L]],
  contract$scenario_id)), row.names = FALSE)
