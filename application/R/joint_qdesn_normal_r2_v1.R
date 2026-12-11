# Full-origin ridge confirmation for the frozen Normal Bridge frontier.

app_joint_normal_r2_contract_path <- function(control_root = app_path()) file.path(
  control_root, "application", "config", "joint_qdesn_normal_r2_v1_execution.csv")

app_joint_normal_r2_read_contract <- function(control_root = app_path()) {
  table <- app_read_csv(app_joint_normal_r2_contract_path(control_root))
  app_check_required_columns(table, c("section", "name", "value", "type", "description"),
    "Normal R2 contract")
  if (anyDuplicated(table$name)) stop("Normal R2 contract fields are duplicated.",
    call. = FALSE)
  value <- function(name) {
    row <- table[table$name == name, , drop = FALSE]
    if (nrow(row) != 1L) stop(sprintf("Normal R2 field '%s' is not unique.", name),
      call. = FALSE)
    as.character(row$value[[1L]])
  }
  intvec <- function(name) as.integer(strsplit(value(name), ";", fixed = TRUE)[[1L]])
  list(table = table, version = value("control_version"),
    scenario_id = value("scenario_id"), scientific_head = value("required_scientific_head"),
    scientific_branch = value("required_scientific_branch"),
    control_parent_head = value("required_control_parent_head"),
    control_branch = value("required_control_branch"),
    required_hostname = value("required_hostname"),
    local1_manifest_sha256 = value("required_local1_manifest_sha256"),
    local1_decision_sha256 = value("required_local1_decision_sha256"),
    r2_plan_sha256 = value("required_r2_plan_sha256"),
    worker_control_head = value("required_worker_control_head"),
    worker_control_module_sha256 = value("required_worker_control_module_sha256"),
    pre_r2_winner_id = value("required_pre_r2_winner_id"),
    candidate_count = as.integer(value("r2_candidate_count")),
    fixture_count = as.integer(value("fixture_count")),
    worker_count = as.integer(value("r2_worker_count")),
    origins = intvec("calibration_origins"),
    oracle_worker_count = as.integer(value("r2_oracle_worker_count")),
    frontier_count = as.integer(value("r3_frontier_count")),
    diversity_quota = as.integer(value("diversity_quota")),
    role_representative_count = as.integer(value("role_representative_count")),
    reservoir_seed_offsets = intvec("reservoir_seed_offsets"),
    r3_worker_count = as.integer(value("r3_worker_count")),
    local_expansion_maximum = as.integer(value("local_expansion_maximum")),
    maximum_workers = as.integer(value("maximum_physical_workers")),
    minimum_reserved_cores = as.integer(value("minimum_reserved_physical_cores")),
    minimum_data_free_gib = as.numeric(value("minimum_data_free_gib")),
    minimum_memory_gib = as.numeric(value("minimum_available_memory_gib")),
    pinned_r_version = value("pinned_r_version"))
}

app_joint_normal_r2_require <- function(ok, message) {
  if (!isTRUE(ok)) stop(paste("JOINT_NORMAL_R2:", message), call. = FALSE)
}

app_joint_normal_r2_plan_hash <- function(scenario_root) {
  path <- file.path(scenario_root, "r2_plan.sha256")
  if (!file.exists(path)) stop("Normal R2 plan hash is absent.", call. = FALSE)
  readLines(path, warn = FALSE)[[1L]]
}

app_joint_normal_r2_control_state <- function(control_root) {
  git <- function(...) {
    out <- system2("git", c("-C", control_root, ...), stdout = TRUE, stderr = TRUE)
    if (!length(out) || !is.null(attr(out, "status"))) {
      stop("Could not read the R2 control Git state.", call. = FALSE)
    }
    trimws(out[[1L]])
  }
  list(head = git("rev-parse", "HEAD"), branch = git("branch", "--show-current"),
    module_sha256 = app_sha256_file(file.path(control_root, "application", "R",
      "joint_qdesn_normal_r2_v1.R")))
}

app_joint_normal_r2_input_preflight <- function(root, control_root,
    scientific_root = getwd(), observed_scientific_head = NULL) {
  scenario_root <- app_joint_aoa_scenario_root(root)
  contract <- app_joint_normal_r2_read_contract(control_root)
  if (is.null(observed_scientific_head)) {
    observed_scientific_head <- app_joint_shared_git_state()$head[[1L]]
  }
  app_joint_normal_r2_require(identical(observed_scientific_head,
    contract$scientific_head), "scientific scorer HEAD is not frozen")
  app_joint_normal_r2_require(identical(basename(normalizePath(scenario_root,
    mustWork = TRUE)), contract$scenario_id), "scenario root is not the frozen scenario")
  app_joint_normal_r2_verify_local_closeout(scenario_root, contract)
  audit <- app_joint_normal_r2_plan_audit(scenario_root, contract)
  app_joint_normal_r2_require(all(audit$passed), "frozen R2 plan audit failed")
  data.frame(status = "R2_INPUT_PREFLIGHT_PASS",
    scenario_id = contract$scenario_id, workers = contract$worker_count,
    candidates = contract$candidate_count, origins = length(contract$origins),
    protected_rows_opened = FALSE, repeated_expansion_allowed = FALSE,
    scientific_head = contract$scientific_head,
    plan_sha256 = contract$r2_plan_sha256, stringsAsFactors = FALSE)
}

app_joint_normal_r2_oracle_plan_hash <- function(scenario_root) {
  path <- file.path(scenario_root, "r2_oracle_plan.sha256")
  if (!file.exists(path)) stop("Normal R2 oracle plan hash is absent.", call. = FALSE)
  readLines(path, warn = FALSE)[[1L]]
}

app_joint_normal_r2_oracle_worker_dir <- function(scenario_root, worker_id) {
  file.path(scenario_root, "r2_oracle_workers",
    sprintf("worker_%05d", as.integer(worker_id)))
}

