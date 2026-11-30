# Scenario-generic orchestration for the operator-aligned JOINT campaign.

app_joint_aoa_contract_path <- function() app_path(
  "application/config/joint_qdesn_all_scenario_operator_aligned_v1_contract.csv")

app_joint_aoa_axes_path <- function() app_path(
  "application/config/joint_qdesn_all_scenario_operator_aligned_v1_axes.csv")

app_joint_aoa_scenarios_path <- function() app_path(
  "application/config/joint_qdesn_all_scenario_operator_aligned_v1_scenarios.csv")

app_joint_aoa_baselines_path <- function() app_path(
  "application/config/joint_qdesn_all_scenario_operator_aligned_v1_baselines.csv")

app_joint_aoa_execution_contract_path <- function() app_path(
  "application/config/joint_qdesn_all_scenario_operator_aligned_v1_execution.csv")

app_joint_aoa_default_root <- function() app_path(
  "application/cache/joint_qdesn_all_scenario_operator_aligned_v1_20261129")

app_joint_aoa_value <- function(table, name) {
  row <- table[table$name == name, , drop = FALSE]
  if (nrow(row) != 1L) stop(sprintf("AOA contract field '%s' is not unique.", name), call. = FALSE)
  as.character(row$value[[1L]])
}

app_joint_aoa_read_contract <- function(path = app_joint_aoa_contract_path()) {
  table <- app_read_csv(path)
  app_check_required_columns(table, c("section", "name", "value", "type", "description"),
    "all-scenario operator-aligned contract")
  if (anyDuplicated(table$name)) stop("AOA contract fields are duplicated.", call. = FALSE)
  value <- function(name) app_joint_aoa_value(table, name)
  numvec <- function(name) as.numeric(strsplit(value(name), ";", fixed = TRUE)[[1L]])
  chrvec <- function(name) strsplit(value(name), ";", fixed = TRUE)[[1L]]
  bool <- function(name) identical(tolower(value(name)), "true")
  out <- list(
    table = table,
    version = value("contract_version"), run_tag = value("run_tag"),
    frozen_parent_head = value("frozen_parent_head"),
    scenario_count = as.integer(value("scenario_count")),
    completed_reference_scenario = value("completed_reference_scenario"),
    sentinel_scenario = value("infrastructure_sentinel_scenario"),
    first_scenario = value("first_scientific_scenario"),
    tau = numvec("quantile_grid"), weights = numvec("trapezoidal_weights"),
    washout_rows = as.integer(value("desn_washout_rows")),
    development_rows = as.integer(value("development_rows")),
    internal_fit_rows = as.integer(value("internal_fit_rows")),
    internal_calibration_rows = as.integer(value("internal_calibration_rows")),
    final_evaluation_rows = as.integer(value("final_evaluation_rows")),
    calibration_origins = as.integer(numvec("calibration_origins")),
    broad_origins = as.integer(numvec("broad_origin_indices")),
    max_horizon = as.integer(value("max_horizon")),
    origin_update_policy = value("origin_update_policy"),
    within_origin_policy = value("within_origin_policy"),
    tail_rule = value("tail_rule"),
    tail_slope_cap_multiplier = as.numeric(value("tail_slope_cap_multiplier")),
    posterior_draws = as.integer(value("posterior_draws")),
    paths_per_draw = as.integer(value("paths_per_draw")),
    posterior_particles = as.integer(value("posterior_particles")),
    candidate_count = as.integer(value("candidate_count")),
    control_count = as.integer(value("control_count")),
    local_count = as.integer(value("local_count")),
    layered_count = as.integer(value("layered_count")),
    long_memory_count = as.integer(value("long_memory_count")),
    supercritical_count = as.integer(value("supercritical_count")),
    high_capacity_count = as.integer(value("high_capacity_count")),
    global_count = as.integer(value("global_count")),
    tranche_a_count = as.integer(value("tranche_a_count")),
    tranche_b_count = as.integer(value("tranche_b_count")),
    minimum_fit_capable = as.integer(value("minimum_fit_capable_for_stop")),
    top_boundary_count = as.integer(value("top_boundary_count")),
    boundary_fraction_trigger = as.numeric(value("boundary_fraction_trigger")),
    minimum_distinct_top_signatures = as.integer(value("minimum_distinct_top_signatures")),
    local_expansion_maximum = as.integer(value("local_expansion_maximum")),
    rhs_tau0 = numvec("rhs_tau0_values"), rhs_zeta2 = chrvec("rhs_zeta2_values"),
    al_scale_multipliers = numvec("al_scale_multipliers"),
    screening_vb_max_iter = as.integer(value("screening_vb_max_iter")),
    screening_vb_tolerance = as.numeric(value("screening_vb_tolerance")),
    final_vb_max_iter = as.integer(value("final_vb_max_iter")),
    final_vb_tolerance = as.numeric(value("final_vb_tolerance")),
    median_relative_margin = as.numeric(value("median_relative_margin")),
    median_absolute_margin = as.numeric(value("median_absolute_margin")),
    tail_relative_margin = as.numeric(value("tail_relative_margin")),
    tail_absolute_margin = as.numeric(value("tail_absolute_margin")),
    horizon1_relative_margin = as.numeric(value("horizon1_relative_margin")),
    horizon1_absolute_margin = as.numeric(value("horizon1_absolute_margin")),
    near_tie_relative_margin = as.numeric(value("forecast_near_tie_relative_margin")),
    near_tie_absolute_margin = as.numeric(value("forecast_near_tie_absolute_margin")),
    final_models = chrvec("final_model_ids"),
    chains_per_cell = as.integer(value("chains_per_cell")),
    al_n_iter = as.integer(value("al_n_iter")), al_burn = as.integer(value("al_burn")),
    exal_n_iter = as.integer(value("exal_n_iter")), exal_burn = as.integer(value("exal_burn")),
    thin = as.integer(value("thin")), exal_method = value("exal_method"),
    al_sigma_support = value("al_sigma_support"),
    functional_rhat_review_threshold = as.numeric(value("functional_rhat_review_threshold")),
    maximum_extension_blocks = as.integer(value("maximum_extension_blocks")),
    maximum_promotable_state_budget = as.integer(value("maximum_promotable_state_budget")),
    maximum_ridge_state_budget = as.integer(value("maximum_ridge_state_budget")),
    minimum_favorable_contexts = as.integer(value("minimum_favorable_contexts")),
    minimum_mean_improvement = as.numeric(value("minimum_mean_improvement")),
    maximum_contract_crossings = as.integer(value("maximum_contract_crossings")),
    protected_selection_forbidden = bool("protected_selection_forbidden"),
    scalar_mixing_is_hard_gate = bool("scalar_mixing_is_hard_gate"),
    automatic_article_promotion = bool("automatic_article_promotion"),
    maximum_physical_workers = as.integer(value("maximum_physical_workers")),
    minimum_data_free_gib = as.numeric(value("minimum_data_free_gib")),
    minimum_available_memory_gib = as.numeric(value("minimum_available_memory_gib")),
    host_reserve_cores = as.integer(value("host_reserve_cores")),
    blas_threads = as.integer(value("blas_threads")), nice_level = as.integer(value("nice_level")),
    pinned_r_version = value("pinned_r_version"),
    sentinel_fixture_count = as.integer(value("fixture_count")),
    sentinel_methods = chrvec("methods"), sentinel_scientific_eligibility = bool("scientific_eligibility"),
    persistent_selection_sha256 = value("persistent_selection_sha256"),
    persistent_final_sha256 = value("persistent_final_sha256"),
    persistent_v4_sha256 = value("persistent_v4_sha256"),
    predictive_mixture_sha256 = value("predictive_mixture_sha256"),
    persistent_runtime_inventory_sha256 = value("persistent_runtime_inventory_sha256"),
    persistent_final_score_sha256 = value("persistent_final_score_sha256"),
    persistent_contrasts_sha256 = value("persistent_contrasts_sha256"),
    persistent_decision_sha256 = value("persistent_decision_sha256")
  )
  allocated <- out$control_count + out$local_count + out$layered_count +
    out$long_memory_count + out$supercritical_count + out$high_capacity_count + out$global_count
  valid <- identical(out$version, "joint_qdesn_all_scenario_operator_aligned_v1") &&
    out$scenario_count == 8L && length(out$tau) == 7L && length(out$weights) == 7L &&
    abs(sum(out$weights) - 0.9) < 1e-12 && allocated == out$candidate_count &&
    out$tranche_a_count + out$tranche_b_count == out$candidate_count &&
    out$internal_fit_rows + out$internal_calibration_rows == out$development_rows &&
    out$posterior_draws * out$paths_per_draw == out$posterior_particles &&
    identical(out$exal_method, "M0_v_collapsed_support_logit") &&
    identical(out$al_sigma_support, "(0,Inf)") && out$protected_selection_forbidden &&
    !out$scalar_mixing_is_hard_gate && !out$automatic_article_promotion &&
    !out$sentinel_scientific_eligibility && out$maximum_extension_blocks == 1L
  if (!valid) stop("All-scenario operator-aligned contract is malformed.", call. = FALSE)
  out
}

app_joint_aoa_read_execution_contract <- function(
    path = app_joint_aoa_execution_contract_path()) {
  table <- app_read_csv(path)
  app_check_required_columns(table, c("section", "name", "value", "type", "description"),
    "AOA execution contract")
  if (anyDuplicated(table$name)) stop("AOA execution contract fields are duplicated.", call. = FALSE)
  value <- function(name) app_joint_aoa_value(table, name)
  out <- list(
    table = table,
    version = value("execution_contract_version"),
    recursive_paths = as.integer(value("screening_recursive_paths")),
    report_uniforms = as.integer(value("screening_report_uniform_count")),
    transition_seed_offset = as.integer(value("transition_seed_offset")),
    oracle_paths_per_shard = as.integer(value("oracle_paths_per_shard")),
    oracle_shards = as.integer(value("oracle_shards")),
    oracle_seed_offset = as.integer(value("oracle_seed_offset")),
    oracle_split_tolerance = as.numeric(value("oracle_split_tolerance")),
    oracle_analytic_tolerance = as.numeric(value("oracle_analytic_tolerance")),
    particle_half_review = as.numeric(value("particle_half_relative_review_threshold")),
    primary_score = value("primary_score"),
    secondary_score = value("secondary_score")
  )
  valid <- identical(out$version,
      "joint_qdesn_all_scenario_operator_aligned_v1_execution") &&
    out$recursive_paths >= 4L && out$recursive_paths %% 2L == 0L &&
    out$report_uniforms >= 16L && out$oracle_paths_per_shard >= 1024L &&
    out$oracle_shards >= 2L && out$oracle_shards %% 2L == 0L &&
    out$oracle_split_tolerance > 0 && out$oracle_analytic_tolerance > 0 &&
    identical(out$primary_score, "origin_marginal_dgp_integrated_acrps") &&
    identical(out$secondary_score, "realized_acrps")
  if (!valid) stop("AOA execution contract is malformed.", call. = FALSE)
  out
}

app_joint_aoa_read_axes <- function(path = app_joint_aoa_axes_path()) {
  table <- app_read_csv(path)
  app_check_required_columns(table, c("profile", "axis", "values", "role"), "AOA axes")
  get <- function(axis, numeric = FALSE) {
    row <- table[table$profile == "v1" & table$axis == axis, , drop = FALSE]
    if (nrow(row) != 1L) stop(sprintf("AOA axis '%s' is not unique.", axis), call. = FALSE)
    value <- strsplit(as.character(row$values[[1L]]), ";", fixed = TRUE)[[1L]]
    if (numeric) as.numeric(value) else value
  }
  list(table = table, depth = as.integer(get("depth", TRUE)),
    promotable_state_budget = as.integer(get("promotable_state_budget", TRUE)),
    diagnostic_state_budget = as.integer(get("diagnostic_state_budget", TRUE)),
    width_shape = get("width_shape"), response_lags = as.integer(get("response_lags", TRUE)),
    exogenous_lags = as.integer(get("exogenous_lags", TRUE)),
    alpha_range = get("alpha_range", TRUE), rho_subcritical_range = get("rho_subcritical_range", TRUE),
    rho_supercritical = get("rho_supercritical", TRUE), schedule = get("schedule"),
    input_scale = get("input_scale", TRUE), pi_in = get("pi_in", TRUE),
    pi_w_fixed = get("pi_w_fixed", TRUE),
    recurrent_expected_degree = get("recurrent_expected_degree", TRUE),
    minimum_layer_width = as.integer(get("minimum_generated_layer_width", TRUE)))
}

