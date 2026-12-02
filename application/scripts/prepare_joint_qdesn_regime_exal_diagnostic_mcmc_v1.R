#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 3L) {
  stop("Usage: prepare_joint_qdesn_regime_exal_diagnostic_mcmc_v1.R SOURCE_SCENARIO_ROOT RUNTIME_ROOT CONTROL_ROOT",
    call. = FALSE)
}
control_root <- normalizePath(args[[3L]], mustWork = TRUE)
source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_regime_exal_diagnostic_mcmc_v1_bootstrap.R"))
print(app_joint_regime_diag_prepare(args[[1L]], args[[2L]], control_root),
  row.names = FALSE)
