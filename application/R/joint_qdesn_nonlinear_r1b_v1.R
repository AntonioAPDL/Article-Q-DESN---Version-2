# Tranche-B control and combined broad-screen finalization for Nonlinear reservoir-friendly.

app_joint_nonlinear_r1b_contract_path <- function(control_root = app_path()) file.path(
  control_root, "application", "config",
  "joint_qdesn_nonlinear_r1b_v1_execution.csv")

app_joint_nonlinear_r1b_read_contract <- function(control_root = app_path()) {
  table <- app_read_csv(app_joint_nonlinear_r1b_contract_path(control_root))
  app_check_required_columns(table, c("section", "name", "value", "type", "description"),
    "Nonlinear reservoir-friendly R1B execution contract")
  if (anyDuplicated(table$name)) stop(
    "Nonlinear reservoir-friendly R1B contract fields are duplicated.", call. = FALSE)
  value <- function(name) {
    row <- table[table$name == name, , drop = FALSE]
    if (nrow(row) != 1L) stop(sprintf(
      "Nonlinear reservoir-friendly R1B field '%s' is not unique.", name), call. = FALSE)
    as.character(row$value[[1L]])
  }
  list(table = table, version = value("control_version"),
    scenario_id = value("scenario_id"),
    scientific_head = value("required_scientific_head"),
    scientific_branch = value("required_scientific_branch"),
    source_manifest_sha256 = value("required_source_manifest_sha256"),
    r1a_plan_sha256 = value("r1a_plan_sha256"),
    r1b_plan_sha256 = value("r1b_plan_sha256"),
    r1a_final_manifest_sha256 = value("r1a_final_manifest_sha256"),
    r1a_decision_sha256 = value("r1a_decision_sha256"),
    oracle_final_manifest_sha256 = value("oracle_final_manifest_sha256"),
    r1a_baseline_manifest_sha256 = value("r1a_baseline_manifest_sha256"),
    preparation_manifest_sha256 = value("preparation_manifest_sha256"),
    preparation_verification_sha256 = value("preparation_verification_sha256"),
    frozen_contract_sha256 = value("frozen_contract_sha256"),
    frozen_axes_sha256 = value("frozen_axes_sha256"),
    execution_contract_sha256 = value("execution_contract_sha256"),
    fixture_manifest_sha256 = value("fixture_manifest_sha256"),
    r2_candidate_ceiling = as.integer(value("r2_candidate_ceiling")),
    local_boundary_fraction = as.numeric(value("local_expansion_boundary_fraction")),
    local_expansion_maximum = as.integer(value("local_expansion_maximum")),
    maximum_workers = as.integer(value("maximum_physical_workers")),
    minimum_reserved_cores = as.integer(value("minimum_reserved_physical_cores")),
    minimum_data_free_gib = as.numeric(value("minimum_data_free_gib")),
    minimum_memory_gib = as.numeric(value("minimum_available_memory_gib")),
    pinned_r_version = value("pinned_r_version"))
}

app_joint_nonlinear_r1b_require <- function(ok, message) {
  if (!isTRUE(ok)) stop(paste("JOINT_NONLINEAR_R1B:", message), call. = FALSE)
}

