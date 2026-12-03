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
  source("application/scripts/_joint_qdesn_regime_baseline_normalization_v1_bootstrap.R",
    local = environment())
  checks <- 0L
  check <- function(value, label) {
    stopifnot(isTRUE(value)); checks <<- checks + 1L
  }
  reject <- function(expr, label) {
    error <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(error, "error")); checks <<- checks + 1L
  }

  contract <- app_joint_regime_baseline_read_contract(root)
  check(contract$version == "joint_qdesn_regime_baseline_normalization_v1" &&
    contract$scenario_id == "regime_shift" && contract$score_only &&
    !contract$refit_allowed && !contract$selection_reopened &&
    !contract$article_promotion && contract$dense_grid_forbidden,
    "score-only scope")
  check(identical(contract$tau, c(.05, .10, .25, .50, .75, .90, .95)) &&
    identical(contract$weights, c(.025, .100, .200, .250, .200, .100, .025)) &&
    abs(sum(contract$weights) - .9) < 1e-12,
    "finite-grid score contract")
  check(contract$posterior_draws == 126L && contract$inner_paths == 16L &&
    contract$posterior_particles == 2016L && contract$fit_rows == 1300L &&
    contract$evaluation_rows == 990L, "frozen score and sample dimensions")
  check(identical(contract$worker_ids, 157:168) && contract$chains == 3L &&
    contract$score_cells == 8L && identical(contract$model_ids,
      c("independent_qdesn_rhs", "joint_qdesn_rhs",
        "independent_exqdesn_rhs", "joint_exqdesn_rhs")),
    "historical worker and model scope")
  check(contract$al_sigma_support == "(0,Inf)" &&
    contract$al_scale_update == "direct_inverse_gamma_unbounded_v1" &&
    contract$exal_method == "M0_v_collapsed_support_logit" &&
    contract$exal_scale_update == "exact_M0_v_collapsed_scale_shape",
    "corrected AL and exact-M0 exAL kernels")

  module <- paste(readLines(
    "application/R/joint_qdesn_regime_baseline_normalization_v1.R",
    warn = FALSE), collapse = "\n")
  launcher <- paste(readLines(
    "application/scripts/launch_joint_qdesn_regime_baseline_normalization_v1.sh",
    warn = FALSE), collapse = "\n")
  prohibited <- c("app_joint_regime_diag_d2_fit(",
    "app_joint_regime_final_run_mcmc(", "app_joint_recursive_dgp_shard(")
  check(!any(vapply(prohibited, grepl, logical(1L), x = module, fixed = TRUE)) &&
    !grepl('"$DRIVER" mcmc', launcher, fixed = TRUE) &&
    !grepl('"$DRIVER" oracle', launcher, fixed = TRUE),
    "no refit or oracle-generation path")
  check(grepl("app_joint_regime_final_run_score", module, fixed = TRUE) &&
    grepl("app_joint_regime_baseline_verify_sources", module, fixed = TRUE) &&
    grepl("final_evaluation_used_for_selection = FALSE", module, fixed = TRUE),
    "scoring reuse and selection boundary")
  check(system2("bash", c("-n",
    "application/scripts/launch_joint_qdesn_regime_baseline_normalization_v1.sh")) == 0L,
    "launcher shell syntax")

  temp_control <- tempfile("regime_baseline_contract_")
  dir.create(file.path(temp_control, "application", "config"), recursive = TRUE)
  bad <- contract$table
  bad$value[bad$name == "posterior_particles"] <- "2015"
  app_write_csv(bad, file.path(temp_control, "application", "config",
    "joint_qdesn_regime_baseline_normalization_v1.csv"))
  reject(app_joint_regime_baseline_read_contract(temp_control),
    "contract mutation fails closed")
  unlink(temp_control, recursive = TRUE, force = TRUE)

  temp_runtime <- tempfile("regime_baseline_contrast_")
  dir.create(temp_runtime)
  baseline <- selected <- data.frame(worker_id = 1L, scenario_id = "regime_shift",
    model_id = "independent_qdesn_rhs", fit_structure = "independent",
    likelihood_family = "AL", inference_method = "vb",
    posterior_score_mean = 2, posterior_score_lower = 1.5,
    posterior_score_upper = 2.5, stringsAsFactors = FALSE)
  selected$posterior_score_mean <- 1
  selected$posterior_score_lower <- .5
  selected$posterior_score_upper <- 1.5
  bdir <- file.path(temp_runtime, "score_workers", "worker_0001")
  cdir <- file.path(temp_runtime, "selected_score_workers", "worker_0001")
  dir.create(bdir, recursive = TRUE); dir.create(cdir, recursive = TRUE)
  metric <- "origin_marginal_dgp_integrated_acrps"
  bdraw <- data.frame(value = seq(1, 2, length.out = contract$posterior_draws))
  names(bdraw) <- metric
  cdraw <- bdraw; cdraw[[metric]] <- cdraw[[metric]] - .25
  app_joint_article_write_gzip_csv(bdraw,
    file.path(bdir, "posterior_score_draws.csv.gz"))
  app_joint_article_write_gzip_csv(cdraw,
    file.path(cdir, "posterior_score_draws.csv.gz"))
  contrast <- app_joint_regime_baseline_contrasts(temp_runtime, baseline,
    selected, contract)
  check(nrow(contrast) == 1L &&
    abs(contrast$arm_c_minus_b_mean + .25) < 1e-12 &&
    contrast$arm_c_lower_mean_score &&
    !contrast$formal_predictive_equivalence_established &&
    contrast$contrast_coupling == contract$contrast_coupling,
    "descriptive common-random-number contrast")
  unlink(temp_runtime, recursive = TRUE, force = TRUE)

  source_roots <- c(
    historical = Sys.getenv("JOINT_REGIME_BASELINE_HISTORICAL_ROOT", unset = ""),
    corrected = Sys.getenv("JOINT_REGIME_BASELINE_CORRECTED_ROOT", unset = ""),
    campaign = Sys.getenv("JOINT_REGIME_BASELINE_CAMPAIGN_ROOT", unset = ""),
    selected = Sys.getenv("JOINT_REGIME_BASELINE_SELECTED_ROOT", unset = ""))
  if (all(nzchar(source_roots))) {
    verified <- app_joint_regime_baseline_verify_sources(source_roots[[1L]],
      source_roots[[2L]], source_roots[[3L]], source_roots[[4L]], root)
    check(all(verified$hash_audit$verified) &&
      all(verified$compatibility$verified) &&
      nrow(verified$mcmc$receipts) == 12L &&
      nrow(verified$selected_summary) == 8L,
      "production source compatibility")
  }

  cat(sprintf(paste0("JOINT_REGIME_BASELINE_NORMALIZATION_V1_TEST_PASS checks=%d ",
    "production_runs=0\n"), checks))
})
