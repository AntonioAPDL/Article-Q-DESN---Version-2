#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 3L) {
  stop("Usage: finalize_joint_qdesn_gaussian_mixture_m1_v1.R RUNTIME_ROOT SOURCE_ROOT CONTROL_ROOT",
    call. = FALSE)
}
control_root <- normalizePath(args[[3L]], mustWork = TRUE)
source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
source(file.path(control_root, "application", "R", "joint_qdesn_gaussian_mixture_r1b_v1.R"))
source(file.path(control_root, "application", "R",
  "joint_qdesn_gaussian_mixture_local_expansion_v1.R"))
source(file.path(control_root, "application", "R", "joint_qdesn_gaussian_mixture_r2_v1.R"))
source(file.path(control_root, "application", "R", "joint_qdesn_gaussian_mixture_r3_v1.R"))
source(file.path(control_root, "application", "R", "joint_qdesn_gaussian_mixture_rhs_frontier_v1.R"))
source(file.path(control_root, "application", "R", "joint_qdesn_gaussian_mixture_m1_v1.R"))
print(app_joint_gaussian_mixture_m1_finalize(args[[1L]], args[[2L]], control_root,
  scientific_root = normalizePath(getwd())), row.names = FALSE)
