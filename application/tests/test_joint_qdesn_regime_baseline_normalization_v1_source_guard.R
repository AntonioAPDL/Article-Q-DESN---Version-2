#!/usr/bin/env Rscript

local({
  root <- if (dir.exists(file.path(getwd(), "application", "R"))) {
    normalizePath(getwd())
  } else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  env <- new.env(parent = baseenv())
  sys.source(file.path(root,
    "scripts/joint_regime_baseline_normalization_v1_source_guard.R"), envir = env)
  constants <- env$app_joint_regime_baseline_source_constants()
  manifest <- read.csv(file.path(root, constants$manifest),
    colClasses = "character", check.names = FALSE, stringsAsFactors = FALSE)
  checks <- env$app_check_joint_regime_baseline_sources(root)
  stopifnot(length(attr(checks, "authorized_paths")) == constants$expected_paths)
  rejected <- 0L
  reject <- function(expr) {
    error <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(error, "error")); rejected <<- rejected + 1L
  }
  reject(env$app_check_joint_regime_baseline_sources(root, strrep("0", 64L)))
  reject(env$app_joint_regime_baseline_source_structure(
    manifest[-1L, , drop = FALSE]))
  reject(env$app_joint_regime_baseline_source_structure(
    rbind(manifest, manifest[1L, , drop = FALSE])))
  bad <- manifest; bad$role[[1L]] <- "broad_permission"
  reject(env$app_joint_regime_baseline_source_structure(bad))
  bad <- manifest; bad$sha256[[1L]] <- strrep("0", 64L)
  reject(env$app_joint_regime_baseline_source_bytes(manifest, bad))
  cat(sprintf(paste0("JOINT_REGIME_BASELINE_SOURCE_GUARD_PASS checks=%d ",
    "mutation_rejections=%d production_runs=0\n"), length(checks), rejected))
})
