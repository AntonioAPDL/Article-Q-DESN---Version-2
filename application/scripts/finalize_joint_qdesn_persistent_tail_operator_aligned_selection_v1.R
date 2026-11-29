#!/usr/bin/env Rscript

source("application/scripts/_joint_qdesn_persistent_tail_operator_aligned_selection_v1_bootstrap.R")
args <- app_parse_args(list(root = "", stage = ""))
root <- app_resolve_path(args$root, must_work = TRUE)
stage <- as.character(args$stage)
result <- switch(stage,
  architecture = app_joint_ptoa_finalize_architecture(root),
  prior = app_joint_ptoa_finalize_prior(root),
  selection = app_joint_ptoa_finalize_selection(root),
  prepare_final = app_joint_ptoa_prepare_final(root),
  final_vb = app_joint_ptoa_finalize_final_vb(root),
  final_mcmc = app_joint_ptoa_finalize_final_mcmc(root),
  final_score = app_joint_ptoa_finalize_final_score(root),
  stop("Unknown operator-aligned finalization stage.", call. = FALSE))
print(result)
