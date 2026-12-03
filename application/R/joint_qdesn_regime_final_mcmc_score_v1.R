# Final selected-model MCMC completion and predictive-mixture scoring for regime shift.

app_joint_regime_final_contract_path <- function(control_root = app_path()) {
  file.path(control_root, "application", "config",
    "joint_qdesn_regime_final_mcmc_score_v1.csv")
}

app_joint_regime_final_require <- function(ok, message) {
  if (!isTRUE(ok)) stop(paste("JOINT_REGIME_FINAL:", message), call. = FALSE)
}

app_joint_regime_final_read_contract <- function(control_root = app_path()) {
  path <- app_joint_regime_final_contract_path(control_root)
  table <- app_read_csv(path)
  app_check_required_columns(table, c("section", "name", "value", "type", "description"),
    "regime final MCMC/score contract")
  app_joint_regime_final_require(!anyDuplicated(table$name),
    "contract names must be unique")
  value <- function(name) {
    row <- table[table$name == name, , drop = FALSE]
    app_joint_regime_final_require(nrow(row) == 1L,
      sprintf("contract field '%s' is not unique", name))
    as.character(row$value[[1L]])
  }
  numvec <- function(name) as.numeric(strsplit(value(name), ";", fixed = TRUE)[[1L]])
  charvec <- function(name) strsplit(value(name), ";", fixed = TRUE)[[1L]]
  bool <- function(name) identical(tolower(value(name)), "true")
  out <- list(
    path = path, table = table, version = value("contract_version"),
    run_tag = value("run_tag"), scenario_id = value("scenario_id"),
    scientific_branch = value("required_scientific_branch"),
    scientific_head = value("required_scientific_head"),
    diagnostic_branch = value("required_diagnostic_branch"),
    diagnostic_head = value("required_diagnostic_head"),
    d2_manifest_sha256 = value("required_d2_manifest_sha256"),
    d2_decision_sha256 = value("required_d2_decision_sha256"),
    d2_summary_sha256 = value("required_d2_summary_sha256"),
    mcmc_plan_sha256 = value("required_mcmc_plan_sha256"),
    vb_packet_sha256 = value("required_vb_packet_sha256"),
    fit_design_sha256 = value("required_fit_design_sha256"),
    final_design_sha256 = value("required_final_design_sha256"),
    fixture_sha256 = value("required_fixture_sha256"),
    selected_spec_sha256 = value("required_selected_spec_sha256"),
    campaign_contract_sha256 = value("required_campaign_contract_sha256"),
    campaign_execution_sha256 = value("required_campaign_execution_sha256"),
    mixture_sha256 = value("required_predictive_mixture_sha256"),
    oracle_module_sha256 = value("required_dgp_oracle_sha256"),
    score_helper_sha256 = value("required_score_helper_sha256"),
    tau = numvec("quantile_grid"), weights = numvec("trapezoidal_weights"),
    fit_rows = as.integer(value("fit_rows")),
    evaluation_rows = as.integer(value("evaluation_rows")),
    model_ids = charvec("model_ids"), chains = as.integer(value("chains_per_cell")),
    reused_workers = as.integer(value("reused_mcmc_workers")),
    remaining_workers = as.integer(value("remaining_mcmc_workers")),
    forecast_operator = value("forecast_operator"), tail_rule = value("tail_rule"),
    tail_cap = as.numeric(value("tail_slope_cap_multiplier")),
    posterior_draws = as.integer(value("posterior_draws")),
    inner_paths = as.integer(value("inner_paths_per_draw")),
    posterior_particles = as.integer(value("posterior_particles")),
    report_uniform_count = as.integer(value("report_uniform_count")),
    product_seed = as.integer(value("independent_product_posterior_seed")),
    primary_score = value("primary_score"), oracle_shards = as.integer(value("shards")),
    oracle_paths = as.integer(value("paths_per_shard")),
    oracle_seed_base = as.integer(value("seed_base")),
    oracle_split_tolerance = as.numeric(value("split_half_tolerance")),
    oracle_h1_tolerance = as.numeric(value("horizon1_analytic_tolerance")),
    exal_method = value("exal_method"), al_sigma_support = value("al_sigma_support"),
    scalar_hard = bool("scalar_mixing_is_hard_gate"),
    article_promotion = bool("automatic_article_promotion"),
    baseline_required = bool("baseline_normalization_required_before_promotion"),
    dense_grid_forbidden = bool("dense_grid_forbidden"),
    hostname = value("required_hostname"),
    maximum_workers = as.integer(value("maximum_physical_workers")),
    minimum_reserved = as.integer(value("minimum_reserved_physical_cores")),
    minimum_data_free_gib = as.numeric(value("minimum_data_free_gib")),
    minimum_memory_gib = as.numeric(value("minimum_available_memory_gib")),
    pinned_r_version = value("pinned_r_version")
  )
  hashes <- unlist(out[c("scientific_head", "diagnostic_head", "d2_manifest_sha256",
    "d2_decision_sha256", "d2_summary_sha256", "mcmc_plan_sha256",
    "vb_packet_sha256", "fit_design_sha256", "final_design_sha256",
    "fixture_sha256", "selected_spec_sha256", "campaign_contract_sha256",
    "campaign_execution_sha256", "mixture_sha256", "oracle_module_sha256",
    "score_helper_sha256")])
  valid <- identical(out$version, "joint_qdesn_regime_final_mcmc_score_v1") &&
    identical(out$scenario_id, "regime_shift") &&
    identical(out$tau, c(.05, .10, .25, .50, .75, .90, .95)) &&
    length(out$weights) == length(out$tau) && abs(sum(out$weights) - .9) < 1e-12 &&
    identical(out$model_ids, c("independent_qdesn_rhs", "joint_qdesn_rhs",
      "independent_exqdesn_rhs", "joint_exqdesn_rhs")) &&
    out$fit_rows == 1300L && out$evaluation_rows == 990L && out$chains == 3L &&
    out$reused_workers == 8L && out$remaining_workers == 4L &&
    out$posterior_draws == 126L && out$inner_paths == 16L &&
    out$posterior_particles == out$posterior_draws * out$inner_paths &&
    out$oracle_shards == 8L && out$oracle_paths == 4096L &&
    identical(out$forecast_operator, "posterior_predictive_mixture") &&
    identical(out$tail_rule, "exponential_tail") &&
    identical(out$exal_method, "M0_v_collapsed_support_logit") &&
    identical(out$al_sigma_support, "(0,Inf)") && !out$scalar_hard &&
    !out$article_promotion && out$baseline_required && out$dense_grid_forbidden &&
    all(grepl("^[0-9a-f]{40}$|^[0-9a-f]{64}$", hashes))
  app_joint_regime_final_require(valid, "contract is malformed")
  out
}

app_joint_regime_final_root <- function(runtime_root) {
  normalizePath(runtime_root, mustWork = TRUE)
}

app_joint_regime_final_worker_dir <- function(runtime_root, stage, worker_id) {
  file.path(app_joint_regime_final_root(runtime_root), paste0(stage, "_workers"),
    sprintf("worker_%04d", as.integer(worker_id)))
}

app_joint_regime_final_verify_manifest <- function(directory, filename) {
  path <- file.path(directory, filename)
  app_joint_regime_final_require(file.exists(path),
    sprintf("required manifest is absent: %s", path))
  receipt <- app_joint_shared_verify_manifest(directory, path)
  app_joint_regime_final_require(nrow(receipt) > 0L && all(receipt$verified),
    sprintf("manifest verification failed: %s", path))
  invisible(receipt)
}

