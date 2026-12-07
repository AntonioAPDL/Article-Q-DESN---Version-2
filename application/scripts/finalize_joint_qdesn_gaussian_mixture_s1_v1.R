#!/usr/bin/env Rscript

args <- commandArgs(TRUE)
if (length(args) != 4L || !args[[4L]] %in% c("oracle", "s1")) {
  stop("Usage: finalize_joint_qdesn_gaussian_mixture_s1_v1.R CAMPAIGN_ROOT SOURCE_ROOT CONTROL_ROOT STAGE",
    call. = FALSE)
}
control_root <- normalizePath(args[[3L]], mustWork = TRUE)
source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_gaussian_mixture_s1_v1_bootstrap.R"))
if (args[[4L]] == "oracle") {
  print(app_joint_gaussian_mixture_s1_finalize_oracles(args[[1L]], args[[2L]], control_root),
    row.names = FALSE)
} else {
  print(app_joint_gaussian_mixture_s1_finalize(args[[1L]], args[[2L]], control_root,
    scientific_root = normalizePath(getwd())), row.names = FALSE)
}
