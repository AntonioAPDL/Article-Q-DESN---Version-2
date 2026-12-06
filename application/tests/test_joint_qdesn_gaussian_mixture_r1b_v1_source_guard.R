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
    "joint_gaussian_mixture_r1b_v1_source_guard.R"), envir = env)
  checks <- env$app_check_joint_gaussian_mixture_r1b_sources(root)
  stopifnot(length(attr(checks, "authorized_paths")) == 8L)
  constants <- env$app_joint_gaussian_mixture_r1b_source_constants()
  manifest <- read.csv(file.path(root, constants$manifest),
    colClasses = "character", check.names = FALSE, stringsAsFactors = FALSE)
  rejected <- 0L
  reject <- function(value) {
    error <- tryCatch({ force(value); NULL }, error = identity)
    stopifnot(inherits(error, "error")); rejected <<- rejected + 1L
  }
  bad_role <- manifest; bad_role$role[[1L]] <- "broadened_authority"
  reject(env$app_joint_gaussian_mixture_r1b_source_structure(bad_role))
  bad_path <- manifest; bad_path$path[[2L]] <- bad_path$path[[1L]]
  reject(env$app_joint_gaussian_mixture_r1b_source_structure(bad_path))
  bad_hash <- manifest; bad_hash$sha256[[1L]] <- paste(rep("0", 63L), collapse = "")
  reject(env$app_joint_gaussian_mixture_r1b_source_structure(bad_hash))
  cat(sprintf(
    paste0("JOINT_GAUSSIAN_MIXTURE_R1B_SOURCE_GUARD_PASS checks=%d ",
      "mutation_rejections=%d production_runs=0\n"),
    length(checks), rejected))
})
