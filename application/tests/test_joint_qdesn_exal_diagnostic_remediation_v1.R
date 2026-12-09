#!/usr/bin/env Rscript

local({
  root <- if (dir.exists(file.path(getwd(), "application", "R"))) {
    normalizePath(getwd())
  } else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  old <- getwd(); on.exit(setwd(old), add = TRUE); setwd(root)
  source("application/scripts/_joint_qdesn_exal_diagnostic_remediation_v1_bootstrap.R",
    local = environment())
  checks <- 0L
  check <- function(value, label) {
    stopifnot(isTRUE(value)); checks <<- checks + 1L
  }
  reject <- function(expr, label) {
    error <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(error, "error")); checks <<- checks + 1L
  }

  contract <- app_joint_exal_diag_read_contract(
    "application/config/joint_qdesn_exal_functional_audit_v1.csv")
  registry <- app_joint_exal_diag_read_registry(
    "application/config/joint_qdesn_completed_packet_registry_v1.csv")
  verified <- app_joint_exal_diag_verify_registry(registry, contract)
  check(nrow(verified$registry) == 5L && nrow(verified$verification) == 18L &&
    all(verified$verification$verified), "frozen packet registry verifies")
  changed <- registry
  changed$selected_for_scientific_use[changed$packet_id ==
    "persistent_review_20state"] <- TRUE
  changed$selected_for_scientific_use[changed$packet_id ==
    "persistent_final_operator_aligned"] <- FALSE
  reject(app_joint_exal_diag_verify_registry(changed, contract),
    "superseded evidence cannot become scientific input")

  make_fit <- function(tau, exal = FALSE) {
    K <- length(tau)
    trace <- data.frame(iter = 1:3, max_beta_change = c(.3, .02, .001),
      max_sigma_change = c(.2, .01, .001), monitor = c(-10, -9, -8),
      stringsAsFactors = FALSE)
    if (exal) trace$max_gamma_change <- c(.4, .03, .001)
    fit <- list(beta_mean = rep(0, 2L * K), beta_cov = diag(2L * K),
      alpha_mean = stats::qnorm(tau), sigma_mean = rep(1, K), tau = tau,
      converged = TRUE, iterations_completed = 3L, trace = trace,
      sigma_trace = matrix(rep(c(1.2, 1.1, 1), K), nrow = 3L),
      monitor_terms = data.frame(iter = 1:3, total = c(-10, -9, -8)))
    if (exal) {
      fit$gamma_mean <- rep(0, K)
      fit$gamma_trace <- matrix(rep(c(.3, .1, 0), K), nrow = 3L)
      fit$quadrature_trace <- data.frame(iter = 1:3, relative_change = c(.1, .01, .001))
      fit$scale_shape_trace <- data.frame(iter = 1:3, shape = c(2, 2.1, 2.2))
      fit$monitor_label <- "structured_cavi_coordinate_monitor_not_full_elbo"
      fit$objective_accounting_status <- "partial_missing_local_and_point_alpha_entropy"
      fit$inference_method_id <- "VB1_structured_v"
    } else {
      fit$monitor_label <- "al_vb_coordinate_monitor"
      fit$objective_diagnostics <- data.frame(
        objective_label = "al_vb_rhs_accounted_partial_elbo",
        status = "pass", stringsAsFactors = FALSE)
      fit$inference_method_id <- "AL_VB"
    }
    fit
  }
  tau <- c(.25, .75)
  full <- list(
    independent_qdesn_rhs = list(fits = lapply(tau, function(x) make_fit(x))),
    independent_exqdesn_rhs = list(fits = lapply(tau,
      function(x) make_fit(x, TRUE))),
    joint_qdesn_rhs = make_fit(tau),
    joint_exqdesn_rhs = make_fit(tau, TRUE)
  )
  tables <- app_joint_shared_quantile_diagnostic_tables(full, tau)
  check(nrow(tables$component_summary) == 6L &&
    all(c("iteration_trace", "gamma_sigma_trace", "quadrature_trace",
      "scale_shape_trace", "monitor_terms", "objective_diagnostics") %in%
      names(tables)), "all VB diagnostic sidecars are materialized")
  exal_summary <- tables$component_summary[
    tables$component_summary$likelihood_family == "exAL", , drop = FALSE]
  check(all(exal_summary$monitor_semantics ==
    "partial_coordinate_monitor_not_full_elbo") &&
    all(grepl("not_full_elbo", exal_summary$monitor_label, fixed = TRUE)),
    "exAL coordinate monitor is never represented as a full ELBO")
  compact <- app_joint_shared_quantile_compact_fit(full$joint_exqdesn_rhs)
  check(is.null(compact$trace) && is.null(compact$gamma_trace),
    "scientific packet remains compact")
  tmp <- tempfile("joint_exal_vb_sidecars_"); dir.create(tmp)
  paths <- app_joint_shared_quantile_write_diagnostic_sidecars(full, tau, tmp)
  check(length(paths) == 7L && all(file.exists(paths)) &&
    nrow(utils::read.csv(paths[["diagnostic_gamma_sigma_trace"]])) > 0L,
    "diagnostics survive compaction as separately manifested sidecars")

  final_modules <- c(
    "application/R/joint_qdesn_persistent_tail_operator_aligned_final.R",
    "application/R/joint_qdesn_regime_final_vb_v1.R",
    "application/R/joint_qdesn_asymmetric_tail_final_vb_v1.R",
    "application/R/joint_qdesn_student_t_final_vb_v1.R",
    "application/R/joint_qdesn_gaussian_mixture_final_vb_v1.R")
  wired <- vapply(final_modules, function(path) {
    grepl("app_joint_shared_quantile_write_diagnostic_sidecars",
      paste(readLines(path, warn = FALSE), collapse = "\n"), fixed = TRUE)
  }, logical(1L))
  check(all(wired), "all five completed final-VB workers write sidecars")
  future_final_modules <- list.files("application/R",
    pattern = "joint_qdesn_.*final_vb.*[.]R$", full.names = TRUE)
  compacting <- future_final_modules[vapply(future_final_modules, function(path) {
    grepl("app_joint_shared_quantile_compact_fit",
      paste(readLines(path, warn = FALSE), collapse = "\n"), fixed = TRUE)
  }, logical(1L))]
  check(length(compacting) >= 4L && all(vapply(compacting, function(path) {
    grepl("app_joint_shared_quantile_write_diagnostic_sidecars",
      paste(readLines(path, warn = FALSE), collapse = "\n"), fixed = TRUE)
  }, logical(1L))),
  "future final-VB modules cannot compact these fits without sidecars")

  summary_row <- data.frame(score_rank_rhat = 1.01,
    quantile_functional_max_rhat = 1.02,
    canonical_contract_crossing_pairs = 0)
  loo <- data.frame(score_relative_shift = .005, fit_relative_shift = .01,
    path_scaled_rmse = .01)
  split <- data.frame(score_relative_shift = .01, fit_relative_shift = .01,
    forecast_relative_shift = .01, path_scaled_rmse = .01)
  scalar <- data.frame(rank_rhat = 1.20, folded_rhat = 1.05,
    bulk_ess = 20, tail_ess = 40)
  scalar_only <- app_joint_exal_diag_cell_gate(summary_row, loo, split, scalar,
    contract)
  check(scalar_only$status == "review" && !scalar_only$functional_failure &&
    !scalar_only$functional_review && scalar_only$scalar_review &&
    scalar_only$any_review && !scalar_only$continuation_authorized,
    "poor scalar mixing alone never authorizes a rerun")
  loo$score_relative_shift <- .08
  propagated <- app_joint_exal_diag_cell_gate(summary_row, loo, split, scalar,
    contract)
  check(propagated$status == "fail" && propagated$continuation_authorized,
    "material score propagation authorizes targeted continuation")

  cat(sprintf("joint exAL diagnostic remediation tests passed: %d checks\n", checks))
})
