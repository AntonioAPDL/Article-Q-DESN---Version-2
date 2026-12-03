#!/usr/bin/env Rscript

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1L) stop("Usage: finalize ... CONTROL_ROOT")
control_root <- normalizePath(args[[1L]], mustWork = TRUE)
source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_regime_dense19_vb_al_v1_bootstrap.R"), local = TRUE)
print(app_joint_regime_d19_finalize(control_root), row.names = FALSE)
