#!/usr/bin/env Rscript

local({
  root <- if (dir.exists(file.path(getwd(), "application", "R"))) normalizePath(getwd()) else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  old <- getwd(); on.exit(setwd(old), add = TRUE); setwd(root)
  source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
  checks <- 0L
  check <- function(value, label) {
    stopifnot(isTRUE(value)); checks <<- checks + 1L
  }
  reject <- function(expr, label) {
    error <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(error, "error")); checks <<- checks + 1L
  }

  contract <- app_joint_aoa_read_contract()
  check(contract$candidate_count == 8192L && contract$tranche_a_count == 4096L &&
    contract$tranche_b_count == 4096L, "two-tranche candidate contract")
  check(identical(contract$within_origin_policy, "posterior_predictive_mixture") &&
    identical(contract$origin_update_policy, "teacher_forced_between_origins"),
    "forecast policy")
  check(contract$posterior_draws == 126L && contract$paths_per_draw == 16L &&
    contract$posterior_particles == 2016L, "particle factorization")
  check(identical(contract$exal_method, "M0_v_collapsed_support_logit") &&
    identical(contract$al_sigma_support, "(0,Inf)"), "MCMC kernels")
  check(!contract$scalar_mixing_is_hard_gate && contract$maximum_extension_blocks == 1L &&
    contract$protected_selection_forbidden && !contract$automatic_article_promotion,
    "scientific boundaries")

  scenarios <- app_joint_aoa_read_scenarios()
  expected_order <- c("persistent_heavy_tail", "regime_shift", "asymmetric_laplace_tail",
    "student_t_location_scale", "gaussian_mixture_bridge",
    "nonlinear_reservoir_friendly", "laplace_bridge", "normal_bridge")
  check(identical(scenarios$scenario_id, expected_order), "scenario execution order")
  baselines <- app_joint_aoa_read_baselines()
  check(nrow(baselines) == 8L && all(baselines$promotion_reference == "arm_b") &&
    all(baselines$arm_b_operator == baselines$arm_c_operator), "A/B/C baseline contract")

  regression <- app_joint_aoa_persistent_regression(contract)
  check(nrow(regression) == 8L && all(regression$verified), "persistent-tail byte regression")

  frozen_candidates <- file.path(app_joint_aoa_default_root(),
    "normal_bridge_sentinel_candidate_registry.csv")
  candidates <- if (file.exists(frozen_candidates)) app_read_csv(frozen_candidates) else {
    app_joint_aoa_candidate_registry("normal_bridge", contract,
      app_joint_aoa_read_axes(), scenarios)
  }
  audit <- app_joint_aoa_registry_audit(candidates, contract)
  expected_roles <- c(named_control = 32L, local_fit = 2048L, layered_fit = 2048L,
    long_memory = 1536L, supercritical = 1024L,
    high_capacity_diagnostic = 1024L, global_unseen = 480L)
  observed_roles <- table(candidates$candidate_role)
  check(nrow(candidates) == 8192L && !anyDuplicated(candidates$candidate_id) &&
    !anyDuplicated(candidates$structural_signature), "deterministic registry cardinality")
  check(identical(as.integer(observed_roles[names(expected_roles)]), as.integer(expected_roles)),
    "registry role allocation")
  check(audit$balanced[[1L]] && audit$tranche_a[[1L]] == 4096L &&
    audit$tranche_b[[1L]] == 4096L, "balanced tranches")
  check(all(tapply(candidates$tranche, candidates$candidate_role,
    function(x) sum(x == "A") == sum(x == "B"))), "within-role tranche balance")
  check(any(candidates$source_candidate_role == "anchor_authoritative_v2", na.rm = TRUE),
    "historical authority control retained")
  check(all(!app_as_bool_vec(candidates$raw_inputs_in_readout)) &&
    all(app_as_bool_vec(candidates$full_states_all_layers)), "pure-DESN readout contract")
  check(all(candidates$retained_state_budget[app_as_bool_vec(candidates$diagnostic_only)] <= 2000L) &&
    all(candidates$retained_state_budget[!app_as_bool_vec(candidates$diagnostic_only)] <= 84L),
    "diagnostic and promotable budgets separated")
  reject(app_joint_aoa_candidate_registry("not_a_scenario"), "scenario isolation")

  score_probe <- data.frame(candidate_id = sprintf("c%03d", 1:80),
    fit_capable = TRUE, improves_baseline = TRUE,
    structural_signature = sprintf("s%03d", 1:80), rank = 1:80,
    on_search_boundary = FALSE, fixture_rank_stable = TRUE, stringsAsFactors = FALSE)
  coverage_probe <- data.frame(required_stratum = c("roles", "boundaries"),
    coverage_pass = TRUE, stringsAsFactors = FALSE)
  no_trigger <- app_joint_aoa_tranche_b_decision(score_probe, coverage_probe, contract)
  check(!any(no_trigger$fired) && unique(no_trigger$decision) == "STOP_AFTER_TRANCHE_A",
    "tranche B can stop deterministically")
  boundary_probe <- score_probe; boundary_probe$on_search_boundary[1:8] <- TRUE
  boundary <- app_joint_aoa_tranche_b_decision(boundary_probe, coverage_probe, contract)
  check(boundary$fired[boundary$trigger == "boundary_concentration"] &&
    unique(boundary$decision) == "LAUNCH_TRANCHE_B", "boundary trigger")
  coverage_probe$coverage_pass[[2L]] <- FALSE
  coverage <- app_joint_aoa_tranche_b_decision(score_probe, coverage_probe, contract)
  check(coverage$fired[coverage$trigger == "coverage_failure"], "coverage trigger")

  base <- app_joint_sw_read_contract()
  derived <- app_joint_sw_derived_dgp_registry(base, app_joint_sw_read_registry())
  row <- derived[derived$scenario_id == "normal_bridge", , drop = FALSE]
  row$seed <- scenarios$selector_seed_base[scenarios$scenario_id == "normal_bridge"] + 81000L
  row$seed_role <- "aoa_unit_sentinel"
  fixture <- app_joint_qdesn_fixture_from_registry_row(row)
  fixture$registry_row <- row
  selector <- app_joint_aoa_selector_fixture(fixture, base)
  keep <- fixture$detailed_split$role %in% c("desn_washout", "fit")
  check(selector$protected_rows_persisted == 0L && nrow(selector$detailed_split) == 1800L,
    "selection fixture excludes final evaluation")
  check(identical(selector$mu, fixture$mu[keep]) &&
    identical(selector$sigma, fixture$sigma[keep]) &&
    length(selector$mu) == nrow(selector$detailed_split) &&
    all(is.finite(selector$mu)) && all(is.finite(selector$sigma)) &&
    all(selector$sigma > 0), "selector DGP score fields align without protected rows")
  smoke <- app_joint_aoa_operator_smoke(selector, contract)
  check(smoke$summary$operator_values_finite && smoke$summary$operator_cdf_in_unit_interval &&
    smoke$summary$contract_crossing_pairs == 0L, "predictive-mixture operator smoke")
  regularized_probe <- data.frame(location_functionals_finite = TRUE,
    calibration_acrps_mean = 0.25, training_location_mae = 0.1,
    condition_number = Inf, stringsAsFactors = FALSE)
  check(app_joint_aoa_sentinel_functional_pass(regularized_probe, "normal_rhs"),
    "regularized design conditioning remains review-only")
  regularized_probe$calibration_acrps_mean <- NA_real_
  check(!app_joint_aoa_sentinel_functional_pass(regularized_probe, "normal_rhs"),
    "nonfinite forecast functional remains a hard failure")

  check(identical(names(app_joint_aoa_stage_spec("r1a")), c("plan", "id")) &&
    identical(names(app_joint_aoa_stage_spec("final_mcmc")), c("plan", "id")),
    "all stage contracts registered")
  reject(app_joint_aoa_stage_spec("article"), "article is not a scientific worker stage")
  launcher <- readLines(
    "application/scripts/launch_joint_qdesn_all_scenario_operator_aligned_v1_sentinel.sh",
    warn = FALSE)
  check(any(grepl("cpu_fifo", launcher, fixed = TRUE)) &&
    any(grepl("taskset -c", launcher, fixed = TRUE)) &&
    !any(grepl("i %", launcher, fixed = TRUE)), "dynamic physical-core scheduler")

  cat(sprintf("JOINT_AOA_V1_TEST_PASS checks=%d production_runs=0\n", checks))
})
