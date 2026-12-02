#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 3L || !args[[2L]] %in% c("independent", "joint")) {
  stop("Usage: finalize_joint_qdesn_regime_exal_diagnostic_vb_v1.R RUNTIME_ROOT independent|joint CONTROL_ROOT",
    call. = FALSE)
}
control_root <- normalizePath(args[[3L]], mustWork = TRUE)
source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_regime_exal_diagnostic_mcmc_v1_bootstrap.R"))
decision <- if (args[[2L]] == "independent") {
  app_joint_regime_diag_finalize_d1_independent(args[[1L]], control_root)
} else {
  app_joint_regime_diag_finalize_d1_joint(args[[1L]], control_root)
}
print(decision, row.names = FALSE)
