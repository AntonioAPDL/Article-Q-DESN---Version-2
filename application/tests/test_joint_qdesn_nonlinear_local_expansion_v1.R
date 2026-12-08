#!/usr/bin/env Rscript

local({
  root <- if (dir.exists(file.path(getwd(), "application", "R"))) normalizePath(getwd()) else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  old <- getwd(); on.exit(setwd(old), add = TRUE); setwd(root)
  source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
  source("application/R/joint_qdesn_nonlinear_r1b_v1.R")
  source("application/R/joint_qdesn_nonlinear_local_expansion_v1.R")
  checks <- 0L
  check <- function(value, label) {
    stopifnot(isTRUE(value)); checks <<- checks + 1L
  }
  reject <- function(expr, label) {
    error <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(error, "error")); checks <<- checks + 1L
  }

  contract <- app_joint_nonlinear_local_read_contract(root)
  check(identical(contract$scientific_head,
    "1694af33d5da5179d3108a919927550a96be7a91") &&
    identical(contract$scenario_id, "nonlinear_reservoir_friendly"), "frozen identity")
  check(contract$anchor_count == 32L && contract$candidates_per_anchor == 32L &&
    contract$candidate_count == 1024L && contract$worker_count == 3072L,
    "local-expansion cardinalities")
  check(contract$local_expansion_maximum == 1L && contract$r2_candidate_ceiling == 1024L,
    "single expansion and downstream stop")
  check(contract$maximum_workers == 12L && contract$minimum_reserved_cores == 8L &&
    identical(contract$pinned_r_version, "4.6.0"), "capacity contract")
  check(contract$alpha_lower == 0.0005 && contract$alpha_upper == 0.9999 &&
    any(abs(contract$alpha_grid - contract$alpha_lower) < 1e-12) &&
    any(abs(contract$alpha_grid - contract$alpha_upper) < 1e-12) &&
    contract$rho_upper == 1.20 && min(contract$input_scale) == 0.0005 &&
    max(contract$input_scale) == 3,
    "local physical endpoints and bounded input-scale support")
  control_state <- app_joint_nonlinear_local_control_state(root, contract)
  check(identical(control_state$head,
      trimws(system2("git", c("-C", root, "rev-parse", "HEAD"), stdout = TRUE))) &&
    identical(control_state$branch, contract$control_branch),
    "control identity is derived from Git")
  old_head <- Sys.getenv("JOINT_AOA_CONTROL_HEAD", unset = NA_character_)
  on.exit({
    if (is.na(old_head)) Sys.unsetenv("JOINT_AOA_CONTROL_HEAD") else
      Sys.setenv(JOINT_AOA_CONTROL_HEAD = old_head)
  }, add = TRUE)
  Sys.setenv(JOINT_AOA_CONTROL_HEAD = paste(rep("0", 40L), collapse = ""))
  reject(app_joint_nonlinear_local_control_state(root, contract),
    "mismatched declared control HEAD rejected")
  Sys.setenv(JOINT_AOA_CONTROL_HEAD = control_state$head)

  prior <- data.frame(candidate_id = "a", screen_worker_id = 1L,
    score = 0.5, stringsAsFactors = FALSE)
  local_score <- data.frame(candidate_id = "b", local1_worker_id = 2L,
    score = 0.4, stringsAsFactors = FALSE)
  combined <- app_joint_nonlinear_local_combine_scores(prior, local_score)
  check(nrow(combined) == 2L && identical(names(combined),
    c("candidate_id", "screen_worker_id", "score")), "local ID normalization")
  bad_name <- local_score; names(bad_name)[[3L]] <- "other_score"
  reject(app_joint_nonlinear_local_combine_scores(prior, bad_name),
    "substantive schema mismatch rejected")
  bad_class <- local_score; bad_class$score <- as.character(bad_class$score)
  reject(app_joint_nonlinear_local_combine_scores(prior, bad_class),
    "substantive class mismatch rejected")
  tau_prior <- prior; tau_prior$source_rhs_tau0 <- NA_real_
  tau_local <- local_score; tau_local$source_rhs_tau0 <- NA
  tau_combined <- app_joint_nonlinear_local_combine_scores(tau_prior, tau_local)
  check(is.numeric(tau_combined$source_rhs_tau0) &&
    all(is.na(tau_combined$source_rhs_tau0)),
    "local all-NA tau0 serialization normalizes to numeric")
  warning_prior <- prior; warning_prior$warning_messages <- ""
  warning_local <- local_score; warning_local$warning_messages <- NA
  warning_combined <- app_joint_nonlinear_local_combine_scores(warning_prior, warning_local)
  check(is.character(warning_combined$warning_messages) &&
    identical(warning_combined$warning_messages, c("", "")),
    "local all-blank warnings normalize to character")

  launcher <- paste(readLines(
    "application/scripts/launch_joint_qdesn_nonlinear_local_expansion_v1.sh",
    warn = FALSE), collapse = "\n")
  check(grepl("taskset -c", launcher, fixed = TRUE) &&
    grepl("OPENBLAS_NUM_THREADS=1", launcher, fixed = TRUE) &&
    grepl("minimum_reserved_physical_cores", launcher, fixed = TRUE),
    "physical scheduler and reserve")
  check(grepl("app_joint_aoa_worker_reusable", launcher, fixed = TRUE) &&
    !grepl("run_stage r2", launcher, fixed = TRUE) &&
    grepl("R2_FROZEN_NOT_LAUNCHED", paste(deparse(app_joint_nonlinear_local_finalize),
      collapse = "\n"), fixed = TRUE), "restart safety and R2 stop")

  production_root <- Sys.getenv("JOINT_NONLINEAR_LOCAL1_PRODUCTION_ROOT",
    unset = "")
  scientific_root <- Sys.getenv("JOINT_NONLINEAR_LOCAL1_SCIENTIFIC_ROOT",
    unset = "")
  if (nzchar(production_root) || nzchar(scientific_root)) {
    check(nzchar(production_root) && nzchar(scientific_root),
      "production paths are supplied together")
    scenario_root <- app_joint_aoa_scenario_root(production_root,
      contract$scenario_id)
    generated <- app_joint_nonlinear_local_candidates(scenario_root, root)
    check(nrow(generated$candidates) == 1024L &&
      !anyDuplicated(generated$candidates$structural_signature) &&
      all(table(generated$provenance$source_candidate_id) == 32L) &&
      all(generated$candidates$input_scale >= min(contract$input_scale)) &&
      all(generated$candidates$input_scale <= max(contract$input_scale)) &&
      sum(vapply(generated$candidates$alpha, function(value)
        any(abs(app_joint_shared_parse_num_vec(value) -
          contract$alpha_upper) < 1e-12),
        logical(1L))) >= 32L &&
      sum(vapply(generated$candidates$alpha, function(value)
        any(abs(app_joint_shared_parse_num_vec(value) -
          contract$alpha_lower) < 1e-12),
        logical(1L))) >= 32L,
      "deterministic production candidate generation")
    if (file.exists(file.path(scenario_root, "local1_worker_plan.csv"))) {
      observed <- app_joint_nonlinear_local_preflight(production_root, root,
        normalizePath(scientific_root, mustWork = TRUE),
        observed_scientific_head = contract$scientific_head)
      check(nrow(observed) == 1L && observed$status == "LOCAL1_PREFLIGHT_PASS" &&
        observed$workers == 3072L && !observed$protected_rows_opened,
        "production frozen-input preflight")
    }
  }

  cat(sprintf(paste0("JOINT_NONLINEAR_LOCAL_EXPANSION_V1_TEST_PASS ",
    "checks=%d production_runs=0\n"),
    checks))
})
