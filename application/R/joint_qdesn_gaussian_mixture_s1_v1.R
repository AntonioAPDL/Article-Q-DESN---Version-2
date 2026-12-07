# Matched sealed confirmation for the Gaussian-mixture architecture and AL prior.

app_joint_gaussian_mixture_s1_contract_path <- function(control_root = app_path()) file.path(
  control_root, "application", "config", "joint_qdesn_gaussian_mixture_s1_v1_execution.csv")

app_joint_gaussian_mixture_s1_require <- function(ok, message) {
  if (!isTRUE(ok)) stop(paste("JOINT_GAUSSIAN_MIXTURE_S1:", message), call. = FALSE)
}

app_joint_gaussian_mixture_s1_read_contract <- function(control_root = app_path()) {
  table <- app_read_csv(app_joint_gaussian_mixture_s1_contract_path(control_root))
  app_check_required_columns(table, c("section", "name", "value", "type", "description"),
    "Gaussian-mixture S1 contract")
  if (anyDuplicated(table$name)) stop("Gaussian-mixture S1 contract fields are duplicated.",
    call. = FALSE)
  value <- function(name) {
    row <- table[table$name == name, , drop = FALSE]
    if (nrow(row) != 1L) stop(sprintf("Gaussian-mixture S1 field '%s' is not unique.", name),
      call. = FALSE)
    as.character(row$value[[1L]])
  }
  intvec <- function(name) as.integer(strsplit(value(name), ";", fixed = TRUE)[[1L]])
  numvec <- function(name) as.numeric(strsplit(value(name), ";", fixed = TRUE)[[1L]])
  out <- list(table = table, version = value("control_version"),
    scenario_id = value("scenario_id"), scientific_head = value("required_scientific_head"),
    scientific_branch = value("required_scientific_branch"),
    control_parent_head = value("required_control_parent_head"),
    control_branch = value("required_control_branch"),
    t1_module_sha256 = value("required_t1_module_sha256"),
    t1_manifest_sha256 = value("required_t1_manifest_sha256"),
    t1_decision_sha256 = value("required_t1_decision_sha256"),
    t1_selected_sha256 = value("required_t1_selected_sha256"),
    challenger_plan_sha256 = value("required_s1_challenger_plan_sha256"),
    fixture_manifest_sha256 = value("required_s1_fixture_manifest_sha256"),
    candidate_registry_sha256 = value("required_candidate_registry_sha256"),
    baseline_contract_sha256 = value("required_baseline_contract_sha256"),
    baseline_provenance_sha256 = value("required_baseline_provenance_sha256"),
    execution_contract_sha256 = value("required_execution_contract_sha256"),
    source_contract_sha256 = value("required_source_contract_sha256"),
    source_base_contract_sha256 = value("required_source_base_contract_sha256"),
    authority_id = value("authority_candidate_id"),
    authority_source_id = value("authority_source_candidate_id"),
    authority_normal_tau0 = as.numeric(value("authority_normal_rhs_tau0")),
    authority_al_tau0 = as.numeric(value("authority_al_tau0")),
    authority_slab_mode = value("authority_slab_mode"),
    challenger_count = as.integer(value("challenger_profile_count")),
    fixture_count = as.integer(value("fixture_count")),
    origins = intvec("calibration_origins"), tau = numvec("quantile_levels"),
    oracle_workers = as.integer(value("s1_oracle_worker_count")),
    model_workers = as.integer(value("s1_model_worker_count")),
    minimum_favorable = as.integer(value("minimum_favorable_fixtures")),
    score_tolerance = as.numeric(value("score_improvement_tolerance")),
    median_fit_relative_margin = as.numeric(value("median_fit_relative_margin")),
    median_fit_absolute_margin = as.numeric(value("median_fit_absolute_margin")),
    tail_fit_relative_margin = as.numeric(value("tail_fit_relative_margin")),
    tail_fit_absolute_margin = as.numeric(value("tail_fit_absolute_margin")),
    horizon1_relative_margin = as.numeric(value("horizon1_relative_margin")),
    horizon1_absolute_margin = as.numeric(value("horizon1_absolute_margin")),
    normal_max_iter = as.integer(value("normal_rhs_max_iter")),
    normal_min_iter = as.integer(value("normal_rhs_min_iter")),
    normal_tolerance = as.numeric(value("normal_rhs_tolerance")),
    al_max_iter = as.integer(value("al_vb_max_iter")),
    al_min_iter = as.integer(value("al_vb_min_iter")),
    al_tolerance = as.numeric(value("al_vb_tolerance")),
    rhs_vb_inner = as.integer(value("rhs_vb_inner")),
    a_sigma = as.numeric(value("a_sigma")), b_sigma = as.numeric(value("b_sigma")),
    alpha_prior_sd_multiplier = as.numeric(value("alpha_prior_sd_multiplier")),
    posterior_components = as.integer(value("posterior_components")),
    median_posterior_seed_offset = as.integer(value("median_posterior_seed_offset")),
    tail_posterior_seed_offset = as.integer(value("tail_posterior_seed_offset")),
    transition_seed_offset = as.integer(value("transition_seed_offset")),
    mixture_method = value("mixture_quantile_method"),
    feedback_policy = value("feedback_policy"),
    median_path_tolerance = as.numeric(value("median_path_tolerance")),
    particle_half_review = as.numeric(value("particle_half_relative_review_threshold")),
    weights = numvec("three_level_weights"), primary_score = value("primary_score"),
    secondary_score = value("secondary_score"),
    maximum_workers = as.integer(value("maximum_physical_workers")),
    minimum_reserved_cores = as.integer(value("minimum_reserved_physical_cores")),
    minimum_data_free_gib = as.numeric(value("minimum_data_free_gib")),
    minimum_memory_gib = as.numeric(value("minimum_available_memory_gib")),
    pinned_r_version = value("pinned_r_version"))
  valid <- identical(out$version, "joint_qdesn_gaussian_mixture_s1_v1") &&
    identical(out$scenario_id, "gaussian_mixture_bridge") &&
    identical(out$control_branch, "work/joint-qdesn-gaussian-mixture-s1-v1-20261207") &&
    identical(out$authority_id, "gaussian_mixture_bridge__aoa_v1_0001") &&
    identical(out$authority_source_id, "gaussian_mixture_bridge__stronger_0001") &&
    identical(out$authority_slab_mode, "learned") &&
    identical(out$tau, c(0.05, 0.5, 0.95)) &&
    identical(out$origins, 1:10) && out$challenger_count == 2L &&
    out$fixture_count == 5L && out$oracle_workers == out$fixture_count &&
    out$model_workers == (out$challenger_count + 1L) * out$fixture_count &&
    out$minimum_favorable == 3L && out$score_tolerance == 0 &&
    identical(out$weights, c(0.25, 0.50, 0.25)) &&
    abs(out$authority_normal_tau0 - 0.1) < 1e-15 &&
    abs(out$authority_al_tau0 - 0.1) < 1e-15 &&
    out$normal_max_iter == 500L && out$al_max_iter == 500L &&
    out$normal_tolerance == 0.001 && out$al_tolerance == 0.001 &&
    out$posterior_components == 32L && out$posterior_components %% 2L == 0L &&
    identical(out$feedback_policy, "median_al_posterior_predictive_path") &&
    identical(out$primary_score, "canonical_three_level_dgp_expected_quantile_score")
  if (!valid) stop("Gaussian-mixture S1 contract is malformed.", call. = FALSE)
  out$tail_levels <- out$tau[c(1L, 3L)]
  out$median_tau <- out$tau[[2L]]
  out
}

app_joint_gaussian_mixture_s1_control_state <- function(control_root) {
  git <- function(...) {
    out <- system2("git", c("-C", control_root, ...), stdout = TRUE, stderr = TRUE)
    if (!length(out) || !is.null(attr(out, "status"))) {
      stop("Could not read the Gaussian-mixture S1 control Git state.", call. = FALSE)
    }
    trimws(out[[1L]])
  }
  list(head = git("rev-parse", "HEAD"), branch = git("branch", "--show-current"),
    module_sha256 = app_sha256_file(file.path(control_root, "application", "R",
      "joint_qdesn_gaussian_mixture_s1_v1.R")))
}