app_joint_regime_final_source_paths <- function(scientific_root, diagnostic_root) {
  final <- file.path(scientific_root, "final")
  list(
    fixture = file.path(final, "article_fixture.rds"),
    design = file.path(final, "design.rds"),
    selected = file.path(final, "selected_spec.csv"),
    vb_packet = file.path(scientific_root, "final_vb_workers", "worker_00001",
      "vb_packet.rds"),
    vb_manifest = file.path(final, "vb_final_manifest.csv"),
    fit_design = file.path(diagnostic_root, "fit_only_design.rds"),
    mcmc_plan = file.path(diagnostic_root, "frozen_mcmc_plan.csv"),
    d2_manifest = file.path(diagnostic_root, "d2_final_manifest.csv"),
    d2_decision = file.path(diagnostic_root, "d2_decision.csv"),
    d2_summary = file.path(diagnostic_root, "d2_worker_summary.csv")
  )
}

app_joint_regime_final_verify_tracked_hashes <- function(contract,
    control_root = app_path()) {
  paths <- c(
    campaign_contract = file.path(control_root, "application", "config",
      "joint_qdesn_all_scenario_operator_aligned_v1_contract.csv"),
    campaign_execution = file.path(control_root, "application", "config",
      "joint_qdesn_all_scenario_operator_aligned_v1_execution.csv"),
    mixture = file.path(control_root, "application", "R",
      "joint_qdesn_recursive_predictive_mixture.R"),
    oracle = file.path(control_root, "application", "R",
      "joint_qdesn_recursive_dgp_oracle.R"),
    score_helper = file.path(control_root, "application", "R",
      "joint_qdesn_recursive_predictive_mixture_protected_v1.R"))
  expected <- c(contract$campaign_contract_sha256,
    contract$campaign_execution_sha256, contract$mixture_sha256,
    contract$oracle_module_sha256, contract$score_helper_sha256)
  observed <- unname(vapply(paths, app_sha256_file, character(1L)))
  app_joint_regime_final_require(identical(observed, expected),
    "tracked scientific implementation hashes changed")
  data.frame(label = names(paths), path = normalizePath(paths), sha256 = observed,
    verified = TRUE, stringsAsFactors = FALSE)
}

app_joint_regime_final_verify_sources <- function(scientific_root,
    diagnostic_root, control_root = app_path()) {
  contract <- app_joint_regime_final_read_contract(control_root)
  scientific_root <- normalizePath(scientific_root, mustWork = TRUE)
  diagnostic_root <- normalizePath(diagnostic_root, mustWork = TRUE)
  paths <- app_joint_regime_final_source_paths(scientific_root, diagnostic_root)
  app_joint_regime_final_require(all(file.exists(unlist(paths))),
    "frozen source files are incomplete")
  scientific_git <- app_joint_regime_diag_git_state(scientific_root)
  diagnostic_git <- app_joint_regime_diag_git_state(diagnostic_root)
  app_joint_regime_final_require(
    identical(scientific_git$branch, contract$scientific_branch) &&
      identical(scientific_git$head, contract$scientific_head) &&
      !scientific_git$dirty,
    "scientific source worktree identity changed")
  app_joint_regime_final_require(
    identical(diagnostic_git$branch, contract$diagnostic_branch) &&
      identical(diagnostic_git$head, contract$diagnostic_head) &&
      !diagnostic_git$dirty,
    "diagnostic source worktree identity changed")
  expected <- c(contract$fixture_sha256, contract$final_design_sha256,
    contract$selected_spec_sha256, contract$vb_packet_sha256,
    contract$fit_design_sha256, contract$mcmc_plan_sha256,
    contract$d2_manifest_sha256, contract$d2_decision_sha256,
    contract$d2_summary_sha256)
  hash_paths <- paths[c("fixture", "design", "selected", "vb_packet",
    "fit_design", "mcmc_plan", "d2_manifest", "d2_decision", "d2_summary")]
  observed <- unname(vapply(hash_paths, app_sha256_file, character(1L)))
  app_joint_regime_final_require(identical(observed, expected),
    "frozen source hashes changed")
  app_joint_regime_final_verify_manifest(diagnostic_root, "d2_final_manifest.csv")
  d2 <- app_read_csv(paths$d2_decision)
  app_joint_regime_final_require(nrow(d2) == 1L &&
    d2$status[[1L]] == "D2_FUNCTIONAL_PASS_SCALAR_REVIEW_FULL_PLAN_READY" &&
    app_as_bool_vec(d2$full_plan_ready)[[1L]] &&
    d2$reusable_frozen_plan_workers[[1L]] == contract$reused_workers &&
    d2$remaining_frozen_plan_workers[[1L]] == contract$remaining_workers &&
    !app_as_bool_vec(d2$protected_scores_computed)[[1L]],
    "D2 did not authorize the frozen full plan")
  list(contract = contract, paths = paths, scientific_git = scientific_git,
    diagnostic_git = diagnostic_git,
    tracked = app_joint_regime_final_verify_tracked_hashes(contract, control_root))
}

app_joint_regime_final_copy_file <- function(source, target) {
  app_joint_regime_final_require(!file.exists(target),
    sprintf("refusing to overwrite %s", target))
  app_ensure_dir(dirname(target))
  app_joint_regime_final_require(file.copy(source, target, overwrite = FALSE),
    sprintf("could not copy %s", source))
  app_joint_regime_final_require(
    identical(app_sha256_file(source), app_sha256_file(target)),
    sprintf("localized copy differs for %s", basename(source)))
  normalizePath(target, mustWork = TRUE)
}

app_joint_regime_final_copy_worker <- function(source, target) {
  app_joint_regime_final_require(dir.exists(source) && !dir.exists(target),
    "reused worker source or destination is invalid")
  tmp <- paste0(target, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE)
  app_ensure_dir(tmp)
  files <- list.files(source, all.files = TRUE, no.. = TRUE, full.names = TRUE)
  app_joint_regime_final_require(length(files) > 0L &&
    all(file.copy(files, tmp, recursive = TRUE, copy.mode = TRUE,
      copy.date = TRUE)), "could not localize reused worker")
  app_joint_regime_final_verify_manifest(tmp, "artifact_manifest.csv")
  app_joint_regime_final_require(file.exists(file.path(tmp, "DONE")),
    "reused worker lacks DONE marker")
  app_ensure_dir(dirname(target))
  app_joint_regime_final_require(file.rename(tmp, target),
    "could not publish localized reused worker")
  invisible(target)
}

app_joint_regime_final_freeze_plan <- function(runtime_root, name, plan) {
  path <- file.path(runtime_root, paste0(name, ".csv"))
  receipt <- paste0(path, ".sha256")
  app_joint_regime_final_require(!file.exists(path) && !file.exists(receipt),
    sprintf("%s already exists", name))
  app_write_csv(plan, path)
  writeLines(app_sha256_file(path), receipt)
  c(plan = path, hash = receipt)
}

app_joint_regime_final_verify_plan <- function(runtime_root, name) {
  path <- file.path(runtime_root, paste0(name, ".csv"))
  receipt <- paste0(path, ".sha256")
  app_joint_regime_final_require(file.exists(path) && file.exists(receipt) &&
    identical(trimws(readLines(receipt, warn = FALSE)[[1L]]),
      app_sha256_file(path)), sprintf("%s receipt failed", name))
  invisible(path)
}

