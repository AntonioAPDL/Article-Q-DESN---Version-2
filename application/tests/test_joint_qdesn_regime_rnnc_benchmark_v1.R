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
  source("application/scripts/_joint_qdesn_regime_rnnc_benchmark_v1_bootstrap.R",
    local = environment())
  checks <- 0L
  check <- function(value, label) {
    if (!isTRUE(value)) stop("Check failed: ", label, call. = FALSE)
    checks <<- checks + 1L
  }
  reject <- function(expr, label) {
    error <- tryCatch({ force(expr); NULL }, error = identity)
    if (!inherits(error, "error")) stop("Expected rejection: ", label, call. = FALSE)
    checks <<- checks + 1L
  }

  contract <- app_rnnc_contract(root)
  check(contract$required_control_base_head ==
    "a5f8d76c96e88a449a689531c2e8213bcc0ebd78" &&
    contract$required_selector_head ==
    "aee8181eab15dcd7c87b8733a5af43550cebeb01" &&
    contract$rnnc_commit == "49bef91ab4a3edf58e37e17de02f9f964b5bfa0a",
    "frozen source identities")
  check(identical(contract$tau, c(.05, .10, .25, .50, .75, .90, .95)) &&
    identical(contract$weights, c(.025, .100, .200, .250, .200, .100, .025)),
    "K7 score contract")
  check(contract$context_rows == 500L && contract$selection_fit_rows == 1000L &&
    contract$selection_calibration_rows == 300L &&
    contract$final_fit_rows == 1300L && contract$final_evaluation_rows == 990L &&
    contract$forecast_horizon == 30L, "chronology contract")
  check(contract$selection_reservoir_members == 10L &&
    contract$final_reservoir_members == 100L && contract$final_shards == 10L &&
    contract$primary_quantile_type == 1L && contract$sensitivity_quantile_type == 8L,
    "ensemble and empirical quantile contract")

  anchor <- app_rnnc_candidate_grid(root, "anchor")
  expansion <- app_rnnc_candidate_grid(root, "expansion")
  check(nrow(anchor) == 4L && nrow(expansion) == 12L &&
    all(anchor$selection_eligible) && all(expansion$selection_eligible),
    "bounded candidate grids")
  check(anchor$n_units[anchor$candidate_id == "rnnc_paper_anchor"] == 120L &&
    anchor$lags[anchor$candidate_id == "rnnc_paper_anchor"] == "1;2;3;4;5;6",
    "paper-style anchor")

  prepare_body <- paste(deparse(app_rnnc_prepare_selection), collapse = "\n")
  final_body <- paste(deparse(app_rnnc_prepare_final), collapse = "\n")
  recursive_body <- paste(deparse(app_rnnc_ensemble_recursive), collapse = "\n")
  plugin_body <- paste(deparse(app_rnnc_plugin_paths), collapse = "\n")
  check(!grepl("verify_final_inputs", prepare_body, fixed = TRUE) &&
    !grepl("final_root", prepare_body, fixed = TRUE) &&
    grepl("protected_source_recorded = FALSE", prepare_body, fixed = TRUE),
    "selection cannot record final sources")
  check(grepl("verify_selection_freeze", final_body, fixed = TRUE) &&
    grepl("verify_final_inputs", final_body, fixed = TRUE),
    "final source gate follows selection freeze")
  check(grepl("app_rnnc_advance_state", recursive_body, fixed = TRUE) &&
    grepl("plugin_paths[[origin]]", recursive_body, fixed = TRUE),
    "forecast precedes teacher-forced state advance")
  check(grepl("lambda <- mean", plugin_body, fixed = TRUE) &&
    grepl("beta <- colMeans", plugin_body, fixed = TRUE) &&
    !grepl("beta_draws[", plugin_body, fixed = TRUE),
    "posterior-mean plug-in parameters are fixed per path")

  pooled <- rbind(matrix(c(-10, -9, -8), 3L, 1L), matrix(c(8, 9, 10), 3L, 1L))
  pooled_median <- app_rnnc_quantiles(pooled, .5, 1L)[1L, 1L]
  average_member_median <- mean(c(stats::quantile(pooled[1:3, 1L], .5,
    type = 1), stats::quantile(pooled[4:6, 1L], .5, type = 1)))
  check(pooled_median != average_member_median,
    "mixture paths are pooled before quantile extraction")

  temporary <- tempfile("rnnc_plan_")
  dir.create(temporary)
  plan <- data.frame(worker_id = 1:2, value = c("a", "b"))
  app_rnnc_freeze_plan(temporary, "test_plan", plan)
  check(file.exists(app_rnnc_verify_plan(temporary, "test_plan")),
    "frozen plan verifies")
  app_rnnc_write_csv(plan[2:1, ], file.path(temporary, "test_plan.csv"))
  reject(app_rnnc_verify_plan(temporary, "test_plan"), "plan mutation fails closed")
  reject(app_rnnc_prepare_final(temporary, temporary, root),
    "final data gate rejects absent selection freeze")
  unlink(temporary, recursive = TRUE, force = TRUE)

  module_root <- Sys.getenv("RNNC_TEST_MODULE_ROOT", unset = "")
  if (nzchar(module_root)) {
    receipt <- app_rnnc_verify_external_source(module_root, root)
    check(nrow(receipt) == 4L, "external source hash and commit receipt")
    app_rnnc_load_external_source(module_root, root)
    set.seed(44)
    context <- stats::rnorm(20L)
    fit_y <- as.numeric(stats::arima.sim(list(ar = .4), 70L))
    candidate <- data.frame(n_units = 4, lags = "1;2", leak = .8,
      spectral_radius = .3, connection_probability = 1,
      input_probability = 1, input_scale = .2, bias_scale = .1,
      prior_shape = .5, prior_scale = 2.5)
    fit <- app_rnnc_fit_member(context, fit_y, candidate, n_draws = 40L,
      warmup = 20L, seed = 91L)
    check(identical(fit$margin$training_values, fit_y) &&
      fit$margin$n_train == length(fit_y) &&
      fit$provenance$context_rows_excluded_from_margin == length(context),
      "KDE and readout exclude context outcomes")
    check(ncol(fit$training$features) == 8L &&
      !any(grepl("intercept", colnames(fit$training$features), ignore.case = TRUE)),
      "quadratic readout has no intercept")
    blocks_a <- matrix(c(rep(0, 5), rep(1, 5)), 2L, byrow = TRUE)
    blocks_b <- matrix(c(rep(9, 5), rep(1, 5)), 2L, byrow = TRUE)
    result_a <- app_rnnc_ensemble_recursive(list(fit), blocks_a, 5L, 12L,
      c(.1, .5, .9), 811L)
    result_b <- app_rnnc_ensemble_recursive(list(fit), blocks_b, 5L, 12L,
      c(.1, .5, .9), 811L)
    check(identical(result_a$plugin_type1[1:5, ],
      result_b$plugin_type1[1:5, ]),
      "unobserved outcomes cannot change the current recursive block")
    check(!identical(result_a$plugin_type1[6:10, ],
      result_b$plugin_type1[6:10, ]),
      "observed block updates only the next teacher-forced origin")
    integrated <- sample_copula_esn_paths(fit, 5L, 8L, seed = 333L,
      state = fit$state, probs = c(.1, .5, .9))
    check(nrow(unique(round(integrated$beta, 12L))) > 1L &&
      identical(integrated$parameter_draw_scope,
        "One joint beta/lambda draw per entire path; never redrawn across horizons"),
      "integrated sensitivity fixes one joint draw per whole path")
  }

  for (script in c("application/scripts/launch_joint_qdesn_regime_rnnc_selection_v1.sh",
                   "application/scripts/launch_joint_qdesn_regime_rnnc_final_v1.sh",
                   "application/scripts/_joint_qdesn_regime_rnnc_capacity_v1.sh")) {
    check(system2("bash", c("-n", script)) == 0L,
      paste("shell syntax", basename(script)))
  }
  launcher <- paste(readLines(
    "application/scripts/launch_joint_qdesn_regime_rnnc_selection_v1.sh",
    warn = FALSE), collapse = "\n")
  check(grepl("taskset -c", paste(readLines(
    "application/scripts/_joint_qdesn_regime_rnnc_capacity_v1.sh",
    warn = FALSE), collapse = "\n"), fixed = TRUE) &&
    grepl("final test remains unopened", launcher, ignore.case = TRUE),
    "capacity gate and protected-selection closeout")

  cat(sprintf("JOINT_REGIME_RNNC_BENCHMARK_V1_TEST_PASS checks=%d external=%s\n",
    checks, nzchar(module_root)))
})