app_joint_gaussian_mixture_s1_scenario_root <- function(root, contract) {
  path <- file.path(normalizePath(root, mustWork = TRUE), "scenarios",
    contract$scenario_id)
  app_joint_gaussian_mixture_s1_require(dir.exists(path),
    "Gaussian-mixture scenario runtime is absent")
  normalizePath(path, mustWork = TRUE)
}

app_joint_gaussian_mixture_s1_roots <- function(root, source_root, contract) {
  runtime <- normalizePath(root, mustWork = TRUE)
  source <- normalizePath(source_root, mustWork = TRUE)
  list(runtime = runtime, source = source,
    scenario = app_joint_gaussian_mixture_s1_scenario_root(runtime, contract),
    source_scenario = app_joint_gaussian_mixture_s1_scenario_root(source, contract))
}

app_joint_gaussian_mixture_s1_input_paths <- function(scenario_root, source_root,
    source_scenario) {
  c(file.path(scenario_root, c("t1_final_manifest.csv", "t1_decision.csv",
      "t1_selected.csv", "s1_challenger_plan.csv", "s1_fixture_manifest.csv")),
    file.path(source_scenario, c("candidate_registry.csv", "baseline_contract.csv",
      "baseline_provenance_audit.csv", "frozen_execution_contract.csv")),
    file.path(source_root, c("frozen_contract.csv",
      "stronger_window_base_contract.csv")))
}

app_joint_gaussian_mixture_s1_verify_inputs <- function(scenario_root, source_root,
    source_scenario, contract, control_root) {
  paths <- app_joint_gaussian_mixture_s1_input_paths(scenario_root, source_root,
    source_scenario)
  expected <- c(contract$t1_manifest_sha256, contract$t1_decision_sha256,
    contract$t1_selected_sha256, contract$challenger_plan_sha256,
    contract$fixture_manifest_sha256, contract$candidate_registry_sha256,
    contract$baseline_contract_sha256, contract$baseline_provenance_sha256,
    contract$execution_contract_sha256, contract$source_contract_sha256,
    contract$source_base_contract_sha256)
  app_joint_gaussian_mixture_s1_require(all(file.exists(paths)),
    "frozen T1, authority, fixture, or source input is absent")
  observed <- unname(vapply(paths, app_sha256_file, character(1L)))
  app_joint_gaussian_mixture_s1_require(identical(observed, expected),
    "frozen T1, authority, fixture, or execution input changed")
  app_joint_gaussian_mixture_s1_require(app_sha256_file(file.path(control_root, "application", "R",
    "joint_qdesn_gaussian_mixture_t1_v1.R")) == contract$t1_module_sha256,
    "inherited T1 implementation changed")
  verified <- app_joint_shared_verify_manifest(scenario_root, paths[[1L]])
  decision <- app_read_csv(paths[[2L]]); selected <- app_read_csv(paths[[3L]])
  challengers <- app_read_csv(paths[[4L]]); fixtures <- app_read_csv(paths[[5L]])
  registry <- app_read_csv(paths[[6L]]); baseline <- app_read_csv(paths[[7L]])
  provenance <- app_read_csv(paths[[8L]])
  authority <- registry[registry$candidate_id == contract$authority_id, , drop = FALSE]
  app_joint_gaussian_mixture_s1_require(nrow(verified) > 0L && all(verified$verified) &&
    nrow(decision) == 1L && identical(decision$status[[1L]],
      "T1_COMPLETE_S1_CHALLENGERS_FROZEN_BASELINE_PENDING_NOT_LAUNCHED") &&
    as.integer(decision$workers[[1L]]) == 54L &&
    as.integer(decision$selected_profiles[[1L]]) == contract$challenger_count &&
    !app_as_bool_vec(decision$s1_launched)[[1L]] &&
    !app_as_bool_vec(decision$protected_rows_opened)[[1L]] &&
    nrow(selected) == contract$challenger_count &&
    nrow(challengers) == contract$challenger_count * contract$fixture_count &&
    length(unique(challengers$m1_quantile_spec_id)) == contract$challenger_count &&
    nrow(fixtures) == contract$fixture_count && !anyDuplicated(fixtures$replicate_id) &&
    all(as.integer(fixtures$protected_rows_persisted) == 0L) &&
    all(file.exists(fixtures$fixture_path)) &&
    all(vapply(seq_len(nrow(fixtures)), function(i) {
      app_sha256_file(fixtures$fixture_path[[i]]) == fixtures$sha256[[i]]
    }, logical(1L))) && nrow(authority) == 1L &&
    authority$source_candidate_id[[1L]] == contract$authority_source_id &&
    abs(as.numeric(authority$source_rhs_tau0[[1L]]) - contract$authority_normal_tau0) < 1e-15 &&
    nrow(baseline) == 1L && baseline$promotion_reference[[1L]] == "arm_b" &&
    baseline$arm_b_operator[[1L]] == "posterior_predictive_mixture" &&
    baseline$normalization_action[[1L]] ==
      "rescore_or_fixed_spec_refit_before_challenger_finalization" &&
    nrow(provenance) == 1L && provenance$authority_candidate_id[[1L]] == contract$authority_id &&
    !app_as_bool_vec(provenance$protected_arm_b_score_opened)[[1L]],
    "T1 decision or authority provenance does not authorize S1")
  invisible(list(selected = selected, challengers = challengers, fixtures = fixtures,
    authority = authority))
}

app_joint_gaussian_mixture_s1_preflight <- function(root, source_root, control_root,
    scientific_root = getwd(), require_plan = FALSE, require_oracle = FALSE) {
  contract <- app_joint_gaussian_mixture_s1_read_contract(control_root)
  roots <- app_joint_gaussian_mixture_s1_roots(root, source_root, contract)
  scenario_root <- roots$scenario
  observed_head <- trimws(system2("git", c("-C", scientific_root, "rev-parse", "HEAD"),
    stdout = TRUE))
  observed_branch <- trimws(system2("git", c("-C", scientific_root,
    "branch", "--show-current"), stdout = TRUE))
  app_joint_gaussian_mixture_s1_require(observed_head == contract$scientific_head &&
    observed_branch == contract$scientific_branch, "scientific source identity changed")
  inputs <- app_joint_gaussian_mixture_s1_verify_inputs(scenario_root, roots$source,
    roots$source_scenario, contract, control_root)
  if (require_plan) app_joint_gaussian_mixture_s1_verify_plan(scenario_root, contract)
  if (require_oracle) app_joint_gaussian_mixture_s1_verify_oracles(scenario_root, contract)
  data.frame(status = "GAUSSIAN_MIXTURE_S1_PREFLIGHT_PASS",
    workers = contract$model_workers,
    models = contract$challenger_count + 1L, fixtures = contract$fixture_count,
    origins = length(contract$origins), posterior_components = contract$posterior_components,
    authority_candidate_id = contract$authority_id,
    challenger_ids = paste(sort(unique(inputs$challengers$m1_quantile_spec_id)),
      collapse = ";"), protected_rows_opened = FALSE,
    scientific_head = contract$scientific_head, stringsAsFactors = FALSE)
}

app_joint_gaussian_mixture_s1_plan_hash <- function(scenario_root, stage = c("s1", "s1_oracle")) {
  stage <- match.arg(stage)
  path <- file.path(scenario_root, paste0(stage, "_plan.sha256"))
  if (!file.exists(path)) stop(sprintf("%s plan hash is absent.", stage), call. = FALSE)
  readLines(path, warn = FALSE)[[1L]]
}

app_joint_gaussian_mixture_s1_freeze_table <- function(path, hash_path, table) {
  if (file.exists(path) || file.exists(hash_path)) {
    candidate_path <- tempfile(pattern = paste0(basename(path), ".verify_"),
      tmpdir = dirname(path))
    on.exit(unlink(candidate_path, force = TRUE), add = TRUE)
    app_write_csv(table, candidate_path)
    app_joint_gaussian_mixture_s1_require(file.exists(path) && file.exists(hash_path) &&
      readLines(hash_path, warn = FALSE)[[1L]] == app_sha256_file(path) &&
      app_sha256_file(candidate_path) == app_sha256_file(path),
      sprintf("existing frozen plan changed: %s", basename(path)))
  } else {
    app_write_csv(table, path)
    writeLines(app_sha256_file(path), hash_path)
  }
  invisible(path)
}