app_joint_regime_final_prepare <- function(scientific_root, diagnostic_root,
    runtime_root, control_root = app_path()) {
  source <- app_joint_regime_final_verify_sources(scientific_root,
    diagnostic_root, control_root)
  contract <- source$contract
  if (dir.exists(runtime_root) && length(list.files(runtime_root, all.files = TRUE,
      no.. = TRUE))) stop("Final runtime root must be new and empty.", call. = FALSE)
  app_ensure_dir(runtime_root)
  runtime_root <- normalizePath(runtime_root, mustWork = TRUE)
  localized <- c(
    frozen_contract = app_joint_regime_final_copy_file(contract$path,
      file.path(runtime_root, "frozen_contract.csv")),
    fixture = app_joint_regime_final_copy_file(source$paths$fixture,
      file.path(runtime_root, "article_fixture.rds")),
    design = app_joint_regime_final_copy_file(source$paths$design,
      file.path(runtime_root, "design.rds")),
    selected = app_joint_regime_final_copy_file(source$paths$selected,
      file.path(runtime_root, "selected_spec.csv")),
    vb_packet = app_joint_regime_final_copy_file(source$paths$vb_packet,
      file.path(runtime_root, "vb_packet.rds")),
    fit_design = app_joint_regime_final_copy_file(source$paths$fit_design,
      file.path(runtime_root, "fit_only_design.rds")),
    mcmc_plan = app_joint_regime_final_copy_file(source$paths$mcmc_plan,
      file.path(runtime_root, "mcmc_plan.csv")))
  full_plan <- app_read_csv(localized[["mcmc_plan"]])
  app_joint_regime_final_require(nrow(full_plan) == 12L &&
    all(table(full_plan$model_id) == contract$chains) &&
    setequal(full_plan$model_id, contract$model_ids),
    "frozen MCMC plan cardinality changed")
  d2_summary <- app_read_csv(source$paths$d2_summary)
  app_joint_regime_final_require(nrow(d2_summary) == contract$reused_workers &&
    !anyDuplicated(d2_summary$source_worker_id),
    "D2 reuse map is malformed")
  app_ensure_dir(file.path(runtime_root, "mcmc_workers"))
  reuse_rows <- vector("list", nrow(d2_summary))
  for (i in seq_len(nrow(d2_summary))) {
    source_id <- as.integer(d2_summary$diagnostic_worker_id[[i]])
    worker_id <- as.integer(d2_summary$source_worker_id[[i]])
    source_dir <- app_joint_regime_diag_worker_dir(diagnostic_root, "d2", source_id)
    target_dir <- app_joint_regime_final_worker_dir(runtime_root, "mcmc", worker_id)
    app_joint_regime_final_copy_worker(source_dir, target_dir)
    reuse_rows[[i]] <- data.frame(worker_id = worker_id,
      source_diagnostic_worker_id = source_id,
      source_directory = normalizePath(source_dir),
      destination_directory = normalizePath(target_dir),
      source_manifest_sha256 = app_sha256_file(file.path(source_dir,
        "artifact_manifest.csv")),
      destination_manifest_sha256 = app_sha256_file(file.path(target_dir,
        "artifact_manifest.csv")), reused_without_refit = TRUE,
      stringsAsFactors = FALSE)
  }
  reuse <- app_bind_rows_fill(reuse_rows)
  remaining <- full_plan[!full_plan$worker_id %in% reuse$worker_id, , drop = FALSE]
  remaining$start_policy <- "vb_exact"
  app_joint_regime_final_require(nrow(remaining) == contract$remaining_workers &&
    all(remaining$likelihood_family == "AL") &&
    setequal(remaining$worker_id, c(2L, 3L, 5L, 6L)),
    "remaining MCMC scope is not the four missing AL chains")
  remaining_plan <- app_joint_regime_final_freeze_plan(runtime_root,
    "remaining_mcmc_plan", remaining)
  oracle_plan <- data.frame(worker_id = seq_len(contract$oracle_shards),
    scenario_id = contract$scenario_id, shard_id = seq_len(contract$oracle_shards),
    seed = as.integer(contract$oracle_seed_base +
      seq_len(contract$oracle_shards) * 1009L),
    paths = contract$oracle_paths, stringsAsFactors = FALSE)
  oracle_files <- app_joint_regime_final_freeze_plan(runtime_root,
    "oracle_plan", oracle_plan)
  score_plan <- expand.grid(model_id = contract$model_ids,
    inference_method = c("vb", "mcmc"), KEEP.OUT.ATTRS = FALSE,
    stringsAsFactors = FALSE)
  score_plan <- score_plan[order(match(score_plan$inference_method,
    c("vb", "mcmc")), match(score_plan$model_id, contract$model_ids)), , drop = FALSE]
  score_plan$worker_id <- seq_len(nrow(score_plan))
  score_plan$fit_structure <- ifelse(startsWith(score_plan$model_id,
    "independent_"), "independent", "joint")
  score_plan$likelihood_family <- ifelse(grepl("exqdesn", score_plan$model_id),
    "exAL", "AL")
  score_plan$draw_seed <- as.integer(2026128000L + score_plan$worker_id * 1009L)
  score_plan$uniform_seed <- as.integer(2026129000L + score_plan$worker_id * 1009L)
  score_plan$product_seed <- contract$product_seed
  score_files <- app_joint_regime_final_freeze_plan(runtime_root,
    "score_plan", score_plan)
  app_ensure_dir(file.path(runtime_root, "oracle_workers"))
  app_ensure_dir(file.path(runtime_root, "score_workers"))
  reuse_path <- app_write_csv(reuse, file.path(runtime_root,
    "mcmc_reuse_registry.csv"))
  tracked_path <- app_write_csv(source$tracked, file.path(runtime_root,
    "tracked_source_hash_audit.csv"))
  binding <- data.frame(
    scientific_root = normalizePath(scientific_root),
    scientific_branch = source$scientific_git$branch,
    scientific_head = source$scientific_git$head,
    diagnostic_root = normalizePath(diagnostic_root),
    diagnostic_branch = source$diagnostic_git$branch,
    diagnostic_head = source$diagnostic_git$head,
    reused_mcmc_workers = nrow(reuse), remaining_mcmc_workers = nrow(remaining),
    protected_evaluation_rows = contract$evaluation_rows,
    selection_reopened = FALSE, article_authority_changed = FALSE,
    stringsAsFactors = FALSE)
  binding_path <- app_write_csv(binding, file.path(runtime_root,
    "source_binding.csv"))
  readiness <- data.frame(
    status = "SELECTED_MODEL_FINAL_PACKET_PREPARED_BACKGROUND_LAUNCH_READY",
    reused_mcmc_workers = nrow(reuse), remaining_mcmc_workers = nrow(remaining),
    oracle_workers = nrow(oracle_plan), score_workers = nrow(score_plan),
    baseline_normalization_pending = contract$baseline_required,
    article_promotion_authorized = FALSE, stringsAsFactors = FALSE)
  readiness_path <- app_write_csv(readiness, file.path(runtime_root,
    "launch_readiness.csv"))
  manifest <- app_joint_shared_write_manifest(runtime_root, c(localized,
    remaining_plan = remaining_plan[["plan"]],
    remaining_plan_hash = remaining_plan[["hash"]],
    oracle_plan = oracle_files[["plan"]], oracle_plan_hash = oracle_files[["hash"]],
    score_plan = score_files[["plan"]], score_plan_hash = score_files[["hash"]],
    reuse = reuse_path, tracked = tracked_path, binding = binding_path,
    readiness = readiness_path), filename = "preparation_manifest.csv")
  app_joint_regime_final_verify_manifest(runtime_root, basename(manifest))
  readiness
}