app_joint_aoa_read_scenarios <- function(path = app_joint_aoa_scenarios_path()) {
  x <- app_read_csv(path)
  app_check_required_columns(x, c("enabled", "scenario_id", "campaign_order", "sentinel_role",
    "campaign_status", "selector_seed_base", "article_seed", "canonical_reservoir_seed"),
    "AOA scenario registry")
  x$enabled <- app_as_bool_vec(x$enabled)
  x <- x[x$enabled, , drop = FALSE]
  if (nrow(x) != 8L || anyDuplicated(x$scenario_id) || anyDuplicated(x$campaign_order)) {
    stop("AOA scenario registry is malformed.", call. = FALSE)
  }
  x[order(x$campaign_order), , drop = FALSE]
}

app_joint_aoa_read_baselines <- function(path = app_joint_aoa_baselines_path()) {
  x <- app_read_csv(path)
  required <- c("scenario_id", "arm_a_score_source", "arm_a_operator", "baseline_backbone_source",
    "baseline_posterior_policy", "arm_b_operator", "arm_c_operator", "normalization_action",
    "promotion_reference")
  app_check_required_columns(x, required, "AOA baseline registry")
  if (nrow(x) != 8L || anyDuplicated(x$scenario_id) || any(x$promotion_reference != "arm_b") ||
      any(x$arm_b_operator != "posterior_predictive_mixture") ||
      any(x$arm_c_operator != "posterior_predictive_mixture")) {
    stop("AOA baseline registry is malformed.", call. = FALSE)
  }
  x
}

app_joint_aoa_persistent_runtime <- function() {
  configured <- Sys.getenv("JOINT_PERSISTENT_OPERATOR_ALIGNED_ROOT", unset = "")
  if (nzchar(configured)) return(normalizePath(configured, mustWork = TRUE))
  candidate <- "/data/jaguir26/local/src/Article-Q-DESN---Version-2__wt__joint_persistent_tail_operator_aligned_selection_v1_20261129/application/cache/joint_qdesn_persistent_tail_operator_aligned_selection_v1_20261129"
  if (!dir.exists(candidate)) stop("Frozen persistent-tail runtime is unavailable.", call. = FALSE)
  normalizePath(candidate, mustWork = TRUE)
}

app_joint_aoa_persistent_regression <- function(contract = app_joint_aoa_read_contract()) {
  source_files <- c(
    selection = app_path("application/R/joint_qdesn_persistent_tail_operator_aligned_selection.R"),
    final = app_path("application/R/joint_qdesn_persistent_tail_operator_aligned_final.R"),
    v4 = app_path("application/R/joint_qdesn_persistent_tail_fitfirst_v4.R"),
    mixture = app_path("application/R/joint_qdesn_recursive_predictive_mixture.R"))
  expected_source <- c(selection = contract$persistent_selection_sha256,
    final = contract$persistent_final_sha256, v4 = contract$persistent_v4_sha256,
    mixture = contract$predictive_mixture_sha256)
  observed_source <- unname(tools::sha256sum(source_files))
  runtime <- app_joint_aoa_persistent_runtime()
  runtime_files <- c(inventory = file.path(runtime, "transfer_inventory.csv"),
    final_score = file.path(runtime, "final", "final_score_summary.csv"),
    contrasts = file.path(runtime, "final", "joint_independent_contrasts.csv"),
    decision = file.path(runtime, "final", "final_decision.csv"))
  expected_runtime <- c(inventory = contract$persistent_runtime_inventory_sha256,
    final_score = contract$persistent_final_score_sha256,
    contrasts = contract$persistent_contrasts_sha256, decision = contract$persistent_decision_sha256)
  if (any(!file.exists(runtime_files))) stop("Frozen persistent-tail regression files are incomplete.", call. = FALSE)
  observed_runtime <- unname(tools::sha256sum(runtime_files))
  out <- data.frame(kind = c(rep("tracked_source", length(source_files)), rep("frozen_runtime", length(runtime_files))),
    artifact = c(names(source_files), names(runtime_files)), path = c(source_files, runtime_files),
    expected_sha256 = c(expected_source, expected_runtime),
    observed_sha256 = c(observed_source, observed_runtime), stringsAsFactors = FALSE)
  out$verified <- out$expected_sha256 == out$observed_sha256
  if (any(!out$verified)) stop("Persistent-tail byte regression failed.", call. = FALSE)
  out
}

app_joint_aoa_generic_point <- function(H, role, axes, seed, scenario_id, anchors = NULL) {
  out <- app_joint_pht4_candidate_from_point(H, role, axes, seed, anchors)
  out$scenario_id <- scenario_id
  out$reservoir_seed <- as.integer(seed)
  out$structural_signature <- app_joint_sw_structural_signature(out)
  out$architecture_signature <- app_joint_pure_architecture_signature(out)
  out
}

app_joint_aoa_controls <- function(scenario_id, contract, scenarios, source_registry = NULL) {
  base_contract <- app_joint_sw_read_contract()
  base_axes <- app_joint_sw_read_axes()
  base_registry <- app_joint_sw_read_registry()
  old <- source_registry %||% app_joint_sw_candidate_registry(
    scenario_id, base_contract, base_axes, base_registry)
  anchors <- old[grepl("^anchor_", old$candidate_role), , drop = FALSE]
  promotable <- old[!grepl("^anchor_", old$candidate_role) &
    old$retained_state_budget <= contract$maximum_promotable_state_budget, , drop = FALSE]
  promotable <- promotable[order(promotable$candidate_role, promotable$structural_signature), , drop = FALSE]
  index <- unique(round(seq(1, nrow(promotable), length.out = contract$control_count - nrow(anchors))))
  extra <- promotable[index, , drop = FALSE]
  controls <- app_bind_rows_fill(list(anchors, extra))
  if (nrow(controls) != contract$control_count || anyDuplicated(controls$structural_signature)) {
    stop("AOA named control construction failed.", call. = FALSE)
  }
  controls$source_candidate_id <- controls$candidate_id
  controls$source_candidate_role <- controls$candidate_role
  controls$candidate_role <- "named_control"
  controls$diagnostic_only <- as.integer(controls$retained_state_budget) >
    contract$maximum_promotable_state_budget
  controls$prior_signature_exception <- TRUE
  controls$rho_requested_max <- vapply(controls$rho, function(x)
    max(app_joint_shared_parse_num_vec(x)), numeric(1L))
  controls$rho_regime <- ifelse(controls$rho_requested_max >= 1,
    "supercritical_opt_in", "standard_subcritical")
  controls$allow_supercritical_rho <- controls$rho_requested_max >= 1
  controls$rho_upper_bound <- 1.2
  controls$enforce_leaky_radius <- !controls$allow_supercritical_rho
  controls
}

app_joint_aoa_candidate_registry <- function(scenario_id,
    contract = app_joint_aoa_read_contract(), axes = app_joint_aoa_read_axes(),
    scenarios = app_joint_aoa_read_scenarios()) {
  scenario <- scenarios[scenarios$scenario_id == scenario_id, , drop = FALSE]
  if (nrow(scenario) != 1L) stop("Unknown AOA scenario.", call. = FALSE)
  seed <- as.integer(scenario$canonical_reservoir_seed[[1L]])
  old_registry <- app_joint_sw_candidate_registry(scenario_id)
  controls <- app_joint_aoa_controls(scenario_id, contract, scenarios, old_registry)
  anchors <- controls[seq_len(min(5L, nrow(controls))), , drop = FALSE]
  old_signatures <- old_registry$structural_signature
  role_offsets <- c(local_fit = 110000L, layered_fit = 210000L,
    long_memory = 310000L, supercritical = 410000L,
    high_capacity_diagnostic = 510000L, global_unseen = 610000L)
  scenario_offset <- as.integer(scenario$campaign_order[[1L]] + 1L) * 1000000L
  make_pool <- function(n, role) {
    H <- app_joint_sw_halton(n, 16L, skip = scenario_offset + role_offsets[[role]])
    app_bind_rows_fill(lapply(seq_len(n), function(i)
      app_joint_aoa_generic_point(H[i, ], role, axes, seed, scenario_id, anchors)))
  }
  take <- function(n, role, used) {
    pool <- make_pool(n + max(512L, ceiling(0.15 * n)), role)
    pool <- pool[!pool$structural_signature %in% c(old_signatures, used), , drop = FALSE]
    pool <- pool[!duplicated(pool$structural_signature), , drop = FALSE]
    if (nrow(pool) < n) stop(sprintf("AOA %s pool is too small.", role), call. = FALSE)
    pool <- pool[seq_len(n), , drop = FALSE]
    pool$prior_signature_exception <- FALSE
    pool
  }
  used <- controls$structural_signature
  local <- take(contract$local_count, "local_fit", used); used <- c(used, local$structural_signature)
  layered <- take(contract$layered_count, "layered_fit", used); used <- c(used, layered$structural_signature)
  long <- take(contract$long_memory_count, "long_memory", used); used <- c(used, long$structural_signature)
  super <- take(contract$supercritical_count, "supercritical", used); used <- c(used, super$structural_signature)
  high <- take(contract$high_capacity_count, "high_capacity_diagnostic", used); used <- c(used, high$structural_signature)
  global <- take(contract$global_count, "global_unseen", used)
  out <- app_bind_rows_fill(list(controls, local, layered, long, super, high, global))
  out$candidate_id <- sprintf("%s__aoa_v1_%04d", scenario_id, seq_len(nrow(out)))
  out$joint_dense_dimension <- 7L * as.integer(out$retained_state_budget)
  out$joint_backend_eligible <- !app_as_bool_vec(out$diagnostic_only) &
    out$retained_state_budget <= contract$maximum_promotable_state_budget
  out$execution_signature <- vapply(seq_len(nrow(out)), function(i) {
    app_joint_qvp_sha256_text(paste(out$structural_signature[[i]], out$reservoir_seed[[i]],
      out$rho_regime[[i]], sep = "|"))
  }, character(1L))
  out$tranche <- NA_character_
  for (role in unique(out$candidate_role)) {
    index <- which(out$candidate_role == role)
    index <- index[order(out$structural_signature[index], method = "radix")]
    out$tranche[index] <- rep(c("A", "B"), length.out = length(index))
  }
  out$tranche_index <- ave(seq_len(nrow(out)), out$tranche, FUN = seq_along)
  expected <- c(named_control = contract$control_count, local_fit = contract$local_count,
    layered_fit = contract$layered_count, long_memory = contract$long_memory_count,
    supercritical = contract$supercritical_count,
    high_capacity_diagnostic = contract$high_capacity_count, global_unseen = contract$global_count)
  counts <- table(out$candidate_role)
  role_balance <- tapply(out$tranche, out$candidate_role, function(x) abs(sum(x == "A") - sum(x == "B")))
  valid <- nrow(out) == contract$candidate_count && !anyDuplicated(out$structural_signature) &&
    !anyDuplicated(out$candidate_id) && identical(as.integer(counts[names(expected)]), as.integer(expected)) &&
    sum(out$tranche == "A") == contract$tranche_a_count &&
    sum(out$tranche == "B") == contract$tranche_b_count && all(role_balance == 0) &&
    all(out$retained_state_budget[!app_as_bool_vec(out$diagnostic_only)] <=
      contract$maximum_promotable_state_budget) &&
    all(out$retained_state_budget[app_as_bool_vec(out$diagnostic_only)] <=
      contract$maximum_ridge_state_budget)
  if (!valid) stop("AOA candidate registry allocation failed.", call. = FALSE)
  out[, c("candidate_id", setdiff(names(out), "candidate_id")), drop = FALSE]
}

app_joint_aoa_registry_audit <- function(registry, contract = app_joint_aoa_read_contract()) {
  by_role <- as.data.frame(table(registry$candidate_role, registry$tranche), stringsAsFactors = FALSE)
  names(by_role) <- c("candidate_role", "tranche", "candidate_count")
  data.frame(total_candidates = nrow(registry), unique_signatures = length(unique(registry$structural_signature)),
    tranche_a = sum(registry$tranche == "A"), tranche_b = sum(registry$tranche == "B"),
    registry_signature_sha256 = app_joint_qvp_sha256_text(paste(registry$structural_signature, collapse = "|")),
    registry_execution_sha256 = app_joint_qvp_sha256_text(paste(registry$execution_signature, collapse = "|")),
    balanced = nrow(registry) == contract$candidate_count &&
      sum(registry$tranche == "A") == contract$tranche_a_count &&
      sum(registry$tranche == "B") == contract$tranche_b_count &&
      all(tapply(registry$tranche, registry$candidate_role,
        function(x) abs(sum(x == "A") - sum(x == "B"))) == 0), stringsAsFactors = FALSE)
}

