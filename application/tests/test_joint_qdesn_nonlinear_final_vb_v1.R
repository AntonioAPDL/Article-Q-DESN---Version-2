#!/usr/bin/env Rscript

local({
  root <- if (dir.exists(file.path(getwd(), "application", "R"))) normalizePath(getwd()) else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  old <- getwd(); on.exit(setwd(old), add = TRUE); setwd(root)
  control_root <- root
  raw_contract <- utils::read.csv(
    "application/config/joint_qdesn_nonlinear_final_vb_v1_execution.csv",
    stringsAsFactors = FALSE, check.names = FALSE)
  pending <- grepl("^PENDING_", raw_contract$value)
  if (any(pending)) {
    value <- function(name) raw_contract$value[raw_contract$name == name][[1L]]
    stopifnot(value("required_scientific_head") ==
        "1694af33d5da5179d3108a919927550a96be7a91",
      value("required_scientific_branch") ==
        "work/joint-qdesn-nonlinear-r1a-v1-20261207",
      value("required_control_parent_head") == "PENDING_S1_CLOSEOUT_HEAD",
      value("rhs_slab_mode") == "PENDING_S1_SLAB_MODE",
      value("exal_method") == "M0_v_collapsed_support_logit",
      value("al_sigma_support") == "(0,Inf)",
      value("automatic_mcmc_launch") == "false")
    module <- paste(readLines("application/R/joint_qdesn_nonlinear_final_vb_v1.R",
      warn = FALSE), collapse = "\n")
    stopifnot(grepl('identical.contract.slab_mode, "fixed"', module),
      grepl("zeta2_fixed <- if (fixed)", module, fixed = TRUE),
      grepl("slab_fixed = fixed", module, fixed = TRUE),
      !file.exists("application/cache/joint_qdesn_nonlinear_final_vb_v1/RUNNING"))
    cat("JOINT_NONLINEAR_FINAL_VB_V1_DRAFT_TEST_PASS checks=2 production_runs=0\n")
    quit(save = "no", status = 0L)
  }
  source("application/scripts/_joint_qdesn_nonlinear_final_vb_v1_bootstrap.R",
    local = environment())
  checks <- 0L
  check <- function(value, label) {
    stopifnot(isTRUE(value)); checks <<- checks + 1L
  }
  reject <- function(expr, label) {
    error <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(error, "error")); checks <<- checks + 1L
  }

  contract <- app_joint_nonlinear_fvb_read_contract(root)
  check(contract$scientific_head == "1694af33d5da5179d3108a919927550a96be7a91" &&
    contract$scientific_branch ==
      "work/joint-qdesn-nonlinear-r1a-v1-20261207" &&
    grepl("^[0-9a-f]{40}$", contract$control_parent_head) &&
    contract$control_branch == "work/joint-qdesn-nonlinear-final-vb-v1-20261208",
    "frozen source identities")
  check(nzchar(contract$selected_model_id) &&
    startsWith(contract$selected_candidate_id, "nonlinear_reservoir_friendly__"),
    "S1 selection identity")
  check(grepl("^[0-9a-f]{64}$", contract$architecture_manifest_sha256) &&
    grepl("^[0-9a-f]{64}$", contract$candidate_registry_sha256),
    "frozen architecture source identities")
  check(all(grepl("^[0-9a-f]{64}$", c(contract$source_contract_sha256,
    contract$source_base_contract_sha256, contract$frozen_scenarios_sha256))),
    "frozen source campaign identities")
  check(identical(contract$tau, c(.05, .10, .25, .50, .75, .90, .95)) &&
    contract$fit_rows == 1300L && contract$evaluation_rows == 990L &&
    contract$vb_components == 17L && contract$model_cells == 4L,
    "final-grid and sample boundary")
  fixed <- identical(contract$slab_mode, "fixed")
  check(is.finite(contract$normal_tau0) && contract$normal_tau0 > 0 &&
    is.finite(contract$quantile_tau0) && contract$quantile_tau0 > 0 &&
    contract$slab_mode %in% c("learned", "fixed") &&
    ((fixed && is.finite(contract$zeta2_fixed) && contract$zeta2_fixed > 0 &&
      contract$prior_translation == "selected_fixed_slab_anchor_innovation_v1") ||
     (!fixed && !is.finite(contract$zeta2_fixed) &&
      contract$prior_translation == "selected_learned_slab_anchor_innovation_v1")),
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
    rhs_zeta2_profile = if (fixed) contract$zeta2_fixed else "learned",
    rhs_zeta2_fixed = contract$zeta2_fixed,
    stringsAsFactors = FALSE)
  priors <- app_joint_nonlinear_fvb_prior_map(selected, contract)
  check(nrow(priors) == 2L &&
    all(priors$anchor_tau0 == contract$quantile_tau0) &&
    all(priors$innovation_tau0 == contract$quantile_tau0) &&
    all(priors$anchor_slab_mode == contract$slab_mode) &&
    all(priors$innovation_slab_mode == contract$slab_mode) &&
    (if (fixed) all(priors$anchor_zeta2 == contract$zeta2_fixed) &&
      all(priors$innovation_zeta2 == contract$zeta2_fixed) &&
      all(priors$slab_initialization == "s1_selected_fixed_zeta2") else
      all(is.na(priors$anchor_zeta2)) && all(is.na(priors$innovation_zeta2)) &&
      all(priors$slab_initialization == "fresh_gaussian_rhs_posterior_mean")) &&
    !any(priors$joint_prior_tuned),
    "selected slab identity translation is not new tuning")

  component <- function(gamma = NULL) {
    out <- list(beta_mean = c(1, 2), beta_cov = diag(2), alpha_mean = 0,
      sigma_mean = 1)
    if (!is.null(gamma)) out$gamma_mean <- gamma
    out
  }
  stacked <- app_joint_nonlinear_fvb_stack(list(component(), component()))
  stacked_exal <- app_joint_nonlinear_fvb_stack(list(component(.1), component(.2)))
  check(length(stacked$beta_mean) == 4L && all(dim(stacked$beta_cov) == c(4L, 4L)) &&
    length(stacked$alpha_mean) == 2L && is.null(stacked$gamma_mean) &&
    identical(stacked_exal$gamma_mean, c(.1, .2)), "independent fit stacking")
  check(app_joint_nonlinear_fvb_finite(component()) &&
    !app_joint_nonlinear_fvb_finite(component(gamma = Inf)), "finite-output gate")

  preflight_body <- paste(deparse(app_joint_nonlinear_fvb_preflight), collapse = "\n")
  run_body <- paste(deparse(app_joint_nonlinear_fvb_run), collapse = "\n")
  prepare_body <- paste(deparse(app_joint_nonlinear_fvb_prepare), collapse = "\n")
  finalize_body <- paste(deparse(app_joint_nonlinear_fvb_finalize), collapse = "\n")
  verify_body <- paste(deparse(app_joint_nonlinear_fvb_verify_s1), collapse = "\n")
  normal_body <- paste(deparse(app_joint_nonlinear_fvb_normal), collapse = "\n")
  fit_body <- paste(deparse(app_joint_nonlinear_fvb_fit_packet), collapse = "\n")
  normal_compact <- gsub("[[:space:]]+", "", normal_body)
  check(grepl("app_joint_nonlinear_fvb_git_state", preflight_body, fixed = TRUE) &&
    grepl("S1 closeout identity changed", verify_body, fixed = TRUE),
    "frozen source and S1 hashes fail closed")
  check(grepl("feature_contract", verify_body, fixed = TRUE) &&
    grepl("raw_inputs_in_readout", verify_body, fixed = TRUE) &&
    grepl("full_states_all_layers", verify_body, fixed = TRUE),
    "design contract is recovered only from the frozen registry")
  check(grepl("zeta2_fixed <- if (fixed)", normal_body, fixed = TRUE) &&
    grepl("identical(isTRUE(zeta$fixed),fixed)", normal_compact, fixed = TRUE) &&
    grepl("slab_fixed = fixed", normal_body, fixed = TRUE) &&
    grepl("slab_fixed = fixed", fit_body, fixed = TRUE),
    "selected learned or fixed slab branch is preserved through all VB fits")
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
  resolver_body <- paste(c(deparse(app_joint_nonlinear_fvb_scenario_root),
    deparse(app_joint_nonlinear_fvb_roots),
    deparse(app_joint_nonlinear_fvb_input_paths), preflight_body, run_body,
    finalize_body,
    deparse(app_joint_nonlinear_fvb_status),
    readLines("application/scripts/check_joint_qdesn_nonlinear_final_vb_v1.R",
      warn = FALSE)), collapse = "\n")
  check(grepl("contract$scenario_id", resolver_body, fixed = TRUE) &&
    grepl("source_root", resolver_body, fixed = TRUE) &&
    grepl("source_scenario", resolver_body, fixed = TRUE) &&
    !grepl("app_joint_aoa_scenario_root(root)", resolver_body, fixed = TRUE) &&
    !grepl("app_joint_aoa_scenario_root(args[[1L]])", resolver_body, fixed = TRUE) &&
    !grepl("app_joint_aoa_campaign_root", resolver_body, fixed = TRUE),
    "every runtime entry point separates runtime and immutable source roots")

  launcher <- paste(readLines(
    "application/scripts/launch_joint_qdesn_nonlinear_final_vb_v1.sh", warn = FALSE),
    collapse = "\n")
  check(grepl("taskset -c", launcher, fixed = TRUE) &&
    grepl("maximum_physical_workers", launcher, fixed = TRUE) &&
    grepl("minimum_reserved_physical_cores", launcher, fixed = TRUE) &&
    grepl("OPENBLAS_NUM_THREADS=1", launcher, fixed = TRUE),
    "single-worker physical-capacity gate")
  affinity_calls <- gregexpr("taskset -c", launcher, fixed = TRUE)[[1L]]
  check(all(affinity_calls > 0L) && length(affinity_calls) == 5L,
    "every R execution phase is affinity-pinned")

  temp_control <- tempfile("nonlinear_fvb_contract_")
  dir.create(file.path(temp_control, "application", "config"), recursive = TRUE)
  bad_contract <- contract$table
  bad_contract$value[bad_contract$name == "fit_rows"] <- "1299"
  app_write_csv(bad_contract, file.path(temp_control, "application", "config",
    "joint_qdesn_nonlinear_final_vb_v1_execution.csv"))
  reject(app_joint_nonlinear_fvb_read_contract(temp_control),
    "contract mutation is rejected")
  unlink(temp_control, recursive = TRUE, force = TRUE)

  production_root <- Sys.getenv("JOINT_NONLINEAR_FINAL_VB_PRODUCTION_ROOT", unset = "")
  source_root <- Sys.getenv("JOINT_NONLINEAR_FINAL_VB_SOURCE_ROOT", unset = "")
  scientific_root <- Sys.getenv("JOINT_NONLINEAR_FINAL_VB_SCIENTIFIC_ROOT", unset = "")
  if (nzchar(production_root) || nzchar(source_root) || nzchar(scientific_root)) {
    check(nzchar(production_root) && nzchar(source_root) && nzchar(scientific_root),
      "production paths are supplied together")
    observed <- app_joint_nonlinear_fvb_preflight(production_root, source_root, root,
      scientific_root = normalizePath(scientific_root, mustWork = TRUE),
      require_prepared = FALSE)
    check(nrow(observed) == 1L &&
      observed$status == "NONLINEAR_FINAL_VB_PREFLIGHT_PASS" &&
      observed$selected_model_id == contract$selected_model_id &&
      !observed$prepared, "production frozen-input preflight")
  }

  cat(sprintf("JOINT_NONLINEAR_FINAL_VB_V1_TEST_PASS checks=%d production_runs=0\n",
    checks))
})
