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
    "joint_student_t_r2_closeout_fix_v1_source_guard.R"), envir = env)
  checks <- env$app_check_joint_student_t_r2_closeout_fix_sources(root)
  stopifnot(length(attr(checks, "authorized_paths")) == 4L)
  cat(sprintf(
    "JOINT_STUDENT_T_R2_CLOSEOUT_FIX_SOURCE_GUARD_PASS checks=%d production_runs=0\n",
    length(checks)))
})