app_joint_normal_r2_oracle_prepare <- function(root, control_root,
    scientific_root = getwd(), observed_scientific_head = NULL) {
  scenario_root <- app_joint_aoa_scenario_root(root)
  contract <- app_joint_normal_r2_read_contract(control_root)
  app_joint_normal_r2_input_preflight(root, control_root, scientific_root,
    observed_scientific_head)
  fixtures <- app_read_csv(file.path(scenario_root, "fixture_manifest.csv"))
  app_joint_normal_r2_require(nrow(fixtures) == contract$fixture_count &&
    all(file.exists(fixtures$fixture_path)), "R2 oracle fixtures are incomplete")
  execution <- app_joint_aoa_read_execution_contract(file.path(scenario_root,
    "frozen_execution_contract.csv"))
  plan <- fixtures[, c("scenario_id", "replicate_id", "dgp_seed", "fixture_path"),
    drop = FALSE]
  plan$r2_oracle_worker_id <- seq_len(nrow(plan))
  plan$origin_indices <- paste(contract$origins, collapse = ";")
  plan$oracle_seed_base <- as.integer(plan$dgp_seed) + execution$oracle_seed_offset
  app_joint_normal_r2_require(nrow(plan) == contract$oracle_worker_count &&
    !anyDuplicated(plan$r2_oracle_worker_id), "R2 oracle plan cardinality failed")
  plan_path <- file.path(scenario_root, "r2_oracle_worker_plan.csv")
  hash_path <- file.path(scenario_root, "r2_oracle_plan.sha256")
  if (file.exists(plan_path) || file.exists(hash_path)) {
    app_joint_normal_r2_require(file.exists(plan_path) && file.exists(hash_path) &&
      isTRUE(all.equal(app_read_csv(plan_path), plan, check.attributes = FALSE)) &&
      identical(readLines(hash_path, warn = FALSE)[[1L]],
        app_sha256_file(plan_path)), "existing R2 oracle plan changed")
  } else {
    app_write_csv(plan, plan_path)
    writeLines(app_sha256_file(plan_path), hash_path)
  }
  data.frame(status = "R2_FULL_ORIGIN_ORACLE_PLAN_FROZEN",
    workers = nrow(plan), origins = length(contract$origins),
    plan_sha256 = app_joint_normal_r2_oracle_plan_hash(scenario_root),
    historical_oracle_unchanged = TRUE, protected_rows_opened = FALSE,
    stringsAsFactors = FALSE)
}

app_joint_normal_r2_oracle_worker_reusable <- function(directory, scientific_head,
    plan_sha256, control_head, control_module_sha256, control_branch = NULL) {
  required <- file.path(directory, c("DONE", "artifact_manifest.csv", "summary.csv",
    "origin_marginal_oracle.rds"))
  if (!all(file.exists(required)) ||
      !app_joint_aoa_worker_reusable(directory, scientific_head, plan_sha256)) {
    return(FALSE)
  }
  summary <- tryCatch(app_read_csv(file.path(directory, "summary.csv")),
    error = function(e) NULL)
  !is.null(summary) && nrow(summary) == 1L &&
    identical(summary$control_git_head[[1L]], control_head) &&
    identical(summary$control_module_sha256[[1L]], control_module_sha256) &&
    (is.null(control_branch) || ("control_git_branch" %in% names(summary) &&
      identical(summary$control_git_branch[[1L]], control_branch))) &&
    identical(summary$oracle_sha256[[1L]],
      app_sha256_file(file.path(directory, "origin_marginal_oracle.rds")))
}

app_joint_normal_r2_oracle_run_worker <- function(root, control_root, worker_id) {
  scenario_root <- app_joint_aoa_scenario_root(root)
  contract <- app_joint_normal_r2_read_contract(control_root)
  git_state <- app_joint_shared_git_state()
  app_joint_normal_r2_require(identical(git_state$head[[1L]], contract$scientific_head) &&
    identical(git_state$branch[[1L]], contract$scientific_branch),
    "R2 oracle worker is not running from the frozen scientific source")
  control_state <- app_joint_normal_r2_control_state(control_root)
  expected_control_head <- Sys.getenv("JOINT_AOA_CONTROL_HEAD", unset = "")
  app_joint_normal_r2_require(nzchar(expected_control_head) &&
    identical(control_state$head, expected_control_head) &&
    identical(control_state$branch, contract$control_branch),
    "R2 oracle control commit is not explicitly pinned")
  plan <- app_read_csv(file.path(scenario_root, "r2_oracle_worker_plan.csv"))
  row <- plan[plan$r2_oracle_worker_id == as.integer(worker_id), , drop = FALSE]
  app_joint_normal_r2_require(nrow(row) == 1L, "R2 oracle worker ID is not unique")
  out <- app_joint_normal_r2_oracle_worker_dir(scenario_root, worker_id)
  expected_plan <- app_joint_normal_r2_oracle_plan_hash(scenario_root)
  if (app_joint_normal_r2_oracle_worker_reusable(out, contract$scientific_head,
      expected_plan, control_state$head, control_state$module_sha256,
      contract$control_branch)) {
    return(invisible(out))
  }
  tmp <- paste0(out, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE); app_ensure_dir(tmp)
  shard_dir <- file.path(tmp, "shards"); app_ensure_dir(shard_dir)
  campaign_root <- app_joint_aoa_campaign_root(scenario_root)
  scientific <- app_joint_aoa_read_contract(file.path(campaign_root,
    "frozen_contract.csv"))
  execution <- app_joint_aoa_read_execution_contract(file.path(scenario_root,
    "frozen_execution_contract.csv"))
  base <- app_joint_sw_read_contract(file.path(campaign_root,
    "stronger_window_base_contract.csv"))
  selector <- readRDS(row$fixture_path[[1L]])
  full <- app_joint_qdesn_fixture_from_registry_row(selector$registry_row)
  full$registry_row <- selector$registry_row
  index <- as.integer(selector$detailed_split$full_time_index)
  app_joint_normal_r2_require(
    isTRUE(all.equal(as.numeric(selector$y), as.numeric(full$y[index]), tolerance = 0)) &&
      isTRUE(all.equal(as.matrix(selector$true_q),
        as.matrix(full$true_q[index, , drop = FALSE]), tolerance = 0)),
    "R2 oracle reconstruction does not reproduce its selector fixture")
  origins <- as.integer(strsplit(row$origin_indices[[1L]], ";", fixed = TRUE)[[1L]])
  forecast_map <- app_joint_aoa_forecast_map(selector, base, origins)
  shard_seeds <- as.integer(row$oracle_seed_base[[1L]]) +
    seq_len(execution$oracle_shards) - 1L
  shard_paths <- vapply(seq_along(shard_seeds), function(i) {
    shard <- app_joint_recursive_dgp_shard(full, forecast_map,
      n_paths = execution$oracle_paths_per_shard, seed = shard_seeds[[i]])
    path <- file.path(shard_dir, sprintf("oracle_shard_%02d.rds", i))
    saveRDS(shard, path, version = 3L, compress = "gzip")
    path
  }, character(1L))
  oracle <- app_joint_recursive_combine_oracle_shards(shard_paths, full,
    scientific$tau, scientific$weights,
    analytic_tolerance = execution$oracle_analytic_tolerance,
    split_half_tolerance = execution$oracle_split_tolerance)
  app_joint_normal_r2_require(identical(oracle$diagnostics$status[[1L]], "pass") &&
    identical(oracle$forecast_map, forecast_map),
    "R2 full-origin oracle failed its stability or map gate")
  oracle_path <- file.path(tmp, "origin_marginal_oracle.rds")
  saveRDS(oracle, oracle_path, version = 3L, compress = "gzip")
  summary <- cbind(row, oracle$diagnostics, data.frame(
    protected_rows_loaded = 0L, source_git_head = contract$scientific_head,
    worker_plan_sha256 = expected_plan, control_git_head = control_state$head,
    control_git_branch = control_state$branch,
    control_module_sha256 = control_state$module_sha256,
    fixture_sha256 = app_sha256_file(row$fixture_path[[1L]]),
    oracle_sha256 = app_sha256_file(oracle_path), stringsAsFactors = FALSE))
  files <- c(summary = app_write_csv(summary, file.path(tmp, "summary.csv")),
    oracle = oracle_path, shards = shard_paths)
  app_joint_shared_write_manifest(tmp, files)
  verified <- app_joint_shared_verify_manifest(tmp,
    file.path(tmp, "artifact_manifest.csv"))
  app_joint_normal_r2_require(nrow(verified) > 0L && all(verified$verified),
    "R2 oracle worker artifact manifest failed")
  writeLines("completed", file.path(tmp, "DONE"))
  if (dir.exists(out)) unlink(out, recursive = TRUE, force = TRUE)
  app_ensure_dir(dirname(out))
  if (!file.rename(tmp, out)) stop("Could not publish R2 oracle worker.", call. = FALSE)
  invisible(out)
}

