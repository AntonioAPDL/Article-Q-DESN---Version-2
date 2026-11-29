#!/usr/bin/env Rscript

source("application/scripts/_joint_qdesn_recursive_predictive_mixture_protected_v1_bootstrap.R")
args <- app_parse_args(list(root = "", stage = "closeout")); root <- app_resolve_path(args$root, must_work = TRUE)
if (args$stage == "mcmc") {
  print(app_joint_qmixpc_finalize_mcmc(root), row.names = FALSE)
} else if (args$stage == "closeout") {
  result <- app_joint_qmixpc_finalize(root)
  cat(result$status, "\n")
  print(result$decisions, row.names = FALSE)
} else stop("Unknown protected-confirmation finalization stage.", call. = FALSE)
