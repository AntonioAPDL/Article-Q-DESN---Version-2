# Additive closeout repair for the completed student-t R2 campaign.

app_joint_stt_r2_closeout_fix_constants <- function() {
  list(
    scenario_id = "student_t_location_scale",
    worker_control_head = "8ff216e4794f928731089908f193be7c76abbcd8",
    worker_control_branch = "work/joint-qdesn-student-t-r2-v1-20261205",
    worker_control_module_sha256 =
      "86facf9b67c11daa55c3b46044c89367ced6c59b9d2503faf69878958d2aafaf",
    worker_plan_sha256 =
      "32d5a400e4ac9ed1351ea384dffb463f8f664d1585cb2a0e7f1c6bedd3597ffd",
    repair_branch = "work/joint-qdesn-student-t-r2-closeout-fix-v1-20261205",
    expected_workers = 1416L,
    failure_class = "case_specific_screen_rule_dispatch_symbol"
  )
}

app_joint_stt_r2_closeout_fix_require <- function(ok, message) {
  if (!isTRUE(ok)) stop(paste("JOINT_STUDENT_T_R2_CLOSEOUT_FIX:", message),
    call. = FALSE)
}

app_joint_stt_r2_closeout_fix_git_state <- function(control_root) {
  run <- function(args, allow_failure = FALSE) {
    out <- suppressWarnings(system2("git", c("-C", control_root, args),
      stdout = TRUE, stderr = TRUE))
    failed <- !length(out) || !is.null(attr(out, "status"))
    if (failed && !allow_failure) {
      stop("Could not read the closeout-repair Git state.", call. = FALSE)
    }
    if (failed) return("")
    trimws(out[[1L]])
  }
  upstream <- run(c("rev-parse", "--abbrev-ref", "@{upstream}"),
    allow_failure = TRUE)
  list(head = run(c("rev-parse", "HEAD")), branch = run(c("branch", "--show-current")),
    upstream = upstream, divergence = if (nzchar(upstream)) run(c("rev-list",
      "--left-right", "--count", paste0(upstream, "...HEAD"))) else "",
    dirty = length(system2("git", c("-C", control_root, "status", "--porcelain"),
      stdout = TRUE, stderr = TRUE)) > 0L)
}

app_joint_stt_r2_closeout_fix_worker_audit <- function(scenario_root) {
  constants <- app_joint_stt_r2_closeout_fix_constants()
  require <- app_joint_stt_r2_closeout_fix_require
  plan <- app_read_csv(file.path(scenario_root, "r2_worker_plan.csv"))
  require(nrow(plan) == constants$expected_workers &&
    identical(app_sha256_file(file.path(scenario_root, "r2_worker_plan.csv")),
      constants$worker_plan_sha256), "the frozen R2 plan identity changed")
  directories <- vapply(plan$r2_worker_id, function(id) {
    app_joint_aoa_worker_dir(scenario_root, "r2", id)
  }, character(1L))
  require(all(file.exists(file.path(directories, "DONE"))) &&
    !any(file.exists(file.path(directories, "FAILED"))),
    "all frozen R2 workers must be complete and failure-free")
  summaries <- app_bind_rows_fill(lapply(directories, function(directory) {
    manifest <- app_joint_shared_verify_manifest(directory,
      file.path(directory, "artifact_manifest.csv"))
    require(nrow(manifest) > 0L && all(manifest$verified),
      paste("worker manifest failed:", basename(directory)))
    app_read_csv(file.path(directory, "summary.csv"))
  }))
  require(nrow(summaries) == constants$expected_workers &&
    !anyDuplicated(summaries$r2_worker_id) &&
    all(summaries$status == "completed") &&
    all(is.finite(summaries$origin_marginal_dgp_integrated_acrps)) &&
    all(summaries$control_git_head == constants$worker_control_head) &&
    all(summaries$control_git_branch == constants$worker_control_branch) &&
    all(summaries$control_module_sha256 == constants$worker_control_module_sha256) &&
    all(summaries$worker_plan_sha256 == constants$worker_plan_sha256),
    "worker identities or finite terminal summaries changed")
  data.frame(workers = nrow(summaries), failed = 0L,
    contract_disqualified = sum(summaries$status == "contract_disqualified"),
    worker_control_head = constants$worker_control_head,
    worker_control_branch = constants$worker_control_branch,
    worker_control_module_sha256 = constants$worker_control_module_sha256,
    worker_plan_sha256 = constants$worker_plan_sha256,
    stringsAsFactors = FALSE)
}

