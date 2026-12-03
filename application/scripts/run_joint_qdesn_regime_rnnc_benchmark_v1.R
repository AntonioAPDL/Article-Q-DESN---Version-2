#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) < 3L) {
  stop(paste(
    "Usage: run_joint_qdesn_regime_rnnc_benchmark_v1.R ACTION CONTROL_ROOT ...",
    "Actions:",
    "  prepare_selection SELECTOR_ROOT RNNC_MODULE_ROOT RUNTIME_ROOT",
    "  anchor RUNTIME_ROOT WORKER_ID",
    "  finalize_anchor RUNTIME_ROOT",
    "  expansion RUNTIME_ROOT WORKER_ID",
    "  finalize_expansion RUNTIME_ROOT",
    "  prepare_final RUNTIME_ROOT FINAL_ROOT",
    "  final RUNTIME_ROOT WORKER_ID",
    "  finalize_final RUNTIME_ROOT",
    "  status RUNTIME_ROOT", sep = "\n"), call. = FALSE)
}

action <- args[[1L]]
control_root <- normalizePath(args[[2L]], mustWork = TRUE)
source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_regime_rnnc_benchmark_v1_bootstrap.R"), local = environment())
rest <- args[-c(1L, 2L)]
require_n <- function(n) {
  if (length(rest) != n) stop(sprintf("Action '%s' requires %d argument(s).",
    action, n), call. = FALSE)
}

if (action == "prepare_selection") {
  require_n(3L)
  print(app_rnnc_prepare_selection(rest[[1L]], rest[[2L]], rest[[3L]],
    control_root), row.names = FALSE)
} else if (action == "anchor") {
  require_n(2L)
  app_rnnc_run_selection_worker(rest[[1L]], "anchor", as.integer(rest[[2L]]),
    control_root)
} else if (action == "finalize_anchor") {
  require_n(1L)
  print(app_rnnc_finalize_anchor(rest[[1L]], control_root), row.names = FALSE)
} else if (action == "expansion") {
  require_n(2L)
  app_rnnc_run_selection_worker(rest[[1L]], "expansion", as.integer(rest[[2L]]),
    control_root)
} else if (action == "finalize_expansion") {
  require_n(1L)
  print(app_rnnc_finalize_expansion(rest[[1L]], control_root), row.names = FALSE)
} else if (action == "prepare_final") {
  require_n(2L)
  print(app_rnnc_prepare_final(rest[[1L]], rest[[2L]], control_root), row.names = FALSE)
} else if (action == "final") {
  require_n(2L)
  app_rnnc_run_final_worker(rest[[1L]], as.integer(rest[[2L]]), control_root)
} else if (action == "finalize_final") {
  require_n(1L)
  print(app_rnnc_finalize_final(rest[[1L]], control_root), row.names = FALSE)
} else if (action == "status") {
  require_n(1L)
  print(app_rnnc_status(rest[[1L]], control_root), row.names = FALSE)
} else {
  stop("Unknown action: ", action, call. = FALSE)
}
