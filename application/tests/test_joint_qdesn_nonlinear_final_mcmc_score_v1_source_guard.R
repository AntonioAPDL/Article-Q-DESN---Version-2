#!/usr/bin/env Rscript

local({
  root <- if (dir.exists(file.path(getwd(), "application", "R"))) {
    normalizePath(getwd())
  } else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  guard_path <- file.path(root, "scripts",
    "joint_nonlinear_final_mcmc_score_v1_source_guard.R")
  guard_text <- paste(readLines(guard_path, warn = FALSE), collapse = "\n")
  if (grepl("PENDING_FINAL_VB_CLOSEOUT_HEAD", guard_text, fixed = TRUE)) {
    stopifnot(grepl("PENDING_FINAL_VB_SOURCE_MANIFEST_SHA256", guard_text,
        fixed = TRUE),
      grepl("PENDING_FINAL_MCMC_SCORE_SOURCE_MANIFEST_SHA256", guard_text,
        fixed = TRUE),
      !dir.exists(file.path(root, "application", "cache",
        "joint_qdesn_nonlinear_final_mcmc_score_v1_20261208")))
    cat(paste0("JOINT_NONLINEAR_FINAL_MCMC_SCORE_SOURCE_GUARD_DRAFT_PASS ",
      "checks=2 production_runs=0\n"))
    quit(save = "no", status = 0L)
  }
  env <- new.env(parent = baseenv())
  sys.source(guard_path, envir = env)
  checks <- env$app_check_joint_nonlinear_final_mcmc_score_sources(root)
  stopifnot(length(attr(checks, "authorized_paths")) == 7L)
  constants <- env$app_joint_nonlinear_final_mcmc_score_source_constants()
  manifest <- read.csv(file.path(root, constants$manifest),
    colClasses = "character", check.names = FALSE, stringsAsFactors = FALSE)
  rejected <- 0L
  reject <- function(value) {
    error <- tryCatch({ force(value); NULL }, error = identity)
    stopifnot(inherits(error, "error")); rejected <<- rejected + 1L
  }
  bad_role <- manifest; bad_role$role[[1L]] <- "broadened_authority"
  reject(env$app_joint_nonlinear_final_mcmc_score_source_structure(bad_role))
  bad_path <- manifest; bad_path$path[[2L]] <- bad_path$path[[1L]]
  reject(env$app_joint_nonlinear_final_mcmc_score_source_structure(bad_path))
  bad_hash <- manifest; bad_hash$sha256[[1L]] <- paste(rep("0", 63L), collapse = "")
  reject(env$app_joint_nonlinear_final_mcmc_score_source_structure(bad_hash))
  cat(sprintf(paste0(
    "JOINT_NONLINEAR_FINAL_MCMC_SCORE_SOURCE_GUARD_PASS checks=%d ",
    "mutation_rejections=%d production_runs=0\n"), length(checks), rejected))
})
