#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 2L) {
  stop("Usage: finalize_joint_qdesn_asymmetric_tail_m1_v1.R CAMPAIGN_ROOT CONTROL_ROOT",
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
print(app_joint_asymmetric_tail_m1_finalize(args[[1L]], control_root,
  scientific_root = normalizePath(getwd())), row.names = FALSE)
