#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) < 3L) {
  stop(paste(
    "Usage: run_joint_qdesn_regime_final_mcmc_score_v1.R ACTION CONTROL_ROOT ...",
    "Actions:",
    "  prepare SCIENTIFIC_ROOT DIAGNOSTIC_ROOT RUNTIME_ROOT",
    "  mcmc RUNTIME_ROOT WORKER_ID",
    "  finalize_mcmc RUNTIME_ROOT",
    "  oracle RUNTIME_ROOT WORKER_ID",
    "  finalize_oracle RUNTIME_ROOT",
    "  score RUNTIME_ROOT WORKER_ID",
    "  finalize_score RUNTIME_ROOT",
    "  atlas SCIENTIFIC_ROOT DIAGNOSTIC_ROOT OUTPUT_PDF",
    "  status RUNTIME_ROOT",
    sep = "\n"), call. = FALSE)
}

action <- args[[1L]]
control_root <- normalizePath(args[[2L]], mustWork = TRUE)
source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_regime_final_mcmc_score_v1_bootstrap.R"), local = environment())
rest <- args[-c(1L, 2L)]

require_n <- function(n) {
  if (length(rest) != n) {
    stop(sprintf("Action '%s' requires %d argument(s); received %d.",
      action, n, length(rest)), call. = FALSE)
  }
}

if (identical(action, "prepare")) {
  require_n(3L)
  print(app_joint_regime_final_prepare(rest[[1L]], rest[[2L]], rest[[3L]],
    control_root), row.names = FALSE)
} else if (identical(action, "mcmc")) {
  require_n(2L)
  app_joint_regime_final_run_mcmc(rest[[1L]], as.integer(rest[[2L]]), control_root)
} else if (identical(action, "finalize_mcmc")) {
  require_n(1L)
  print(app_joint_regime_final_finalize_mcmc(rest[[1L]], control_root),
    row.names = FALSE)
} else if (identical(action, "oracle")) {
  require_n(2L)
  app_joint_regime_final_run_oracle(rest[[1L]], as.integer(rest[[2L]]), control_root)
} else if (identical(action, "finalize_oracle")) {
  require_n(1L)
  print(app_joint_regime_final_finalize_oracle(rest[[1L]], control_root),
    row.names = FALSE)
} else if (identical(action, "score")) {
  require_n(2L)
  app_joint_regime_final_run_score(rest[[1L]], as.integer(rest[[2L]]), control_root)
} else if (identical(action, "finalize_score")) {
  require_n(1L)
  print(app_joint_regime_final_finalize_score(rest[[1L]], control_root),
    row.names = FALSE)
} else if (identical(action, "atlas")) {
  require_n(3L)
  cat(app_joint_regime_final_render_preliminary_atlas(rest[[1L]], rest[[2L]],
    rest[[3L]], control_root), "\n")
} else if (identical(action, "status")) {
  require_n(1L)
  print(app_joint_regime_final_status(rest[[1L]], control_root), row.names = FALSE)
} else {
  stop(sprintf("Unknown action: %s", action), call. = FALSE)
}
