# Operator-aligned lower and upper AL qualification after Gaussian-mixture M1.

app_joint_gaussian_mixture_t1_contract_path <- function(control_root = app_path()) file.path(
  control_root, "application", "config", "joint_qdesn_gaussian_mixture_t1_v1_execution.csv")

app_joint_gaussian_mixture_t1_require <- function(ok, message) {
  if (!isTRUE(ok)) stop(paste("JOINT_GAUSSIAN_MIXTURE_T1:", message), call. = FALSE)
}

app_joint_gaussian_mixture_t1_read_contract <- function(control_root = app_path()) {
  table <- app_read_csv(app_joint_gaussian_mixture_t1_contract_path(control_root))
  app_check_required_columns(table, c("section", "name", "value", "type", "description"),
    "Gaussian-mixture T1 contract")
  if (anyDuplicated(table$name)) stop("Gaussian-mixture T1 contract fields are duplicated.",
    call. = FALSE)
  value <- function(name) {
    row <- table[table$name == name, , drop = FALSE]
    if (nrow(row) != 1L) stop(sprintf("Gaussian-mixture T1 field '%s' is not unique.", name),
      call. = FALSE)
    as.character(row$value[[1L]])
  }
  intvec <- function(name) as.integer(strsplit(value(name), ";", fixed = TRUE)[[1L]])
  numvec <- function(name) as.numeric(strsplit(value(name), ";", fixed = TRUE)[[1L]])
  charvec <- function(name) strsplit(value(name), ";", fixed = TRUE)[[1L]]
  out <- list(table = table, version = value("control_version"),
    scenario_id = value("scenario_id"), scientific_head = value("required_scientific_head"),
    scientific_branch = value("required_scientific_branch"),
    control_parent_head = value("required_control_parent_head"),
    control_branch = value("required_control_branch"),
    m1_module_sha256 = value("required_m1_module_sha256"),
    m1_manifest_sha256 = value("required_m1_manifest_sha256"),
    m1_decision_sha256 = value("required_m1_decision_sha256"),
    m1_selected_sha256 = value("required_m1_selected_sha256"),
    m1_initializer_sha256 = value("required_m1_initializer_registry_sha256"),
    t1_plan_sha256 = value("required_t1_plan_sha256"),
    t1_fixture_sha256 = value("required_t1_fixture_manifest_sha256"),
    execution_contract_sha256 = value("required_execution_contract_sha256"),
    source_contract_sha256 = value("required_source_contract_sha256"),
    source_base_contract_sha256 = value("required_source_base_contract_sha256"),
    selected_profile_ids = charvec("selected_quantile_spec_ids"),
    selected_architecture_ids = charvec("selected_architecture_ids"),
    profile_count = as.integer(value("selected_profile_count")),
    fixture_count = as.integer(value("fixture_count")),
    reservoir_seed_offsets = intvec("reservoir_seed_offsets"),
    origins = intvec("calibration_origins"), tail_levels = numvec("tail_levels"),
    oracle_workers = as.integer(value("t1_oracle_worker_count")),
    t1_workers = as.integer(value("t1_worker_count")),
    t1_advance = as.integer(value("t1_advance_count")),
    t1_minimum_advance = as.integer(value("t1_minimum_advance_count")),
    s1_fixture_count = as.integer(value("s1_fixture_count")),
    s1_seed_offset = as.integer(value("s1_fixture_seed_offset")),
    median_fit_relative_margin = as.numeric(value("median_fit_relative_margin")),
    median_fit_absolute_margin = as.numeric(value("median_fit_absolute_margin")),
    tail_fit_relative_margin = as.numeric(value("tail_fit_relative_margin")),
    tail_fit_absolute_margin = as.numeric(value("tail_fit_absolute_margin")),
    horizon1_relative_margin = as.numeric(value("horizon1_relative_margin")),
    horizon1_absolute_margin = as.numeric(value("horizon1_absolute_margin")),
    score_tolerance = as.numeric(value("score_improvement_tolerance")),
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
    three_level_weights = numvec("three_level_weights"),
    primary_score = value("primary_score"), secondary_score = value("secondary_score"),
    maximum_workers = as.integer(value("maximum_physical_workers")),
    minimum_reserved_cores = as.integer(value("minimum_reserved_physical_cores")),
    minimum_data_free_gib = as.numeric(value("minimum_data_free_gib")),
    minimum_memory_gib = as.numeric(value("minimum_available_memory_gib")),
    pinned_r_version = value("pinned_r_version"), median_tau = 0.5)
  valid <- identical(out$version, "joint_qdesn_gaussian_mixture_t1_v1") &&
    identical(out$scenario_id, "gaussian_mixture_bridge") && out$profile_count == 3L &&
    length(out$selected_profile_ids) == out$profile_count &&
    !anyDuplicated(out$selected_profile_ids) &&
    length(out$selected_architecture_ids) >= 1L &&
    !anyDuplicated(out$selected_architecture_ids) &&
    out$fixture_count == 3L && identical(out$reservoir_seed_offsets, c(0L, 101L, 202L)) &&
    identical(out$origins, 1:10) && identical(out$tail_levels, c(0.05, 0.95)) &&
    out$oracle_workers == out$fixture_count &&
    out$t1_workers == out$profile_count * length(out$tail_levels) *
      out$fixture_count * length(out$reservoir_seed_offsets) &&
    out$t1_advance == 2L && out$t1_minimum_advance == 1L &&
    out$t1_minimum_advance <= out$t1_advance && out$s1_fixture_count == 5L &&
    out$normal_max_iter == 500L && out$al_max_iter == 500L &&
    out$normal_tolerance == 0.001 && out$al_tolerance == 0.001 &&
    out$posterior_components == 32L && out$posterior_components %% 2L == 0L &&
    identical(out$mixture_method, "exact_al_cdf_root") &&
    identical(out$feedback_policy, "median_al_posterior_predictive_path") &&
    isTRUE(all.equal(out$three_level_weights, c(0.25, 0.50, 0.25))) &&
    identical(out$primary_score, "three_level_dgp_expected_quantile_score")
  if (!valid) stop("Gaussian-mixture T1 contract is malformed.", call. = FALSE)
  out
}

app_joint_gaussian_mixture_t1_control_state <- function(control_root) {
  git <- function(...) {
    out <- system2("git", c("-C", control_root, ...), stdout = TRUE, stderr = TRUE)
    if (!length(out) || !is.null(attr(out, "status"))) {
      stop("Could not read the Gaussian-mixture T1 control Git state.", call. = FALSE)
    }
    trimws(out[[1L]])
  }
  list(head = git("rev-parse", "HEAD"), branch = git("branch", "--show-current"),
    module_sha256 = app_sha256_file(file.path(control_root, "application", "R",
      "joint_qdesn_gaussian_mixture_t1_v1.R")))
}

app_joint_gaussian_mixture_t1_scenario_root <- function(root, contract) {
  path <- file.path(normalizePath(root, mustWork = TRUE), "scenarios",
    contract$scenario_id)
  app_joint_gaussian_mixture_t1_require(dir.exists(path),
    "Gaussian-mixture scenario runtime is absent")
  normalizePath(path, mustWork = TRUE)
}

app_joint_gaussian_mixture_t1_roots <- function(root, source_root, contract) {
  runtime <- normalizePath(root, mustWork = TRUE)
  source <- normalizePath(source_root, mustWork = TRUE)
  list(runtime = runtime, source = source,
    scenario = app_joint_gaussian_mixture_t1_scenario_root(runtime, contract),
    source_scenario = app_joint_gaussian_mixture_t1_scenario_root(source, contract))
}

app_joint_gaussian_mixture_t1_verify_m1 <- function(scenario_root, source_root,
    source_scenario, control_root, contract) {
  runtime_names <- c("m1_final_manifest.csv", "m1_decision.csv", "m1_selected.csv",
    "m1_selected_initializer_registry.csv", "t1_worker_plan.csv",
    "t1_fixture_manifest.csv")
  runtime_paths <- file.path(scenario_root, runtime_names)
  source_paths <- c(file.path(source_scenario, "frozen_execution_contract.csv"),
    file.path(source_root, "frozen_contract.csv"),
    file.path(source_root, "stronger_window_base_contract.csv"))
  paths <- c(runtime_paths, source_paths)
  expected <- c(contract$m1_manifest_sha256, contract$m1_decision_sha256,
    contract$m1_selected_sha256, contract$m1_initializer_sha256,
    contract$t1_plan_sha256, contract$t1_fixture_sha256,
    contract$execution_contract_sha256, contract$source_contract_sha256,
    contract$source_base_contract_sha256)
  app_joint_gaussian_mixture_t1_require(all(file.exists(paths)) &&
    identical(unname(vapply(paths, app_sha256_file, character(1L))), expected),
    "M1 closeout or T1 frozen input identity changed")
  app_joint_gaussian_mixture_t1_require(app_sha256_file(file.path(control_root, "application", "R",
    "joint_qdesn_gaussian_mixture_m1_v1.R")) == contract$m1_module_sha256,
    "inherited M1 helper implementation changed")
  verified <- app_joint_shared_verify_manifest(scenario_root, runtime_paths[[1L]])
  app_joint_gaussian_mixture_t1_require(nrow(verified) > 0L && all(verified$verified),
    "M1 final manifest no longer verifies")
  decision <- app_read_csv(runtime_paths[[2L]])
  selected <- app_read_csv(runtime_paths[[3L]])
  plan <- app_read_csv(runtime_paths[[5L]])
  fixtures <- app_read_csv(runtime_paths[[6L]])
  app_joint_gaussian_mixture_t1_require(nrow(decision) == 1L &&
    identical(decision$status[[1L]], "M1_COMPLETE_T1_FROZEN_NOT_LAUNCHED") &&
    as.integer(decision$workers[[1L]]) == 216L &&
    as.integer(decision$failed_workers[[1L]]) == 0L &&
    as.integer(decision$selected_profiles[[1L]]) == contract$profile_count &&
    as.integer(decision$t1_workers[[1L]]) == contract$t1_workers &&
    !app_as_bool_vec(decision$t1_launched)[[1L]] &&
    !app_as_bool_vec(decision$protected_rows_opened)[[1L]] &&
    !app_as_bool_vec(decision$article_updated)[[1L]],
    "M1 decision does not authorize T1 preparation")
  app_joint_gaussian_mixture_t1_require(nrow(selected) == contract$profile_count &&
    setequal(selected$quantile_spec_id, contract$selected_profile_ids) &&
    setequal(unique(selected$candidate_id), contract$selected_architecture_ids) &&
    setequal(selected$quantile_spec_id, unique(plan$m1_quantile_spec_id)),
    "M1 shortlist and T1 profile identities disagree")
  app_joint_gaussian_mixture_t1_require(nrow(fixtures) == contract$fixture_count &&
    all(as.integer(fixtures$protected_rows_persisted) == 0L) &&
    all(file.exists(fixtures$fixture_path)) &&
    all(vapply(seq_len(nrow(fixtures)), function(i) {
      app_sha256_file(fixtures$fixture_path[[i]]) == fixtures$sha256[[i]]
    }, logical(1L))), "T1 fixtures are incomplete or changed")
  invisible(TRUE)
}

