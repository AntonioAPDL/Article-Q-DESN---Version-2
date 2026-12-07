#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 3L) {
  stop("Usage: check_joint_qdesn_gaussian_mixture_final_vb_v1.R RUNTIME_ROOT SOURCE_ROOT CONTROL_ROOT",
    call. = FALSE)
}
control_root <- normalizePath(args[[3L]], mustWork = TRUE)
source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_gaussian_mixture_final_vb_v1_bootstrap.R"))
contract <- app_joint_gaussian_mixture_fvb_read_contract(control_root)
scenario_root <- app_joint_gaussian_mixture_fvb_scenario_root(args[[1L]], contract)
prepared <- file.exists(file.path(scenario_root, "final", "preparation_manifest.csv"))
print(app_joint_gaussian_mixture_fvb_preflight(args[[1L]], args[[2L]], control_root,
  scientific_root = normalizePath(getwd()), require_prepared = prepared), row.names = FALSE)
