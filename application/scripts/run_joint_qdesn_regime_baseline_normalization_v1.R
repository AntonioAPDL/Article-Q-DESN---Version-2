#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) < 3L) {
  stop(paste(
    "Usage: run_joint_qdesn_regime_baseline_normalization_v1.R ACTION CONTROL_ROOT ...",
    "Actions:",
    "  prepare HISTORICAL_ROOT CORRECTED_ROOT CAMPAIGN_ROOT SELECTED_ROOT RUNTIME_ROOT",
    "  score RUNTIME_ROOT WORKER_ID",
    "  finalize RUNTIME_ROOT",
    "  status RUNTIME_ROOT",
    sep = "\n"), call. = FALSE)
}

action <- args[[1L]]
control_root <- normalizePath(args[[2L]], mustWork = TRUE)
source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_regime_baseline_normalization_v1_bootstrap.R"),
  local = environment())
rest <- args[-c(1L, 2L)]

require_n <- function(n) {
  if (length(rest) != n) stop(sprintf(
    "Action '%s' requires %d argument(s); received %d.",
    action, n, length(rest)), call. = FALSE)
}

if (identical(action, "prepare")) {
  require_n(5L)
  print(app_joint_regime_baseline_prepare(rest[[1L]], rest[[2L]], rest[[3L]],
    rest[[4L]], rest[[5L]], control_root), row.names = FALSE)
} else if (identical(action, "score")) {
  require_n(2L)
  app_joint_regime_baseline_run_score(rest[[1L]], as.integer(rest[[2L]]),
    control_root)
} else if (identical(action, "finalize")) {
  require_n(1L)
  print(app_joint_regime_baseline_finalize(rest[[1L]], control_root),
    row.names = FALSE)
} else if (identical(action, "status")) {
  require_n(1L)
  print(app_joint_regime_baseline_status(rest[[1L]], control_root),
    row.names = FALSE)
} else {
  stop(sprintf("Unknown action: %s", action), call. = FALSE)
}
