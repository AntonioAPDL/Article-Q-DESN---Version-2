#!/usr/bin/env Rscript

local({
  root <- if (dir.exists(file.path(getwd(), "application", "R"))) normalizePath(getwd()) else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  old <- getwd(); on.exit(setwd(old), add = TRUE); setwd(root)
  source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
  source("application/R/joint_qdesn_nonlinear_r1b_v1.R")
  checks <- 0L
  check <- function(value, label) {
    stopifnot(isTRUE(value)); checks <<- checks + 1L
  }
  reject <- function(expr, label) {
    error <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(error, "error")); checks <<- checks + 1L
  }

  control <- app_joint_nonlinear_r1b_read_contract(root)
  check(identical(control$scientific_head,
    "1694af33d5da5179d3108a919927550a96be7a91") &&
    identical(control$scenario_id, "nonlinear_reservoir_friendly"), "frozen identity")
  check(control$r2_candidate_ceiling == 1024L &&
    abs(control$local_boundary_fraction - 0.25) < 1e-12 &&
    control$local_expansion_maximum == 1L, "decision ceilings")
  check(control$maximum_workers == 15L && control$minimum_reserved_cores == 8L &&
    identical(control$pinned_r_version, "4.6.0"), "capacity contract")

  score_a <- data.frame(candidate_id = "a", r1a_worker_id = 1L,
    score = 0.5, stringsAsFactors = FALSE)
  score_b <- data.frame(candidate_id = "b", r1b_worker_id = 2L,
    score = 0.4, stringsAsFactors = FALSE)
  combined <- app_joint_nonlinear_r1b_combine_scores(score_a, score_b)
  check(nrow(combined) == 2L && identical(names(combined),
    c("candidate_id", "screen_worker_id", "score")) &&
    identical(combined$screen_worker_id, 1:2), "stage IDs normalize without schema loss")
  bad_name <- score_b; names(bad_name)[[3L]] <- "other_score"
  reject(app_joint_nonlinear_r1b_combine_scores(score_a, bad_name),
    "substantive schema mismatch rejected")
  bad_class <- score_b; bad_class$score <- as.character(bad_class$score)
  reject(app_joint_nonlinear_r1b_combine_scores(score_a, bad_class),
    "substantive class mismatch rejected")
  tau_a <- score_a; tau_a$source_rhs_tau0 <- NA
  tau_b <- score_b; tau_b$source_rhs_tau0 <- 1e-06
  tau_combined <- app_joint_nonlinear_r1b_combine_scores(tau_a, tau_b)
  check(is.numeric(tau_combined$source_rhs_tau0) &&
    is.na(tau_combined$source_rhs_tau0[[1L]]) &&
    tau_combined$source_rhs_tau0[[2L]] == 1e-06,
    "all-NA logical tau0 serialization normalizes to numeric")
  tau_bad <- tau_a; tau_bad$source_rhs_tau0 <- TRUE
  reject(app_joint_nonlinear_r1b_combine_scores(tau_bad, tau_b),
    "non-missing logical tau0 is rejected")
  warning_a <- score_a; warning_a$warning_messages <- NA
  warning_b <- score_b; warning_b$warning_messages <- "numerical warning"
  warning_combined <- app_joint_nonlinear_r1b_combine_scores(warning_a, warning_b)
  check(is.character(warning_combined$warning_messages) &&
    identical(warning_combined$warning_messages, c("", "numerical warning")),
    "all-blank warning serialization normalizes to character")
  warning_bad <- warning_a; warning_bad$warning_messages <- TRUE
  reject(app_joint_nonlinear_r1b_combine_scores(warning_bad, warning_b),
    "non-missing logical warning text is rejected")

  aggregate <- data.frame(candidate_id = sprintf("c%03d", 1:40), rank = 1:40,
    fit_capable = TRUE, joint_backend_eligible = TRUE, improves_baseline = TRUE,
    on_search_boundary = c(rep(TRUE, 7L), rep(FALSE, 33L)),
    fixture_rank_stable = TRUE, stringsAsFactors = FALSE)
  coverage <- data.frame(required_stratum = "all", coverage_pass = TRUE,
    stringsAsFactors = FALSE)
  decision <- app_joint_nonlinear_r1b_postscreen_decision(aggregate, coverage, control)
  check(identical(decision$status, "R2_FRONTIER_AUTHORIZED") &&
    !decision$local_expansion_required && decision$top_candidate_count == 32L,
    "interior improving frontier authorizes R2")
  boundary <- aggregate; boundary$on_search_boundary[8L] <- TRUE
  decision_boundary <- app_joint_nonlinear_r1b_postscreen_decision(boundary, coverage, control)
  check(decision_boundary$local_expansion_required &&
    identical(decision_boundary$status, "LOCAL_EXPANSION_REQUIRED_NOT_PREPARED"),
    "one-quarter boundary concentration stops automatically")
  no_improvement <- aggregate; no_improvement$improves_baseline <- FALSE
  check(app_joint_nonlinear_r1b_postscreen_decision(no_improvement, coverage,
    control)$local_expansion_required, "absence of baseline gain stops automatically")

  small_control <- control; small_control$r2_candidate_ceiling <- 4L
  registry <- data.frame(candidate_id = c("authority", sprintf("c%03d", 1:6)),
    source_candidate_role = c("anchor_authoritative_v2", rep("screen", 6L)),
    architecture_signature = paste0("a", 0:6), stringsAsFactors = FALSE)
  frontier_aggregate <- data.frame(candidate_id = sprintf("c%03d", 1:6),
    rank = 1:6, fit_capable = c(TRUE, TRUE, FALSE, TRUE, TRUE, TRUE),
    joint_backend_eligible = c(TRUE, TRUE, TRUE, FALSE, TRUE, TRUE),
    stringsAsFactors = FALSE)
  fixtures <- data.frame(replicate_id = 1:3, dgp_seed = 101:103,
    fixture_path = paste0("fixture_", 1:3, ".rds"), stringsAsFactors = FALSE)
  r2 <- app_joint_nonlinear_r1b_r2_frontier(frontier_aggregate, registry, fixtures,
    list(calibration_origins = c(1101L, 1201L)), small_control)
  check(nrow(r2) == 12L && length(unique(r2$candidate_id)) == 4L &&
    "authority" %in% r2$candidate_id, "R2 is a candidate ceiling with authority retained")
  check(setequal(unique(r2$candidate_id), c("authority", "c001", "c002", "c005")) &&
    !any(r2$candidate_id %in% c("c003", "c004")),
    "R2 never pads with functionally ineligible candidates")
  check(all(r2$origin_indices == "1101;1201") && !anyDuplicated(r2$r2_worker_id),
    "R2 worker identities and origins are frozen")
  bad_registry <- registry; bad_registry$source_candidate_role[[2L]] <-
    "anchor_authoritative_v2"
  reject(app_joint_nonlinear_r1b_r2_frontier(frontier_aggregate, bad_registry, fixtures,
    list(calibration_origins = 1L), small_control), "ambiguous authority rejected")

  launcher <- readLines(
    "application/scripts/launch_joint_qdesn_nonlinear_r1b_v1.sh",
    warn = FALSE)
  launcher_text <- paste(launcher, collapse = "\n")
  check(grepl("SCIENTIFIC_WORKTREE", launcher_text, fixed = TRUE) &&
    grepl("CONTROL_ROOT", launcher_text, fixed = TRUE) &&
    grepl("required_scientific_head", launcher_text, fixed = TRUE),
    "dual-worktree identities are explicit")
  check(grepl("taskset -c", launcher_text, fixed = TRUE) &&
    grepl("OPENBLAS_NUM_THREADS=1", launcher_text, fixed = TRUE) &&
    grepl("minimum_reserved_physical_cores", launcher_text, fixed = TRUE),
    "physical-core scheduler and reserve are enforced")
  check(grepl("app_joint_aoa_worker_reusable", launcher_text, fixed = TRUE) &&
    !grepl("run_stage r2", launcher_text, fixed = TRUE),
    "restart safety is present and downstream R2 is never auto-launched")

  production_root <- Sys.getenv("JOINT_NONLINEAR_R1B_PRODUCTION_ROOT", unset = "")
  scientific_root <- Sys.getenv("JOINT_NONLINEAR_R1B_SCIENTIFIC_ROOT", unset = "")
  if (nzchar(production_root) || nzchar(scientific_root)) {
    check(nzchar(production_root) && nzchar(scientific_root),
      "production paths are supplied together")
    observed <- app_joint_nonlinear_r1b_preflight(production_root, root,
      normalizePath(scientific_root, mustWork = TRUE),
      observed_scientific_head = control$scientific_head)
    check(nrow(observed) == 1L && observed$status == "R1B_PREFLIGHT_PASS" &&
      observed$workers == 12288L && !observed$protected_rows_opened,
      "production frozen-input preflight")
  }

  cat(sprintf(
    "JOINT_NONLINEAR_R1B_V1_TEST_PASS checks=%d production_runs=0\n",
    checks))
})