app_joint_normal_r2_oracle_health <- function(scenario_root) {
  plan <- app_read_csv(file.path(scenario_root, "r2_oracle_worker_plan.csv"))
  dirs <- vapply(plan$r2_oracle_worker_id,
    function(id) app_joint_normal_r2_oracle_worker_dir(scenario_root, id), character(1L))
  completed <- vapply(dirs, function(x) file.exists(file.path(x, "DONE")), logical(1L))
  failed <- vapply(dirs, function(x) file.exists(file.path(x, "FAILED")), logical(1L))
  data.frame(stage = "r2_full_origin_oracle", expected = nrow(plan),
    completed = sum(completed), failed = sum(failed),
    remaining = nrow(plan) - sum(completed),
    status = if (all(completed) && !any(failed)) "complete" else if (any(failed))
      "failed" else "running", stringsAsFactors = FALSE)
}

app_joint_normal_r2_oracle_finalize <- function(root, control_root) {
  scenario_root <- app_joint_aoa_scenario_root(root)
  contract <- app_joint_normal_r2_read_contract(control_root)
  control_state <- app_joint_normal_r2_control_state(control_root)
  expected_control_head <- Sys.getenv("JOINT_AOA_CONTROL_HEAD", unset = "")
  plan <- app_read_csv(file.path(scenario_root, "r2_oracle_worker_plan.csv"))
  require <- app_joint_normal_r2_require
  require(nzchar(expected_control_head) && identical(control_state$head,
    expected_control_head) && identical(control_state$branch,
    contract$control_branch), "R2 oracle finalizer control identity failed")
  rows <- app_bind_rows_fill(lapply(plan$r2_oracle_worker_id, function(id) {
    directory <- app_joint_normal_r2_oracle_worker_dir(scenario_root, id)
    require(app_joint_normal_r2_oracle_worker_reusable(directory,
      contract$scientific_head, app_joint_normal_r2_oracle_plan_hash(scenario_root),
      control_state$head, control_state$module_sha256, contract$control_branch),
      sprintf("R2 oracle worker %d is incomplete", id))
    app_read_csv(file.path(directory, "summary.csv"))
  }))
  require(nrow(rows) == contract$oracle_worker_count &&
    all(as.integer(rows$protected_rows_loaded) == 0L) &&
    all(rows$source_git_head == contract$scientific_head) &&
    all(rows$control_git_head == expected_control_head) &&
    all(rows$control_git_branch == contract$control_branch),
    "R2 oracle terminal identity failed")
  registry <- app_bind_rows_fill(lapply(seq_len(nrow(plan)), function(i) {
    directory <- app_joint_normal_r2_oracle_worker_dir(scenario_root,
      plan$r2_oracle_worker_id[[i]])
    path <- file.path(directory, "origin_marginal_oracle.rds")
    data.frame(replicate_id = plan$replicate_id[[i]],
      dgp_seed = plan$dgp_seed[[i]], oracle_path = normalizePath(path, mustWork = TRUE),
      oracle_sha256 = app_sha256_file(path), stringsAsFactors = FALSE)
  }))
  decision <- data.frame(status = "R2_FULL_ORIGIN_ORACLE_READY",
    workers = nrow(rows), origins = length(contract$origins),
    historical_oracle_unchanged = TRUE, protected_rows_opened = FALSE,
    scientific_head = contract$scientific_head, control_head = expected_control_head,
    plan_sha256 = app_joint_normal_r2_oracle_plan_hash(scenario_root),
    stringsAsFactors = FALSE)
  files <- c(scores = app_write_csv(rows,
      file.path(scenario_root, "r2_oracle_scores.csv")),
    registry = app_write_csv(registry,
      file.path(scenario_root, "r2_oracle_registry.csv")),
    health = app_write_csv(app_joint_normal_r2_oracle_health(scenario_root),
      file.path(scenario_root, "r2_oracle_health.csv")),
    decision = app_write_csv(decision,
      file.path(scenario_root, "r2_oracle_decision.csv")))
  manifest <- app_joint_shared_write_manifest(scenario_root, files,
    filename = "r2_oracle_final_manifest.csv")
  verified <- app_joint_shared_verify_manifest(scenario_root, manifest)
  require(nrow(verified) == length(files) && all(verified$verified),
    "R2 oracle final manifest failed")
  app_write_csv(verified,
    file.path(scenario_root, "r2_oracle_final_manifest_verification.csv"))
  decision
}

