#!/usr/bin/env Rscript

local({
  root <- if (dir.exists(file.path(getwd(), "application", "R"))) {
    normalizePath(getwd())
  } else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  env <- new.env(parent = baseenv())
  sys.source(file.path(root, "scripts",
    "joint_gaussian_mixture_final_mcmc_score_v1_source_guard.R"), envir = env)
  checks <- env$app_check_joint_gaussian_mixture_final_mcmc_score_sources(root)
  stopifnot(length(attr(checks, "authorized_paths")) == 7L)
  cat(sprintf(paste0(
    "JOINT_GAUSSIAN_MIXTURE_FINAL_MCMC_SCORE_SOURCE_GUARD_PASS checks=%d ",
    "production_runs=0\n"), length(checks)))
})