app_joint_regime_final_run_mcmc <- function(runtime_root, worker_id,
    control_root = app_path()) {
  runtime_root <- app_joint_regime_final_root(runtime_root)
  contract <- app_joint_regime_final_read_contract(control_root)
  diagnostic_contract <- app_joint_regime_diag_read_contract(control_root)
  app_joint_regime_final_verify_plan(runtime_root, "remaining_mcmc_plan")
  plan <- app_read_csv(file.path(runtime_root, "remaining_mcmc_plan.csv"))
  row <- plan[plan$worker_id == as.integer(worker_id), , drop = FALSE]
  app_joint_regime_final_require(nrow(row) == 1L &&
    row$likelihood_family[[1L]] == "AL", "MCMC worker is not in remaining AL scope")
  out <- app_joint_regime_final_worker_dir(runtime_root, "mcmc", worker_id)
  if (file.exists(file.path(out, "DONE"))) return(invisible(out))
  tmp <- paste0(out, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE)
  app_ensure_dir(tmp)
  started <- Sys.time()
  design <- readRDS(file.path(runtime_root, "fit_only_design.rds"))
  packet <- readRDS(file.path(runtime_root, "vb_packet.rds"))
  app_joint_regime_final_require(length(design$y) == contract$fit_rows &&
    !length(design$score_local) && design$protected_rows_written == 0L,
    "remaining MCMC worker received protected rows")
  init <- app_joint_regime_diag_d2_init(packet, row, design$tau)
  initialization <- app_joint_regime_diag_initialization_contract(init, row)
  target <- app_joint_regime_diag_d2_target(row, design, packet, diagnostic_contract)
  sampler <- app_joint_regime_diag_d2_sampler(row)
  captured <- tryCatch(app_joint_sw_capture_warnings(function() {
    app_joint_regime_diag_d2_fit(row, design, packet, init, diagnostic_contract)
  }), error = identity)
  if (inherits(captured, "error")) {
    app_ensure_dir(out)
    app_write_csv(cbind(row, data.frame(error_message = conditionMessage(captured),
      stringsAsFactors = FALSE)), file.path(out, "failure.csv"))
    writeLines("failed", file.path(out, "FAILED"))
    unlink(tmp, recursive = TRUE, force = TRUE)
    stop(conditionMessage(captured), call. = FALSE)
  }
  fit <- captured$value
  draws <- app_joint_article_draw_frame(fit)
  expected_keep <- as.integer((row$n_iter[[1L]] - row$burn[[1L]]) /
    row$thin[[1L]])
  app_joint_regime_final_require(nrow(draws) == expected_keep &&
    all(is.finite(as.matrix(draws[, -1L, drop = FALSE]))),
    "remaining MCMC draws violate the frozen budget")
  functional <- app_joint_regime_diag_fit_functionals(fit, design)
  crossing <- app_joint_qdesn_apply_monotone_contract(functional$qhat_mean,
    design$tau)
  summary <- cbind(row, data.frame(source_worker_id = row$worker_id,
    diagnostic_worker_id = NA_integer_, retained_draws = nrow(draws),
    finite_draws = TRUE, observed_inference_method_id = "AL_MCMC",
    sigma_support = "(0,Inf)",
    sigma_update_id = "direct_inverse_gamma_unbounded_v1",
    complete_posterior_target_sha256 = target$hash,
    effective_sampler_control_sha256 = sampler$hash,
    initialization_contract_sha256 = initialization$hash,
    fit_raw_crossing_pairs = sum(crossing$raw_crossing$n_crossing_pairs),
    fit_contract_crossing_pairs = sum(crossing$contract_crossing$n_crossing_pairs),
    precision_repair_count = as.integer(fit$precision_repair_count %||% 0L),
    warning_count = length(captured$warnings), beta_updated_every_sweep = TRUE,
    protected_rows_loaded = 0L, protected_scores_computed = FALSE,
    runtime_seconds = as.numeric(difftime(Sys.time(), started, units = "secs")),
    stringsAsFactors = FALSE))
  warnings <- data.frame(warning_index = seq_along(captured$warnings),
    warning_message = as.character(captured$warnings), stringsAsFactors = FALSE)
  draws_path <- file.path(tmp, "posterior_draws.csv.gz")
  functional_path <- file.path(tmp, "fit_functional_draws.csv.gz")
  qhat_path <- file.path(tmp, "posterior_mean_qhat.rds")
  precision_path <- file.path(tmp, "precision_diagnostics.rds")
  app_joint_article_write_gzip_csv(draws, draws_path)
  app_joint_article_write_gzip_csv(functional$draws, functional_path)
  saveRDS(functional$qhat_mean, qhat_path, version = 3L, compress = "xz")
  saveRDS(fit$precision_repair_diagnostics %||% data.frame(), precision_path,
    version = 3L, compress = "xz")
  files <- c(posterior_draws = draws_path, functional_draws = functional_path,
    qhat = qhat_path, summary = app_write_csv(summary, file.path(tmp, "summary.csv")),
    target = app_write_csv(target$fields,
      file.path(tmp, "complete_posterior_target_contract.csv")),
    sampler = app_write_csv(sampler$fields,
      file.path(tmp, "effective_sampler_control_contract.csv")),
    initialization = app_write_csv(initialization$fields,
      file.path(tmp, "initialization_contract.csv")),
    warnings = app_write_csv(warnings, file.path(tmp, "warnings.csv")),
    precision = precision_path)
  app_joint_regime_diag_seal_worker(tmp, out, files)
}

app_joint_regime_final_read_mcmc_worker <- function(runtime_root, worker_id) {
  worker <- app_joint_regime_final_worker_dir(runtime_root, "mcmc", worker_id)
  app_joint_regime_final_verify_manifest(worker, "artifact_manifest.csv")
  app_joint_regime_final_require(file.exists(file.path(worker, "DONE")),
    sprintf("MCMC worker %d is incomplete", worker_id))
  list(summary = app_read_csv(file.path(worker, "summary.csv")),
    draws = app_read_csv(file.path(worker, "posterior_draws.csv.gz")),
    functional = app_read_csv(file.path(worker, "fit_functional_draws.csv.gz")),
    qhat = readRDS(file.path(worker, "posterior_mean_qhat.rds")))
}