app_joint_normal_r2_worker_reusable <- function(directory, scientific_head, plan_sha256,
    control_head, control_module_sha256, control_branch = NULL) {
  if (!app_joint_aoa_worker_reusable(directory, scientific_head, plan_sha256)) {
    return(FALSE)
  }
  summary <- tryCatch(app_read_csv(file.path(directory, "summary.csv")),
    error = function(e) NULL)
  !is.null(summary) && nrow(summary) == 1L &&
    "control_git_head" %in% names(summary) &&
    "control_module_sha256" %in% names(summary) &&
    identical(summary$control_git_head[[1L]], control_head) &&
    identical(summary$control_module_sha256[[1L]], control_module_sha256) &&
    (is.null(control_branch) || ("control_git_branch" %in% names(summary) &&
      identical(summary$control_git_branch[[1L]], control_branch)))
}

app_joint_normal_r2_verify_local_closeout <- function(scenario_root, contract) {
  require <- app_joint_normal_r2_require
  manifest <- file.path(scenario_root, "local1_final_manifest.csv")
  decision_path <- file.path(scenario_root, "local1_final_decision.csv")
  require(file.exists(manifest) && file.exists(decision_path),
    "local-expansion closeout is incomplete")
  require(identical(app_sha256_file(manifest), contract$local1_manifest_sha256) &&
    identical(app_sha256_file(decision_path), contract$local1_decision_sha256),
    "local-expansion closeout identity changed")
  verified <- app_joint_shared_verify_manifest(scenario_root, manifest)
  require(nrow(verified) > 0L && all(verified$verified),
    "local-expansion final manifest does not verify")
  decision <- app_read_csv(decision_path)
  require(nrow(decision) == 1L &&
    identical(decision$status[[1L]], "LOCAL1_COMPLETE_R2_FROZEN_NOT_LAUNCHED") &&
    as.integer(decision$r2_candidates[[1L]]) == contract$candidate_count &&
    as.integer(decision$r2_workers[[1L]]) == contract$worker_count &&
    !app_as_bool_vec(decision$r2_launched)[[1L]] &&
    !app_as_bool_vec(decision$repeated_expansion_allowed)[[1L]] &&
    !app_as_bool_vec(decision$protected_rows_opened)[[1L]],
    "local-expansion decision does not authorize frozen R2")
  invisible(TRUE)
}

app_joint_normal_r2_plan_audit <- function(scenario_root, contract) {
  plan_path <- file.path(scenario_root, "r2_worker_plan.csv")
  plan <- app_read_csv(plan_path)
  fixtures <- app_read_csv(file.path(scenario_root, "fixture_manifest.csv"))
  candidates <- plan[!duplicated(plan$candidate_id), , drop = FALSE]
  candidate_context <- paste(plan$candidate_id, plan$replicate_id, sep = "::")
  fixture_match <- match(plan$replicate_id, fixtures$replicate_id)
  fixture_identity <- !anyNA(fixture_match) &&
    all(plan$dgp_seed == fixtures$dgp_seed[fixture_match]) &&
    all(plan$fixture_path == fixtures$fixture_path[fixture_match])
  checks <- c(worker_rows = nrow(plan) == contract$worker_count,
    scenario_root = identical(basename(normalizePath(scenario_root,
      mustWork = TRUE)), contract$scenario_id),
    scenario_rows = all(plan$scenario_id == contract$scenario_id) &&
      all(fixtures$scenario_id == contract$scenario_id),
    candidate_rows = nrow(candidates) == contract$candidate_count,
    worker_ids = identical(sort(as.integer(plan$r2_worker_id)),
      seq_len(contract$worker_count)),
    contexts_unique = !anyDuplicated(candidate_context),
    contexts_balanced = all(table(plan$candidate_id) == contract$fixture_count),
    fixture_identity = fixture_identity,
    fixture_files_exist = all(file.exists(plan$fixture_path)),
    fixture_hashes_verify = all(vapply(seq_len(nrow(fixtures)), function(i) {
      file.exists(fixtures$fixture_path[[i]]) &&
        identical(app_sha256_file(fixtures$fixture_path[[i]]), fixtures$sha256[[i]])
    }, logical(1L))),
    origins_frozen = all(plan$origin_indices == paste(contract$origins, collapse = ";")),
    signatures_unique = !anyDuplicated(candidates$structural_signature),
    joint_eligible = all(app_as_bool_vec(candidates$joint_backend_eligible)),
    nondiagnostic = !any(app_as_bool_vec(candidates$diagnostic_only)),
    historical_authority_once = sum(candidates$r2_selection_reason ==
      "historical_authority") == 1L,
    ranked_candidates = sum(candidates$r2_selection_reason == "fit_capable_rank") ==
      contract$candidate_count - 1L,
    no_protected_paths = !any(grepl("final|evaluation|arm_b", plan$fixture_path,
      ignore.case = TRUE)),
    plan_hash = identical(app_sha256_file(plan_path), contract$r2_plan_sha256) &&
      identical(app_joint_normal_r2_plan_hash(scenario_root), contract$r2_plan_sha256))
  data.frame(check = names(checks), passed = unname(checks), stringsAsFactors = FALSE)
}

