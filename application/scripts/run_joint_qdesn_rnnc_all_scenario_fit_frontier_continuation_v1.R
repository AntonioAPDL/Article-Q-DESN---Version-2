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
sys.source(file.path(control_root, "application", "R",
  "joint_qdesn_rnnc_all_scenario_fit_frontier_continuation_v1.R"),
  envir = environment())

require_n <- function(n) {
  if (length(rest) != n) {
    stop(sprintf("Action '%s' requires %d argument(s).", action, n),
      call. = FALSE)
  }
}

if (action == "verify_source") {
  require_n(1L)
  print(app_rnnc_frontier_verify_source(control_root, rest[[1L]])$receipt,
    row.names = FALSE)
} else if (action == "adopt_import") {
  require_n(2L)
  print(app_rnnc_frontier_adopt_import(control_root, rest[[1L]], rest[[2L]]),
    row.names = FALSE)
} else if (action == "finalize_expansion") {
  require_n(1L)
  print(app_rnnc_frontier_finalize_expansion(rest[[1L]], control_root),
    row.names = FALSE)
} else if (action == "status") {
  require_n(1L)
  print(app_rnnc_all_status(rest[[1L]], control_root), row.names = FALSE)
} else {
  stop("Unknown RNNC fit-frontier continuation action: ", action,
    call. = FALSE)
}
