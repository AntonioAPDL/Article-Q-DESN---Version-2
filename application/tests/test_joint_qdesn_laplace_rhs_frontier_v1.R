#!/usr/bin/env Rscript

local({
  root <- if (dir.exists(file.path(getwd(), "application", "R"))) normalizePath(getwd()) else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  old <- getwd(); on.exit(setwd(old), add = TRUE); setwd(root)
  source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
  source("application/R/joint_qdesn_laplace_r1b_v1.R")
  source("application/R/joint_qdesn_laplace_local_expansion_v1.R")
  source("application/R/joint_qdesn_laplace_r2_v1.R")
  if (file.exists("application/R/joint_qdesn_laplace_r3_v1.R")) {
    source("application/R/joint_qdesn_laplace_r3_v1.R")
  }
  source("application/R/joint_qdesn_laplace_rhs_frontier_v1.R")
  checks <- 0L
  check <- function(value, label) { stopifnot(isTRUE(value)); checks <<- checks + 1L }
  reject <- function(expr, label) {
    error <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(error, "error")); checks <<- checks + 1L
  }

  raw_contract <- app_read_csv(
    "application/config/joint_qdesn_laplace_rhs_frontier_v1_execution.csv")
  pending <- grepl("^PENDING_", raw_contract$value)
  if (any(pending)) {
    check(raw_contract$value[raw_contract$name == "required_scientific_head"] ==
      "613b0c0bccbc60878a2f15863ca6e34ae240bb85" &&
      raw_contract$value[raw_contract$name == "required_scientific_branch"] ==
        "work/joint-qdesn-laplace-r1a-v1-20261209",
      "draft retains the frozen scientific source")
    check(all(c("required_control_parent_head", "required_r3_manifest_sha256",
      "required_r3_aggregate_sha256", "required_r3_plan_sha256",
      "required_oracle_manifest_sha256", "r3_fit_capable_candidates",
      "f1_worker_count") %in% raw_contract$name[pending]),
      "draft fails closed on every R3-dependent binding")
    cat(sprintf(
      "JOINT_LAPLACE_RHS_FRONTIER_V1_DRAFT_TEST_PASS checks=%d production_runs=0\n",
      checks))
    return(invisible())
  }

  contract <- app_joint_laplace_rhsf_read_contract(root)
  check(contract$scientific_head == "613b0c0bccbc60878a2f15863ca6e34ae240bb85" &&
    grepl("^[a-f0-9]{40}$", contract$control_parent_head) &&
    contract$control_branch == "work/joint-qdesn-laplace-rhs-frontier-v1-20261210",
    "frozen source and control identities")
  check(contract$candidate_count >= 1L && contract$fixture_count == 3L &&
    identical(contract$seed_offsets, c(0L, 101L, 202L)) &&
    contract$canonical_offset == 0L, "frontier and context contract")
  check(contract$f1_workers == contract$candidate_count * length(contract$tau0) *
      contract$fixture_count && contract$f1_advance == 12L &&
    contract$f2_workers == 72L && contract$f2_advance == 4L &&
    contract$f3_workers == 288L && contract$f3_advance == 3L &&
    contract$m1_workers == 216L, "stage cardinalities")
  check(length(contract$tau0) == 12L && length(contract$zeta2) == 8L &&
    length(contract$al_multipliers) == 8L && contract$rhs_max_iter == 500L &&
    contract$rhs_tolerance == 0.001, "prior and optimizer contract")
  check(identical(app_joint_laplace_rhsf_stage_spec("f1"),
      c(plan = "rhsf_f1_worker_plan.csv", id = "rhsf_f1_worker_id")) &&
    identical(app_joint_laplace_rhsf_stage_spec("f3"),
      c(plan = "rhsf_f3_worker_plan.csv", id = "rhsf_f3_worker_id")),
    "private stage namespace")
  reject(app_joint_laplace_rhsf_stage_spec("mcmc"), "unsupported stage fails closed")

  context <- expand.grid(replicate_id = 1:3,
    reservoir_seed_offset = c(0L, 101L, 202L), stringsAsFactors = FALSE)
  profile <- function(parent, id, slab, delta) cbind(context, data.frame(
    parent_f2_profile_id = parent, prior_spec_id = id,
    rhs_zeta2_profile = slab,
    origin_marginal_dgp_integrated_acrps = 1 + delta, stringsAsFactors = FALSE))
  synthetic <- app_bind_rows_fill(list(
    profile("parent_a", "a_learned", "learned", 0),
    profile("parent_a", "a_fixed", "4", rep(c(-1e-8, -1e-8, 1e-8), each = 3)),
    profile("parent_b", "b_learned", "learned", 0),
    profile("parent_b", "b_fixed", "16", rep(1e-8, 9))))
  contrasts <- app_joint_laplace_rhsf_f3_contrasts(synthetic)
  a <- contrasts[contrasts$prior_spec_id == "a_fixed", , drop = FALSE]
  b <- contrasts[contrasts$prior_spec_id == "b_fixed", , drop = FALSE]
  check(nrow(contrasts) == 4L && a$reference_spec_id == "a_learned" &&
    b$reference_spec_id == "b_learned", "slabs use matched learned references")
  check(a$mean_delta < 0 && a$favorable_contexts == 6L &&
    a$favorable_seeds == 2L, "arbitrarily small repeated improvement is supported")
  check(b$mean_delta > 0 && b$favorable_contexts == 0L && b$favorable_seeds == 0L,
    "unsupported slab remains review-only")
  reject(app_joint_laplace_rhsf_f3_contrasts(synthetic[
    synthetic$prior_spec_id != "b_learned", , drop = FALSE]),
    "missing learned reference fails closed")

  tmp <- tempfile("laplace_rhsf_"); dir.create(tmp)
  on.exit(unlink(tmp, recursive = TRUE, force = TRUE), add = TRUE)
  summary <- app_write_csv(data.frame(source_git_head = contract$scientific_head,
    worker_plan_sha256 = "plan-a", control_git_head = "control-a",
    control_module_sha256 = "module-a", control_git_branch = contract$control_branch,
    stringsAsFactors = FALSE), file.path(tmp, "summary.csv"))
  app_joint_shared_write_manifest(tmp, c(summary = summary))
  writeLines("completed", file.path(tmp, "DONE"))
  check(app_joint_laplace_rhsf_worker_reusable(tmp, contract$scientific_head, "plan-a",
      "control-a", "module-a", contract$control_branch) &&
    !app_joint_laplace_rhsf_worker_reusable(tmp, contract$scientific_head, "plan-a",
      "control-a", "module-a", "wrong-branch"),
    "reuse binds plan commit module and branch")

  launcher <- paste(readLines(
    "application/scripts/launch_joint_qdesn_laplace_rhs_frontier_v1.sh",
    warn = FALSE), collapse = "\n")
  check(grepl("taskset -c", launcher, fixed = TRUE) &&
    grepl("OPENBLAS_NUM_THREADS=1", launcher, fixed = TRUE) &&
    grepl("minimum_reserved_physical_cores", launcher, fixed = TRUE),
    "physical-core and capacity controls")
  check(grepl("STAGE must be f1, f2, or f3", launcher, fixed = TRUE) &&
    !grepl('run_joint_qdesn_laplace_rhs_frontier_v1.R".*m1', launcher),
    "launcher cannot execute M1")
  bodies <- paste(c(deparse(app_joint_laplace_rhsf_prepare_f1),
    deparse(app_joint_laplace_rhsf_preflight), deparse(app_joint_laplace_rhsf_run_worker),
    deparse(app_joint_laplace_rhsf_finalize_f1), deparse(app_joint_laplace_rhsf_finalize_f2),
    deparse(app_joint_laplace_rhsf_finalize_f3), launcher), collapse = "\n")
  check(grepl("protected_rows_opened = FALSE", bodies, fixed = TRUE) &&
    !grepl("arm_b", bodies, fixed = TRUE), "protected rows remain closed")

  production_root <- Sys.getenv("JOINT_LAPLACE_RHSF_PRODUCTION_ROOT", unset = "")
  source_root <- Sys.getenv("JOINT_LAPLACE_RHSF_SOURCE_ROOT", unset = "")
  scientific_root <- Sys.getenv("JOINT_LAPLACE_RHSF_SCIENTIFIC_ROOT", unset = "")
  production_runs <- 0L
  if (any(nzchar(c(production_root, source_root, scientific_root)))) {
    check(all(nzchar(c(production_root, source_root, scientific_root))),
      "production paths are supplied together")
    observed <- app_joint_laplace_rhsf_preflight(production_root, source_root, root, "f1",
      normalizePath(scientific_root, mustWork = TRUE))
    check(nrow(observed) == 1L &&
      observed$status == "LAPLACE_RHS_FRONTIER_F1_PREFLIGHT_PASS" &&
      observed$workers == contract$f1_workers && !observed$protected_rows_opened,
      "production frozen-input preflight")
    production_runs <- 1L
  }
  cat(sprintf("JOINT_LAPLACE_RHS_FRONTIER_V1_TEST_PASS checks=%d production_runs=%d\n",
    checks, production_runs))
})