app_joint_gaussian_mixture_s1_prepare <- function(root, source_root, control_root,
    scientific_root = getwd()) {
  contract <- app_joint_gaussian_mixture_s1_read_contract(control_root)
  roots <- app_joint_gaussian_mixture_s1_roots(root, source_root, contract)
  scenario_root <- roots$scenario
  app_joint_gaussian_mixture_s1_preflight(root, source_root, control_root,
    scientific_root, FALSE, FALSE)
  challengers <- app_read_csv(file.path(scenario_root, "s1_challenger_plan.csv"))
  fixtures <- app_read_csv(file.path(scenario_root, "s1_fixture_manifest.csv"))
  registry <- app_read_csv(file.path(roots$source_scenario, "candidate_registry.csv"))
  authority <- registry[registry$candidate_id == contract$authority_id, , drop = FALSE]
  authority_rows <- merge(authority, fixtures[, c("scenario_id", "replicate_id",
    "dgp_seed", "fixture_path", "seed_role", "protected_rows_persisted")],
    by = "scenario_id", all = TRUE, sort = FALSE)
  authority_rows$origin_indices <- paste(contract$origins, collapse = ";")
  authority_rows$normal_rhs_tau0 <- contract$authority_normal_tau0
  authority_rows$rhs_tau0 <- contract$authority_al_tau0
  authority_rows$rhs_tau0_index <- NA_integer_
  authority_rows$prior_spec_id <- "historical_authority_learned_slab"
  authority_rows$rhs_zeta2_profile <- NA_real_
  authority_rows$rhs_zeta2_fixed <- NA_real_
  authority_rows$prior_mode <- "learned_slab"
  authority_rows$h1_prior_spec_id <- "historical_authority_tau0_0p1"
  authority_rows$h2_prior_spec_id <- "historical_authority_tau0_0p1"
  authority_rows$al_tau0_multiplier <- 1
  authority_rows$quantile_spec_id <- "historical_authority_tau0_0p1"
  authority_rows$m1_quantile_spec_id <- "historical_authority_tau0_0p1"
  authority_rows$s1_role <- "operator_normalized_authority"
  authority_rows$s1_model_id <- contract$authority_id
  authority_rows$qualification_role <- "authority"
  challengers$s1_model_id <- challengers$m1_quantile_spec_id
  challengers$qualification_role <- "challenger"
  plan <- app_bind_rows_fill(list(authority_rows, challengers))
  plan <- plan[order(match(plan$qualification_role, c("authority", "challenger")),
    plan$s1_model_id, plan$replicate_id), , drop = FALSE]
  plan$s1_challenger_worker_id <- NULL
  plan$tau <- NULL
  plan$s1_worker_id <- seq_len(nrow(plan))
  app_joint_gaussian_mixture_s1_require(nrow(plan) == contract$model_workers &&
    !anyDuplicated(plan$s1_worker_id) &&
    !anyDuplicated(paste(plan$s1_model_id, plan$replicate_id, sep = "::")) &&
    length(unique(plan$s1_model_id)) == contract$challenger_count + 1L &&
    all(table(plan$s1_model_id) == contract$fixture_count) &&
    all(plan$origin_indices == paste(contract$origins, collapse = ";")) &&
    all(file.exists(plan$fixture_path)) &&
    all(as.integer(plan$protected_rows_persisted) == 0L),
    "combined S1 plan cardinality or provenance failed")
  plan_path <- file.path(scenario_root, "s1_worker_plan.csv")
  hash_path <- file.path(scenario_root, "s1_plan.sha256")
  app_joint_gaussian_mixture_s1_freeze_table(plan_path, hash_path, plan)
  execution <- app_joint_aoa_read_execution_contract(file.path(roots$source_scenario,
    "frozen_execution_contract.csv"))
  oracle <- fixtures[, c("scenario_id", "replicate_id", "dgp_seed", "fixture_path",
    "sha256", "protected_rows_persisted"), drop = FALSE]
  names(oracle)[names(oracle) == "sha256"] <- "fixture_sha256"
  oracle$s1_oracle_worker_id <- seq_len(nrow(oracle))
  oracle$origin_indices <- paste(contract$origins, collapse = ";")
  oracle$oracle_seed_base <- as.integer(oracle$dgp_seed) + execution$oracle_seed_offset
  oracle_path <- file.path(scenario_root, "s1_oracle_worker_plan.csv")
  oracle_hash <- file.path(scenario_root, "s1_oracle_plan.sha256")
  app_joint_gaussian_mixture_s1_freeze_table(oracle_path, oracle_hash, oracle)
  data.frame(status = "S1_MATCHED_PLAN_FROZEN_NOT_LAUNCHED",
    model_workers = nrow(plan), oracle_workers = nrow(oracle),
    authority_workers = sum(plan$qualification_role == "authority"),
    challenger_workers = sum(plan$qualification_role == "challenger"),
    plan_sha256 = app_sha256_file(plan_path),
    oracle_plan_sha256 = app_sha256_file(oracle_path),
    protected_rows_opened = FALSE, stringsAsFactors = FALSE)
}

app_joint_gaussian_mixture_s1_verify_plan <- function(scenario_root, contract) {
  plan_path <- file.path(scenario_root, "s1_worker_plan.csv")
  hash_path <- file.path(scenario_root, "s1_plan.sha256")
  oracle_path <- file.path(scenario_root, "s1_oracle_worker_plan.csv")
  oracle_hash <- file.path(scenario_root, "s1_oracle_plan.sha256")
  app_joint_gaussian_mixture_s1_require(all(file.exists(c(plan_path, hash_path, oracle_path,
    oracle_hash))) && app_sha256_file(plan_path) == readLines(hash_path)[[1L]] &&
    app_sha256_file(oracle_path) == readLines(oracle_hash)[[1L]],
    "S1 plan receipt is absent or changed")
  plan <- app_read_csv(plan_path); oracle <- app_read_csv(oracle_path)
  app_joint_gaussian_mixture_s1_require(nrow(plan) == contract$model_workers &&
    nrow(oracle) == contract$oracle_workers &&
    !anyDuplicated(paste(plan$s1_model_id, plan$replicate_id, sep = "::")) &&
    sum(plan$qualification_role == "authority") == contract$fixture_count &&
    sum(plan$qualification_role == "challenger") ==
      contract$challenger_count * contract$fixture_count &&
    all(as.integer(plan$protected_rows_persisted) == 0L) &&
    all(as.integer(oracle$protected_rows_persisted) == 0L),
    "frozen S1 plan audit failed")
  invisible(TRUE)
}

app_joint_gaussian_mixture_s1_oracle_worker_dir <- function(scenario_root, worker_id) file.path(
  scenario_root, "s1_oracle_workers", sprintf("worker_%05d", as.integer(worker_id)))

app_joint_gaussian_mixture_s1_worker_dir <- function(scenario_root, worker_id) file.path(
  scenario_root, "s1_workers", sprintf("worker_%05d", as.integer(worker_id)))

app_joint_gaussian_mixture_s1_artifact_reusable <- function(directory, scientific_head,
    plan_sha256, control_head, control_module_sha256, required = "summary.csv") {
  app_joint_gaussian_mixture_t1_artifact_reusable(directory, scientific_head, plan_sha256,
    control_head, control_module_sha256, required)
}

