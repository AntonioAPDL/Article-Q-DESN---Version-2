app_rnnc_fc_contract <- function() {
  list(
    version = "joint_qdesn_regime_rnnc_winner_final_comparison_v1",
    selected_id = "rnnc_sf_13__cal_07",
    selection_branch = "work/joint-qdesn-regime-rnnc-calibration-v2-20261203",
    selection_head = "f3746be1ea2d84b77df13dd67c4969a7bce6c082",
    selection_freeze_sha256 =
      "c008c8ffb50e0ae0d6b8d0e2c6edde3a95d124d8f9b262afd8fc23626d95979a",
    selection_receipt_sha256 =
      "34a8d19f48189cb5f13b065743a3c63eeead52d0c8ce8a8951c4306ac054a681",
    selection_manifest_sha256 =
      "98785625e22e0ed6bd5a8dca45f1bb7c330713aedca998c45ada692da14b6c6f",
    final_branch = "work/joint-qdesn-regime-final-mcmc-score-v1-20261202",
    final_head = "a5f8d76c96e88a449a689531c2e8213bcc0ebd78",
    final_members = 100L,
    final_shards = 10L,
    members_per_shard = 10L,
    paths_per_member = 20L,
    lambda_draws = 1000L,
    lambda_warmup = 1000L,
    tau = c(.05, .10, .25, .50, .75, .90, .95),
    weights = c(.025, .100, .200, .250, .200, .100, .025),
    context_rows = 500L,
    fit_rows = 1300L,
    evaluation_rows = 990L,
    origins = 33L,
    horizon = 30L
  )
}

app_rnnc_fc_require <- function(ok, message) {
  if (!isTRUE(ok)) app_rnnc_stop(message)
  invisible(TRUE)
}

app_rnnc_fc_selection_paths <- function(selection_root) {
  runtime <- file.path(selection_root, "application", "cache",
    "joint_qdesn_regime_rnnc_calibration_v2_20261203")
  list(
    runtime = runtime,
    freeze = file.path(runtime, "selection_freeze.csv"),
    receipt = file.path(runtime, "selection_freeze_receipt.csv"),
    manifest = file.path(runtime, "selection_manifest.csv"),
    metadata = file.path(runtime, "runtime_metadata.rds")
  )
}

app_rnnc_fc_verify_selection <- function(selection_root) {
  contract <- app_rnnc_fc_contract()
  root <- app_rnnc_verify_git_source(selection_root, contract$selection_branch,
    contract$selection_head, "Frozen RNNC V2 selection source")
  paths <- app_rnnc_fc_selection_paths(root)
  expected <- c(contract$selection_freeze_sha256,
    contract$selection_receipt_sha256, contract$selection_manifest_sha256)
  observed <- unname(vapply(c(paths$freeze, paths$receipt, paths$manifest),
    app_rnnc_sha256, character(1L)))
  app_rnnc_fc_require(identical(observed, expected),
    "Frozen RNNC V2 selection receipts changed.")
  app_rnnc_verify_plan(paths$runtime, "selection_freeze")
  manifest <- app_rnnc_read_csv(paths$manifest)
  manifest_paths <- file.path(paths$runtime, manifest$relative_path)
  app_rnnc_fc_require(all(file.exists(manifest_paths)) &&
    all(file.info(manifest_paths)$size == manifest$size_bytes) &&
    all(vapply(manifest_paths, app_rnnc_sha256, character(1L)) ==
      manifest$sha256), "RNNC V2 selection manifest failed.")
  freeze <- app_rnnc_read_csv(paths$freeze)
  app_rnnc_fc_require(nrow(freeze) == 1L &&
    freeze$configuration_id[[1L]] == contract$selected_id &&
    !isTRUE(freeze$selection_uses_protected_rows[[1L]]) &&
    isTRUE(freeze$protected_confirmation_required[[1L]]) &&
    !isTRUE(freeze$article_promotion_authorized[[1L]]),
    "RNNC V2 selection freeze violates the comparison contract.")
  metadata <- readRDS(paths$metadata)
  app_rnnc_fc_require(identical(metadata$protected_rows_loaded, 0L) &&
    !isTRUE(metadata$protected_source_recorded),
    "RNNC V2 selection runtime crossed the protected-data boundary.")
  list(root = root, paths = paths, freeze = freeze, metadata = metadata)
}