app_joint_gaussian_mixture_t1_plan_audit <- function(scenario_root, contract) {
  app_joint_aoa_verify_plan(scenario_root, "t1")
  plan <- app_read_csv(file.path(scenario_root, "t1_worker_plan.csv"))
  app_check_required_columns(plan, c("t1_worker_id", "m1_quantile_spec_id",
    "candidate_id", "tau", "replicate_id", "dgp_seed", "reservoir_seed_offset",
    "fixture_path", "origin_indices", "rhs_tau0", "normal_rhs_tau0"),
    "Gaussian-mixture T1 plan")
  context <- paste(plan$m1_quantile_spec_id, plan$tau, plan$replicate_id,
    plan$reservoir_seed_offset, sep = "::")
  checks <- c(rows = nrow(plan) == contract$t1_workers,
    ids = identical(sort(as.integer(plan$t1_worker_id)), seq_len(contract$t1_workers)),
    selected_architectures = setequal(unique(plan$candidate_id),
      contract$selected_architecture_ids),
    profiles = setequal(unique(plan$m1_quantile_spec_id),
      contract$selected_profile_ids),
    tails = identical(sort(unique(as.numeric(plan$tau))), contract$tail_levels),
    fixtures = length(unique(plan$replicate_id)) == contract$fixture_count,
    offsets = identical(sort(unique(as.integer(plan$reservoir_seed_offset))),
      contract$reservoir_seed_offsets),
    contexts_per_profile_tail = all(table(plan$m1_quantile_spec_id, plan$tau) ==
      contract$fixture_count * length(contract$reservoir_seed_offsets)),
    unique_contexts = !anyDuplicated(context),
    origins = all(plan$origin_indices == paste(contract$origins, collapse = ";")),
    fixtures_exist = all(file.exists(plan$fixture_path)),
    no_protected_paths = !any(grepl("final|evaluation|arm_b", plan$fixture_path,
      ignore.case = TRUE)),
    no_protected_rows = all(as.integer(plan$protected_rows_persisted) == 0L),
    finite_scales = all(is.finite(plan$rhs_tau0) & plan$rhs_tau0 > 0 &
      is.finite(plan$normal_rhs_tau0) & plan$normal_rhs_tau0 > 0))
  data.frame(check = names(checks), passed = unname(checks), stringsAsFactors = FALSE)
}

app_joint_gaussian_mixture_t1_preflight <- function(root, source_root, control_root,
    scientific_root = getwd(), require_oracle = FALSE) {
  contract <- app_joint_gaussian_mixture_t1_read_contract(control_root)
  roots <- app_joint_gaussian_mixture_t1_roots(root, source_root, contract)
  scenario_root <- roots$scenario
  observed_head <- trimws(system2("git", c("-C", scientific_root, "rev-parse", "HEAD"),
    stdout = TRUE)[[1L]])
  observed_branch <- trimws(system2("git", c("-C", scientific_root,
    "branch", "--show-current"), stdout = TRUE)[[1L]])
  app_joint_gaussian_mixture_t1_require(identical(observed_head, contract$scientific_head) &&
    identical(observed_branch, contract$scientific_branch),
    "scientific scorer worktree is not frozen")
  app_joint_gaussian_mixture_t1_verify_m1(scenario_root, roots$source,
    roots$source_scenario, control_root, contract)
  audit <- app_joint_gaussian_mixture_t1_plan_audit(scenario_root, contract)
  app_joint_gaussian_mixture_t1_require(all(audit$passed), "T1 plan audit failed")
  if (require_oracle) app_joint_gaussian_mixture_t1_verify_oracles(scenario_root, contract)
  data.frame(status = "GAUSSIAN_MIXTURE_T1_PREFLIGHT_PASS", workers = contract$t1_workers,
    profiles = contract$profile_count, tails = length(contract$tail_levels),
    fixtures = contract$fixture_count,
    reservoir_seeds = length(contract$reservoir_seed_offsets),
    origins = length(contract$origins), posterior_components = contract$posterior_components,
    oracle_required = require_oracle,
    selected_quantile_spec_ids = paste(contract$selected_profile_ids, collapse = ";"),
    selected_architecture_ids = paste(contract$selected_architecture_ids, collapse = ";"),
    protected_rows_opened = FALSE, scientific_head = contract$scientific_head,
    stringsAsFactors = FALSE)
}

app_joint_gaussian_mixture_t1_oracle_plan_hash <- function(scenario_root) {
  path <- file.path(scenario_root, "t1_oracle_plan.sha256")
  if (!file.exists(path)) stop("T1 oracle plan hash is absent.", call. = FALSE)
  readLines(path, warn = FALSE)[[1L]]
}

app_joint_gaussian_mixture_t1_prepare_oracles <- function(root, source_root, control_root,
    scientific_root = getwd()) {
  contract <- app_joint_gaussian_mixture_t1_read_contract(control_root)
  roots <- app_joint_gaussian_mixture_t1_roots(root, source_root, contract)
  scenario_root <- roots$scenario
  app_joint_gaussian_mixture_t1_preflight(root, source_root, control_root,
    scientific_root, FALSE)
  fixtures <- app_read_csv(file.path(scenario_root, "t1_fixture_manifest.csv"))
  execution <- app_joint_aoa_read_execution_contract(file.path(roots$source_scenario,
    "frozen_execution_contract.csv"))
  plan <- fixtures[, c("scenario_id", "replicate_id", "dgp_seed", "fixture_path",
    "sha256", "protected_rows_persisted"), drop = FALSE]
  names(plan)[names(plan) == "sha256"] <- "fixture_sha256"
  plan$t1_oracle_worker_id <- seq_len(nrow(plan))
  plan$origin_indices <- paste(contract$origins, collapse = ";")
  plan$oracle_seed_base <- as.integer(plan$dgp_seed) + execution$oracle_seed_offset
  app_joint_gaussian_mixture_t1_require(nrow(plan) == contract$oracle_workers &&
    !anyDuplicated(plan$t1_oracle_worker_id) &&
    all(as.integer(plan$protected_rows_persisted) == 0L),
    "T1 oracle plan cardinality failed")
  plan_path <- file.path(scenario_root, "t1_oracle_worker_plan.csv")
  hash_path <- file.path(scenario_root, "t1_oracle_plan.sha256")
  if (file.exists(plan_path) || file.exists(hash_path)) {
    app_joint_gaussian_mixture_t1_require(file.exists(plan_path) && file.exists(hash_path) &&
      isTRUE(all.equal(app_read_csv(plan_path), plan, check.attributes = FALSE)) &&
      identical(readLines(hash_path, warn = FALSE)[[1L]], app_sha256_file(plan_path)),
      "existing T1 oracle plan changed")
  } else {
    app_write_csv(plan, plan_path)
    writeLines(app_sha256_file(plan_path), hash_path)
  }
  data.frame(status = "T1_ORACLE_PLAN_FROZEN", workers = nrow(plan),
    origins = length(contract$origins), plan_sha256 = app_sha256_file(plan_path),
    protected_rows_opened = FALSE, stringsAsFactors = FALSE)
}

app_joint_gaussian_mixture_t1_oracle_worker_dir <- function(scenario_root, worker_id) file.path(
  scenario_root, "t1_oracle_workers", sprintf("worker_%05d", as.integer(worker_id)))

app_joint_gaussian_mixture_t1_worker_dir <- function(scenario_root, worker_id) file.path(
  scenario_root, "t1_workers", sprintf("worker_%05d", as.integer(worker_id)))

