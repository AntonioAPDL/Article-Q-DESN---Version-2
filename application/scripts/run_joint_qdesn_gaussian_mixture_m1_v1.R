#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 4L) {
  stop("Usage: run_joint_qdesn_gaussian_mixture_m1_v1.R RUNTIME_ROOT SOURCE_ROOT CONTROL_ROOT WORKER_ID",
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
app_joint_gaussian_mixture_m1_run_worker(args[[1L]], args[[2L]], control_root,
  as.integer(args[[4L]]))
