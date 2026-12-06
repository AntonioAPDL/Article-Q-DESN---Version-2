#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 2L) {
  stop("Usage: status_joint_qdesn_gaussian_mixture_r1b_v1.R CAMPAIGN_ROOT CONTROL_ROOT",
    call. = FALSE)
}
control_root <- normalizePath(args[[2L]], mustWork = TRUE)
source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
source(file.path(control_root, "application", "R",
  "joint_qdesn_gaussian_mixture_r1b_v1.R"))

control <- app_joint_gmb_r1b_read_contract(control_root)
scenario_root <- app_joint_aoa_scenario_root(args[[1L]], control$scenario_id)
plan <- app_read_csv(file.path(scenario_root, "r1b_worker_plan.csv"))
worker_dirs <- vapply(plan$r1b_worker_id, function(id) {
  app_joint_aoa_worker_dir(scenario_root, "r1b", id)
}, character(1L))
complete <- file.exists(file.path(worker_dirs, "DONE"))
failed <- file.exists(file.path(worker_dirs, "failure.txt"))
decision_path <- file.path(scenario_root, "r1b_decision.csv")
decision <- if (file.exists(decision_path)) {
  app_read_csv(decision_path)$status[[1L]]
} else if (all(complete)) {
  "R1B_WORKERS_COMPLETE_FINALIZATION_PENDING"
} else {
  "R1B_RUNNING_OR_NOT_LAUNCHED"
}

manifest_verified <- FALSE
if (file.exists(file.path(scenario_root, "r1b_final_manifest.csv"))) {
  verification <- app_joint_shared_verify_manifest(scenario_root,
    file.path(scenario_root, "r1b_final_manifest.csv"))
  manifest_verified <- nrow(verification) > 0L && all(verification$verified)
}
health <- data.frame(
  scenario_id = control$scenario_id,
  status = decision,
  expected = nrow(plan),
  complete = sum(complete),
  failed = sum(failed),
  remaining = sum(!complete),
  final_manifest_verified = manifest_verified,
  protected_arm_b_opened = FALSE,
  article_updated = FALSE,
  stringsAsFactors = FALSE)
print(health, row.names = FALSE)
if (any(failed)) quit(status = 1L)
if (all(complete) && (!file.exists(decision_path) || !manifest_verified)) {
  quit(status = 1L)
}