app_joint_aoa_tranche_b_decision <- function(scores, coverage,
    contract = app_joint_aoa_read_contract()) {
  app_check_required_columns(scores, c("candidate_id", "fit_capable", "improves_baseline",
    "structural_signature", "rank", "on_search_boundary", "fixture_rank_stable"),
    "AOA tranche-A scores")
  app_check_required_columns(coverage, c("required_stratum", "coverage_pass"),
    "AOA tranche-A coverage")
  top32 <- scores[order(scores$rank), , drop = FALSE]
  top32 <- head(top32[app_as_bool_vec(top32$fit_capable), , drop = FALSE], contract$top_boundary_count)
  top64 <- head(scores[order(scores$rank), , drop = FALSE], 64L)
  triggers <- c(
    too_few_fit_capable = sum(app_as_bool_vec(scores$fit_capable)) < contract$minimum_fit_capable,
    no_baseline_improvement = !any(app_as_bool_vec(scores$improves_baseline)),
    boundary_concentration = nrow(top32) < contract$top_boundary_count ||
      mean(app_as_bool_vec(top32$on_search_boundary)) >= contract$boundary_fraction_trigger,
    insufficient_signature_diversity = length(unique(top64$structural_signature)) <
      contract$minimum_distinct_top_signatures,
    unstable_across_contexts = any(!app_as_bool_vec(top64$fixture_rank_stable)),
    coverage_failure = any(!app_as_bool_vec(coverage$coverage_pass)))
  data.frame(trigger = names(triggers), fired = as.logical(triggers),
    decision = if (any(triggers)) "LAUNCH_TRANCHE_B" else "STOP_AFTER_TRANCHE_A",
    stringsAsFactors = FALSE)
}

app_joint_aoa_stage_spec <- function(stage) {
  switch(as.character(stage),
    sentinel = c(plan = "sentinel_worker_plan.csv", id = "sentinel_worker_id"),
    oracle = c(plan = "oracle_worker_plan.csv", id = "oracle_worker_id"),
    r1a_baseline = c(plan = "r1a_baseline_worker_plan.csv", id = "r1a_baseline_worker_id"),
    baseline = c(plan = "baseline_normalization_plan.csv", id = "baseline_worker_id"),
    r1a = c(plan = "r1a_worker_plan.csv", id = "r1a_worker_id"),
    r1b = c(plan = "r1b_worker_plan.csv", id = "r1b_worker_id"),
    r2 = c(plan = "r2_worker_plan.csv", id = "r2_worker_id"),
    r3 = c(plan = "r3_worker_plan.csv", id = "r3_worker_id"),
    h1 = c(plan = "h1_worker_plan.csv", id = "h1_worker_id"),
    h2 = c(plan = "h2_worker_plan.csv", id = "h2_worker_id"),
    m1 = c(plan = "m1_worker_plan.csv", id = "m1_worker_id"),
    t1 = c(plan = "t1_worker_plan.csv", id = "t1_worker_id"),
    s1 = c(plan = "s1_worker_plan.csv", id = "s1_worker_id"),
    final_vb = c(plan = "final/vb_plan.csv", id = "worker_id"),
    final_mcmc = c(plan = "final/mcmc_plan.csv", id = "worker_id"),
    final_score = c(plan = "final/score_plan.csv", id = "worker_id"),
    stop(sprintf("Unsupported AOA stage '%s'.", stage), call. = FALSE))
}

app_joint_aoa_worker_dir <- function(root, stage, worker_id) file.path(root,
  paste0(stage, "_workers"), sprintf("worker_%05d", as.integer(worker_id)))

app_joint_aoa_freeze_plan <- function(root, stage, plan) {
  spec <- app_joint_aoa_stage_spec(stage)
  id <- spec[["id"]]
  if (!id %in% names(plan) || anyDuplicated(plan[[id]]) || anyNA(plan[[id]])) {
    stop(sprintf("AOA %s plan IDs are malformed.", stage), call. = FALSE)
  }
  path <- app_write_csv(plan, file.path(root, spec[["plan"]]))
  hash <- app_sha256_file(path)
  writeLines(hash, file.path(root, paste0(stage, "_plan.sha256")))
  c(plan = path, hash = file.path(root, paste0(stage, "_plan.sha256")))
}

app_joint_aoa_verify_plan <- function(root, stage) {
  spec <- app_joint_aoa_stage_spec(stage)
  path <- file.path(root, spec[["plan"]])
  hash_path <- file.path(root, paste0(stage, "_plan.sha256"))
  if (!file.exists(path) || !file.exists(hash_path) ||
      !identical(readLines(hash_path, warn = FALSE)[[1L]], app_sha256_file(path))) {
    stop(sprintf("AOA %s plan hash failed.", stage), call. = FALSE)
  }
  invisible(TRUE)
}

app_joint_aoa_selector_fixture <- function(fixture, base_contract) {
  selector <- app_joint_pure_selector_fixture(fixture, base_contract)
  keep <- fixture$detailed_split$role %in% c("desn_washout", "fit")
  selector$mu <- fixture$mu[keep]
  selector$sigma <- fixture$sigma[keep]
  if (length(selector$mu) != nrow(selector$detailed_split) ||
      length(selector$sigma) != nrow(selector$detailed_split) ||
      any(!is.finite(selector$mu)) || any(!is.finite(selector$sigma)) ||
      any(selector$sigma <= 0)) {
    stop("AOA selector DGP score fields are not aligned to retained rows.", call. = FALSE)
  }
  selector
}

app_joint_aoa_materialize_selector_fixtures <- function(root, scenario_id, count,
    seed_offset, base_contract, scenarios) {
  derived <- app_joint_sw_derived_dgp_registry(base_contract, app_joint_sw_read_registry())
  source <- derived[derived$scenario_id == scenario_id, , drop = FALSE]
  scenario <- scenarios[scenarios$scenario_id == scenario_id, , drop = FALSE]
  if (nrow(source) != 1L || nrow(scenario) != 1L) stop("AOA fixture source is absent.", call. = FALSE)
  app_ensure_dir(file.path(root, "fixtures", scenario_id))
  app_bind_rows_fill(lapply(seq_len(count), function(replicate_id) {
    row <- source
    row$seed <- as.integer(scenario$selector_seed_base[[1L]]) + seed_offset + replicate_id - 1L
    row$seed_role <- sprintf("aoa_%s_rep%02d", scenario_id, replicate_id)
    fixture <- app_joint_qdesn_fixture_from_registry_row(row)
    fixture$registry_row <- row
    selector <- app_joint_aoa_selector_fixture(fixture, base_contract)
    path <- file.path(root, "fixtures", scenario_id, sprintf("selector_rep%02d.rds", replicate_id))
    saveRDS(selector, path, version = 3L, compress = "xz")
    data.frame(scenario_id = scenario_id, replicate_id = replicate_id,
      dgp_seed = row$seed[[1L]], seed_role = row$seed_role[[1L]],
      fixture_path = normalizePath(path, mustWork = TRUE), size_bytes = file.info(path)$size,
      sha256 = app_sha256_file(path), protected_rows_persisted = selector$protected_rows_persisted,
      stringsAsFactors = FALSE)
  }))
}

app_joint_aoa_sentinel_plan <- function(registry, fixtures, contract) {
  low <- registry[registry$candidate_role == "local_fit" &
    registry$retained_state_budget <= 24L, , drop = FALSE][1L, , drop = FALSE]
  high <- registry[registry$candidate_role == "high_capacity_diagnostic" &
    registry$retained_state_budget >= 1500L, , drop = FALSE][1L, , drop = FALSE]
  control <- registry[registry$candidate_role == "named_control", , drop = FALSE][1L, , drop = FALSE]
  if (any(vapply(list(low, high, control), nrow, integer(1L)) != 1L)) {
    stop("AOA sentinel candidates are unavailable.", call. = FALSE)
  }
  rows <- list()
  for (ii in seq_len(nrow(fixtures))) {
    for (method in contract$sentinel_methods) {
      candidate <- if (method == "ridge_low") low else if (method == "ridge_high") high else control
      candidate$sentinel_method <- method
      candidate$replicate_id <- fixtures$replicate_id[[ii]]
      candidate$dgp_seed <- fixtures$dgp_seed[[ii]]
      candidate$fixture_path <- fixtures$fixture_path[[ii]]
      candidate$origin_indices <- paste(contract$broad_origins, collapse = ";")
      candidate$rhs_tau0 <- if (is.finite(candidate$source_rhs_tau0[[1L]])) {
        candidate$source_rhs_tau0[[1L]]
      } else 1
      candidate$normal_rhs_tau0 <- candidate$rhs_tau0
      candidate$rhs_zeta2_profile <- "learned"
      candidate$rhs_zeta2_fixed <- NA_real_
      candidate$prior_mode <- "fixed_tau0"
      tau_value <- c(median_al = 0.5, lower_al = 0.05, upper_al = 0.95)[method]
      candidate$tau <- if (length(tau_value) && !is.na(tau_value)) {
        as.numeric(tau_value)
      } else NA_real_
      rows[[length(rows) + 1L]] <- candidate
    }
  }
  out <- app_bind_rows_fill(rows)
  out$sentinel_worker_id <- seq_len(nrow(out))
  out$scientific_eligibility <- FALSE
  out
}

app_joint_aoa_prepare <- function(root = app_joint_aoa_default_root()) {
  if (dir.exists(root) && file.exists(file.path(root, "preparation_manifest.csv"))) {
    check <- app_joint_shared_verify_manifest(root, file.path(root, "preparation_manifest.csv"))
    if (nrow(check) && all(check$verified)) return(invisible(list(root = root, reused = TRUE)))
    stop("Existing AOA runtime failed preparation verification.", call. = FALSE)
  }
  app_ensure_dir(root)
  contract <- app_joint_aoa_read_contract(); axes <- app_joint_aoa_read_axes()
  scenarios <- app_joint_aoa_read_scenarios(); baselines <- app_joint_aoa_read_baselines()
  base_contract <- app_joint_sw_read_contract()
  regression <- app_joint_aoa_persistent_regression(contract)
  registry_path <- file.path(root, "normal_bridge_sentinel_candidate_registry.csv")
  registry <- if (file.exists(registry_path)) app_read_csv(registry_path) else {
    generated <- app_joint_aoa_candidate_registry(contract$sentinel_scenario, contract, axes, scenarios)
    app_write_csv(generated, registry_path)
    generated
  }
  audit <- app_joint_aoa_registry_audit(registry, contract)
  fixtures <- app_joint_aoa_materialize_selector_fixtures(root, contract$sentinel_scenario,
    contract$sentinel_fixture_count, 81000L, base_contract, scenarios)
  plan <- app_joint_aoa_sentinel_plan(registry, fixtures, contract)
  files <- c(
    frozen_contract = app_write_csv(contract$table, file.path(root, "frozen_contract.csv")),
    frozen_axes = app_write_csv(axes$table, file.path(root, "frozen_axes.csv")),
    frozen_scenarios = app_write_csv(scenarios, file.path(root, "frozen_scenarios.csv")),
    frozen_baselines = app_write_csv(baselines, file.path(root, "frozen_baselines.csv")),
    stronger_window_base = app_write_csv(base_contract$table,
      file.path(root, "stronger_window_base_contract.csv")),
    persistent_regression = app_write_csv(regression,
      file.path(root, "persistent_tail_byte_regression.csv")),
    sentinel_registry = registry_path,
    sentinel_registry_audit = app_write_csv(audit,
      file.path(root, "normal_bridge_sentinel_registry_audit.csv")),
    sentinel_fixtures = app_write_csv(fixtures, file.path(root, "sentinel_fixture_manifest.csv")),
    app_joint_aoa_freeze_plan(root, "sentinel", plan),
    source_git_state = app_write_csv(app_joint_shared_git_state(), file.path(root, "source_git_state.csv")))
  expected <- data.frame(sentinel_scenario = contract$sentinel_scenario,
    fixtures = nrow(fixtures), methods_per_fixture = length(contract$sentinel_methods),
    workers = nrow(plan), scientific_eligibility = FALSE, protected_rows_used = 0L,
    stringsAsFactors = FALSE)
  readiness <- data.frame(status = "AOA_INFRASTRUCTURE_PREPARED_SENTINEL_NOT_LAUNCHED",
    persistent_regression_pass = all(regression$verified), registry_balanced = audit$balanced,
    sentinel_workers = nrow(plan), regime_shift_frozen = FALSE,
    scientific_stage_launched = FALSE, article_updated = FALSE, stringsAsFactors = FALSE)
  files <- c(files, expected = app_write_csv(expected, file.path(root, "expected_work.csv")),
    readiness = app_write_csv(readiness, file.path(root, "launch_readiness.csv")))
  app_joint_shared_write_manifest(root, files, filename = "preparation_manifest.csv")
  verified <- app_joint_shared_verify_manifest(root, file.path(root, "preparation_manifest.csv"))
  if (!nrow(verified) || any(!verified$verified) || any(fixtures$protected_rows_persisted != 0L) ||
      nrow(plan) != contract$sentinel_fixture_count * length(contract$sentinel_methods)) {
    stop("AOA preparation failed closed.", call. = FALSE)
  }
  app_write_csv(verified, file.path(root, "preparation_manifest_verification.csv"))
  invisible(list(root = root, expected = expected, readiness = readiness))
}

