#!/usr/bin/env Rscript

local({
  root <- if (dir.exists(file.path(getwd(), "application", "R"))) normalizePath(getwd()) else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  old <- getwd(); on.exit(setwd(old), add = TRUE); setwd(root)
  control_root <- root
  source("application/scripts/_joint_qdesn_regime_dense19_vb_al_v1_bootstrap.R",
    local = environment())
  checks <- 0L
  check <- function(value, label) {
    stopifnot(isTRUE(value)); checks <<- checks + 1L
  }
  reject <- function(expr, label) {
    error <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(error, "error")); checks <<- checks + 1L
  }

  contract <- app_joint_regime_d19_read_contract(root)
  check(contract$scientific_head == "aee8181eab15dcd7c87b8733a5af43550cebeb01" &&
    contract$score_head == "a5f8d76c96e88a449a689531c2e8213bcc0ebd78",
    "frozen source identities")
  check(length(contract$tau7) == 7L && length(contract$tau19) == 19L &&
    identical(contract$tau19[contract$shared_index], contract$tau7) &&
    length(setdiff(contract$tau19, contract$tau7)) == 12L,
    "nested grid identity")
  check(isTRUE(all.equal(contract$weights7,
      app_joint_regime_d19_weights(contract$tau7), tolerance = 1e-14)) &&
    isTRUE(all.equal(contract$weights19,
      app_joint_regime_d19_weights(contract$tau19), tolerance = 1e-14)) &&
    isTRUE(all.equal(sum(contract$weights7), sum(contract$weights19), tolerance = 1e-14)),
    "trapezoidal quadrature")
  check(contract$max_dense == contract$p * length(contract$tau19) &&
    contract$particles == contract$posterior_draws * contract$inner_paths,
    "dense dimension and particle cardinality")
  check(contract$one_shot && !contract$automatic_promotion &&
    contract$independent_forbidden && contract$mcmc_forbidden &&
    contract$article_forbidden && contract$overleaf_forbidden,
    "exploratory scope boundaries")

  component <- function(beta, variance, alpha, sigma) list(
    beta_mean = beta, beta_cov = diag(variance, length(beta)),
    alpha_mean = alpha, sigma_mean = sigma, rhs_state = list(anchor = list()),
    iterations_completed = 1L)
  source_fits <- list("0.05" = component(c(1, 2), 2, -1, .5),
    "0.10" = component(c(3, 4), 4, 0, 1))
  normal <- list(initializer = list(tau = c(.05, 1/15, .10),
    alpha_mean = c(-1, -.5, 0)))
  init <- app_joint_regime_d19_interpolate_init(1/15, source_fits,
    c(.05, .10), normal)
  check(isTRUE(all.equal(init$beta_mean, c(5/3, 8/3))) &&
    init$alpha_mean == -.5 && init$interpolation_lower_tau == .05 &&
    init$interpolation_upper_tau == .10 &&
    max(abs(init$beta_cov - t(init$beta_cov))) == 0,
    "bracket interpolation")

  z <- matrix(c(1, 2, 3, 4), 2, 2, byrow = TRUE)
  q <- app_joint_regime_d19_qhat_draw(c(1, 0, 0, 1), c(-1, 1), z, c(.25, .75))
  check(identical(dim(q), c(2L, 2L)) &&
    isTRUE(all.equal(q, cbind(c(0, 2), c(3, 5)))), "draw prediction layout")

  mock <- data.frame(stage = rep(c("fit", "forecast"), each = 6L),
    action_id = rep(rep(c("reference_k7", "dense_k19_shared7"), each = 3L), 2L),
    grid_levels = 7L, dgp_integrated_acrps = seq_len(12L),
    realized_acrps = seq_len(12L) + 1, oracle_quantile_mae = seq_len(12L) + 2,
    oracle_quantile_rmse = seq_len(12L) + 3, raw_crossing_rate = 0,
    stringsAsFactors = FALSE)
  intervals <- app_joint_regime_d19_interval_summary(mock)
  check(nrow(intervals) == 20L && all(intervals$posterior_draws == 3L) &&
    all(intervals$interval_interpretation ==
      "posterior_score_interval_not_sampling_confidence_interval"),
    "posterior interval labeling")

  run_body <- paste(deparse(app_joint_regime_d19_run), collapse = "\n")
  prepare_body <- paste(deparse(app_joint_regime_d19_prepare), collapse = "\n")
  oracle_body <- paste(deparse(app_joint_regime_d19_oracles), collapse = "\n")
  check(grepl("app_joint_regime_d19_verify_sources", run_body, fixed = TRUE) &&
    grepl("JOINT_REGIME_DENSE19_CONTROL_HEAD", run_body, fixed = TRUE) &&
    grepl("evaluation_rows_used_for_selection = 0L", run_body, fixed = TRUE),
    "worker source and protected-selection gates")
  check(grepl("app_joint_qdesn_fixture_from_registry_row", prepare_body, fixed = TRUE) &&
    grepl("max(abs(design19$Z - design7$Z))", prepare_body, fixed = TRUE),
    "only-grid-change design audit")
  check(grepl("app_joint_recursive_combine_oracle_shards", oracle_body, fixed = TRUE) &&
    !grepl("app_joint_recursive_dgp_shard", oracle_body, fixed = TRUE),
    "finalized oracle reuse without simulation")
  check(!grepl("app_joint_swcf_run_mcmc", run_body, fixed = TRUE) &&
    !grepl("app_joint_regime_final_run_mcmc", run_body, fixed = TRUE) &&
    !grepl("independent_ex", run_body, fixed = TRUE),
    "VB-only AL worker")

  launcher <- paste(readLines(
    "application/scripts/launch_joint_qdesn_regime_dense19_vb_al_v1.sh",
    warn = FALSE), collapse = "\n")
  check(grepl("taskset -c", launcher, fixed = TRUE) &&
    grepl("minimum_reserved_physical_cores", launcher, fixed = TRUE) &&
    grepl("OPENBLAS_NUM_THREADS=1", launcher, fixed = TRUE) &&
    grepl("Control branch is not synchronized", launcher, fixed = TRUE),
    "single-core synchronized capacity gate")

  temp_control <- tempfile("regime_dense19_contract_")
  dir.create(file.path(temp_control, "application", "config"), recursive = TRUE)
  bad <- contract$table
  bad$value[bad$name == "dense_quantile_grid"] <-
    sub("0.95$", "0.96", bad$value[bad$name == "dense_quantile_grid"])
  app_write_csv(bad, file.path(temp_control, "application", "config",
    "joint_qdesn_regime_dense19_vb_al_v1.csv"))
  reject(app_joint_regime_d19_read_contract(temp_control), "grid mutation is rejected")
  unlink(temp_control, recursive = TRUE, force = TRUE)

  scientific_root <- Sys.getenv("JOINT_REGIME_DENSE19_SCIENTIFIC_ROOT", unset = "")
  score_root <- Sys.getenv("JOINT_REGIME_DENSE19_SCORE_ROOT", unset = "")
  if (nzchar(scientific_root) || nzchar(score_root)) {
    check(nzchar(scientific_root) && nzchar(score_root),
      "production source paths are supplied together")
    verified <- app_joint_regime_d19_verify_sources(scientific_root, score_root, root)
    check(verified$scientific_git$head[[1L]] == contract$scientific_head &&
      verified$score_git$head[[1L]] == contract$score_head &&
      length(verified$artifact_sha256) == 17L,
      "production frozen-source preflight")
  }

  cat(sprintf("JOINT_REGIME_DENSE19_VB_AL_V1_TEST_PASS checks=%d production_runs=0\n",
    checks))
})
