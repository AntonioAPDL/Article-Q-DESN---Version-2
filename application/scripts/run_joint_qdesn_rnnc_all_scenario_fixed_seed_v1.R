#!/usr/bin/env Rscript

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 2L) {
  stop("Usage: ACTION CONTROL_ROOT [ACTION ARGUMENTS]", call. = FALSE)
}
action <- args[[1L]]
control_root <- normalizePath(args[[2L]], mustWork = TRUE)
rest <- args[-c(1L, 2L)]
sys.source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_rnnc_all_scenario_fixed_seed_v1_bootstrap.R"),
  envir = environment())

require_n <- function(n) {
  if (length(rest) != n) {
    stop(sprintf("Action '%s' requires %d argument(s).", action, n),
      call. = FALSE)
  }
}

if (action == "prepare") {
  require_n(3L)
  print(app_rnnc_all_prepare(control_root, rest[[1L]], rest[[2L]], rest[[3L]]),
    row.names = FALSE)
} else if (action %in% c("broad", "expansion", "architecture", "calibration",
    "qualification")) {
  require_n(2L)
  app_rnnc_all_run_worker(rest[[1L]], action, as.integer(rest[[2L]]), control_root)
} else if (action == "finalize_broad") {
  require_n(1L)
  print(app_rnnc_all_finalize_broad(rest[[1L]], control_root), row.names = FALSE)
} else if (action == "finalize_expansion") {
  require_n(1L)
  print(app_rnnc_all_finalize_expansion(rest[[1L]], control_root), row.names = FALSE)
} else if (action == "finalize_architecture") {
  require_n(1L)
  print(app_rnnc_all_finalize_architecture(rest[[1L]], control_root), row.names = FALSE)
} else if (action == "finalize_calibration") {
  require_n(1L)
  print(app_rnnc_all_finalize_calibration(rest[[1L]], control_root), row.names = FALSE)
} else if (action == "finalize_qualification") {
  require_n(1L)
  print(app_rnnc_all_finalize_qualification(rest[[1L]], control_root), row.names = FALSE)
} else if (action == "prepare_final") {
  require_n(1L)
  print(app_rnnc_all_prepare_final(rest[[1L]], control_root), row.names = FALSE)
} else if (action == "final") {
  require_n(2L)
  app_rnnc_all_run_final_worker(rest[[1L]], as.integer(rest[[2L]]), control_root)
} else if (action == "finalize_final") {
  require_n(1L)
  print(app_rnnc_all_finalize_final(rest[[1L]], control_root), row.names = FALSE)
} else if (action == "prepare_uq") {
  require_n(1L)
  print(app_rnnc_all_prepare_uq(rest[[1L]], control_root), row.names = FALSE)
} else if (action == "uq") {
  require_n(2L)
  app_rnnc_all_run_uq_worker(rest[[1L]], as.integer(rest[[2L]]), control_root)
} else if (action == "finalize_uq") {
  require_n(1L)
  print(app_rnnc_all_finalize_uq(rest[[1L]], control_root), row.names = FALSE)
} else if (action == "status") {
  require_n(1L)
  print(app_rnnc_all_status(rest[[1L]], control_root), row.names = FALSE)
} else if (action == "finalize_campaign") {
  require_n(1L)
  print(app_rnnc_all_finalize_campaign(rest[[1L]], control_root), row.names = FALSE)
} else {
  stop("Unknown RNNC all-scenario action: ", action, call. = FALSE)
}
