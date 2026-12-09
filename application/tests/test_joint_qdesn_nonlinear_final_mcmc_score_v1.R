#!/usr/bin/env Rscript

local({
  root <- if (dir.exists(file.path(getwd(), "application", "R"))) {
    normalizePath(getwd())
  } else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  old <- getwd(); on.exit(setwd(old), add = TRUE); setwd(root)
  control_root <- root
  raw_contract <- utils::read.csv(
    "application/config/joint_qdesn_nonlinear_final_mcmc_score_v1.csv",
    stringsAsFactors = FALSE, check.names = FALSE)
  pending <- grepl("^PENDING_", raw_contract$value)
  if (any(pending)) {
    value <- function(name) raw_contract$value[raw_contract$name == name][[1L]]
    stopifnot(value("required_scientific_head") ==
        "1694af33d5da5179d3108a919927550a96be7a91",
      value("required_scientific_branch") ==
        "work/joint-qdesn-nonlinear-r1a-v1-20261207",
      value("required_final_vb_branch") ==
        "work/joint-qdesn-nonlinear-final-vb-v1-20261208",
      value("required_final_vb_head") == "PENDING_FINAL_VB_CLOSEOUT_HEAD",
      value("exal_method") == "M0_v_collapsed_support_logit",
      value("al_sigma_support") == "(0,Inf)",
      value("automatic_scenario_promotion") == "false",
      value("automatic_article_promotion") == "false")
    module <- paste(readLines(
      "application/R/joint_qdesn_nonlinear_final_mcmc_score_v1.R",
      warn = FALSE), collapse = "\n")
    stopifnot(grepl("selected_learned_slab_anchor_innovation_v1", module,
        fixed = TRUE),
      grepl("inverse_gamma_full_conditional_every_sweep", module, fixed = TRUE),
      any(grepl("M0_v_collapsed_support_logit", raw_contract$value, fixed = TRUE)),
      !dir.exists(file.path(root, "application", "cache",
        "joint_qdesn_nonlinear_final_mcmc_score_v1_20261208")))
    cat(paste0("JOINT_NONLINEAR_FINAL_MCMC_SCORE_V1_DRAFT_TEST_PASS ",
      "checks=2 production_runs=0\n"))
    quit(save = "no", status = 0L)
  }
  source("application/scripts/_joint_qdesn_nonlinear_final_mcmc_score_v1_bootstrap.R",
    local = environment())
  checks <- 0L
  check <- function(value, label) {
    stopifnot(isTRUE(value)); checks <<- checks + 1L
  }
  reject <- function(expr, label) {
    error <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(error, "error")); checks <<- checks + 1L
  }

  contract <- app_joint_nonlinear_final_read_contract(root)
  check(contract$version == "joint_qdesn_nonlinear_final_mcmc_score_v1" &&
    contract$scenario_id == "nonlinear_reservoir_friendly" &&
    contract$scientific_head == "1694af33d5da5179d3108a919927550a96be7a91" &&
    grepl("^[0-9a-f]{40}$", contract$final_vb_head),
    "frozen source identities")
  check(identical(contract$tau, c(.05, .10, .25, .50, .75, .90, .95)) &&
    identical(contract$weights, c(.025, .100, .200, .250, .200, .100, .025)) &&
    abs(sum(contract$weights) - .9) < 1e-12,
    "finite-grid score contract")
  check(contract$fit_rows == 1300L && contract$evaluation_rows == 990L &&
    contract$chains == 3L && contract$reused_workers == 0L &&
    contract$remaining_workers == 12L, "sample and fresh-chain boundaries")
  check(contract$posterior_draws == 126L && contract$inner_paths == 16L &&
    contract$posterior_particles == 2016L && contract$oracle_shards == 8L &&
    contract$oracle_paths == 4096L, "score and oracle budgets")
  check(is.finite(contract$tau0) && contract$tau0 > 0 &&
    is.finite(contract$zeta2) && contract$zeta2 > 0 &&
    contract$a_zeta == 2 && contract$b_zeta == 4 &&
    contract$prior_translation == (if (contract$slab_fixed)
      "selected_fixed_slab_anchor_innovation_v1" else
      "selected_learned_slab_anchor_innovation_v1"),
    "selected learned or fixed slab prior")
  check(contract$exal_method == "M0_v_collapsed_support_logit" &&
    contract$al_sigma_support == "(0,Inf)" && !contract$scalar_hard,
    "exact M0 and corrected AL support")
  check(!contract$selection_reopened && !contract$scenario_promotion &&
    !contract$article_promotion && contract$dense_grid_forbidden,
    "selection and promotion boundaries")
  check(identical(contract$model_ids, c("independent_qdesn_rhs",
    "joint_qdesn_rhs", "independent_exqdesn_rhs", "joint_exqdesn_rhs")),
    "four selected model cells")

  design_target <- list(tau = contract$tau,
    posterior_data_design_fingerprint = paste(rep("a", 64L), collapse = ""))
  packet_target <- list(normal = list(initializer = list(
    alpha_mean = stats::qnorm(contract$tau), alpha_prior_sd = 2.5)))
  row_target <- data.frame(likelihood_family = "AL", fit_structure = "joint",
    stringsAsFactors = FALSE)
  target_a <- app_joint_nonlinear_final_target(row_target, design_target,
    packet_target, contract)
  target_b <- app_joint_nonlinear_final_target(row_target, design_target,
    packet_target, contract)
  update_id <- if (contract$slab_fixed) "fixed_no_update" else
    "inverse_gamma_full_conditional_every_sweep"
  check(identical(target_a$hash, target_b$hash) &&
    target_a$fields$value[target_a$fields$field == "zeta2"] ==
      app_joint_posterior_format_numeric(contract$zeta2) &&
    all(c("anchor_zeta2", "innovation_zeta2", "rhs_slab_update") %in%
      target_a$fields$field) &&
    target_a$fields$value[target_a$fields$field == "rhs_slab_update"] == update_id &&
    identical(all(c("rhs_a_zeta", "rhs_b_zeta") %in% target_a$fields$field),
      !contract$slab_fixed),
    "selected slab is fully included in the target identity")
  changed_prior <- contract
  changed_prior$tau0 <- contract$tau0 / 10
  target_c <- app_joint_nonlinear_final_target(row_target, design_target,
    packet_target, changed_prior)
  check(!identical(target_a$hash, target_c$hash),
    "target identity changes with a prior hyperparameter")
  changed_slab <- contract
  changed_slab$zeta2 <- contract$zeta2 * 2
  target_d <- app_joint_nonlinear_final_target(row_target, design_target,
    packet_target, changed_slab)
  check(!identical(target_a$hash, target_d$hash),
    "target identity changes with the slab initialization or fixed variance")
  check(identical(app_joint_posterior_assert_identical(list(target_a, target_b)),
    target_a$hash), "compatible target identities combine")
  reject(app_joint_posterior_assert_identical(list(target_a, target_c)),
    "incompatible target identities fail closed")

  init <- list(beta_mean = rep(0, 14L), alpha_mean = stats::qnorm(contract$tau),
    sigma_mean = rep(1, 7L), gamma_mean = rep(0, 7L))
  row_init <- data.frame(start_policy = "deterministic_overdispersed_vb_start",
    chain_start_seed = 101L, stringsAsFactors = FALSE)
  init_a <- app_joint_nonlinear_final_initialization_contract(init, row_init,
    contract)
  init_changed <- init
  init_changed$beta_mean[[1L]] <- init_changed$beta_mean[[1L]] + 1
  init_b <- app_joint_nonlinear_final_initialization_contract(init_changed, row_init,
    contract)
  check(!identical(init_a$hash, init_b$hash) &&
    "rhs_zeta2_initial" %in% init_a$fields$field,
    "numerical starts are recorded separately from the target")

  block <- app_joint_qvp_initialize_rhs_state(K = 1L, p = 3L,
    tau0 = contract$tau0, zeta2 = contract$zeta2,
    slab_fixed = contract$slab_fixed)[[1L]]
  theta <- c(-.2, .3, .7)
  set.seed(2026120801L)
  observed <- app_joint_qvp_update_rhs_block(block, theta)
  set.seed(2026120801L)
  expected <- block
  expected$lambda2 <- app_joint_qvp_rinvgamma(3L, 1,
    1 / expected$nu + theta^2 / (2 * expected$tau2))
  expected$nu <- app_joint_qvp_rinvgamma(3L, 1, 1 + 1 / expected$lambda2)
  expected$tau2 <- app_joint_qvp_rinvgamma(1L,
    app_joint_qvp_rhs_tau2_shape(3L),
    1 / expected$xi + .5 * sum(theta^2 / expected$lambda2))
  expected$xi <- app_joint_qvp_rinvgamma(1L, 1,
    1 / expected$tau0^2 + 1 / expected$tau2)
  if (!contract$slab_fixed) {
    expected$zeta2 <- app_joint_qvp_rinvgamma(1L,
      expected$a_zeta + length(theta) / 2,
      expected$b_zeta + .5 * sum(theta^2))
  }
  check(isTRUE(all.equal(observed, expected, tolerance = 0)) &&
    (if (contract$slab_fixed) identical(observed$zeta2, block$zeta2) else
      !identical(observed$zeta2, block$zeta2)),
    "selected slab update follows its exact RHS full conditional")

  body_prepare <- paste(deparse(app_joint_nonlinear_final_prepare,
    width.cutoff = 500L), collapse = "\n")
  body_mcmc <- paste(deparse(app_joint_nonlinear_final_run_mcmc,
    width.cutoff = 500L), collapse = "\n")
  body_mcmc_final <- paste(deparse(
    app_joint_nonlinear_final_finalize_mcmc, width.cutoff = 500L),
    collapse = "\n")
  body_score <- paste(deparse(app_joint_nonlinear_final_run_score,
    width.cutoff = 500L), collapse = "\n")
  body_score_final <- paste(deparse(
    app_joint_nonlinear_final_finalize_score, width.cutoff = 500L),
    collapse = "\n")
  check(grepl("nrow(full_plan)", body_prepare, fixed = TRUE) &&
    grepl("nrow(full_plan) == 12L", body_prepare, fixed = TRUE) &&
    grepl("table(full_plan$model_id) == contract$chains", body_prepare,
      fixed = TRUE) &&
    grepl("reused_mcmc_workers = 0L", body_prepare, fixed = TRUE) &&
    grepl("fit_only_design", body_prepare, fixed = TRUE),
    "twelve-chain no-reuse preparation")
  check(grepl("protected_rows_loaded = 0L", body_mcmc, fixed = TRUE) &&
    grepl("protected_scores_computed = FALSE", body_mcmc, fixed = TRUE) &&
    grepl("contract$exal_method", body_mcmc, fixed = TRUE),
    "fit-only exact-M0 execution")
  check(grepl("complete_posterior_target_sha256", body_mcmc_final, fixed = TRUE) &&
    grepl("effective_sampler_control_sha256", body_mcmc_final, fixed = TRUE) &&
    grepl("direct_inverse_gamma_unbounded_v1", body_mcmc_final, fixed = TRUE),
    "target and kernel compatibility gates")
  check(grepl("app_joint_qmix_particle_forecast", body_score, fixed = TRUE) &&
    grepl("app_joint_qmix_posterior_score_draws", body_score, fixed = TRUE) &&
    grepl("app_joint_nonlinear_final_fit_draw_metrics", body_score,
      fixed = TRUE), "posterior predictive mixture and score path")
  check(grepl("NONLINEAR_FINAL_SCORE_COMPLETE_NOT_INTEGRATED",
      body_score_final, fixed = TRUE) &&
    grepl("scenario_promotion_authorized = FALSE", body_score_final,
      fixed = TRUE) &&
    grepl("article_promotion_authorized = FALSE", body_score_final,
      fixed = TRUE), "fail-closed final decision")

  metric_design <- list(Z = matrix(0, 4L, 2L), train_local = 1:4,
    true_q = matrix(0, 4L, 7L))
  fit <- app_joint_nonlinear_final_fit_draw_metrics(metric_design,
    matrix(0, 3L, 14L), matrix(0, 3L, 7L), contract$tau)
  check(nrow(fit) == 3L && all(fit$fit_mae == 0) && all(fit$fit_rmse == 0) &&
    all(fit$fit_contract_crossing_pairs == 0L), "posterior fit metrics")

  temp_runtime <- tempfile("nonlinear_final_plan_")
  dir.create(temp_runtime)
  plan <- data.frame(worker_id = 1:2, role = c("a", "b"))
  app_joint_nonlinear_final_freeze_plan(temp_runtime, "test_plan", plan)
  check(file.exists(app_joint_nonlinear_final_verify_plan(temp_runtime,
    "test_plan")), "plan receipt verifies")
  app_write_csv(plan[2:1, ], file.path(temp_runtime, "test_plan.csv"))
  reject(app_joint_nonlinear_final_verify_plan(temp_runtime, "test_plan"),
    "modified plan fails closed")
  unlink(temp_runtime, recursive = TRUE, force = TRUE)

  temp_runtime <- tempfile("nonlinear_final_health_")
  dir.create(temp_runtime)
  health <- app_joint_nonlinear_final_status(temp_runtime, root)
  check(nrow(health) == 3L && sum(health$expected) == 28L &&
    sum(health$completed) == 0L && sum(health$remaining) == 28L,
    "empty runtime health accounting")
  dir.create(file.path(temp_runtime, "mcmc_workers", "worker_0001"),
    recursive = TRUE)
  file.create(file.path(temp_runtime, "mcmc_workers", "worker_0001", "DONE"))
  file.create(file.path(temp_runtime, "mcmc_workers", "worker_0001",
    "artifact_manifest.csv"))
  health <- app_joint_nonlinear_final_status(temp_runtime, root)
  check(health$completed[health$stage == "mcmc"] == 1L &&
    health$remaining[health$stage == "mcmc"] == 11L,
    "completed worker health accounting")
  unlink(temp_runtime, recursive = TRUE, force = TRUE)

  temp_control <- tempfile("nonlinear_final_contract_")
  dir.create(file.path(temp_control, "application", "config"), recursive = TRUE)
  bad <- contract$table
  bad$value[bad$name == "posterior_draws"] <- "125"
  app_write_csv(bad, file.path(temp_control, "application", "config",
    "joint_qdesn_nonlinear_final_mcmc_score_v1.csv"))
  reject(app_joint_nonlinear_final_read_contract(temp_control),
    "contract mutation fails closed")
  unlink(temp_control, recursive = TRUE, force = TRUE)

  driver <- paste(readLines(
    "application/scripts/run_joint_qdesn_nonlinear_final_mcmc_score_v1.R",
    warn = FALSE), collapse = "\n")
  launcher <- paste(readLines(
    "application/scripts/launch_joint_qdesn_nonlinear_final_mcmc_score_v1.sh",
    warn = FALSE), collapse = "\n")
  check(!grepl("atlas", driver, ignore.case = TRUE) &&
    !grepl("DIAGNOSTIC_ROOT", launcher, fixed = TRUE) &&
    grepl("FINAL_VB_ROOT", launcher, fixed = TRUE),
    "orchestration excludes stale diagnostic and atlas surfaces")
  check(grepl("taskset -c", launcher, fixed = TRUE) &&
    grepl("MIN_RESERVED", launcher, fixed = TRUE) &&
    grepl("OPENBLAS_NUM_THREADS=1", launcher, fixed = TRUE) &&
    grepl("run_workers mcmc mcmc 12", launcher, fixed = TRUE),
    "capacity-gated staged launcher")
  check(system2("bash", c("-n",
    "application/scripts/launch_joint_qdesn_nonlinear_final_mcmc_score_v1.sh")) == 0L,
    "launcher shell syntax")

  scientific_root <- Sys.getenv("JOINT_NONLINEAR_FINAL_SCIENTIFIC_ROOT",
    unset = "")
  final_vb_root <- Sys.getenv("JOINT_NONLINEAR_FINAL_VB_ROOT", unset = "")
  if (nzchar(scientific_root) && nzchar(final_vb_root)) {
    source_state <- app_joint_nonlinear_final_verify_sources(scientific_root,
      final_vb_root, root)
    production_plan <- app_read_csv(source_state$paths$mcmc_plan)
    expected_slab_mode <- if (contract$slab_fixed) "fixed" else "learned"
    check(nrow(production_plan) == 12L &&
      all(table(production_plan$model_id) == 3L) &&
      all(production_plan$rhs_tau0 == contract$tau0) &&
      all(abs(production_plan$rhs_zeta2_initial - contract$zeta2) < 1e-12) &&
      all(production_plan$rhs_slab_mode == expected_slab_mode) &&
      all(production_plan$sigma_support == "(0,Inf)"),
      "production source and fresh-chain plan")
    temp_runtime <- tempfile("nonlinear_final_prepare_")
    readiness <- app_joint_nonlinear_final_prepare(scientific_root,
      final_vb_root, temp_runtime, root)
    prepared <- app_read_csv(file.path(temp_runtime, "full_mcmc_plan.csv"))
    check(readiness$remaining_mcmc_workers[[1L]] == 12L &&
      nrow(prepared) == 12L &&
      file.exists(file.path(temp_runtime, "fit_only_design.rds")) &&
      nrow(app_read_csv(file.path(temp_runtime, "mcmc_reuse_registry.csv"))) == 0L,
      "production preparation is source-complete and reuse-free")
    unlink(temp_runtime, recursive = TRUE, force = TRUE)
  }

  cat(sprintf(paste0("JOINT_NONLINEAR_FINAL_MCMC_SCORE_V1_TEST_PASS checks=%d ",
    "production_runs=0\n"), checks))
})
