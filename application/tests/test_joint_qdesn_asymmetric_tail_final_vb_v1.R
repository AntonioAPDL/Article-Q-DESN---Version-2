#!/usr/bin/env Rscript

local({
  root <- if (dir.exists(file.path(getwd(), "application", "R"))) normalizePath(getwd()) else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  old <- getwd(); on.exit(setwd(old), add = TRUE); setwd(root)
  control_root <- root
  source("application/scripts/_joint_qdesn_asymmetric_tail_final_vb_v1_bootstrap.R",
    local = environment())
  checks <- 0L
  check <- function(value, label) {
    stopifnot(isTRUE(value)); checks <<- checks + 1L
  }
  reject <- function(expr, label) {
    error <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(error, "error")); checks <<- checks + 1L
  }

  contract <- app_joint_asymmetric_tail_fvb_read_contract(root)
  check(contract$scientific_head == "4fae1006d8b67622c61853e05d085e8fb32e0165" &&
    contract$scientific_branch ==
      "work/joint-qdesn-asymmetric-tail-r1a-v1-20261203" &&
    contract$control_parent_head == "1b8951ba5fe68474eb0b806bbbf9e8886849fa49",
    "frozen source identities")
  check(contract$selected_model_id == "m1_rank01_scale07" &&
    contract$selected_candidate_id == "asymmetric_laplace_tail__aoa_v1_1770",
    "S1 selection identity")
  check(contract$architecture_manifest_sha256 ==
      "403d0652a0257ab5ca3568bd9cb5d8e8eada08b515aa6e9ae730f28480b6f010" &&
    contract$candidate_registry_sha256 ==
      "935db9c4982de275c9641d386517292e63c0b187b456360bc9b6b9a7a75d5f19",
    "frozen architecture source identities")
  check(identical(contract$tau, c(.05, .10, .25, .50, .75, .90, .95)) &&
    contract$fit_rows == 1300L && contract$evaluation_rows == 990L &&
    contract$vb_components == 17L && contract$model_cells == 4L,
    "final-grid and sample boundary")
  check(contract$normal_tau0 == 1e5 && contract$quantile_tau0 == 1e6 &&
    contract$slab_mode == "learned" && contract$prior_translation ==
      "selected_learned_slab_anchor_innovation_v1",
    "selected scales and explicit translation")
  check(contract$vb_max_iter == 500L && contract$vb_min_iter == 50L &&
    contract$vb_tolerance == 1e-3 && contract$exal_vb_method == "VB1_structured_v",
    "final VB controls")
  check(contract$exal_method == "M0_v_collapsed_support_logit" &&
    contract$al_sigma_support == "(0,Inf)" &&
    !contract$automatic_mcmc_launch && !contract$scalar_convergence_is_hard_gate,
    "future MCMC kernel and launch boundary")

  selected <- data.frame(s1_model_id = contract$selected_model_id,
    normal_rhs_tau0 = contract$normal_tau0, rhs_tau0 = contract$quantile_tau0,
    rhs_zeta2_profile = contract$slab_mode, rhs_zeta2_fixed = NA_real_,
    stringsAsFactors = FALSE)
  priors <- app_joint_asymmetric_tail_fvb_prior_map(selected, contract)
  check(nrow(priors) == 2L &&
    all(priors$anchor_tau0 == contract$quantile_tau0) &&
    all(priors$innovation_tau0 == contract$quantile_tau0) &&
    all(priors$anchor_slab_mode == "learned") &&
    all(priors$innovation_slab_mode == "learned") &&
    all(priors$slab_initialization == "fresh_gaussian_rhs_posterior_mean") &&
    !any(priors$joint_prior_tuned),
    "learned-slab identity translation is not new tuning")

  component <- function(gamma = NULL) {
    out <- list(beta_mean = c(1, 2), beta_cov = diag(2), alpha_mean = 0,
      sigma_mean = 1)
    if (!is.null(gamma)) out$gamma_mean <- gamma
    out
  }
  stacked <- app_joint_asymmetric_tail_fvb_stack(list(component(), component()))
  stacked_exal <- app_joint_asymmetric_tail_fvb_stack(list(component(.1), component(.2)))
  check(length(stacked$beta_mean) == 4L && all(dim(stacked$beta_cov) == c(4L, 4L)) &&
    length(stacked$alpha_mean) == 2L && is.null(stacked$gamma_mean) &&
    identical(stacked_exal$gamma_mean, c(.1, .2)), "independent fit stacking")
  check(app_joint_asymmetric_tail_fvb_finite(component()) &&
    !app_joint_asymmetric_tail_fvb_finite(component(gamma = Inf)), "finite-output gate")

  preflight_body <- paste(deparse(app_joint_asymmetric_tail_fvb_preflight), collapse = "\n")
  run_body <- paste(deparse(app_joint_asymmetric_tail_fvb_run), collapse = "\n")
  prepare_body <- paste(deparse(app_joint_asymmetric_tail_fvb_prepare), collapse = "\n")
  finalize_body <- paste(deparse(app_joint_asymmetric_tail_fvb_finalize), collapse = "\n")
  verify_body <- paste(deparse(app_joint_asymmetric_tail_fvb_verify_s1), collapse = "\n")
  normal_body <- paste(deparse(app_joint_asymmetric_tail_fvb_normal), collapse = "\n")
  fit_body <- paste(deparse(app_joint_asymmetric_tail_fvb_fit_packet), collapse = "\n")
  check(grepl("app_joint_asymmetric_tail_fvb_git_state", preflight_body, fixed = TRUE) &&
    grepl("S1 closeout identity changed", verify_body, fixed = TRUE),
    "frozen source and S1 hashes fail closed")
  check(grepl("feature_contract", verify_body, fixed = TRUE) &&
    grepl("raw_inputs_in_readout", verify_body, fixed = TRUE) &&
    grepl("full_states_all_layers", verify_body, fixed = TRUE),
    "design contract is recovered only from the frozen registry")
  check(grepl("zeta2_fixed = NULL", normal_body, fixed = TRUE) &&
    grepl("!zeta$fixed", normal_body, fixed = TRUE) &&
    grepl("slab_fixed = FALSE", normal_body, fixed = TRUE) &&
    grepl("slab_fixed = FALSE", fit_body, fixed = TRUE) &&
    !grepl("slab_fixed = TRUE", fit_body, fixed = TRUE),
    "selected learned-slab branch is preserved through all VB fits")
  check(grepl("evaluation_rows_used_for_selection = 0L", run_body, fixed = TRUE) &&
    grepl("protected_scores_computed = FALSE", run_body, fixed = TRUE) &&
    !grepl("forecast_score", run_body, fixed = TRUE),
    "VB worker cannot consume protected scores")
  check(grepl("FINAL_VB_COMPLETE_MCMC_FROZEN_NOT_LAUNCHED", finalize_body,
    fixed = TRUE) && grepl("M0_v_collapsed_support_logit",
      paste(contract$table$value, collapse = "\n"), fixed = TRUE) &&
    !grepl("app_joint_aoa_run_mcmc", finalize_body, fixed = TRUE),
    "finalizer freezes MCMC without launching it")
  check(grepl("vb_plan.sha256", prepare_body, fixed = TRUE) &&
    grepl("mcmc_plan.sha256", finalize_body, fixed = TRUE) &&
    grepl("vb_worker_manifest.csv", finalize_body, fixed = TRUE),
    "manifests use localized immutable receipts")
  resolver_body <- paste(c(preflight_body, run_body, finalize_body,
    deparse(app_joint_asymmetric_tail_fvb_status),
    readLines("application/scripts/check_joint_qdesn_asymmetric_tail_final_vb_v1.R",
      warn = FALSE)), collapse = "\n")
  check(grepl("contract$scenario_id", resolver_body, fixed = TRUE) &&
    !grepl("app_joint_aoa_scenario_root(root)", resolver_body, fixed = TRUE) &&
    !grepl("app_joint_aoa_scenario_root(args[[1L]])", resolver_body, fixed = TRUE),
    "every runtime entry point resolves the frozen non-default scenario")

  launcher <- paste(readLines(
    "application/scripts/launch_joint_qdesn_asymmetric_tail_final_vb_v1.sh", warn = FALSE),
    collapse = "\n")
  check(grepl("taskset -c", launcher, fixed = TRUE) &&
    grepl("maximum_physical_workers", launcher, fixed = TRUE) &&
    grepl("minimum_reserved_physical_cores", launcher, fixed = TRUE) &&
    grepl("OPENBLAS_NUM_THREADS=1", launcher, fixed = TRUE),
    "single-worker physical-capacity gate")
  affinity_calls <- gregexpr("taskset -c", launcher, fixed = TRUE)[[1L]]
  check(all(affinity_calls > 0L) && length(affinity_calls) == 5L,
    "every R execution phase is affinity-pinned")

  temp_control <- tempfile("asymmetric_tail_fvb_contract_")
  dir.create(file.path(temp_control, "application", "config"), recursive = TRUE)
  bad_contract <- contract$table
  bad_contract$value[bad_contract$name == "fit_rows"] <- "1299"
  app_write_csv(bad_contract, file.path(temp_control, "application", "config",
    "joint_qdesn_asymmetric_tail_final_vb_v1_execution.csv"))
  reject(app_joint_asymmetric_tail_fvb_read_contract(temp_control),
    "contract mutation is rejected")
  unlink(temp_control, recursive = TRUE, force = TRUE)

  production_root <- Sys.getenv("JOINT_ASYMMETRIC_TAIL_FINAL_VB_PRODUCTION_ROOT", unset = "")
  scientific_root <- Sys.getenv("JOINT_ASYMMETRIC_TAIL_FINAL_VB_SCIENTIFIC_ROOT", unset = "")
  if (nzchar(production_root) || nzchar(scientific_root)) {
    check(nzchar(production_root) && nzchar(scientific_root),
      "production paths are supplied together")
    observed <- app_joint_asymmetric_tail_fvb_preflight(production_root, root,
      scientific_root = normalizePath(scientific_root, mustWork = TRUE),
      require_prepared = FALSE)
    check(nrow(observed) == 1L &&
      observed$status == "ASYMMETRIC_TAIL_FINAL_VB_PREFLIGHT_PASS" &&
      observed$selected_model_id == contract$selected_model_id &&
      !observed$prepared, "production frozen-input preflight")
  }

  cat(sprintf("JOINT_ASYMMETRIC_TAIL_FINAL_VB_V1_TEST_PASS checks=%d production_runs=0\n",
    checks))
})
