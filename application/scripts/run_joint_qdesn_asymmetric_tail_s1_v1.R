#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 4L || !args[[3L]] %in% c("oracle", "s1")) {
  stop("Usage: run_joint_qdesn_asymmetric_tail_s1_v1.R CAMPAIGN_ROOT CONTROL_ROOT STAGE WORKER_ID",
    call. = FALSE)
}
control_root <- normalizePath(args[[2L]], mustWork = TRUE)
source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_asymmetric_tail_s1_v1_bootstrap.R"))
if (args[[3L]] == "oracle") {
  app_joint_asymmetric_tail_s1_run_oracle(args[[1L]], control_root, as.integer(args[[4L]]))
} else {
  app_joint_asymmetric_tail_s1_run_worker(args[[1L]], control_root, as.integer(args[[4L]]))
}
