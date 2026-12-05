#!/usr/bin/env Rscript

if (!exists("control_root", inherits = TRUE)) {
  stop("control_root must be defined before sourcing the RNNC all-scenario bootstrap.",
    call. = FALSE)
}
control_root <- normalizePath(get("control_root", inherits = TRUE), mustWork = TRUE)
repo_root <- control_root

sys.source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R"),
  envir = environment())
sys.source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_regime_rnnc_calibration_v2_bootstrap.R"),
  envir = environment())
sys.source(file.path(control_root, "application", "R",
  "joint_qdesn_regime_rnnc_winner_final_comparison_v1.R"),
  envir = environment())
sys.source(file.path(control_root, "application", "R",
  "joint_qdesn_regime_rnnc_posterior_uq_v1.R"),
  envir = environment())
sys.source(file.path(control_root, "application", "R",
  "joint_qdesn_rnnc_all_scenario_fixed_seed_v1.R"),
  envir = environment())