app_joint_stt_r2_closeout_fix_preflight <- function(root, control_root,
    scientific_root = getwd(), enforce_committed_control = TRUE) {
  constants <- app_joint_stt_r2_closeout_fix_constants()
  require <- app_joint_stt_r2_closeout_fix_require
  scenario_root <- app_joint_aoa_scenario_root(root, constants$scenario_id)
  require(identical(basename(normalizePath(scenario_root, mustWork = TRUE)),
    constants$scenario_id), "scenario root is not authorized")
  require(exists("app_joint_stt_r1b_apply_screen_rules", mode = "function") &&
    identical(app_sha256_file(file.path(control_root, "application", "R",
      "joint_qdesn_student_t_r2_v1.R")), constants$worker_control_module_sha256),
    "the intended Student-t rule or frozen R2 module is unavailable")
  oracle <- app_joint_shared_verify_manifest(scenario_root,
    file.path(scenario_root, "r2_oracle_final_manifest.csv"))
  require(nrow(oracle) > 0L && all(oracle$verified),
    "the full-origin oracle manifest does not verify")
  audit <- app_joint_stt_r2_closeout_fix_worker_audit(scenario_root)
  state <- app_joint_stt_r2_closeout_fix_git_state(control_root)
  if (isTRUE(enforce_committed_control)) {
    required_head <- Sys.getenv("JOINT_AOA_REPAIR_HEAD", unset = "")
    require(nzchar(required_head) && identical(state$head, required_head) &&
      identical(state$branch, constants$repair_branch) &&
      identical(state$divergence, "0\t0") && !state$dirty,
      "repair control must be explicitly pinned, clean, and synchronized")
  }
  cbind(data.frame(status = "R2_CLOSEOUT_FIX_PREFLIGHT_PASS",
    scenario_id = constants$scenario_id, correction_control_head = state$head,
    correction_control_branch = state$branch, workers_rerun = 0L,
    protected_rows_opened = FALSE, stringsAsFactors = FALSE), audit)
}

app_joint_stt_r2_closeout_fix_rebuild_manifest <- function(scenario_root,
    repair_receipt) {
  manifest_path <- file.path(scenario_root, "r2_final_manifest.csv")
  prior <- app_read_csv(manifest_path)
  files <- file.path(scenario_root, prior$relative_path)
  names(files) <- prior$label
  files <- c(files, closeout_repair_receipt = repair_receipt)
  manifest <- app_joint_shared_write_manifest(scenario_root, files,
    filename = "r2_final_manifest.csv")
  verified <- app_joint_shared_verify_manifest(scenario_root, manifest)
  app_joint_stt_r2_closeout_fix_require(nrow(verified) == length(files) &&
    all(verified$verified), "rebuilt R2 final manifest failed")
  app_write_csv(verified,
    file.path(scenario_root, "r2_final_manifest_verification.csv"))
  manifest
}