app_joint_aoa_operator_smoke <- function(fixture, contract) {
  rows <- tail(seq_len(nrow(fixture$true_q)), contract$max_horizon)
  q <- fixture$true_q[rows, , drop = FALSE]
  if (ncol(q) != length(contract$tau)) {
    stop("AOA operator sentinel truth grid differs from the frozen quantile grid.", call. = FALSE)
  }
  q <- app_joint_qmix_contract_rows(q, contract$tau)
  u <- (seq_len(nrow(q)) - 0.5) / nrow(q)
  y <- app_joint_qmix_inverse_rows(q, contract$tau, u, contract$tail_rule,
    stats::sd(fixture$y), contract$tail_slope_cap_multiplier)
  cdf <- app_joint_qmix_cdf_rows(q, contract$tau, y, contract$tail_rule,
    stats::sd(fixture$y), contract$tail_slope_cap_multiplier)
  action <- app_joint_qmix_stratified_quantiles(q, contract$tau,
    tail_rule = contract$tail_rule, response_scale = stats::sd(fixture$y),
    cap_multiplier = contract$tail_slope_cap_multiplier)
  list(summary = data.frame(status = "completed", method = "predictive_mixture_operator",
    protected_rows_loaded = 0L, operator_values_finite = all(is.finite(c(y, cdf, action))),
    operator_cdf_in_unit_interval = all(cdf >= 0 & cdf <= 1),
    contract_crossing_pairs = sum(rowSums(q[, -1L, drop = FALSE] < q[, -ncol(q), drop = FALSE])),
    stringsAsFactors = FALSE), detail = data.frame(row = rows, u = u, y = y, cdf = cdf,
      stringsAsFactors = FALSE))
}

app_joint_aoa_sentinel_functional_pass <- function(summary, method) {
  if (method %in% c("ridge_low", "ridge_high", "normal_rhs")) {
    return(isTRUE(app_as_bool_vec(summary$location_functionals_finite)[[1L]]) &&
      is.finite(summary$calibration_acrps_mean[[1L]]) &&
      is.finite(summary$training_location_mae[[1L]]))
  }
  if (method %in% c("median_al", "lower_al", "upper_al")) {
    return(isTRUE(app_as_bool_vec(summary$quantile_functionals_finite)[[1L]]) &&
      is.finite(summary$dgp_expected_quantile_score[[1L]]) &&
      is.finite(summary$training_quantile_mae[[1L]]))
  }
  if (identical(method, "predictive_mixture_operator")) {
    return(isTRUE(app_as_bool_vec(summary$operator_values_finite)[[1L]]) &&
      isTRUE(app_as_bool_vec(summary$operator_cdf_in_unit_interval)[[1L]]) &&
      summary$contract_crossing_pairs[[1L]] == 0L)
  }
  FALSE
}

app_joint_aoa_run_sentinel <- function(root, worker_id) {
  root <- normalizePath(root, mustWork = TRUE); app_joint_aoa_verify_plan(root, "sentinel")
  plan <- app_read_csv(file.path(root, "sentinel_worker_plan.csv"))
  row <- plan[plan$sentinel_worker_id == as.integer(worker_id), , drop = FALSE]
  if (nrow(row) != 1L) stop("AOA sentinel worker ID is not unique.", call. = FALSE)
  out <- app_joint_aoa_worker_dir(root, "sentinel", worker_id)
  if (file.exists(file.path(out, "DONE")) && file.exists(file.path(out, "artifact_manifest.csv"))) {
    check <- app_joint_shared_verify_manifest(out, file.path(out, "artifact_manifest.csv"))
    if (nrow(check) && all(check$verified)) return(invisible(out))
  }
  tmp <- paste0(out, ".tmp_", Sys.getpid()); unlink(tmp, recursive = TRUE, force = TRUE)
  app_ensure_dir(tmp)
  contract <- app_joint_aoa_read_contract(file.path(root, "frozen_contract.csv"))
  base <- app_joint_sw_read_contract(file.path(root, "stronger_window_base_contract.csv"))
  fixture <- readRDS(row$fixture_path[[1L]])
  origins <- as.integer(strsplit(as.character(row$origin_indices[[1L]]), ";", fixed = TRUE)[[1L]])
  method <- as.character(row$sentinel_method[[1L]])
  started <- Sys.time()
  captured <- tryCatch(app_joint_sw_capture_warnings(function() {
    if (method %in% c("ridge_low", "ridge_high")) {
      result <- app_joint_sw_score_ridge(fixture, row, base, origins)
      result$summary <- cbind(result$summary, app_joint_pht4_location_metrics(result)); result
    } else if (method == "normal_rhs") {
      result <- app_joint_pht3_score_rhs(fixture, row, base, origins)
      result$summary <- cbind(result$summary, app_joint_pht4_location_metrics(result)); result
    } else if (method %in% c("median_al", "lower_al", "upper_al")) {
      app_joint_pht4_score_quantile(fixture, row, base, origins,
        c(median_al = 0.5, lower_al = 0.05, upper_al = 0.95)[[method]])
    } else if (method == "predictive_mixture_operator") {
      app_joint_aoa_operator_smoke(fixture, contract)
    } else stop("Unknown AOA sentinel method.", call. = FALSE)
  }), error = identity)
  if (inherits(captured, "error")) {
    app_ensure_dir(out)
    app_write_csv(cbind(row, data.frame(status = "failed", error_message = conditionMessage(captured),
      runtime_seconds = as.numeric(difftime(Sys.time(), started, units = "secs")),
      stringsAsFactors = FALSE)), file.path(out, "failure.csv"))
    writeLines("failed", file.path(out, "FAILED")); unlink(tmp, recursive = TRUE, force = TRUE)
    stop(conditionMessage(captured), call. = FALSE)
  }
  result <- captured$value
  result$summary$scenario_id <- contract$sentinel_scenario
  result$summary$replicate_id <- row$replicate_id[[1L]]
  result$summary$sentinel_method <- method
  result$summary$scientific_eligibility <- FALSE
  result$summary$warning_count <- length(captured$warnings)
  result$summary$warning_messages <- paste(captured$warnings, collapse = " | ")
  result$summary$runtime_seconds_total <- as.numeric(difftime(Sys.time(), started, units = "secs"))
  functional_ok <- app_joint_aoa_sentinel_functional_pass(result$summary, method)
  protected <- as.integer(result$summary$protected_rows_loaded[[1L]] %||% 0L)
  recursive_ok <- if ("recursive_state_finite" %in% names(result$summary)) {
    isTRUE(app_as_bool_vec(result$summary$recursive_state_finite)[[1L]])
  } else TRUE
  result$summary$hard_functional_pass <- functional_ok && protected == 0L && recursive_ok
  files <- c(summary = app_write_csv(result$summary, file.path(tmp, "summary.csv")),
    detail = app_write_csv(result$detail, file.path(tmp, "detail.csv")))
  if (!is.null(result$trace) && nrow(result$trace)) {
    files <- c(files, trace = app_write_csv(result$trace, file.path(tmp, "vb_trace.csv")))
  }
  app_joint_shared_write_manifest(tmp, files)
  check <- app_joint_shared_verify_manifest(tmp, file.path(tmp, "artifact_manifest.csv"))
  if (!nrow(check) || any(!check$verified)) stop("AOA sentinel worker manifest failed.", call. = FALSE)
  writeLines("completed", file.path(tmp, "DONE")); if (dir.exists(out)) unlink(out, recursive = TRUE)
  app_ensure_dir(dirname(out)); if (!file.rename(tmp, out)) stop("Could not publish AOA sentinel worker.", call. = FALSE)
  invisible(out)
}

app_joint_aoa_health <- function(root, stage = "sentinel") {
  spec <- app_joint_aoa_stage_spec(stage); path <- file.path(root, spec[["plan"]])
  if (!file.exists(path)) return(data.frame(stage = stage, expected = 0L, completed = 0L,
    failed = 0L, remaining = 0L, status = "not_prepared", stringsAsFactors = FALSE))
  app_joint_aoa_verify_plan(root, stage); plan <- app_read_csv(path)
  dirs <- vapply(plan[[spec[["id"]]]], function(id) app_joint_aoa_worker_dir(root, stage, id), character(1L))
  completed <- file.exists(file.path(dirs, "DONE")) & file.exists(file.path(dirs, "artifact_manifest.csv"))
  failed <- file.exists(file.path(dirs, "FAILED")) | file.exists(file.path(dirs, "failure.csv"))
  data.frame(stage = stage, expected = nrow(plan), completed = sum(completed), failed = sum(failed),
    remaining = sum(!completed & !failed), status = if (any(failed)) "failed" else if (all(completed))
      "complete" else if (any(completed)) "running" else "ready", stringsAsFactors = FALSE)
}

app_joint_aoa_collect <- function(root, stage = "sentinel") {
  health <- app_joint_aoa_health(root, stage)
  if (health$failed[[1L]] || health$completed[[1L]] != health$expected[[1L]]) {
    stop(sprintf("AOA %s is not complete and failure-free.", stage), call. = FALSE)
  }
  plan <- app_read_csv(file.path(root, app_joint_aoa_stage_spec(stage)[["plan"]]))
  id <- app_joint_aoa_stage_spec(stage)[["id"]]
  app_bind_rows_fill(lapply(plan[[id]], function(worker_id) {
    directory <- app_joint_aoa_worker_dir(root, stage, worker_id)
    verified <- app_joint_shared_verify_manifest(directory, file.path(directory, "artifact_manifest.csv"))
    if (!nrow(verified) || any(!verified$verified)) stop("AOA worker artifact mismatch.", call. = FALSE)
    app_read_csv(file.path(directory, "summary.csv"))
  }))
}

app_joint_aoa_finalize_sentinel <- function(root = app_joint_aoa_default_root()) {
  scores <- app_joint_aoa_collect(root, "sentinel")
  contract <- app_joint_aoa_read_contract(file.path(root, "frozen_contract.csv"))
  methods <- table(scores$sentinel_method)
  pass <- nrow(scores) == contract$sentinel_fixture_count * length(contract$sentinel_methods) &&
    setequal(names(methods), contract$sentinel_methods) && all(methods == contract$sentinel_fixture_count) &&
    all(app_as_bool_vec(scores$hard_functional_pass)) &&
    all(as.integer(scores$protected_rows_loaded) == 0L) &&
    !any(app_as_bool_vec(scores$scientific_eligibility))
  decision <- data.frame(status = if (pass) {
    "AOA_SENTINEL_COMPLETE_REGIME_SHIFT_FREEZE_AUTHORIZED"
  } else "AOA_SENTINEL_FAILED_BLOCK_SCIENCE", pass = pass, expected = nrow(scores),
    failed = 0L, scientific_result_created = FALSE, regime_shift_launched = FALSE,
    article_updated = FALSE, stringsAsFactors = FALSE)
  files <- c(scores = app_write_csv(scores, file.path(root, "sentinel_scores.csv")),
    health = app_write_csv(app_joint_aoa_health(root, "sentinel"), file.path(root, "sentinel_health.csv")),
    decision = app_write_csv(decision, file.path(root, "sentinel_decision.csv")),
    finalizer_git_state = app_write_csv(app_joint_shared_git_state(),
      file.path(root, "sentinel_finalizer_git_state.csv")))
  app_joint_shared_write_manifest(root, files, filename = "sentinel_manifest.csv")
  check <- app_joint_shared_verify_manifest(root, file.path(root, "sentinel_manifest.csv"))
  if (!pass || any(!check$verified)) stop("AOA infrastructure sentinel failed.", call. = FALSE)
  decision
}

