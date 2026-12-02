#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 2L) {
  stop("Usage: status_joint_qdesn_regime_exal_diagnostic_mcmc_v1.R RUNTIME_ROOT CONTROL_ROOT",
    call. = FALSE)
}
control_root <- normalizePath(args[[2L]], mustWork = TRUE)
source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_regime_exal_diagnostic_mcmc_v1_bootstrap.R"))
print(app_joint_regime_diag_status(args[[1L]]), row.names = FALSE)
