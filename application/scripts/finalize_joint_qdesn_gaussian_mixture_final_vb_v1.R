#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 3L) {
  stop("Usage: finalize_joint_qdesn_gaussian_mixture_final_vb_v1.R RUNTIME_ROOT SOURCE_ROOT CONTROL_ROOT",
    call. = FALSE)
}
control_root <- normalizePath(args[[3L]], mustWork = TRUE)
source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_gaussian_mixture_final_vb_v1_bootstrap.R"))
print(app_joint_gaussian_mixture_fvb_finalize(args[[1L]], args[[2L]], control_root,
  scientific_root = normalizePath(getwd())), row.names = FALSE)
