#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 4L || !args[[3L]] %in% c("independent", "joint")) {
  stop("Usage: run_joint_qdesn_regime_exal_diagnostic_vb_v1.R RUNTIME_ROOT CONTROL_ROOT independent|joint WORKER_ID",
    call. = FALSE)
}
control_root <- normalizePath(args[[2L]], mustWork = TRUE)
source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_regime_exal_diagnostic_mcmc_v1_bootstrap.R"))
app_joint_regime_diag_run_d1(args[[1L]], args[[3L]], as.integer(args[[4L]]),
  control_root)
