#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 5L || !args[[4L]] %in% c("oracle", "s1")) {
  stop("Usage: run_joint_qdesn_gaussian_mixture_s1_v1.R CAMPAIGN_ROOT SOURCE_ROOT CONTROL_ROOT STAGE WORKER_ID",
    call. = FALSE)
}
control_root <- normalizePath(args[[3L]], mustWork = TRUE)
source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_gaussian_mixture_s1_v1_bootstrap.R"))
if (args[[4L]] == "oracle") {
  app_joint_gaussian_mixture_s1_run_oracle(args[[1L]], args[[2L]], control_root,
    as.integer(args[[5L]]))
} else {
  app_joint_gaussian_mixture_s1_run_worker(args[[1L]], args[[2L]], control_root,
    as.integer(args[[5L]]))
}