app_joint_aoa_freeze_scenario <- function(root = app_joint_aoa_default_root(),
    scenario_id = app_joint_aoa_read_contract()$first_scenario) {
  decision_path <- file.path(root, "sentinel_decision.csv")
  if (!file.exists(decision_path) || !any(grepl("FREEZE_AUTHORIZED",
      app_read_csv(decision_path)$status, fixed = TRUE))) {
    stop("Scenario freeze requires a passing infrastructure sentinel.", call. = FALSE)
  }
  contract <- app_joint_aoa_read_contract(file.path(root, "frozen_contract.csv"))
  if (!identical(scenario_id, contract$first_scenario)) {
    stop("Only the frozen first scientific scenario may follow this sentinel.", call. = FALSE)
  }
  axes <- app_joint_aoa_read_axes(file.path(root, "frozen_axes.csv"))
  scenarios <- app_joint_aoa_read_scenarios(file.path(root, "frozen_scenarios.csv"))
  baselines <- app_joint_aoa_read_baselines(file.path(root, "frozen_baselines.csv"))
  scenario_root <- file.path(root, "scenarios", scenario_id); app_ensure_dir(scenario_root)
  registry_path <- file.path(scenario_root, "candidate_registry.csv")
  registry <- if (file.exists(registry_path)) app_read_csv(registry_path) else {
    generated <- app_joint_aoa_candidate_registry(scenario_id, contract, axes, scenarios)
    app_write_csv(generated, registry_path)
    generated
  }
  audit <- app_joint_aoa_registry_audit(registry, contract)
  base <- app_joint_sw_read_contract(file.path(root, "stronger_window_base_contract.csv"))
  fixtures <- app_joint_aoa_materialize_selector_fixtures(scenario_root, scenario_id, 3L,
    50000L, base, scenarios)
  tranche_a <- registry[registry$tranche == "A", , drop = FALSE]
  plan <- merge(tranche_a, fixtures[, c("replicate_id", "dgp_seed", "fixture_path")], by = NULL)
  plan <- plan[order(plan$replicate_id, plan$candidate_id), , drop = FALSE]
  plan$r1a_worker_id <- seq_len(nrow(plan)); plan$origin_indices <- paste(contract$broad_origins, collapse = ";")
  baseline <- baselines[baselines$scenario_id == scenario_id, , drop = FALSE]
  baseline_plan <- expand.grid(inference_method = c("VB", "MCMC"), model_id = contract$final_models,
    stringsAsFactors = FALSE)
  baseline_plan$scenario_id <- scenario_id; baseline_plan$arm <- "B"
  baseline_plan$operator <- baseline$arm_b_operator[[1L]]
  baseline_plan$normalization_action <- baseline$normalization_action[[1L]]
  baseline_plan$baseline_worker_id <- seq_len(nrow(baseline_plan))
  baseline_plan$status <- "FROZEN_NOT_LAUNCHED"
  files <- c(registry = registry_path,
    audit = app_write_csv(audit, file.path(scenario_root, "candidate_registry_audit.csv")),
    fixtures = app_write_csv(fixtures, file.path(scenario_root, "fixture_manifest.csv")),
    baseline = app_write_csv(baseline, file.path(scenario_root, "baseline_contract.csv")),
    app_joint_aoa_freeze_plan(scenario_root, "baseline", baseline_plan),
    app_joint_aoa_freeze_plan(scenario_root, "r1a", plan))
  readiness <- data.frame(status = "REGIME_SHIFT_FROZEN_BASELINE_AND_R1A_NOT_LAUNCHED",
    scenario_id = scenario_id, candidates = nrow(registry), tranche_a_candidates = nrow(tranche_a),
    r1a_workers = nrow(plan), baseline_workers = nrow(baseline_plan),
    protected_rows_used = 0L, broad_screen_authorized = FALSE,
    baseline_normalization_complete = FALSE, article_updated = FALSE, stringsAsFactors = FALSE)
  files <- c(files, readiness = app_write_csv(readiness, file.path(scenario_root, "launch_readiness.csv")))
  app_joint_shared_write_manifest(scenario_root, files, filename = "scenario_freeze_manifest.csv")
  check <- app_joint_shared_verify_manifest(scenario_root,
    file.path(scenario_root, "scenario_freeze_manifest.csv"))
  if (any(!check$verified) || nrow(plan) != contract$tranche_a_count * 3L ||
      any(fixtures$protected_rows_persisted != 0L)) stop("AOA scenario freeze failed.", call. = FALSE)
  app_write_csv(check, file.path(scenario_root, "scenario_freeze_manifest_verification.csv"))
  readiness
}

app_joint_aoa_scenario_root <- function(root, scenario_id = NULL) {
  root <- normalizePath(root, mustWork = TRUE)
  if (file.exists(file.path(root, "candidate_registry.csv"))) return(root)
  contract <- app_joint_aoa_read_contract(file.path(root, "frozen_contract.csv"))
  scenario_id <- scenario_id %||% contract$first_scenario
  path <- file.path(root, "scenarios", scenario_id)
  if (!dir.exists(path)) stop("AOA scenario runtime is absent.", call. = FALSE)
  normalizePath(path, mustWork = TRUE)
}

app_joint_aoa_campaign_root <- function(root) {
  root <- normalizePath(root, mustWork = TRUE)
  if (file.exists(file.path(root, "frozen_contract.csv"))) return(root)
  candidate <- normalizePath(file.path(root, "..", ".."), mustWork = TRUE)
  if (!file.exists(file.path(candidate, "frozen_contract.csv"))) {
    stop("AOA campaign runtime cannot be resolved.", call. = FALSE)
  }
  candidate
}

app_joint_aoa_forecast_map <- function(fixture, base_contract, origin_indices) {
  fit_local <- which(fixture$detailed_split$role == "fit")
  calibration_local <- fit_local[seq.int(base_contract$inner_training_rows + 1L,
    base_contract$fit_rows)]
  blocks <- split(calibration_local,
    ceiling(seq_along(calibration_local) / base_contract$calibration_max_lead))
  if (any(!origin_indices %in% seq_along(blocks)) ||
      any(lengths(blocks) != base_contract$calibration_max_lead)) {
    stop("AOA oracle origins are incompatible with the selector fixture.", call. = FALSE)
  }
  selected <- blocks[origin_indices]
  app_bind_rows_fill(lapply(seq_along(selected), function(i) {
    local <- selected[[i]]
    data.frame(origin_index = as.integer(origin_indices[[i]]),
      horizon = seq_along(local),
      full_time_index = as.integer(fixture$detailed_split$full_time_index[local]),
      stringsAsFactors = FALSE)
  }))
}

app_joint_aoa_worker_reusable <- function(out, expected_head, expected_plan) {
  required <- file.path(out, c("DONE", "artifact_manifest.csv", "summary.csv"))
  if (!all(file.exists(required))) return(FALSE)
  verified <- tryCatch(app_joint_shared_verify_manifest(out,
    file.path(out, "artifact_manifest.csv")), error = function(e) NULL)
  if (is.null(verified) || !nrow(verified) || any(!verified$verified)) return(FALSE)
  summary <- tryCatch(app_read_csv(file.path(out, "summary.csv")),
    error = function(e) NULL)
  !is.null(summary) && nrow(summary) == 1L &&
    "source_git_head" %in% names(summary) &&
    "worker_plan_sha256" %in% names(summary) &&
    identical(as.character(summary$source_git_head[[1L]]), as.character(expected_head)) &&
    identical(as.character(summary$worker_plan_sha256[[1L]]), as.character(expected_plan))
}

app_joint_aoa_run_oracle <- function(root, worker_id) {
  scenario_root <- app_joint_aoa_scenario_root(root)
  app_joint_aoa_verify_plan(scenario_root, "oracle")
  plan <- app_read_csv(file.path(scenario_root, "oracle_worker_plan.csv"))
  row <- plan[plan$oracle_worker_id == as.integer(worker_id), , drop = FALSE]
  if (nrow(row) != 1L) stop("AOA oracle worker ID is not unique.", call. = FALSE)
  out <- app_joint_aoa_worker_dir(scenario_root, "oracle", worker_id)
  expected_head <- app_joint_shared_git_state()$head[[1L]]
  expected_plan <- readLines(file.path(scenario_root, "oracle_plan.sha256"),
    warn = FALSE)[[1L]]
  if (app_joint_aoa_worker_reusable(out, expected_head, expected_plan)) {
    return(invisible(out))
  }
  tmp <- paste0(out, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE); app_ensure_dir(tmp)
  shard_dir <- file.path(tmp, "shards"); app_ensure_dir(shard_dir)
  campaign_root <- app_joint_aoa_campaign_root(scenario_root)
  scientific <- app_joint_aoa_read_contract(file.path(campaign_root, "frozen_contract.csv"))
  execution <- app_joint_aoa_read_execution_contract(file.path(scenario_root,
    "frozen_execution_contract.csv"))
  base <- app_joint_sw_read_contract(file.path(campaign_root,
    "stronger_window_base_contract.csv"))
  selector <- readRDS(row$fixture_path[[1L]])
  full <- app_joint_qdesn_fixture_from_registry_row(selector$registry_row)
  full$registry_row <- selector$registry_row
  index <- as.integer(selector$detailed_split$full_time_index)
  if (!isTRUE(all.equal(as.numeric(selector$y), as.numeric(full$y[index]), tolerance = 0)) ||
      !isTRUE(all.equal(as.matrix(selector$true_q),
        as.matrix(full$true_q[index, , drop = FALSE]), tolerance = 0))) {
    stop("AOA oracle reconstruction does not reproduce its selector fixture.", call. = FALSE)
  }
  origins <- as.integer(strsplit(as.character(row$origin_indices[[1L]]), ";",
    fixed = TRUE)[[1L]])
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
  if (!identical(oracle$diagnostics$status[[1L]], "pass")) {
    stop("AOA origin-marginal DGP oracle failed its stability gate.", call. = FALSE)
  }
  oracle_path <- file.path(tmp, "origin_marginal_oracle.rds")
  saveRDS(oracle, oracle_path, version = 3L, compress = "gzip")
  summary <- cbind(row, oracle$diagnostics, data.frame(
    protected_rows_loaded = 0L,
    source_git_head = expected_head,
    worker_plan_sha256 = expected_plan,
    fixture_sha256 = app_sha256_file(row$fixture_path[[1L]]),
    oracle_sha256 = app_sha256_file(oracle_path),
    stringsAsFactors = FALSE))
  files <- c(summary = app_write_csv(summary, file.path(tmp, "summary.csv")),
    oracle = oracle_path, shards = shard_paths)
  app_joint_shared_write_manifest(tmp, files)
  verified <- app_joint_shared_verify_manifest(tmp, file.path(tmp, "artifact_manifest.csv"))
  if (!nrow(verified) || any(!verified$verified)) stop("AOA oracle manifest failed.", call. = FALSE)
  writeLines("completed", file.path(tmp, "DONE"))
  if (dir.exists(out)) unlink(out, recursive = TRUE, force = TRUE)
  app_ensure_dir(dirname(out))
  if (!file.rename(tmp, out)) stop("Could not publish AOA oracle worker.", call. = FALSE)
  invisible(out)
}

app_joint_aoa_finalize_oracles <- function(root = app_joint_aoa_default_root()) {
  scenario_root <- app_joint_aoa_scenario_root(root)
  scores <- app_joint_aoa_collect(scenario_root, "oracle")
  plan <- app_read_csv(file.path(scenario_root, "oracle_worker_plan.csv"))
  expected_head <- app_joint_shared_git_state()$head[[1L]]
  expected_plan <- readLines(file.path(scenario_root, "oracle_plan.sha256"), warn = FALSE)[[1L]]
  pass <- nrow(scores) == 3L && all(scores$status == "pass") &&
    all(as.integer(scores$protected_rows_loaded) == 0L) &&
    all(scores$source_git_head == expected_head) &&
    all(scores$worker_plan_sha256 == expected_plan) &&
    all(as.numeric(scores$split_half_relative_difference) <=
      as.numeric(scores$split_half_tolerance)) &&
    all(as.numeric(scores$horizon1_relative_difference) <=
      as.numeric(scores$horizon1_tolerance))
  registry <- app_bind_rows_fill(lapply(seq_len(nrow(plan)), function(i) {
    directory <- app_joint_aoa_worker_dir(scenario_root, "oracle",
      plan$oracle_worker_id[[i]])
    path <- file.path(directory, "origin_marginal_oracle.rds")
    data.frame(replicate_id = plan$replicate_id[[i]], dgp_seed = plan$dgp_seed[[i]],
      oracle_path = normalizePath(path, mustWork = TRUE),
      oracle_sha256 = app_sha256_file(path), stringsAsFactors = FALSE)
  }))
  decision <- data.frame(status = if (pass) "ORACLE_BANK_COMPLETE" else
      "ORACLE_BANK_FAILED", oracle_authorized = pass, oracle_workers = nrow(scores),
    protected_rows_used = sum(as.integer(scores$protected_rows_loaded)),
    stringsAsFactors = FALSE)
  files <- c(scores = app_write_csv(scores, file.path(scenario_root, "oracle_scores.csv")),
    registry = app_write_csv(registry, file.path(scenario_root, "oracle_registry.csv")),
    decision = app_write_csv(decision, file.path(scenario_root, "oracle_decision.csv")),
    health = app_write_csv(app_joint_aoa_health(scenario_root, "oracle"),
      file.path(scenario_root, "oracle_health.csv")))
  manifest <- app_joint_shared_write_manifest(scenario_root, files,
    filename = "oracle_final_manifest.csv")
  verified <- app_joint_shared_verify_manifest(scenario_root, manifest)
  if (!pass || any(!verified$verified)) stop("AOA oracle bank failed.", call. = FALSE)
  decision
}

