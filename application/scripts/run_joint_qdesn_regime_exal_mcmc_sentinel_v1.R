#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 3L) {
  stop("Usage: run_joint_qdesn_regime_exal_mcmc_sentinel_v1.R RUNTIME_ROOT CONTROL_ROOT WORKER_ID",
    call. = FALSE)
}
control_root <- normalizePath(args[[2L]], mustWork = TRUE)
source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_regime_exal_diagnostic_mcmc_v1_bootstrap.R"))
app_joint_regime_diag_run_d2(args[[1L]], as.integer(args[[3L]]), control_root)