app_joint_nonlinear_r1b_verify_frozen_inputs <- function(scenario_root, control,
    scientific_root = getwd()) {
  require <- app_joint_nonlinear_r1b_require
  scenario_pins <- c(
    r1a_final_manifest.csv = control$r1a_final_manifest_sha256,
    r1a_decision.csv = control$r1a_decision_sha256,
    oracle_final_manifest.csv = control$oracle_final_manifest_sha256,
    r1a_baseline_manifest.csv = control$r1a_baseline_manifest_sha256,
    frozen_execution_contract.csv = control$execution_contract_sha256,
    fixture_manifest.csv = control$fixture_manifest_sha256)
  paths <- file.path(scenario_root, names(scenario_pins))
  require(all(file.exists(paths)), "one or more frozen R1A inputs are absent")
  observed <- unname(tools::sha256sum(paths))
  require(identical(tolower(observed), tolower(unname(scenario_pins))),
    "frozen R1A input hashes changed")
  campaign_root <- app_joint_aoa_campaign_root(scenario_root)
  campaign_pins <- c(
    preparation_manifest.csv = control$preparation_manifest_sha256,
    preparation_manifest_verification.csv = control$preparation_verification_sha256,
    frozen_contract.csv = control$frozen_contract_sha256,
    frozen_axes.csv = control$frozen_axes_sha256)
  campaign_paths <- file.path(campaign_root, names(campaign_pins))
  require(all(file.exists(campaign_paths)),
    "one or more frozen campaign inputs are absent")
  require(identical(tolower(unname(tools::sha256sum(campaign_paths))),
    tolower(unname(campaign_pins))), "frozen campaign input hashes changed")
  require(identical(app_sha256_file(file.path(scenario_root, "r1a_worker_plan.csv")),
    control$r1a_plan_sha256), "R1A worker plan changed")
  require(identical(app_sha256_file(file.path(scenario_root, "r1b_worker_plan.csv")),
    control$r1b_plan_sha256), "R1B worker plan changed")
  source_manifest <- file.path(scientific_root, "docs", "reproducibility",
    "joint_qdesn_nonlinear_r1a_v1_sources_20261207.csv")
  require(file.exists(source_manifest) && identical(app_sha256_file(source_manifest),
    control$source_manifest_sha256), "frozen scientific source manifest changed")
  preparation <- app_joint_shared_verify_manifest(campaign_root,
    file.path(campaign_root, "preparation_manifest.csv"))
  require(nrow(preparation) > 0L && all(preparation$verified),
    "preparation_manifest.csv does not verify")
  recorded_preparation <- app_read_csv(file.path(campaign_root,
    "preparation_manifest_verification.csv"))
  require(nrow(recorded_preparation) == nrow(preparation) &&
    all(app_as_bool_vec(recorded_preparation$verified)),
    "recorded preparation verification is incomplete")
  for (manifest in c("oracle_final_manifest.csv", "r1a_baseline_manifest.csv",
      "r1a_final_manifest.csv")) {
    verified <- app_joint_shared_verify_manifest(scenario_root,
      file.path(scenario_root, manifest))
    require(nrow(verified) > 0L && all(verified$verified),
      paste(manifest, "does not verify"))
  }
  decision <- app_read_csv(file.path(scenario_root, "r1a_decision.csv"))
  require(nrow(decision) == 1L &&
    identical(decision$status[[1L]], "R1A_COMPLETE_R1B_FROZEN_NOT_LAUNCHED") &&
    identical(decision$next_stage[[1L]], "r1b") &&
    as.integer(decision$next_stage_workers[[1L]]) == 12288L &&
    !app_as_bool_vec(decision$protected_arm_b_opened)[[1L]],
    "R1A did not authorize the frozen R1B plan")
  invisible(TRUE)
}

app_joint_nonlinear_r1b_plan_audit <- function(scenario_root) {
  registry <- app_read_csv(file.path(scenario_root, "candidate_registry.csv"))
  plan_a <- app_read_csv(file.path(scenario_root, "r1a_worker_plan.csv"))
  plan_b <- app_read_csv(file.path(scenario_root, "r1b_worker_plan.csv"))
  ids_a <- unique(plan_a$candidate_id); ids_b <- unique(plan_b$candidate_id)
  role_table <- table(registry$candidate_role, registry$tranche)
  checks <- c(rows = nrow(plan_b) == 12288L,
    unique_candidates = length(ids_b) == 4096L,
    three_contexts_each = all(table(plan_b$candidate_id) == 3L),
    tranche_b_only = all(plan_b$tranche == "B"),
    a_b_no_overlap = !length(intersect(ids_a, ids_b)),
    a_b_union_registry = setequal(union(ids_a, ids_b), registry$candidate_id),
    replicate_balance = identical(as.integer(table(plan_b$replicate_id)),
      rep(4096L, 3L)),
    roles_balanced = all(role_table[, "A"] == role_table[, "B"]),
    protected_paths_absent = !any(grepl("final|evaluation|arm_b", plan_b$fixture_path,
      ignore.case = TRUE)))
  data.frame(check = names(checks), passed = unname(checks), stringsAsFactors = FALSE)
}