app_rnnc_fc_prepare <- function(selection_root, final_root, runtime_root,
                                control_root) {
  contract <- app_rnnc_fc_contract()
  base_contract <- app_rnnc_contract(control_root)
  app_rnnc_fc_require(!file.exists(runtime_root),
    paste("Runtime already exists:", runtime_root))
  selection <- app_rnnc_fc_verify_selection(selection_root)
  final_source <- app_rnnc_verify_final_inputs(final_root, control_root)
  app_rnnc_fc_require(base_contract$required_final_branch == contract$final_branch &&
    base_contract$required_final_head == contract$final_head &&
    base_contract$final_reservoir_members == contract$final_members &&
    base_contract$final_shards == contract$final_shards &&
    base_contract$final_paths_per_member == contract$paths_per_member &&
    base_contract$final_fit_rows == contract$fit_rows &&
    base_contract$final_evaluation_rows == contract$evaluation_rows &&
    identical(base_contract$tau, contract$tau),
    "Base RNNC final contract is incompatible with the winner comparison.")
  app_rnnc_verify_external_source(selection$metadata$module_root, control_root)
  dir.create(runtime_root, recursive = TRUE, showWarnings = FALSE)
  candidate <- selection$freeze
  plan <- data.frame(
    worker_id = seq_len(contract$final_shards),
    configuration_id = contract$selected_id,
    first_member = seq.int(1L, contract$final_members,
      by = contract$members_per_shard),
    stringsAsFactors = FALSE)
  plan$last_member <- plan$first_member + contract$members_per_shard - 1L
  plan$seed <- as.integer(202612440L + plan$worker_id * 100003L)
  metadata <- list(
    contract = contract,
    control_root = normalizePath(control_root),
    selection_root = selection$root,
    final_root = normalizePath(final_root),
    module_root = normalizePath(selection$metadata$module_root),
    candidate = candidate,
    final_source = final_source,
    selection_freeze_sha256 = app_rnnc_sha256(selection$paths$freeze),
    protected_rows_loaded_for_selection = 0L,
    article_promotion_authorized = FALSE)
  app_rnnc_save_rds(metadata, file.path(runtime_root, "runtime_metadata.rds"))
  app_rnnc_write_csv(candidate, file.path(runtime_root, "selected_rnnc_spec.csv"))
  app_rnnc_write_csv(final_source, file.path(runtime_root, "final_source_receipt.csv"))
  app_rnnc_freeze_plan(runtime_root, "final_plan", plan)
  app_rnnc_write_csv(data.frame(
    status = "PREPARED_NOT_LAUNCHED",
    selected_configuration = contract$selected_id,
    final_members = contract$final_members,
    final_shards = contract$final_shards,
    protected_rows_used_for_selection = 0L,
    automatic_promotion = FALSE,
    stringsAsFactors = FALSE), file.path(runtime_root, "workflow_state.csv"))
  data.frame(status = "PREPARED_NOT_LAUNCHED", workers = nrow(plan),
    selected_configuration = contract$selected_id, stringsAsFactors = FALSE)
}

app_rnnc_fc_verify_runtime <- function(runtime_root, control_root) {
  metadata <- readRDS(file.path(runtime_root, "runtime_metadata.rds"))
  contract <- app_rnnc_fc_contract()
  app_rnnc_fc_require(identical(metadata$contract$version, contract$version) &&
    identical(metadata$selection_freeze_sha256,
      contract$selection_freeze_sha256) &&
    identical(metadata$protected_rows_loaded_for_selection, 0L) &&
    !isTRUE(metadata$article_promotion_authorized),
    "Runtime metadata violates the frozen comparison contract.")
  receipt <- app_rnnc_read_csv(file.path(runtime_root, "final_source_receipt.csv"))
  app_rnnc_fc_require(all(file.exists(receipt$path)) &&
    all(vapply(receipt$path, app_rnnc_sha256, character(1L)) == receipt$sha256),
    "Frozen final source changed after preparation.")
  app_rnnc_verify_external_source(metadata$module_root, control_root)
  metadata
}

app_rnnc_fc_worker_directory <- function(runtime_root, worker_id) {
  file.path(runtime_root, "final_workers",
    sprintf("worker_%05d", as.integer(worker_id)))
}

