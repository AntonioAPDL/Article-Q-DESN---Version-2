#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 2L) {
  stop("Usage: finalize_joint_qdesn_regime_exal_mcmc_sentinel_v1.R RUNTIME_ROOT CONTROL_ROOT",
    call. = FALSE)
}
control_root <- normalizePath(args[[2L]], mustWork = TRUE)
source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_regime_exal_diagnostic_mcmc_v1_bootstrap.R"))
print(app_joint_regime_diag_finalize_d2(args[[1L]], control_root), row.names = FALSE)