app_joint_nonlinear_r1b_preflight <- function(root, control_root,
    scientific_root = getwd(), observed_scientific_head = NULL) {
  control <- app_joint_nonlinear_r1b_read_contract(control_root)
  scenario_root <- app_joint_aoa_scenario_root(root, control$scenario_id)
  if (is.null(observed_scientific_head)) {
    observed_scientific_head <- app_joint_shared_git_state()$head[[1L]]
  }
  app_joint_nonlinear_r1b_require(identical(observed_scientific_head,
    control$scientific_head), "scientific worktree HEAD is not frozen")
  app_joint_nonlinear_r1b_verify_frozen_inputs(scenario_root, control, scientific_root)
  app_joint_aoa_verify_plan(scenario_root, "r1b")
  audit <- app_joint_nonlinear_r1b_plan_audit(scenario_root)
  app_joint_nonlinear_r1b_require(all(audit$passed), "R1B plan integrity failed")
  data.frame(status = "R1B_PREFLIGHT_PASS", scenario_id = control$scenario_id,
    workers = 12288L, candidates = 4096L, protected_rows_opened = FALSE,
    scientific_head = control$scientific_head,
    r1b_plan_sha256 = control$r1b_plan_sha256, stringsAsFactors = FALSE)
}

app_joint_nonlinear_r1b_apply_screen_rules <- function(aggregate, scores, baseline,
    scientific_contract, axes) {
  margin <- function(value, reference, relative, absolute) {
    value <= reference + max(abs(reference) * relative, absolute)
  }
  aggregate$fit_capable <- app_as_bool_vec(aggregate$hard_functional_pass_all) &
    !app_as_bool_vec(aggregate$diagnostic_only) &
    mapply(margin, aggregate$training_location_mae_mean,
      MoreArgs = list(reference = baseline$training_location_mae_mean[[1L]],
        relative = scientific_contract$median_relative_margin,
        absolute = scientific_contract$median_absolute_margin)) &
    mapply(margin, aggregate$horizon1_location_mae_mean,
      MoreArgs = list(reference = baseline$horizon1_location_mae_mean[[1L]],
        relative = scientific_contract$horizon1_relative_margin,
        absolute = scientific_contract$horizon1_absolute_margin))
  aggregate$improves_baseline <- aggregate$fit_capable &
    aggregate$origin_marginal_dgp_integrated_acrps_mean <
      baseline$origin_marginal_dgp_integrated_acrps_mean[[1L]]
  aggregate$fixture_rank_stable <- app_joint_aoa_fixture_stability(scores, aggregate)
  aggregate$on_search_boundary <- app_joint_aoa_boundary_flag(aggregate, axes)
  order_index <- order(!aggregate$fit_capable,
    aggregate$origin_marginal_dgp_integrated_acrps_mean,
    aggregate$recursive_location_mae_worst, aggregate$training_location_mae_mean,
    aggregate$retained_state_budget, aggregate$candidate_id)
  aggregate$rank <- match(seq_len(nrow(aggregate)), order_index)
  aggregate
}

app_joint_nonlinear_r1b_normalize_stage_id <- function(scores, stage_id) {
  require <- app_joint_nonlinear_r1b_require
  index <- which(names(scores) == stage_id)
  require(length(index) == 1L, paste("expected exactly one", stage_id, "column"))
  names(scores)[index] <- "screen_worker_id"
  scores
}

app_joint_nonlinear_r1b_normalize_serialized_types <- function(scores) {
  if ("source_rhs_tau0" %in% names(scores)) {
    value <- scores$source_rhs_tau0
    if (is.logical(value)) {
      app_joint_nonlinear_r1b_require(all(is.na(value)),
        "logical source_rhs_tau0 contains a non-missing value")
    }
    app_joint_nonlinear_r1b_require(is.numeric(value) || is.logical(value),
      "source_rhs_tau0 has an unsupported serialized type")
    scores$source_rhs_tau0 <- as.numeric(value)
  }
  if ("warning_messages" %in% names(scores)) {
    value <- scores$warning_messages
    if (is.logical(value)) {
      app_joint_nonlinear_r1b_require(all(is.na(value)),
        "logical warning_messages contains a non-missing value")
      value <- rep("", length(value))
    }
    app_joint_nonlinear_r1b_require(is.character(value),
      "warning_messages has an unsupported serialized type")
    value[is.na(value)] <- ""
    scores$warning_messages <- value
  }
  scores
}