app_joint_aoa_historical_provenance <- function(scenario_root) {
  baseline <- app_read_csv(file.path(scenario_root, "baseline_contract.csv"))
  score_path <- app_path(baseline$arm_a_score_source[[1L]])
  backbone_path <- app_path(baseline$baseline_backbone_source[[1L]])
  if (!file.exists(score_path) || !file.exists(backbone_path)) {
    stop("AOA historical baseline sources are unavailable.", call. = FALSE)
  }
  scenario_id <- baseline$scenario_id[[1L]]
  scores <- app_read_csv(score_path)
  rows <- scores[scores$scenario_id == scenario_id &
    scores$inference_method %in% c("vb", "mcmc"), , drop = FALSE]
  backbone <- app_read_csv(backbone_path)
  backbone <- backbone[backbone$scenario_id == scenario_id, , drop = FALSE]
  registry <- app_read_csv(file.path(scenario_root, "candidate_registry.csv"))
  authority <- registry[registry$source_candidate_role == "anchor_authoritative_v2",
    , drop = FALSE]
  comparable <- c("D", "n", "retained_state_budget", "response_lags", "alpha", "rho",
    "pi_w", "pi_in", "input_scale", "reservoir_seed")
  fields_match <- nrow(backbone) == 1L && nrow(authority) == 1L &&
    all(vapply(comparable, function(field) identical(
      as.character(backbone[[field]][[1L]]), as.character(authority[[field]][[1L]])),
      logical(1L)))
  valid <- nrow(rows) == 8L && nrow(backbone) == 1L && nrow(authority) == 1L &&
    fields_match && !anyDuplicated(rows[, c("model_id", "inference_method")])
  if (!valid) stop("AOA historical baseline provenance failed closed.", call. = FALSE)
  data.frame(
    scenario_id = scenario_id,
    arm_a_score_source = normalizePath(score_path, mustWork = TRUE),
    arm_a_score_sha256 = app_sha256_file(score_path),
    arm_a_rows = nrow(rows),
    arm_a_operator = baseline$arm_a_operator[[1L]],
    backbone_source = normalizePath(backbone_path, mustWork = TRUE),
    backbone_sha256 = app_sha256_file(backbone_path),
    authority_candidate_id = authority$candidate_id[[1L]],
    authority_source_candidate_id = authority$source_candidate_id[[1L]],
    architecture_fields_match = fields_match,
    protected_arm_b_score_opened = FALSE,
    protected_arm_b_normalization = "DEFERRED_UNTIL_ARCHITECTURE_AND_PRIORS_FROZEN",
    broad_screen_uses_internal_matched_control = TRUE,
    stringsAsFactors = FALSE)
}

app_joint_aoa_prepare_regime_execution <- function(root = app_joint_aoa_default_root()) {
  root <- normalizePath(root, mustWork = TRUE)
  scenario_root <- app_joint_aoa_scenario_root(root)
  freeze <- app_joint_shared_verify_manifest(scenario_root,
    file.path(scenario_root, "scenario_freeze_manifest.csv"))
  if (!nrow(freeze) || any(!freeze$verified)) {
    stop("AOA scenario freeze manifest failed before execution.", call. = FALSE)
  }
  existing <- file.path(scenario_root, "execution_preparation_manifest.csv")
  if (file.exists(existing)) {
    verified <- app_joint_shared_verify_manifest(scenario_root, existing)
    if (nrow(verified) && all(verified$verified)) {
      return(invisible(app_read_csv(file.path(scenario_root, "execution_readiness.csv"))))
    }
    stop("Existing AOA execution preparation failed verification.", call. = FALSE)
  }
  provenance <- app_joint_aoa_historical_provenance(scenario_root)
  execution <- app_joint_aoa_read_execution_contract()
  execution_path <- app_write_csv(execution$table,
    file.path(scenario_root, "frozen_execution_contract.csv"))
  registry <- app_read_csv(file.path(scenario_root, "candidate_registry.csv"))
  authority <- registry[registry$source_candidate_role == "anchor_authoritative_v2",
    , drop = FALSE]
  fixtures <- app_read_csv(file.path(scenario_root, "fixture_manifest.csv"))
  if (nrow(authority) != 1L || nrow(fixtures) != 3L ||
      any(fixtures$protected_rows_persisted != 0L)) {
    stop("AOA internal baseline inputs are malformed.", call. = FALSE)
  }
  baseline_plan <- merge(authority, fixtures[, c("replicate_id", "dgp_seed", "fixture_path")],
    by = NULL)
  baseline_plan <- baseline_plan[order(baseline_plan$replicate_id), , drop = FALSE]
  baseline_plan$r1a_baseline_worker_id <- seq_len(nrow(baseline_plan))
  contract <- app_joint_aoa_read_contract(file.path(root, "frozen_contract.csv"))
  baseline_plan$origin_indices <- paste(contract$broad_origins, collapse = ";")
  oracle_plan <- fixtures[, c("scenario_id", "replicate_id", "dgp_seed", "fixture_path"),
    drop = FALSE]
  oracle_plan$oracle_worker_id <- seq_len(nrow(oracle_plan))
  oracle_plan$origin_indices <- paste(contract$broad_origins, collapse = ";")
  oracle_plan$oracle_seed_base <- as.integer(oracle_plan$dgp_seed) +
    execution$oracle_seed_offset
  oracle_files <- app_joint_aoa_freeze_plan(scenario_root, "oracle", oracle_plan)
  plan_files <- app_joint_aoa_freeze_plan(scenario_root, "r1a_baseline", baseline_plan)
  provenance_path <- app_write_csv(provenance,
    file.path(scenario_root, "baseline_provenance_audit.csv"))
  readiness <- data.frame(
    status = "REGIME_SHIFT_ORACLE_AND_INTERNAL_BASELINE_READY_R1A_BLOCKED",
    scenario_id = provenance$scenario_id,
    oracle_workers = nrow(oracle_plan),
    internal_baseline_workers = nrow(baseline_plan),
    r1a_workers = nrow(app_read_csv(file.path(scenario_root, "r1a_worker_plan.csv"))),
    protected_rows_used = 0L,
    protected_arm_b_opened = FALSE,
    broad_screen_authorized = FALSE,
    article_updated = FALSE,
    stringsAsFactors = FALSE)
  readiness_path <- app_write_csv(readiness, file.path(scenario_root, "execution_readiness.csv"))
  manifest <- app_joint_shared_write_manifest(scenario_root,
    c(execution_contract = execution_path, provenance = provenance_path,
      oracle_files, plan_files, readiness = readiness_path),
    filename = "execution_preparation_manifest.csv")
  verified <- app_joint_shared_verify_manifest(scenario_root, manifest)
  if (any(!verified$verified)) stop("AOA execution preparation manifest failed.", call. = FALSE)
  app_write_csv(verified, file.path(scenario_root,
    "execution_preparation_manifest_verification.csv"))
  invisible(readiness)
}

app_joint_aoa_normal_mixture_quantiles <- function(mu, sd, tau, report_uniforms) {
  mu <- as.numeric(mu); sd <- as.numeric(sd); tau <- as.numeric(tau)
  if (!length(mu) || length(mu) != length(sd) || any(!is.finite(c(mu, sd))) ||
      any(sd <= 0) || report_uniforms < 2L) {
    stop("AOA Gaussian mixture components are malformed.", call. = FALSE)
  }
  if (max(abs(mu - mu[[1L]])) <= 1e-12 && max(abs(sd - sd[[1L]])) <= 1e-12) {
    return(mu[[1L]] + sd[[1L]] * stats::qnorm(tau))
  }
  nodes <- stats::qnorm((seq_len(report_uniforms) - 0.5) / report_uniforms)
  samples <- sweep(matrix(rep(nodes, each = length(mu)), nrow = length(mu)),
    1L, sd, "*")
  samples <- sweep(samples, 1L, mu, "+")
  as.numeric(stats::quantile(as.numeric(samples), tau, names = FALSE, type = 8))
}

app_joint_aoa_recursive_gaussian_mixture <- function(
    design, fixture, fit, base_contract, origin_indices, execution, transition_seed) {
  blocks <- app_joint_sw_origin_rows(design, origin_indices,
    base_contract$calibration_max_lead)
  score_local <- unlist(blocks, use.names = FALSE)
  n_score <- length(score_local); M <- execution$recursive_paths
  uniforms <- app_joint_qdesn_postscore_with_seed(transition_seed,
    matrix(stats::runif(M * n_score), nrow = M))
  qhat <- qhat_half <- matrix(NA_real_, nrow = n_score, ncol = length(design$tau))
  pred_mean <- pred_sd <- numeric(n_score)
  full_time <- origin <- horizon <- integer(n_score)
  state_count <- saturated_count <- 0
  state_max_abs <- 0; state_finite <- TRUE; cursor <- 0L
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
      step <- app_joint_qmix_state_step(states, raw, design, design$reservoir_meta)
      states <- step$states
      values <- unlist(states, use.names = FALSE)
      state_count <- state_count + length(values)
      saturated_count <- saturated_count + sum(abs(values) > 0.99)
      state_finite <- state_finite && all(is.finite(values))
      state_max_abs <- if (all(is.finite(values))) max(state_max_abs, abs(values)) else Inf
      x <- cbind(`(Intercept)` = 1, step$z)
      colnames(x) <- colnames(design$X)
      conditional <- app_joint_ridge_predict_dispatch(fit, x, chunk_size = M)
      mu <- as.numeric(conditional$mean); sd <- as.numeric(conditional$sd)
      qhat[cursor, ] <- app_joint_aoa_normal_mixture_quantiles(mu, sd,
        design$tau, execution$report_uniforms)
      half <- seq_len(M %/% 2L)
      qhat_half[cursor, ] <- app_joint_aoa_normal_mixture_quantiles(mu[half], sd[half],
        design$tau, execution$report_uniforms)
      pred_mean[[cursor]] <- mean(mu)
      pred_sd[[cursor]] <- sqrt(max(mean(sd^2 + mu^2) - mean(mu)^2,
        .Machine$double.eps))
      generated <- mu + sd * stats::qnorm(app_joint_qmix_open_uniform(uniforms[, cursor]))
      if (ncol(lag_buffer) > 1L) {
        lag_buffer[, -1L] <- lag_buffer[, -ncol(lag_buffer), drop = FALSE]
      }
      lag_buffer[, 1L] <- generated
      full_time[[cursor]] <- tt
      origin[[cursor]] <- origin_indices[[block_position]]
      horizon[[cursor]] <- hh
    }
  }
  if (any(!is.finite(c(qhat, qhat_half, pred_mean, pred_sd))) || !state_finite) {
    stop("AOA recursive Gaussian mixture produced nonfinite functionals.", call. = FALSE)
  }
  list(qhat = qhat, qhat_half = qhat_half, pred_mean = pred_mean, pred_sd = pred_sd,
    score_local = score_local, full_time_index = full_time, origin_index = origin,
    horizon = horizon, transition_seed = as.integer(transition_seed),
    recursive_state_saturation_fraction = saturated_count / max(state_count, 1),
    recursive_state_max_abs = state_max_abs, recursive_state_finite = state_finite)
}

