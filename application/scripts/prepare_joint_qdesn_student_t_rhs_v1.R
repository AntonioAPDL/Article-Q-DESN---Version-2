#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 2L) {
  stop("Usage: prepare_joint_qdesn_student_t_rhs_v1.R CAMPAIGN_ROOT CONTROL_ROOT",
    call. = FALSE)
}
control_root <- normalizePath(args[[2L]], mustWork = TRUE)
source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
source(file.path(control_root, "application", "R", "joint_qdesn_student_t_r1b_v1.R"))
source(file.path(control_root, "application", "R",
  "joint_qdesn_student_t_local_expansion_v1.R"))
source(file.path(control_root, "application", "R", "joint_qdesn_student_t_r2_v1.R"))
source(file.path(control_root, "application", "R", "joint_qdesn_student_t_r3_v1.R"))
source(file.path(control_root, "application", "R", "joint_qdesn_student_t_rhs_v1.R"))
print(app_joint_student_t_rhs_prepare_h1(args[[1L]], control_root,
  scientific_root = normalizePath(getwd())), row.names = FALSE)
