#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 2L) {
  stop("Usage: check_joint_qdesn_asymmetric_tail_s1_v1.R CAMPAIGN_ROOT CONTROL_ROOT",
    call. = FALSE)
}
control_root <- normalizePath(args[[2L]], mustWork = TRUE)
source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_asymmetric_tail_s1_v1_bootstrap.R"))
contract <- app_joint_asymmetric_tail_s1_read_contract(control_root)
scenario_root <- app_joint_aoa_scenario_root(args[[1L]], contract$scenario_id)
require_plan <- file.exists(file.path(scenario_root, "s1_worker_plan.csv"))
require_oracle <- file.exists(file.path(scenario_root, "s1_oracle_final_manifest.csv"))
print(app_joint_asymmetric_tail_s1_preflight(args[[1L]], control_root,
  scientific_root = normalizePath(getwd()), require_plan = require_plan,
  require_oracle = require_oracle), row.names = FALSE)
