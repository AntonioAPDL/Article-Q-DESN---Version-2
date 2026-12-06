#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 4L) {
  stop("Usage: finalize_joint_qdesn_student_t_rhs_frontier_v2.R RUNTIME_ROOT SOURCE_ROOT CONTROL_ROOT STAGE",
    call. = FALSE)
}
control_root <- normalizePath(args[[3L]], mustWork = TRUE)
source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
source(file.path(control_root, "application", "R", "joint_qdesn_student_t_r1b_v1.R"))
source(file.path(control_root, "application", "R",
  "joint_qdesn_student_t_local_expansion_v1.R"))
source(file.path(control_root, "application", "R", "joint_qdesn_student_t_r2_v1.R"))
source(file.path(control_root, "application", "R", "joint_qdesn_student_t_r3_v1.R"))
source(file.path(control_root, "application", "R", "joint_qdesn_student_t_rhs_v1.R"))
source(file.path(control_root, "application", "R",
  "joint_qdesn_student_t_rhs_frontier_v2.R"))
print(app_joint_stt_rhsf_finalize(args[[1L]], args[[2L]], control_root, args[[4L]],
  scientific_root = normalizePath(getwd())), row.names = FALSE)
