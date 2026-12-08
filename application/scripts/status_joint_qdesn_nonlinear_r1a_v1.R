#!/usr/bin/env Rscript

repo_root <- normalizePath(getwd())
source(file.path(repo_root, "application", "scripts",
  "_joint_qdesn_nonlinear_r1a_v1_bootstrap.R"))
args <- commandArgs(TRUE)
root <- if (length(args)) args[[1L]] else app_joint_nonlinear_r1a_default_root(repo_root)
print(app_joint_nonlinear_r1a_status(root), row.names = FALSE)