app_joint_aoa_score_ridge_mixture <- function(
    fixture, candidate, base_contract, origin_indices, execution, oracle) {
  total_started <- proc.time()[[3L]]
  design_started <- proc.time()[[3L]]
  design <- app_joint_pure_build_design(fixture, candidate, base_contract, selector = TRUE)
  design_seconds <- proc.time()[[3L]] - design_started
  tr <- design$train_local
  backend <- if (ncol(design$X) >= length(tr)) "dual" else "primal"
  fit_started <- proc.time()[[3L]]
  fit <- app_joint_ridge_fit_dispatch(design$X[tr, , drop = FALSE], design$y[tr],
    ridge_tau2 = base_contract$ridge_tau2,
    intercept_var = base_contract$intercept_variance,
    sigma_a = base_contract$sigma_shape, sigma_b = base_contract$sigma_rate,
    backend = backend)
  fit_seconds <- proc.time()[[3L]] - fit_started
  transition_seed <- as.integer(candidate$dgp_seed[[1L]]) +
    execution$transition_seed_offset
  forecast_started <- proc.time()[[3L]]
  pred <- app_joint_aoa_recursive_gaussian_mixture(design, fixture, fit,
    base_contract, origin_indices, execution, transition_seed)
  forecast_seconds <- proc.time()[[3L]] - forecast_started
  map <- data.frame(origin_index = pred$origin_index, horizon = pred$horizon,
    full_time_index = pred$full_time_index, stringsAsFactors = FALSE)
  if (!identical(oracle$forecast_map, map)) {
    stop("AOA candidate forecast does not align with the frozen DGP oracle.", call. = FALSE)
  }
  tau <- as.numeric(design$tau)
  weights <- app_joint_shared_weights(tau)
  primary <- app_joint_recursive_oracle_point_score(oracle, pred$qhat,
    tau, weights)
  half <- app_joint_recursive_oracle_point_score(oracle, pred$qhat_half,
    tau, weights)
  realized_rows <- app_joint_shared_acrps(oracle$observed_y, pred$qhat, tau)
  oracle_error <- pred$qhat - oracle$true_q
  half_shift <- abs(primary$origin_marginal_dgp_integrated_acrps -
    half$origin_marginal_dgp_integrated_acrps) /
    max(abs(primary$origin_marginal_dgp_integrated_acrps), 1e-12)
  summary <- cbind(candidate, data.frame(status = "completed",
    method = "normal_ridge_recursive_predictive_mixture",
    forecast_operator = "gaussian_posterior_predictive_mixture",
    ridge_backend = backend,
    covariance_representation = fit$covariance_representation,
    materialized_parameter_covariance = isTRUE(fit$materialized_parameter_covariance),
    n_analysis = nrow(design$X), n_train = length(tr),
    n_calibration_scored = length(pred$score_local),
    origin_indices = paste(origin_indices, collapse = ";"),
    protected_rows_loaded = design$diagnostic$protected_rows_loaded,
    n_features = ncol(design$X), effective_rank = design$diagnostic$effective_rank,
    condition_number = design$diagnostic$condition_number,
    state_saturation_fraction = design$diagnostic$state_saturation_fraction,
    recursive_state_saturation_fraction = pred$recursive_state_saturation_fraction,
    recursive_state_max_abs = pred$recursive_state_max_abs,
    recursive_state_finite = pred$recursive_state_finite,
    recursive_paths = execution$recursive_paths,
    report_uniform_count = execution$report_uniforms,
    transition_seed = pred$transition_seed,
    origin_marginal_dgp_integrated_acrps =
      primary$origin_marginal_dgp_integrated_acrps,
    realized_acrps = primary$realized_acrps,
    calibration_acrps_mean = mean(realized_rows),
    calibration_acrps_sd = stats::sd(realized_rows),
    particle_half_dgp_integrated_acrps =
      half$origin_marginal_dgp_integrated_acrps,
    particle_half_relative_shift = half_shift,
    particle_stability_review = half_shift > execution$particle_half_review,
    calibration_mae = mean(abs(pred$pred_mean - oracle$observed_y)),
    calibration_rmse = sqrt(mean((pred$pred_mean - oracle$observed_y)^2)),
    calibration_oracle_quantile_mae = mean(abs(oracle_error)),
    calibration_oracle_quantile_rmse = sqrt(mean(oracle_error^2)),
    design_seconds = design_seconds, fit_seconds = fit_seconds,
    forecast_seconds = forecast_seconds,
    runtime_seconds = proc.time()[[3L]] - total_started,
    peak_rss_kib = app_joint_sw_vm_hwm_kib(), stringsAsFactors = FALSE))
  detail <- data.frame(full_time_index = pred$full_time_index,
    origin_index = pred$origin_index, horizon = pred$horizon,
    y = oracle$observed_y, pred_mean = pred$pred_mean, pred_sd = pred$pred_sd,
    realized_acrps = realized_rows, stringsAsFactors = FALSE)
  list(summary = summary, detail = detail, fit = fit, design = design)
}

app_joint_aoa_ridge_stage_summary <- function(result, row, stage, warnings, started) {
  summary <- cbind(result$summary, app_joint_pht4_location_metrics(result))
  summary$aoa_stage <- stage
  summary$warning_count <- length(warnings)
  summary$warning_messages <- paste(warnings, collapse = " | ")
  summary$runtime_seconds_total <- as.numeric(difftime(Sys.time(), started, units = "secs"))
  summary$scientific_eligibility <- stage == "r1a"
  summary$hard_functional_pass <-
    isTRUE(app_as_bool_vec(summary$location_functionals_finite)[[1L]]) &&
    isTRUE(app_as_bool_vec(summary$recursive_state_finite)[[1L]]) &&
    as.integer(summary$protected_rows_loaded[[1L]]) == 0L &&
    all(is.finite(c(summary$training_location_mae[[1L]],
      summary$horizon1_location_mae[[1L]], summary$recursive_location_mae[[1L]],
      summary$origin_marginal_dgp_integrated_acrps[[1L]],
      summary$realized_acrps[[1L]])))
  summary
}

app_joint_aoa_run_ridge_stage <- function(root, stage, worker_id) {
  if (!stage %in% c("r1a_baseline", "r1a", "r1b")) {
    stop("AOA ridge worker stage is unsupported.", call. = FALSE)
  }
  scenario_root <- app_joint_aoa_scenario_root(root)
  app_joint_aoa_verify_plan(scenario_root, stage)
  if (stage == "r1a") {
    decision_path <- file.path(scenario_root, "r1a_baseline_decision.csv")
    if (!file.exists(decision_path) ||
        !isTRUE(app_as_bool_vec(app_read_csv(decision_path)$r1a_authorized)[[1L]])) {
      stop("AOA R1A requires a passing matched internal baseline.", call. = FALSE)
    }
  }
  spec <- app_joint_aoa_stage_spec(stage)
  plan <- app_read_csv(file.path(scenario_root, spec[["plan"]]))
  row <- plan[plan[[spec[["id"]]]] == as.integer(worker_id), , drop = FALSE]
  if (nrow(row) != 1L) stop("AOA ridge worker ID is not unique.", call. = FALSE)
  out <- app_joint_aoa_worker_dir(scenario_root, stage, worker_id)
  expected_head <- app_joint_shared_git_state()$head[[1L]]
  expected_plan <- readLines(file.path(scenario_root, paste0(stage, "_plan.sha256")),
    warn = FALSE)[[1L]]
  if (app_joint_aoa_worker_reusable(out, expected_head, expected_plan)) {
    return(invisible(out))
  }
  tmp <- paste0(out, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE); app_ensure_dir(tmp)
  campaign_root <- app_joint_aoa_campaign_root(scenario_root)
  base <- app_joint_sw_read_contract(file.path(campaign_root, "stronger_window_base_contract.csv"))
  execution <- app_joint_aoa_read_execution_contract(file.path(scenario_root,
    "frozen_execution_contract.csv"))
  oracle_decision_path <- file.path(scenario_root, "oracle_decision.csv")
  if (!file.exists(oracle_decision_path) ||
      !isTRUE(app_as_bool_vec(app_read_csv(oracle_decision_path)$oracle_authorized)[[1L]])) {
    stop("AOA ridge workers require a passing origin-marginal oracle bank.", call. = FALSE)
  }
  oracle_registry <- app_read_csv(file.path(scenario_root, "oracle_registry.csv"))
  oracle_row <- oracle_registry[oracle_registry$replicate_id == row$replicate_id[[1L]],
    , drop = FALSE]
  if (nrow(oracle_row) != 1L || !file.exists(oracle_row$oracle_path[[1L]]) ||
      !identical(app_sha256_file(oracle_row$oracle_path[[1L]]),
        oracle_row$oracle_sha256[[1L]])) {
    stop("AOA ridge worker oracle identity failed.", call. = FALSE)
  }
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
      disqualification_reason = conditionMessage(captured$value),
      protected_rows_loaded = 0L, recursive_state_finite = FALSE,
      training_location_mae = NA_real_, training_location_rmse = NA_real_,
      horizon1_location_mae = NA_real_, recursive_location_mae = NA_real_,
      calibration_acrps_mean = NA_real_, calibration_acrps_sd = NA_real_,
      origin_marginal_dgp_integrated_acrps = NA_real_, realized_acrps = NA_real_,
      forecast_operator = "gaussian_posterior_predictive_mixture",
      location_functionals_finite = FALSE, hard_functional_pass = FALSE,
      warning_count = length(warnings), warning_messages = paste(warnings, collapse = " | "),
      runtime_seconds_total = as.numeric(difftime(Sys.time(), started, units = "secs")),
      aoa_stage = stage, scientific_eligibility = stage == "r1a",
      stringsAsFactors = FALSE))
  } else {
    summary <- app_joint_aoa_ridge_stage_summary(captured$value, row, stage,
      warnings, started)
    summary$disqualification_reason <- ""
  }
  git_state <- app_joint_shared_git_state()
  summary$source_git_head <- expected_head
  summary$source_git_branch <- git_state$branch[[1L]]
  summary$worker_plan_sha256 <- expected_plan
  summary$fixture_sha256 <- app_sha256_file(row$fixture_path[[1L]])
  summary$oracle_sha256 <- oracle_row$oracle_sha256[[1L]]
  files <- c(summary = app_write_csv(summary, file.path(tmp, "summary.csv")),
    warnings = app_write_csv(data.frame(warning_index = seq_along(warnings),
      warning_message = as.character(warnings), stringsAsFactors = FALSE),
      file.path(tmp, "warnings.csv")))
  app_joint_shared_write_manifest(tmp, files)
  verified <- app_joint_shared_verify_manifest(tmp, file.path(tmp, "artifact_manifest.csv"))
  if (!nrow(verified) || any(!verified$verified)) {
    stop("AOA ridge worker artifact manifest failed.", call. = FALSE)
  }
  writeLines("completed", file.path(tmp, "DONE"))
  if (dir.exists(out)) unlink(out, recursive = TRUE, force = TRUE)
  app_ensure_dir(dirname(out))
  if (!file.rename(tmp, out)) stop("Could not publish AOA ridge worker.", call. = FALSE)
  invisible(out)
}

app_joint_aoa_ridge_aggregate <- function(scores) {
  groups <- split(scores, scores$candidate_id)
  app_bind_rows_fill(lapply(groups, function(x) {
    meta <- x[1L, intersect(c("scenario_id", "candidate_id", "candidate_role",
      "source_candidate_id", "source_candidate_role", "structural_signature",
      "architecture_signature", "D", "n", "retained_state_budget", "response_lags",
      "alpha", "rho", "pi_w", "pi_in", "input_scale", "reservoir_seed",
      "rho_requested_max", "diagnostic_only", "joint_backend_eligible", "tranche"),
      names(x)), drop = FALSE]
    completed <- x$status == "completed" & app_as_bool_vec(x$hard_functional_pass)
    mean_or_inf <- function(field) {
      value <- as.numeric(x[[field]])
      if (all(completed) && all(is.finite(value))) mean(value) else Inf
    }
    cbind(meta, data.frame(replicates = nrow(x), completed_replicates = sum(completed),
      training_location_mae_mean = mean_or_inf("training_location_mae"),
      training_location_mae_worst = if (all(completed)) max(x$training_location_mae) else Inf,
      training_location_rmse_mean = mean_or_inf("training_location_rmse"),
      horizon1_location_mae_mean = mean_or_inf("horizon1_location_mae"),
      horizon1_location_mae_worst = if (all(completed)) max(x$horizon1_location_mae) else Inf,
      recursive_location_mae_mean = mean_or_inf("recursive_location_mae"),
      recursive_location_mae_worst = if (all(completed)) max(x$recursive_location_mae) else Inf,
      origin_marginal_dgp_integrated_acrps_mean =
        mean_or_inf("origin_marginal_dgp_integrated_acrps"),
      origin_marginal_dgp_integrated_acrps_worst = if (all(completed)) {
        max(x$origin_marginal_dgp_integrated_acrps)
      } else Inf,
      realized_acrps_mean = mean_or_inf("realized_acrps"),
      calibration_acrps_mean = mean_or_inf("calibration_acrps_mean"),
      calibration_acrps_worst = if (all(completed)) max(x$calibration_acrps_mean) else Inf,
      hard_functional_pass_all = all(completed),
      warning_count_sum = sum(as.integer(x$warning_count)),
      runtime_seconds_mean = mean(as.numeric(x$runtime_seconds_total)),
      stringsAsFactors = FALSE))
  }))
}

app_joint_aoa_finalize_r1a_baseline <- function(root = app_joint_aoa_default_root()) {
  scenario_root <- app_joint_aoa_scenario_root(root)
  scores <- app_joint_aoa_collect(scenario_root, "r1a_baseline")
  aggregate <- app_joint_aoa_ridge_aggregate(scores)
  expected_head <- app_joint_shared_git_state()$head[[1L]]
  expected_plan <- readLines(file.path(scenario_root, "r1a_baseline_plan.sha256"),
    warn = FALSE)[[1L]]
  execution <- app_joint_aoa_read_execution_contract(file.path(scenario_root,
    "frozen_execution_contract.csv"))
  pass <- nrow(scores) == 3L && nrow(aggregate) == 1L &&
    aggregate$replicates[[1L]] == 3L && aggregate$hard_functional_pass_all[[1L]] &&
    all(as.integer(scores$protected_rows_loaded) == 0L) &&
    all(scores$source_git_head == expected_head) &&
    all(scores$worker_plan_sha256 == expected_plan) &&
    all(scores$forecast_operator == "gaussian_posterior_predictive_mixture") &&
    all(as.integer(scores$recursive_paths) == execution$recursive_paths) &&
    all(as.integer(scores$report_uniform_count) == execution$report_uniforms) &&
    all(as.integer(scores$transition_seed) ==
      as.integer(scores$dgp_seed) + execution$transition_seed_offset) &&
    all(is.finite(as.matrix(aggregate[, c("training_location_mae_mean",
      "horizon1_location_mae_mean", "recursive_location_mae_mean",
      "origin_marginal_dgp_integrated_acrps_mean", "realized_acrps_mean")])))
  decision <- data.frame(
    status = if (pass) "INTERNAL_BASELINE_COMPLETE_R1A_AUTHORIZED" else
      "INTERNAL_BASELINE_FAILED_R1A_BLOCKED",
    r1a_authorized = pass,
    protected_arm_b_opened = FALSE,
    protected_rows_used = sum(as.integer(scores$protected_rows_loaded)),
    stringsAsFactors = FALSE)
  files <- c(scores = app_write_csv(scores, file.path(scenario_root,
      "r1a_baseline_scores.csv")),
    aggregate = app_write_csv(aggregate, file.path(scenario_root,
      "r1a_baseline_aggregate.csv")),
    decision = app_write_csv(decision, file.path(scenario_root,
      "r1a_baseline_decision.csv")),
    health = app_write_csv(app_joint_aoa_health(scenario_root, "r1a_baseline"),
      file.path(scenario_root, "r1a_baseline_health.csv")))
  manifest <- app_joint_shared_write_manifest(scenario_root, files,
    filename = "r1a_baseline_manifest.csv")
  verified <- app_joint_shared_verify_manifest(scenario_root, manifest)
  if (!pass || any(!verified$verified)) stop("AOA internal baseline failed.", call. = FALSE)
  decision
}

