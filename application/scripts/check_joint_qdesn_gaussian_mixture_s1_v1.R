#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 3L) {
  stop("Usage: check_joint_qdesn_gaussian_mixture_s1_v1.R CAMPAIGN_ROOT SOURCE_ROOT CONTROL_ROOT",
    call. = FALSE)
}
control_root <- normalizePath(args[[3L]], mustWork = TRUE)
source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_gaussian_mixture_s1_v1_bootstrap.R"))
contract <- app_joint_gaussian_mixture_s1_read_contract(control_root)
scenario_root <- app_joint_gaussian_mixture_s1_scenario_root(args[[1L]], contract)
require_plan <- file.exists(file.path(scenario_root, "s1_worker_plan.csv"))
require_oracle <- file.exists(file.path(scenario_root, "s1_oracle_final_manifest.csv"))
print(app_joint_gaussian_mixture_s1_preflight(args[[1L]], args[[2L]], control_root,
  scientific_root = normalizePath(getwd()), require_plan = require_plan,
  require_oracle = require_oracle), row.names = FALSE)