app_joint_regime_final_finalize_mcmc <- function(runtime_root,
    control_root = app_path()) {
  runtime_root <- app_joint_regime_final_root(runtime_root)
  contract <- app_joint_regime_final_read_contract(control_root)
  plan <- app_read_csv(file.path(runtime_root, "mcmc_plan.csv"))
  workers <- lapply(plan$worker_id,
    function(id) app_joint_regime_final_read_mcmc_worker(runtime_root, id))
  summary <- app_bind_rows_fill(lapply(workers, `[[`, "summary"))
  app_joint_regime_final_require(nrow(summary) == 12L &&
    all(app_as_bool_vec(summary$finite_draws)) &&
    all(app_as_bool_vec(summary$beta_updated_every_sweep)) &&
    all(summary$fit_contract_crossing_pairs == 0L) &&
    all(summary$protected_rows_loaded == 0L) &&
    !any(app_as_bool_vec(summary$protected_scores_computed)) &&
    all(summary$sigma_support == contract$al_sigma_support),
    "full MCMC scientific hard gate failed")
  identities <- functional <- list()
  for (model_id in contract$model_ids) {
    idx <- which(summary$model_id == model_id)
    app_joint_regime_final_require(length(idx) == contract$chains &&
      length(unique(summary$complete_posterior_target_sha256[idx])) == 1L &&
      length(unique(summary$effective_sampler_control_sha256[idx])) == 1L &&
      length(unique(summary$initialization_contract_sha256[idx])) == contract$chains,
      sprintf("target, kernel, or initialization identity failed for %s", model_id))
    if (grepl("exqdesn", model_id)) {
      app_joint_regime_final_require(all(
        summary$observed_inference_method_id[idx] == contract$exal_method),
        sprintf("%s did not use exact M0", model_id))
    } else {
      app_joint_regime_final_require(all(summary$sigma_update_id[idx] ==
        "direct_inverse_gamma_unbounded_v1"),
        sprintf("%s did not use corrected AL scale update", model_id))
    }
    fframes <- lapply(workers[idx], `[[`, "functional")
    diagnostic <- app_joint_regime_diag_functional_rows(fframes,
      summary$cell_id[idx[[1L]]])
    diagnostic$model_id <- model_id
    functional[[length(functional) + 1L]] <- diagnostic
    identities[[length(identities) + 1L]] <- data.frame(model_id = model_id,
      chains = length(idx), retained_draws = sum(summary$retained_draws[idx]),
      complete_posterior_target_sha256 =
        unique(summary$complete_posterior_target_sha256[idx]),
      effective_sampler_control_sha256 =
        unique(summary$effective_sampler_control_sha256[idx]),
      distinct_initialization_contracts =
        length(unique(summary$initialization_contract_sha256[idx])),
      exact_m0 = grepl("exqdesn", model_id), verified = TRUE,
      stringsAsFactors = FALSE)
  }
  functional <- app_bind_rows_fill(functional)
  identities <- app_bind_rows_fill(identities)
  functional_review <- any((is.finite(functional$rank_rhat) &
      functional$rank_rhat > 1.25) |
    (is.finite(functional$folded_rhat) & functional$folded_rhat > 1.25) |
    (is.finite(functional$tail_ess) & functional$tail_ess < 50))
  summary_path <- app_write_csv(summary, file.path(runtime_root,
    "mcmc_worker_summary.csv"))
  identity_path <- app_write_csv(identities, file.path(runtime_root,
    "mcmc_chain_identity_audit.csv"))
  functional_path <- app_write_csv(functional, file.path(runtime_root,
    "mcmc_fit_functional_diagnostics.csv"))
  decision <- data.frame(status = "FULL_MCMC_COMPLETE_SCORE_READY",
    workers = nrow(summary), reused_workers = contract$reused_workers,
    newly_computed_workers = contract$remaining_workers,
    functional_review = functional_review,
    scalar_mixing_is_hard_gate = contract$scalar_hard,
    protected_scores_computed = FALSE, stringsAsFactors = FALSE)
  decision_path <- app_write_csv(decision, file.path(runtime_root,
    "mcmc_decision.csv"))
  manifest <- app_joint_shared_write_manifest(runtime_root, c(summary = summary_path,
    identities = identity_path, functional = functional_path,
    decision = decision_path), filename = "mcmc_final_manifest.csv")
  app_joint_regime_final_verify_manifest(runtime_root, basename(manifest))
  decision
}

app_joint_regime_final_run_oracle <- function(runtime_root, worker_id,
    control_root = app_path()) {
  runtime_root <- app_joint_regime_final_root(runtime_root)
  contract <- app_joint_regime_final_read_contract(control_root)
  app_joint_regime_final_verify_plan(runtime_root, "oracle_plan")
  plan <- app_read_csv(file.path(runtime_root, "oracle_plan.csv"))
  row <- plan[plan$worker_id == as.integer(worker_id), , drop = FALSE]
  app_joint_regime_final_require(nrow(row) == 1L, "oracle worker is not unique")
  out <- app_joint_regime_final_worker_dir(runtime_root, "oracle", worker_id)
  if (file.exists(file.path(out, "DONE"))) return(invisible(out))
  tmp <- paste0(out, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE)
  app_ensure_dir(tmp)
  fixture <- readRDS(file.path(runtime_root, "article_fixture.rds"))
  design <- readRDS(file.path(runtime_root, "design.rds"))
  shard <- app_joint_recursive_dgp_shard(fixture, design$forecast_map,
    as.integer(row$paths[[1L]]), as.integer(row$seed[[1L]]))
  shard_path <- file.path(tmp, "oracle_shard.rds")
  saveRDS(shard, shard_path, version = 3L, compress = "xz")
  summary <- data.frame(worker_id = worker_id, scenario_id = contract$scenario_id,
    shard_id = row$shard_id, seed = row$seed, n_paths = shard$n_paths,
    rows = ncol(shard$response), finite = all(is.finite(shard$response)),
    stringsAsFactors = FALSE)
  app_joint_regime_diag_seal_worker(tmp, out, c(oracle_shard = shard_path,
    summary = app_write_csv(summary, file.path(tmp, "summary.csv"))))
}

app_joint_regime_final_finalize_oracle <- function(runtime_root,
    control_root = app_path()) {
  runtime_root <- app_joint_regime_final_root(runtime_root)
  contract <- app_joint_regime_final_read_contract(control_root)
  plan <- app_read_csv(file.path(runtime_root, "oracle_plan.csv"))
  paths <- vapply(plan$worker_id, function(id) {
    worker <- app_joint_regime_final_worker_dir(runtime_root, "oracle", id)
    app_joint_regime_final_verify_manifest(worker, "artifact_manifest.csv")
    app_joint_regime_final_require(file.exists(file.path(worker, "DONE")),
      sprintf("oracle worker %d is incomplete", id))
    file.path(worker, "oracle_shard.rds")
  }, character(1L))
  fixture <- readRDS(file.path(runtime_root, "article_fixture.rds"))
  oracle <- app_joint_recursive_combine_oracle_shards(paths, fixture,
    contract$tau, contract$weights, contract$oracle_h1_tolerance,
    contract$oracle_split_tolerance)
  app_joint_regime_final_require(oracle$diagnostics$status[[1L]] == "pass",
    "final DGP oracle precision gate failed")
  design <- readRDS(file.path(runtime_root, "design.rds"))
  oracle <- app_joint_qmix_align_oracle(oracle, fixture, design$forecast_map)
  oracle_path <- file.path(runtime_root, "oracle_bank.rds")
  saveRDS(oracle, oracle_path, version = 3L, compress = "xz")
  diagnostic_path <- app_write_csv(oracle$diagnostics,
    file.path(runtime_root, "oracle_diagnostics.csv"))
  decision <- data.frame(status = "DGP_ORACLE_COMPLETE_SCORE_READY",
    shards = nrow(plan), paths = oracle$n_paths,
    evaluation_rows = nrow(design$forecast_map), stringsAsFactors = FALSE)
  decision_path <- app_write_csv(decision, file.path(runtime_root,
    "oracle_decision.csv"))
  manifest <- app_joint_shared_write_manifest(runtime_root, c(oracle = oracle_path,
    diagnostics = diagnostic_path, decision = decision_path),
    filename = "oracle_final_manifest.csv")
  app_joint_regime_final_verify_manifest(runtime_root, basename(manifest))
  decision
}

app_joint_regime_final_vb_draws <- function(packet, model_id, contract, seed) {
  app_joint_swscore_vb_draws(packet, model_id, contract$posterior_draws, seed)
}

