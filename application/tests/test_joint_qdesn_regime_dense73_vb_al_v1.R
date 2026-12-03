#!/usr/bin/env Rscript

local({
  root <- if (dir.exists(file.path(getwd(), "application", "R"))) normalizePath(getwd()) else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  old <- getwd(); on.exit(setwd(old), add = TRUE); setwd(root)
  control_root <- root
  source("application/scripts/_joint_qdesn_regime_dense73_vb_al_v1_bootstrap.R",
    local = environment())
  checks <- 0L
  check <- function(value, label) {
    stopifnot(isTRUE(value)); checks <<- checks + 1L
  }
  reject <- function(expr, label) {
    error <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(error, "error")); checks <<- checks + 1L
  }

  contract <- app_joint_regime_d73_read_contract(root)
  check(contract$dense19_head == "c4f29de43e2337692df7529e0bde15c383e30c3d" &&
    contract$score_head == "a5f8d76c96e88a449a689531c2e8213bcc0ebd78",
    "frozen source identities")
  tau37 <- c(unlist(lapply(seq_len(length(contract$tau19) - 1L), function(i) {
    seq(contract$tau19[[i]], contract$tau19[[i + 1L]], length.out = 3L)[1:2]
  }), use.names = FALSE), contract$tau19[[length(contract$tau19)]])
  check(length(contract$tau7) == 7L && length(contract$tau19) == 19L &&
    length(contract$tau73) == 73L &&
    identical(contract$tau73[contract$index19in73], contract$tau19) &&
    identical(contract$tau73[contract$index7in73], contract$tau7) &&
    all(tau37 %in% contract$tau73) &&
    length(setdiff(contract$tau73, contract$tau19)) == 54L,
    "nested K7 K19 K73 identity")
  check(isTRUE(all.equal(contract$weights7,
      app_joint_regime_d73_weights(contract$tau7), tolerance = 1e-14)) &&
    isTRUE(all.equal(contract$weights19,
      app_joint_regime_d73_weights(contract$tau19), tolerance = 1e-14)) &&
    isTRUE(all.equal(contract$weights73,
      app_joint_regime_d73_weights(contract$tau73), tolerance = 1e-14)) &&
    max(abs(c(sum(contract$weights7), sum(contract$weights19),
      sum(contract$weights73)) - .9)) < 1e-14,
    "trapezoidal quadrature")
  check(contract$max_dense == contract$p * length(contract$tau73) &&
    contract$particles == contract$posterior_draws * contract$inner_paths,
    "dense dimension and particle cardinality")
  check(contract$one_shot && !contract$automatic_promotion &&
    contract$independent_forbidden && contract$mcmc_forbidden &&
    contract$article_forbidden && contract$overleaf_forbidden,
    "exploratory scope boundaries")
  check(contract$prior_discretization ==
    "index_difference_same_frozen_rhs_hyperparameters" &&
    !app_joint_regime_d73_prior_audit(contract)$continuous_grid_prior_equivalence_claimed,
    "finite prior interpretation")

  component <- function(beta, variance, alpha, sigma) list(
    beta_mean = beta, beta_cov = diag(variance, length(beta)),
    alpha_mean = alpha, sigma_mean = sigma, rhs_state = list(anchor = list()),
    iterations_completed = 1L)
  source_fits <- list("0.05000000" = component(c(1, 2), 2, -1, .5),
    "0.10000000" = component(c(3, 4), 4, 0, 1))
  normal <- list(initializer = list(tau = c(.05, .075, .10),
    alpha_mean = c(-1, -.5, 0)))
  init <- app_joint_regime_d73_interpolate_init(.075, source_fits,
    c(.05, .10), normal)
  check(isTRUE(all.equal(init$beta_mean, c(2, 3))) && init$alpha_mean == -.5 &&
    init$interpolation_lower_tau == .05 && init$interpolation_upper_tau == .10 &&
    max(abs(init$beta_cov - t(init$beta_cov))) == 0,
    "bracket interpolation")

  q19 <- matrix(c(1, 3, 5, 2, 4, 6), nrow = 2, byrow = TRUE)
  q73 <- app_joint_regime_d73_interpolate_q(q19, c(.1, .5, .9),
    c(.1, .3, .5, .7, .9))
  check(isTRUE(all.equal(q73, rbind(c(1, 2, 3, 4, 5),
    c(2, 3, 4, 5, 6)))), "quantile-action interpolation")
  W <- app_joint_regime_d73_interpolation_matrix(contract$tau19, contract$tau73)
  check(all(dim(W) == c(73L, 19L)) &&
    max(abs(W[contract$index19in73, ] - diag(19L))) < 1e-14 &&
    max(abs(rowSums(W) - 1)) < 1e-14, "nested interpolation matrix")

  z <- matrix(c(1, 2, 3, 4), 2, 2, byrow = TRUE)
  q <- app_joint_regime_d73_qhat_draw(c(1, 0, 0, 1), c(-1, 1), z, c(.25, .75))
  check(identical(dim(q), c(2L, 2L)) &&
    isTRUE(all.equal(q, cbind(c(0, 2), c(3, 5)))), "draw prediction layout")

  actions <- c("reference_k7", "source_k19_shared7", "source_k19_full19",
    "source_k19_interpolated73", "dense_k73_shared7", "dense_k73_shared19",
    "dense_k73_full73")
  mock <- do.call(rbind, lapply(c("fit", "forecast"), function(stage) {
    data.frame(stage = stage, action_id = actions, posterior_draw_index = NA_integer_,
      grid_levels = c(7, 7, 19, 73, 7, 19, 73),
      dgp_integrated_acrps = seq_along(actions),
      realized_acrps = seq_along(actions) + 1,
      oracle_quantile_mae = seq_along(actions) + 2,
      oracle_quantile_rmse = seq_along(actions) + 3,
      raw_crossing_pairs = 0, raw_crossing_opportunities = 1,
      raw_crossing_rate = 0, contract_crossing_pairs = 0,
      adjusted_quantiles = 0, stringsAsFactors = FALSE)
  }))
  comparisons <- app_joint_regime_d73_compare(mock, contract)
  check(nrow(comparisons) == 8L && sum(comparisons$same_score_grid) == 6L &&
    !any(comparisons$promotion_authorized), "comparison taxonomy")

  draw_mock <- do.call(rbind, lapply(1:3, function(draw) transform(mock,
    posterior_draw_index = draw, dgp_integrated_acrps = dgp_integrated_acrps + draw / 100)))
  deltas <- app_joint_regime_d73_delta_summary(draw_mock, comparisons)
  check(nrow(deltas) == 40L && all(deltas$posterior_draws == 3L) &&
    all(deltas$interval_interpretation ==
      "common_random_number_posterior_delta_not_formal_test"),
    "posterior delta summaries")
  intervals <- app_joint_regime_d73_interval_summary(draw_mock)
  check(nrow(intervals) == 70L && all(intervals$posterior_draws == 3L),
    "posterior interval summaries")

  run_body <- paste(deparse(app_joint_regime_d73_run), collapse = "\n")
  prepare_body <- paste(deparse(app_joint_regime_d73_prepare), collapse = "\n")
  oracle_body <- paste(deparse(app_joint_regime_d73_oracles), collapse = "\n")
  check(grepl("app_joint_regime_d73_verify_sources", run_body, fixed = TRUE) &&
    grepl("JOINT_REGIME_DENSE73_CONTROL_HEAD", run_body, fixed = TRUE) &&
    grepl("evaluation_rows_used_for_selection = 0L", run_body, fixed = TRUE),
    "worker source and protected-selection gates")
  check(grepl("app_joint_qdesn_fixture_from_registry_row", prepare_body, fixed = TRUE) &&
    grepl("max(abs(design73$Z - design19$Z))", prepare_body, fixed = TRUE),
    "only-grid-change design audit")
  check(grepl("app_joint_recursive_combine_oracle_shards", oracle_body, fixed = TRUE) &&
    !grepl("app_joint_recursive_dgp_shard", oracle_body, fixed = TRUE),
    "finalized oracle reuse without simulation")
  check(!grepl("app_joint_swcf_run_mcmc", run_body, fixed = TRUE) &&
    !grepl("app_joint_regime_final_run_mcmc", run_body, fixed = TRUE) &&
    !grepl("independent_ex", run_body, fixed = TRUE), "VB-only AL worker")
  check(grepl("source_reproduction", run_body, fixed = TRUE) &&
    grepl("source_k19_interpolated73", run_body, fixed = TRUE),
    "source reproduction and quadrature controls")

  launcher <- paste(readLines(
    "application/scripts/launch_joint_qdesn_regime_dense73_vb_al_v1.sh",
    warn = FALSE), collapse = "\n")
  check(grepl("taskset -c", launcher, fixed = TRUE) &&
    grepl("minimum_reserved_physical_cores", launcher, fixed = TRUE) &&
    grepl("OPENBLAS_NUM_THREADS=1", launcher, fixed = TRUE) &&
    grepl("Control branch is not synchronized", launcher, fixed = TRUE),
    "single-core synchronized capacity gate")

  temp_control <- tempfile("regime_dense73_contract_")
  dir.create(file.path(temp_control, "application", "config"), recursive = TRUE)
  bad <- contract$table
  bad$value[bad$name == "dense_quantile_grid"] <-
    paste0(bad$value[bad$name == "dense_quantile_grid"], ";0.96")
  app_write_csv(bad, file.path(temp_control, "application", "config",
    "joint_qdesn_regime_dense73_vb_al_v1.csv"))
  reject(app_joint_regime_d73_read_contract(temp_control), "grid mutation is rejected")
  unlink(temp_control, recursive = TRUE, force = TRUE)

  dense19_root <- Sys.getenv("JOINT_REGIME_DENSE73_DENSE19_ROOT", unset = "")
  score_root <- Sys.getenv("JOINT_REGIME_DENSE73_SCORE_ROOT", unset = "")
  if (nzchar(dense19_root) || nzchar(score_root)) {
    check(nzchar(dense19_root) && nzchar(score_root),
      "production source paths are supplied together")
    verified <- app_joint_regime_d73_verify_sources(dense19_root, score_root, root)
    check(verified$dense19_git$head[[1L]] == contract$dense19_head &&
      verified$score_git$head[[1L]] == contract$score_head &&
      length(verified$artifact_sha256) == 26L,
      "production frozen-source preflight")
  }

  cat(sprintf("JOINT_REGIME_DENSE73_VB_AL_V1_TEST_PASS checks=%d production_runs=0\n",
    checks))
})
