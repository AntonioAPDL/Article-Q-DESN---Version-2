# Additive Nonlinear reservoir-friendly R1A preparation and provenance gates.

app_joint_nonlinear_r1a_contract_path <- function(control_root = app_path()) {
  file.path(control_root, "application", "config",
    "joint_qdesn_nonlinear_r1a_v1.csv")
}

app_joint_nonlinear_r1a_default_root <- function(control_root = app_path()) {
  file.path(control_root, "application", "cache",
    "joint_qdesn_nonlinear_r1a_v1_20261207")
}

app_joint_nonlinear_r1a_require <- function(ok, message) {
  if (!isTRUE(ok)) stop(paste("JOINT_NONLINEAR_R1A:", message), call. = FALSE)
}

app_joint_nonlinear_r1a_read_contract <- function(control_root = app_path()) {
  table <- app_read_csv(app_joint_nonlinear_r1a_contract_path(control_root))
  app_check_required_columns(table, c("section", "name", "value", "type",
    "description"), "Nonlinear reservoir-friendly R1A contract")
  app_joint_nonlinear_r1a_require(!anyDuplicated(table$name),
    "contract names must be unique")
  value <- function(name) {
    row <- table[table$name == name, , drop = FALSE]
    app_joint_nonlinear_r1a_require(nrow(row) == 1L,
      sprintf("contract field '%s' is not unique", name))
    as.character(row$value[[1L]])
  }
  numvec <- function(name) as.numeric(strsplit(value(name), ";", fixed = TRUE)[[1L]])
  intvec <- function(name) as.integer(numvec(name))
  bool <- function(name) identical(tolower(value(name)), "true")
  hash_names <- table$name[table$section == "source"]
  hashes <- stats::setNames(vapply(hash_names, value, character(1L)), hash_names)
  out <- list(
    path = app_joint_nonlinear_r1a_contract_path(control_root), table = table,
    version = value("contract_version"), run_tag = value("run_tag"),
    scenario_id = value("scenario_id"),
    source_branch = value("source_campaign_branch"),
    source_head = value("source_campaign_head"),
    predecessor_branch = value("predecessor_branch"),
    predecessor_head = value("predecessor_head"),
    predecessor_status = value("predecessor_status"),
    predecessor_next = value("predecessor_next_scenario"),
    tau = numvec("quantile_grid"), weights = numvec("trapezoidal_weights"),
    washout_rows = as.integer(value("washout_rows")),
    development_rows = as.integer(value("development_rows")),
    internal_fit_rows = as.integer(value("internal_fit_rows")),
    internal_calibration_rows = as.integer(value("internal_calibration_rows")),
    final_evaluation_rows = as.integer(value("final_evaluation_rows")),
    broad_origins = intvec("broad_origin_indices"),
    max_horizon = as.integer(value("max_horizon")),
    origin_policy = value("origin_update_policy"),
    forecast_policy = value("within_origin_policy"),
    readout_contract = value("readout_contract"),
    candidate_count = as.integer(value("candidate_count")),
    tranche_a_candidates = as.integer(value("tranche_a_candidates")),
    selector_replicates = as.integer(value("selector_replicates")),
    oracle_workers = as.integer(value("oracle_workers")),
    baseline_workers = as.integer(value("baseline_workers")),
    r1a_workers = as.integer(value("r1a_workers")),
    protected_forbidden = bool("protected_selection_forbidden"),
    article_promotion = bool("automatic_article_promotion"),
    dense_grid_forbidden = bool("dense_grid_forbidden"),
    exal_method = value("required_mcmc_method"),
    recovery_structure = value("recovery_structure"),
    recovery_tau = numvec("recovery_quantile_levels"),
    recovery_stage = value("recovery_stage"),
    scalar_mixing_hard_gate = bool("scalar_mixing_is_hard_gate"),
    hostname = value("required_hostname"),
    r_version = value("pinned_r_version"),
    maximum_workers = as.integer(value("maximum_physical_workers")),
    minimum_reserved = as.integer(value("minimum_reserved_physical_cores")),
    minimum_disk = as.numeric(value("minimum_data_free_gib")),
    minimum_memory = as.numeric(value("minimum_available_memory_gib")),
    nice_level = as.integer(value("nice_level")), hashes = hashes)
  valid <- identical(out$version, "joint_qdesn_nonlinear_r1a_v1") &&
    identical(out$scenario_id, "nonlinear_reservoir_friendly") &&
    identical(out$predecessor_next, out$scenario_id) &&
    grepl("^[0-9a-f]{40}$", out$source_head) &&
    grepl("^[0-9a-f]{40}$", out$predecessor_head) &&
    length(out$tau) == 7L && length(out$weights) == 7L &&
    abs(sum(out$weights) - .9) < 1e-12 &&
    out$washout_rows == 500L && out$development_rows == 1300L &&
    out$internal_fit_rows == 1000L && out$internal_calibration_rows == 300L &&
    out$final_evaluation_rows == 990L &&
    identical(out$broad_origins, c(1L, 5L, 10L)) && out$max_horizon == 30L &&
    identical(out$origin_policy, "teacher_forced_between_origins") &&
    identical(out$forecast_policy, "posterior_predictive_mixture") &&
    identical(out$readout_contract,
      "intercept_plus_all_reservoir_layers_no_raw_inputs") &&
    out$candidate_count == 8192L && out$tranche_a_candidates == 4096L &&
    out$selector_replicates == 3L && out$oracle_workers == 3L &&
    out$baseline_workers == 3L && out$r1a_workers == 12288L &&
    out$protected_forbidden && !out$article_promotion && out$dense_grid_forbidden &&
    identical(out$exal_method, "M0_v_collapsed_support_logit") &&
    identical(out$recovery_structure, "independent_and_joint") &&
    identical(out$recovery_tau, c(.05, .50, .95)) &&
    identical(out$recovery_stage, "post_architecture_pre_final_likelihoods") &&
    !out$scalar_mixing_hard_gate && out$maximum_workers == 15L &&
    out$minimum_reserved == 8L && all(grepl("^[0-9a-f]{64}$", out$hashes))
  app_joint_nonlinear_r1a_require(valid, "contract is malformed")
  out
}

