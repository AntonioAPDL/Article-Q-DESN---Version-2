#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 2L) {
  stop("Usage: status_joint_qdesn_regime_m1_v1.R CAMPAIGN_ROOT CONTROL_ROOT",
    call. = FALSE)
}
control_root <- normalizePath(args[[2L]], mustWork = TRUE)
source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
source(file.path(control_root, "application", "R", "joint_qdesn_regime_r1b_v1.R"))
source(file.path(control_root, "application", "R",
  "joint_qdesn_regime_local_expansion_v1.R"))
source(file.path(control_root, "application", "R", "joint_qdesn_regime_r2_v1.R"))
source(file.path(control_root, "application", "R", "joint_qdesn_regime_r3_v1.R"))
source(file.path(control_root, "application", "R", "joint_qdesn_regime_rhs_v1.R"))
source(file.path(control_root, "application", "R", "joint_qdesn_regime_m1_v1.R"))
scenario_root <- app_joint_aoa_scenario_root(args[[1L]])
print(app_joint_aoa_health(scenario_root, "m1"), row.names = FALSE)
if (file.exists(file.path(scenario_root, "m1_decision.csv"))) {
  print(app_read_csv(file.path(scenario_root, "m1_decision.csv")), row.names = FALSE)
}
