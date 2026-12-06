#!/usr/bin/env Rscript

local({
  root <- if (dir.exists(file.path(getwd(), "application", "R"))) normalizePath(getwd()) else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  old <- getwd(); on.exit(setwd(old), add = TRUE); setwd(root)
  control_root <- root
  source("application/scripts/_joint_qdesn_student_t_s1_v1_bootstrap.R",
    local = environment())
  checks <- 0L
  check <- function(value, label) {
    stopifnot(isTRUE(value)); checks <<- checks + 1L
  }
  reject <- function(expr, label) {
    error <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(error, "error")); checks <<- checks + 1L
  }

  contract <- app_joint_student_t_s1_read_contract(root)
  check(contract$scientific_head == "31460efca76482ca596112e6d12a0e20d21b158f" &&
    contract$control_parent_head == "b7c139ca5b07d66a746e609c98a7c5324990e156" &&
    contract$control_branch == "work/joint-qdesn-student-t-s1-v1-20261206" &&
    contract$scenario_id == "student_t_location_scale",
    "frozen source identities")
  check(contract$authority_id == "student_t_location_scale__aoa_v1_0001" &&
    contract$authority_source_id == "student_t_location_scale__stronger_0001" &&
    contract$authority_normal_tau0 == 0.01 && contract$authority_al_tau0 == 0.01 &&
    contract$authority_slab_mode == "learned", "historical authority contract")
  check(contract$t1_module_sha256 ==
      "e2ec3a879ff8cbbc9075a5ca0f03573bb064b709a842bd2d012a982d6f599760" &&
    contract$t1_manifest_sha256 ==
      "0692818b30d8f2520798a6eab0c7e461ab86e60cf04b69701b4dbdfda3d3d2ff" &&
    contract$t1_decision_sha256 ==
      "50538bdf32c8d4e8216e3090856800fdd44c5b2c424f105a1fa0c3a822a2d199" &&
    contract$t1_selected_sha256 ==
      "64ae933a9f57b0a3575e30c0e00310593cd9fafca31fbb814f19eb5f6b1fa11e",
    "T1 closeout pins")
  check(contract$source_contract_sha256 ==
      "92371f45ad2c65969a1e369972eb82f74a510a67547d04b6c6b2681c0f7952b4" &&
    contract$source_base_contract_sha256 ==
      "e4cf3b86bb096e8b4ba7bc73e1cf63fba0cab2b4127597011b2dc0f1dd3fd50d",
    "immutable source-root pins")
  learned <- app_joint_student_t_m1_zeta2(data.frame(rhs_zeta2_fixed = NA_real_),
    list(rhs_state = list(e_inv_zeta2 = 0.25)))
  fixed <- app_joint_student_t_m1_zeta2(data.frame(rhs_zeta2_fixed = 3),
    list(rhs_state = list(e_inv_zeta2 = 0.25)))
  normal_initializer_body <- paste(deparse(app_joint_student_t_m1_normal_initializer),
    collapse = "\n")
  check(!learned$fixed && learned$value == 4 && fixed$fixed && fixed$value == 3 &&
    grepl("fixed <- NULL", normal_initializer_body, fixed = TRUE),
    "learned and fixed RHS slab dispatch")
  check(contract$challenger_count == 1L && contract$fixture_count == 5L &&
    contract$model_workers == 10L && contract$oracle_workers == 5L,
    "stage cardinalities")
  check(identical(contract$tau, c(0.05, 0.50, 0.95)) &&
    identical(contract$weights, c(0.25, 0.50, 0.25)) &&
    identical(contract$origins, 1:10), "score grid and origins")
  check(contract$feedback_policy == "median_al_posterior_predictive_path" &&
    contract$mixture_method == "exact_al_cdf_root" &&
    contract$primary_score == "canonical_three_level_dgp_expected_quantile_score",
    "operator and score contract")

  crossing <- matrix(c(2, 1, 0, 0, 1, 2), byrow = TRUE, nrow = 2)
  monotone <- app_joint_qdesn_apply_monotone_contract(crossing, contract$tau)
  check(sum(monotone$raw_crossing$n_crossing_pairs) > 0L &&
    sum(monotone$contract_crossing$n_crossing_pairs) == 0L &&
    all(monotone$qhat_contract[, 2:3, drop = FALSE] >=
      monotone$qhat_contract[, 1:2, drop = FALSE]),
    "canonical action contracts raw crossings")

  make_model <- function(id, role, scores, fit = 0.1) data.frame(
    scenario_id = "student_t_location_scale", candidate_id = id, s1_model_id = id,
    qualification_role = role, replicate_id = 1:5,
    canonical_three_level_dgp_expected_quantile_score = scores,
    canonical_three_level_realized_quantile_score = scores + 0.01,
    lower_training_mae = fit, median_training_mae = fit, upper_training_mae = fit,
    lower_horizon1_mae = fit, median_horizon1_mae = fit, upper_horizon1_mae = fit,
    lower_recursive_mae = fit, median_recursive_mae = fit, upper_recursive_mae = fit,
    raw_crossing_pairs = 0L, contract_crossing_pairs = 0L,
    n_adjusted_quantiles = 0L, hard_functional_pass = TRUE,
    convergence_review_only = FALSE, particle_stability_review = FALSE,
    warning_count = 0L, stringsAsFactors = FALSE)
  synthetic <- app_bind_rows_fill(list(
    make_model(contract$authority_id, "authority", rep(1, 5)),
    make_model("challenger_good", "challenger", rep(0.99, 5)),
    make_model("challenger_poor_fit", "challenger", rep(0.90, 5), fit = 1)))
  aggregate <- app_joint_student_t_s1_aggregate(synthetic, contract)
  contrasts <- app_joint_student_t_s1_contrasts(synthetic, aggregate, contract)
  good <- contrasts[contrasts$s1_model_id == "challenger_good", , drop = FALSE]
  poor <- contrasts[contrasts$s1_model_id == "challenger_poor_fit", , drop = FALSE]
  check(good$fit_capable && good$favorable_fixtures == 5L &&
    good$promotion_eligible && good$mean_delta < 0,
    "strict matched improvement promotes without a positive margin")
  check(!poor$fit_capable && !poor$promotion_eligible,
    "forecast score cannot waive a pathological fit")

  split_scores <- app_bind_rows_fill(list(
    make_model(contract$authority_id, "authority", rep(1, 5)),
    make_model("two_of_five", "challenger", c(0.98, 0.98, 1.01, 1.01, 1.01))))
  split_aggregate <- app_joint_student_t_s1_aggregate(split_scores, contract)
  split_contrast <- app_joint_student_t_s1_contrasts(split_scores, split_aggregate, contract)
  check(split_contrast$favorable_fixtures == 2L &&
    !split_contrast$promotion_eligible,
    "fewer than three favorable fixtures cannot promote")

  prepare_body <- paste(deparse(app_joint_student_t_s1_prepare), collapse = "\n")
  check(grepl("authority_normal_tau0", prepare_body, fixed = TRUE) &&
    grepl("learned_slab", prepare_body, fixed = TRUE) &&
    grepl("operator_normalized_authority", prepare_body, fixed = TRUE),
    "authority is normalized without challenger prior borrowing")
  freeze_body <- paste(deparse(app_joint_student_t_s1_freeze_table), collapse = "\n")
  freeze_compact <- gsub("[[:space:]]+", "", freeze_body)
  check(grepl("app_sha256_file(candidate_path)==app_sha256_file(path)",
    freeze_compact, fixed = TRUE) && !grepl("all.equal", freeze_body, fixed = TRUE),
    "frozen plans use deterministic serialized-byte equality")
  score_body <- paste(deparse(app_joint_student_t_s1_score), collapse = "\n")
  check(grepl("app_joint_qdesn_apply_monotone_contract", score_body, fixed = TRUE) &&
    grepl("sum(monotone$raw_crossing$n_crossing_pairs)", score_body, fixed = TRUE) &&
    grepl("sum(monotone$contract_crossing$n_crossing_pairs)", score_body, fixed = TRUE) &&
    grepl("feedback_path_sha256", score_body, fixed = TRUE) &&
    grepl("median_path_tolerance", score_body, fixed = TRUE),
    "S1 scores the canonical action on shared median paths")
  finalizer_body <- paste(deparse(app_joint_student_t_s1_finalize), collapse = "\n")
  check(grepl("FINAL_VB_PENDING_NOT_LAUNCHED", finalizer_body, fixed = TRUE) &&
    !grepl("run_worker", finalizer_body, fixed = TRUE),
    "S1 finalizer freezes selection without launching final VB")

  launcher <- paste(readLines("application/scripts/launch_joint_qdesn_student_t_s1_v1.sh",
    warn = FALSE), collapse = "\n")
  check(grepl("oracle|sentinel|full", launcher, fixed = TRUE) &&
    grepl("MODE RUNTIME_ROOT SOURCE_ROOT SCIENTIFIC_WORKTREE", launcher, fixed = TRUE) &&
    grepl("REQUIRED_CONTROL_BRANCH", launcher, fixed = TRUE) &&
    grepl("taskset -c", launcher, fixed = TRUE) &&
    grepl("OPENBLAS_NUM_THREADS=1", launcher, fixed = TRUE) &&
    grepl("minimum_reserved_physical_cores", launcher, fixed = TRUE),
    "staged launcher and physical-capacity gates are wired")
  resolver_bodies <- paste(c(
    deparse(app_joint_student_t_s1_scenario_root),
    deparse(app_joint_student_t_s1_roots),
    deparse(app_joint_student_t_s1_input_paths),
    deparse(app_joint_student_t_s1_preflight),
    deparse(app_joint_student_t_s1_prepare),
    deparse(app_joint_student_t_s1_run_oracle),
    deparse(app_joint_student_t_s1_finalize_oracles),
    deparse(app_joint_student_t_s1_run_worker),
    deparse(app_joint_student_t_s1_finalize), launcher,
    readLines("application/scripts/check_joint_qdesn_student_t_s1_v1.R",
      warn = FALSE),
    readLines("application/scripts/status_joint_qdesn_student_t_s1_v1.R",
      warn = FALSE)), collapse = "\n")
  check(grepl("contract$scenario_id", resolver_bodies, fixed = TRUE) &&
    grepl("source_root", resolver_bodies, fixed = TRUE) &&
    grepl("source_scenario", resolver_bodies, fixed = TRUE) &&
    !grepl("app_joint_aoa_scenario_root(root)", resolver_bodies, fixed = TRUE) &&
    !grepl("app_joint_aoa_scenario_root(args[[1]])", resolver_bodies, fixed = TRUE) &&
    !grepl("app_joint_aoa_campaign_root", resolver_bodies, fixed = TRUE),
    "every entry point separates runtime and immutable source roots")

  production_root <- Sys.getenv("JOINT_STUDENT_T_S1_PRODUCTION_ROOT", unset = "")
  source_root <- Sys.getenv("JOINT_STUDENT_T_S1_SOURCE_ROOT", unset = "")
  scientific_root <- Sys.getenv("JOINT_STUDENT_T_S1_SCIENTIFIC_ROOT", unset = "")
  if (nzchar(production_root) || nzchar(source_root) || nzchar(scientific_root)) {
    check(nzchar(production_root) && nzchar(source_root) && nzchar(scientific_root),
      "production paths are supplied together")
    observed <- app_joint_student_t_s1_preflight(production_root, source_root, root,
      scientific_root = normalizePath(scientific_root, mustWork = TRUE),
      require_plan = FALSE, require_oracle = FALSE)
    check(nrow(observed) == 1L &&
      observed$status == "STUDENT_T_S1_PREFLIGHT_PASS" &&
      observed$workers == 10L && observed$models == 2L && observed$fixtures == 5L &&
      observed$origins == 10L && observed$posterior_components == 32L &&
      !observed$protected_rows_opened, "production frozen-input preflight")
  }

  cat(sprintf("JOINT_STUDENT_T_S1_V1_TEST_PASS checks=%d production_runs=0\n", checks))
})
