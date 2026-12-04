#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) < 3L) stop("Usage: ACTION CONTROL_ROOT ...", call. = FALSE)
action <- args[[1L]]
control_root <- normalizePath(args[[2L]], mustWork = TRUE)
source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_regime_rnnc_calibration_v2_bootstrap.R"), local = environment())
rest <- args[-c(1L, 2L)]
require_n <- function(n) if (length(rest) != n) stop(sprintf(
  "Action '%s' requires %d argument(s).", action, n), call. = FALSE)

if (action == "prepare") {
  require_n(3L)
  print(app_rnnc_v2_prepare(rest[[1L]], rest[[2L]], rest[[3L]], control_root),
    row.names = FALSE)
} else if (action %in% c("broad", "architecture", "calibration", "qualification")) {
  require_n(2L)
  app_rnnc_v2_run_worker(rest[[1L]], action, as.integer(rest[[2L]]), control_root)
} else if (action == "finalize_broad") {
  require_n(1L); print(app_rnnc_v2_finalize_broad(rest[[1L]], control_root), row.names = FALSE)
} else if (action == "finalize_architecture") {
  require_n(1L); print(app_rnnc_v2_finalize_architecture(rest[[1L]], control_root), row.names = FALSE)
} else if (action == "finalize_calibration") {
  require_n(1L); print(app_rnnc_v2_finalize_calibration(rest[[1L]], control_root), row.names = FALSE)
} else if (action == "finalize_qualification") {
  require_n(1L); print(app_rnnc_v2_finalize_qualification(rest[[1L]], control_root), row.names = FALSE)
} else if (action == "status") {
  require_n(1L); print(app_rnnc_v2_status(rest[[1L]], control_root), row.names = FALSE)
} else stop("Unknown RNNC V2 action: ", action, call. = FALSE)
