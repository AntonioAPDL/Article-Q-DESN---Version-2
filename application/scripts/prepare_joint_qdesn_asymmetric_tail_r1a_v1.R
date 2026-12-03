#!/usr/bin/env Rscript

repo_root <- normalizePath(getwd())
source(file.path(repo_root, "application", "scripts",
  "_joint_qdesn_asymmetric_tail_r1a_v1_bootstrap.R"))
args <- commandArgs(TRUE)
if (length(args) != 3L) {
  stop("Usage: prepare...R SOURCE_CAMPAIGN_ROOT PREDECESSOR_ROOT RUNTIME_ROOT",
    call. = FALSE)
}
print(app_joint_asym_r1a_prepare(args[[1L]], args[[2L]], args[[3L]], repo_root),
  row.names = FALSE)