app_joint_nonlinear_r1b_combine_scores <- function(scores_a, scores_b) {
  require <- app_joint_nonlinear_r1b_require
  scores_a <- app_joint_nonlinear_r1b_normalize_stage_id(scores_a, "r1a_worker_id")
  scores_b <- app_joint_nonlinear_r1b_normalize_stage_id(scores_b, "r1b_worker_id")
  scores_a <- app_joint_nonlinear_r1b_normalize_serialized_types(scores_a)
  scores_b <- app_joint_nonlinear_r1b_normalize_serialized_types(scores_b)
  require(identical(names(scores_a), names(scores_b)),
    "R1A and R1B substantive schemas differ")
  classes_a <- vapply(scores_a, function(x) paste(class(x), collapse = "/"), character(1L))
  classes_b <- vapply(scores_b, function(x) paste(class(x), collapse = "/"), character(1L))
  require(identical(unname(classes_a), unname(classes_b)),
    "R1A and R1B column classes differ")
  rbind(scores_a, scores_b)
}

app_joint_nonlinear_r1b_full_coverage <- function(aggregate, registry) {
  roles <- sort(unique(registry$candidate_role))
  role_rows <- app_bind_rows_fill(lapply(roles, function(role) {
    expected <- sum(registry$candidate_role == role)
    observed <- sum(aggregate$candidate_role == role)
    data.frame(required_stratum = paste0("role:", role), expected = expected,
      observed = observed, coverage_pass = observed == expected, stringsAsFactors = FALSE)
  }))
  boundary <- data.frame(required_stratum = c("depth_min", "depth_max", "lag_min",
      "lag_max", "promotable", "diagnostic", "subcritical", "supercritical"),
    expected = 1L,
    observed = c(sum(aggregate$D == min(registry$D)),
      sum(aggregate$D == max(registry$D)),
      sum(aggregate$response_lags == min(registry$response_lags)),
      sum(aggregate$response_lags == max(registry$response_lags)),
      sum(!app_as_bool_vec(aggregate$diagnostic_only)),
      sum(app_as_bool_vec(aggregate$diagnostic_only)),
      sum(aggregate$rho_requested_max < 1), sum(aggregate$rho_requested_max >= 1)),
    stringsAsFactors = FALSE)
  boundary$coverage_pass <- boundary$observed >= boundary$expected
  rbind(role_rows, boundary)
}

app_joint_nonlinear_r1b_postscreen_decision <- function(aggregate, coverage, control) {
  eligible <- aggregate[aggregate$fit_capable &
    app_as_bool_vec(aggregate$joint_backend_eligible), , drop = FALSE]
  eligible <- eligible[order(eligible$rank), , drop = FALSE]
  top32 <- head(eligible, 32L)
  boundary_fraction <- if (nrow(top32)) mean(top32$on_search_boundary) else 1
  baseline_improvement <- any(aggregate$improves_baseline)
  expansion_required <- !baseline_improvement || !nrow(top32) ||
    boundary_fraction >= control$local_boundary_fraction
  data.frame(
    status = if (expansion_required) "LOCAL_EXPANSION_REQUIRED_NOT_PREPARED" else
      "R2_FRONTIER_AUTHORIZED",
    local_expansion_required = expansion_required,
    local_expansion_count = 0L,
    baseline_improvement_present = baseline_improvement,
    fit_capable_candidates = sum(aggregate$fit_capable),
    promotable_fit_capable_candidates = nrow(eligible),
    baseline_improving_candidates = sum(aggregate$improves_baseline),
    top_boundary_count = sum(top32$on_search_boundary),
    top_candidate_count = nrow(top32), boundary_fraction = boundary_fraction,
    boundary_fraction_trigger = control$local_boundary_fraction,
    stable_top64 = sum(head(eligible, 64L)$fixture_rank_stable),
    coverage_pass = all(coverage$coverage_pass),
    stringsAsFactors = FALSE)
}

