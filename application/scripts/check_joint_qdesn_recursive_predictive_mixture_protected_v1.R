#!/usr/bin/env Rscript

source("application/scripts/_joint_qdesn_recursive_predictive_mixture_protected_v1_bootstrap.R")
args <- app_parse_args(list(root = "")); root <- app_resolve_path(args$root, must_work = TRUE)
stages <- c("qualification_context", "qualification", "mcmc", "mcmc_score")
health <- app_bind_rows_fill(lapply(stages, function(stage) app_joint_qmixpc_stage_health(root, stage)))
app_write_csv(health, file.path(root, "health_summary.csv"))
print(health, row.names = FALSE)