app_joint_stt_r2_closeout_fix_finalize <- function(root, control_root,
    scientific_root = getwd()) {
  constants <- app_joint_stt_r2_closeout_fix_constants()
  require <- app_joint_stt_r2_closeout_fix_require
  scenario_root <- app_joint_aoa_scenario_root(root, constants$scenario_id)
  preflight <- app_joint_stt_r2_closeout_fix_preflight(root, control_root,
    scientific_root, enforce_committed_control = TRUE)
  correction_state <- app_joint_stt_r2_closeout_fix_git_state(control_root)
  original_control_state <- app_joint_aoa_r2_control_state
  original_dispatch_exists <- exists("app_joint_aoa_r1b_apply_screen_rules",
    envir = .GlobalEnv, inherits = FALSE)
  if (original_dispatch_exists) {
    original_dispatch <- get("app_joint_aoa_r1b_apply_screen_rules",
      envir = .GlobalEnv, inherits = FALSE)
  }
  old_head <- Sys.getenv("JOINT_AOA_CONTROL_HEAD", unset = NA_character_)
  old_branch <- Sys.getenv("JOINT_AOA_CONTROL_BRANCH", unset = NA_character_)
  on.exit({
    assign("app_joint_aoa_r2_control_state", original_control_state,
      envir = .GlobalEnv)
    if (original_dispatch_exists) {
      assign("app_joint_aoa_r1b_apply_screen_rules", original_dispatch,
        envir = .GlobalEnv)
    } else if (exists("app_joint_aoa_r1b_apply_screen_rules",
        envir = .GlobalEnv, inherits = FALSE)) {
      rm("app_joint_aoa_r1b_apply_screen_rules", envir = .GlobalEnv)
    }
    if (is.na(old_head)) Sys.unsetenv("JOINT_AOA_CONTROL_HEAD") else
      Sys.setenv(JOINT_AOA_CONTROL_HEAD = old_head)
    if (is.na(old_branch)) Sys.unsetenv("JOINT_AOA_CONTROL_BRANCH") else
      Sys.setenv(JOINT_AOA_CONTROL_BRANCH = old_branch)
  }, add = TRUE)

  assign("app_joint_aoa_r1b_apply_screen_rules",
    app_joint_stt_r1b_apply_screen_rules, envir = .GlobalEnv)
  assign("app_joint_aoa_r2_control_state", function(control_root) {
    list(head = constants$worker_control_head,
      branch = constants$worker_control_branch,
      module_sha256 = constants$worker_control_module_sha256)
  }, envir = .GlobalEnv)
  Sys.setenv(JOINT_AOA_CONTROL_HEAD = constants$worker_control_head,
    JOINT_AOA_CONTROL_BRANCH = constants$worker_control_branch)

  decision <- app_joint_aoa_r2_finalize(scenario_root, control_root,
    scientific_root)
  require(nrow(decision) == 1L &&
    identical(decision$status[[1L]], "R2_COMPLETE_R3_FROZEN_NOT_LAUNCHED") &&
    as.integer(decision$terminal_workers[[1L]]) == constants$expected_workers &&
    as.integer(decision$failed_workers[[1L]]) == 0L &&
    as.integer(decision$contract_disqualified_workers[[1L]]) == 0L,
    "corrected R2 finalization did not satisfy the frozen gate")

  decision_path <- file.path(scenario_root, "r2_decision.csv")
  decision <- app_read_csv(decision_path)
  decision$closeout_repair_applied <- TRUE
  decision$closeout_failure_class <- constants$failure_class
  decision$workers_rerun <- 0L
  decision$closeout_repair_control_head <- correction_state$head
  decision$closeout_repair_control_branch <- correction_state$branch
  app_write_csv(decision, decision_path)

  provenance_path <- file.path(scenario_root, "r2_control_provenance.csv")
  provenance <- app_read_csv(provenance_path)
  provenance$worker_control_head <- constants$worker_control_head
  provenance$worker_control_branch <- constants$worker_control_branch
  provenance$worker_control_module_sha256 <- constants$worker_control_module_sha256
  provenance$closeout_repair_control_head <- correction_state$head
  provenance$closeout_repair_control_branch <- correction_state$branch
  provenance$closeout_repair_module_sha256 <- app_sha256_file(file.path(control_root,
    "application", "R", "joint_qdesn_student_t_r2_closeout_fix_v1.R"))
  provenance$closeout_repair_driver_sha256 <- app_sha256_file(file.path(control_root,
    "application", "scripts", "finalize_joint_qdesn_student_t_r2_closeout_fix_v1.R"))
  app_write_csv(provenance, provenance_path)

  receipt <- data.frame(status = "R2_CLOSEOUT_DISPATCH_REPAIRED",
    scenario_id = constants$scenario_id, failure_class = constants$failure_class,
    intended_function = "app_joint_stt_r1b_apply_screen_rules",
    stale_function = "app_joint_aoa_r1b_apply_screen_rules",
    worker_control_head = constants$worker_control_head,
    worker_control_branch = constants$worker_control_branch,
    worker_control_module_sha256 = constants$worker_control_module_sha256,
    correction_control_head = correction_state$head,
    correction_control_branch = correction_state$branch,
    correction_module_sha256 = provenance$closeout_repair_module_sha256,
    correction_driver_sha256 = provenance$closeout_repair_driver_sha256,
    completed_workers = preflight$workers, workers_rerun = 0L,
    failed_workers = preflight$failed,
    contract_disqualified_workers = preflight$contract_disqualified,
    protected_rows_opened = FALSE, score_values_changed = FALSE,
    worker_artifacts_changed = FALSE, stringsAsFactors = FALSE)
  receipt_path <- app_write_csv(receipt,
    file.path(scenario_root, "r2_closeout_repair_receipt.csv"))
  app_joint_stt_r2_closeout_fix_rebuild_manifest(scenario_root, receipt_path)
  decision
}
