#!/usr/bin/env Rscript

local({
  root <- if (dir.exists(file.path(getwd(), "application", "R"))) normalizePath(getwd()) else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  old <- getwd(); on.exit(setwd(old), add = TRUE); setwd(root)
  source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
  source("application/R/joint_qdesn_normal_r1b_v1.R")
  source("application/R/joint_qdesn_normal_local_expansion_v1.R")
  source("application/R/joint_qdesn_normal_r2_v1.R")
  checks <- 0L
  check <- function(value, label) {
    stopifnot(isTRUE(value)); checks <<- checks + 1L
  }
  reject <- function(expr, label) {
    error <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(error, "error")); checks <<- checks + 1L
  }

  contract <- app_joint_normal_r2_read_contract(root)
  check(identical(contract$scientific_head,
    "e70124a1da864fa547e75fdcbf5efcdf5e15bfc3") &&
    identical(contract$control_parent_head,
      "7310175b6b4150fceabc28e02adf5e347714147d") &&
    identical(contract$control_branch,
      "work/joint-qdesn-normal-r2-v1-20261210") &&
    identical(contract$worker_control_head,
      "c28489625ac4ddcd457988ff59a01a1ac9036725") &&
    identical(contract$worker_control_module_sha256,
      "7ec0657a9b2cb1a7d388fef6f92117f01536cf7e1a667a9c6d1f677a049af9d7") &&
    identical(contract$pre_r2_winner_id,
      "normal_bridge__aoa_local1_v1_0256") &&
    identical(contract$scenario_id, "normal_bridge"),
    "frozen source identities")
  check(contract$candidate_count == 421L && contract$fixture_count == 3L &&
    contract$worker_count == 1263L && contract$oracle_worker_count == 3L &&
    identical(contract$origins, 1:10),
    "R2 cardinality and origins")
  check(contract$frontier_count == 64L &&
    identical(contract$reservoir_seed_offsets, c(0L, 101L, 202L)) &&
    contract$r3_worker_count == 576L, "R3 freeze dimensions")
  check(contract$local_expansion_maximum == 1L && contract$maximum_workers == 12L &&
    contract$minimum_reserved_cores == 8L && contract$pinned_r_version == "4.6.0",
    "stopping and capacity policy")
  module_text <- paste(readLines("application/R/joint_qdesn_normal_r2_v1.R",
    warn = FALSE), collapse = "\n")
  check(grepl("app_joint_normal_r1b_apply_screen_rules", module_text,
      fixed = TRUE) &&
    !grepl("app_joint_gmb_r1b_apply_screen_rules", module_text, fixed = TRUE) &&
    !grepl("app_joint_aoa_r2_", module_text, fixed = TRUE),
    "Normal rules and collision-free R2 symbols")

  n <- 70L
  aggregate <- data.frame(candidate_id = sprintf("c%03d", seq_len(n)),
    candidate_role = rep(c("local_fit", "layered_fit", "supercritical",
      "global_unseen", "long_memory"), length.out = n), rank = seq_len(n),
    fit_capable = TRUE, joint_backend_eligible = TRUE,
    hard_functional_pass_all = TRUE, response_lags = rep(c(1L, 3L, 8L),
      length.out = n), retained_state_budget = rep(c(16L, 32L, 48L, 64L),
      length.out = n), D = rep(1:5, length.out = n), width_shape = "flat",
    rho_regime = "standard_subcritical", rho_requested_max = 0.9,
    input_scale = 0.1, stringsAsFactors = FALSE)
  plan <- data.frame(candidate_id = aggregate$candidate_id,
    r2_selection_reason = c(rep("fit_capable_rank", n - 1L),
      "historical_authority"), stringsAsFactors = FALSE)
  aggregate$fit_capable[[n]] <- FALSE
  aggregate$fit_capable[[n - 1L]] <- FALSE
  test_contract <- contract
  test_contract$pre_r2_winner_id <- "c069"
  frontier <- app_joint_normal_r2_select_frontier(aggregate, plan, test_contract)
  check(nrow(frontier) == 64L && !anyDuplicated(frontier$candidate_id) &&
    all(c("c069", "c070", "c001") %in% frontier$candidate_id) &&
    !app_as_bool_vec(frontier$fit_capable[frontier$candidate_id == "c070"])[[1L]],
    "score-diversity frontier retains both ineligible references explicitly")
  check(identical(frontier$advancement_reason[frontier$candidate_id == "c069"],
      "pre_r2_winner_reference") &&
    !app_as_bool_vec(frontier$fit_capable[frontier$candidate_id == "c069"])[[1L]],
    "pre-R2 winner is retained only as a labelled reference")
  check(identical(frontier$candidate_id[frontier$advancement_reason ==
      "numerical_winner"], "c001") &&
    app_as_bool_vec(frontier$fit_capable[frontier$advancement_reason ==
      "numerical_winner"])[[1L]],
    "numerical winner remains fit-capable when authority is reference-only")
  check(all(unique(aggregate$candidate_role) %in% frontier$candidate_role),
    "role representatives are preserved")
  invalid_authority <- aggregate
  invalid_authority$hard_functional_pass_all[[n]] <- FALSE
  reject(app_joint_normal_r2_select_frontier(invalid_authority, plan, test_contract),
    "functionally invalid historical authority rejected")
  invalid_pre_r2 <- aggregate
  invalid_pre_r2$hard_functional_pass_all[[n - 1L]] <- FALSE
  reject(app_joint_normal_r2_select_frontier(invalid_pre_r2, plan, test_contract),
    "functionally invalid pre-R2 winner rejected")
  reject(app_joint_normal_r2_select_frontier(aggregate[1:40, ], plan,
      test_contract),
    "undersized eligible frontier rejected")

  tmp <- tempfile("aoa_r2_"); dir.create(tmp)
  on.exit(unlink(tmp, recursive = TRUE, force = TRUE), add = TRUE)
  reusable <- file.path(tmp, "reusable"); dir.create(reusable)
  reusable_summary <- app_write_csv(data.frame(
    source_git_head = contract$scientific_head,
    worker_plan_sha256 = contract$r2_plan_sha256,
    control_git_head = "control-a", control_module_sha256 = "module-a",
    stringsAsFactors = FALSE), file.path(reusable, "summary.csv"))
  app_joint_shared_write_manifest(reusable, c(summary = reusable_summary))
  writeLines("completed", file.path(reusable, "DONE"))
  check(app_joint_normal_r2_worker_reusable(reusable, contract$scientific_head,
    contract$r2_plan_sha256, "control-a", "module-a") &&
    !app_joint_normal_r2_worker_reusable(reusable, contract$scientific_head,
      contract$r2_plan_sha256, "control-a", "module-a", "wrong-branch") &&
    !app_joint_normal_r2_worker_reusable(reusable, contract$scientific_head,
      contract$r2_plan_sha256, "control-b", "module-a"),
    "worker reuse includes control identity")
  oracle_reusable <- file.path(tmp, "oracle_reusable")
  dir.create(oracle_reusable)
  saveRDS(list(forecast_map = data.frame(origin_index = 1:10)),
    file.path(oracle_reusable, "origin_marginal_oracle.rds"))
  oracle_summary <- app_write_csv(data.frame(
    source_git_head = contract$scientific_head,
    worker_plan_sha256 = "oracle-plan", control_git_head = "control-a",
    control_module_sha256 = "module-a",
    oracle_sha256 = app_sha256_file(file.path(oracle_reusable,
      "origin_marginal_oracle.rds")), stringsAsFactors = FALSE),
    file.path(oracle_reusable, "summary.csv"))
  app_joint_shared_write_manifest(oracle_reusable, c(summary = oracle_summary,
    oracle = file.path(oracle_reusable, "origin_marginal_oracle.rds")))
  writeLines("completed", file.path(oracle_reusable, "DONE"))
  check(app_joint_normal_r2_oracle_worker_reusable(oracle_reusable,
    contract$scientific_head, "oracle-plan", "control-a", "module-a") &&
    !app_joint_normal_r2_oracle_worker_reusable(oracle_reusable,
      contract$scientific_head, "oracle-plan", "control-a", "module-a",
      "wrong-branch") &&
    !app_joint_normal_r2_oracle_worker_reusable(oracle_reusable,
      contract$scientific_head, "oracle-plan", "control-a", "module-b"),
    "full-origin oracle reuse includes control identity")
  fixture_manifest <- data.frame(replicate_id = 1:3, dgp_seed = 101:103,
    fixture_path = file.path(tmp, paste0("fixture_", 1:3, ".rds")),
    stringsAsFactors = FALSE)
  app_write_csv(fixture_manifest, file.path(tmp, "fixture_manifest.csv"))
  candidate_plan <- data.frame(candidate_id = aggregate$candidate_id,
    candidate_role = aggregate$candidate_role, structural_signature = paste0("s", 1:n),
    architecture_signature = paste0("a", 1:n), reservoir_seed = 1000L,
    rho_regime = "standard_subcritical", replicate_id = 1L, dgp_seed = 101L,
    fixture_path = fixture_manifest$fixture_path[[1L]], r2_worker_id = seq_len(n),
    origin_indices = "1;2;3;4;5;6;7;8;9;10", source_combined_rank = seq_len(n),
    r2_selection_reason = plan$r2_selection_reason, stringsAsFactors = FALSE)
  r3 <- app_joint_normal_r2_make_r3_plan(frontier, candidate_plan, tmp,
    test_contract)
  check(nrow(r3) == 576L && length(unique(r3$candidate_id)) == 64L &&
    identical(sort(unique(r3$reservoir_seed_offset)), c(0L, 101L, 202L)),
    "R3 candidate-fixture-seed expansion")
  check(all(table(r3$candidate_id) == 9L) && !anyDuplicated(r3$r3_worker_id) &&
    all(r3$origin_indices == "1;2;3;4;5;6;7;8;9;10"),
    "R3 worker identities and origins")

  launcher <- paste(readLines("application/scripts/launch_joint_qdesn_normal_r2_v1.sh",
    warn = FALSE), collapse = "\n")
  check(grepl("taskset -c", launcher, fixed = TRUE) &&
    grepl("OPENBLAS_NUM_THREADS=1", launcher, fixed = TRUE) &&
    grepl("minimum_reserved_physical_cores", launcher, fixed = TRUE),
    "physical scheduler and reserve")
  check(grepl("app_joint_normal_r2_worker_reusable", launcher, fixed = TRUE) &&
    grepl("prepare_joint_qdesn_normal_r2_oracle_v1.R", launcher, fixed = TRUE) &&
    grepl("finalize_joint_qdesn_normal_r2_oracle_v1.R", launcher, fixed = TRUE) &&
    grepl("control_module_sha256", launcher, fixed = TRUE) &&
    !grepl("run_joint_qdesn_regime_r3", launcher, fixed = TRUE) &&
    grepl("R2_COMPLETE_R3_FROZEN_NOT_LAUNCHED",
      paste(deparse(app_joint_normal_r2_finalize), collapse = "\n"), fixed = TRUE),
    "restart safety and downstream stop")
  check(grepl("SCENARIO_ROOT=\"$ROOT/scenarios/normal_bridge\"",
      launcher, fixed = TRUE) &&
    !grepl("gaussian_mixture_bridge", launcher, fixed = TRUE),
    "launcher is scenario-exact")

  production_root <- Sys.getenv("JOINT_NORMAL_R2_PRODUCTION_ROOT", unset = "")
  scientific_root <- Sys.getenv("JOINT_NORMAL_R2_SCIENTIFIC_ROOT", unset = "")
  if (nzchar(production_root) || nzchar(scientific_root)) {
    check(nzchar(production_root) && nzchar(scientific_root),
      "production paths are supplied together")
    observed <- app_joint_normal_r2_input_preflight(production_root, root,
      normalizePath(scientific_root, mustWork = TRUE),
      observed_scientific_head = contract$scientific_head)
    check(nrow(observed) == 1L && observed$status == "R2_INPUT_PREFLIGHT_PASS" &&
      observed$workers == 1263L && observed$candidates == 421L &&
      !observed$protected_rows_opened && !observed$repeated_expansion_allowed,
      "production frozen-input preflight")
  }

  cat(sprintf("JOINT_NORMAL_R2_V1_TEST_PASS checks=%d production_runs=0\n",
    checks))
})