app_joint_nonlinear_r1b_r2_frontier <- function(aggregate, registry, fixtures,
    scientific_contract, control) {
  authority <- registry[registry$source_candidate_role == "anchor_authoritative_v2",
    , drop = FALSE]
  app_joint_nonlinear_r1b_require(nrow(authority) == 1L,
    "the historical authority is not unique")
  pool <- aggregate[aggregate$fit_capable &
    app_as_bool_vec(aggregate$joint_backend_eligible), , drop = FALSE]
  pool <- pool[order(pool$rank), , drop = FALSE]
  pool <- pool[!pool$candidate_id %in% authority$candidate_id, , drop = FALSE]
  pool <- head(pool, max(0L, control$r2_candidate_ceiling - nrow(authority)))
  ids <- c(authority$candidate_id, pool$candidate_id)
  candidates <- registry[match(ids, registry$candidate_id), , drop = FALSE]
  app_joint_nonlinear_r1b_require(!anyNA(candidates$candidate_id) &&
    nrow(candidates) <= control$r2_candidate_ceiling,
    "R2 frontier is malformed")
  candidates$source_combined_rank <- aggregate$rank[
    match(candidates$candidate_id, aggregate$candidate_id)]
  candidates$r2_selection_reason <- ifelse(candidates$candidate_id ==
    authority$candidate_id, "historical_authority", "fit_capable_rank")
  plan <- merge(candidates,
    fixtures[, c("replicate_id", "dgp_seed", "fixture_path")], by = NULL)
  plan <- plan[order(plan$replicate_id, plan$source_combined_rank,
    plan$candidate_id, na.last = TRUE), , drop = FALSE]
  plan$r2_worker_id <- seq_len(nrow(plan))
  plan$origin_indices <- paste(scientific_contract$calibration_origins, collapse = ";")
  plan
}

