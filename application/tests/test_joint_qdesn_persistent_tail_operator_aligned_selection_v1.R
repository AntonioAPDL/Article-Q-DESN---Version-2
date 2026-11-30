#!/usr/bin/env Rscript

local({
  root <- if (exists("app_repo_root", mode = "function")) app_repo_root() else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  old <- getwd(); on.exit(setwd(old), add = TRUE); setwd(root)
  source("application/scripts/_joint_qdesn_persistent_tail_operator_aligned_selection_v1_bootstrap.R")
  checks <- 0L
  check <- function(value, label) {
    stopifnot(isTRUE(value)); checks <<- checks + 1L
  }
  reject <- function(expr, label) {
    error <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(error, "error")); checks <<- checks + 1L
  }

  contract <- app_joint_ptoa_read_contract()
  check(contract$selection_inner_paths == 2048L, "selection particle count")
  check(contract$oracle_paths_per_shard == 4096L &&
    contract$oracle_max_shards == 16L &&
    contract$oracle_split_tolerance == 0.003 &&
    contract$oracle_analytic_tolerance == 0.01,
    "selection oracle precision policy")
  check(contract$posterior_draws == 126L && contract$inner_paths == 16L &&
    contract$posterior_particles == 2016L, "final posterior particle factorization")
  check(contract$exal_method == "M0_v_collapsed_support_logit" &&
    contract$al_sigma_support == "(0,Inf)", "sampler identities")
  check(!contract$scalar_mixing_is_hard_gate &&
    contract$article_fixture_selection_forbidden && contract$dense_grid_forbidden &&
    !contract$automatic_article_promotion, "scientific boundaries")
  check(identical(names(app_joint_ptoa_stage_spec("final_score")), c("plan", "id")),
    "final stage registered")
  reject(app_joint_ptoa_stage_spec("article"), "article is not a worker stage")

  inventory <- c(v6 = contract$v6_inventory_sha256,
    v7 = contract$v7_inventory_sha256, v8 = contract$v8_inventory_sha256)
  check(all(vapply(names(inventory), function(source) {
    path <- file.path(app_joint_ptoa_default_root(), "sources", source,
      "transfer_inventory.csv")
    file.exists(path) && app_sha256_file(path) == inventory[[source]]
  }, logical(1L))), "source inventory pins")

  packet <- list(
    prior_profile = data.frame(tau = contract$tau,
      rhs_tau0 = rep(1e-6, 7L), rhs_zeta2 = rep(.1, 7L)),
    joint_prior_by_family = data.frame(likelihood_family = c("AL", "exAL"),
      arm_id = c("a", "b"), anchor_tau0 = c(1e-7, 1e-6),
      innovation_tau0 = c(1e-8, 1e-9), anchor_zeta2 = c(.1, .1),
      innovation_zeta2 = c(.01, .1), stringsAsFactors = FALSE))
  design <- list(tau = contract$tau,
    posterior_data_design_fingerprint = strrep("a", 64L))
  row <- data.frame(scenario_id = contract$scenario_id, candidate_id = "candidate",
    model_id = "joint_qdesn_rhs", likelihood_family = "AL", fit_structure = "joint",
    inference_method_id = "AL_MCMC", n_iter = 2000L, burn = 500L, thin = 2L,
    tau_seed_stride = 1009L, chain_seed = 1L, chain_start_seed = 2L,
    stringsAsFactors = FALSE)
  target_a <- app_joint_ptoa_target_contract(row, packet, design)$hash
  moved_start <- row; moved_start$chain_start_seed <- 999999L
  target_b <- app_joint_ptoa_target_contract(moved_start, packet, design)$hash
  check(identical(target_a, target_b), "starting values do not alter target")
  changed <- packet; changed$joint_prior_by_family$innovation_tau0[[1L]] <- 1e-3
  check(target_a != app_joint_ptoa_target_contract(row, changed, design)$hash,
    "prior changes alter target")
  exal <- row; exal$model_id <- "joint_exqdesn_rhs"; exal$likelihood_family <- "exAL"
  exal$inference_method_id <- contract$exal_method
  check(target_a != app_joint_ptoa_target_contract(exal, packet, design)$hash,
    "likelihood identity is target-complete")
  sampler_a <- app_joint_ptoa_sampler_contract(row)$hash
  sampler_b <- app_joint_ptoa_sampler_contract(moved_start)$hash
  check(identical(sampler_a, sampler_b), "starting values do not alter sampler contract")
  longer <- row; longer$n_iter <- 3000L
  check(sampler_a != app_joint_ptoa_sampler_contract(longer)$hash,
    "effective sampler controls are accounted")

  beta <- matrix(seq_len(60), nrow = 10L, ncol = 6L)
  alpha <- matrix(seq_len(30), nrow = 10L, ncol = 3L)
  coupled_a <- app_joint_recursive_couple_independent(beta, alpha, 2L, 42L)
  coupled_b <- app_joint_recursive_couple_independent(beta, alpha, 2L, 42L)
  check(identical(coupled_a, coupled_b), "product-posterior coupling is reproducible")
  check(!identical(coupled_a$beta, beta) && !identical(coupled_a$alpha, alpha),
    "independent levels are actually re-paired")

  mcmc_body <- paste(deparse(body(app_joint_ptoa_mcmc_fit)), collapse = "\n")
  score_body <- paste(deparse(body(app_joint_ptoa_run_final_score)), collapse = "\n")
  selection_body <- paste(deparse(body(app_joint_ptoa_run_score)), collapse = "\n")
  check(grepl("sigma_bounds = c(0, Inf)", mcmc_body, fixed = TRUE),
    "AL target has positive unbounded scale")
  check(grepl("contract$exal_method", mcmc_body, fixed = TRUE),
    "every exAL path dispatches the frozen exact-M0 method")
  check(grepl("app_joint_qmix_particle_forecast", score_body, fixed = TRUE) &&
    grepl("app_joint_recursive_couple_independent", paste(deparse(
      body(app_joint_ptoa_mcmc_draws)), collapse = "\n"), fixed = TRUE),
    "final score uses deployable operator and product coupling")
  check(!grepl("sources/v7", selection_body, fixed = TRUE),
    "protected fixture is excluded from selection workers")
  check(grepl("selector_fixture <- context$selector_fixture", selection_body,
      fixed = TRUE) && grepl("fixture = forecast_fixture", selection_body,
      fixed = TRUE),
    "architecture scoring separates fit and forecast fixture roles")
  check(grepl("final_refit_authorized", paste(deparse(
    body(app_joint_ptoa_prepare_final)), collapse = "\n"), fixed = TRUE),
    "protected refit fails closed on selection authorization")

  launcher <- readLines(
    "application/scripts/launch_joint_qdesn_persistent_tail_operator_aligned_selection_v1_stage.sh",
    warn = FALSE)
  check(any(grepl("flock -n", launcher, fixed = TRUE)) &&
    any(grepl("CPU_LOCK_DIR", launcher, fixed = TRUE)) &&
    !any(grepl("i %", launcher, fixed = TRUE)),
    "launcher dynamically claims an available physical CPU")

  runtime <- app_joint_ptoa_default_root()
  context_plan <- file.path(runtime, "architecture_context_plan.csv")
  architecture_plan <- file.path(runtime, "architecture_score_plan.csv")
  if (file.exists(context_plan) && file.exists(architecture_plan)) {
    contexts <- app_read_csv(context_plan)
    candidates <- app_read_csv(architecture_plan)
    source <- app_joint_ptoa_source_root(runtime, "v6")
    base <- app_joint_sw_read_contract(file.path(source, "frozen_contract.csv"))
    frozen <- app_joint_ptoa_read_contract(file.path(runtime, "frozen_contract.csv"))
    geometry <- lapply(seq_len(nrow(contexts)), function(index) {
      row <- contexts[index, , drop = FALSE]
      fixture <- readRDS(file.path(source, "fixtures", row$fixture_basename[[1L]]))
      candidate <- candidates[candidates$replicate_id == row$replicate_id[[1L]] &
        candidates$candidate_id == frozen$current_architecture, , drop = FALSE][1L, , drop = FALSE]
      design <- app_joint_pure_build_design(fixture, candidate, base, selector = TRUE)
      map <- app_joint_pht8_internal_forecast_map(design)
      oracle_fixture <- app_joint_ptoa_internal_oracle_fixture(fixture,
        row$dgp_seed[[1L]])
      c(rows = nrow(map), max_map = max(map$full_time_index),
        oracle_rows = length(oracle_fixture$y),
        selector_end = max(fixture$detailed_split$full_time_index))
    })
    geometry <- do.call(rbind, geometry)
    check(nrow(geometry) == 5L && all(geometry[, "rows"] == 300L) &&
      all(geometry[, "max_map"] <= geometry[, "oracle_rows"]) &&
      all(geometry[, "max_map"] <= geometry[, "selector_end"]),
      "all architecture oracles use the frozen internal window")
  }

  sentinel <- file.path(app_joint_ptoa_default_root(), "prior_score_workers",
    "worker_00001", "summary.csv")
  if (file.exists(sentinel)) {
    x <- app_read_csv(sentinel)
    check(nrow(x) == 1L && is.finite(x$origin_marginal_dgp_integrated_acrps) &&
      app_as_bool_vec(x$particle_stability_pass) && x$contract_crossing_pairs == 0L,
      "real predictive-mixture sentinel")
  }
  prior_aggregate <- file.path(app_joint_ptoa_default_root(),
    "prior_operator_aggregate.csv")
  if (file.exists(prior_aggregate)) {
    aggregate <- app_read_csv(prior_aggregate)
    check(all(c("fit_eligible", "favorable_vs_current") %in% names(aggregate)) &&
      all(is.finite(aggregate$favorable_vs_current)),
      "prior aggregate retains selection-gate evidence")
  }
  cat(sprintf("JOINT_PTOA_SELECTION_FINAL_TEST_PASS checks=%d production_runs=0\n", checks))
})
