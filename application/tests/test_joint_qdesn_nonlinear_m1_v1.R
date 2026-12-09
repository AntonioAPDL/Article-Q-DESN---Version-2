#!/usr/bin/env Rscript

local({
  root <- if (dir.exists(file.path(getwd(), "application", "R"))) normalizePath(getwd()) else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  old <- getwd(); on.exit(setwd(old), add = TRUE); setwd(root)
  source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
  source("application/R/joint_qdesn_nonlinear_r1b_v1.R")
  source("application/R/joint_qdesn_nonlinear_local_expansion_v1.R")
  source("application/R/joint_qdesn_nonlinear_r2_v1.R")
  if (file.exists("application/R/joint_qdesn_nonlinear_r3_v1.R")) {
    source("application/R/joint_qdesn_nonlinear_r3_v1.R")
  }
  if (file.exists("application/R/joint_qdesn_nonlinear_rhs_frontier_v1.R")) {
    source("application/R/joint_qdesn_nonlinear_rhs_frontier_v1.R")
  }
  source("application/R/joint_qdesn_nonlinear_m1_v1.R")
  checks <- 0L
  check <- function(value, label) {
    stopifnot(isTRUE(value)); checks <<- checks + 1L
  }
  reject <- function(expr, label) {
    error <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(error, "error")); checks <<- checks + 1L
  }

  raw_contract <- app_read_csv(
    "application/config/joint_qdesn_nonlinear_m1_v1_execution.csv")
  pending <- grepl("^PENDING_", raw_contract$value) |
    grepl("(^|;)PENDING_", raw_contract$value)
  if (any(pending)) {
    check(raw_contract$value[raw_contract$name == "required_scientific_head"] ==
      "1694af33d5da5179d3108a919927550a96be7a91" &&
      raw_contract$value[raw_contract$name == "required_scientific_branch"] ==
        "work/joint-qdesn-nonlinear-r1a-v1-20261207",
      "draft retains the frozen scientific source")
    check(all(c("required_control_parent_head", "required_f3_manifest_sha256",
      "required_f3_decision_sha256", "required_f3_selected_sha256",
      "required_f3_parent_winners_sha256", "required_m1_plan_sha256",
      "required_r2_oracle_manifest_sha256", "selected_candidate_ids") %in%
        raw_contract$name[pending]),
      "draft fails closed on every F3-dependent binding")
    cat(sprintf(
      "JOINT_NONLINEAR_M1_V1_DRAFT_TEST_PASS checks=%d production_runs=0\n",
      checks))
    return(invisible())
  }

  contract <- app_joint_nonlinear_m1_read_contract(root)
  check(identical(contract$scientific_head,
    "1694af33d5da5179d3108a919927550a96be7a91") &&
    grepl("^[a-f0-9]{40}$", contract$control_parent_head) &&
    identical(contract$control_branch,
      "work/joint-qdesn-nonlinear-m1-v1-20261208"),
    "frozen source identities")
  check(length(contract$selected_ids) == 3L &&
    all(startsWith(contract$selected_ids, "nonlinear_reservoir_friendly__")) &&
    !anyDuplicated(contract$selected_ids) &&
    contract$m1_workers == 216L && contract$m1_advance == 3L &&
    contract$t1_workers == 54L, "stage cardinalities")
  check(identical(contract$reservoir_seed_offsets, c(0L, 101L, 202L)) &&
    identical(contract$origins, 1:10) && identical(contract$tau, 0.5) &&
    identical(contract$t1_taus, c(0.05, 0.95)), "frozen grids and contexts")
  check(contract$normal_max_iter == 500L && contract$al_max_iter == 500L &&
    contract$normal_tolerance == 0.001 && contract$al_tolerance == 0.001 &&
    contract$posterior_components == 32L, "screening controls")
  check(contract$fit_safeguard_reference == "matched_scale_one_al" &&
    contract$t1_seed_offset == 60000L,
    "corrected parity reference and fresh-fixture offset")
  check(contract$primary_score == "dgp_expected_median_quantile_score" &&
    contract$secondary_score == "realized_median_quantile_score" &&
    contract$mixture_method == "exact_al_cdf_root", "score and operator labels")

  u <- c(0.01, 0.25, 0.5, 0.75, 0.99)
  q <- 1.25 + 0.7 * app_joint_qvp_qal(u, 0.5)
  recovered <- vapply(q, app_joint_nonlinear_m1_al_cdf, numeric(1L),
    location = 1.25, scale = 0.7, tau = 0.5)
  check(max(abs(recovered - u)) < 1e-12, "AL CDF inverts the frozen quantile law")
  check(abs(app_joint_nonlinear_m1_al_mixture_quantile(c(-1, 1), c(0.4, 0.4)) - 0) < 1e-9,
    "symmetric AL mixture has median zero")
  check(abs(app_joint_nonlinear_m1_al_mixture_quantile(2, 0.5, 0.9) -
    (2 + 0.5 * app_joint_qvp_qal(0.9, 0.5))) < 1e-12,
    "single AL component uses the exact quantile")
  reject(app_joint_nonlinear_m1_al_mixture_quantile(c(0, 1), c(1, -1)),
    "nonpositive mixture scale fails closed")

  fit <- list(beta_mean = c(0.2, -0.1), beta_cov = diag(c(0.04, 0.09)),
    alpha_mean = 1, sigma_shape = 30, sigma_rate = 15)
  draws_a <- app_joint_nonlinear_m1_posterior_components(fit, 32L, 101L)
  draws_b <- app_joint_nonlinear_m1_posterior_components(fit, 32L, 101L)
  check(identical(draws_a$beta, draws_b$beta) && identical(draws_a$sigma, draws_b$sigma) &&
    all(draws_a$sigma > 0), "posterior components are deterministic and supported")
  check(!draws_a$alpha_uncertainty_included,
    "point-intercept VB limitation is explicit")

  tiny_design <- list(Z = matrix(c(1, 2, 3, 4), nrow = 2), y = c(1, 2),
    train_local = 1:2)
  candidate <- data.frame(rhs_tau0 = 10, stringsAsFactors = FALSE)
  normal <- list(zeta2 = 64, slab_fixed = TRUE, alpha_mean = 0.25,
    alpha_prior_sd = 2, beta_mean = c(0, 0))
  h1 <- app_joint_nonlinear_m1_identity_hashes(candidate, tiny_design, normal, contract)
  normal$beta_mean <- c(100, -100)
  h2 <- app_joint_nonlinear_m1_identity_hashes(candidate, tiny_design, normal, contract)
  check(identical(h1$posterior_target_sha256, h2$posterior_target_sha256),
    "starting coefficient values do not change the posterior target")
  normal$alpha_mean <- 0.5
  h3 <- app_joint_nonlinear_m1_identity_hashes(candidate, tiny_design, normal, contract)
  check(!identical(h1$posterior_target_sha256, h3$posterior_target_sha256) &&
    identical(h1$effective_sampler_control_sha256,
      h3$effective_sampler_control_sha256),
    "target prior and effective sampler controls are accounted separately")

  context <- expand.grid(replicate_id = 1:3,
    reservoir_seed_offset = c(0L, 101L, 202L), stringsAsFactors = FALSE)
  make_profile <- function(parent, id, multiplier, score) cbind(context,
    data.frame(h2_prior_spec_id = parent, quantile_spec_id = id,
      al_tau0_multiplier = multiplier,
      dgp_expected_median_quantile_score = score, stringsAsFactors = FALSE))
  delta <- ifelse(context$reservoir_seed_offset %in% c(0L, 101L), -1e-8, 1e-8)
  synthetic <- app_bind_rows_fill(list(
    make_profile("a", "a_ref", 1, rep(1, 9L)),
    make_profile("a", "a_better", 2, 1 + delta),
    make_profile("b", "b_ref", 1, rep(0.9, 9L)),
    make_profile("b", "b_worse", 0.5, rep(0.91, 9L))))
  contrasts <- app_joint_nonlinear_m1_contrasts(synthetic)
  better <- contrasts[contrasts$quantile_spec_id == "a_better", , drop = FALSE]
  worse <- contrasts[contrasts$quantile_spec_id == "b_worse", , drop = FALSE]
  check(better$mean_delta[[1L]] < 0 && better$favorable_seeds[[1L]] == 2L &&
    better$favorable_contexts[[1L]] == 6L,
    "arbitrarily small repeated median-score gain is support-eligible")
  check(worse$mean_delta[[1L]] > 0 && worse$favorable_seeds[[1L]] == 0L,
    "unsupported AL scale does not qualify")
  reject(app_joint_nonlinear_m1_contrasts(synthetic[
    synthetic$quantile_spec_id != "b_ref", , drop = FALSE]),
    "missing matched scale-one reference fails closed")

  tmp <- tempfile("nonlinear_m1_"); dir.create(tmp)
  on.exit(unlink(tmp, recursive = TRUE, force = TRUE), add = TRUE)
  reusable <- file.path(tmp, "reusable"); dir.create(reusable)
  summary <- app_write_csv(data.frame(source_git_head = contract$scientific_head,
    worker_plan_sha256 = "plan-a", control_git_head = "control-a",
    control_module_sha256 = "module-a", posterior_target_sha256 = "target-a",
    effective_sampler_control_sha256 = "kernel-a", stringsAsFactors = FALSE),
    file.path(reusable, "summary.csv"))
  app_joint_shared_write_manifest(reusable, c(summary = summary))
  writeLines("completed", file.path(reusable, "DONE"))
  check(app_joint_nonlinear_m1_worker_reusable(reusable, contract$scientific_head,
    "plan-a", "control-a", "module-a") &&
    !app_joint_nonlinear_m1_worker_reusable(reusable, contract$scientific_head,
      "plan-a", "control-b", "module-a"),
    "worker reuse includes source control target and kernel identity")

  private_root <- file.path(tmp, "private_plan"); dir.create(private_root)
  private_plan <- app_write_csv(data.frame(m1_worker_id = 1:2),
    file.path(private_root, "rhsf_m1_worker_plan.csv"))
  writeLines(app_sha256_file(private_plan),
    file.path(private_root, "rhsf_m1_plan.sha256"))
  worker_one <- app_joint_aoa_worker_dir(private_root, "m1", 1L)
  dir.create(worker_one, recursive = TRUE)
  file.create(file.path(worker_one, "artifact_manifest.csv"),
    file.path(worker_one, "DONE"))
  private_health <- app_joint_nonlinear_m1_health(private_root)
  check(private_health$expected == 2L && private_health$completed == 1L &&
    private_health$remaining == 1L && private_health$status == "running",
    "private M1 plan drives health accounting")
  writeLines("not-the-plan-hash", file.path(private_root, "rhsf_m1_plan.sha256"))
  reject(app_joint_nonlinear_m1_health(private_root),
    "private M1 plan hash mismatch fails closed")

  operator_body <- paste(deparse(app_joint_nonlinear_m1_recursive_al_mixture),
    collapse = "\n")
  check(grepl("app_joint_qvp_qal", operator_body, fixed = TRUE) &&
    grepl("app_joint_nonlinear_m1_al_mixture_quantile", operator_body, fixed = TRUE) &&
    !grepl("app_joint_swq_recursive_quantile", operator_body, fixed = TRUE),
    "M1 uses recursive AL mixture rather than deterministic median feedback")
  score_body <- paste(deparse(app_joint_nonlinear_m1_score), collapse = "\n")
  check(grepl("app_joint_recursive_oracle_point_score", score_body, fixed = TRUE) &&
    grepl("dgp_expected_median_quantile_score", score_body, fixed = TRUE) &&
    !grepl("dgp_integrated_acrps =", score_body, fixed = TRUE),
    "M1 reports a single-level DGP-integrated median score")
  finalizer_body <- paste(deparse(app_joint_nonlinear_m1_finalize), collapse = "\n")
  check(grepl("M1_COMPLETE_T1_FROZEN_NOT_LAUNCHED", finalizer_body, fixed = TRUE) &&
    grepl("app_joint_nonlinear_m1_collect", finalizer_body, fixed = TRUE) &&
    grepl("app_joint_nonlinear_m1_health", finalizer_body, fixed = TRUE) &&
    !grepl("run_worker", finalizer_body, fixed = TRUE),
    "M1 finalizer uses private-plan accounting and cannot launch T1")
  preflight_body <- paste(deparse(app_joint_nonlinear_m1_preflight), collapse = "\n")
  check(grepl("app_joint_nonlinear_r3_verify_oracles", preflight_body, fixed = TRUE) &&
    !grepl("app_joint_aoa_r3_verify_oracles", preflight_body, fixed = TRUE),
    "M1 preflight verifies Nonlinear R3 oracles through the scenario-specific API")

  launcher <- paste(readLines("application/scripts/launch_joint_qdesn_nonlinear_m1_v1.sh",
    warn = FALSE), collapse = "\n")
  check(grepl("MODE must be sentinel or full", launcher, fixed = TRUE) &&
    grepl("m1_sentinel_receipt.csv", launcher, fixed = TRUE) &&
    grepl("taskset -c", launcher, fixed = TRUE) &&
    grepl("OPENBLAS_NUM_THREADS=1", launcher, fixed = TRUE) &&
    grepl("minimum_reserved_physical_cores", launcher, fixed = TRUE) &&
    grepl("The production sentinel receipt is stale or incompatible", launcher,
      fixed = TRUE),
    "sentinel and physical-capacity gates are wired")
  resolver_bodies <- paste(c(
    deparse(app_joint_nonlinear_m1_scenario_root),
    deparse(app_joint_nonlinear_m1_preflight),
    deparse(app_joint_nonlinear_m1_run_worker),
    deparse(app_joint_nonlinear_m1_finalize), launcher,
    readLines("application/scripts/status_joint_qdesn_nonlinear_m1_v1.R",
      warn = FALSE)), collapse = "\n")
  check(grepl("app_joint_nonlinear_m1_scenario_root", resolver_bodies,
      fixed = TRUE) && grepl("contract$scenario_id", resolver_bodies, fixed = TRUE) &&
    !grepl("app_joint_aoa_scenario_root", resolver_bodies, fixed = TRUE),
    "every runtime entry point resolves the frozen non-default scenario")

  production_root <- Sys.getenv("JOINT_NONLINEAR_M1_PRODUCTION_ROOT", unset = "")
  source_root <- Sys.getenv("JOINT_NONLINEAR_M1_SOURCE_ROOT", unset = "")
  scientific_root <- Sys.getenv("JOINT_NONLINEAR_M1_SCIENTIFIC_ROOT", unset = "")
  if (any(nzchar(c(production_root, source_root, scientific_root)))) {
    check(all(nzchar(c(production_root, source_root, scientific_root))),
      "production and source paths are supplied together")
    observed <- app_joint_nonlinear_m1_preflight(production_root, source_root, root,
      scientific_root = normalizePath(scientific_root, mustWork = TRUE))
    check(nrow(observed) == 1L &&
      observed$status == "NONLINEAR_M1_PREFLIGHT_PASS" &&
      observed$workers == 216L && observed$profiles == 24L &&
      observed$parent_profiles == 3L && observed$fixtures == 3L &&
      observed$reservoir_seeds == 3L && observed$origins == 10L &&
      observed$posterior_components == 32L && !observed$protected_rows_opened,
      "production frozen-input preflight")
  }

  cat(sprintf("JOINT_NONLINEAR_M1_V1_TEST_PASS checks=%d production_runs=0\n", checks))
})
