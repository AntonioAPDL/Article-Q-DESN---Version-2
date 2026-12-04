#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 2L) {
  stop("Usage: status_joint_qdesn_asymmetric_tail_m1_v1.R CAMPAIGN_ROOT CONTROL_ROOT",
    call. = FALSE)
}
control_root <- normalizePath(args[[2L]], mustWork = TRUE)
source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
source(file.path(control_root, "application", "R", "joint_qdesn_asymmetric_tail_r1b_v1.R"))
source(file.path(control_root, "application", "R",
  "joint_qdesn_asymmetric_tail_local_expansion_v1.R"))
source(file.path(control_root, "application", "R", "joint_qdesn_asymmetric_tail_r2_v1.R"))
source(file.path(control_root, "application", "R", "joint_qdesn_asymmetric_tail_r3_v1.R"))
source(file.path(control_root, "application", "R", "joint_qdesn_asymmetric_tail_rhs_v1.R"))
source(file.path(control_root, "application", "R", "joint_qdesn_asymmetric_tail_m1_v1.R"))
contract <- app_joint_asymmetric_tail_m1_read_contract(control_root)
scenario_root <- app_joint_aoa_scenario_root(args[[1L]], contract$scenario_id)
print(app_joint_aoa_health(scenario_root, "m1"), row.names = FALSE)
if (file.exists(file.path(scenario_root, "m1_decision.csv"))) {
  print(app_read_csv(file.path(scenario_root, "m1_decision.csv")), row.names = FALSE)
}
