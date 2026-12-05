#!/usr/bin/env Rscript

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 2L) {
  stop("Usage: run ... COMMAND CONTROL_ROOT [COMMAND ARGS]", call. = FALSE)
}
command <- args[[1L]]
control_root <- normalizePath(args[[2L]], mustWork = TRUE)
rest <- args[-c(1L, 2L)]
sys.source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_regime_rnnc_calibration_v2_bootstrap.R"),
  envir = environment())
sys.source(file.path(control_root, "application", "R",
  "joint_qdesn_regime_rnnc_winner_final_comparison_v1.R"),
  envir = environment())
sys.source(file.path(control_root, "application", "R",
  "joint_qdesn_regime_rnnc_posterior_uq_v1.R"),
  envir = environment())

if (command == "prepare" && length(rest) == 3L) {
  print(app_rnnc_uq_prepare(rest[[1L]], rest[[2L]], rest[[3L]],
    control_root), row.names = FALSE)
} else if (command == "fit-worker" && length(rest) == 2L) {
  app_rnnc_uq_run_fit_worker(rest[[1L]], as.integer(rest[[2L]]), control_root)
} else if (command == "uq-worker" && length(rest) == 2L) {
  app_rnnc_uq_run_worker(rest[[1L]], as.integer(rest[[2L]]), control_root)
} else if (command == "finalize" && length(rest) == 1L) {
  print(app_rnnc_uq_finalize(rest[[1L]], control_root), row.names = FALSE)
} else if (command == "status" && length(rest) == 1L) {
  print(app_rnnc_uq_status(rest[[1L]]), row.names = FALSE)
} else if (command == "mark-state" && length(rest) %in% c(2L, 3L)) {
  app_rnnc_uq_mark_state(rest[[1L]], rest[[2L]],
    if (length(rest) == 3L) rest[[3L]] else "")
} else {
  stop("Invalid RNNC posterior-UQ command or arguments.", call. = FALSE)
}
