#!/usr/bin/env Rscript

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 3L) stop("Usage: check ... SCIENTIFIC_ROOT SCORE_ROOT CONTROL_ROOT")
control_root <- normalizePath(args[[3L]], mustWork = TRUE)
source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_regime_dense19_vb_al_v1_bootstrap.R"), local = TRUE)
verified <- app_joint_regime_d19_verify_sources(args[[1L]], args[[2L]], control_root)
print(data.frame(status = "DENSE19_SOURCE_PREFLIGHT_PASS",
  scientific_head = verified$scientific_git$head,
  score_head = verified$score_git$head,
  source_artifacts = length(verified$artifact_sha256), stringsAsFactors = FALSE),
  row.names = FALSE)