app_joint_nonlinear_r1a_git_state <- function(path) {
  path <- normalizePath(path, mustWork = TRUE)
  run <- function(args, allow_failure = FALSE) {
    out <- suppressWarnings(system2("git", c("-C", path, args),
      stdout = TRUE, stderr = TRUE))
    status <- attr(out, "status")
    status <- if (is.null(status)) 0L else as.integer(status)
    if (!allow_failure) app_joint_nonlinear_r1a_require(status == 0L,
      paste("could not read Git state:", paste(args, collapse = " ")))
    list(out = trimws(as.character(out)), status = status)
  }
  root <- normalizePath(run(c("rev-parse", "--show-toplevel"))$out[[1L]],
    mustWork = TRUE)
  path <- root
  upstream <- run(c("rev-parse", "--abbrev-ref", "@{upstream}"), TRUE)
  sync <- if (upstream$status == 0L) run(c("rev-list", "--left-right", "--count",
    paste0(upstream$out[[1L]], "...HEAD")))$out[[1L]] else ""
  list(root = root, head = run(c("rev-parse", "HEAD"))$out[[1L]],
    branch = run(c("branch", "--show-current"))$out[[1L]],
    dirty = length(run(c("status", "--porcelain", "--untracked-files=all"))$out) > 0L,
    upstream = if (upstream$status == 0L) upstream$out[[1L]] else "",
    synchronized = identical(sync, "0\t0"))
}

app_joint_nonlinear_r1a_verify_git <- function(path, branch, head, label) {
  state <- app_joint_nonlinear_r1a_git_state(path)
  app_joint_nonlinear_r1a_require(identical(state$branch, branch) &&
    identical(state$head, head) && !state$dirty && state$synchronized,
    sprintf("%s Git branch, commit, cleanliness, or synchronization changed", label))
  data.frame(label = label, root = state$root, branch = state$branch,
    head = state$head, upstream = state$upstream, clean = !state$dirty,
    synchronized = state$synchronized, stringsAsFactors = FALSE)
}

