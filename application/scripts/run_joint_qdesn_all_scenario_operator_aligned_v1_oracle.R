#!/usr/bin/env Rscript

source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
args <- commandArgs(TRUE)
if (length(args) == 3L && identical(args[[2L]], "oracle")) args <- args[c(1L, 3L)]
if (length(args) != 2L) stop("Usage: run...oracle.R ROOT [oracle] WORKER_ID", call. = FALSE)
app_joint_aoa_run_oracle(args[[1L]], as.integer(args[[2L]]))