app_joint_gaussian_mixture_s1_run_oracle <- function(root, source_root, control_root,
    worker_id) {
  contract <- app_joint_gaussian_mixture_s1_read_contract(control_root)
  roots <- app_joint_gaussian_mixture_s1_roots(root, source_root, contract)
  scenario_root <- roots$scenario
  git_state <- app_joint_shared_git_state()
  app_joint_gaussian_mixture_s1_require(git_state$head[[1L]] == contract$scientific_head &&
    git_state$branch[[1L]] == contract$scientific_branch,
    "oracle worker is not running from the frozen scientific source")
  control <- app_joint_gaussian_mixture_s1_control_state(control_root)
  expected_head <- Sys.getenv("JOINT_GAUSSIAN_MIXTURE_S1_CONTROL_HEAD", unset = "")
  app_joint_gaussian_mixture_s1_require(nzchar(expected_head) && control$head == expected_head,
    "oracle control commit is not explicitly pinned")
  app_joint_gaussian_mixture_s1_verify_plan(scenario_root, contract)
  plan <- app_read_csv(file.path(scenario_root, "s1_oracle_worker_plan.csv"))
  row <- plan[plan$s1_oracle_worker_id == as.integer(worker_id), , drop = FALSE]
  app_joint_gaussian_mixture_s1_require(nrow(row) == 1L, "oracle worker ID is not unique")
  plan_hash <- app_joint_gaussian_mixture_s1_plan_hash(scenario_root, "s1_oracle")
  out <- app_joint_gaussian_mixture_s1_oracle_worker_dir(scenario_root, worker_id)
  if (app_joint_gaussian_mixture_s1_artifact_reusable(out, contract$scientific_head, plan_hash,
      control$head, control$module_sha256, "origin_marginal_oracle.rds")) return(invisible(out))
  tmp <- paste0(out, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE); app_ensure_dir(tmp)
  shards <- file.path(tmp, "shards"); app_ensure_dir(shards)
  scientific <- app_joint_aoa_read_contract(file.path(roots$source,
    "frozen_contract.csv"))
  execution <- app_joint_aoa_read_execution_contract(file.path(roots$source_scenario,
    "frozen_execution_contract.csv"))
  base <- app_joint_sw_read_contract(file.path(roots$source,
    "stronger_window_base_contract.csv"))
  selector <- readRDS(row$fixture_path[[1L]])
  full <- app_joint_qdesn_fixture_from_registry_row(selector$registry_row)
  full$registry_row <- selector$registry_row
  index <- as.integer(selector$detailed_split$full_time_index)
  app_joint_gaussian_mixture_s1_require(isTRUE(all.equal(as.numeric(selector$y),
    as.numeric(full$y[index]), tolerance = 0)) &&
    isTRUE(all.equal(as.matrix(selector$true_q),
      as.matrix(full$true_q[index, , drop = FALSE]), tolerance = 0)),
    "oracle reconstruction does not reproduce its selector fixture")
  origins <- as.integer(strsplit(row$origin_indices[[1L]], ";", fixed = TRUE)[[1L]])
  forecast_map <- app_joint_aoa_forecast_map(selector, base, origins)
  shard_seeds <- as.integer(row$oracle_seed_base[[1L]]) +
    seq_len(execution$oracle_shards) - 1L
  shard_paths <- vapply(seq_along(shard_seeds), function(i) {
    shard <- app_joint_recursive_dgp_shard(full, forecast_map,
      n_paths = execution$oracle_paths_per_shard, seed = shard_seeds[[i]])
    path <- file.path(shards, sprintf("oracle_shard_%02d.rds", i))
    saveRDS(shard, path, version = 3L, compress = "gzip")
    path
  }, character(1L))
  oracle <- app_joint_recursive_combine_oracle_shards(shard_paths, full,
    scientific$tau, scientific$weights,
    analytic_tolerance = execution$oracle_analytic_tolerance,
    split_half_tolerance = execution$oracle_split_tolerance)
  app_joint_gaussian_mixture_s1_require(oracle$diagnostics$status[[1L]] == "pass" &&
    identical(oracle$forecast_map, forecast_map),
    "fresh S1 oracle failed its stability or map gate")
  oracle_path <- file.path(tmp, "origin_marginal_oracle.rds")
  saveRDS(oracle, oracle_path, version = 3L, compress = "gzip")
  summary <- cbind(row, oracle$diagnostics, data.frame(protected_rows_loaded = 0L,
    source_git_head = contract$scientific_head, worker_plan_sha256 = plan_hash,
    control_git_head = control$head, control_git_branch = control$branch,
    control_module_sha256 = control$module_sha256,
    oracle_sha256 = app_sha256_file(oracle_path), stringsAsFactors = FALSE))
  files <- c(summary = app_write_csv(summary, file.path(tmp, "summary.csv")),
    oracle = oracle_path, shards = shard_paths)
  app_joint_shared_write_manifest(tmp, files)
  verified <- app_joint_shared_verify_manifest(tmp, file.path(tmp, "artifact_manifest.csv"))
  app_joint_gaussian_mixture_s1_require(nrow(verified) == length(files) && all(verified$verified),
    "S1 oracle worker artifact manifest failed")
  writeLines("completed", file.path(tmp, "DONE"))
  if (dir.exists(out)) unlink(out, recursive = TRUE, force = TRUE)
  app_ensure_dir(dirname(out))
  if (!file.rename(tmp, out)) stop("Could not publish S1 oracle worker.", call. = FALSE)
  invisible(out)
}

app_joint_gaussian_mixture_s1_oracle_health <- function(scenario_root) {
  plan <- app_read_csv(file.path(scenario_root, "s1_oracle_worker_plan.csv"))
  dirs <- vapply(plan$s1_oracle_worker_id,
    function(id) app_joint_gaussian_mixture_s1_oracle_worker_dir(scenario_root, id), character(1L))
  complete <- vapply(dirs, function(x) file.exists(file.path(x, "DONE")), logical(1L))
  failed <- vapply(dirs, function(x) file.exists(file.path(x, "FAILED")), logical(1L))
  data.frame(stage = "s1_origin_marginal_oracle", expected = nrow(plan),
    completed = sum(complete), failed = sum(failed), remaining = nrow(plan) - sum(complete),
    status = if (all(complete) && !any(failed)) "complete" else if (any(failed))
      "failed" else "running", stringsAsFactors = FALSE)
}

app_joint_gaussian_mixture_s1_finalize_oracles <- function(root, source_root, control_root) {
  contract <- app_joint_gaussian_mixture_s1_read_contract(control_root)
  roots <- app_joint_gaussian_mixture_s1_roots(root, source_root, contract)
  scenario_root <- roots$scenario
  control <- app_joint_gaussian_mixture_s1_control_state(control_root)
  expected_head <- Sys.getenv("JOINT_GAUSSIAN_MIXTURE_S1_CONTROL_HEAD", unset = "")
  app_joint_gaussian_mixture_s1_require(nzchar(expected_head) && control$head == expected_head,
    "oracle finalizer control identity failed")
  plan <- app_read_csv(file.path(scenario_root, "s1_oracle_worker_plan.csv"))
  plan_hash <- app_joint_gaussian_mixture_s1_plan_hash(scenario_root, "s1_oracle")
  rows <- app_bind_rows_fill(lapply(plan$s1_oracle_worker_id, function(id) {
    directory <- app_joint_gaussian_mixture_s1_oracle_worker_dir(scenario_root, id)
    app_joint_gaussian_mixture_s1_require(app_joint_gaussian_mixture_s1_artifact_reusable(directory,
      contract$scientific_head, plan_hash, control$head, control$module_sha256,
      "origin_marginal_oracle.rds"), sprintf("oracle worker %d is incomplete", id))
    app_read_csv(file.path(directory, "summary.csv"))
  }))
  registry <- app_bind_rows_fill(lapply(seq_len(nrow(plan)), function(i) {
    directory <- app_joint_gaussian_mixture_s1_oracle_worker_dir(scenario_root,
      plan$s1_oracle_worker_id[[i]])
    path <- file.path(directory, "origin_marginal_oracle.rds")
    data.frame(replicate_id = plan$replicate_id[[i]], dgp_seed = plan$dgp_seed[[i]],
      oracle_path = normalizePath(path, mustWork = TRUE),
      oracle_sha256 = app_sha256_file(path), stringsAsFactors = FALSE)
  }))
  app_joint_gaussian_mixture_s1_require(nrow(rows) == contract$oracle_workers &&
    all(rows$source_git_head == contract$scientific_head) &&
    all(rows$control_git_head == control$head) &&
    all(as.integer(rows$protected_rows_loaded) == 0L),
    "S1 oracle terminal identity failed")
  decision <- data.frame(status = "S1_ORACLE_READY", workers = nrow(rows),
    origins = length(contract$origins), protected_rows_opened = FALSE,
    scientific_head = contract$scientific_head, control_head = control$head,
    plan_sha256 = plan_hash, stringsAsFactors = FALSE)
  files <- c(scores = app_write_csv(rows, file.path(scenario_root,
      "s1_oracle_scores.csv")), registry = app_write_csv(registry,
      file.path(scenario_root, "s1_oracle_registry.csv")),
    health = app_write_csv(app_joint_gaussian_mixture_s1_oracle_health(scenario_root),
      file.path(scenario_root, "s1_oracle_health.csv")),
    decision = app_write_csv(decision, file.path(scenario_root,
      "s1_oracle_decision.csv")))
  manifest <- app_joint_shared_write_manifest(scenario_root, files,
    filename = "s1_oracle_final_manifest.csv")
  verified <- app_joint_shared_verify_manifest(scenario_root, manifest)
  app_joint_gaussian_mixture_s1_require(nrow(verified) == length(files) && all(verified$verified),
    "S1 oracle final manifest failed")
  app_write_csv(verified, file.path(scenario_root,
    "s1_oracle_final_manifest_verification.csv"))
  decision
}

