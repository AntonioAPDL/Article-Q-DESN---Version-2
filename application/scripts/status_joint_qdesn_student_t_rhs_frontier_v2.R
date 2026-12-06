#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 3L) {
  stop("Usage: status_joint_qdesn_student_t_rhs_frontier_v2.R RUNTIME_ROOT CONTROL_ROOT STAGE",
    call. = FALSE)
}
control_root <- normalizePath(args[[2L]], mustWork = TRUE)
source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
source(file.path(control_root, "application", "R", "joint_qdesn_student_t_rhs_v1.R"))
source(file.path(control_root, "application", "R",
  "joint_qdesn_student_t_rhs_frontier_v2.R"))
contract <- app_joint_stt_rhsf_read_contract(control_root)
scenario_root <- app_joint_stt_rhsf_scenario_root(args[[1L]], contract)
print(app_joint_stt_rhsf_health(scenario_root, args[[3L]]), row.names = FALSE)
