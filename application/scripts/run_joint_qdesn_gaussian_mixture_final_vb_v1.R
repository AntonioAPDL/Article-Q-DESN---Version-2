#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 4L) {
  stop("Usage: run_joint_qdesn_gaussian_mixture_final_vb_v1.R RUNTIME_ROOT SOURCE_ROOT CONTROL_ROOT WORKER_ID",
    call. = FALSE)
}
control_root <- normalizePath(args[[3L]], mustWork = TRUE)
source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_gaussian_mixture_final_vb_v1_bootstrap.R"))
app_joint_gaussian_mixture_fvb_run(args[[1L]], args[[2L]], control_root,
  as.integer(args[[4L]]))