app_joint_gaussian_mixture_s1_verify_oracles <- function(scenario_root, contract) {
  required <- file.path(scenario_root, c("s1_oracle_worker_plan.csv",
    "s1_oracle_plan.sha256", "s1_oracle_registry.csv", "s1_oracle_decision.csv",
    "s1_oracle_final_manifest.csv"))
  app_joint_gaussian_mixture_s1_require(all(file.exists(required)), "S1 oracle closeout is absent")
  verified <- app_joint_shared_verify_manifest(scenario_root, required[[5L]])
  decision <- app_read_csv(required[[4L]]); registry <- app_read_csv(required[[3L]])
  app_joint_gaussian_mixture_s1_require(nrow(verified) > 0L && all(verified$verified) &&
    nrow(decision) == 1L && decision$status[[1L]] == "S1_ORACLE_READY" &&
    as.integer(decision$workers[[1L]]) == contract$oracle_workers &&
    !app_as_bool_vec(decision$protected_rows_opened)[[1L]] &&
    nrow(registry) == contract$fixture_count && all(file.exists(registry$oracle_path)) &&
    all(vapply(seq_len(nrow(registry)), function(i) {
      app_sha256_file(registry$oracle_path[[i]]) == registry$oracle_sha256[[i]]
    }, logical(1L))), "S1 oracle identity or manifest failed")
  invisible(TRUE)
}

app_joint_gaussian_mixture_s1_max_difference <- function(a, b) {
  fields <- c("beta_mean", "beta_cov", "alpha_mean", "sigma_mean")
  max(vapply(fields, function(field) {
    x <- as.numeric(a[[field]]); y <- as.numeric(b[[field]])
    if (length(x) != length(y)) return(Inf)
    max(abs(x - y))
  }, numeric(1L)))
}

app_joint_gaussian_mixture_s1_score <- function(fixture, candidate, base_contract,
    origins, oracle, contract) {
  lower_row <- upper_row <- candidate
  lower_row$tau <- contract$tau[[1L]]; upper_row$tau <- contract$tau[[3L]]
  lower <- app_joint_gaussian_mixture_t1_score(fixture, lower_row, base_contract, origins,
    oracle, contract)
  upper <- app_joint_gaussian_mixture_t1_score(fixture, upper_row, base_contract, origins,
    oracle, contract)
  map <- c("full_time_index", "origin_index", "horizon", "y")
  app_joint_gaussian_mixture_s1_require(isTRUE(all.equal(lower$detail[, map], upper$detail[, map],
    tolerance = 0, check.attributes = FALSE)), "lower and upper forecast maps differ")
  median_difference <- max(abs(lower$detail$median_qhat - upper$detail$median_qhat))
  median_fit_difference <- app_joint_gaussian_mixture_s1_max_difference(lower$median_fit,
    upper$median_fit)
  app_joint_gaussian_mixture_s1_require(median_difference <= contract$median_path_tolerance &&
    median_fit_difference <= contract$median_path_tolerance &&
    lower$summary$feedback_path_sha256[[1L]] ==
      upper$summary$feedback_path_sha256[[1L]],
    "tail fits do not share one median response process")
  raw <- cbind(lower$detail$qhat, lower$detail$median_qhat, upper$detail$qhat)
  colnames(raw) <- paste0("q", contract$tau)
  monotone <- app_joint_qdesn_apply_monotone_contract(raw, contract$tau)
  canonical <- app_joint_recursive_oracle_point_score(oracle,
    monotone$qhat_contract, contract$tau, contract$weights)
  half_raw <- cbind(lower$detail$qhat_half, lower$detail$median_qhat_half,
    upper$detail$qhat_half)
  half <- app_joint_qdesn_apply_monotone_contract(half_raw, contract$tau)
  half_score <- app_joint_recursive_oracle_point_score(oracle, half$qhat_contract,
    contract$tau, contract$weights)
  raw_score <- app_joint_recursive_oracle_point_score(oracle, raw, contract$tau,
    contract$weights)
  shift <- abs(canonical$origin_marginal_dgp_integrated_acrps -
    half_score$origin_marginal_dgp_integrated_acrps) /
    max(abs(canonical$origin_marginal_dgp_integrated_acrps), 1e-12)
  identity <- list(
    posterior_target_sha256 = app_joint_qvp_sha256_text(paste(
      lower$summary$posterior_target_sha256, upper$summary$posterior_target_sha256,
      candidate$s1_model_id[[1L]], sep = "|")),
    effective_sampler_control_sha256 = app_joint_qvp_sha256_text(paste(
      lower$summary$effective_sampler_control_sha256,
      upper$summary$effective_sampler_control_sha256, contract$feedback_policy,
      sep = "|")),
    posterior_data_design_sha256 = lower$summary$posterior_data_design_sha256[[1L]])
  app_joint_gaussian_mixture_s1_require(identity$posterior_data_design_sha256 ==
    upper$summary$posterior_data_design_sha256[[1L]], "tail designs differ")
  summary <- cbind(candidate, data.frame(status = "completed",
    method = "matched_independent_al_rhs_vb_three_level_confirmation",
    forecast_operator = "canonical_al_tail_mixtures_on_shared_median_predictive_paths",
    feedback_policy = contract$feedback_policy,
    mixture_quantile_method = contract$mixture_method,
    n_analysis = lower$summary$n_analysis[[1L]],
    n_train = lower$summary$n_train[[1L]],
    n_calibration_scored = lower$summary$n_calibration_scored[[1L]],
    protected_rows_loaded = 0L, n_features = lower$summary$n_features[[1L]],
    effective_rank = lower$summary$effective_rank[[1L]],
    condition_number = lower$summary$condition_number[[1L]],
    recursive_state_saturation_fraction = max(
      lower$summary$recursive_state_saturation_fraction[[1L]],
      upper$summary$recursive_state_saturation_fraction[[1L]]),
    recursive_state_max_abs = max(lower$summary$recursive_state_max_abs[[1L]],
      upper$summary$recursive_state_max_abs[[1L]]),
    recursive_state_finite = lower$summary$recursive_state_finite[[1L]] &&
      upper$summary$recursive_state_finite[[1L]],
    posterior_components = contract$posterior_components,
    feedback_path_sha256 = lower$summary$feedback_path_sha256[[1L]],
    median_path_max_abs_difference = median_difference,
    median_fit_max_abs_difference = median_fit_difference,
    canonical_three_level_dgp_expected_quantile_score =
      canonical$origin_marginal_dgp_integrated_acrps,
    canonical_three_level_realized_quantile_score = canonical$realized_acrps,
    raw_three_level_dgp_expected_quantile_score =
      raw_score$origin_marginal_dgp_integrated_acrps,
    particle_half_canonical_dgp_score =
      half_score$origin_marginal_dgp_integrated_acrps,
    particle_half_relative_shift = shift,
    particle_stability_review = shift > contract$particle_half_review,
    lower_training_mae = lower$summary$training_tail_quantile_mae[[1L]],
    median_training_mae = mean(c(lower$summary$training_median_quantile_mae[[1L]],
      upper$summary$training_median_quantile_mae[[1L]])),
    upper_training_mae = upper$summary$training_tail_quantile_mae[[1L]],
    lower_horizon1_mae = lower$summary$horizon1_tail_quantile_mae[[1L]],
    median_horizon1_mae = mean(c(lower$summary$horizon1_median_quantile_mae[[1L]],
      upper$summary$horizon1_median_quantile_mae[[1L]])),
    upper_horizon1_mae = upper$summary$horizon1_tail_quantile_mae[[1L]],
    lower_recursive_mae = lower$summary$recursive_tail_quantile_mae[[1L]],
    median_recursive_mae = mean(c(lower$summary$recursive_median_quantile_mae[[1L]],
      upper$summary$recursive_median_quantile_mae[[1L]])),
    upper_recursive_mae = upper$summary$recursive_tail_quantile_mae[[1L]],
    raw_crossing_pairs = sum(monotone$raw_crossing$n_crossing_pairs),
    contract_crossing_pairs = sum(monotone$contract_crossing$n_crossing_pairs),
    n_adjusted_quantiles = monotone$n_adjusted_quantiles,
    mean_abs_monotone_adjustment = monotone$mean_abs_adjustment,
    max_abs_monotone_adjustment = monotone$max_abs_adjustment,
    normal_rhs_converged = lower$summary$normal_rhs_converged[[1L]] &&
      upper$summary$normal_rhs_converged[[1L]],
    median_converged = lower$summary$median_converged[[1L]] &&
      upper$summary$median_converged[[1L]],
    lower_tail_converged = lower$summary$tail_converged[[1L]],
    upper_tail_converged = upper$summary$tail_converged[[1L]],
    quantile_functionals_finite = all(is.finite(c(raw, monotone$qhat_contract,
      canonical$origin_marginal_dgp_integrated_acrps,
      canonical$realized_acrps))),
    posterior_target_sha256 = identity$posterior_target_sha256,
    effective_sampler_control_sha256 = identity$effective_sampler_control_sha256,
    posterior_data_design_sha256 = identity$posterior_data_design_sha256,
    runtime_seconds = lower$summary$runtime_seconds[[1L]] +
      upper$summary$runtime_seconds[[1L]],
    peak_rss_kib = max(lower$summary$peak_rss_kib[[1L]],
      upper$summary$peak_rss_kib[[1L]]), stringsAsFactors = FALSE))
  detail <- data.frame(full_time_index = lower$detail$full_time_index,
    origin_index = lower$detail$origin_index, horizon = lower$detail$horizon,
    y = lower$detail$y, q05_raw = raw[, 1L], q50_raw = raw[, 2L],
    q95_raw = raw[, 3L], q05_contract = monotone$qhat_contract[, 1L],
    q50_contract = monotone$qhat_contract[, 2L],
    q95_contract = monotone$qhat_contract[, 3L],
    true_q05 = lower$detail$true_origin_marginal_tail_quantile,
    true_q50 = lower$detail$true_origin_marginal_median,
    true_q95 = upper$detail$true_origin_marginal_tail_quantile,
    stringsAsFactors = FALSE)
  list(summary = summary, detail = detail, lower = lower, upper = upper)
}