app_joint_regime_final_mcmc_draws <- function(runtime_root, model_id,
    contract, product_seed) {
  plan <- app_read_csv(file.path(runtime_root, "mcmc_plan.csv"))
  jobs <- plan[plan$model_id == model_id, , drop = FALSE]
  jobs <- jobs[order(jobs$chain_id), , drop = FALSE]
  app_joint_regime_final_require(nrow(jobs) == contract$chains &&
    contract$posterior_draws %% contract$chains == 0L,
    "MCMC score draw allocation is malformed")
  per_chain <- contract$posterior_draws %/% contract$chains
  design <- readRDS(file.path(runtime_root, "design.rds"))
  blocks <- lapply(seq_len(nrow(jobs)), function(i) {
    worker <- app_joint_regime_final_worker_dir(runtime_root, "mcmc",
      jobs$worker_id[[i]])
    app_joint_regime_final_verify_manifest(worker, "artifact_manifest.csv")
    draws <- app_read_csv(file.path(worker, "posterior_draws.csv.gz"))
    selected <- app_joint_qdesn_postscore_even_indices(nrow(draws), per_chain)
    beta <- app_joint_recursive_select_block(draws, "beta")[selected, , drop = FALSE]
    alpha <- app_joint_recursive_select_block(draws, "alpha")[selected, , drop = FALSE]
    if (startsWith(model_id, "independent_")) {
      coupled <- app_joint_recursive_couple_independent(beta, alpha,
        ncol(design$Z), product_seed + 1009L * i)
      beta <- coupled$beta
      alpha <- coupled$alpha
    }
    list(beta = beta, alpha = alpha,
      chain_id = rep(jobs$chain_id[[i]], nrow(beta)),
      source_draw_index = selected)
  })
  list(beta = do.call(rbind, lapply(blocks, `[[`, "beta")),
    alpha = do.call(rbind, lapply(blocks, `[[`, "alpha")),
    chain_id = unlist(lapply(blocks, `[[`, "chain_id"), use.names = FALSE),
    source_draw_index = unlist(lapply(blocks, `[[`, "source_draw_index"),
      use.names = FALSE))
}

app_joint_regime_final_fit_draw_metrics <- function(design, beta, alpha, tau) {
  p <- ncol(design$Z)
  K <- length(tau)
  Z <- design$Z[design$train_local, , drop = FALSE]
  truth <- design$true_q[design$train_local, , drop = FALSE]
  rows <- lapply(seq_len(nrow(beta)), function(s) {
    q <- matrix(NA_real_, nrow = nrow(Z), ncol = K)
    for (k in seq_len(K)) {
      cols <- ((k - 1L) * p + 1L):(k * p)
      q[, k] <- as.numeric(Z %*% beta[s, cols]) + alpha[s, k]
    }
    contracted <- app_joint_qdesn_apply_monotone_contract(q, tau)
    error <- contracted$qhat_contract - truth
    data.frame(draw_index = s, fit_mae = mean(abs(error)),
      fit_rmse = sqrt(mean(error^2)),
      fit_raw_crossing_pairs = sum(contracted$raw_crossing$n_crossing_pairs),
      fit_contract_crossing_pairs =
        sum(contracted$contract_crossing$n_crossing_pairs),
      stringsAsFactors = FALSE)
  })
  app_bind_rows_fill(rows)
}

app_joint_regime_final_run_score <- function(runtime_root, worker_id,
    control_root = app_path()) {
  runtime_root <- app_joint_regime_final_root(runtime_root)
  contract <- app_joint_regime_final_read_contract(control_root)
  app_joint_regime_final_verify_plan(runtime_root, "score_plan")
  app_joint_regime_final_verify_manifest(runtime_root, "mcmc_final_manifest.csv")
  app_joint_regime_final_verify_manifest(runtime_root, "oracle_final_manifest.csv")
  plan <- app_read_csv(file.path(runtime_root, "score_plan.csv"))
  row <- plan[plan$worker_id == as.integer(worker_id), , drop = FALSE]
  app_joint_regime_final_require(nrow(row) == 1L, "score worker is not unique")
  out <- app_joint_regime_final_worker_dir(runtime_root, "score", worker_id)
  if (file.exists(file.path(out, "DONE"))) return(invisible(out))
  tmp <- paste0(out, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE)
  app_ensure_dir(tmp)
  design <- readRDS(file.path(runtime_root, "design.rds"))
  fixture <- readRDS(file.path(runtime_root, "article_fixture.rds"))
  selected <- app_read_csv(file.path(runtime_root, "selected_spec.csv"))
  oracle <- readRDS(file.path(runtime_root, "oracle_bank.rds"))
  packet <- readRDS(file.path(runtime_root, "vb_packet.rds"))
  draws <- if (row$inference_method[[1L]] == "vb") {
    app_joint_regime_final_vb_draws(packet, row$model_id[[1L]], contract,
      row$draw_seed[[1L]])
  } else {
    app_joint_regime_final_mcmc_draws(runtime_root, row$model_id[[1L]], contract,
      row$product_seed[[1L]])
  }
  app_joint_regime_final_require(nrow(draws$beta) == contract$posterior_draws,
    "score posterior draw count is wrong")
  set.seed(as.integer(row$uniform_seed[[1L]]))
  uniforms <- matrix(runif(contract$posterior_particles * contract$evaluation_rows),
    nrow = contract$posterior_particles)
  report_uniforms <- (seq_len(contract$report_uniform_count) - .5) /
    contract$report_uniform_count
  forecast <- app_joint_qmix_particle_forecast(design, fixture, selected,
    draws$beta, draws$alpha, uniforms, contract$inner_paths,
    contract$tail_rule, report_uniforms, contract$tail_cap)
  score_draws <- app_joint_qmix_posterior_score_draws(forecast$posterior_q,
    oracle, contract$tau, contract$weights)
  score_draws$chain_id <- draws$chain_id
  score_draws$source_draw_index <- draws$source_draw_index
  summary <- app_joint_qmixpc_score_summary(score_draws,
    contract$forecast_operator)
  canonical <- app_joint_qmix_action_metrics(forecast$canonical_q, oracle,
    contract$tau, contract$weights)
  names(canonical) <- paste0("canonical_", names(canonical))
  summary <- cbind(summary, canonical)
  fit_draws <- app_joint_regime_final_fit_draw_metrics(design, draws$beta,
    draws$alpha, contract$tau)
  fit_interval <- stats::quantile(fit_draws$fit_mae, c(.025, .5, .975),
    names = FALSE)
  summary$posterior_fit_mae_mean <- mean(fit_draws$fit_mae)
  summary$posterior_fit_mae_median <- fit_interval[[2L]]
  summary$posterior_fit_mae_lower <- fit_interval[[1L]]
  summary$posterior_fit_mae_upper <- fit_interval[[3L]]
  summary$posterior_fit_rmse_mean <- mean(fit_draws$fit_rmse)
  summary$fit_raw_crossing_pairs_mean <- mean(fit_draws$fit_raw_crossing_pairs)
  summary$fit_contract_crossing_pairs_max <- max(fit_draws$fit_contract_crossing_pairs)
  summary$worker_id <- worker_id
  summary$scenario_id <- contract$scenario_id
  summary$model_id <- row$model_id
  summary$fit_structure <- row$fit_structure
  summary$likelihood_family <- row$likelihood_family
  summary$inference_method <- row$inference_method
  summary$draw_coupling <- if (row$fit_structure == "joint")
    "native_joint_rows" else "frozen_product_posterior_per_tau"
  summary$score_rank_rhat <- NA_real_
  summary$quantile_functional_max_rhat <- NA_real_
  functionals <- data.frame()
  if (row$inference_method[[1L]] == "mcmc") {
    split_score <- split(score_draws$origin_marginal_dgp_integrated_acrps,
      score_draws$chain_id)
    score_diag <- app_joint_exqdesn_modern_diagnostics(do.call(cbind, split_score))
    summary$score_rank_rhat <- score_diag$rank_rhat
    functionals <- app_joint_qmixpc_functional_diagnostics(
      forecast$posterior_q, draws$chain_id, contract$tau,
      contract$forecast_operator)
    summary$quantile_functional_max_rhat <- max(functionals$rank_rhat,
      functionals$folded_rhat)
  }
  summary$functional_review <- row$inference_method[[1L]] == "mcmc" &&
    (summary$score_rank_rhat > 1.25 ||
      summary$quantile_functional_max_rhat > 1.25)
  summary$tail_cap_count <- forecast$diagnostics$tail_cap_count
  summary$state_saturation_fraction <-
    forecast$diagnostics$state_saturation_fraction
  context <- list(design = design, oracle = oracle)
  paths <- app_joint_qmixpc_long_paths(forecast$canonical_q, context,
    contract$forecast_operator)
  paths$model_id <- row$model_id
  paths$inference_method <- row$inference_method
  score_path <- file.path(tmp, "posterior_score_draws.csv.gz")
  fit_path <- file.path(tmp, "posterior_fit_draws.csv.gz")
  paths_path <- file.path(tmp, "forecast_paths.csv.gz")
  app_joint_article_write_gzip_csv(score_draws, score_path)
  app_joint_article_write_gzip_csv(fit_draws, fit_path)
  app_joint_article_write_gzip_csv(paths, paths_path)
  posterior_q_path <- file.path(tmp, "posterior_quantile_action.rds")
  saveRDS(forecast$posterior_q, posterior_q_path, version = 3L, compress = "xz")
  files <- c(summary = app_write_csv(summary, file.path(tmp, "summary.csv")),
    posterior_scores = score_path, posterior_fit = fit_path,
    forecast_paths = paths_path, posterior_quantiles = posterior_q_path,
    forecast_diagnostics = app_write_csv(forecast$diagnostics,
      file.path(tmp, "forecast_diagnostics.csv")),
    functional_diagnostics = app_write_csv(functionals,
      file.path(tmp, "functional_diagnostics.csv")))
  app_joint_regime_diag_seal_worker(tmp, out, files)
}