app_joint_normal_r2_preflight <- function(root, control_root,
    scientific_root = getwd(), observed_scientific_head = NULL) {
  scenario_root <- app_joint_aoa_scenario_root(root)
  contract <- app_joint_normal_r2_read_contract(control_root)
  app_joint_normal_r2_input_preflight(root, control_root, scientific_root,
    observed_scientific_head)
  decision_path <- file.path(scenario_root, "r2_oracle_decision.csv")
  manifest_path <- file.path(scenario_root, "r2_oracle_final_manifest.csv")
  app_joint_normal_r2_require(file.exists(decision_path) && file.exists(manifest_path),
    "R2 full-origin oracle closeout is absent")
  decision <- app_read_csv(decision_path)
  verified <- app_joint_shared_verify_manifest(scenario_root, manifest_path)
  app_joint_normal_r2_require(nrow(decision) == 1L &&
    identical(decision$status[[1L]], "R2_FULL_ORIGIN_ORACLE_READY") &&
    as.integer(decision$origins[[1L]]) == length(contract$origins) &&
    all(verified$verified), "R2 full-origin oracle closeout failed")
  oracle <- app_read_csv(file.path(scenario_root, "r2_oracle_registry.csv"))
  fixtures <- app_read_csv(file.path(scenario_root, "fixture_manifest.csv"))
  campaign_root <- app_joint_aoa_campaign_root(scenario_root)
  base <- app_joint_sw_read_contract(file.path(campaign_root,
    "stronger_window_base_contract.csv"))
  app_joint_normal_r2_require(nrow(oracle) == contract$fixture_count &&
    all(file.exists(oracle$oracle_path)) &&
    all(vapply(seq_len(nrow(oracle)), function(i) {
      if (!identical(app_sha256_file(oracle$oracle_path[[i]]),
          oracle$oracle_sha256[[i]])) return(FALSE)
      fixture_index <- match(oracle$replicate_id[[i]], fixtures$replicate_id)
      if (is.na(fixture_index)) return(FALSE)
      fixture_path <- fixtures$fixture_path[[fixture_index]]
      expected <- app_joint_aoa_forecast_map(readRDS(fixture_path), base,
        contract$origins)
      identical(readRDS(oracle$oracle_path[[i]])$forecast_map, expected)
    }, logical(1L))), "R2 full-origin oracle identity or forecast map failed")
  data.frame(status = "R2_PREFLIGHT_PASS", scenario_id = contract$scenario_id,
    workers = contract$worker_count, candidates = contract$candidate_count,
    origins = length(contract$origins), protected_rows_opened = FALSE,
    repeated_expansion_allowed = FALSE, scientific_head = contract$scientific_head,
    plan_sha256 = contract$r2_plan_sha256,
    oracle_plan_sha256 = app_joint_normal_r2_oracle_plan_hash(scenario_root),
    stringsAsFactors = FALSE)
}

app_joint_normal_r2_health <- function(scenario_root) {
  app_joint_aoa_health(scenario_root, "r2")
}

app_joint_normal_r2_run_worker <- function(root, control_root, worker_id) {
  scenario_root <- app_joint_aoa_scenario_root(root)
  contract <- app_joint_normal_r2_read_contract(control_root)
  git_state <- app_joint_shared_git_state()
  app_joint_normal_r2_require(identical(git_state$head[[1L]], contract$scientific_head) &&
    identical(git_state$branch[[1L]], contract$scientific_branch),
    "R2 worker is not running from the frozen scientific source")
  control_state <- app_joint_normal_r2_control_state(control_root)
  expected_control_head <- Sys.getenv("JOINT_AOA_CONTROL_HEAD", unset = "")
  app_joint_normal_r2_require(nzchar(expected_control_head) &&
    identical(control_state$head, expected_control_head) &&
    identical(control_state$branch, contract$control_branch),
    "R2 worker control commit is not explicitly pinned")
  plan <- app_read_csv(file.path(scenario_root, "r2_worker_plan.csv"))
  row <- plan[plan$r2_worker_id == as.integer(worker_id), , drop = FALSE]
  app_joint_normal_r2_require(nrow(row) == 1L, "R2 worker ID is not unique")
  out <- app_joint_aoa_worker_dir(scenario_root, "r2", worker_id)
  expected_plan <- app_joint_normal_r2_plan_hash(scenario_root)
  if (app_joint_normal_r2_worker_reusable(out, contract$scientific_head, expected_plan,
      control_state$head, control_state$module_sha256, contract$control_branch)) {
    return(invisible(out))
  }
  tmp <- paste0(out, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE); app_ensure_dir(tmp)
  campaign_root <- app_joint_aoa_campaign_root(scenario_root)
  base <- app_joint_sw_read_contract(file.path(campaign_root,
    "stronger_window_base_contract.csv"))
  execution <- app_joint_aoa_read_execution_contract(file.path(scenario_root,
    "frozen_execution_contract.csv"))
  oracle_registry <- app_read_csv(file.path(scenario_root,
    "r2_oracle_registry.csv"))
  oracle_row <- oracle_registry[oracle_registry$replicate_id == row$replicate_id[[1L]],
    , drop = FALSE]
  app_joint_normal_r2_require(nrow(oracle_row) == 1L &&
    file.exists(oracle_row$oracle_path[[1L]]) &&
    identical(app_sha256_file(oracle_row$oracle_path[[1L]]),
      oracle_row$oracle_sha256[[1L]]), "R2 worker oracle identity failed")
  oracle <- readRDS(oracle_row$oracle_path[[1L]])
  fixture <- readRDS(row$fixture_path[[1L]])
  origins <- as.integer(strsplit(as.character(row$origin_indices[[1L]]), ";",
    fixed = TRUE)[[1L]])
  started <- Sys.time()
  captured <- app_joint_sw_capture_warnings(function() {
    tryCatch(app_joint_aoa_score_ridge_mixture(fixture, row, base, origins,
      execution, oracle), error = identity)
  })
  warnings <- captured$warnings
  if (inherits(captured$value, "error")) {
    summary <- cbind(row, data.frame(status = "contract_disqualified",
      disqualification_reason = conditionMessage(captured$value), protected_rows_loaded = 0L,
      recursive_state_finite = FALSE, training_location_mae = NA_real_,
      training_location_rmse = NA_real_, horizon1_location_mae = NA_real_,
      recursive_location_mae = NA_real_, calibration_acrps_mean = NA_real_,
      calibration_acrps_sd = NA_real_, origin_marginal_dgp_integrated_acrps = NA_real_,
      realized_acrps = NA_real_, forecast_operator = "gaussian_posterior_predictive_mixture",
      location_functionals_finite = FALSE, hard_functional_pass = FALSE,
      recursive_paths = execution$recursive_paths,
      report_uniform_count = execution$report_uniforms,
      transition_seed = as.integer(row$dgp_seed[[1L]]) +
        execution$transition_seed_offset,
      warning_count = length(warnings), warning_messages = paste(warnings, collapse = " | "),
      runtime_seconds_total = as.numeric(difftime(Sys.time(), started, units = "secs")),
      aoa_stage = "r2", scientific_eligibility = TRUE, stringsAsFactors = FALSE))
  } else {
    summary <- app_joint_aoa_ridge_stage_summary(captured$value, row, "r2",
      warnings, started)
    summary$scientific_eligibility <- TRUE
    summary$disqualification_reason <- ""
  }
  summary$source_git_head <- contract$scientific_head
  summary$source_git_branch <- git_state$branch[[1L]]
  summary$control_git_head <- control_state$head
  summary$control_git_branch <- control_state$branch
  summary$control_module_sha256 <- control_state$module_sha256
  summary$worker_plan_sha256 <- expected_plan
  summary$fixture_sha256 <- app_sha256_file(row$fixture_path[[1L]])
  summary$oracle_sha256 <- oracle_row$oracle_sha256[[1L]]
  files <- c(summary = app_write_csv(summary, file.path(tmp, "summary.csv")),
    warnings = app_write_csv(data.frame(warning_index = seq_along(warnings),
      warning_message = as.character(warnings), stringsAsFactors = FALSE),
      file.path(tmp, "warnings.csv")))
  app_joint_shared_write_manifest(tmp, files)
  verified <- app_joint_shared_verify_manifest(tmp, file.path(tmp, "artifact_manifest.csv"))
  app_joint_normal_r2_require(nrow(verified) > 0L && all(verified$verified),
    "R2 worker artifact manifest failed")
  writeLines("completed", file.path(tmp, "DONE"))
  if (dir.exists(out)) unlink(out, recursive = TRUE, force = TRUE)
  app_ensure_dir(dirname(out))
  if (!file.rename(tmp, out)) stop("Could not publish R2 worker.", call. = FALSE)
  invisible(out)
}

