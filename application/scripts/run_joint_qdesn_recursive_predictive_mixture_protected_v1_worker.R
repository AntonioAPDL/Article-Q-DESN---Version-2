#!/usr/bin/env Rscript

source("application/scripts/_joint_qdesn_recursive_predictive_mixture_protected_v1_bootstrap.R")
args <- app_parse_args(list(root = "", stage = "", worker_id = NA_integer_))
root <- app_resolve_path(args$root, must_work = TRUE)
stage <- as.character(args$stage); worker_id <- as.integer(args$worker_id)
app_joint_pht8_verify_plan(root, stage)
if (stage == "qualification_context") {
  app_joint_pht8_run_context(root, stage, worker_id)
} else if (stage == "qualification") {
  app_joint_pht8_run_vb(root, stage, worker_id)
} else if (stage == "mcmc") {
  app_joint_pht8_run_mcmc(root, worker_id)
} else if (stage == "mcmc_score") {
  app_joint_qmixpc_run_score(root, worker_id)
} else {
  stop("Unknown protected-confirmation stage.", call. = FALSE)
}