app_joint_regime_final_finalize_score <- function(runtime_root,
    control_root = app_path()) {
  runtime_root <- app_joint_regime_final_root(runtime_root)
  contract <- app_joint_regime_final_read_contract(control_root)
  plan <- app_read_csv(file.path(runtime_root, "score_plan.csv"))
  summaries <- lapply(plan$worker_id, function(id) {
    worker <- app_joint_regime_final_worker_dir(runtime_root, "score", id)
    app_joint_regime_final_verify_manifest(worker, "artifact_manifest.csv")
    app_joint_regime_final_require(file.exists(file.path(worker, "DONE")),
      sprintf("score worker %d is incomplete", id))
    app_read_csv(file.path(worker, "summary.csv"))
  })
  summary <- app_bind_rows_fill(summaries)
  app_joint_regime_final_require(nrow(summary) == 8L &&
    !anyDuplicated(summary[, c("model_id", "inference_method")]) &&
    all(is.finite(summary$posterior_score_mean)) &&
    all(summary$canonical_contract_crossing_pairs == 0L),
    "final selected-model score packet failed")
  contrasts <- app_bind_rows_fill(lapply(c("vb", "mcmc"), function(method) {
    app_bind_rows_fill(lapply(c("AL", "exAL"), function(family) {
      rows <- summary[summary$inference_method == method &
        summary$likelihood_family == family, , drop = FALSE]
      joint <- rows[rows$fit_structure == "joint", , drop = FALSE]
      independent <- rows[rows$fit_structure == "independent", , drop = FALSE]
      data.frame(inference_method = method, likelihood_family = family,
        joint_score = joint$posterior_score_mean,
        independent_score = independent$posterior_score_mean,
        joint_minus_independent = joint$posterior_score_mean -
          independent$posterior_score_mean,
        marginal_intervals_overlap = max(joint$posterior_score_lower,
          independent$posterior_score_lower) <= min(joint$posterior_score_upper,
          independent$posterior_score_upper), stringsAsFactors = FALSE)
    }))
  }))
  winners <- app_bind_rows_fill(lapply(c("vb", "mcmc"), function(method) {
    rows <- summary[summary$inference_method == method, , drop = FALSE]
    rows <- rows[order(rows$posterior_score_mean), , drop = FALSE]
    data.frame(inference_method = method, model_id = rows$model_id[[1L]],
      posterior_score_mean = rows$posterior_score_mean[[1L]],
      descriptive_only = TRUE, stringsAsFactors = FALSE)
  }))
  summary_path <- app_write_csv(summary, file.path(runtime_root,
    "final_score_summary.csv"))
  contrast_path <- app_write_csv(contrasts, file.path(runtime_root,
    "joint_independent_contrasts.csv"))
  winner_path <- app_write_csv(winners, file.path(runtime_root,
    "descriptive_winners.csv"))
  decision <- data.frame(
    status = "SELECTED_MODEL_FINAL_SCORE_COMPLETE_BASELINE_NORMALIZATION_PENDING",
    score_cells = nrow(summary), mcmc_cells = sum(summary$inference_method == "mcmc"),
    vb_cells = sum(summary$inference_method == "vb"),
    baseline_normalization_pending = contract$baseline_required,
    scenario_promotion_authorized = FALSE,
    article_promotion_authorized = FALSE, stringsAsFactors = FALSE)
  decision_path <- app_write_csv(decision, file.path(runtime_root,
    "final_decision.csv"))
  status_path <- file.path(runtime_root, "FINAL_STATUS.txt")
  writeLines(decision$status[[1L]], status_path)
  manifest <- app_joint_shared_write_manifest(runtime_root, c(summary = summary_path,
    contrasts = contrast_path, winners = winner_path, decision = decision_path,
    status = status_path), filename = "score_final_manifest.csv")
  app_joint_regime_final_verify_manifest(runtime_root, basename(manifest))
  decision
}

app_joint_regime_final_model_label <- function(model_id) {
  labels <- c(independent_qdesn_rhs = "Independent AL",
    joint_qdesn_rhs = "Joint AL",
    independent_exqdesn_rhs = "Independent exAL",
    joint_exqdesn_rhs = "Joint exAL")
  unname(labels[[model_id]])
}

app_joint_regime_final_fit_qhat <- function(packet, design, model_id) {
  init <- app_joint_swcf_packet_init(packet, model_id)
  q <- app_joint_qdesn_predict_fit(list(beta_mean = init$beta_mean,
    alpha_mean = init$alpha_mean),
    design$Z[design$train_local, , drop = FALSE], design$tau)
  app_joint_qdesn_apply_monotone_contract(q, design$tau)$qhat_contract
}

app_joint_regime_final_plot_fit_page <- function(time, y, truth, estimates,
    title, tau) {
  colors <- c("#0072B2", "#56B4E9", "#009E73", "#222222",
    "#E69F00", "#D55E00", "#CC79A7")
  old <- par(mfrow = c(2, 2), mar = c(3.2, 3.5, 3.2, 1), oma = c(0, 0, 2, 0),
    family = "sans")
  on.exit(par(old), add = TRUE)
  for (model_id in names(estimates)) {
    q <- estimates[[model_id]]
    range_y <- range(c(y, truth, q), finite = TRUE)
    plot(time, y, type = "l", col = "#B8B8B8", lwd = .8,
      xlab = "Time", ylab = "Response", ylim = range_y,
      main = app_joint_regime_final_model_label(model_id))
    for (k in seq_along(tau)) {
      lines(time, truth[, k], col = colors[[k]], lwd = 1.3, lty = 2)
      lines(time, q[, k], col = colors[[k]], lwd = 1.2)
    }
    legend("topleft", legend = c("Observed", "True quantiles", "Estimated quantiles"),
      col = c("#B8B8B8", "#333333", "#333333"), lty = c(1, 2, 1),
      lwd = c(.8, 1.3, 1.2), bty = "n", cex = .72)
  }
  mtext(title, outer = TRUE, cex = 1.05, font = 2)
}