app_joint_normal_r2_apply_rules <- function(scores, scenario_root) {
  scientific_contract <- app_joint_aoa_read_contract(file.path(
    app_joint_aoa_campaign_root(scenario_root), "frozen_contract.csv"))
  axes <- app_joint_aoa_read_axes(file.path(app_joint_aoa_campaign_root(scenario_root),
    "frozen_axes.csv"))
  baseline <- app_read_csv(file.path(scenario_root, "r1a_baseline_aggregate.csv"))
  aggregate <- app_joint_aoa_ridge_aggregate(scores)
  app_joint_normal_r1b_apply_screen_rules(aggregate, scores, baseline,
    scientific_contract, axes)
}

app_joint_normal_r2_diversity_key <- function(x) {
  lag_band <- cut(x$response_lags, c(-Inf, 2, 5, 10, 24, Inf),
    labels = c("lag_tiny", "lag_short", "lag_medium", "lag_long", "lag_extended"))
  budget_band <- cut(x$retained_state_budget, c(-Inf, 16, 32, 48, 64, Inf),
    labels = c("state_tiny", "state_small", "state_medium", "state_large", "state_upper"))
  rho_band <- cut(x$rho_requested_max, c(-Inf, 0.25, 0.75, 1, Inf),
    labels = c("rho_low", "rho_mid", "rho_high", "rho_supercritical"))
  scale_band <- cut(x$input_scale, c(-Inf, 0.005, 0.05, 0.5, Inf),
    labels = c("scale_tiny", "scale_small", "scale_mid", "scale_large"))
  paste(x$candidate_role, x$D, lag_band, budget_band, rho_band, scale_band,
    sep = "|")
}

app_joint_normal_r2_select_frontier <- function(aggregate, plan, contract) {
  require <- app_joint_normal_r2_require
  eligible <- aggregate[app_as_bool_vec(aggregate$fit_capable) &
    app_as_bool_vec(aggregate$joint_backend_eligible) &
    app_as_bool_vec(aggregate$hard_functional_pass_all), , drop = FALSE]
  eligible <- eligible[order(eligible$rank), , drop = FALSE]
  require(nrow(eligible) >= contract$frontier_count,
    "too few fit-capable R2 candidates for the frozen R3 frontier")
  candidate_plan <- plan[!duplicated(plan$candidate_id), , drop = FALSE]
  authority <- candidate_plan$candidate_id[
    candidate_plan$r2_selection_reason == "historical_authority"]
  authority_row <- aggregate[aggregate$candidate_id %in% authority, , drop = FALSE]
  require(length(authority) == 1L && nrow(authority_row) == 1L &&
    app_as_bool_vec(authority_row$joint_backend_eligible)[[1L]] &&
    app_as_bool_vec(authority_row$hard_functional_pass_all)[[1L]],
    "historical authority is not uniquely valid as an R2 reporting reference")
  pre_r2 <- aggregate[aggregate$candidate_id == contract$pre_r2_winner_id,
    , drop = FALSE]
  require(nrow(pre_r2) == 1L &&
    app_as_bool_vec(pre_r2$joint_backend_eligible)[[1L]] &&
    app_as_bool_vec(pre_r2$hard_functional_pass_all)[[1L]],
    "pre-R2 winner is not uniquely valid as an R2 reporting reference")
  selected <- unique(c(authority, contract$pre_r2_winner_id))
  append_ids <- function(ids, limit = length(ids)) {
    ids <- ids[!ids %in% selected]
    selected <<- c(selected, head(ids, limit))
  }
  append_ids(eligible$candidate_id, 1L)
  for (role in unique(eligible$candidate_role)) {
    append_ids(eligible$candidate_id[eligible$candidate_role == role],
      contract$role_representative_count)
  }
  remaining <- eligible[!eligible$candidate_id %in% selected, , drop = FALSE]
  remaining$diversity_key <- app_joint_normal_r2_diversity_key(remaining)
  diverse <- app_bind_rows_fill(lapply(split(remaining, remaining$diversity_key),
    function(x) x[1L, , drop = FALSE]))
  if (nrow(diverse)) {
    diverse <- diverse[order(diverse$rank, diverse$candidate_id), , drop = FALSE]
    append_ids(diverse$candidate_id, contract$diversity_quota)
  }
  append_ids(eligible$candidate_id, contract$frontier_count - length(selected))
  require(length(selected) == contract$frontier_count && !anyDuplicated(selected),
    "R3 frontier allocation failed")
  frontier <- aggregate[match(selected, aggregate$candidate_id), , drop = FALSE]
  require(!anyNA(frontier$candidate_id), "R3 frontier rows are incomplete")
  frontier$advancement_rank <- seq_len(nrow(frontier))
  winner <- eligible$candidate_id[[1L]]
  frontier$advancement_reason <- ifelse(frontier$candidate_id == authority,
    "historical_authority", ifelse(frontier$candidate_id ==
      contract$pre_r2_winner_id, "pre_r2_winner_reference",
      ifelse(frontier$candidate_id == winner, "numerical_winner",
        "score_diversity_frontier")))
  frontier
}