app_joint_gaussian_mixture_t1_artifact_reusable <- function(directory, scientific_head,
    plan_sha256, control_head, control_module_sha256, required = "summary.csv") {
  files <- file.path(directory, c("DONE", "artifact_manifest.csv", required))
  if (!all(file.exists(files)) ||
      !app_joint_aoa_worker_reusable(directory, scientific_head, plan_sha256)) return(FALSE)
  summary <- tryCatch(app_read_csv(file.path(directory, "summary.csv")),
    error = function(e) NULL)
  !is.null(summary) && nrow(summary) == 1L &&
    identical(summary$control_git_head[[1L]], control_head) &&
    identical(summary$control_module_sha256[[1L]], control_module_sha256)
}

app_joint_gaussian_mixture_t1_run_oracle <- function(root, source_root, control_root, worker_id) {
  contract <- app_joint_gaussian_mixture_t1_read_contract(control_root)
  roots <- app_joint_gaussian_mixture_t1_roots(root, source_root, contract)
  scenario_root <- roots$scenario
  git_state <- app_joint_shared_git_state()
  app_joint_gaussian_mixture_t1_require(identical(git_state$head[[1L]], contract$scientific_head) &&
    identical(git_state$branch[[1L]], contract$scientific_branch),
    "oracle worker is not running from the frozen scientific source")
  control <- app_joint_gaussian_mixture_t1_control_state(control_root)
  expected_head <- Sys.getenv("JOINT_GAUSSIAN_MIXTURE_T1_CONTROL_HEAD", unset = "")
  app_joint_gaussian_mixture_t1_require(nzchar(expected_head) && identical(control$head, expected_head),
    "oracle control commit is not explicitly pinned")
  plan <- app_read_csv(file.path(scenario_root, "t1_oracle_worker_plan.csv"))
  row <- plan[plan$t1_oracle_worker_id == as.integer(worker_id), , drop = FALSE]
  app_joint_gaussian_mixture_t1_require(nrow(row) == 1L, "oracle worker ID is not unique")
  plan_hash <- app_joint_gaussian_mixture_t1_oracle_plan_hash(scenario_root)
  out <- app_joint_gaussian_mixture_t1_oracle_worker_dir(scenario_root, worker_id)
  if (app_joint_gaussian_mixture_t1_artifact_reusable(out, contract$scientific_head, plan_hash,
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
  app_joint_gaussian_mixture_t1_require(
    isTRUE(all.equal(as.numeric(selector$y), as.numeric(full$y[index]), tolerance = 0)) &&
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
  app_joint_gaussian_mixture_t1_require(identical(oracle$diagnostics$status[[1L]], "pass") &&
    identical(oracle$forecast_map, forecast_map),
    "fresh T1 oracle failed its stability or map gate")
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
  app_joint_gaussian_mixture_t1_require(nrow(verified) == length(files) && all(verified$verified),
    "T1 oracle worker artifact manifest failed")
  writeLines("completed", file.path(tmp, "DONE"))
  if (dir.exists(out)) unlink(out, recursive = TRUE, force = TRUE)
  app_ensure_dir(dirname(out))
  if (!file.rename(tmp, out)) stop("Could not publish T1 oracle worker.", call. = FALSE)
  invisible(out)
}

app_joint_gaussian_mixture_t1_oracle_health <- function(scenario_root) {
  plan <- app_read_csv(file.path(scenario_root, "t1_oracle_worker_plan.csv"))
  dirs <- vapply(plan$t1_oracle_worker_id,
    function(id) app_joint_gaussian_mixture_t1_oracle_worker_dir(scenario_root, id), character(1L))
  complete <- vapply(dirs, function(x) file.exists(file.path(x, "DONE")), logical(1L))
  failed <- vapply(dirs, function(x) file.exists(file.path(x, "FAILED")), logical(1L))
  data.frame(stage = "t1_origin_marginal_oracle", expected = nrow(plan),
    completed = sum(complete), failed = sum(failed), remaining = nrow(plan) - sum(complete),
    status = if (all(complete) && !any(failed)) "complete" else if (any(failed))
      "failed" else "running", stringsAsFactors = FALSE)
}

app_joint_gaussian_mixture_t1_finalize_oracles <- function(root, control_root) {
  contract <- app_joint_gaussian_mixture_t1_read_contract(control_root)
  scenario_root <- app_joint_gaussian_mixture_t1_scenario_root(root, contract)
  control <- app_joint_gaussian_mixture_t1_control_state(control_root)
  expected_head <- Sys.getenv("JOINT_GAUSSIAN_MIXTURE_T1_CONTROL_HEAD", unset = "")
  app_joint_gaussian_mixture_t1_require(nzchar(expected_head) && identical(control$head, expected_head),
    "oracle finalizer control identity failed")
  plan <- app_read_csv(file.path(scenario_root, "t1_oracle_worker_plan.csv"))
  plan_hash <- app_joint_gaussian_mixture_t1_oracle_plan_hash(scenario_root)
  rows <- app_bind_rows_fill(lapply(plan$t1_oracle_worker_id, function(id) {
    directory <- app_joint_gaussian_mixture_t1_oracle_worker_dir(scenario_root, id)
    app_joint_gaussian_mixture_t1_require(app_joint_gaussian_mixture_t1_artifact_reusable(directory,
      contract$scientific_head, plan_hash, control$head, control$module_sha256,
      "origin_marginal_oracle.rds"), sprintf("oracle worker %d is incomplete", id))
    app_read_csv(file.path(directory, "summary.csv"))
  }))
  registry <- app_bind_rows_fill(lapply(seq_len(nrow(plan)), function(i) {
    directory <- app_joint_gaussian_mixture_t1_oracle_worker_dir(scenario_root,
      plan$t1_oracle_worker_id[[i]])
    path <- file.path(directory, "origin_marginal_oracle.rds")
    data.frame(replicate_id = plan$replicate_id[[i]], dgp_seed = plan$dgp_seed[[i]],
      oracle_path = normalizePath(path, mustWork = TRUE),
      oracle_sha256 = app_sha256_file(path), stringsAsFactors = FALSE)
  }))
  app_joint_gaussian_mixture_t1_require(nrow(rows) == contract$oracle_workers &&
    all(as.integer(rows$protected_rows_loaded) == 0L) &&
    all(rows$source_git_head == contract$scientific_head) &&
    all(rows$control_git_head == expected_head), "oracle terminal identity failed")
  decision <- data.frame(status = "T1_ORACLE_READY", workers = nrow(rows),
    origins = length(contract$origins), protected_rows_opened = FALSE,
    scientific_head = contract$scientific_head, control_head = expected_head,
    plan_sha256 = plan_hash, stringsAsFactors = FALSE)
  files <- c(scores = app_write_csv(rows, file.path(scenario_root,
      "t1_oracle_scores.csv")), registry = app_write_csv(registry,
      file.path(scenario_root, "t1_oracle_registry.csv")),
    health = app_write_csv(app_joint_gaussian_mixture_t1_oracle_health(scenario_root),
      file.path(scenario_root, "t1_oracle_health.csv")),
    decision = app_write_csv(decision, file.path(scenario_root,
      "t1_oracle_decision.csv")))
  manifest <- app_joint_shared_write_manifest(scenario_root, files,
    filename = "t1_oracle_final_manifest.csv")
  verified <- app_joint_shared_verify_manifest(scenario_root, manifest)
  app_joint_gaussian_mixture_t1_require(nrow(verified) == length(files) && all(verified$verified),
    "T1 oracle final manifest failed")
  app_write_csv(verified, file.path(scenario_root,
    "t1_oracle_final_manifest_verification.csv"))
  decision
}

app_joint_gaussian_mixture_t1_verify_oracles <- function(scenario_root, contract) {
  required <- file.path(scenario_root, c("t1_oracle_worker_plan.csv",
    "t1_oracle_plan.sha256", "t1_oracle_registry.csv", "t1_oracle_decision.csv",
    "t1_oracle_final_manifest.csv"))
  app_joint_gaussian_mixture_t1_require(all(file.exists(required)), "T1 oracle closeout is absent")
  verified <- app_joint_shared_verify_manifest(scenario_root, required[[5L]])
  decision <- app_read_csv(required[[4L]])
  registry <- app_read_csv(required[[3L]])
  app_joint_gaussian_mixture_t1_require(nrow(verified) > 0L && all(verified$verified) &&
    nrow(decision) == 1L && identical(decision$status[[1L]], "T1_ORACLE_READY") &&
    as.integer(decision$workers[[1L]]) == contract$oracle_workers &&
    !app_as_bool_vec(decision$protected_rows_opened)[[1L]] &&
    nrow(registry) == contract$fixture_count && all(file.exists(registry$oracle_path)) &&
    all(vapply(seq_len(nrow(registry)), function(i) {
      app_sha256_file(registry$oracle_path[[i]]) == registry$oracle_sha256[[i]]
    }, logical(1L))), "T1 oracle identity or manifest failed")
  invisible(TRUE)
}

app_joint_gaussian_mixture_t1_tail_alpha <- function(normal, tau) {
  as.numeric(normal$alpha_mean + normal$residual_sd * stats::qnorm(tau))
}

app_joint_gaussian_mixture_t1_fit_tail <- function(design, candidate, normal, median_fit,
    tau, contract) {
  tr <- design$train_local
  alpha <- app_joint_gaussian_mixture_t1_tail_alpha(normal, tau)
  location <- as.numeric(alpha + design$Z[tr, , drop = FALSE] %*% normal$beta_mean)
  sigma <- max(mean(app_check_loss(design$y[tr], location, tau)),
    normal$residual_sd * 1e-4, as.numeric(median_fit$sigma_mean[[1L]]), 1e-8)
  init <- median_fit
  init$alpha_mean <- alpha
  init$sigma_mean <- sigma
  init$iterations_completed <- 0L
  app_joint_qvp_fit_al_vb_tiny(y = design$y[tr],
    Z = design$Z[tr, , drop = FALSE], tau = tau,
    max_iter = contract$al_max_iter, min_iter = contract$al_min_iter,
    tol = contract$al_tolerance, kappa = 1,
    tau0 = as.numeric(candidate$rhs_tau0[[1L]]), zeta2 = normal$zeta2,
    slab_fixed = normal$slab_fixed, a_sigma = contract$a_sigma,
    b_sigma = contract$b_sigma, alpha_prior_mean = alpha,
    alpha_prior_sd = normal$alpha_prior_sd, alpha_min_spacing = 0,
    max_dense_dim = ncol(design$Z), rhs_vb_inner = contract$rhs_vb_inner,
    rhs_freeze_iters = 0L, init = app_joint_shared_quantile_reset_init(init))
}

app_joint_gaussian_mixture_t1_component_step <- function(z, median_components,
    tail_components, transition_uniform, tau) {
  median_location <- median_components$alpha + rowSums(z * median_components$beta)
  tail_location <- tail_components$alpha + rowSums(z * tail_components$beta)
  generated <- median_location + median_components$sigma * app_joint_qvp_qal(
    app_joint_gaussian_mixture_m1_open_uniform(transition_uniform), 0.5)
  list(median_location = median_location, tail_location = tail_location,
    generated_feedback = generated,
    median_qhat = app_joint_gaussian_mixture_m1_al_mixture_quantile(median_location,
      median_components$sigma, 0.5, 0.5),
    tail_qhat = app_joint_gaussian_mixture_m1_al_mixture_quantile(tail_location,
      tail_components$sigma, tau, tau))
}

app_joint_gaussian_mixture_t1_recursive_mixture <- function(design, fixture, median_fit,
    tail_fit, tau, base_contract, origin_indices, contract,
    median_posterior_seed, tail_posterior_seed, transition_seed) {
  blocks <- app_joint_sw_origin_rows(design, origin_indices,
    base_contract$calibration_max_lead)
  score_local <- unlist(blocks, use.names = FALSE)
  n_score <- length(score_local); M <- contract$posterior_components
  median_components <- app_joint_gaussian_mixture_m1_posterior_components(median_fit, M,
    median_posterior_seed)
  tail_components <- app_joint_gaussian_mixture_m1_posterior_components(tail_fit, M,
    tail_posterior_seed)
  set.seed(as.integer(transition_seed))
  uniforms <- matrix(stats::runif(M * n_score), nrow = M)
  qhat <- qhat_half <- median_qhat <- median_qhat_half <- pred_mean <- pred_sd <-
    numeric(n_score)
  full_time <- origin <- horizon <- integer(n_score)
  feedback_hashes <- character(n_score)
  state_count <- saturated_count <- 0L
  state_max_abs <- 0; state_finite <- TRUE; cursor <- 0L
  innovation_mean <- (1 - 2 * tau) / (tau * (1 - tau))
  innovation_sd <- app_joint_qvp_al_sd(tau)
  for (block_position in seq_along(blocks)) {
    block <- blocks[[block_position]]
    origin_local <- min(block) - 1L
    origin_full <- design$row_meta$full_time_index[[origin_local]]
    states <- lapply(design$teacher_forced_states, function(H) {
      matrix(rep(as.numeric(H[origin_local, ]), M), ncol = M)
    })
    initial_lags <- fixture$y_history[
      origin_full - (seq_len(design$response_lags) - 1L)]
    lag_buffer <- matrix(rep(initial_lags, M), nrow = M, byrow = TRUE)
    for (hh in seq_along(block)) {
      cursor <- cursor + 1L
      local_target <- block[[hh]]
      tt <- design$row_meta$full_time_index[[local_target]]
      raw <- app_joint_qmix_pure_feature_matrix(tt, lag_buffer, design)
      state_step <- app_joint_qmix_state_step(states, raw, design,
        design$reservoir_meta)
      states <- state_step$states
      values <- unlist(states, use.names = FALSE)
      state_count <- state_count + length(values)
      saturated_count <- saturated_count + sum(abs(values) > 0.99)
      state_finite <- state_finite && all(is.finite(values))
      state_max_abs <- if (all(is.finite(values))) max(c(state_max_abs, abs(values))) else Inf
      component <- app_joint_gaussian_mixture_t1_component_step(state_step$z,
        median_components, tail_components, uniforms[, cursor], tau)
      qhat[[cursor]] <- component$tail_qhat
      median_qhat[[cursor]] <- component$median_qhat
      half <- seq_len(M %/% 2L)
      qhat_half[[cursor]] <- app_joint_gaussian_mixture_m1_al_mixture_quantile(
        component$tail_location[half], tail_components$sigma[half], tau, tau)
      median_qhat_half[[cursor]] <- app_joint_gaussian_mixture_m1_al_mixture_quantile(
        component$median_location[half], median_components$sigma[half], 0.5, 0.5)
      component_mean <- component$tail_location + tail_components$sigma * innovation_mean
      pred_mean[[cursor]] <- mean(component_mean)
      pred_sd[[cursor]] <- sqrt(max(mean((tail_components$sigma * innovation_sd)^2 +
        component_mean^2) - pred_mean[[cursor]]^2, .Machine$double.eps))
      generated <- component$generated_feedback
      feedback_hashes[[cursor]] <- app_joint_qvp_sha256_text(paste(
        format(generated, digits = 17L, scientific = TRUE), collapse = ";"))
      if (ncol(lag_buffer) > 1L) {
        lag_buffer[, -1L] <- lag_buffer[, -ncol(lag_buffer), drop = FALSE]
      }
      lag_buffer[, 1L] <- generated
      full_time[[cursor]] <- tt
      origin[[cursor]] <- origin_indices[[block_position]]
      horizon[[cursor]] <- hh
    }
  }
  if (cursor != n_score || any(!is.finite(c(qhat, qhat_half, median_qhat,
      median_qhat_half, pred_mean, pred_sd))) || !state_finite) {
    stop("Tail AL recursive mixture produced nonfinite functionals.", call. = FALSE)
  }
  list(qhat = qhat, qhat_half = qhat_half, median_qhat = median_qhat,
    median_qhat_half = median_qhat_half, pred_mean = pred_mean, pred_sd = pred_sd,
    score_local = score_local, full_time_index = full_time,
    origin_index = origin, horizon = horizon,
    median_posterior_seed = as.integer(median_posterior_seed),
    tail_posterior_seed = as.integer(tail_posterior_seed),
    transition_seed = as.integer(transition_seed),
    feedback_path_sha256 = app_joint_qvp_sha256_text(paste(feedback_hashes,
      collapse = "|")),
    recursive_state_saturation_fraction = saturated_count / max(state_count, 1L),
    recursive_state_max_abs = state_max_abs, recursive_state_finite = state_finite,
    median_covariance_repair = median_components$covariance_repair,
    tail_covariance_repair = tail_components$covariance_repair,
    alpha_uncertainty_included = FALSE)
}

app_joint_gaussian_mixture_t1_identity_hashes <- function(candidate, design, normal,
    tau, contract) {
  fmt <- function(x) paste(format(as.numeric(x), digits = 17L, scientific = TRUE),
    collapse = ";")
  design_sha <- app_joint_qvp_sha256_text(paste(dim(design$Z),
    fmt(design$y[design$train_local]), fmt(design$Z[design$train_local, , drop = FALSE]),
    sep = "|"))
  median_alpha <- normal$alpha_mean
  tail_alpha <- app_joint_gaussian_mixture_t1_tail_alpha(normal, tau)
  target <- app_joint_qvp_sha256_text(paste("independent_al_rhs_vb_tail_with_median_driver",
    0.5, tau, candidate$rhs_tau0[[1L]], normal$zeta2, normal$slab_fixed,
    contract$a_sigma, contract$b_sigma, fmt(median_alpha), fmt(tail_alpha),
    fmt(normal$alpha_prior_sd), contract$feedback_policy, design_sha, sep = "|"))
  control <- app_joint_qvp_sha256_text(paste(contract$al_max_iter,
    contract$al_min_iter, contract$al_tolerance, contract$rhs_vb_inner,
    contract$posterior_components, contract$median_posterior_seed_offset,
    contract$tail_posterior_seed_offset, contract$transition_seed_offset,
    contract$mixture_method, sep = "|"))
  list(design_sha256 = design_sha, posterior_target_sha256 = target,
    effective_sampler_control_sha256 = control)
}

app_joint_gaussian_mixture_t1_score <- function(fixture, candidate, base_contract,
    origin_indices, oracle, contract) {
  total_started <- proc.time()[[3L]]
  tau <- as.numeric(candidate$tau[[1L]])
  app_joint_gaussian_mixture_t1_require(tau %in% contract$tail_levels, "worker tail is not frozen")
  design_started <- proc.time()[[3L]]
  design <- app_joint_pure_build_design(fixture, candidate, base_contract, selector = TRUE)
  design_seconds <- proc.time()[[3L]] - design_started
  app_joint_gaussian_mixture_t1_require(ncol(design$Z) <= base_contract$ordinary_promotion_dimension,
    "selected architecture exceeds the frozen joint-backend ceiling")
  m1_contract <- contract; m1_contract$tau <- contract$median_tau
  normal_started <- proc.time()[[3L]]
  normal <- app_joint_gaussian_mixture_m1_normal_initializer(design, candidate, base_contract,
    m1_contract)
  normal_seconds <- proc.time()[[3L]] - normal_started
  identity <- app_joint_gaussian_mixture_t1_identity_hashes(candidate, design, normal, tau, contract)
  median_started <- proc.time()[[3L]]
  median_fit <- app_joint_gaussian_mixture_m1_fit_al(design, candidate, normal, m1_contract)
  median_seconds <- proc.time()[[3L]] - median_started
  tail_started <- proc.time()[[3L]]
  tail_fit <- app_joint_gaussian_mixture_t1_fit_tail(design, candidate, normal, median_fit,
    tau, contract)
  tail_seconds <- proc.time()[[3L]] - tail_started
  median_seed <- as.integer(candidate$dgp_seed[[1L]]) +
    contract$median_posterior_seed_offset
  tail_seed <- as.integer(candidate$dgp_seed[[1L]]) + contract$tail_posterior_seed_offset
  transition_seed <- as.integer(candidate$dgp_seed[[1L]]) + contract$transition_seed_offset
  forecast_started <- proc.time()[[3L]]
  pred <- app_joint_gaussian_mixture_t1_recursive_mixture(design, fixture, median_fit, tail_fit,
    tau, base_contract, origin_indices, contract, median_seed, tail_seed, transition_seed)
  forecast_seconds <- proc.time()[[3L]] - forecast_started
  map <- data.frame(origin_index = pred$origin_index, horizon = pred$horizon,
    full_time_index = pred$full_time_index, stringsAsFactors = FALSE)
  app_joint_gaussian_mixture_t1_require(identical(oracle$forecast_map, map),
    "T1 forecast does not align with the fresh DGP oracle")
  tail_primary <- app_joint_recursive_oracle_point_score(oracle,
    matrix(pred$qhat, ncol = 1L), tau, 1)
  tail_half <- app_joint_recursive_oracle_point_score(oracle,
    matrix(pred$qhat_half, ncol = 1L), tau, 1)
  median_primary <- app_joint_recursive_oracle_point_score(oracle,
    matrix(pred$median_qhat, ncol = 1L), 0.5, 1)
  median_half <- app_joint_recursive_oracle_point_score(oracle,
    matrix(pred$median_qhat_half, ncol = 1L), 0.5, 1)
  relative_shift <- function(full, half) abs(full - half) / max(abs(full), 1e-12)
  tail_shift <- relative_shift(tail_primary$origin_marginal_dgp_integrated_acrps,
    tail_half$origin_marginal_dgp_integrated_acrps)
  median_shift <- relative_shift(median_primary$origin_marginal_dgp_integrated_acrps,
    median_half$origin_marginal_dgp_integrated_acrps)
  tr <- design$train_local
  tail_fit_hat <- as.numeric(tail_fit$alpha_mean[[1L]] +
    design$Z[tr, , drop = FALSE] %*% as.numeric(tail_fit$beta_mean))
  median_fit_hat <- as.numeric(median_fit$alpha_mean[[1L]] +
    design$Z[tr, , drop = FALSE] %*% as.numeric(median_fit$beta_mean))
  tail_k <- match(tau, design$tau); median_k <- match(0.5, design$tau)
  tail_truth <- design$true_q[tr, tail_k]; median_truth <- design$true_q[tr, median_k]
  oracle_tail_k <- match(tau, oracle$tau); oracle_median_k <- match(0.5, oracle$tau)
  app_joint_gaussian_mixture_t1_require(!anyNA(c(tail_k, median_k, oracle_tail_k, oracle_median_k)),
    "T1 target is absent from the truth grid")
  forecast_tail_truth <- oracle$true_q[, oracle_tail_k]
  forecast_median_truth <- oracle$true_q[, oracle_median_k]
  h1 <- pred$horizon == 1L
  realized_tail <- 2 * app_check_loss(oracle$observed_y, pred$qhat, tau)
  realized_median <- 2 * app_check_loss(oracle$observed_y, pred$median_qhat, 0.5)
  summary <- cbind(candidate, data.frame(status = "completed", method =
      "independent_al_rhs_vb_tail_median_predictive_feedback",
    forecast_operator = "al_vb_tail_mixture_on_median_predictive_paths",
    feedback_policy = contract$feedback_policy,
    mixture_quantile_method = contract$mixture_method,
    initialization_source = "fresh_matched_normal_then_median_then_tail",
    n_analysis = nrow(design$Z), n_train = length(tr),
    n_calibration_scored = length(pred$score_local),
    protected_rows_loaded = design$diagnostic$protected_rows_loaded,
    n_features = ncol(design$Z), effective_rank = design$diagnostic$effective_rank,
    condition_number = design$diagnostic$condition_number,
    state_saturation_fraction = design$diagnostic$state_saturation_fraction,
    recursive_state_saturation_fraction = pred$recursive_state_saturation_fraction,
    recursive_state_max_abs = pred$recursive_state_max_abs,
    recursive_state_finite = pred$recursive_state_finite,
    posterior_components = contract$posterior_components,
    median_posterior_seed = pred$median_posterior_seed,
    tail_posterior_seed = pred$tail_posterior_seed,
    transition_seed = pred$transition_seed,
    feedback_path_sha256 = pred$feedback_path_sha256,
    alpha_uncertainty_included = pred$alpha_uncertainty_included,
    dgp_expected_tail_quantile_score =
      tail_primary$origin_marginal_dgp_integrated_acrps,
    realized_tail_quantile_score = tail_primary$realized_acrps,
    dgp_expected_median_companion_score =
      median_primary$origin_marginal_dgp_integrated_acrps,
    realized_median_companion_score = median_primary$realized_acrps,
    particle_half_dgp_expected_tail_score =
      tail_half$origin_marginal_dgp_integrated_acrps,
    particle_half_dgp_expected_median_score =
      median_half$origin_marginal_dgp_integrated_acrps,
    particle_half_tail_relative_shift = tail_shift,
    particle_half_median_relative_shift = median_shift,
    particle_stability_review = max(tail_shift, median_shift) >
      contract$particle_half_review,
    training_tail_quantile_mae = mean(abs(tail_fit_hat - tail_truth)),
    training_tail_quantile_rmse = sqrt(mean((tail_fit_hat - tail_truth)^2)),
    training_median_quantile_mae = mean(abs(median_fit_hat - median_truth)),
    training_median_quantile_rmse = sqrt(mean((median_fit_hat - median_truth)^2)),
    horizon1_tail_quantile_mae = mean(abs(pred$qhat[h1] - forecast_tail_truth[h1])),
    horizon1_median_quantile_mae = mean(abs(pred$median_qhat[h1] -
      forecast_median_truth[h1])),
    recursive_tail_quantile_mae = mean(abs(pred$qhat - forecast_tail_truth)),
    recursive_median_quantile_mae = mean(abs(pred$median_qhat - forecast_median_truth)),
    quantile_functionals_finite = all(is.finite(c(tail_fit_hat, median_fit_hat,
      pred$qhat, pred$median_qhat, forecast_tail_truth, forecast_median_truth,
      realized_tail, realized_median))),
    normal_rhs_converged = normal$normal_converged,
    median_converged = isTRUE(median_fit$converged),
    tail_converged = isTRUE(tail_fit$converged),
    convergence_status = if (isTRUE(normal$normal_converged) &&
      isTRUE(median_fit$converged) && isTRUE(tail_fit$converged)) "pass" else
      "review_max_iter", median_iterations = as.integer(median_fit$iterations_completed),
    tail_iterations = as.integer(tail_fit$iterations_completed),
    posterior_target_sha256 = identity$posterior_target_sha256,
    effective_sampler_control_sha256 = identity$effective_sampler_control_sha256,
    posterior_data_design_sha256 = identity$design_sha256,
    design_seconds = design_seconds, normal_fit_seconds = normal_seconds,
    median_fit_seconds = median_seconds, tail_fit_seconds = tail_seconds,
    forecast_seconds = forecast_seconds, runtime_seconds = proc.time()[[3L]] - total_started,
    peak_rss_kib = app_joint_sw_vm_hwm_kib(), stringsAsFactors = FALSE))
  detail <- data.frame(full_time_index = pred$full_time_index,
    origin_index = pred$origin_index, horizon = pred$horizon, tau = tau,
    y = oracle$observed_y, qhat = pred$qhat, qhat_half = pred$qhat_half,
    median_qhat = pred$median_qhat, median_qhat_half = pred$median_qhat_half,
    predictive_mean = pred$pred_mean, predictive_sd = pred$pred_sd,
    true_origin_marginal_tail_quantile = forecast_tail_truth,
    true_origin_marginal_median = forecast_median_truth,
    realized_tail_quantile_score = realized_tail,
    realized_median_companion_score = realized_median, stringsAsFactors = FALSE)
  list(summary = summary, detail = detail,
    median_trace = median_fit$trace, tail_trace = tail_fit$trace,
    median_fit = app_joint_shared_quantile_compact_fit(median_fit),
    tail_fit = app_joint_shared_quantile_compact_fit(tail_fit),
    normal_initializer = normal, design = design)
}

app_joint_gaussian_mixture_t1_run_worker <- function(root, source_root, control_root, worker_id) {
  contract <- app_joint_gaussian_mixture_t1_read_contract(control_root)
  roots <- app_joint_gaussian_mixture_t1_roots(root, source_root, contract)
  scenario_root <- roots$scenario
  git_state <- app_joint_shared_git_state()
  app_joint_gaussian_mixture_t1_require(identical(git_state$head[[1L]], contract$scientific_head) &&
    identical(git_state$branch[[1L]], contract$scientific_branch),
    "worker is not running from the frozen scientific source")
  control <- app_joint_gaussian_mixture_t1_control_state(control_root)
  expected_head <- Sys.getenv("JOINT_GAUSSIAN_MIXTURE_T1_CONTROL_HEAD", unset = "")
  app_joint_gaussian_mixture_t1_require(nzchar(expected_head) && identical(control$head, expected_head),
    "worker control commit is not explicitly pinned")
  app_joint_gaussian_mixture_t1_verify_oracles(scenario_root, contract)
  app_joint_aoa_verify_plan(scenario_root, "t1")
  plan <- app_read_csv(file.path(scenario_root, "t1_worker_plan.csv"))
  row <- plan[plan$t1_worker_id == as.integer(worker_id), , drop = FALSE]
  app_joint_gaussian_mixture_t1_require(nrow(row) == 1L, "worker ID is not unique")
  plan_hash <- readLines(file.path(scenario_root, "t1_plan.sha256"), warn = FALSE)[[1L]]
  out <- app_joint_gaussian_mixture_t1_worker_dir(scenario_root, worker_id)
  if (app_joint_gaussian_mixture_t1_artifact_reusable(out, contract$scientific_head, plan_hash,
      control$head, control$module_sha256, "detail.csv")) return(invisible(out))
  tmp <- paste0(out, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE); app_ensure_dir(tmp)
  base <- app_joint_sw_read_contract(file.path(roots$source,
    "stronger_window_base_contract.csv"))
  registry <- app_read_csv(file.path(scenario_root, "t1_oracle_registry.csv"))
  oracle_row <- registry[registry$replicate_id == row$replicate_id[[1L]], , drop = FALSE]
  app_joint_gaussian_mixture_t1_require(nrow(oracle_row) == 1L &&
    file.exists(oracle_row$oracle_path[[1L]]) &&
    app_sha256_file(oracle_row$oracle_path[[1L]]) == oracle_row$oracle_sha256[[1L]],
    "worker oracle identity failed")
  oracle <- readRDS(oracle_row$oracle_path[[1L]])
  fixture <- readRDS(row$fixture_path[[1L]])
  origins <- as.integer(strsplit(row$origin_indices[[1L]], ";", fixed = TRUE)[[1L]])
  started <- Sys.time()
  captured <- app_joint_sw_capture_warnings(function() {
    tryCatch(app_joint_gaussian_mixture_t1_score(fixture, row, base, origins, oracle, contract),
      error = identity)
  })
  warnings <- captured$warnings
  if (inherits(captured$value, "error")) {
    summary <- cbind(row, data.frame(status = "contract_disqualified",
      disqualification_reason = conditionMessage(captured$value),
      protected_rows_loaded = 0L, recursive_state_finite = FALSE,
      dgp_expected_tail_quantile_score = NA_real_,
      dgp_expected_median_companion_score = NA_real_,
      training_tail_quantile_mae = NA_real_, training_median_quantile_mae = NA_real_,
      horizon1_tail_quantile_mae = NA_real_, horizon1_median_quantile_mae = NA_real_,
      quantile_functionals_finite = FALSE, hard_functional_pass = FALSE,
      convergence_review_only = TRUE, particle_stability_review = TRUE,
      warning_count = length(warnings), warning_messages = paste(warnings, collapse = " | "),
      posterior_target_sha256 = "disqualified_before_target",
      effective_sampler_control_sha256 = "disqualified_before_control",
      runtime_seconds_total = as.numeric(difftime(Sys.time(), started, units = "secs")),
      stringsAsFactors = FALSE))
    detail <- NULL; median_trace <- tail_trace <- data.frame()
    median_fit <- tail_fit <- normal <- NULL
  } else {
    result <- captured$value
    summary <- result$summary
    summary$convergence_review_only <- !isTRUE(app_as_bool_vec(
      summary$normal_rhs_converged)[[1L]]) ||
      !isTRUE(app_as_bool_vec(summary$median_converged)[[1L]]) ||
      !isTRUE(app_as_bool_vec(summary$tail_converged)[[1L]]) ||
      isTRUE(app_as_bool_vec(summary$particle_stability_review)[[1L]])
    summary$warning_count <- length(warnings)
    summary$warning_messages <- paste(warnings, collapse = " | ")
    summary$runtime_seconds_total <- as.numeric(difftime(Sys.time(), started, units = "secs"))
    summary$hard_functional_pass <-
      isTRUE(app_as_bool_vec(summary$quantile_functionals_finite)[[1L]]) &&
      isTRUE(app_as_bool_vec(summary$recursive_state_finite)[[1L]]) &&
      as.integer(summary$protected_rows_loaded[[1L]]) == 0L &&
      all(is.finite(c(summary$dgp_expected_tail_quantile_score[[1L]],
        summary$dgp_expected_median_companion_score[[1L]],
        summary$training_tail_quantile_mae[[1L]],
        summary$training_median_quantile_mae[[1L]],
        summary$horizon1_tail_quantile_mae[[1L]],
        summary$horizon1_median_quantile_mae[[1L]])))
    summary$disqualification_reason <- ""
    detail <- result$detail; median_trace <- result$median_trace
    tail_trace <- result$tail_trace; median_fit <- result$median_fit
    tail_fit <- result$tail_fit; normal <- result$normal_initializer
  }
  summary$source_git_head <- contract$scientific_head
  summary$source_git_branch <- git_state$branch[[1L]]
  summary$control_git_head <- control$head
  summary$control_git_branch <- control$branch
  summary$control_module_sha256 <- control$module_sha256
  summary$worker_plan_sha256 <- plan_hash
  summary$fixture_sha256 <- app_sha256_file(row$fixture_path[[1L]])
  summary$oracle_sha256 <- oracle_row$oracle_sha256[[1L]]
  summary$t1_oracle_manifest_sha256 <- app_sha256_file(file.path(scenario_root,
    "t1_oracle_final_manifest.csv"))
  files <- c(summary = app_write_csv(summary, file.path(tmp, "summary.csv")),
    warnings = app_write_csv(data.frame(warning_index = seq_along(warnings),
      warning_message = as.character(warnings), stringsAsFactors = FALSE),
      file.path(tmp, "warnings.csv")))
  if (!is.null(detail)) files <- c(files,
    detail = app_write_csv(detail, file.path(tmp, "detail.csv")))
  if (nrow(median_trace)) files <- c(files,
    median_trace = app_write_csv(median_trace, file.path(tmp, "median_vb_trace.csv")))
  if (nrow(tail_trace)) files <- c(files,
    tail_trace = app_write_csv(tail_trace, file.path(tmp, "tail_vb_trace.csv")))
  if (!is.null(tail_fit)) {
    tail_path <- file.path(tmp, "tail_fit_initializer.rds")
    median_path <- file.path(tmp, "median_fit_initializer.rds")
    normal_path <- file.path(tmp, "normal_initializer.rds")
    saveRDS(tail_fit, tail_path, version = 3L, compress = "xz")
    saveRDS(median_fit, median_path, version = 3L, compress = "xz")
    saveRDS(normal, normal_path, version = 3L, compress = "xz")
    files <- c(files, tail_fit = tail_path, median_fit = median_path,
      normal_initializer = normal_path)
  }
  app_joint_shared_write_manifest(tmp, files)
  verified <- app_joint_shared_verify_manifest(tmp, file.path(tmp, "artifact_manifest.csv"))
  app_joint_gaussian_mixture_t1_require(nrow(verified) == length(files) && all(verified$verified),
    "worker artifact manifest failed")
  writeLines("completed", file.path(tmp, "DONE"))
  if (dir.exists(out)) unlink(out, recursive = TRUE, force = TRUE)
  app_ensure_dir(dirname(out))
  if (!file.rename(tmp, out)) stop("Could not publish Gaussian-mixture T1 worker.", call. = FALSE)
  invisible(out)
}

app_joint_gaussian_mixture_t1_health <- function(scenario_root) {
  plan <- app_read_csv(file.path(scenario_root, "t1_worker_plan.csv"))
  dirs <- vapply(plan$t1_worker_id,
    function(id) app_joint_gaussian_mixture_t1_worker_dir(scenario_root, id), character(1L))
  complete <- vapply(dirs, function(x) file.exists(file.path(x, "DONE")), logical(1L))
  failed <- vapply(dirs, function(x) file.exists(file.path(x, "FAILED")), logical(1L))
  data.frame(stage = "gaussian_mixture_t1_tail_qualification", expected = nrow(plan),
    completed = sum(complete), failed = sum(failed), remaining = nrow(plan) - sum(complete),
    status = if (all(complete) && !any(failed)) "complete" else if (any(failed))
      "failed" else "running", stringsAsFactors = FALSE)
}

app_joint_gaussian_mixture_t1_collect <- function(scenario_root) {
  plan <- app_read_csv(file.path(scenario_root, "t1_worker_plan.csv"))
  app_bind_rows_fill(lapply(plan$t1_worker_id, function(id) {
    path <- file.path(app_joint_gaussian_mixture_t1_worker_dir(scenario_root, id), "summary.csv")
    if (!file.exists(path)) stop(sprintf("T1 worker %d summary is absent.", id),
      call. = FALSE)
    app_read_csv(path)
  }))
}

app_joint_gaussian_mixture_t1_pair_scores <- function(scores, scenario_root, contract) {
  groups <- split(scores, paste(scores$m1_quantile_spec_id, scores$replicate_id,
    scores$reservoir_seed_offset, sep = "::"))
  paired <- app_bind_rows_fill(lapply(groups, function(x) {
    lower <- x[abs(x$tau - 0.05) <= 1e-12, , drop = FALSE]
    upper <- x[abs(x$tau - 0.95) <= 1e-12, , drop = FALSE]
    app_joint_gaussian_mixture_t1_require(nrow(lower) == 1L && nrow(upper) == 1L,
      "T1 context has no unique lower and upper pair")
    lower_detail <- app_read_csv(file.path(app_joint_gaussian_mixture_t1_worker_dir(scenario_root,
      lower$t1_worker_id[[1L]]), "detail.csv"))
    upper_detail <- app_read_csv(file.path(app_joint_gaussian_mixture_t1_worker_dir(scenario_root,
      upper$t1_worker_id[[1L]]), "detail.csv"))
    map_fields <- c("full_time_index", "origin_index", "horizon", "y")
    app_joint_gaussian_mixture_t1_require(isTRUE(all.equal(lower_detail[, map_fields],
      upper_detail[, map_fields], tolerance = 0, check.attributes = FALSE)),
      "paired T1 forecast maps differ")
    median_difference <- max(abs(lower_detail$median_qhat - upper_detail$median_qhat))
    app_joint_gaussian_mixture_t1_require(is.finite(median_difference) &&
      median_difference <= contract$median_path_tolerance &&
      lower$feedback_path_sha256[[1L]] == upper$feedback_path_sha256[[1L]],
      "paired tails do not share the median predictive response path")
    qraw <- cbind(lower_detail$qhat, upper_detail$qhat)
    contracted <- app_joint_qdesn_apply_monotone_contract(qraw, c(0.05, 0.95))
    median_dgp <- mean(c(lower$dgp_expected_median_companion_score,
      upper$dgp_expected_median_companion_score))
    median_realized <- mean(c(lower$realized_median_companion_score,
      upper$realized_median_companion_score))
    w <- contract$three_level_weights
    meta <- lower[1L, intersect(c("scenario_id", "candidate_id", "structural_signature",
      "architecture_signature", "D", "n", "retained_state_budget", "response_lags",
      "alpha", "rho", "pi_w", "pi_in", "input_scale", "normal_rhs_tau0",
      "rhs_tau0", "rhs_zeta2_profile", "rhs_zeta2_fixed", "h2_prior_spec_id",
      "m1_quantile_spec_id", "al_tau0_multiplier", "replicate_id", "dgp_seed",
      "reservoir_seed_offset"), names(lower)), drop = FALSE]
    cbind(meta, data.frame(lower_worker_id = lower$t1_worker_id[[1L]],
      upper_worker_id = upper$t1_worker_id[[1L]],
      lower_dgp_score = lower$dgp_expected_tail_quantile_score[[1L]],
      median_dgp_score = median_dgp,
      upper_dgp_score = upper$dgp_expected_tail_quantile_score[[1L]],
      three_level_dgp_expected_quantile_score =
        w[[1L]] * lower$dgp_expected_tail_quantile_score[[1L]] +
        w[[2L]] * median_dgp +
        w[[3L]] * upper$dgp_expected_tail_quantile_score[[1L]],
      three_level_realized_quantile_score =
        w[[1L]] * lower$realized_tail_quantile_score[[1L]] +
        w[[2L]] * median_realized +
        w[[3L]] * upper$realized_tail_quantile_score[[1L]],
      lower_training_mae = lower$training_tail_quantile_mae[[1L]],
      median_training_mae = mean(c(lower$training_median_quantile_mae,
        upper$training_median_quantile_mae)),
      upper_training_mae = upper$training_tail_quantile_mae[[1L]],
      lower_horizon1_mae = lower$horizon1_tail_quantile_mae[[1L]],
      median_horizon1_mae = mean(c(lower$horizon1_median_quantile_mae,
        upper$horizon1_median_quantile_mae)),
      upper_horizon1_mae = upper$horizon1_tail_quantile_mae[[1L]],
      lower_recursive_mae = lower$recursive_tail_quantile_mae[[1L]],
      median_recursive_mae = mean(c(lower$recursive_median_quantile_mae,
        upper$recursive_median_quantile_mae)),
      upper_recursive_mae = upper$recursive_tail_quantile_mae[[1L]],
      raw_crossing_pairs = sum(qraw[, 1L] > qraw[, 2L]),
      contract_crossing_pairs = sum(contracted$contract_crossing$n_crossing_pairs),
      median_path_max_abs_difference = median_difference,
      hard_functional_pass = all(app_as_bool_vec(x$hard_functional_pass)),
      convergence_review = any(app_as_bool_vec(x$convergence_review_only)),
      particle_review = any(app_as_bool_vec(x$particle_stability_review)),
      warning_count = sum(as.integer(x$warning_count)), stringsAsFactors = FALSE))
  }))
  app_joint_gaussian_mixture_t1_require(nrow(paired) == contract$profile_count *
    contract$fixture_count * length(contract$reservoir_seed_offsets),
    "paired T1 cardinality failed")
  paired
}

app_joint_gaussian_mixture_t1_aggregate <- function(paired, contract) {
  groups <- split(paired, paired$m1_quantile_spec_id)
  aggregate <- app_bind_rows_fill(lapply(groups, function(x) {
    meta <- x[1L, intersect(c("scenario_id", "candidate_id", "structural_signature",
      "architecture_signature", "D", "n", "retained_state_budget", "response_lags",
      "alpha", "rho", "pi_w", "pi_in", "input_scale", "normal_rhs_tau0",
      "rhs_tau0", "rhs_zeta2_profile", "rhs_zeta2_fixed", "h2_prior_spec_id",
      "m1_quantile_spec_id", "al_tau0_multiplier"), names(x)), drop = FALSE]
    cbind(meta, data.frame(contexts = nrow(x), completed_contexts =
      sum(app_as_bool_vec(x$hard_functional_pass)),
      three_level_dgp_score_mean = mean(x$three_level_dgp_expected_quantile_score),
      three_level_dgp_score_worst = max(x$three_level_dgp_expected_quantile_score),
      three_level_realized_score_mean = mean(x$three_level_realized_quantile_score),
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
      raw_crossing_pairs_sum = sum(x$raw_crossing_pairs),
      contract_crossing_pairs_sum = sum(x$contract_crossing_pairs),
      median_path_max_abs_difference = max(x$median_path_max_abs_difference),
      hard_functional_pass_all = all(app_as_bool_vec(x$hard_functional_pass)),
      convergence_review_contexts = sum(app_as_bool_vec(x$convergence_review)),
      particle_review_contexts = sum(app_as_bool_vec(x$particle_review)),
      warning_count_sum = sum(as.integer(x$warning_count)), stringsAsFactors = FALSE))
  }))
  limit <- function(field, relative, absolute) {
    best <- min(aggregate[[field]])
    best + max(abs(best) * relative, absolute)
  }
  aggregate$lower_training_mean_limit <- limit("lower_training_mae_mean",
    contract$tail_fit_relative_margin, contract$tail_fit_absolute_margin)
  aggregate$lower_training_worst_limit <- limit("lower_training_mae_worst",
    contract$tail_fit_relative_margin, contract$tail_fit_absolute_margin)
  aggregate$upper_training_mean_limit <- limit("upper_training_mae_mean",
    contract$tail_fit_relative_margin, contract$tail_fit_absolute_margin)
  aggregate$upper_training_worst_limit <- limit("upper_training_mae_worst",
    contract$tail_fit_relative_margin, contract$tail_fit_absolute_margin)
  aggregate$median_training_mean_limit <- limit("median_training_mae_mean",
    contract$median_fit_relative_margin, contract$median_fit_absolute_margin)
  aggregate$median_training_worst_limit <- limit("median_training_mae_worst",
    contract$median_fit_relative_margin, contract$median_fit_absolute_margin)
  for (prefix in c("lower", "median", "upper")) {
    aggregate[[paste0(prefix, "_horizon1_mean_limit")]] <- limit(
      paste0(prefix, "_horizon1_mae_mean"), contract$horizon1_relative_margin,
      contract$horizon1_absolute_margin)
    aggregate[[paste0(prefix, "_horizon1_worst_limit")]] <- limit(
      paste0(prefix, "_horizon1_mae_worst"), contract$horizon1_relative_margin,
      contract$horizon1_absolute_margin)
  }
  aggregate$fit_capable <- app_as_bool_vec(aggregate$hard_functional_pass_all) &
    aggregate$contexts == contract$fixture_count * length(contract$reservoir_seed_offsets) &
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
    aggregate$contract_crossing_pairs_sum == 0L &
    aggregate$median_path_max_abs_difference <= contract$median_path_tolerance
  ordering <- order(!aggregate$fit_capable, aggregate$three_level_dgp_score_mean,
    pmax(aggregate$lower_training_mae_worst, aggregate$upper_training_mae_worst),
    aggregate$median_training_mae_mean, aggregate$raw_crossing_pairs_sum,
    aggregate$m1_quantile_spec_id)
  aggregate$rank <- match(seq_len(nrow(aggregate)), ordering)
  aggregate
}

app_joint_gaussian_mixture_t1_materialize_s1_fixtures <- function(scenario_root,
    source_root, contract) {
  base <- app_joint_sw_read_contract(file.path(source_root,
    "stronger_window_base_contract.csv"))
  derived <- app_joint_sw_derived_dgp_registry(base, app_joint_sw_read_registry())
  source <- derived[derived$scenario_id == contract$scenario_id, , drop = FALSE]
  scenario <- app_joint_aoa_read_scenarios()
  scenario <- scenario[scenario$scenario_id == contract$scenario_id, , drop = FALSE]
  app_joint_gaussian_mixture_t1_require(nrow(source) == 1L && nrow(scenario) == 1L,
    "S1 fixture source is absent")
  directory <- file.path(scenario_root, "fixtures", "gaussian_mixture_bridge_s1")
  app_ensure_dir(directory)
  app_bind_rows_fill(lapply(seq_len(contract$s1_fixture_count), function(replicate_id) {
    row <- source
    row$seed <- as.integer(scenario$selector_seed_base[[1L]]) +
      contract$s1_seed_offset + replicate_id - 1L
    row$seed_role <- sprintf("aoa_gaussian_mixture_bridge_s1_rep%02d", replicate_id)
    fixture <- app_joint_qdesn_fixture_from_registry_row(row)
    fixture$registry_row <- row
    selector <- app_joint_aoa_selector_fixture(fixture, base)
    path <- file.path(directory, sprintf("s1_rep%02d.rds", replicate_id))
    saveRDS(selector, path, version = 3L, compress = "xz")
    data.frame(scenario_id = contract$scenario_id, replicate_id = replicate_id,
      dgp_seed = row$seed[[1L]], seed_role = row$seed_role[[1L]],
      fixture_path = normalizePath(path, mustWork = TRUE),
      size_bytes = file.info(path)$size, sha256 = app_sha256_file(path),
      protected_rows_persisted = selector$protected_rows_persisted,
      stringsAsFactors = FALSE)
  }))
}

app_joint_gaussian_mixture_t1_freeze_s1_challengers <- function(scenario_root, source_root,
    selected, contract) {
  fixtures <- app_joint_gaussian_mixture_t1_materialize_s1_fixtures(scenario_root,
    source_root, contract)
  t1_plan <- app_read_csv(file.path(scenario_root, "t1_worker_plan.csv"))
  rows <- list()
  for (i in seq_len(nrow(selected))) {
    profile <- selected$m1_quantile_spec_id[[i]]
    template <- t1_plan[t1_plan$m1_quantile_spec_id == profile &
      t1_plan$reservoir_seed_offset == 0L, , drop = FALSE][1L, , drop = FALSE]
    for (j in seq_len(nrow(fixtures))) {
      out <- template
      out$replicate_id <- fixtures$replicate_id[[j]]
      out$dgp_seed <- fixtures$dgp_seed[[j]]
      out$fixture_path <- fixtures$fixture_path[[j]]
      out$seed_role <- fixtures$seed_role[[j]]
      out$protected_rows_persisted <- fixtures$protected_rows_persisted[[j]]
      out$reservoir_seed_offset <- 0L
      out$reservoir_seed <- out$base_reservoir_seed
      out$tau <- NA_real_
      out$s1_role <- "new_challenger"
      rows[[length(rows) + 1L]] <- out
    }
  }
  plan <- app_bind_rows_fill(rows)
  plan$t1_worker_id <- NULL
  plan$s1_challenger_worker_id <- seq_len(nrow(plan))
  app_joint_gaussian_mixture_t1_require(nrow(plan) == nrow(selected) * contract$s1_fixture_count &&
    all(file.exists(plan$fixture_path)) &&
    all(as.integer(plan$protected_rows_persisted) == 0L),
    "S1 challenger plan cardinality failed")
  plan_path <- app_write_csv(plan, file.path(scenario_root, "s1_challenger_plan.csv"))
  hash_path <- file.path(scenario_root, "s1_challenger_plan.sha256")
  writeLines(app_sha256_file(plan_path), hash_path)
  fixture_path <- app_write_csv(fixtures,
    file.path(scenario_root, "s1_fixture_manifest.csv"))
  c(plan = plan_path, hash = hash_path, fixtures = fixture_path)
}

app_joint_gaussian_mixture_t1_validate_scores <- function(scores, scenario_root, contract,
    control) {
  plan_hash <- readLines(file.path(scenario_root, "t1_plan.sha256"), warn = FALSE)[[1L]]
  required <- c("t1_worker_id", "status", "source_git_head", "control_git_head",
    "control_module_sha256", "worker_plan_sha256", "posterior_target_sha256",
    "effective_sampler_control_sha256", "feedback_policy", "tau",
    "protected_rows_loaded")
  app_check_required_columns(scores, required, "Gaussian-mixture T1 terminal scores")
  app_joint_gaussian_mixture_t1_require(nrow(scores) == contract$t1_workers &&
    !anyDuplicated(scores$t1_worker_id) &&
    all(scores$status == "completed") &&
    all(scores$source_git_head == contract$scientific_head) &&
    all(scores$control_git_head == control$head) &&
    all(scores$control_module_sha256 == control$module_sha256) &&
    all(scores$worker_plan_sha256 == plan_hash) &&
    all(scores$feedback_policy == contract$feedback_policy) &&
    all(scores$tau %in% contract$tail_levels) &&
    all(as.integer(scores$protected_rows_loaded) == 0L) &&
    all(nzchar(scores$posterior_target_sha256)) &&
    all(nzchar(scores$effective_sampler_control_sha256)) &&
    all(app_as_bool_vec(scores$hard_functional_pass)),
    "T1 terminal identity or functional gate failed")
  invisible(TRUE)
}

app_joint_gaussian_mixture_t1_select <- function(aggregate, contract) {
  eligible <- aggregate[app_as_bool_vec(aggregate$fit_capable), , drop = FALSE]
  eligible <- eligible[order(eligible$rank), , drop = FALSE]
  app_joint_gaussian_mixture_t1_require(nrow(eligible) >= contract$t1_minimum_advance,
    "T1 produced no fit-capable profile")
  head(eligible, min(nrow(eligible), contract$t1_advance))
}

app_joint_gaussian_mixture_t1_finalize <- function(root, source_root, control_root,
    scientific_root = getwd()) {
  contract <- app_joint_gaussian_mixture_t1_read_contract(control_root)
  roots <- app_joint_gaussian_mixture_t1_roots(root, source_root, contract)
  scenario_root <- roots$scenario
  preflight <- app_joint_gaussian_mixture_t1_preflight(root, source_root, control_root,
    scientific_root, TRUE)
  control <- app_joint_gaussian_mixture_t1_control_state(control_root)
  scores <- app_joint_gaussian_mixture_t1_collect(scenario_root)
  app_joint_gaussian_mixture_t1_validate_scores(scores, scenario_root, contract, control)
  paired <- app_joint_gaussian_mixture_t1_pair_scores(scores, scenario_root, contract)
  aggregate <- app_joint_gaussian_mixture_t1_aggregate(paired, contract)
  eligible <- aggregate[app_as_bool_vec(aggregate$fit_capable), , drop = FALSE]
  eligible <- eligible[order(eligible$rank), , drop = FALSE]
  selected <- app_joint_gaussian_mixture_t1_select(aggregate, contract)
  next_files <- app_joint_gaussian_mixture_t1_freeze_s1_challengers(scenario_root,
    roots$source, selected, contract)
  decision <- data.frame(status =
      "T1_COMPLETE_S1_CHALLENGERS_FROZEN_BASELINE_PENDING_NOT_LAUNCHED",
    workers = nrow(scores), failed_workers = 0L, contract_disqualified_workers = 0L,
    paired_contexts = nrow(paired), fit_capable_profiles = nrow(eligible),
    maximum_selected_profiles = contract$t1_advance,
    minimum_selected_profiles = contract$t1_minimum_advance,
    selected_profiles = nrow(selected),
    selected_quantile_spec_ids = paste(selected$m1_quantile_spec_id, collapse = ";"),
    selected_scores = paste(format(selected$three_level_dgp_score_mean,
      digits = 17L, scientific = TRUE), collapse = ";"),
    raw_crossing_pairs = sum(paired$raw_crossing_pairs),
    contract_crossing_pairs = sum(paired$contract_crossing_pairs),
    convergence_review_contexts = sum(app_as_bool_vec(paired$convergence_review)),
    particle_review_contexts = sum(app_as_bool_vec(paired$particle_review)),
    s1_challenger_workers = nrow(selected) * contract$s1_fixture_count,
    s1_baseline_status = "PENDING_SEPARATE_MATCHED_NORMALIZATION",
    s1_launched = FALSE, protected_rows_opened = FALSE, article_updated = FALSE,
    scientific_head = contract$scientific_head, control_head = control$head,
    stringsAsFactors = FALSE)
  files <- c(scores = app_write_csv(scores, file.path(scenario_root, "t1_scores.csv")),
    paired = app_write_csv(paired, file.path(scenario_root, "t1_paired_scores.csv")),
    aggregate = app_write_csv(aggregate,
      file.path(scenario_root, "t1_aggregate.csv")),
    selected = app_write_csv(selected, file.path(scenario_root, "t1_selected.csv")),
    decision = app_write_csv(decision, file.path(scenario_root, "t1_decision.csv")),
    health = app_write_csv(app_joint_gaussian_mixture_t1_health(scenario_root),
      file.path(scenario_root, "t1_health.csv")),
    preflight = app_write_csv(preflight, file.path(scenario_root, "t1_preflight.csv")),
    next_files)
  manifest <- app_joint_shared_write_manifest(scenario_root, files,
    filename = "t1_final_manifest.csv")
  verified <- app_joint_shared_verify_manifest(scenario_root, manifest)
  app_joint_gaussian_mixture_t1_require(nrow(verified) == length(files) && all(verified$verified),
    "T1 final manifest failed")
  app_write_csv(verified, file.path(scenario_root,
    "t1_final_manifest_verification.csv"))
  decision
}