app_joint_aoa_finalize_r1b <- function(root, control_root,
    scientific_root = getwd()) {
  control <- app_joint_nonlinear_r1b_read_contract(control_root)
  scenario_root <- app_joint_aoa_scenario_root(root, control$scenario_id)
  preflight <- app_joint_nonlinear_r1b_preflight(root, control_root, scientific_root)
  scientific_contract <- app_joint_aoa_read_contract(file.path(
    app_joint_aoa_campaign_root(scenario_root), "frozen_contract.csv"))
  execution <- app_joint_aoa_read_execution_contract(file.path(scenario_root,
    "frozen_execution_contract.csv"))
  scores_a <- app_joint_aoa_collect(scenario_root, "r1a")
  scores_b <- app_joint_aoa_collect(scenario_root, "r1b")
  plan_a <- app_read_csv(file.path(scenario_root, "r1a_worker_plan.csv"))
  plan_b <- app_read_csv(file.path(scenario_root, "r1b_worker_plan.csv"))
  registry <- app_read_csv(file.path(scenario_root, "candidate_registry.csv"))
  scores <- app_joint_nonlinear_r1b_combine_scores(scores_a, scores_b)
  require <- app_joint_nonlinear_r1b_require
  require(nrow(scores_a) == nrow(plan_a) && nrow(scores_b) == nrow(plan_b) &&
    nrow(scores) == 24576L, "combined worker cardinality failed")
  require(!anyDuplicated(paste(scores$candidate_id, scores$replicate_id, sep = "::")) &&
    length(unique(scores$candidate_id)) == 8192L &&
    all(table(scores$candidate_id) == 3L), "combined candidate/context identity failed")
  require(setequal(unique(scores_a$candidate_id), registry$candidate_id[registry$tranche == "A"]) &&
    setequal(unique(scores_b$candidate_id), registry$candidate_id[registry$tranche == "B"]),
    "worker outputs do not match their frozen tranches")
  require(all(scores$source_git_head == control$scientific_head),
    "worker scientific source identities differ")
  require(all(scores_a$worker_plan_sha256 == control$r1a_plan_sha256) &&
    all(scores_b$worker_plan_sha256 == control$r1b_plan_sha256),
    "worker plan identities differ")
  require(all(as.integer(scores$protected_rows_loaded) == 0L),
    "protected evaluation rows were opened")
  require(all(scores$forecast_operator == "gaussian_posterior_predictive_mixture") &&
    all(as.integer(scores$recursive_paths) == execution$recursive_paths) &&
    all(as.integer(scores$report_uniform_count) == execution$report_uniforms) &&
    all(as.integer(scores$transition_seed) == as.integer(scores$dgp_seed) +
      execution$transition_seed_offset), "forecast-operator identity failed")
  require(all(vapply(split(scores$oracle_sha256, scores$replicate_id),
    function(x) length(unique(x)) == 1L, logical(1L))),
    "oracle identity differs within a fixture")
  aggregate <- app_joint_aoa_ridge_aggregate(scores)
  baseline <- app_read_csv(file.path(scenario_root, "r1a_baseline_aggregate.csv"))
  axes <- app_joint_aoa_read_axes(file.path(app_joint_aoa_campaign_root(scenario_root),
    "frozen_axes.csv"))
  aggregate <- app_joint_nonlinear_r1b_apply_screen_rules(aggregate, scores, baseline,
    scientific_contract, axes)
  coverage <- app_joint_nonlinear_r1b_full_coverage(aggregate, registry)
  require(all(coverage$coverage_pass), "full-registry coverage failed")
  post <- app_joint_nonlinear_r1b_postscreen_decision(aggregate, coverage, control)
  fixtures <- app_read_csv(file.path(scenario_root, "fixture_manifest.csv"))
  next_files <- character()
  if (post$local_expansion_required[[1L]]) {
    next_stage <- "local_expansion"
    next_workers <- NA_integer_
    status <- "R1B_COMPLETE_LOCAL_EXPANSION_REQUIRED_NOT_PREPARED"
  } else {
    r2 <- app_joint_nonlinear_r1b_r2_frontier(aggregate, registry, fixtures,
      scientific_contract, control)
    next_files <- app_joint_aoa_freeze_plan(scenario_root, "r2", r2)
    next_stage <- "r2"
    next_workers <- nrow(r2)
    status <- "R1B_COMPLETE_R2_FROZEN_NOT_LAUNCHED"
  }
  control_head <- Sys.getenv("JOINT_AOA_CONTROL_HEAD", unset = NA_character_)
  control_branch <- Sys.getenv("JOINT_AOA_CONTROL_BRANCH", unset = NA_character_)
  decision <- data.frame(status = status, terminal_workers = nrow(scores_b),
    combined_terminal_workers = nrow(scores),
    contract_disqualified_workers = sum(scores$status == "contract_disqualified"),
    fit_capable_candidates = sum(aggregate$fit_capable),
    baseline_improving_candidates = sum(aggregate$improves_baseline),
    next_stage = next_stage, next_stage_workers = next_workers,
    next_stage_launched = FALSE, protected_arm_b_opened = FALSE,
    article_updated = FALSE, scientific_head = control$scientific_head,
    control_head = control_head, stringsAsFactors = FALSE)
  provenance <- data.frame(control_version = control$version,
    scientific_head = control$scientific_head,
    control_head = control_head, control_branch = control_branch,
    finalizer_sha256 = app_sha256_file(file.path(control_root, "application", "scripts",
      "finalize_joint_qdesn_nonlinear_r1b_v1.R")),
    control_module_sha256 = app_sha256_file(file.path(control_root, "application", "R",
      "joint_qdesn_nonlinear_r1b_v1.R")),
    protected_rows_opened = FALSE, stringsAsFactors = FALSE)
  files <- c(r1b_scores = app_write_csv(scores_b,
      file.path(scenario_root, "r1b_scores.csv")),
    combined_scores = app_write_csv(scores,
      file.path(scenario_root, "r1ab_scores.csv")),
    combined_aggregate = app_write_csv(aggregate,
      file.path(scenario_root, "r1ab_aggregate.csv")),
    coverage = app_write_csv(coverage,
      file.path(scenario_root, "r1ab_coverage.csv")),
    postscreen = app_write_csv(post,
      file.path(scenario_root, "r1b_postscreen_decision.csv")),
    decision = app_write_csv(decision,
      file.path(scenario_root, "r1b_decision.csv")),
    health = app_write_csv(app_joint_aoa_health(scenario_root, "r1b"),
      file.path(scenario_root, "r1b_health.csv")),
    preflight = app_write_csv(preflight,
      file.path(scenario_root, "r1b_preflight.csv")),
    provenance = app_write_csv(provenance,
      file.path(scenario_root, "r1b_control_provenance.csv")), next_files)
  manifest <- app_joint_shared_write_manifest(scenario_root, files,
    filename = "r1b_final_manifest.csv")
  verified <- app_joint_shared_verify_manifest(scenario_root, manifest)
  require(nrow(verified) == length(files) && all(verified$verified),
    "R1B final manifest failed")
  app_write_csv(verified, file.path(scenario_root,
    "r1b_final_manifest_verification.csv"))
  decision
}
