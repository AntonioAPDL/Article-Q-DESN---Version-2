#!/usr/bin/env Rscript

local({
  root <- if (dir.exists(file.path(getwd(), "application", "R"))) normalizePath(getwd()) else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  old <- getwd(); on.exit(setwd(old), add = TRUE); setwd(root)
  source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
  source("application/R/joint_qdesn_student_t_r1b_v1.R")
  source("application/R/joint_qdesn_student_t_local_expansion_v1.R")
  source("application/R/joint_qdesn_student_t_r2_v1.R")
  source("application/R/joint_qdesn_student_t_r2_closeout_fix_v1.R")
  checks <- 0L
  check <- function(value, label) {
    stopifnot(isTRUE(value)); checks <<- checks + 1L
  }

  constants <- app_joint_stt_r2_closeout_fix_constants()
  check(identical(constants$worker_control_head,
    "8ff216e4794f928731089908f193be7c76abbcd8") &&
    identical(constants$worker_control_module_sha256,
      "86facf9b67c11daa55c3b46044c89367ced6c59b9d2503faf69878958d2aafaf") &&
    constants$expected_workers == 1416L,
    "frozen worker identities")
  check(exists("app_joint_stt_r1b_apply_screen_rules", mode = "function") &&
    !exists("app_joint_aoa_r1b_apply_screen_rules", envir = .GlobalEnv,
      inherits = FALSE), "root failure is an absent case-dispatch symbol")
  assign("app_joint_aoa_r1b_apply_screen_rules",
    app_joint_stt_r1b_apply_screen_rules, envir = .GlobalEnv)
  on.exit(rm("app_joint_aoa_r1b_apply_screen_rules", envir = .GlobalEnv), add = TRUE)
  check(identical(body(app_joint_aoa_r1b_apply_screen_rules),
    body(app_joint_stt_r1b_apply_screen_rules)),
    "repair dispatches to the already tracked Student-t rule")

  driver <- paste(readLines(
    "application/scripts/finalize_joint_qdesn_student_t_r2_closeout_fix_v1.R",
    warn = FALSE), collapse = "\n")
  module <- paste(deparse(app_joint_stt_r2_closeout_fix_finalize), collapse = "\n")
  check(grepl("app_joint_stt_r1b_apply_screen_rules", module, fixed = TRUE) &&
    grepl("workers_rerun = 0L", module, fixed = TRUE) &&
    grepl("score_values_changed = FALSE", module, fixed = TRUE) &&
    grepl("r2_closeout_repair_receipt.csv", module, fixed = TRUE),
    "repair is narrow and receipt-backed")
  check(grepl("joint_qdesn_student_t_r2_closeout_fix_v1.R", driver,
    fixed = TRUE) && !grepl("run_worker", driver, fixed = TRUE),
    "driver cannot launch or rerun workers")

  production_root <- Sys.getenv("JOINT_AOA_STUDENT_T_R2_FIX_PRODUCTION_ROOT",
    unset = "")
  scientific_root <- Sys.getenv("JOINT_AOA_STUDENT_T_R2_FIX_SCIENTIFIC_ROOT",
    unset = "")
  if (nzchar(production_root) || nzchar(scientific_root)) {
    check(nzchar(production_root) && nzchar(scientific_root),
      "production paths are supplied together")
    observed <- app_joint_stt_r2_closeout_fix_preflight(production_root, root,
      normalizePath(scientific_root, mustWork = TRUE),
      enforce_committed_control = FALSE)
    check(nrow(observed) == 1L &&
      observed$status == "R2_CLOSEOUT_FIX_PREFLIGHT_PASS" &&
      observed$workers == 1416L && observed$failed == 0L &&
      observed$contract_disqualified == 0L && observed$workers_rerun == 0L &&
      !observed$protected_rows_opened,
      "production frozen-worker preflight")
  }
  cat(sprintf("JOINT_STUDENT_T_R2_CLOSEOUT_FIX_V1_TEST_PASS checks=%d production_runs=0\n",
    checks))
})