app_joint_nonlinear_r1a_hash_audit <- function(paths, expected, source_group) {
  app_joint_nonlinear_r1a_require(length(paths) == length(expected) &&
    !is.null(names(paths)) && !anyDuplicated(names(paths)) && all(file.exists(paths)),
    sprintf("%s source inventory is incomplete", source_group))
  observed <- unname(vapply(paths, app_sha256_file, character(1L)))
  out <- data.frame(source_group = source_group, source_id = names(paths),
    path = normalizePath(unname(paths), mustWork = TRUE),
    expected_sha256 = unname(expected), observed_sha256 = observed,
    verified = observed == unname(expected), stringsAsFactors = FALSE)
  app_joint_nonlinear_r1a_require(all(out$verified),
    sprintf("%s source hashes changed", source_group))
  out
}

app_joint_nonlinear_r1a_verify_final_manifests <- function(root, manifest_paths) {
  checks <- app_bind_rows_fill(lapply(names(manifest_paths), function(label) {
    receipt <- app_joint_shared_verify_manifest(root, manifest_paths[[label]])
    data.frame(manifest = label, receipt, stringsAsFactors = FALSE,
      check.names = FALSE)
  }))
  app_joint_nonlinear_r1a_require(nrow(checks) == 12L && all(checks$verified),
    "predecessor final manifests do not verify")
  checks
}

