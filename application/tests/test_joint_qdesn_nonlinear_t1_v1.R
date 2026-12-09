#!/usr/bin/env Rscript

local({
  root <- if (dir.exists(file.path(getwd(), "application", "R"))) normalizePath(getwd()) else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  old <- getwd(); on.exit(setwd(old), add = TRUE); setwd(root)
  checks <- 0L
  check <- function(value, label) {
    stopifnot(isTRUE(value)); checks <<- checks + 1L
  }
  reject <- function(expr, label) {
    error <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(error, "error")); checks <<- checks + 1L
  }

  raw_contract <- utils::read.csv(
    "application/config/joint_qdesn_nonlinear_t1_v1_execution.csv",
    stringsAsFactors = FALSE, check.names = FALSE)
  pending <- grepl("^PENDING_", raw_contract$value) |
    grepl("(^|;)PENDING_", raw_contract$value)
  if (any(pending)) {
    check(raw_contract$value[raw_contract$name == "required_scientific_head"] ==
      "1694af33d5da5179d3108a919927550a96be7a91" &&
      raw_contract$value[raw_contract$name == "required_scientific_branch"] ==
        "work/joint-qdesn-nonlinear-r1a-v1-20261207",
      "draft retains the frozen scientific source")
    check(all(c("required_control_parent_head", "required_m1_module_sha256",
      "required_m1_manifest_sha256", "required_m1_decision_sha256",
      "required_m1_selected_sha256", "required_m1_initializer_registry_sha256",
      "required_t1_plan_sha256", "required_t1_fixture_manifest_sha256",
      "required_execution_contract_sha256", "required_source_contract_sha256",
      "required_source_base_contract_sha256", "selected_quantile_spec_ids",
      "selected_architecture_ids") %in% raw_contract$name[pending]),
      "draft fails closed on every M1-dependent binding")
    invisible(lapply(c("application/R/joint_qdesn_nonlinear_t1_v1.R",
      "application/scripts/_joint_qdesn_nonlinear_t1_v1_bootstrap.R"), parse))
    cat(sprintf("JOINT_NONLINEAR_T1_V1_DRAFT_TEST_PASS checks=%d production_runs=0\n",
      checks))
    return(invisible())
  }

  control_root <- root
  source("application/scripts/_joint_qdesn_nonlinear_t1_v1_bootstrap.R",
    local = environment())

  contract <- app_joint_nonlinear_t1_read_contract(root)
  check(contract$scientific_head == "1694af33d5da5179d3108a919927550a96be7a91" &&
    grepl("^[a-f0-9]{40}$", contract$control_parent_head) &&
    contract$scenario_id == "nonlinear_reservoir_friendly" &&
    contract$control_branch == "work/joint-qdesn-nonlinear-t1-v1-20261208" &&
    length(contract$selected_profile_ids) == 3L &&
    !anyDuplicated(contract$selected_profile_ids) &&
    length(contract$selected_architecture_ids) >= 1L &&
    all(startsWith(contract$selected_architecture_ids,
      "nonlinear_reservoir_friendly__")),
    "frozen source identities")
  check(contract$t1_workers == 54L && contract$oracle_workers == 3L &&
    contract$profile_count == 3L && contract$t1_advance == 2L &&
    contract$t1_minimum_advance == 1L,
    "stage cardinalities")
  check(identical(contract$tail_levels, c(0.05, 0.95)) &&
    identical(contract$reservoir_seed_offsets, c(0L, 101L, 202L)) &&
    identical(contract$origins, 1:10), "frozen tails and contexts")
  check(contract$feedback_policy == "median_al_posterior_predictive_path" &&
    contract$mixture_method == "exact_al_cdf_root" &&
    identical(contract$three_level_weights, c(0.25, 0.50, 0.25)),
    "forecast and score contract")
  check(contract$normal_max_iter == 500L && contract$al_max_iter == 500L &&
    contract$normal_tolerance == 0.001 && contract$al_tolerance == 0.001 &&
    contract$posterior_components == 32L, "screening controls")

  z <- matrix(c(1, 2), ncol = 1L)
  median <- list(alpha = 0, beta = matrix(c(0.5, 0.5), ncol = 1L),
    sigma = c(1, 1))
  tail <- list(alpha = 0, beta = matrix(c(1, 1), ncol = 1L), sigma = c(1, 1))
  step_a <- app_joint_nonlinear_t1_component_step(z, median, tail, c(0.2, 0.8), 0.95)
  tail$beta <- matrix(c(3, 3), ncol = 1L)
  step_b <- app_joint_nonlinear_t1_component_step(z, median, tail, c(0.2, 0.8), 0.95)
  check(identical(step_a$generated_feedback, step_b$generated_feedback) &&
    step_a$tail_qhat != step_b$tail_qhat,
    "tail target changes the report but not recursive feedback")
  median$beta <- matrix(c(1.5, 1.5), ncol = 1L)
  step_c <- app_joint_nonlinear_t1_component_step(z, median, tail, c(0.2, 0.8), 0.95)
  check(!identical(step_b$generated_feedback, step_c$generated_feedback),
    "median model alone controls recursive response generation")
  reject(app_joint_nonlinear_t1_component_step(z, median,
    list(alpha = 0, beta = matrix(c(1, 1), ncol = 1L), sigma = c(1, -1)),
    c(0.2, 0.8), 0.95), "unsupported tail scale fails closed")

  tiny_design <- list(Z = matrix(c(1, 2, 3, 4), nrow = 2), y = c(1, 2),
    train_local = 1:2)
  candidate <- data.frame(rhs_tau0 = 10, stringsAsFactors = FALSE)
  normal <- list(zeta2 = 64, slab_fixed = TRUE, alpha_mean = 0.25,
    residual_sd = 1, alpha_prior_sd = 4)
  h1 <- app_joint_nonlinear_t1_identity_hashes(candidate, tiny_design, normal, 0.05,
    contract)
  h2 <- app_joint_nonlinear_t1_identity_hashes(candidate, tiny_design, normal, 0.95,
    contract)
  check(h1$posterior_target_sha256 != h2$posterior_target_sha256 &&
    h1$effective_sampler_control_sha256 == h2$effective_sampler_control_sha256,
    "tail target and effective controls are accounted separately")
  normal$alpha_mean <- 100
  h3 <- app_joint_nonlinear_t1_identity_hashes(candidate, tiny_design, normal, 0.05,
    contract)
  check(h1$posterior_target_sha256 != h3$posterior_target_sha256,
    "normal-derived intercept prior is part of the target identity")

  context <- expand.grid(replicate_id = 1:3,
    reservoir_seed_offset = c(0L, 101L, 202L), stringsAsFactors = FALSE)
  make_profile <- function(id, score, fit = 0.1) cbind(context,
    data.frame(m1_quantile_spec_id = id,
      three_level_dgp_expected_quantile_score = score,
      three_level_realized_quantile_score = score + 0.01,
      lower_training_mae = fit, median_training_mae = fit,
      upper_training_mae = fit, lower_horizon1_mae = fit,
      median_horizon1_mae = fit, upper_horizon1_mae = fit,
      raw_crossing_pairs = 0L, contract_crossing_pairs = 0L,
      median_path_max_abs_difference = 0, hard_functional_pass = TRUE,
      convergence_review = FALSE, particle_review = FALSE, warning_count = 0L,
      stringsAsFactors = FALSE))
  aggregate <- app_joint_nonlinear_t1_aggregate(app_bind_rows_fill(list(
    make_profile("a", 1.0), make_profile("b", 0.9), make_profile("c", 1.1))), contract)
  check(nrow(aggregate) == 3L && all(aggregate$fit_capable) &&
    aggregate$m1_quantile_spec_id[aggregate$rank == 1L] == "b",
    "complete fit-capable profiles rank by mean three-level score")
  poor <- app_bind_rows_fill(list(make_profile("a", 1.0),
    make_profile("b", 0.9), make_profile("c", 1.1, fit = 1)))
  poor_aggregate <- app_joint_nonlinear_t1_aggregate(poor, contract)
  check(!poor_aggregate$fit_capable[poor_aggregate$m1_quantile_spec_id == "c"],
    "forecast score cannot waive a pathological fit")
  one_qualified <- poor_aggregate
  one_qualified$fit_capable <- one_qualified$m1_quantile_spec_id == "b"
  selected_one <- app_joint_nonlinear_t1_select(one_qualified, contract)
  check(nrow(selected_one) == 1L && selected_one$m1_quantile_spec_id == "b",
    "one qualified profile advances without admitting failed runners-up")
  selected_two <- app_joint_nonlinear_t1_select(aggregate, contract)
  check(nrow(selected_two) == 2L && identical(selected_two$m1_quantile_spec_id,
    c("b", "a")), "selection retains at most two qualified profiles")
  none_qualified <- one_qualified
  none_qualified$fit_capable <- FALSE
  reject(app_joint_nonlinear_t1_select(none_qualified, contract),
    "zero qualified profiles still fail closed")

  recursive_body <- paste(deparse(app_joint_nonlinear_t1_recursive_mixture), collapse = "\n")
  check(grepl("median_components", recursive_body, fixed = TRUE) &&
    grepl("generated_feedback", recursive_body, fixed = TRUE) &&
    grepl("tail_components", recursive_body, fixed = TRUE),
    "recursive operator separates median feedback and tail reporting")
  pair_body <- paste(deparse(app_joint_nonlinear_t1_pair_scores), collapse = "\n")
  check(grepl("feedback_path_sha256", pair_body, fixed = TRUE) &&
    grepl("median_path_tolerance", pair_body, fixed = TRUE) &&
    grepl("three_level_dgp_expected_quantile_score", pair_body, fixed = TRUE),
    "paired closeout verifies shared paths and weighted score")
  finalizer_body <- paste(deparse(app_joint_nonlinear_t1_finalize), collapse = "\n")
  check(grepl("S1_CHALLENGERS_FROZEN_BASELINE_PENDING_NOT_LAUNCHED",
    finalizer_body, fixed = TRUE) && !grepl("run_worker", finalizer_body, fixed = TRUE),
    "T1 finalizer freezes but cannot launch S1")

  launcher <- paste(readLines("application/scripts/launch_joint_qdesn_nonlinear_t1_v1.sh",
    warn = FALSE), collapse = "\n")
  check(grepl("oracle|sentinel|full", launcher, fixed = TRUE) &&
    grepl("taskset -c", launcher, fixed = TRUE) &&
    grepl("OPENBLAS_NUM_THREADS=1", launcher, fixed = TRUE) &&
    grepl("minimum_reserved_physical_cores", launcher, fixed = TRUE) &&
    grepl("The T1 production sentinel is stale or incompatible", launcher,
      fixed = TRUE),
    "staged launcher and physical-capacity gates are wired")
  resolver_bodies <- paste(c(
    deparse(app_joint_nonlinear_t1_scenario_root),
    deparse(app_joint_nonlinear_t1_preflight),
    deparse(app_joint_nonlinear_t1_prepare_oracles),
    deparse(app_joint_nonlinear_t1_run_oracle),
    deparse(app_joint_nonlinear_t1_finalize_oracles),
    deparse(app_joint_nonlinear_t1_run_worker),
    deparse(app_joint_nonlinear_t1_finalize), launcher,
    readLines("application/scripts/check_joint_qdesn_nonlinear_t1_v1.R",
      warn = FALSE),
    readLines("application/scripts/status_joint_qdesn_nonlinear_t1_v1.R",
      warn = FALSE)), collapse = "\n")
  check(grepl("contract$scenario_id", resolver_bodies, fixed = TRUE) &&
    !grepl("app_joint_aoa_scenario_root(root)", resolver_bodies, fixed = TRUE) &&
    !grepl("app_joint_aoa_scenario_root(args[[1]])", resolver_bodies, fixed = TRUE),
    "every runtime entry point resolves the frozen non-default scenario")

  production_root <- Sys.getenv("JOINT_NONLINEAR_T1_PRODUCTION_ROOT", unset = "")
  source_root <- Sys.getenv("JOINT_NONLINEAR_T1_SOURCE_ROOT", unset = "")
  scientific_root <- Sys.getenv("JOINT_NONLINEAR_T1_SCIENTIFIC_ROOT", unset = "")
  if (any(nzchar(c(production_root, source_root, scientific_root)))) {
    check(all(nzchar(c(production_root, source_root, scientific_root))),
      "production paths are supplied together")
    observed <- app_joint_nonlinear_t1_preflight(production_root, source_root, root,
      scientific_root = normalizePath(scientific_root, mustWork = TRUE),
      require_oracle = FALSE)
    check(nrow(observed) == 1L &&
      observed$status == "NONLINEAR_T1_PREFLIGHT_PASS" &&
      observed$workers == 54L && observed$profiles == 3L && observed$tails == 2L &&
      observed$fixtures == 3L && observed$reservoir_seeds == 3L &&
      observed$origins == 10L && observed$posterior_components == 32L &&
      !observed$protected_rows_opened, "production frozen-input preflight")
  }

  cat(sprintf("JOINT_NONLINEAR_T1_V1_TEST_PASS checks=%d production_runs=0\n", checks))
})