app_rnnc_fc_run_worker <- function(runtime_root, worker_id, control_root) {
  metadata <- app_rnnc_fc_verify_runtime(runtime_root, control_root)
  contract <- metadata$contract
  plan <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root, "final_plan"))
  row <- plan[plan$worker_id == as.integer(worker_id), , drop = FALSE]
  app_rnnc_fc_require(nrow(row) == 1L &&
    row$configuration_id == contract$selected_id, "Unknown RNNC final worker.")
  directory <- app_rnnc_fc_worker_directory(runtime_root, worker_id)
  if (file.exists(file.path(directory, "DONE"))) {
    app_rnnc_verify_artifact_manifest(directory)
    return(invisible(TRUE))
  }
  app_rnnc_fc_require(!file.exists(directory),
    paste("Partial RNNC worker output exists:", directory))
  app_rnnc_load_external_source(metadata$module_root, control_root)
  design_path <- metadata$final_source$path[
    metadata$final_source$source_id == "final_design"]
  design <- readRDS(design_path)
  app_rnnc_fc_require(length(design$fit_local) == contract$fit_rows &&
    length(design$score_local) == contract$evaluation_rows &&
    identical(as.numeric(design$tau), contract$tau) &&
    !any(design$fit_local %in% design$score_local),
    "Final design violates the winner-comparison split.")
  context <- seq_len(contract$context_rows)
  member_ids <- seq.int(row$first_member, row$last_member)
  candidate <- metadata$candidate
  fits <- lapply(member_ids, function(member) {
    app_rnnc_v2_fit_member(design$y[context], design$y[design$fit_local],
      candidate, contract$lambda_draws, contract$lambda_warmup,
      202612550L + member * 1009L)
  })
  fit_paths <- app_rnnc_ensemble_fit_paths(fits, contract$paths_per_member,
    as.integer(row$seed) + 30000000L)
  observed_blocks <- matrix(design$y[design$score_local],
    nrow = contract$origins, byrow = TRUE)
  recursive <- app_rnnc_ensemble_recursive(fits, observed_blocks,
    contract$horizon, contract$paths_per_member, contract$tau,
    as.integer(row$seed) + 60000000L)
  payload <- list(
    worker_id = as.integer(worker_id),
    configuration_id = contract$selected_id,
    member_ids = member_ids,
    plugin_forecast_paths = do.call(cbind, recursive$plugin_paths),
    integrated_forecast_paths = do.call(cbind, recursive$integrated_paths),
    plugin_fit_paths = fit_paths,
    score_local = design$score_local,
    fit_local = design$fit_local,
    protected_rows_loaded = length(design$score_local))
  diagnostics <- do.call(rbind, lapply(seq_along(fits), function(index) {
    cbind(member_id = member_ids[[index]],
      summarize_copula_chain(fits[[index]]$readout))
  }))
  temporary <- paste0(directory, ".tmp.", Sys.getpid())
  dir.create(temporary, recursive = TRUE)
  app_rnnc_save_rds(payload, file.path(temporary, "predictive_paths.rds"))
  app_rnnc_write_csv(diagnostics, file.path(temporary, "lambda_diagnostics.csv"))
  app_rnnc_write_csv(data.frame(worker_id = as.integer(worker_id),
    first_member = min(member_ids), last_member = max(member_ids),
    forecast_paths = nrow(payload$plugin_forecast_paths),
    forecast_rows = ncol(payload$plugin_forecast_paths),
    fit_rows = ncol(payload$plugin_fit_paths),
    protected_rows_loaded = length(design$score_local),
    stringsAsFactors = FALSE), file.path(temporary, "summary.csv"))
  manifest <- app_rnnc_artifact_manifest(temporary,
    c("predictive_paths.rds", "lambda_diagnostics.csv", "summary.csv"))
  app_rnnc_write_csv(manifest, file.path(temporary, "artifact_manifest.csv"))
  file.create(file.path(temporary, "DONE"))
  app_rnnc_fc_require(file.rename(temporary, directory),
    "Could not atomically publish RNNC final worker.")
  invisible(TRUE)
}

app_rnnc_fc_collect <- function(runtime_root) {
  plan <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root, "final_plan"))
  payloads <- lapply(plan$worker_id, function(worker_id) {
    directory <- app_rnnc_fc_worker_directory(runtime_root, worker_id)
    app_rnnc_fc_require(file.exists(file.path(directory, "DONE")),
      paste("Missing RNNC final worker", worker_id))
    app_rnnc_verify_artifact_manifest(directory)
    readRDS(file.path(directory, "predictive_paths.rds"))
  })
  ids <- unlist(lapply(payloads, `[[`, "member_ids"), use.names = FALSE)
  app_rnnc_fc_require(identical(sort(ids), seq_len(100L)) && !anyDuplicated(ids),
    "RNNC member allocation is incomplete or duplicated.")
  payloads
}

