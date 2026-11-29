#!/usr/bin/env Rscript

source("application/scripts/_joint_qdesn_persistent_tail_operator_aligned_selection_v1_bootstrap.R")
args <- app_parse_args(list(root = "", stage = "", worker_id = NA_integer_))
root <- app_resolve_path(args$root, must_work = TRUE)
stage <- as.character(args$stage); worker_id <- as.integer(args$worker_id)
if (stage == "architecture_context") {
  app_joint_ptoa_run_context(root, worker_id)
} else if (stage %in% c("architecture_score", "prior_score")) {
  app_joint_ptoa_run_score(root, stage, worker_id)
} else if (stage == "final_vb") {
  app_joint_ptoa_run_final_vb(root, worker_id)
} else if (stage == "final_mcmc") {
  app_joint_ptoa_run_final_mcmc(root, worker_id)
} else if (stage == "final_score") {
  app_joint_ptoa_run_final_score(root, worker_id)
} else {
  stop("Unknown operator-aligned worker stage.", call. = FALSE)
}
