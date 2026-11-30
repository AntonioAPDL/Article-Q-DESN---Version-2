#!/usr/bin/env Rscript

source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
args <- commandArgs(TRUE)
root <- if (length(args)) args[[1L]] else app_joint_aoa_default_root()
print(app_joint_aoa_finalize_oracles(root))
