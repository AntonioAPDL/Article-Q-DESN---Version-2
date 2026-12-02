#!/usr/bin/env Rscript

local({
  root <- if (dir.exists(file.path(getwd(), "application", "R"))) normalizePath(getwd()) else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  old <- getwd(); on.exit(setwd(old), add = TRUE); setwd(root)
  control_root <- root
  source("application/scripts/_joint_qdesn_regime_final_vb_v1_bootstrap.R",
    local = environment())
  checks <- 0L
  check <- function(value, label) {
    stopifnot(isTRUE(value)); checks <<- checks + 1L
  }
  reject <- function(expr, label) {
    error <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(error, "error")); checks <<- checks + 1L
  }

  contract <- app_joint_regime_fvb_read_contract(root)
  check(contract$scientific_head == "aee8181eab15dcd7c87b8733a5af43550cebeb01" &&
    contract$scientific_branch ==
      "work/joint-qdesn-all-scenario-operator-aligned-base-v1-20261129" &&
    contract$control_parent_head == "34670ff4aefc906efbcf0c3c6b655951da7dc9bd",
    "frozen source identities")
  check(contract$selected_model_id == "m1_rank01_scale06" &&
    contract$selected_candidate_id == "regime_shift__aoa_v1_2548",
    "S1 selection identity")
  check(contract$scenario_freeze_manifest_sha256 ==
      "cc86e9c4d2c3b1a42e8bf42cfd78ee0631012758eb584b91fddd2d08bea86950" &&
    contract$candidate_registry_sha256 ==
      "cf1d69b44dfca591c4dc97af70e9d64f454ca2f890602b50706f230543b97018",
    "frozen architecture source identities")
  check(identical(contract$tau, c(.05, .10, .25, .50, .75, .90, .95)) &&
    contract$fit_rows == 1300L && contract$evaluation_rows == 990L &&
    contract$vb_components == 17L && contract$model_cells == 4L,
    "final-grid and sample boundary")
  check(contract$normal_tau0 == 1e5 && contract$quantile_tau0 == 2e5 &&
    contract$zeta2 == 64 &&
    contract$prior_translation == "selected_identity_anchor_innovation_v1",
    "selected scales and explicit translation")
  check(contract$vb_max_iter == 1600L && contract$vb_tolerance == 1e-5 &&
    contract$exal_vb_method == "VB1_structured_v",
    "final VB controls")
  check(contract$exal_method == "M0_v_collapsed_support_logit" &&
    contract$al_sigma_support == "(0,Inf)" &&
    !contract$automatic_mcmc_launch && !contract$scalar_convergence_is_hard_gate,
    "future MCMC kernel and launch boundary")

  selected <- data.frame(s1_model_id = contract$selected_model_id,
    normal_rhs_tau0 = contract$normal_tau0, rhs_tau0 = contract$quantile_tau0,
    rhs_zeta2_fixed = contract$zeta2, stringsAsFactors = FALSE)
  priors <- app_joint_regime_fvb_prior_map(selected, contract)
  check(nrow(priors) == 2L &&
    all(priors$anchor_tau0 == contract$quantile_tau0) &&
    all(priors$innovation_tau0 == contract$quantile_tau0) &&
    all(priors$anchor_zeta2 == contract$zeta2) &&
    all(priors$innovation_zeta2 == contract$zeta2) &&
    !any(priors$joint_prior_tuned), "identity translation is not new tuning")

  component <- function(gamma = NULL) {
    out <- list(beta_mean = c(1, 2), beta_cov = diag(2), alpha_mean = 0,
      sigma_mean = 1)
    if (!is.null(gamma)) out$gamma_mean <- gamma
    out
  }
  stacked <- app_joint_regime_fvb_stack(list(component(), component()))
  stacked_exal <- app_joint_regime_fvb_stack(list(component(.1), component(.2)))
  check(length(stacked$beta_mean) == 4L && all(dim(stacked$beta_cov) == c(4L, 4L)) &&
    length(stacked$alpha_mean) == 2L && is.null(stacked$gamma_mean) &&
    identical(stacked_exal$gamma_mean, c(.1, .2)), "independent fit stacking")
  check(app_joint_regime_fvb_finite(component()) &&
    !app_joint_regime_fvb_finite(component(gamma = Inf)), "finite-output gate")

  preflight_body <- paste(deparse(app_joint_regime_fvb_preflight), collapse = "\n")
  run_body <- paste(deparse(app_joint_regime_fvb_run), collapse = "\n")
  prepare_body <- paste(deparse(app_joint_regime_fvb_prepare), collapse = "\n")
  finalize_body <- paste(deparse(app_joint_regime_fvb_finalize), collapse = "\n")
  verify_body <- paste(deparse(app_joint_regime_fvb_verify_s1), collapse = "\n")
  check(grepl("app_joint_regime_fvb_git_state", preflight_body, fixed = TRUE) &&
    grepl("S1 closeout identity changed", verify_body, fixed = TRUE),
    "frozen source and S1 hashes fail closed")
  check(grepl("feature_contract", verify_body, fixed = TRUE) &&
    grepl("raw_inputs_in_readout", verify_body, fixed = TRUE) &&
    grepl("full_states_all_layers", verify_body, fixed = TRUE),
    "design contract is recovered only from the frozen registry")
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

  launcher <- paste(readLines(
    "application/scripts/launch_joint_qdesn_regime_final_vb_v1.sh", warn = FALSE),
    collapse = "\n")
  check(grepl("taskset -c", launcher, fixed = TRUE) &&
    grepl("maximum_physical_workers", launcher, fixed = TRUE) &&
    grepl("minimum_reserved_physical_cores", launcher, fixed = TRUE) &&
    grepl("OPENBLAS_NUM_THREADS=1", launcher, fixed = TRUE),
    "single-worker physical-capacity gate")
  affinity_calls <- gregexpr("taskset -c", launcher, fixed = TRUE)[[1L]]
  check(all(affinity_calls > 0L) && length(affinity_calls) == 5L,
    "every R execution phase is affinity-pinned")

  temp_control <- tempfile("regime_fvb_contract_")
  dir.create(file.path(temp_control, "application", "config"), recursive = TRUE)
  bad_contract <- contract$table
  bad_contract$value[bad_contract$name == "fit_rows"] <- "1299"
  app_write_csv(bad_contract, file.path(temp_control, "application", "config",
    "joint_qdesn_regime_final_vb_v1_execution.csv"))
  reject(app_joint_regime_fvb_read_contract(temp_control),
    "contract mutation is rejected")
  unlink(temp_control, recursive = TRUE, force = TRUE)

  production_root <- Sys.getenv("JOINT_REGIME_FINAL_VB_PRODUCTION_ROOT", unset = "")
  scientific_root <- Sys.getenv("JOINT_REGIME_FINAL_VB_SCIENTIFIC_ROOT", unset = "")
  if (nzchar(production_root) || nzchar(scientific_root)) {
    check(nzchar(production_root) && nzchar(scientific_root),
      "production paths are supplied together")
    observed <- app_joint_regime_fvb_preflight(production_root, root,
      scientific_root = normalizePath(scientific_root, mustWork = TRUE),
      require_prepared = FALSE)
    check(nrow(observed) == 1L &&
      observed$status == "REGIME_FINAL_VB_PREFLIGHT_PASS" &&
      observed$selected_model_id == contract$selected_model_id &&
      !observed$prepared, "production frozen-input preflight")
  }

  cat(sprintf("JOINT_REGIME_FINAL_VB_V1_TEST_PASS checks=%d production_runs=0\n",
    checks))
})