app_joint_regime_final_render_preliminary_atlas <- function(scientific_root,
    diagnostic_root, output_path, control_root = app_path()) {
  source <- app_joint_regime_final_verify_sources(scientific_root,
    diagnostic_root, control_root)
  design <- readRDS(source$paths$design)
  fixture <- readRDS(source$paths$fixture)
  packet <- readRDS(source$paths$vb_packet)
  contract <- source$contract
  train <- design$train_local
  time <- design$row_meta$full_time_index[train]
  y <- design$y[train]
  truth <- design$true_q[train, , drop = FALSE]
  vb <- setNames(lapply(contract$model_ids,
    function(id) app_joint_regime_final_fit_qhat(packet, design, id)),
    contract$model_ids)
  d2 <- app_read_csv(source$paths$d2_summary)
  mcmc <- setNames(lapply(contract$model_ids, function(id) {
    rows <- d2[d2$model_id == id, , drop = FALSE]
    q <- lapply(rows$diagnostic_worker_id, function(worker_id)
      readRDS(file.path(diagnostic_root, "d2_workers",
        sprintf("worker_%04d", as.integer(worker_id)), "posterior_mean_qhat.rds")))
    Reduce(`+`, q) / length(q)
  }), contract$model_ids)
  windows <- list(Early = seq_len(120L),
    Middle = seq.int(floor(length(train) / 2) - 59L,
      floor(length(train) / 2) + 60L),
    Late = seq.int(length(train) - 119L, length(train)))
  app_ensure_dir(dirname(output_path))
  grDevices::pdf(output_path, width = 11, height = 8.5, pointsize = 9,
    family = "sans", onefile = TRUE)
  on.exit(grDevices::dev.off(), add = TRUE)
  plot.new()
  text(.5, .72, "Regime-shift preliminary diagnostic atlas", cex = 1.55, font = 2)
  text(.5, .61, "Selected 1,300-row DESN specification", cex = 1.05)
  text(.5, .50, "VB and fit-only MCMC diagnostics plus sealed internal forecasts",
    cex = 1.0)
  text(.5, .35, "Final 990-row test forecasts have not yet been scored.",
    cex = .95, col = "#8B0000")
  for (window_name in names(windows)) {
    idx <- windows[[window_name]]
    app_joint_regime_final_plot_fit_page(time[idx], y[idx], truth[idx, , drop = FALSE],
      lapply(vb, function(x) x[idx, , drop = FALSE]),
      paste("Final VB training fit:", window_name, "window"), contract$tau)
  }
  for (window_name in names(windows)) {
    idx <- windows[[window_name]]
    app_joint_regime_final_plot_fit_page(time[idx], y[idx], truth[idx, , drop = FALSE],
      lapply(mcmc, function(x) x[idx, , drop = FALSE]),
      paste("Diagnostic MCMC training fit:", window_name,
        "window (AL one-chain controls; exAL three-chain means)"), contract$tau)
  }
  s1_plan <- app_read_csv(file.path(scientific_root, "s1_worker_plan.csv"))
  replicates <- sort(unique(s1_plan$replicate_id))
  replicates <- replicates[unique(round(seq(1, length(replicates), length.out = 3L)))]
  colors <- c("#0072B2", "#222222", "#D55E00")
  for (replicate in replicates) {
    selected_row <- s1_plan[s1_plan$replicate_id == replicate &
      s1_plan$s1_model_id == "m1_rank01_scale06", , drop = FALSE]
    authority_row <- s1_plan[s1_plan$replicate_id == replicate &
      s1_plan$s1_role == "operator_normalized_authority", , drop = FALSE]
    if (nrow(selected_row) != 1L || nrow(authority_row) != 1L) next
    read_detail <- function(row) app_read_csv(file.path(scientific_root,
      "s1_workers", sprintf("worker_%05d", row$s1_worker_id[[1L]]), "detail.csv"))
    selected_detail <- read_detail(selected_row)
    authority_detail <- read_detail(authority_row)
    old <- par(mfrow = c(3, 1), mar = c(3, 3.7, 2.6, 1),
      oma = c(0, 0, 2, 0), family = "sans")
    for (origin_id in c(1L, 5L, 10L)) {
      a <- authority_detail[authority_detail$origin_index == origin_id, , drop = FALSE]
      s <- selected_detail[selected_detail$origin_index == origin_id, , drop = FALSE]
      ylim <- range(c(s$y, s[, c("true_q05", "true_q50", "true_q95")],
        s[, c("q05_contract", "q50_contract", "q95_contract")],
        a[, c("q05_contract", "q50_contract", "q95_contract")]), finite = TRUE)
      plot(s$full_time_index, s$y, type = "o", pch = 16, cex = .45,
        col = "#999999", lwd = .7, ylim = ylim, xlab = "Time", ylab = "Response",
        main = paste("Teacher-forced origin", origin_id, "with 30 recursive steps"))
      for (k in seq_along(colors)) {
        true_col <- c("true_q05", "true_q50", "true_q95")[[k]]
        fit_col <- c("q05_contract", "q50_contract", "q95_contract")[[k]]
        lines(s$full_time_index, s[[true_col]], col = colors[[k]], lty = 2, lwd = 1.4)
        lines(s$full_time_index, s[[fit_col]], col = colors[[k]], lty = 1, lwd = 1.4)
        lines(a$full_time_index, a[[fit_col]], col = colors[[k]], lty = 3, lwd = 1.1)
      }
      legend("topleft", legend = c("Observed", "True", "Selected", "Historical spec"),
        col = c("#999999", "#222222", "#222222", "#222222"),
        lty = c(1, 2, 1, 3), pch = c(16, NA, NA, NA), bty = "n", cex = .72)
    }
    mtext(paste("Internal recursive forecast validation, fixture", replicate),
      outer = TRUE, cex = 1.05, font = 2)
    par(old)
  }
  invisible(normalizePath(output_path, mustWork = TRUE))
}

app_joint_regime_final_stage_health <- function(runtime_root, stage, expected) {
  ids <- seq_len(expected)
  rows <- lapply(ids, function(id) {
    directory <- app_joint_regime_final_worker_dir(runtime_root, stage, id)
    data.frame(worker_id = id,
      status = if (file.exists(file.path(directory, "DONE")) &&
        file.exists(file.path(directory, "artifact_manifest.csv"))) "complete" else if (
          file.exists(file.path(directory, "FAILED"))) "failed" else "pending",
      stringsAsFactors = FALSE)
  })
  table <- app_bind_rows_fill(rows)
  data.frame(stage = stage, expected = expected,
    completed = sum(table$status == "complete"), failed = sum(table$status == "failed"),
    remaining = sum(table$status == "pending"), stringsAsFactors = FALSE)
}

app_joint_regime_final_status <- function(runtime_root,
    control_root = app_path()) {
  runtime_root <- app_joint_regime_final_root(runtime_root)
  contract <- app_joint_regime_final_read_contract(control_root)
  health <- app_bind_rows_fill(list(
    app_joint_regime_final_stage_health(runtime_root, "mcmc", 12L),
    app_joint_regime_final_stage_health(runtime_root, "oracle",
      contract$oracle_shards),
    app_joint_regime_final_stage_health(runtime_root, "score", 8L)))
  final <- file.path(runtime_root, "final_decision.csv")
  current <- if (file.exists(final)) app_read_csv(final)$status[[1L]] else if (
    file.exists(file.path(runtime_root, "mcmc_decision.csv")) &&
      file.exists(file.path(runtime_root, "oracle_decision.csv"))) {
    "MCMC_AND_ORACLE_COMPLETE_SCORE_READY_OR_RUNNING"
  } else "MCMC_AND_ORACLE_READY_OR_RUNNING"
  health$current_status <- current
  health
}
