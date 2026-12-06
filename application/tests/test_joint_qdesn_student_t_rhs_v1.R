#!/usr/bin/env Rscript

local({
  root <- if (dir.exists(file.path(getwd(), "application", "R"))) normalizePath(getwd()) else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  old <- getwd(); on.exit(setwd(old), add = TRUE); setwd(root)
  source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
  source("application/R/joint_qdesn_student_t_r1b_v1.R")
  source("application/R/joint_qdesn_student_t_local_expansion_v1.R")
  source("application/R/joint_qdesn_student_t_r2_v1.R")
  source("application/R/joint_qdesn_student_t_r3_v1.R")
  source("application/R/joint_qdesn_student_t_rhs_v1.R")
  checks <- 0L
  check <- function(value, label) {
    stopifnot(isTRUE(value)); checks <<- checks + 1L
  }
  reject <- function(expr, label) {
    error <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(error, "error")); checks <<- checks + 1L
  }

  contract <- app_joint_student_t_rhs_read_contract(root)
  check(identical(contract$scientific_head,
    "31460efca76482ca596112e6d12a0e20d21b158f") &&
    identical(contract$control_parent_head,
      "5d9bfa921a3246ac174d209eaa07e8ccc44b7a97") &&
    identical(contract$control_branch,
      "work/joint-qdesn-student-t-rhs-v1-20261205"),
    "frozen source identities")
  check(contract$selected_id == "student_t_location_scale__aoa_local1_v1_0601" &&
    contract$authority_id == "student_t_location_scale__aoa_v1_0001" &&
    contract$incumbent_id == "student_t_location_scale__aoa_local1_v1_0437",
    "frozen architecture roles")
  check(contract$h1_workers == 108L && contract$h2_workers == 288L &&
    contract$m1_workers == 216L && contract$h1_advance == 4L &&
    contract$h2_advance == 3L, "stage cardinalities")
  check(identical(contract$reservoir_seed_offsets, c(0L, 101L, 202L)) &&
    identical(contract$origins, 1:10) && length(contract$tau0) == 12L &&
    identical(contract$tau0[c(1L, 2L)], c(1e-20, 1e-15)) &&
    length(contract$zeta2) == 8L && length(contract$al_multipliers) == 8L,
    "frozen grids and contexts")
  check(contract$rhs_max_iter == 500L && contract$rhs_min_iter == 50L &&
    contract$rhs_tolerance == 0.001 && contract$score_tolerance == 0 &&
    contract$minimum_favorable_seeds == 2L &&
    contract$minimum_favorable_contexts == 5L,
    "VB and supported-improvement policy")
  check(contract$maximum_workers == 15L && contract$minimum_reserved_cores == 3L &&
    contract$pinned_r_version == "4.6.0", "capacity policy")

  context <- expand.grid(replicate_id = paste0("rep", 1:3),
    reservoir_seed_offset = c(0L, 101L, 202L), stringsAsFactors = FALSE)
  make_profile <- function(parent, id, slab, score) {
    cbind(context, data.frame(h1_prior_spec_id = parent, prior_spec_id = id,
      rhs_zeta2_profile = slab,
      origin_marginal_dgp_integrated_acrps = score, stringsAsFactors = FALSE))
  }
  delta <- ifelse(context$reservoir_seed_offset %in% c(0L, 101L), -1e-8, 1e-8)
  synthetic <- app_bind_rows_fill(list(
    make_profile("parent_a", "a_learned", "learned", rep(1, 9L)),
    make_profile("parent_a", "a_fixed", "4", 1 + delta),
    make_profile("parent_b", "b_learned", "learned", rep(0.9, 9L)),
    make_profile("parent_b", "b_fixed", "16", rep(0.91, 9L))))
  contrasts <- app_joint_student_t_rhs_h2_contrasts(synthetic)
  a <- contrasts[contrasts$prior_spec_id == "a_fixed", , drop = FALSE]
  b <- contrasts[contrasts$prior_spec_id == "b_fixed", , drop = FALSE]
  check(nrow(contrasts) == 4L && a$reference_spec_id[[1L]] == "a_learned" &&
    b$reference_spec_id[[1L]] == "b_learned",
    "fixed slabs use same-tau learned references")
  check(a$mean_delta[[1L]] < 0 && a$favorable_seeds[[1L]] == 2L &&
    a$favorable_contexts[[1L]] == 6L,
    "arbitrarily small repeated mean gain is support-eligible")
  check(b$mean_delta[[1L]] > 0 && b$favorable_seeds[[1L]] == 0L,
    "unsupported fixed slab does not qualify")
  reject(app_joint_student_t_rhs_h2_contrasts(synthetic[
    synthetic$prior_spec_id != "b_learned", , drop = FALSE]),
    "missing matched learned reference fails closed")

  tmp <- tempfile("student_t_rhs_"); dir.create(tmp)
  on.exit(unlink(tmp, recursive = TRUE, force = TRUE), add = TRUE)
  reusable <- file.path(tmp, "reusable"); dir.create(reusable)
  summary <- app_write_csv(data.frame(source_git_head = contract$scientific_head,
    worker_plan_sha256 = "plan-a", control_git_head = "control-a",
    control_module_sha256 = "module-a",
    control_git_branch = contract$control_branch, stringsAsFactors = FALSE),
    file.path(reusable, "summary.csv"))
  app_joint_shared_write_manifest(reusable, c(summary = summary))
  writeLines("completed", file.path(reusable, "DONE"))
  check(app_joint_student_t_rhs_worker_reusable(reusable, contract$scientific_head,
    "plan-a", "control-a", "module-a", contract$control_branch) &&
    !app_joint_student_t_rhs_worker_reusable(reusable, contract$scientific_head,
      "plan-a", "control-b", "module-a", contract$control_branch) &&
    !app_joint_student_t_rhs_worker_reusable(reusable, contract$scientific_head,
      "plan-a", "control-a", "module-a", "wrong-branch"),
    "worker reuse includes control identity")

  score_body <- paste(deparse(app_joint_student_t_rhs_score), collapse = "\n")
  check(grepl("app_joint_aoa_recursive_gaussian_mixture", score_body, fixed = TRUE) &&
    !grepl("app_joint_sw_recursive_gaussian", score_body, fixed = TRUE) &&
    grepl("app_joint_recursive_oracle_point_score", score_body, fixed = TRUE),
    "RHS uses operator-aligned mixture and DGP-integrated score")
  finalize_body <- paste(deparse(app_joint_student_t_rhs_finalize_h2), collapse = "\n")
  check(grepl("H2_COMPLETE_M1_FROZEN_NOT_LAUNCHED", finalize_body, fixed = TRUE) &&
    !grepl("run_worker", finalize_body, fixed = TRUE),
    "H2 freezes but cannot launch M1")

  launcher <- paste(readLines("application/scripts/launch_joint_qdesn_student_t_rhs_v1.sh",
    warn = FALSE), collapse = "\n")
  check(grepl("taskset -c", launcher, fixed = TRUE) &&
    grepl("OPENBLAS_NUM_THREADS=1", launcher, fixed = TRUE) &&
    grepl("minimum_reserved_physical_cores", launcher, fixed = TRUE) &&
    grepl("app_joint_student_t_rhs_worker_reusable", launcher, fixed = TRUE),
    "physical scheduler capacity gate and restart safety")
  check(grepl("STAGE must be h1 or h2", launcher, fixed = TRUE) &&
    !grepl('run_joint_qdesn_student_t_rhs_v1.R".*m1', launcher),
    "launcher cannot execute M1")
  resolver_bodies <- paste(c(
    deparse(app_joint_student_t_rhs_prepare_h1),
    deparse(app_joint_student_t_rhs_preflight),
    deparse(app_joint_student_t_rhs_run_worker),
    deparse(app_joint_student_t_rhs_finalize_h1),
    deparse(app_joint_student_t_rhs_finalize_h2), launcher), collapse = "\n")
  check(grepl("app_joint_aoa_scenario_root(root, contract$scenario_id)",
      resolver_bodies, fixed = TRUE) &&
    grepl("app_joint_aoa_scenario_root(args[[1]], contract$scenario_id)",
      resolver_bodies, fixed = TRUE),
    "every runtime entry point resolves the frozen non-default scenario")
  status_wrapper <- paste(readLines(
    "application/scripts/status_joint_qdesn_student_t_rhs_v1.R",
    warn = FALSE), collapse = "\n")
  check(grepl("app_joint_aoa_scenario_root(args[[1L]], contract$scenario_id)",
      status_wrapper, fixed = TRUE),
    "status wrapper resolves the frozen non-default scenario")

  production_root <- Sys.getenv("JOINT_STUDENT_T_RHS_PRODUCTION_ROOT", unset = "")
  scientific_root <- Sys.getenv("JOINT_STUDENT_T_RHS_SCIENTIFIC_ROOT", unset = "")
  if (nzchar(production_root) || nzchar(scientific_root)) {
    check(nzchar(production_root) && nzchar(scientific_root),
      "production paths are supplied together")
    observed <- app_joint_student_t_rhs_preflight(production_root, root, "h1",
      scientific_root = normalizePath(scientific_root, mustWork = TRUE))
    check(nrow(observed) == 1L && observed$status == "STUDENT_T_RHS_H1_PREFLIGHT_PASS" &&
      observed$workers == 108L && observed$profiles == 12L &&
      observed$fixtures == 3L && observed$reservoir_seeds == 3L &&
      observed$origins == 10L && !observed$protected_rows_opened,
      "production frozen-input preflight")
  }

  cat(sprintf("JOINT_STUDENT_T_RHS_V1_TEST_PASS checks=%d production_runs=0\n", checks))
})