app_rnnc_fc_finalize <- function(runtime_root, control_root) {
  metadata <- app_rnnc_fc_verify_runtime(runtime_root, control_root)
  contract <- metadata$contract
  base_contract <- app_rnnc_contract(control_root)
  payloads <- app_rnnc_fc_collect(runtime_root)
  source <- metadata$final_source
  oracle <- readRDS(source$path[source$source_id == "final_oracle"])
  design <- readRDS(source$path[source$source_id == "final_design"])
  plugin <- do.call(rbind, lapply(payloads, `[[`, "plugin_forecast_paths"))
  integrated <- do.call(rbind, lapply(payloads, `[[`,
    "integrated_forecast_paths"))
  fit_paths <- do.call(rbind, lapply(payloads, `[[`, "plugin_fit_paths"))
  expected_paths <- contract$final_members * contract$paths_per_member
  app_rnnc_fc_require(nrow(plugin) == expected_paths &&
    nrow(integrated) == expected_paths &&
    ncol(plugin) == contract$evaluation_rows &&
    nrow(oracle$true_q) == contract$evaluation_rows,
    "Pooled RNNC final paths violate cardinality gates.")
  result <- app_rnnc_final_score_rows(plugin, integrated, oracle, base_contract)
  result$scores$configuration_id <- contract$selected_id
  result$scores$scenario_id <- "regime_shift"
  result$scores$reservoir_members <- contract$final_members
  result$scores$paths_per_origin <- expected_paths
  result$scores$article_promotion_authorized <- FALSE
  fit_type1 <- app_rnnc_quantiles(fit_paths, contract$tau, 1L)
  fit_type8 <- app_rnnc_quantiles(fit_paths, contract$tau, 8L)
  fit_summary <- rbind(
    cbind(action = "plugin_type1", quantile_type = 1L,
      app_rnnc_fit_metrics(fit_type1,
        design$true_q[design$fit_local, , drop = FALSE])),
    cbind(action = "plugin_type8", quantile_type = 8L,
      app_rnnc_fit_metrics(fit_type8,
        design$true_q[design$fit_local, , drop = FALSE])))
  reference <- app_rnnc_read_csv(source$path[source$source_id == "final_mq_scores"])
  mcmc <- reference[reference$inference_method == "mcmc", , drop = FALSE]
  primary <- result$scores$action == "plugin_type1"
  comparison <- mcmc[, c("model_id", "fit_structure", "likelihood_family",
    "canonical_origin_marginal_dgp_integrated_acrps", "canonical_realized_acrps",
    "canonical_origin_marginal_oracle_quantile_rmse",
    "posterior_score_lower", "posterior_score_upper")]
  comparison$rnnc_primary_dgp_integrated_acrps <-
    result$scores$dgp_integrated_acrps[primary]
  comparison$rnnc_minus_mq <- comparison$rnnc_primary_dgp_integrated_acrps -
    comparison$canonical_origin_marginal_dgp_integrated_acrps
  app_rnnc_write_csv(result$scores, file.path(runtime_root, "final_score_summary.csv"))
  app_rnnc_write_csv(fit_summary, file.path(runtime_root, "final_fit_summary.csv"))
  app_rnnc_write_csv(comparison, file.path(runtime_root,
    "mq_reference_comparison.csv"))
  app_rnnc_save_rds(list(forecast_actions = result$actions,
    fit_actions = list(plugin_type1 = fit_type1, plugin_type8 = fit_type8),
    forecast_map = oracle$forecast_map, tau = contract$tau,
    selected_candidate = contract$selected_id,
    interpretation = paste("Tuned RNNC is an independent reconstruction;",
      "reported actions are point predictive quantiles, not MQ posterior credible bands.")),
    file.path(runtime_root, "final_quantile_actions.rds"))
  files <- c("selected_rnnc_spec.csv", "final_plan.csv", "final_plan_receipt.csv",
    "final_source_receipt.csv", "final_score_summary.csv", "final_fit_summary.csv",
    "mq_reference_comparison.csv", "final_quantile_actions.rds")
  app_rnnc_write_csv(app_rnnc_artifact_manifest(runtime_root, files),
    file.path(runtime_root, "final_manifest.csv"))
  app_rnnc_write_csv(data.frame(status = "COMPLETE_REVIEW_ONLY",
    selected_configuration = contract$selected_id,
    protected_rows_used_for_selection = 0L,
    final_evaluation_rows = contract$evaluation_rows,
    automatic_promotion = FALSE, article_updated = FALSE,
    stringsAsFactors = FALSE), file.path(runtime_root, "workflow_state.csv"))
  result$scores
}

app_rnnc_fc_status <- function(runtime_root) {
  plan <- app_rnnc_read_csv(file.path(runtime_root, "final_plan.csv"))
  directories <- file.path(runtime_root, "final_workers",
    sprintf("worker_%05d", plan$worker_id))
  completed <- sum(file.exists(file.path(directories, "DONE")))
  failed <- sum(file.exists(file.path(directories, "FAILED")))
  state <- app_rnnc_read_csv(file.path(runtime_root, "workflow_state.csv"))
  data.frame(stage = "winner_final_evaluation", expected = nrow(plan),
    completed = completed, failed = failed,
    remaining = nrow(plan) - completed, status = state$status[[1L]],
    stringsAsFactors = FALSE)
}