app_joint_gaussian_mixture_s1_run_worker <- function(root, source_root, control_root,
    worker_id) {
  contract <- app_joint_gaussian_mixture_s1_read_contract(control_root)
  roots <- app_joint_gaussian_mixture_s1_roots(root, source_root, contract)
  scenario_root <- roots$scenario
  git_state <- app_joint_shared_git_state()
  app_joint_gaussian_mixture_s1_require(git_state$head[[1L]] == contract$scientific_head &&
    git_state$branch[[1L]] == contract$scientific_branch,
    "worker is not running from the frozen scientific source")
  control <- app_joint_gaussian_mixture_s1_control_state(control_root)
  expected_head <- Sys.getenv("JOINT_GAUSSIAN_MIXTURE_S1_CONTROL_HEAD", unset = "")
  app_joint_gaussian_mixture_s1_require(nzchar(expected_head) && control$head == expected_head,
    "worker control commit is not explicitly pinned")
  app_joint_gaussian_mixture_s1_verify_plan(scenario_root, contract)
  app_joint_gaussian_mixture_s1_verify_oracles(scenario_root, contract)
  plan <- app_read_csv(file.path(scenario_root, "s1_worker_plan.csv"))
  row <- plan[plan$s1_worker_id == as.integer(worker_id), , drop = FALSE]
  app_joint_gaussian_mixture_s1_require(nrow(row) == 1L, "worker ID is not unique")
  plan_hash <- app_joint_gaussian_mixture_s1_plan_hash(scenario_root, "s1")
  out <- app_joint_gaussian_mixture_s1_worker_dir(scenario_root, worker_id)
  if (app_joint_gaussian_mixture_s1_artifact_reusable(out, contract$scientific_head, plan_hash,
      control$head, control$module_sha256, "detail.csv")) return(invisible(out))
  tmp <- paste0(out, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE); app_ensure_dir(tmp)
  base <- app_joint_sw_read_contract(file.path(roots$source,
    "stronger_window_base_contract.csv"))
  registry <- app_read_csv(file.path(scenario_root, "s1_oracle_registry.csv"))
  oracle_row <- registry[registry$replicate_id == row$replicate_id[[1L]], , drop = FALSE]
  app_joint_gaussian_mixture_s1_require(nrow(oracle_row) == 1L &&
    file.exists(oracle_row$oracle_path[[1L]]) &&
    app_sha256_file(oracle_row$oracle_path[[1L]]) == oracle_row$oracle_sha256[[1L]],
    "worker oracle identity failed")
  oracle <- readRDS(oracle_row$oracle_path[[1L]])
  fixture <- readRDS(row$fixture_path[[1L]])
  origins <- as.integer(strsplit(row$origin_indices[[1L]], ";", fixed = TRUE)[[1L]])
  started <- Sys.time()
  captured <- app_joint_sw_capture_warnings(function() {
    tryCatch(app_joint_gaussian_mixture_s1_score(fixture, row, base, origins, oracle, contract),
      error = identity)
  })
  warnings <- captured$warnings
  if (inherits(captured$value, "error")) {
    summary <- cbind(row, data.frame(status = "contract_disqualified",
      disqualification_reason = conditionMessage(captured$value),
      protected_rows_loaded = 0L, recursive_state_finite = FALSE,
      canonical_three_level_dgp_expected_quantile_score = NA_real_,
      canonical_three_level_realized_quantile_score = NA_real_,
      lower_training_mae = NA_real_, median_training_mae = NA_real_,
      upper_training_mae = NA_real_, lower_horizon1_mae = NA_real_,
      median_horizon1_mae = NA_real_, upper_horizon1_mae = NA_real_,
      quantile_functionals_finite = FALSE, hard_functional_pass = FALSE,
      convergence_review_only = TRUE, particle_stability_review = TRUE,
      contract_crossing_pairs = NA_integer_, warning_count = length(warnings),
      warning_messages = paste(warnings, collapse = " | "),
      posterior_target_sha256 = "disqualified_before_target",
      effective_sampler_control_sha256 = "disqualified_before_control",
      runtime_seconds_total = as.numeric(difftime(Sys.time(), started, units = "secs")),
      stringsAsFactors = FALSE))
    detail <- NULL; result <- NULL
  } else {
    result <- captured$value; summary <- result$summary; detail <- result$detail
    summary$convergence_review_only <- !app_as_bool_vec(
      summary$normal_rhs_converged)[[1L]] ||
      !app_as_bool_vec(summary$median_converged)[[1L]] ||
      !app_as_bool_vec(summary$lower_tail_converged)[[1L]] ||
      !app_as_bool_vec(summary$upper_tail_converged)[[1L]] ||
      app_as_bool_vec(summary$particle_stability_review)[[1L]]
    summary$warning_count <- length(warnings)
    summary$warning_messages <- paste(warnings, collapse = " | ")
    summary$runtime_seconds_total <- as.numeric(difftime(Sys.time(), started,
      units = "secs"))
    summary$hard_functional_pass <- app_as_bool_vec(
      summary$quantile_functionals_finite)[[1L]] &&
      app_as_bool_vec(summary$recursive_state_finite)[[1L]] &&
      as.integer(summary$protected_rows_loaded[[1L]]) == 0L &&
      as.integer(summary$contract_crossing_pairs[[1L]]) == 0L
    summary$disqualification_reason <- ""
  }
  summary$source_git_head <- contract$scientific_head
  summary$source_git_branch <- git_state$branch[[1L]]
  summary$control_git_head <- control$head
  summary$control_git_branch <- control$branch
  summary$control_module_sha256 <- control$module_sha256
  summary$worker_plan_sha256 <- plan_hash
  summary$fixture_sha256 <- app_sha256_file(row$fixture_path[[1L]])
  summary$oracle_sha256 <- oracle_row$oracle_sha256[[1L]]
  summary$s1_oracle_manifest_sha256 <- app_sha256_file(file.path(scenario_root,
    "s1_oracle_final_manifest.csv"))
  files <- c(summary = app_write_csv(summary, file.path(tmp, "summary.csv")),
    warnings = app_write_csv(data.frame(warning_index = seq_along(warnings),
      warning_message = as.character(warnings), stringsAsFactors = FALSE),
      file.path(tmp, "warnings.csv")))
  if (!is.null(detail)) {
    files <- c(files, detail = app_write_csv(detail, file.path(tmp, "detail.csv")))
    compact <- list(lower_tail_fit = result$lower$tail_fit,
      median_fit = result$lower$median_fit, upper_tail_fit = result$upper$tail_fit,
      normal_initializer = result$lower$normal_initializer)
    path <- file.path(tmp, "compact_initializers.rds")
    saveRDS(compact, path, version = 3L, compress = "xz")
    files <- c(files, compact_initializers = path)
  }
  app_joint_shared_write_manifest(tmp, files)
  verified <- app_joint_shared_verify_manifest(tmp, file.path(tmp, "artifact_manifest.csv"))
  app_joint_gaussian_mixture_s1_require(nrow(verified) == length(files) && all(verified$verified),
    "S1 worker artifact manifest failed")
  writeLines("completed", file.path(tmp, "DONE"))
  if (dir.exists(out)) unlink(out, recursive = TRUE, force = TRUE)
  app_ensure_dir(dirname(out))
  if (!file.rename(tmp, out)) stop("Could not publish Gaussian-mixture S1 worker.", call. = FALSE)
  invisible(out)
}

