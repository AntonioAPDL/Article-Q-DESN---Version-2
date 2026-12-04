#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 3L) {
  stop("Usage: run_joint_qdesn_asymmetric_tail_final_vb_v1.R CAMPAIGN_ROOT CONTROL_ROOT WORKER_ID",
    call. = FALSE)
}
control_root <- normalizePath(args[[2L]], mustWork = TRUE)
source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_asymmetric_tail_final_vb_v1_bootstrap.R"))
app_joint_asymmetric_tail_fvb_run(args[[1L]], control_root, as.integer(args[[3L]]))