app_joint_nonlinear_r1a_verify_sources <- function(source_root, predecessor_root,
    control_root = app_path()) {
  contract <- app_joint_nonlinear_r1a_read_contract(control_root)
  source_root <- normalizePath(source_root, mustWork = TRUE)
  predecessor_root <- normalizePath(predecessor_root, mustWork = TRUE)
  source_git <- app_joint_nonlinear_r1a_verify_git(source_root, contract$source_branch,
    contract$source_head, "generic campaign")
  predecessor_git <- app_joint_nonlinear_r1a_verify_git(predecessor_root,
    contract$predecessor_branch, contract$predecessor_head,
    "Gaussian-mixture predecessor")

  campaign_paths <- c(
    frozen_contract = file.path(source_root, "frozen_contract.csv"),
    frozen_axes = file.path(source_root, "frozen_axes.csv"),
    frozen_scenarios = file.path(source_root, "frozen_scenarios.csv"),
    frozen_baselines = file.path(source_root, "frozen_baselines.csv"),
    base_contract = file.path(source_root, "stronger_window_base_contract.csv"),
    sentinel_decision = file.path(source_root, "sentinel_decision.csv"),
    sentinel_manifest = file.path(source_root, "sentinel_manifest.csv"),
    preparation_manifest = file.path(source_root, "preparation_manifest.csv"))
  campaign_expected <- contract$hashes[c(
    "campaign_frozen_contract_sha256", "campaign_frozen_axes_sha256",
    "campaign_frozen_scenarios_sha256", "campaign_frozen_baselines_sha256",
    "campaign_base_contract_sha256", "campaign_sentinel_decision_sha256",
    "campaign_sentinel_manifest_sha256", "campaign_preparation_manifest_sha256")]
  campaign_audit <- app_joint_nonlinear_r1a_hash_audit(campaign_paths,
    campaign_expected, "generic_campaign_runtime")
  sentinel_manifest <- app_joint_shared_verify_manifest(source_root,
    campaign_paths[["sentinel_manifest"]])
  preparation_manifest <- app_joint_shared_verify_manifest(source_root,
    campaign_paths[["preparation_manifest"]])
  decision <- app_read_csv(campaign_paths[["sentinel_decision"]])
  app_joint_nonlinear_r1a_require(nrow(sentinel_manifest) > 0L &&
    all(sentinel_manifest$verified) && nrow(preparation_manifest) > 0L &&
    all(preparation_manifest$verified) && nrow(decision) == 1L &&
    isTRUE(app_as_bool_vec(decision$pass)[[1L]]) &&
    grepl("FREEZE_AUTHORIZED", decision$status[[1L]], fixed = TRUE),
    "generic campaign sentinel or preparation does not verify")

  predecessor_paths <- c(
    decision = file.path(predecessor_root, "final_decision.csv"),
    mcmc_manifest = file.path(predecessor_root, "mcmc_final_manifest.csv"),
    oracle_manifest = file.path(predecessor_root, "oracle_final_manifest.csv"),
    score_manifest = file.path(predecessor_root, "score_final_manifest.csv"),
    score = file.path(predecessor_root, "final_score_summary.csv"),
    status = file.path(predecessor_root, "FINAL_STATUS.txt"),
    closeout = file.path(predecessor_git$root[[1L]], "docs",
      "implementation_notes",
      "joint_qdesn_gaussian_mixture_final_mcmc_score_v1_closeout_20261207.md"))
  predecessor_expected <- contract$hashes[c("predecessor_decision_sha256",
    "predecessor_mcmc_manifest_sha256", "predecessor_oracle_manifest_sha256",
    "predecessor_score_manifest_sha256", "predecessor_score_sha256",
    "predecessor_status_sha256", "predecessor_closeout_sha256")]
  predecessor_audit <- app_joint_nonlinear_r1a_hash_audit(predecessor_paths,
    predecessor_expected, "gaussian_mixture_predecessor_runtime")
  final_manifest_checks <- app_joint_nonlinear_r1a_verify_final_manifests(
    predecessor_root, predecessor_paths[c("mcmc_manifest", "oracle_manifest",
      "score_manifest")])
  decision <- app_read_csv(predecessor_paths[["decision"]])
  score <- app_read_csv(predecessor_paths[["score"]])
  status <- trimws(readLines(predecessor_paths[["status"]], warn = FALSE))
  closeout <- paste(readLines(predecessor_paths[["closeout"]], warn = FALSE),
    collapse = "\n")
  app_joint_nonlinear_r1a_require(nrow(decision) == 1L &&
    identical(decision$status[[1L]], contract$predecessor_status) &&
    decision$score_cells[[1L]] == 8L && decision$mcmc_cells[[1L]] == 4L &&
    decision$vb_cells[[1L]] == 4L &&
    !isTRUE(app_as_bool_vec(decision$selection_reopened)[[1L]]) &&
    !isTRUE(app_as_bool_vec(decision$article_promotion_authorized)[[1L]]) &&
    nrow(score) == 8L && all(score$scenario_id == "gaussian_mixture_bridge") &&
    all(score$canonical_contract_crossing_pairs == 0L) &&
    length(status) == 1L && identical(status, contract$predecessor_status),
    "predecessor final packet is incomplete")
  app_joint_nonlinear_r1a_require(grepl(contract$scenario_id, closeout, fixed = TRUE) &&
    grepl("SCENARIO_COMPLETE_RETAIN_FOR_COMBINED_FINAL_INTEGRATION", closeout,
      fixed = TRUE), "predecessor closeout does not authorize Nonlinear reservoir-friendly")

  inherited_paths <- file.path(control_root, c(
    "application/R/joint_qdesn_all_scenario_operator_aligned_campaign.R",
    "application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R",
    "application/config/joint_qdesn_all_scenario_operator_aligned_v1_execution.csv",
    "application/scripts/run_joint_qdesn_all_scenario_operator_aligned_v1_oracle.R",
    "application/scripts/run_joint_qdesn_all_scenario_operator_aligned_v1_ridge.R",
    "application/scripts/finalize_joint_qdesn_all_scenario_operator_aligned_v1_oracles.R",
    "application/scripts/finalize_joint_qdesn_all_scenario_operator_aligned_v1_r1a_baseline.R",
    "application/scripts/finalize_joint_qdesn_all_scenario_operator_aligned_v1_r1a.R"))
  names(inherited_paths) <- c("generic_module", "generic_bootstrap",
    "generic_execution_contract", "oracle_worker", "ridge_worker",
    "oracle_finalizer", "baseline_finalizer", "r1a_finalizer")
  inherited_expected <- contract$hashes[paste0(names(inherited_paths), "_sha256")]
  inherited_audit <- app_joint_nonlinear_r1a_hash_audit(inherited_paths,
    inherited_expected, "inherited_software")
  list(contract = contract, source_git = source_git,
    predecessor_git = predecessor_git,
    source_audit = rbind(campaign_audit, inherited_audit),
    predecessor_audit = predecessor_audit,
    predecessor_manifest_checks = final_manifest_checks,
    campaign_paths = campaign_paths)
}

app_joint_nonlinear_r1a_copy_exact <- function(from, to, expected_sha256) {
  app_ensure_dir(dirname(to))
  app_joint_nonlinear_r1a_require(file.copy(from, to, overwrite = FALSE,
    copy.mode = TRUE, copy.date = TRUE), sprintf("could not copy %s", basename(from)))
  app_joint_nonlinear_r1a_require(identical(app_sha256_file(to), expected_sha256),
    sprintf("copied %s bytes changed", basename(from)))
  normalizePath(to, mustWork = TRUE)
}

