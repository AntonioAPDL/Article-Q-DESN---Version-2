#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 2L) {
  stop("Usage: check_joint_qdesn_regime_t1_v1.R CAMPAIGN_ROOT CONTROL_ROOT",
    call. = FALSE)
}
control_root <- normalizePath(args[[2L]], mustWork = TRUE)
source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_regime_t1_v1_bootstrap.R"))
scenario_root <- app_joint_aoa_scenario_root(args[[1L]])
require_oracle <- file.exists(file.path(scenario_root, "t1_oracle_final_manifest.csv"))
print(app_joint_regime_t1_preflight(args[[1L]], control_root,
  scientific_root = normalizePath(getwd()), require_oracle = require_oracle),
  row.names = FALSE)
