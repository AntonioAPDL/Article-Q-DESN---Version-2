#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 2L) {
  stop("Usage: status_joint_qdesn_asymmetric_tail_s1_v1.R CAMPAIGN_ROOT CONTROL_ROOT",
    call. = FALSE)
}
control_root <- normalizePath(args[[2L]], mustWork = TRUE)
source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_asymmetric_tail_s1_v1_bootstrap.R"))
contract <- app_joint_asymmetric_tail_s1_read_contract(control_root)
scenario_root <- app_joint_aoa_scenario_root(args[[1L]], contract$scenario_id)
if (file.exists(file.path(scenario_root, "s1_oracle_worker_plan.csv"))) {
  print(app_joint_asymmetric_tail_s1_oracle_health(scenario_root), row.names = FALSE)
}
if (file.exists(file.path(scenario_root, "s1_worker_plan.csv"))) {
  print(app_joint_asymmetric_tail_s1_health(scenario_root), row.names = FALSE)
}
for (file in c("s1_oracle_decision.csv", "s1_decision.csv")) {
  path <- file.path(scenario_root, file)
  if (file.exists(path)) print(app_read_csv(path), row.names = FALSE)
}