app_joint_aoa_boundary_flag <- function(x, axes = app_joint_aoa_read_axes()) {
  scalar_boundary <- function(value, range) isTRUE(all.equal(value, min(range))) ||
    isTRUE(all.equal(value, max(range)))
  vapply(seq_len(nrow(x)), function(i) {
    alpha <- app_joint_shared_parse_num_vec(x$alpha[[i]])
    rho <- app_joint_shared_parse_num_vec(x$rho[[i]])
    scalar_boundary(as.integer(x$D[[i]]), axes$depth) ||
      scalar_boundary(as.integer(x$response_lags[[i]]), axes$response_lags) ||
      scalar_boundary(as.numeric(x$input_scale[[i]]), axes$input_scale) ||
      scalar_boundary(as.integer(x$retained_state_budget[[i]]),
        c(axes$promotable_state_budget, axes$diagnostic_state_budget)) ||
      any(abs(alpha - axes$alpha_range[[1L]]) < 1e-10 |
        abs(alpha - axes$alpha_range[[2L]]) < 1e-10) ||
      any(abs(rho - max(c(axes$rho_subcritical_range, axes$rho_supercritical))) < 1e-10)
  }, logical(1L))
}

app_joint_aoa_fixture_stability <- function(scores, aggregate) {
  completed <- scores[scores$status == "completed" &
    app_as_bool_vec(scores$hard_functional_pass), , drop = FALSE]
  completed$fixture_rank_fraction <- ave(
    completed$origin_marginal_dgp_integrated_acrps,
    completed$replicate_id, FUN = function(v) rank(v, ties.method = "average") / length(v))
  stable <- vapply(aggregate$candidate_id, function(id) {
    value <- completed$fixture_rank_fraction[completed$candidate_id == id]
    length(value) == 3L && all(is.finite(value)) && diff(range(value)) <= 0.25
  }, logical(1L))
  stable
}

app_joint_aoa_coverage <- function(aggregate, registry) {
  roles <- sort(unique(registry$candidate_role))
  role_rows <- app_bind_rows_fill(lapply(roles, function(role) {
    expected <- sum(registry$tranche == "A" & registry$candidate_role == role)
    observed <- sum(aggregate$candidate_role == role)
    data.frame(required_stratum = paste0("role:", role), expected = expected,
      observed = observed, coverage_pass = observed == expected, stringsAsFactors = FALSE)
  }))
  boundary_rows <- data.frame(required_stratum = c("depth_min", "depth_max",
    "lag_min", "lag_max", "promotable", "diagnostic", "subcritical", "supercritical"),
    expected = 1L,
    observed = c(sum(aggregate$D == min(registry$D)), sum(aggregate$D == max(registry$D)),
      sum(aggregate$response_lags == min(registry$response_lags)),
      sum(aggregate$response_lags == max(registry$response_lags)),
      sum(!app_as_bool_vec(aggregate$diagnostic_only)),
      sum(app_as_bool_vec(aggregate$diagnostic_only)),
      sum(aggregate$rho_requested_max < 1), sum(aggregate$rho_requested_max >= 1)),
    stringsAsFactors = FALSE)
  boundary_rows$coverage_pass <- boundary_rows$observed >= boundary_rows$expected
  rbind(role_rows, boundary_rows)
}

app_joint_aoa_finalize_r1a <- function(root = app_joint_aoa_default_root()) {
  scenario_root <- app_joint_aoa_scenario_root(root)
  scores <- app_joint_aoa_collect(scenario_root, "r1a")
  plan <- app_read_csv(file.path(scenario_root, "r1a_worker_plan.csv"))
  contract <- app_joint_aoa_read_contract(file.path(app_joint_aoa_campaign_root(scenario_root),
    "frozen_contract.csv"))
  if (nrow(scores) != nrow(plan) || nrow(scores) != contract$tranche_a_count * 3L ||
      length(unique(scores$candidate_id)) != contract$tranche_a_count ||
      any(table(scores$candidate_id) != 3L) || any(as.integer(scores$protected_rows_loaded) != 0L)) {
    stop("AOA R1A terminal cardinality or leakage gate failed.", call. = FALSE)
  }
  expected_head <- app_joint_shared_git_state()$head[[1L]]
  expected_plan <- readLines(file.path(scenario_root, "r1a_plan.sha256"), warn = FALSE)[[1L]]
  execution <- app_joint_aoa_read_execution_contract(file.path(scenario_root,
    "frozen_execution_contract.csv"))
  if (any(scores$source_git_head != expected_head) ||
      any(scores$worker_plan_sha256 != expected_plan) ||
      any(scores$forecast_operator != "gaussian_posterior_predictive_mixture") ||
      any(as.integer(scores$recursive_paths) != execution$recursive_paths) ||
      any(as.integer(scores$report_uniform_count) != execution$report_uniforms) ||
      any(as.integer(scores$transition_seed) !=
        as.integer(scores$dgp_seed) + execution$transition_seed_offset) ||
      any(vapply(split(scores$oracle_sha256, scores$replicate_id),
        function(x) length(unique(x)) != 1L, logical(1L)))) {
    stop("AOA R1A source or plan identity gate failed.", call. = FALSE)
  }
  aggregate <- app_joint_aoa_ridge_aggregate(scores)
  baseline <- app_read_csv(file.path(scenario_root, "r1a_baseline_aggregate.csv"))
  margin <- function(value, reference, relative, absolute) {
    value <= reference + max(abs(reference) * relative, absolute)
  }
  aggregate$fit_capable <- app_as_bool_vec(aggregate$hard_functional_pass_all) &
    !app_as_bool_vec(aggregate$diagnostic_only) &
    mapply(margin, aggregate$training_location_mae_mean,
      MoreArgs = list(reference = baseline$training_location_mae_mean[[1L]],
        relative = contract$median_relative_margin,
        absolute = contract$median_absolute_margin)) &
    mapply(margin, aggregate$horizon1_location_mae_mean,
      MoreArgs = list(reference = baseline$horizon1_location_mae_mean[[1L]],
        relative = contract$horizon1_relative_margin,
        absolute = contract$horizon1_absolute_margin))
  aggregate$improves_baseline <- aggregate$fit_capable &
    aggregate$origin_marginal_dgp_integrated_acrps_mean <
      baseline$origin_marginal_dgp_integrated_acrps_mean[[1L]]
  aggregate$fixture_rank_stable <- app_joint_aoa_fixture_stability(scores, aggregate)
  aggregate$on_search_boundary <- app_joint_aoa_boundary_flag(aggregate,
    app_joint_aoa_read_axes(file.path(app_joint_aoa_campaign_root(scenario_root),
      "frozen_axes.csv")))
  order_index <- order(!aggregate$fit_capable,
    aggregate$origin_marginal_dgp_integrated_acrps_mean,
    aggregate$recursive_location_mae_worst, aggregate$training_location_mae_mean,
    aggregate$retained_state_budget, aggregate$candidate_id)
  aggregate$rank <- match(seq_len(nrow(aggregate)), order_index)
  registry <- app_read_csv(file.path(scenario_root, "candidate_registry.csv"))
  coverage <- app_joint_aoa_coverage(aggregate, registry)
  trigger <- app_joint_aoa_tranche_b_decision(aggregate, coverage, contract)
  launch_b <- any(trigger$fired)
  fixtures <- app_read_csv(file.path(scenario_root, "fixture_manifest.csv"))
  next_files <- character()
  if (launch_b) {
    candidates <- registry[registry$tranche == "B", , drop = FALSE]
    next_plan <- merge(candidates,
      fixtures[, c("replicate_id", "dgp_seed", "fixture_path")], by = NULL)
    next_plan <- next_plan[order(next_plan$replicate_id, next_plan$candidate_id), , drop = FALSE]
    next_plan$r1b_worker_id <- seq_len(nrow(next_plan))
    next_plan$origin_indices <- paste(contract$broad_origins, collapse = ";")
    next_files <- app_joint_aoa_freeze_plan(scenario_root, "r1b", next_plan)
    next_stage <- "r1b"
  } else {
    pool <- aggregate[aggregate$fit_capable &
      app_as_bool_vec(aggregate$joint_backend_eligible), , drop = FALSE]
    pool <- pool[order(pool$rank), , drop = FALSE]
    authority <- registry[registry$source_candidate_role == "anchor_authoritative_v2",
      , drop = FALSE]
    selected_ids <- unique(c(authority$candidate_id, head(pool$candidate_id, 1023L)))
    candidates <- registry[match(selected_ids, registry$candidate_id), , drop = FALSE]
    if (nrow(candidates) != 1024L || anyNA(candidates$candidate_id)) {
      stop("AOA R1A did not yield the frozen 1,024-candidate R2 frontier.", call. = FALSE)
    }
    next_plan <- merge(candidates,
      fixtures[, c("replicate_id", "dgp_seed", "fixture_path")], by = NULL)
    next_plan <- next_plan[order(next_plan$replicate_id, next_plan$candidate_id), , drop = FALSE]
    next_plan$r2_worker_id <- seq_len(nrow(next_plan))
    next_plan$origin_indices <- paste(contract$calibration_origins, collapse = ";")
    next_files <- app_joint_aoa_freeze_plan(scenario_root, "r2", next_plan)
    next_stage <- "r2"
  }
  decision <- data.frame(
    status = if (launch_b) "R1A_COMPLETE_R1B_FROZEN_NOT_LAUNCHED" else
      "R1A_COMPLETE_R2_FROZEN_NOT_LAUNCHED",
    terminal_workers = nrow(scores),
    contract_disqualified_workers = sum(scores$status == "contract_disqualified"),
    fit_capable_candidates = sum(aggregate$fit_capable),
    baseline_improving_candidates = sum(aggregate$improves_baseline),
    next_stage = next_stage,
    next_stage_workers = nrow(next_plan),
    next_stage_launched = FALSE,
    protected_arm_b_opened = FALSE,
    article_updated = FALSE,
    stringsAsFactors = FALSE)
  files <- c(scores = app_write_csv(scores, file.path(scenario_root, "r1a_scores.csv")),
    aggregate = app_write_csv(aggregate, file.path(scenario_root, "r1a_aggregate.csv")),
    coverage = app_write_csv(coverage, file.path(scenario_root, "r1a_coverage.csv")),
    triggers = app_write_csv(trigger, file.path(scenario_root, "r1a_tranche_b_decision.csv")),
    decision = app_write_csv(decision, file.path(scenario_root, "r1a_decision.csv")),
    health = app_write_csv(app_joint_aoa_health(scenario_root, "r1a"),
      file.path(scenario_root, "r1a_health.csv")), next_files)
  manifest <- app_joint_shared_write_manifest(scenario_root, files,
    filename = "r1a_final_manifest.csv")
  verified <- app_joint_shared_verify_manifest(scenario_root, manifest)
  if (any(!verified$verified)) stop("AOA R1A final manifest failed.", call. = FALSE)
  app_write_csv(verified, file.path(scenario_root, "r1a_final_manifest_verification.csv"))
  decision
}

app_joint_aoa_check <- function(root = app_joint_aoa_default_root()) {
  contract <- app_joint_aoa_read_contract(file.path(root, "frozen_contract.csv"))
  preparation <- app_joint_shared_verify_manifest(root, file.path(root, "preparation_manifest.csv"))
  health <- app_joint_aoa_health(root, "sentinel")
  scenario_path <- file.path(root, "scenarios", contract$first_scenario, "launch_readiness.csv")
  scenario <- if (file.exists(scenario_path)) app_read_csv(scenario_path) else data.frame(
    status = "NOT_FROZEN", stringsAsFactors = FALSE)
  list(preparation = preparation, sentinel = health, scenario = scenario)
}
