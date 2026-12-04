#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 2L) {
  stop("Usage: finalize_joint_qdesn_asymmetric_tail_final_vb_v1.R CAMPAIGN_ROOT CONTROL_ROOT",
    call. = FALSE)
}
control_root <- normalizePath(args[[2L]], mustWork = TRUE)
source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_asymmetric_tail_final_vb_v1_bootstrap.R"))
print(app_joint_asymmetric_tail_fvb_finalize(args[[1L]], control_root,
  scientific_root = normalizePath(getwd())), row.names = FALSE)
