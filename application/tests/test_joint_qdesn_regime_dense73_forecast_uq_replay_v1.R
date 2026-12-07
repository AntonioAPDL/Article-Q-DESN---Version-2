#!/usr/bin/env Rscript

local({
  root <- if (dir.exists(file.path(getwd(), "application", "R"))) normalizePath(getwd()) else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  old <- getwd(); on.exit(setwd(old), add = TRUE); setwd(root)
  control_root <- root
  source("application/scripts/_joint_qdesn_regime_dense73_forecast_uq_replay_v1_bootstrap.R",
    local = environment())
  checks <- 0L
  check <- function(value) { stopifnot(isTRUE(value)); checks <<- checks + 1L }

  contract <- app_joint_d73_uq_read_contract(root)
  check(contract$source_head == "303bc53017909711cf36980dfa2b23dea152bae5")
  check(contract$posterior_draws == 126L && contract$inner_paths == 16L &&
    contract$quantile_type == 8L && contract$model_refit_forbidden &&
    contract$retuning_forbidden)
  manifest <- app_read_csv(app_joint_d73_uq_sources_path(root))
  check(nrow(manifest) == 13L && !anyDuplicated(manifest$label) &&
    all(grepl("^[0-9a-f]{64}$", manifest$sha256)))
  groups <- app_joint_d73_uq_origin_groups(rep(1:5, each = 2), 3L)
  check(length(groups) == 3L && identical(sort(unlist(groups)), 1:5))

  design <- list(forecast_map = data.frame(origin_index = rep(1:4, each = 2),
    horizon = rep(1:2, 4), full_time_index = 101:108))
  beta <- matrix(0, 3, 4)
  alpha <- matrix(0, 3, 2)
  uniforms <- matrix(seq_len(6 * 8) / 100, 6, 8)
  fake <- function(design, fixture, selected, beta, alpha, propagation_uniforms,
      inner_paths_per_draw, tail_rule, report_uniforms, cap_multiplier) {
    n <- nrow(design$forecast_map); K <- ncol(alpha); S <- nrow(beta)
    canonical <- outer(design$forecast_map$full_time_index, seq_len(K), `+`)
    posterior <- array(NA_real_, c(n, K, S))
    for (s in seq_len(S)) posterior[, , s] <- canonical + s / 100
    list(canonical_q = canonical, posterior_q = posterior,
      mean_conditional_q = canonical + .1, empirical_response_q = canonical + .2,
      diagnostics = data.frame(posterior_draws = S,
        inner_paths_per_draw = inner_paths_per_draw,
        particles = S * inner_paths_per_draw, report_uniforms = length(report_uniforms),
        tail_rule = tail_rule, response_scale = 1, tail_slope_cap = cap_multiplier,
        tail_cap_count = 0, state_count = n, state_saturation_fraction = 0,
        state_max_abs = 1, finite = TRUE))
  }
  serial <- app_joint_d73_uq_forecast_sharded(design, NULL, NULL, beta, alpha,
    uniforms, 2L, "test", c(.25, .75), 10, 1L, fake)
  parallel <- app_joint_d73_uq_forecast_sharded(design, NULL, NULL, beta, alpha,
    uniforms, 2L, "test", c(.25, .75), 10, 3L, fake)
  check(identical(serial$canonical_q, parallel$canonical_q) &&
    identical(serial$posterior_q, parallel$posterior_q))

  sample <- array(seq_len(4 * 2 * 5), c(4, 2, 5))
  interval <- app_joint_d73_uq_array_interval(sample, 8L)
  check(identical(dim(interval$lower), c(4L, 2L)) &&
    all(interval$lower <= interval$median) && all(interval$median <= interval$upper))
  summary <- app_joint_d73_uq_summary(1:9, 8L)
  check(summary$n == 9L && summary$median == 5)

  body <- paste(deparse(app_joint_d73_uq_run), collapse = "\n")
  check(grepl("app_joint_swscore_vb_draws", body, fixed = TRUE) &&
    grepl("app_joint_d73_uq_forecast_sharded", body, fixed = TRUE) &&
    !grepl("app_joint_regime_d73_fit", body, fixed = TRUE) &&
    !grepl("app_joint_swq_fit_al", body, fixed = TRUE))
  launcher <- paste(readLines(
    "application/scripts/launch_joint_qdesn_regime_dense73_forecast_uq_replay_v1.sh",
    warn = FALSE), collapse = "\n")
  check(grepl("taskset -c", launcher, fixed = TRUE) &&
    grepl("OPENBLAS_NUM_THREADS=1", launcher, fixed = TRUE))
  cat(sprintf("JOINT_D73_FORECAST_UQ_REPLAY_V1_TEST_PASS checks=%d production_runs=0\n",
    checks))
})
