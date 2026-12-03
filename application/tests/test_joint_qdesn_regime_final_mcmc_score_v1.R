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
  source("application/scripts/_joint_qdesn_regime_final_mcmc_score_v1_bootstrap.R",
    local = environment())
  checks <- 0L
  check <- function(value, label) {
    stopifnot(isTRUE(value)); checks <<- checks + 1L
  }
  reject <- function(expr, label) {
    error <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(error, "error")); checks <<- checks + 1L
  }

  contract <- app_joint_regime_final_read_contract(root)
  check(contract$version == "joint_qdesn_regime_final_mcmc_score_v1" &&
    contract$scenario_id == "regime_shift" &&
    contract$scientific_head == "aee8181eab15dcd7c87b8733a5af43550cebeb01" &&
    contract$diagnostic_head == "3d8977b4977872be3482fd6705f3734f45447dd3",
    "frozen source identities")
  check(identical(contract$tau, c(.05, .10, .25, .50, .75, .90, .95)) &&
    identical(contract$weights, c(.025, .100, .200, .250, .200, .100, .025)) &&
    abs(sum(contract$weights) - .9) < 1e-12,
    "finite-grid score contract")
  check(contract$fit_rows == 1300L && contract$evaluation_rows == 990L &&
    contract$chains == 3L && contract$reused_workers == 8L &&
    contract$remaining_workers == 4L, "sample and MCMC boundaries")
  check(contract$posterior_draws == 126L && contract$inner_paths == 16L &&
    contract$posterior_particles == 2016L && contract$oracle_shards == 8L &&
    contract$oracle_paths == 4096L, "score and oracle budgets")
  check(contract$exal_method == "M0_v_collapsed_support_logit" &&
    contract$al_sigma_support == "(0,Inf)" && !contract$scalar_hard,
    "exact M0 and corrected AL support")
  check(!contract$article_promotion && contract$baseline_required &&
    contract$dense_grid_forbidden, "promotion and scope boundaries")
  check(identical(contract$model_ids, c("independent_qdesn_rhs",
    "joint_qdesn_rhs", "independent_exqdesn_rhs", "joint_exqdesn_rhs")),
    "four selected model cells")

  body_prepare <- paste(deparse(app_joint_regime_final_prepare), collapse = "\n")
  body_mcmc <- paste(deparse(app_joint_regime_final_run_mcmc), collapse = "\n")
  body_mcmc_final <- paste(deparse(app_joint_regime_final_finalize_mcmc),
    collapse = "\n")
  body_score <- paste(deparse(app_joint_regime_final_run_score), collapse = "\n")
  body_score_final <- paste(deparse(app_joint_regime_final_finalize_score),
    collapse = "\n")
  check(grepl("setequal(remaining$worker_id", body_prepare, fixed = TRUE) &&
    grepl("c(2L, 3L, 5L, 6L)", body_prepare, fixed = TRUE) &&
    grepl('all(remaining$likelihood_family == "AL")', body_prepare, fixed = TRUE),
    "minimal four-chain rerun scope")
  check(grepl("protected_rows_loaded = 0L", body_mcmc, fixed = TRUE) &&
    grepl("protected_scores_computed = FALSE", body_mcmc, fixed = TRUE) &&
    grepl('sigma_update_id = "direct_inverse_gamma_unbounded_v1"',
      body_mcmc, fixed = TRUE), "fit-only corrected AL execution")
  check(grepl("contract$exal_method", body_mcmc_final, fixed = TRUE) &&
    grepl('"direct_inverse_gamma_unbounded_v1"', body_mcmc_final, fixed = TRUE) &&
    grepl("complete_posterior_target_sha256", body_mcmc_final, fixed = TRUE),
    "target and kernel compatibility gates")
  check(grepl("app_joint_qmix_particle_forecast", body_score, fixed = TRUE) &&
    grepl("app_joint_qmix_posterior_score_draws", body_score, fixed = TRUE) &&
    grepl("app_joint_regime_final_fit_draw_metrics", body_score, fixed = TRUE),
    "posterior predictive mixture and score path")
  check(grepl("BASELINE_NORMALIZATION_PENDING", body_score_final, fixed = TRUE) &&
    grepl("scenario_promotion_authorized = FALSE", body_score_final, fixed = TRUE) &&
    grepl("article_promotion_authorized = FALSE", body_score_final, fixed = TRUE),
    "fail-closed final decision")

  design <- list(Z = matrix(0, 4L, 2L), train_local = 1:4,
    true_q = matrix(0, 4L, 7L))
  fit <- app_joint_regime_final_fit_draw_metrics(design,
    matrix(0, 3L, 14L), matrix(0, 3L, 7L), contract$tau)
  check(nrow(fit) == 3L && all(fit$fit_mae == 0) && all(fit$fit_rmse == 0) &&
    all(fit$fit_contract_crossing_pairs == 0L), "posterior fit metrics")

  temp_runtime <- tempfile("regime_final_plan_")
  dir.create(temp_runtime)
  plan <- data.frame(worker_id = 1:2, role = c("a", "b"))
  app_joint_regime_final_freeze_plan(temp_runtime, "test_plan", plan)
  check(file.exists(app_joint_regime_final_verify_plan(temp_runtime, "test_plan")),
    "plan receipt verifies")
  app_write_csv(plan[2:1, ], file.path(temp_runtime, "test_plan.csv"))
  reject(app_joint_regime_final_verify_plan(temp_runtime, "test_plan"),
    "modified plan fails closed")
  unlink(temp_runtime, recursive = TRUE, force = TRUE)

  temp_runtime <- tempfile("regime_final_health_")
  dir.create(temp_runtime)
  health <- app_joint_regime_final_status(temp_runtime, root)
  check(nrow(health) == 3L && sum(health$expected) == 28L &&
    sum(health$completed) == 0L && sum(health$remaining) == 28L,
    "empty runtime health accounting")
  dir.create(file.path(temp_runtime, "mcmc_workers", "worker_0001"),
    recursive = TRUE)
  file.create(file.path(temp_runtime, "mcmc_workers", "worker_0001", "DONE"))
  file.create(file.path(temp_runtime, "mcmc_workers", "worker_0001",
    "artifact_manifest.csv"))
  health <- app_joint_regime_final_status(temp_runtime, root)
  check(health$completed[health$stage == "mcmc"] == 1L &&
    health$remaining[health$stage == "mcmc"] == 11L,
    "completed worker health accounting")
  unlink(temp_runtime, recursive = TRUE, force = TRUE)

  temp_control <- tempfile("regime_final_contract_")
  dir.create(file.path(temp_control, "application", "config"), recursive = TRUE)
  bad <- contract$table
  bad$value[bad$name == "posterior_draws"] <- "125"
  app_write_csv(bad, file.path(temp_control, "application", "config",
    "joint_qdesn_regime_final_mcmc_score_v1.csv"))
  reject(app_joint_regime_final_read_contract(temp_control),
    "contract mutation fails closed")
  unlink(temp_control, recursive = TRUE, force = TRUE)

  launcher <- paste(readLines(
    "application/scripts/launch_joint_qdesn_regime_final_mcmc_score_v1.sh",
    warn = FALSE), collapse = "\n")
  check(grepl("taskset -c", launcher, fixed = TRUE) &&
    grepl("minimum_reserved_physical_cores", launcher, fixed = TRUE) &&
    grepl("OPENBLAS_NUM_THREADS=1", launcher, fixed = TRUE) &&
    grepl("run_mcmc_oracle_workers", launcher, fixed = TRUE) &&
    grepl("baseline normalization", launcher, ignore.case = TRUE),
    "capacity-gated staged launcher")
  check(system2("bash", c("-n",
    "application/scripts/launch_joint_qdesn_regime_final_mcmc_score_v1.sh")) == 0L,
    "launcher shell syntax")

  scientific_root <- Sys.getenv("JOINT_REGIME_FINAL_SCIENTIFIC_ROOT", unset = "")
  diagnostic_root <- Sys.getenv("JOINT_REGIME_FINAL_DIAGNOSTIC_ROOT", unset = "")
  if (nzchar(scientific_root) && nzchar(diagnostic_root)) {
    source <- app_joint_regime_final_verify_sources(scientific_root,
      diagnostic_root, root)
    d2 <- app_read_csv(source$paths$d2_summary)
    plan <- app_read_csv(source$paths$mcmc_plan)
    remaining <- plan[!plan$worker_id %in% d2$source_worker_id, , drop = FALSE]
    check(nrow(d2) == 8L && setequal(d2$source_worker_id,
      c(1L, 4L, 7L, 8L, 9L, 10L, 11L, 12L)) &&
      setequal(remaining$worker_id, c(2L, 3L, 5L, 6L)) &&
      all(remaining$likelihood_family == "AL"),
      "production source and minimal rerun partition")
  }

  cat(sprintf(paste0("JOINT_REGIME_FINAL_MCMC_SCORE_V1_TEST_PASS checks=%d ",
    "production_runs=0\n"), checks))
})
