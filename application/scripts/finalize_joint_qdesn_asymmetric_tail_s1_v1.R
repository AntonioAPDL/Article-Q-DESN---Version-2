#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 3L || !args[[3L]] %in% c("oracle", "s1")) {
  stop("Usage: finalize_joint_qdesn_asymmetric_tail_s1_v1.R CAMPAIGN_ROOT CONTROL_ROOT STAGE",
    call. = FALSE)
}
control_root <- normalizePath(args[[2L]], mustWork = TRUE)
source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_asymmetric_tail_s1_v1_bootstrap.R"))
if (args[[3L]] == "oracle") {
  print(app_joint_asymmetric_tail_s1_finalize_oracles(args[[1L]], control_root), row.names = FALSE)
} else {
  print(app_joint_asymmetric_tail_s1_finalize(args[[1L]], control_root,
    scientific_root = normalizePath(getwd())), row.names = FALSE)
}