app_joint_nonlinear_r1a_prepare <- function(source_root, predecessor_root,
    root = app_joint_nonlinear_r1a_default_root(), control_root = app_path()) {
  if (dir.exists(root) && file.exists(file.path(root, "preparation_manifest.csv"))) {
    verified <- app_joint_shared_verify_manifest(root,
      file.path(root, "preparation_manifest.csv"))
    app_joint_nonlinear_r1a_require(nrow(verified) > 0L && all(verified$verified),
      "existing preparation manifest failed verification")
    return(invisible(app_read_csv(file.path(root, "launch_readiness.csv"))))
  }
  if (dir.exists(root) && length(list.files(root, all.files = TRUE,
      no.. = TRUE)) > 0L) {
    stop("JOINT_NONLINEAR_R1A: partial unverified runtime already exists.",
      call. = FALSE)
  }
  verified_sources <- app_joint_nonlinear_r1a_verify_sources(source_root,
    predecessor_root, control_root)
  contract <- verified_sources$contract
  app_ensure_dir(root)
  copied <- c(
    frozen_contract = app_joint_nonlinear_r1a_copy_exact(
      verified_sources$campaign_paths[["frozen_contract"]],
      file.path(root, "frozen_contract.csv"),
      contract$hashes[["campaign_frozen_contract_sha256"]]),
    frozen_axes = app_joint_nonlinear_r1a_copy_exact(
      verified_sources$campaign_paths[["frozen_axes"]],
      file.path(root, "frozen_axes.csv"),
      contract$hashes[["campaign_frozen_axes_sha256"]]),
    frozen_scenarios = app_joint_nonlinear_r1a_copy_exact(
      verified_sources$campaign_paths[["frozen_scenarios"]],
      file.path(root, "frozen_scenarios.csv"),
      contract$hashes[["campaign_frozen_scenarios_sha256"]]),
    frozen_baselines = app_joint_nonlinear_r1a_copy_exact(
      verified_sources$campaign_paths[["frozen_baselines"]],
      file.path(root, "frozen_baselines.csv"),
      contract$hashes[["campaign_frozen_baselines_sha256"]]),
    base_contract = app_joint_nonlinear_r1a_copy_exact(
      verified_sources$campaign_paths[["base_contract"]],
      file.path(root, "stronger_window_base_contract.csv"),
      contract$hashes[["campaign_base_contract_sha256"]]))
  scientific <- app_joint_aoa_read_contract(copied[["frozen_contract"]])
  axes <- app_joint_aoa_read_axes(copied[["frozen_axes"]])
  scenarios <- app_joint_aoa_read_scenarios(copied[["frozen_scenarios"]])
  baselines <- app_joint_aoa_read_baselines(copied[["frozen_baselines"]])
  app_joint_nonlinear_r1a_require(identical(scientific$tau, contract$tau) &&
    identical(scientific$weights, contract$weights) &&
    scientific$washout_rows == contract$washout_rows &&
    scientific$development_rows == contract$development_rows &&
    scientific$internal_fit_rows == contract$internal_fit_rows &&
    scientific$internal_calibration_rows == contract$internal_calibration_rows &&
    scientific$final_evaluation_rows == contract$final_evaluation_rows &&
    identical(scientific$within_origin_policy, contract$forecast_policy),
    "successor and generic scientific contracts disagree")
  scenario_row <- scenarios[scenarios$scenario_id == contract$scenario_id, , drop = FALSE]
  baseline <- baselines[baselines$scenario_id == contract$scenario_id, , drop = FALSE]
  app_joint_nonlinear_r1a_require(nrow(scenario_row) == 1L && nrow(baseline) == 1L &&
    scenario_row$campaign_order[[1L]] == 5L,
    "nonlinear scenario is absent from the frozen campaign registry")

  scenario_root <- file.path(root, "scenarios", contract$scenario_id)
  app_ensure_dir(scenario_root)
  registry <- app_joint_aoa_candidate_registry(contract$scenario_id,
    scientific, axes, scenarios)
  registry_path <- app_write_csv(registry,
    file.path(scenario_root, "candidate_registry.csv"))
  audit <- app_joint_aoa_registry_audit(registry, scientific)
  base <- app_joint_sw_read_contract(copied[["base_contract"]])
  fixtures <- app_joint_aoa_materialize_selector_fixtures(scenario_root,
    contract$scenario_id, contract$selector_replicates, 50000L, base, scenarios)
  tranche_a <- registry[registry$tranche == "A", , drop = FALSE]
  r1a_plan <- merge(tranche_a,
    fixtures[, c("replicate_id", "dgp_seed", "fixture_path")], by = NULL)
  r1a_plan <- r1a_plan[order(r1a_plan$replicate_id, r1a_plan$candidate_id),
    , drop = FALSE]
  r1a_plan$r1a_worker_id <- seq_len(nrow(r1a_plan))
  r1a_plan$origin_indices <- paste(contract$broad_origins, collapse = ";")

  baseline_plan <- expand.grid(inference_method = c("VB", "MCMC"),
    model_id = scientific$final_models, stringsAsFactors = FALSE)
  baseline_plan$scenario_id <- contract$scenario_id
  baseline_plan$arm <- "B"
  baseline_plan$operator <- baseline$arm_b_operator[[1L]]
  baseline_plan$normalization_action <- baseline$normalization_action[[1L]]
  baseline_plan$baseline_worker_id <- seq_len(nrow(baseline_plan))
  baseline_plan$status <- "FROZEN_NOT_LAUNCHED"
  baseline_contract_path <- app_write_csv(baseline,
    file.path(scenario_root, "baseline_contract.csv"))

  execution <- app_joint_aoa_read_execution_contract()
  execution_path <- app_write_csv(execution$table,
    file.path(scenario_root, "frozen_execution_contract.csv"))
  authority <- registry[registry$source_candidate_role %in% "anchor_authoritative_v2",
    , drop = FALSE]
  app_joint_nonlinear_r1a_require(nrow(authority) == 1L,
    "historical authority is not a unique named control")
  matched_plan <- merge(authority,
    fixtures[, c("replicate_id", "dgp_seed", "fixture_path")], by = NULL)
  matched_plan <- matched_plan[order(matched_plan$replicate_id), , drop = FALSE]
  matched_plan$r1a_baseline_worker_id <- seq_len(nrow(matched_plan))
  matched_plan$origin_indices <- paste(contract$broad_origins, collapse = ";")
  oracle_plan <- fixtures[, c("scenario_id", "replicate_id", "dgp_seed",
    "fixture_path"), drop = FALSE]
  oracle_plan$oracle_worker_id <- seq_len(nrow(oracle_plan))
  oracle_plan$origin_indices <- paste(contract$broad_origins, collapse = ";")
  oracle_plan$oracle_seed_base <- as.integer(oracle_plan$dgp_seed) +
    execution$oracle_seed_offset

  r1a_files <- app_joint_aoa_freeze_plan(scenario_root, "r1a", r1a_plan)
  names(r1a_files) <- paste0("r1a_", names(r1a_files))
  baseline_files <- app_joint_aoa_freeze_plan(scenario_root, "baseline", baseline_plan)
  names(baseline_files) <- paste0("baseline_", names(baseline_files))
  matched_files <- app_joint_aoa_freeze_plan(scenario_root, "r1a_baseline",
    matched_plan)
  names(matched_files) <- paste0("matched_", names(matched_files))
  oracle_files <- app_joint_aoa_freeze_plan(scenario_root, "oracle", oracle_plan)
  names(oracle_files) <- paste0("oracle_", names(oracle_files))

  provenance <- app_joint_aoa_historical_provenance(scenario_root)
  recovery_diagnostic <- data.frame(scenario_id = contract$scenario_id,
    likelihood_family = "AL_and_exAL", fit_structure = contract$recovery_structure,
    quantile_levels = paste(format(contract$recovery_tau, nsmall = 2L),
      collapse = ";"),
    diagnostic_stage = contract$recovery_stage,
    required_mcmc_method = contract$exal_method,
    action = "nonlinear_dynamic_tail_recovery_and_forecast_diagnostic",
    scalar_mixing_hard_gate = contract$scalar_mixing_hard_gate,
    architecture_selection_eligible = FALSE, protected_evaluation_allowed = FALSE,
    status = "FROZEN_DEFERRED_UNTIL_ARCHITECTURE_RHS_AL_SELECTION_COMPLETE",
    stringsAsFactors = FALSE)
  boundary <- data.frame(
    scenario_id = contract$scenario_id,
    r1a_selection_data = "three_internal_selector_replicates_only",
    final_evaluation_rows = contract$final_evaluation_rows,
    final_evaluation_used = FALSE, article_authority_changed = FALSE,
    dense_grid_started = FALSE, downstream_stage_auto_launch = FALSE,
    stringsAsFactors = FALSE)
  readiness <- data.frame(
    status = "NONLINEAR_RESERVOIR_FRIENDLY_R1A_READY_NOT_LAUNCHED",
    scenario_id = contract$scenario_id, candidates = nrow(registry),
    tranche_a_candidates = nrow(tranche_a), selector_replicates = nrow(fixtures),
    oracle_workers = nrow(oracle_plan), internal_baseline_workers = nrow(matched_plan),
    r1a_workers = nrow(r1a_plan), protected_rows_used = 0L,
    r1a_launch_authorized = TRUE, r1a_launched = FALSE,
    downstream_auto_launch = FALSE, article_updated = FALSE,
    stringsAsFactors = FALSE)
  app_joint_nonlinear_r1a_require(nrow(registry) == contract$candidate_count &&
    nrow(tranche_a) == contract$tranche_a_candidates &&
    nrow(r1a_plan) == contract$r1a_workers && nrow(fixtures) == 3L &&
    all(fixtures$protected_rows_persisted == 0L) &&
    nrow(baseline_plan) == 8L && nrow(matched_plan) == 3L &&
    nrow(oracle_plan) == 3L,
    "frozen work cardinality or leakage boundary failed")

  source_binding <- rbind(verified_sources$source_audit,
    verified_sources$predecessor_audit)
  persistent_regression <- app_joint_aoa_persistent_regression(scientific)
  source_git <- rbind(verified_sources$source_git,
    verified_sources$predecessor_git)
  files <- c(copied,
    contract = app_write_csv(contract$table, file.path(root,
      "nonlinear_r1a_contract.csv")),
    source_binding = app_write_csv(source_binding,
      file.path(root, "source_binding_audit.csv")),
    source_git = app_write_csv(source_git, file.path(root, "source_git_receipt.csv")),
    predecessor_manifest_checks = app_write_csv(
      verified_sources$predecessor_manifest_checks,
      file.path(root, "predecessor_final_manifest_verification.csv")),
    persistent_regression = app_write_csv(persistent_regression,
      file.path(root, "persistent_tail_byte_regression.csv")),
    registry = registry_path,
    registry_audit = app_write_csv(audit,
      file.path(scenario_root, "candidate_registry_audit.csv")),
    fixtures = app_write_csv(fixtures, file.path(scenario_root, "fixture_manifest.csv")),
    baseline_contract = baseline_contract_path,
    provenance = app_write_csv(provenance,
      file.path(scenario_root, "baseline_provenance_audit.csv")),
    execution_contract = execution_path,
    recovery_contract = app_write_csv(recovery_diagnostic,
      file.path(scenario_root,
        "nonlinear_recovery_diagnostic_contract.csv")),
    selection_boundary = app_write_csv(boundary,
      file.path(scenario_root, "selection_boundary.csv")),
    readiness = app_write_csv(readiness, file.path(root, "launch_readiness.csv")),
    r1a_files, baseline_files, matched_files, oracle_files)
  manifest <- app_joint_shared_write_manifest(root, files,
    filename = "preparation_manifest.csv")
  manifest_check <- app_joint_shared_verify_manifest(root, manifest)
  app_joint_nonlinear_r1a_require(nrow(manifest_check) == length(files) &&
    all(manifest_check$verified), "preparation manifest failed")
  app_write_csv(manifest_check,
    file.path(root, "preparation_manifest_verification.csv"))
  invisible(readiness)
}

app_joint_nonlinear_r1a_status <- function(root = app_joint_nonlinear_r1a_default_root()) {
  root <- normalizePath(root, mustWork = TRUE)
  scenario_root <- file.path(root, "scenarios", "nonlinear_reservoir_friendly")
  stages <- c("oracle", "r1a_baseline", "r1a")
  out <- app_bind_rows_fill(lapply(stages, function(stage) {
    value <- app_joint_aoa_health(scenario_root, stage)
    value$stage <- stage
    value[, c("stage", setdiff(names(value), "stage")), drop = FALSE]
  }))
  out
}