app_joint_gaussian_mixture_s1_health <- function(scenario_root) {
  plan <- app_read_csv(file.path(scenario_root, "s1_worker_plan.csv"))
  dirs <- vapply(plan$s1_worker_id,
    function(id) app_joint_gaussian_mixture_s1_worker_dir(scenario_root, id), character(1L))
  complete <- vapply(dirs, function(x) file.exists(file.path(x, "DONE")), logical(1L))
  failed <- vapply(dirs, function(x) file.exists(file.path(x, "FAILED")), logical(1L))
  data.frame(stage = "gaussian_mixture_s1_matched_confirmation", expected = nrow(plan),
    completed = sum(complete), failed = sum(failed), remaining = nrow(plan) - sum(complete),
    status = if (all(complete) && !any(failed)) "complete" else if (any(failed))
      "failed" else "running", stringsAsFactors = FALSE)
}

app_joint_gaussian_mixture_s1_collect <- function(scenario_root) {
  plan <- app_read_csv(file.path(scenario_root, "s1_worker_plan.csv"))
  app_bind_rows_fill(lapply(plan$s1_worker_id, function(id) {
    path <- file.path(app_joint_gaussian_mixture_s1_worker_dir(scenario_root, id), "summary.csv")
    if (!file.exists(path)) stop(sprintf("S1 worker %d summary is absent.", id),
      call. = FALSE)
    app_read_csv(path)
  }))
}

app_joint_gaussian_mixture_s1_aggregate <- function(scores, contract) {
  groups <- split(scores, scores$s1_model_id)
  aggregate <- app_bind_rows_fill(lapply(groups, function(x) {
    meta <- x[1L, intersect(c("scenario_id", "candidate_id", "source_candidate_id",
      "s1_model_id", "qualification_role", "s1_role", "structural_signature",
      "architecture_signature", "D", "n", "retained_state_budget", "response_lags",
      "alpha", "rho", "pi_w", "pi_in", "input_scale", "normal_rhs_tau0",
      "rhs_tau0", "rhs_zeta2_profile", "rhs_zeta2_fixed", "prior_mode",
      "m1_quantile_spec_id", "al_tau0_multiplier"), names(x)), drop = FALSE]
    cbind(meta, data.frame(fixtures = nrow(x),
      canonical_dgp_score_mean = mean(x$canonical_three_level_dgp_expected_quantile_score),
      canonical_dgp_score_sd = stats::sd(x$canonical_three_level_dgp_expected_quantile_score),
      canonical_dgp_score_worst = max(x$canonical_three_level_dgp_expected_quantile_score),
      canonical_realized_score_mean = mean(x$canonical_three_level_realized_quantile_score),
      lower_training_mae_mean = mean(x$lower_training_mae),
      lower_training_mae_worst = max(x$lower_training_mae),
      median_training_mae_mean = mean(x$median_training_mae),
      median_training_mae_worst = max(x$median_training_mae),
      upper_training_mae_mean = mean(x$upper_training_mae),
      upper_training_mae_worst = max(x$upper_training_mae),
      lower_horizon1_mae_mean = mean(x$lower_horizon1_mae),
      lower_horizon1_mae_worst = max(x$lower_horizon1_mae),
      median_horizon1_mae_mean = mean(x$median_horizon1_mae),
      median_horizon1_mae_worst = max(x$median_horizon1_mae),
      upper_horizon1_mae_mean = mean(x$upper_horizon1_mae),
      upper_horizon1_mae_worst = max(x$upper_horizon1_mae),
      lower_recursive_mae_mean = mean(x$lower_recursive_mae),
      median_recursive_mae_mean = mean(x$median_recursive_mae),
      upper_recursive_mae_mean = mean(x$upper_recursive_mae),
      raw_crossing_pairs_sum = sum(x$raw_crossing_pairs),
      contract_crossing_pairs_sum = sum(x$contract_crossing_pairs),
      adjusted_quantiles_sum = sum(x$n_adjusted_quantiles),
      hard_functional_pass_all = all(app_as_bool_vec(x$hard_functional_pass)),
      convergence_review_fixtures = sum(app_as_bool_vec(x$convergence_review_only)),
      particle_review_fixtures = sum(app_as_bool_vec(x$particle_stability_review)),
      warning_count_sum = sum(as.integer(x$warning_count)), stringsAsFactors = FALSE))
  }))
  authority <- aggregate[aggregate$s1_model_id == contract$authority_id, , drop = FALSE]
  app_joint_gaussian_mixture_s1_require(nrow(authority) == 1L, "S1 authority aggregate is absent")
  limit <- function(value, relative, absolute) value + max(abs(value) * relative, absolute)
  for (prefix in c("lower", "upper")) {
    aggregate[[paste0(prefix, "_training_mean_limit")]] <- limit(
      authority[[paste0(prefix, "_training_mae_mean")]],
      contract$tail_fit_relative_margin, contract$tail_fit_absolute_margin)
    aggregate[[paste0(prefix, "_training_worst_limit")]] <- limit(
      authority[[paste0(prefix, "_training_mae_worst")]],
      contract$tail_fit_relative_margin, contract$tail_fit_absolute_margin)
  }
  aggregate$median_training_mean_limit <- limit(authority$median_training_mae_mean,
    contract$median_fit_relative_margin, contract$median_fit_absolute_margin)
  aggregate$median_training_worst_limit <- limit(authority$median_training_mae_worst,
    contract$median_fit_relative_margin, contract$median_fit_absolute_margin)
  for (prefix in c("lower", "median", "upper")) {
    aggregate[[paste0(prefix, "_horizon1_mean_limit")]] <- limit(
      authority[[paste0(prefix, "_horizon1_mae_mean")]],
      contract$horizon1_relative_margin, contract$horizon1_absolute_margin)
    aggregate[[paste0(prefix, "_horizon1_worst_limit")]] <- limit(
      authority[[paste0(prefix, "_horizon1_mae_worst")]],
      contract$horizon1_relative_margin, contract$horizon1_absolute_margin)
  }
  aggregate$fit_capable <- app_as_bool_vec(aggregate$hard_functional_pass_all) &
    aggregate$fixtures == contract$fixture_count &
    aggregate$lower_training_mae_mean <= aggregate$lower_training_mean_limit &
    aggregate$lower_training_mae_worst <= aggregate$lower_training_worst_limit &
    aggregate$median_training_mae_mean <= aggregate$median_training_mean_limit &
    aggregate$median_training_mae_worst <= aggregate$median_training_worst_limit &
    aggregate$upper_training_mae_mean <= aggregate$upper_training_mean_limit &
    aggregate$upper_training_mae_worst <= aggregate$upper_training_worst_limit &
    aggregate$lower_horizon1_mae_mean <= aggregate$lower_horizon1_mean_limit &
    aggregate$lower_horizon1_mae_worst <= aggregate$lower_horizon1_worst_limit &
    aggregate$median_horizon1_mae_mean <= aggregate$median_horizon1_mean_limit &
    aggregate$median_horizon1_mae_worst <= aggregate$median_horizon1_worst_limit &
    aggregate$upper_horizon1_mae_mean <= aggregate$upper_horizon1_mean_limit &
    aggregate$upper_horizon1_mae_worst <= aggregate$upper_horizon1_worst_limit &
    aggregate$contract_crossing_pairs_sum == 0L
  aggregate
}

