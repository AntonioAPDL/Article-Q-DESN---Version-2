#!/usr/bin/env Rscript

local({
  root <- if (dir.exists(file.path(getwd(), "application", "R"))) normalizePath(getwd()) else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  old <- getwd(); on.exit(setwd(old), add = TRUE); setwd(root)
  source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
  checks <- 0L
  check <- function(value) { stopifnot(isTRUE(value)); checks <<- checks + 1L }

  campaign <- app_joint_aoa_default_root()
  scenario <- app_joint_aoa_scenario_root(campaign)
  provenance <- app_joint_aoa_historical_provenance(scenario)
  check(nrow(provenance) == 1L && provenance$arm_a_rows == 8L)
  check(provenance$architecture_fields_match && !provenance$protected_arm_b_score_opened)
  check(provenance$protected_arm_b_normalization ==
    "DEFERRED_UNTIL_ARCHITECTURE_AND_PRIORS_FROZEN")
  check(identical(app_joint_aoa_campaign_root(scenario), normalizePath(campaign)))
  check(identical(app_joint_aoa_stage_spec("r1a_baseline")[["id"]],
    "r1a_baseline_worker_id"))
  check(identical(app_joint_aoa_stage_spec("oracle")[["id"]], "oracle_worker_id"))
  reusable_root <- tempfile("aoa_reusable_")
  dir.create(reusable_root)
  on.exit(unlink(reusable_root, recursive = TRUE, force = TRUE), add = TRUE)
  reusable_summary <- app_write_csv(data.frame(source_git_head = "head-a",
    worker_plan_sha256 = "plan-a", stringsAsFactors = FALSE),
    file.path(reusable_root, "summary.csv"))
  app_joint_shared_write_manifest(reusable_root, c(summary = reusable_summary))
  writeLines("completed", file.path(reusable_root, "DONE"))
  check(app_joint_aoa_worker_reusable(reusable_root, "head-a", "plan-a"))
  check(!app_joint_aoa_worker_reusable(reusable_root, "head-b", "plan-a"))
  check(!app_joint_aoa_worker_reusable(reusable_root, "head-a", "plan-b"))
  check(!app_joint_aoa_worker_reusable(file.path(reusable_root, "absent"),
    "head-a", "plan-a"))
  execution <- app_joint_aoa_read_execution_contract()
  check(execution$recursive_paths == 16L && execution$report_uniforms == 32L &&
    execution$oracle_paths_per_shard == 4096L && execution$oracle_shards == 8L)
  q <- app_joint_aoa_normal_mixture_quantiles(rep(2, 4), rep(3, 4),
    c(.05, .5, .95), 32L)
  check(max(abs(q - (2 + 3 * stats::qnorm(c(.05, .5, .95))))) < 1e-12)

  probe <- data.frame(candidate_id = rep(c("a", "b"), each = 3L),
    scenario_id = "regime_shift", candidate_role = "local_fit",
    structural_signature = rep(c("sa", "sb"), each = 3L),
    architecture_signature = rep(c("aa", "ab"), each = 3L),
    D = rep(c(1L, 2L), each = 3L), n = rep(c("12", "12;12"), each = 3L),
    retained_state_budget = rep(c(12L, 24L), each = 3L), response_lags = 3L,
    alpha = "0.5", rho = "0.9", pi_w = "0.1", pi_in = "0.1",
    input_scale = 0.1, reservoir_seed = 1L, rho_requested_max = 0.9,
    diagnostic_only = FALSE, joint_backend_eligible = TRUE, tranche = "A",
    replicate_id = rep(1:3, 2L), status = "completed",
    hard_functional_pass = TRUE, protected_rows_loaded = 0L,
    training_location_mae = c(.2, .21, .19, .3, .31, .29),
    training_location_rmse = c(.3, .31, .29, .4, .41, .39),
    horizon1_location_mae = c(.2, .22, .18, .3, .32, .28),
    recursive_location_mae = c(.25, .26, .24, .35, .36, .34),
    origin_marginal_dgp_integrated_acrps = c(.4, .41, .39, .5, .51, .49),
    realized_acrps = c(.42, .43, .41, .52, .53, .51),
    calibration_acrps_mean = c(.4, .41, .39, .5, .51, .49),
    warning_count = 0L, runtime_seconds_total = 1, stringsAsFactors = FALSE)
  aggregate <- app_joint_aoa_ridge_aggregate(probe)
  check(nrow(aggregate) == 2L && all(aggregate$replicates == 3L))
  check(abs(aggregate$calibration_acrps_mean[aggregate$candidate_id == "a"] - .4) < 1e-12)
  check(abs(aggregate$origin_marginal_dgp_integrated_acrps_mean[
    aggregate$candidate_id == "a"] - .4) < 1e-12)
  check(all(aggregate$hard_functional_pass_all))
  stable <- app_joint_aoa_fixture_stability(probe, aggregate)
  check(length(stable) == 2L && all(stable))
  probe$status[[1L]] <- "contract_disqualified"
  probe$hard_functional_pass[[1L]] <- FALSE
  disqualified <- app_joint_aoa_ridge_aggregate(probe)
  check(!disqualified$hard_functional_pass_all[disqualified$candidate_id == "a"])
  check(is.infinite(disqualified$calibration_acrps_mean[disqualified$candidate_id == "a"]))

  registry <- data.frame(candidate_role = c("local_fit", "local_fit", "named_control",
      "named_control"), tranche = c("A", "B", "A", "B"), D = c(1L, 2L, 1L, 2L),
    response_lags = c(1L, 2L, 1L, 2L), diagnostic_only = c(FALSE, FALSE, TRUE, TRUE),
    rho_requested_max = c(.9, .9, 1.1, 1.1), stringsAsFactors = FALSE)
  coverage_aggregate <- registry[registry$tranche == "A", , drop = FALSE]
  coverage <- app_joint_aoa_coverage(coverage_aggregate, registry)
  check(all(coverage$coverage_pass[grepl("^role:", coverage$required_stratum)]))
  check(any(!coverage$coverage_pass))

  baseline_plan <- app_read_csv(file.path(scenario, "baseline_normalization_plan.csv"))
  check(nrow(baseline_plan) == 8L && all(baseline_plan$status == "FROZEN_NOT_LAUNCHED"))
  check(!file.exists(file.path(scenario, "baseline_workers")))
  launcher <- readLines(
    "application/scripts/launch_joint_qdesn_all_scenario_operator_aligned_v1_regime_r1a.sh",
    warn = FALSE)
  check(any(grepl("<= 15", launcher, fixed = TRUE)) &&
    any(grepl("reserved_free_physical_cores", launcher, fixed = TRUE)))
  check(any(grepl("r1a_baseline", launcher, fixed = TRUE)) &&
    any(grepl("run_stage r1a", launcher, fixed = TRUE)) &&
    any(grepl("run_stage oracle", launcher, fixed = TRUE)))
  check(any(grepl("app_joint_aoa_worker_reusable", launcher, fixed = TRUE)) &&
    any(grepl("if (length(pending)) cat(pending", launcher, fixed = TRUE)))
  check(!any(grepl("baseline_normalization_plan", launcher, fixed = TRUE)))
  check(any(grepl("taskset -c", launcher, fixed = TRUE)) &&
    any(grepl("OPENBLAS_NUM_THREADS=1", launcher, fixed = TRUE)))

  cat(sprintf("JOINT_AOA_EXECUTION_TEST_PASS checks=%d production_runs=0\n", checks))
})
