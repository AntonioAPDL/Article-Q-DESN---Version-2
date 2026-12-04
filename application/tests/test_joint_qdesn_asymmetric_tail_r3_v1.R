#!/usr/bin/env Rscript

local({
  root <- if (dir.exists(file.path(getwd(), "application", "R"))) normalizePath(getwd()) else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  old <- getwd(); on.exit(setwd(old), add = TRUE); setwd(root)
  source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
  source("application/R/joint_qdesn_asymmetric_tail_r1b_v1.R")
  source("application/R/joint_qdesn_asymmetric_tail_local_expansion_v1.R")
  source("application/R/joint_qdesn_asymmetric_tail_r2_v1.R")
  source("application/R/joint_qdesn_asymmetric_tail_r3_v1.R")
  checks <- 0L
  check <- function(value, label) {
    stopifnot(isTRUE(value)); checks <<- checks + 1L
  }
  reject <- function(expr, label) {
    error <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(error, "error")); checks <<- checks + 1L
  }

  contract <- app_joint_aoa_r3_read_contract(root)
  check(identical(contract$scientific_head,
    "4fae1006d8b67622c61853e05d085e8fb32e0165") &&
    identical(contract$control_parent_head,
      "41df603cf3c43c4a9f241833e6d7583e177e4ab0") &&
    identical(contract$control_branch,
      "work/joint-qdesn-asymmetric-tail-r3-v1-20261204") &&
    identical(contract$required_hostname, "muscat.be.ucsc.edu"),
    "frozen source identities")
  check(identical(contract$scenario_id, "asymmetric_laplace_tail") &&
    identical(contract$r2_manifest_sha256,
      "6bf3c1e805ea623aa40d6cdf2c3f7ce2846f222b5438108a97c8e93fec0d44e4") &&
    identical(contract$r2_decision_sha256,
      "56ebcd6dc8da4702414a3fe44a10d8002ffa0caa6dace10ace6ad0105ee7f8d9") &&
    identical(contract$r2_oracle_manifest_sha256,
      "5e2e9c28881939b4bfc5fb8f24e2fe108932d1d7af0635cb30f5afd409999904") &&
    identical(contract$r3_plan_sha256,
      "3696bf3970c018881716425456cbbabc80bbca9dd40112aa646e40af90ab52e3"),
    "frozen artifact identities")
  check(contract$candidate_count == 64L && contract$fixture_count == 3L &&
    contract$worker_count == 576L && identical(contract$origins, 1:10) &&
    identical(contract$reservoir_seed_offsets, c(0L, 101L, 202L)),
    "R3 cardinality and seed dimensions")
  check(contract$minimum_favorable_seeds == 2L &&
    contract$minimum_favorable_contexts == 5L && contract$score_tolerance == 0,
    "strict supported-improvement rule")
  check(contract$maximum_workers == 15L && contract$minimum_reserved_cores == 3L &&
    contract$pinned_r_version == "4.6.0", "capacity policy")

  aggregate <- data.frame(candidate_id = c(contract$incumbent_id, "c2", "c3"),
    fit_capable = TRUE, rank = c(3L, 2L, 1L),
    training_location_mae_mean = c(0.10, 0.10, 0.10),
    horizon1_location_mae_mean = c(0.10, 0.10, 0.10), stringsAsFactors = FALSE)
  contrasts <- data.frame(candidate_id = rep(aggregate$candidate_id, 2L),
    reference_id = rep(c(contract$incumbent_id, contract$authority_id), each = 3L),
    mean_delta = rep(c(0, -0.001, -0.002), 2L),
    favorable_contexts = rep(c(0L, 5L, 8L), 2L), tied_contexts = 0L,
    contexts = 9L, favorable_seeds = rep(c(0L, 2L, 1L), 2L),
    tied_seeds = 0L, seeds = 3L, candidate_rank = rep(c(3L, 2L, 1L), 2L),
    stringsAsFactors = FALSE)
  scientific <- list(median_relative_margin = 0.10, median_absolute_margin = 0.005,
    horizon1_relative_margin = 0.15, horizon1_absolute_margin = 0.015)
  selected <- app_joint_aoa_r3_select(aggregate, contrasts, contract, scientific)
  check(selected$selected$candidate_id[[1L]] == "c2" &&
    selected$reason == "strict_mean_improvement_seed_context_supported",
    "promotion needs mean seed and context support")
  contrasts$favorable_seeds[contrasts$candidate_id == "c2"] <- 1L
  retained <- app_joint_aoa_r3_select(aggregate, contrasts, contract, scientific)
  check(retained$selected$candidate_id[[1L]] == contract$incumbent_id &&
    retained$reason == "incumbent_retained_no_supported_mean_improvement",
    "unsupported numerical minimum does not replace incumbent")

  tmp <- tempfile("aoa_r3_"); dir.create(tmp)
  on.exit(unlink(tmp, recursive = TRUE, force = TRUE), add = TRUE)
  reusable <- file.path(tmp, "reusable"); dir.create(reusable)
  summary <- app_write_csv(data.frame(source_git_head = contract$scientific_head,
    worker_plan_sha256 = contract$r3_plan_sha256,
    control_git_head = "control-a", control_module_sha256 = "module-a",
    control_git_branch = contract$control_branch,
    stringsAsFactors = FALSE), file.path(reusable, "summary.csv"))
  app_joint_shared_write_manifest(reusable, c(summary = summary))
  writeLines("completed", file.path(reusable, "DONE"))
  check(app_joint_aoa_r3_worker_reusable(reusable, contract$scientific_head,
    contract$r3_plan_sha256, "control-a", "module-a", contract$control_branch) &&
    !app_joint_aoa_r3_worker_reusable(reusable, contract$scientific_head,
      contract$r3_plan_sha256, "control-b", "module-a", contract$control_branch) &&
    !app_joint_aoa_r3_worker_reusable(reusable, contract$scientific_head,
      contract$r3_plan_sha256, "control-a", "module-a", "wrong-branch"),
    "worker reuse includes control identity")

  launcher <- paste(readLines("application/scripts/launch_joint_qdesn_asymmetric_tail_r3_v1.sh",
    warn = FALSE), collapse = "\n")
  check(grepl("taskset -c", launcher, fixed = TRUE) &&
    grepl("OPENBLAS_NUM_THREADS=1", launcher, fixed = TRUE) &&
    grepl("minimum_reserved_physical_cores", launcher, fixed = TRUE),
    "physical scheduler and reserve")
  check(grepl("app_joint_aoa_r3_worker_reusable", launcher, fixed = TRUE) &&
    grepl("control_module_sha256", launcher, fixed = TRUE) &&
    !grepl("rhs", launcher, ignore.case = TRUE) &&
    grepl("DOWNSTREAM_NOT_LAUNCHED",
      paste(deparse(app_joint_aoa_r3_finalize), collapse = "\n"), fixed = TRUE),
    "restart safety and downstream stop")

  production_root <- Sys.getenv("JOINT_AOA_ASYMMETRIC_TAIL_R3_PRODUCTION_ROOT",
    unset = "")
  scientific_root <- Sys.getenv("JOINT_AOA_ASYMMETRIC_TAIL_R3_SCIENTIFIC_ROOT",
    unset = "")
  if (nzchar(production_root) || nzchar(scientific_root)) {
    check(nzchar(production_root) && nzchar(scientific_root),
      "production paths are supplied together")
    observed <- app_joint_aoa_r3_preflight(production_root, root,
      normalizePath(scientific_root, mustWork = TRUE),
      observed_scientific_head = contract$scientific_head)
    check(nrow(observed) == 1L && observed$status == "R3_PREFLIGHT_PASS" &&
      observed$workers == 576L && observed$candidates == 64L &&
      observed$reservoir_seeds == 3L && !observed$protected_rows_opened &&
      !observed$repeated_expansion_allowed,
      "production frozen-input preflight")
  }

  cat(sprintf("JOINT_AOA_ASYMMETRIC_TAIL_R3_V1_TEST_PASS checks=%d production_runs=0\n",
    checks))
})