app_joint_gaussian_mixture_s1_contrasts <- function(scores, aggregate, contract) {
  authority <- scores[scores$s1_model_id == contract$authority_id,
    c("replicate_id", "canonical_three_level_dgp_expected_quantile_score"), drop = FALSE]
  names(authority)[[2L]] <- "authority_score"
  challengers <- scores[scores$s1_model_id != contract$authority_id, , drop = FALSE]
  groups <- split(challengers, challengers$s1_model_id)
  out <- app_bind_rows_fill(lapply(groups, function(x) {
    paired <- merge(x[, c("s1_model_id", "replicate_id",
      "canonical_three_level_dgp_expected_quantile_score"), drop = FALSE], authority,
      by = "replicate_id", all = TRUE, sort = TRUE)
    delta <- paired$canonical_three_level_dgp_expected_quantile_score -
      paired$authority_score
    row <- aggregate[aggregate$s1_model_id == x$s1_model_id[[1L]], , drop = FALSE]
    data.frame(s1_model_id = x$s1_model_id[[1L]], fixtures = nrow(paired),
      challenger_score_mean = mean(paired$canonical_three_level_dgp_expected_quantile_score),
      authority_score_mean = mean(paired$authority_score), mean_delta = mean(delta),
      favorable_fixtures = sum(delta < -contract$score_tolerance),
      tied_fixtures = sum(abs(delta) <= contract$score_tolerance),
      unfavorable_fixtures = sum(delta > contract$score_tolerance),
      fit_capable = app_as_bool_vec(row$fit_capable)[[1L]],
      strict_mean_improvement = mean(delta) < -contract$score_tolerance,
      promotion_eligible = app_as_bool_vec(row$fit_capable)[[1L]] &&
        mean(delta) < -contract$score_tolerance &&
        sum(delta < -contract$score_tolerance) >= contract$minimum_favorable,
      stringsAsFactors = FALSE)
  }))
  out[order(out$mean_delta, out$s1_model_id), , drop = FALSE]
}

app_joint_gaussian_mixture_s1_validate_scores <- function(scores, scenario_root, contract,
    control) {
  required <- c("s1_worker_id", "s1_model_id", "replicate_id", "status",
    "source_git_head", "control_git_head", "control_module_sha256",
    "worker_plan_sha256", "posterior_target_sha256",
    "effective_sampler_control_sha256", "feedback_policy", "protected_rows_loaded",
    "canonical_three_level_dgp_expected_quantile_score", "hard_functional_pass")
  app_check_required_columns(scores, required, "Gaussian-mixture S1 terminal scores")
  plan_hash <- app_joint_gaussian_mixture_s1_plan_hash(scenario_root, "s1")
  app_joint_gaussian_mixture_s1_require(nrow(scores) == contract$model_workers &&
    !anyDuplicated(scores$s1_worker_id) && all(scores$status == "completed") &&
    all(scores$source_git_head == contract$scientific_head) &&
    all(scores$control_git_head == control$head) &&
    all(scores$control_module_sha256 == control$module_sha256) &&
    all(scores$worker_plan_sha256 == plan_hash) &&
    all(scores$feedback_policy == contract$feedback_policy) &&
    all(as.integer(scores$protected_rows_loaded) == 0L) &&
    all(is.finite(scores$canonical_three_level_dgp_expected_quantile_score)) &&
    all(nzchar(scores$posterior_target_sha256)) &&
    all(nzchar(scores$effective_sampler_control_sha256)) &&
    all(app_as_bool_vec(scores$hard_functional_pass)),
    "S1 terminal identity or functional gate failed")
  invisible(TRUE)
}

app_joint_gaussian_mixture_s1_finalize <- function(root, source_root, control_root,
    scientific_root = getwd()) {
  contract <- app_joint_gaussian_mixture_s1_read_contract(control_root)
  roots <- app_joint_gaussian_mixture_s1_roots(root, source_root, contract)
  scenario_root <- roots$scenario
  preflight <- app_joint_gaussian_mixture_s1_preflight(root, source_root, control_root,
    scientific_root, TRUE, TRUE)
  control <- app_joint_gaussian_mixture_s1_control_state(control_root)
  scores <- app_joint_gaussian_mixture_s1_collect(scenario_root)
  app_joint_gaussian_mixture_s1_validate_scores(scores, scenario_root, contract, control)
  aggregate <- app_joint_gaussian_mixture_s1_aggregate(scores, contract)
  contrasts <- app_joint_gaussian_mixture_s1_contrasts(scores, aggregate, contract)
  eligible <- contrasts[app_as_bool_vec(contrasts$promotion_eligible), , drop = FALSE]
  if (nrow(eligible)) {
    winner_id <- eligible$s1_model_id[[1L]]
    status <- "S1_COMPLETE_CHALLENGER_SELECTED_FINAL_VB_PENDING_NOT_LAUNCHED"
  } else {
    winner_id <- contract$authority_id
    status <- "S1_COMPLETE_AUTHORITY_RETAINED_FINAL_VB_PENDING_NOT_LAUNCHED"
  }
  selected <- aggregate[aggregate$s1_model_id == winner_id, , drop = FALSE]
  app_joint_gaussian_mixture_s1_require(nrow(selected) == 1L,
    "S1 selected model is not unique")
  decision <- data.frame(status = status, workers = nrow(scores), failed_workers = 0L,
    contract_disqualified_workers = 0L, authority_candidate_id = contract$authority_id,
    selected_model_id = winner_id, selected_role = selected$qualification_role[[1L]],
    selected_score = selected$canonical_dgp_score_mean[[1L]],
    authority_score = aggregate$canonical_dgp_score_mean[
      aggregate$s1_model_id == contract$authority_id][[1L]],
    fit_capable_challengers = sum(app_as_bool_vec(
      aggregate$fit_capable[aggregate$s1_model_id != contract$authority_id])),
    promotion_eligible_challengers = nrow(eligible),
    raw_crossing_pairs = sum(scores$raw_crossing_pairs),
    contract_crossing_pairs = sum(scores$contract_crossing_pairs),
    convergence_review_fixtures = sum(app_as_bool_vec(scores$convergence_review_only)),
    particle_review_fixtures = sum(app_as_bool_vec(scores$particle_stability_review)),
    final_vb_launched = FALSE, protected_rows_opened = FALSE, article_updated = FALSE,
    scientific_head = contract$scientific_head, control_head = control$head,
    stringsAsFactors = FALSE)
  files <- c(scores = app_write_csv(scores, file.path(scenario_root, "s1_scores.csv")),
    aggregate = app_write_csv(aggregate, file.path(scenario_root, "s1_aggregate.csv")),
    contrasts = app_write_csv(contrasts, file.path(scenario_root, "s1_contrasts.csv")),
    selected = app_write_csv(selected, file.path(scenario_root, "s1_selected_spec.csv")),
    decision = app_write_csv(decision, file.path(scenario_root, "s1_decision.csv")),
    health = app_write_csv(app_joint_gaussian_mixture_s1_health(scenario_root),
      file.path(scenario_root, "s1_health.csv")),
    preflight = app_write_csv(preflight, file.path(scenario_root, "s1_preflight.csv")))
  manifest <- app_joint_shared_write_manifest(scenario_root, files,
    filename = "s1_final_manifest.csv")
  verified <- app_joint_shared_verify_manifest(scenario_root, manifest)
  app_joint_gaussian_mixture_s1_require(nrow(verified) == length(files) && all(verified$verified),
    "S1 final manifest failed")
  app_write_csv(verified, file.path(scenario_root,
    "s1_final_manifest_verification.csv"))
  decision
}
