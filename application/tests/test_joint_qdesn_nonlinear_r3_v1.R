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
  source("application/R/joint_qdesn_nonlinear_r2_v1.R")
  source("application/R/joint_qdesn_nonlinear_r3_v1.R")
  checks <- 0L
  check <- function(value, label) {
    stopifnot(isTRUE(value)); checks <<- checks + 1L
  }
  reject <- function(expr, label) {
    error <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(error, "error")); checks <<- checks + 1L
  }

  contract <- app_joint_nonlinear_r3_read_contract(root)
  check(identical(contract$scientific_head,
    "1694af33d5da5179d3108a919927550a96be7a91") &&
    identical(contract$control_parent_head,
      "85a855af4da33de7226c1a84156eed36ee64141c") &&
    identical(contract$control_branch,
      "work/joint-qdesn-nonlinear-r3-v1-20261208") &&
    identical(contract$required_hostname, "muscat.be.ucsc.edu"),
    "frozen source identities")
  check(identical(contract$scenario_id, "nonlinear_reservoir_friendly") &&
    identical(contract$r2_manifest_sha256,
      "133db8fce1b85528bbb997a662cb5f0f2cf789375df46bc53b9fd7aa3f8a92dd") &&
    identical(contract$r2_decision_sha256,
      "677a560a697d77035e558d0dfcd8c49221d98adfdd15122d4c360b76fbd79060") &&
    identical(contract$r2_oracle_manifest_sha256,
      "78d488ae91dab301d581cb7990a260d79a7029b1cd12474a5d7c892da3f3df94") &&
    identical(contract$r3_plan_sha256,
      "6def47ae4b229d141bb1bd5a8d899bae79d792155c3b0240427de5146f8dbccf") &&
    contract$r2_worker_count == 3072L,
    "frozen artifact identities")
  check(contract$candidate_count == 64L && contract$fixture_count == 3L &&
    contract$worker_count == 576L && identical(contract$origins, 1:10) &&
    identical(contract$reservoir_seed_offsets, c(0L, 101L, 202L)),
    "R3 cardinality and seed dimensions")
  check(contract$minimum_favorable_seeds == 2L &&
    contract$minimum_favorable_contexts == 5L && contract$score_tolerance == 0,
    "strict supported-improvement rule")
  check(identical(contract$incumbent_id,
      "nonlinear_reservoir_friendly__aoa_v1_5699") &&
    identical(contract$pre_r2_winner_id,
      "nonlinear_reservoir_friendly__aoa_v1_1623") &&
    identical(contract$authority_id,
      "nonlinear_reservoir_friendly__aoa_v1_0001"),
    "three frozen scientific references")
  check(contract$maximum_workers == 12L && contract$minimum_reserved_cores == 8L &&
    contract$pinned_r_version == "4.6.0", "capacity policy")

  aggregate <- data.frame(candidate_id = c(contract$incumbent_id, "c2", "c3"),
    fit_capable = TRUE, rank = c(3L, 2L, 1L),
    training_location_mae_mean = c(0.10, 0.10, 0.10),
    horizon1_location_mae_mean = c(0.10, 0.10, 0.10), stringsAsFactors = FALSE)
  references <- c(contract$incumbent_id, contract$pre_r2_winner_id,
    contract$authority_id)
  contrasts <- do.call(rbind, lapply(references, function(reference_id) {
    data.frame(candidate_id = aggregate$candidate_id,
      reference_id = reference_id, mean_delta = c(0, -0.001, -0.002),
      favorable_contexts = c(0L, 5L, 8L), tied_contexts = 0L,
      contexts = 9L, favorable_seeds = c(0L, 2L, 1L),
      tied_seeds = 0L, seeds = 3L, candidate_rank = c(3L, 2L, 1L),
      stringsAsFactors = FALSE)
  }))
  scientific <- list(median_relative_margin = 0.10, median_absolute_margin = 0.005,
    horizon1_relative_margin = 0.15, horizon1_absolute_margin = 0.015)
  selected <- app_joint_nonlinear_r3_select(aggregate, contrasts, contract, scientific)
  check(selected$selected$candidate_id[[1L]] == "c2" &&
    selected$reason == "strict_mean_improvement_seed_context_supported",
    "promotion needs mean seed and context support")
  contrasts$favorable_seeds[contrasts$candidate_id == "c2"] <- 1L
  retained <- app_joint_nonlinear_r3_select(aggregate, contrasts, contract, scientific)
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
  check(app_joint_nonlinear_r3_worker_reusable(reusable, contract$scientific_head,
    contract$r3_plan_sha256, "control-a", "module-a", contract$control_branch) &&
    !app_joint_nonlinear_r3_worker_reusable(reusable, contract$scientific_head,
      contract$r3_plan_sha256, "control-b", "module-a", contract$control_branch) &&
    !app_joint_nonlinear_r3_worker_reusable(reusable, contract$scientific_head,
      contract$r3_plan_sha256, "control-a", "module-a", "wrong-branch"),
    "worker reuse includes control identity")

  launcher <- paste(readLines("application/scripts/launch_joint_qdesn_nonlinear_r3_v1.sh",
    warn = FALSE), collapse = "\n")
  check(grepl("taskset -c", launcher, fixed = TRUE) &&
    grepl("OPENBLAS_NUM_THREADS=1", launcher, fixed = TRUE) &&
    grepl("minimum_reserved_physical_cores", launcher, fixed = TRUE),
    "physical scheduler and reserve")
  check(grepl("app_joint_nonlinear_r3_worker_reusable", launcher, fixed = TRUE) &&
    grepl("control_module_sha256", launcher, fixed = TRUE) &&
    !grepl("rhs", launcher, ignore.case = TRUE) &&
    grepl("DOWNSTREAM_NOT_LAUNCHED",
      paste(deparse(app_joint_nonlinear_r3_finalize), collapse = "\n"), fixed = TRUE),
    "restart safety and downstream stop")

  production_root <- Sys.getenv("JOINT_AOA_NONLINEAR_R3_PRODUCTION_ROOT",
    unset = "")
  scientific_root <- Sys.getenv("JOINT_AOA_NONLINEAR_R3_SCIENTIFIC_ROOT",
    unset = "")
  if (nzchar(production_root) || nzchar(scientific_root)) {
    check(nzchar(production_root) && nzchar(scientific_root),
      "production paths are supplied together")
    observed <- app_joint_nonlinear_r3_preflight(production_root, root,
      normalizePath(scientific_root, mustWork = TRUE),
      observed_scientific_head = contract$scientific_head)
    check(nrow(observed) == 1L && observed$status == "R3_PREFLIGHT_PASS" &&
      observed$workers == 576L && observed$candidates == 64L &&
      observed$reservoir_seeds == 3L && !observed$protected_rows_opened &&
      !observed$repeated_expansion_allowed,
      "production frozen-input preflight")
  }

  cat(sprintf("JOINT_AOA_NONLINEAR_R3_V1_TEST_PASS checks=%d production_runs=0\n",
    checks))
})
