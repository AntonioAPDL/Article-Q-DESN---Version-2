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
  source("application/scripts/_joint_qdesn_regime_rnnc_calibration_v2_bootstrap.R",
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

  contract <- app_rnnc_v2_contract(root)
  check(contract$required_control_base_head ==
    "c4aaa426e674003b0ea738edcc43b49e43df4638" &&
    contract$required_selector_head ==
      "aee8181eab15dcd7c87b8733a5af43550cebeb01" &&
    contract$rnnc_commit == "49bef91ab4a3edf58e37e17de02f9f964b5bfa0a",
    "frozen source identities")
  check(contract$context_rows == 500L && contract$selection_fit_rows == 1000L &&
    contract$selection_calibration_rows == 300L && contract$forecast_horizon == 30L,
    "frozen chronology")
  grid <- app_rnnc_v2_architecture_grid(root)
  check(nrow(grid) == 64L && !anyDuplicated(grid$configuration_id),
    "64 unique architecture identifiers")
  check(all(c("rnnc_paper_anchor", sprintf("rnnc_exp_%02d", 1:12),
    sprintf("rnnc_mq_transfer_%02d", 1:4)) %in% grid$configuration_id),
    "V1 anchors expansion and MQ transfer points retained")
  check(min(grid$n_units) == 24L && max(grid$n_units) == 320L &&
    identical(range(grid$leak), c(.05, 1)) &&
    identical(range(grid$spectral_radius), c(.05, .99)) &&
    identical(range(grid$connection_probability), c(.03, .40)) &&
    identical(range(grid$input_probability), c(.03, 1)) &&
    identical(range(grid$input_scale), c(.003, .70)) &&
    identical(range(grid$bias_scale), c(.003, .30)),
    "architecture range contract")
  signatures <- apply(grid[, c("n_units", "lags", "leak", "spectral_radius",
    "connection_probability", "input_probability", "input_scale", "bias_scale",
    "prior_shape", "prior_scale")], 1L, paste, collapse = "|")
  check(!anyDuplicated(signatures), "architecture controls are not duplicated")
  settings <- app_rnnc_v2_calibration_settings()
  check(nrow(settings) == 9L && range(settings$bandwidth_multiplier)[1L] == .5 &&
    range(settings$bandwidth_multiplier)[2L] == 2 &&
    min(settings$prior_scale) == .25 && max(settings$prior_scale) == 25,
    "prespecified calibration range")
  sources <- sprintf("s1_rep%02d", 1:5)
  broad_plan <- app_rnnc_v2_plan(grid, sources[c(1L, 5L)], "broad", 4L, 20L,
    150L, 150L, 1L)
  check(nrow(broad_plan) == 128L && all(broad_plan$reservoir_members == 4L),
    "broad plan dimensions")
  check(nrow(app_rnnc_v2_plan(grid[1:12, ], sources, "architecture", 10L, 30L,
    400L, 400L, 2L)) == 60L, "architecture plan dimensions")
  synthetic <- data.frame(configuration_id = rep(c("a", "b"), each = 2L),
    architecture_id = rep(c("a", "b"), each = 2L),
    dgp_integrated_acrps = c(.5, .6, .4, .5), realized_acrps = .5,
    oracle_quantile_rmse = .2, fit_rmse = .1, raw_crossing_pairs = 0L,
    elapsed_seconds = 1)
  aggregate <- app_rnnc_v2_aggregate(synthetic, 2L)
  check(aggregate$configuration_id[[1L]] == "b" && all(aggregate$eligible),
    "aggregate ranks complete finite matched evidence")
  diverse <- app_rnnc_v2_diverse_ids(grid, grid$configuration_id[1:8], 4L)
  check(length(diverse) == 4L && !any(diverse %in% grid$configuration_id[1:8]) &&
    !anyDuplicated(diverse), "deterministic diversity advancement")
  prepare_body <- paste(deparse(app_rnnc_v2_prepare), collapse = "\n")
  worker_body <- paste(deparse(app_rnnc_v2_run_worker), collapse = "\n")
  check(!grepl("verify_final_inputs", prepare_body, fixed = TRUE) &&
    !grepl("final_root", prepare_body, fixed = TRUE) &&
    grepl("protected_source_recorded = FALSE", prepare_body, fixed = TRUE),
    "prepare cannot record protected sources")
  check(grepl("protected_rows_loaded", worker_body, fixed = TRUE) &&
    !grepl("verify_final_inputs", worker_body, fixed = TRUE),
    "workers fail closed on protected data")
  recursive_body <- paste(deparse(app_rnnc_v2_recursive), collapse = "\n")
  check(grepl("include_integrated", recursive_body, fixed = TRUE) &&
    grepl("app_rnnc_plugin_paths", recursive_body, fixed = TRUE),
    "early screens avoid posterior-integrated path work")
  temporary <- tempfile("rnnc_v2_plan_"); dir.create(temporary)
  app_rnnc_freeze_plan(temporary, "test", broad_plan[1:2, ])
  check(file.exists(app_rnnc_verify_plan(temporary, "test")), "plan receipt verifies")
  app_rnnc_write_csv(broad_plan[2:1, ], file.path(temporary, "test.csv"))
  reject(app_rnnc_verify_plan(temporary, "test"), "plan mutation rejected")
  unlink(temporary, recursive = TRUE, force = TRUE)

  state_machine <- tempfile("rnnc_v2_state_machine_"); dir.create(state_machine)
  app_rnnc_freeze_plan(state_machine, "architecture_registry", grid)
  app_rnnc_save_rds(list(selector_source = data.frame(source_id = sources),
    protected_source_recorded = FALSE, protected_rows_loaded = 0L),
    file.path(state_machine, "runtime_metadata.rds"))
  for (file in c("selector_source_receipt.csv", "rnnc_external_source_receipt.csv",
                 "frozen_contract_receipt.csv")) {
    app_rnnc_write_csv(data.frame(receipt = file, stringsAsFactors = FALSE),
      file.path(state_machine, file))
  }
  app_rnnc_freeze_plan(state_machine, "broad_plan", broad_plan)
  fake_stage <- function(stage) {
    plan <- app_rnnc_read_csv(app_rnnc_verify_plan(state_machine,
      paste0(stage, "_plan")))
    config_rank <- match(plan$configuration_id, sort(unique(plan$configuration_id)))
    source_rank <- match(plan$source_id, sort(unique(plan$source_id)))
    for (index in seq_len(nrow(plan))) {
      directory <- app_rnnc_v2_worker_directory(state_machine, stage,
        plan$worker_id[[index]])
      dir.create(directory, recursive = TRUE)
      score <- data.frame(action = "plugin_type1",
        operator = "parameter_mean_plugin", quantile_type = 1L,
        dgp_integrated_acrps = .4 + config_rank[[index]] / 1000 +
          source_rank[[index]] / 100000,
        realized_acrps = .5, oracle_quantile_mae = .1,
        oracle_quantile_rmse = .2, raw_crossing_pairs = 0L,
        worker_id = plan$worker_id[[index]], stage = stage,
        configuration_id = plan$configuration_id[[index]],
        architecture_id = plan$architecture_id[[index]],
        source_id = plan$source_id[[index]], fit_mae = .1, fit_rmse = .2,
        protected_rows_loaded = 0L, elapsed_seconds = 1,
        stringsAsFactors = FALSE)
      app_rnnc_write_csv(score, file.path(directory, "score_summary.csv"))
      app_rnnc_write_csv(app_rnnc_artifact_manifest(directory,
        "score_summary.csv"), file.path(directory, "artifact_manifest.csv"))
      file.create(file.path(directory, "DONE"))
    }
  }
  fake_stage("broad")
  check(app_rnnc_v2_finalize_broad(state_machine, root)$workers == 60L,
    "broad finalizer freezes twelve by five architecture plan")
  fake_stage("architecture")
  check(app_rnnc_v2_finalize_architecture(state_machine, root)$workers == 108L,
    "architecture finalizer freezes four by nine by three calibration plan")
  fake_stage("calibration")
  check(app_rnnc_v2_finalize_calibration(state_machine, root)$workers == 40L,
    "calibration finalizer freezes eight by five qualification plan")
  fake_stage("qualification")
  freeze <- app_rnnc_v2_finalize_qualification(state_machine, root)
  check(nrow(freeze) == 1L && isTRUE(freeze$protected_confirmation_required) &&
    !isTRUE(freeze$selection_uses_protected_rows) &&
    app_rnnc_read_csv(file.path(state_machine,
      "workflow_state.csv"))$status[[1L]] ==
      "SELECTION_FROZEN_AWAITING_FRESH_PROTECTED_CONFIRMATION",
    "complete state machine freezes selection without protected data")
  unlink(state_machine, recursive = TRUE, force = TRUE)

  module_root <- Sys.getenv("RNNC_TEST_MODULE_ROOT", unset = "")
  if (nzchar(module_root)) {
    check(nrow(app_rnnc_verify_external_source(module_root, root)) == 4L,
      "external source receipt")
    app_rnnc_load_external_source(module_root, root)
    set.seed(44)
    context <- stats::rnorm(20L)
    fit_y <- as.numeric(stats::arima.sim(list(ar = .4), 70L))
    candidate <- grid[grid$candidate_id == "rnnc_paper_anchor", , drop = FALSE]
    candidate$n_units <- 4L; candidate$lags <- "1;2"; candidate$input_probability <- 1
    candidate$connection_probability <- 1
    fit <- app_rnnc_v2_fit_member(context, fit_y, candidate, 40L, 20L, 91L)
    check(identical(fit$margin$training_values, fit_y) &&
      fit$provenance$context_rows_excluded_from_margin == length(context),
      "margin excludes context and held-out outcomes")
    candidate$bandwidth_multiplier <- .5
    fit_half <- app_rnnc_v2_fit_member(context, fit_y, candidate, 40L, 20L, 91L)
    check(abs(fit_half$margin$bandwidth / fit$margin$bandwidth - .5) < 1e-12,
      "bandwidth multiplier changes only the fitted training margin")
    blocks_a <- matrix(c(rep(0, 5), rep(1, 5)), 2L, byrow = TRUE)
    blocks_b <- matrix(c(rep(9, 5), rep(1, 5)), 2L, byrow = TRUE)
    result_a <- app_rnnc_ensemble_recursive(list(fit), blocks_a, 5L, 12L,
      c(.1, .5, .9), 811L)
    result_b <- app_rnnc_ensemble_recursive(list(fit), blocks_b, 5L, 12L,
      c(.1, .5, .9), 811L)
    check(identical(result_a$plugin_type1[1:5, ], result_b$plugin_type1[1:5, ]) &&
      !identical(result_a$plugin_type1[6:10, ], result_b$plugin_type1[6:10, ]),
      "recursive block precedes teacher-forced state update")
  }
  for (script in c("application/scripts/launch_joint_qdesn_regime_rnnc_calibration_v2.sh",
                   "application/scripts/_joint_qdesn_regime_rnnc_capacity_v2.sh")) {
    check(system2("bash", c("-n", script)) == 0L,
      paste("shell syntax", basename(script)))
  }
  launcher <- paste(readLines(
    "application/scripts/launch_joint_qdesn_regime_rnnc_calibration_v2.sh",
    warn = FALSE), collapse = "\n")
  check(grepl("finalize_qualification", launcher, fixed = TRUE) &&
    grepl("Fresh protected confirmation remains unopened", launcher, fixed = TRUE),
    "controller ends at immutable selection freeze")
  cat(sprintf("JOINT_REGIME_RNNC_CALIBRATION_V2_TEST_PASS checks=%d external=%s\n",
    checks, nzchar(module_root)))
})