app_joint_normal_r2_contrasts <- function(scores, aggregate, plan, scenario_root) {
  candidate_plan <- plan[!duplicated(plan$candidate_id), , drop = FALSE]
  authority <- candidate_plan$candidate_id[
    candidate_plan$r2_selection_reason == "historical_authority"][[1L]]
  prior <- app_read_csv(file.path(scenario_root, "local1_final_decision.csv"))
  reference_ids <- unique(c(authority, prior$best_candidate_id[[1L]]))
  out <- app_bind_rows_fill(lapply(reference_ids, function(reference_id) {
    reference <- scores[scores$candidate_id == reference_id,
      c("replicate_id", "origin_marginal_dgp_integrated_acrps"), drop = FALSE]
    names(reference)[[2L]] <- "reference_score"
    merged <- merge(scores[, c("candidate_id", "replicate_id",
      "origin_marginal_dgp_integrated_acrps"), drop = FALSE], reference,
      by = "replicate_id", all.x = TRUE, sort = FALSE)
    merged$delta <- merged$origin_marginal_dgp_integrated_acrps - merged$reference_score
    groups <- split(merged, merged$candidate_id)
    app_bind_rows_fill(lapply(groups, function(x) data.frame(
      candidate_id = x$candidate_id[[1L]], reference_id = reference_id,
      mean_delta = mean(x$delta), favorable_fixtures = sum(x$delta < 0),
      tied_fixtures = sum(x$delta == 0), fixtures = nrow(x),
      stringsAsFactors = FALSE)))
  }))
  rank_map <- setNames(aggregate$rank, aggregate$candidate_id)
  out$candidate_rank <- unname(rank_map[out$candidate_id])
  out[order(out$reference_id, out$candidate_rank), , drop = FALSE]
}

app_joint_normal_r2_make_r3_plan <- function(frontier, r2_plan, scenario_root, contract) {
  meta <- r2_plan[!duplicated(r2_plan$candidate_id), , drop = FALSE]
  meta <- meta[match(frontier$candidate_id, meta$candidate_id), , drop = FALSE]
  app_joint_normal_r2_require(!anyNA(meta$candidate_id),
    "R3 frontier metadata are incomplete")
  drop <- c("replicate_id", "dgp_seed", "fixture_path", "r2_worker_id",
    "origin_indices", "source_combined_rank", "r2_selection_reason")
  meta <- meta[, setdiff(names(meta), drop), drop = FALSE]
  meta$advancement_rank <- frontier$advancement_rank
  meta$advancement_reason <- frontier$advancement_reason
  seeded <- app_bind_rows_fill(lapply(contract$reservoir_seed_offsets, function(offset) {
    x <- meta
    x$base_reservoir_seed <- as.integer(x$reservoir_seed)
    x$reservoir_seed <- as.integer(x$reservoir_seed) + as.integer(offset)
    x$reservoir_seed_offset <- as.integer(offset)
    x$execution_signature <- vapply(seq_len(nrow(x)), function(i) {
      app_joint_qvp_sha256_text(paste(x$structural_signature[[i]],
        x$reservoir_seed[[i]], x$rho_regime[[i]], sep = "|"))
    }, character(1L))
    x
  }))
  fixtures <- app_read_csv(file.path(scenario_root, "fixture_manifest.csv"))
  fixtures <- fixtures[, c("replicate_id", "dgp_seed", "fixture_path"), drop = FALSE]
  out <- merge(seeded, fixtures, by = NULL)
  out <- out[order(out$replicate_id, out$advancement_rank,
    out$reservoir_seed_offset, out$candidate_id), , drop = FALSE]
  out$r3_worker_id <- seq_len(nrow(out))
  out$origin_indices <- paste(contract$origins, collapse = ";")
  app_joint_normal_r2_require(nrow(out) == contract$r3_worker_count &&
    length(unique(out$candidate_id)) == contract$frontier_count &&
    all(table(out$candidate_id) == contract$fixture_count *
      length(contract$reservoir_seed_offsets)) && !anyDuplicated(out$r3_worker_id),
    "frozen R3 plan cardinality failed")
  out
}

