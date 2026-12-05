#!/usr/bin/env Rscript

local({
  root <- if (dir.exists(file.path(getwd(), "application", "R"))) normalizePath(getwd()) else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  environment <- new.env(parent = baseenv())
  sys.source(file.path(root, "scripts/joint_regime_rnnc_calibration_v2_source_guard.R"),
    envir = environment)
  constants <- environment$app_rnnc_v2_source_constants()
  manifest <- read.csv(file.path(root, constants$manifest), colClasses = "character",
    check.names = FALSE, stringsAsFactors = FALSE)
  additive <- read.csv(file.path(root, constants$additive_manifest),
    colClasses = "character", check.names = FALSE, stringsAsFactors = FALSE)
  checks <- environment$app_check_rnnc_v2_sources(root)
  stopifnot(length(attr(checks, "extension_authorized_paths")) ==
    constants$expected_paths,
    length(attr(checks, "additive_authorized_paths")) ==
      constants$expected_additive_paths)
  rejected <- 0L
  reject <- function(expr) {
    error <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(error, "error")); rejected <<- rejected + 1L
  }
  reject(environment$app_check_rnnc_v2_sources(root, strrep("0", 64L)))
  reject(environment$app_rnnc_v2_source_structure(manifest[-1L, , drop = FALSE]))
  reject(environment$app_rnnc_v2_source_structure(rbind(manifest, manifest[1L, ])))
  bad <- manifest; bad$role[[1L]] <- "broad_permission"
  reject(environment$app_rnnc_v2_source_structure(bad))
  bad <- manifest; bad$sha256[[1L]] <- strrep("0", 64L)
  reject(environment$app_rnnc_v2_source_bytes(manifest, bad))
  reject(environment$app_rnnc_v2_additive_structure(additive[-1L, , drop = FALSE]))
  reject(environment$app_rnnc_v2_additive_structure(rbind(additive, additive[1L, ])))
  bad <- additive; bad$role[[1L]] <- "broad_permission"
  reject(environment$app_rnnc_v2_additive_structure(bad))
  bad <- additive; bad$sha256[[1L]] <- strrep("0", 64L)
  reject(environment$app_rnnc_v2_additive_bytes(additive, bad))
  cat(sprintf("JOINT_REGIME_RNNC_CALIBRATION_V2_SOURCE_GUARD_PASS checks=%d mutation_rejections=%d production_runs=0\n",
    length(checks), rejected))
})