app_joint_normal_r2_finalize <- function(root, control_root,
    scientific_root = getwd()) {
  scenario_root <- app_joint_aoa_scenario_root(root)
  contract <- app_joint_normal_r2_read_contract(control_root)
  preflight <- app_joint_normal_r2_preflight(root, control_root, scientific_root)
  scores <- app_joint_aoa_collect(scenario_root, "r2")
  plan <- app_read_csv(file.path(scenario_root, "r2_worker_plan.csv"))
  execution <- app_joint_aoa_read_execution_contract(file.path(scenario_root,
    "frozen_execution_contract.csv"))
  require <- app_joint_normal_r2_require
  require(nrow(scores) == contract$worker_count &&
    length(unique(scores$candidate_id)) == contract$candidate_count &&
    all(table(scores$candidate_id) == contract$fixture_count) &&
    !anyDuplicated(scores$r2_worker_id), "R2 terminal cardinality failed")
  expected_control_head <- Sys.getenv("JOINT_AOA_CONTROL_HEAD", unset = "")
  control_state <- app_joint_normal_r2_control_state(control_root)
  require(nzchar(expected_control_head) && identical(control_state$head,
    expected_control_head) &&
    identical(control_state$branch, contract$control_branch) &&
    all(scores$control_git_branch == contract$control_branch) &&
    all(scores$control_git_head == contract$worker_control_head) &&
    all(scores$control_module_sha256 == contract$worker_control_module_sha256),
    "R2 control identity failed")
  require(all(scores$source_git_head == contract$scientific_head) &&
    all(scores$worker_plan_sha256 == contract$r2_plan_sha256) &&
    all(as.integer(scores$protected_rows_loaded) == 0L) &&
    all(scores$forecast_operator == "gaussian_posterior_predictive_mixture") &&
    all(as.integer(scores$recursive_paths) == execution$recursive_paths) &&
    all(as.integer(scores$report_uniform_count) == execution$report_uniforms) &&
    all(as.integer(scores$transition_seed) == as.integer(scores$dgp_seed) +
      execution$transition_seed_offset), "R2 scientific identity failed")
  aggregate <- app_joint_normal_r2_apply_rules(scores, scenario_root)
  frontier <- app_joint_normal_r2_select_frontier(aggregate, plan, contract)
  contrasts <- app_joint_normal_r2_contrasts(scores, aggregate, plan, scenario_root)
  r3 <- app_joint_normal_r2_make_r3_plan(frontier, plan, scenario_root, contract)
  next_files <- app_joint_aoa_freeze_plan(scenario_root, "r3", r3)
  eligible <- aggregate[app_as_bool_vec(aggregate$fit_capable) &
    app_as_bool_vec(aggregate$joint_backend_eligible) &
    app_as_bool_vec(aggregate$hard_functional_pass_all), , drop = FALSE]
  eligible <- eligible[order(eligible$rank), , drop = FALSE]
  require(nrow(eligible) > 0L, "R2 produced no eligible numerical winner")
  best <- eligible[1L, , drop = FALSE]
  candidate_plan <- plan[!duplicated(plan$candidate_id), , drop = FALSE]
  authority_id <- candidate_plan$candidate_id[
    candidate_plan$r2_selection_reason == "historical_authority"][[1L]]
  authority <- aggregate[aggregate$candidate_id == authority_id, , drop = FALSE]
  local_rows <- aggregate[aggregate$candidate_role == "local_expansion_top32", , drop = FALSE]
  decision <- data.frame(status = "R2_COMPLETE_R3_FROZEN_NOT_LAUNCHED",
    terminal_workers = nrow(scores), failed_workers = 0L,
    contract_disqualified_workers = sum(scores$status == "contract_disqualified"),
    candidates = nrow(aggregate), fit_capable_candidates = sum(aggregate$fit_capable),
    baseline_improving_candidates = sum(aggregate$improves_baseline),
    local_fit_capable_candidates = sum(local_rows$fit_capable),
    local_baseline_improving_candidates = sum(local_rows$improves_baseline),
    selected_candidate_id = best$candidate_id,
    selected_candidate_role = best$candidate_role,
    selected_primary_score = best$origin_marginal_dgp_integrated_acrps_mean,
    selected_training_mae = best$training_location_mae_mean,
    selected_horizon1_mae = best$horizon1_location_mae_mean,
    selected_recursive_mae = best$recursive_location_mae_mean,
    historical_authority_id = authority_id,
    historical_authority_fit_capable = app_as_bool_vec(authority$fit_capable)[[1L]],
    historical_authority_retained_as_reference = TRUE,
    pre_r2_winner_id = contract$pre_r2_winner_id,
    pre_r2_winner_fit_capable = app_as_bool_vec(aggregate$fit_capable[
      aggregate$candidate_id == contract$pre_r2_winner_id])[[1L]],
    pre_r2_winner_retained_as_reference = TRUE,
    frontier_candidates = nrow(frontier), r3_workers = nrow(r3),
    r3_launched = FALSE, repeated_expansion_allowed = FALSE,
    protected_rows_opened = FALSE, article_updated = FALSE,
    scientific_head = contract$scientific_head,
    control_head = expected_control_head,
    stringsAsFactors = FALSE)
  provenance <- data.frame(control_version = contract$version,
    scientific_head = contract$scientific_head,
    control_head = expected_control_head,
    control_branch = contract$control_branch,
    control_module_sha256 = control_state$module_sha256,
    worker_control_head = contract$worker_control_head,
    worker_control_module_sha256 = contract$worker_control_module_sha256,
    r2_plan_sha256 = contract$r2_plan_sha256,
    r2_oracle_plan_sha256 = app_joint_normal_r2_oracle_plan_hash(scenario_root),
    r2_oracle_manifest_sha256 = app_sha256_file(file.path(scenario_root,
      "r2_oracle_final_manifest.csv")),
    local1_manifest_sha256 = contract$local1_manifest_sha256,
    protected_rows_opened = FALSE, stringsAsFactors = FALSE)
  files <- c(scores = app_write_csv(scores, file.path(scenario_root, "r2_scores.csv")),
    aggregate = app_write_csv(aggregate, file.path(scenario_root, "r2_aggregate.csv")),
    contrasts = app_write_csv(contrasts, file.path(scenario_root,
      "r2_reference_contrasts.csv")),
    frontier = app_write_csv(frontier, file.path(scenario_root, "r2_frontier.csv")),
    decision = app_write_csv(decision, file.path(scenario_root, "r2_decision.csv")),
    health = app_write_csv(app_joint_normal_r2_health(scenario_root),
      file.path(scenario_root, "r2_health.csv")),
    preflight = app_write_csv(preflight, file.path(scenario_root, "r2_preflight.csv")),
    provenance = app_write_csv(provenance,
      file.path(scenario_root, "r2_control_provenance.csv")), next_files)
  manifest <- app_joint_shared_write_manifest(scenario_root, files,
    filename = "r2_final_manifest.csv")
  verified <- app_joint_shared_verify_manifest(scenario_root, manifest)
  require(nrow(verified) == length(files) && all(verified$verified),
    "R2 final manifest failed")
  app_write_csv(verified, file.path(scenario_root,
    "r2_final_manifest_verification.csv"))
  decision
}
