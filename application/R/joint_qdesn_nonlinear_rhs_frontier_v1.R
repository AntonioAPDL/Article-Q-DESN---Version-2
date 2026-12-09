# Fit-first normal-RHS architecture and prior selection for Nonlinear.

app_joint_nonlinear_rhsf_contract_path <- function(control_root = app_path()) file.path(
  control_root, "application", "config",
  "joint_qdesn_nonlinear_rhs_frontier_v1_execution.csv")

app_joint_nonlinear_rhsf_require <- function(ok, message) {
  if (!isTRUE(ok)) stop(paste("JOINT_NONLINEAR_RHS_FRONTIER:", message), call. = FALSE)
}

app_joint_nonlinear_rhsf_score <- function(fixture, candidate, base_contract,
    origin_indices, execution, oracle, contract) {
  total_started <- proc.time()[[3L]]
  design_started <- proc.time()[[3L]]
  design <- app_joint_pure_build_design(fixture, candidate, base_contract, selector = TRUE)
  design_seconds <- proc.time()[[3L]] - design_started
  tr <- design$train_local
  app_joint_nonlinear_rhsf_require(ncol(design$X) - 1L <=
    base_contract$ordinary_promotion_dimension,
    "candidate architecture exceeds the frozen joint-backend ceiling")
  backend <- if (ncol(design$X) >= length(tr)) "dual" else "primal"
  ridge <- app_joint_ridge_fit_dispatch(design$X[tr, , drop = FALSE], design$y[tr],
    ridge_tau2 = base_contract$ridge_tau2,
    intercept_var = base_contract$intercept_variance,
    sigma_a = base_contract$sigma_shape, sigma_b = base_contract$sigma_rate,
    backend = backend)
  warm <- app_joint_shared_ridge_warm_start(ridge, candidate, design)
  zeta2_fixed <- app_joint_pht3_zeta2_fixed(candidate)
  fit_started <- proc.time()[[3L]]
  fit <- app_glofas_normal_rhs_fit(design$X[tr, , drop = FALSE], design$y[tr], warm,
    tau0 = as.numeric(candidate$rhs_tau0[[1L]]), zeta2_fixed = zeta2_fixed,
    max_iter = contract$rhs_max_iter, min_iter = contract$rhs_min_iter,
    tol = contract$rhs_tolerance)
  fit_seconds <- proc.time()[[3L]] - fit_started
  transition_seed <- as.integer(candidate$dgp_seed[[1L]]) +
    execution$transition_seed_offset
  forecast_started <- proc.time()[[3L]]
  pred <- app_joint_aoa_recursive_gaussian_mixture(design, fixture, fit,
    base_contract, origin_indices, execution, transition_seed)
  forecast_seconds <- proc.time()[[3L]] - forecast_started
  map <- data.frame(origin_index = pred$origin_index, horizon = pred$horizon,
    full_time_index = pred$full_time_index, stringsAsFactors = FALSE)
  app_joint_nonlinear_rhsf_require(identical(oracle$forecast_map, map),
    "RHS forecast does not align with the frozen DGP oracle")
  tau <- as.numeric(design$tau); weights <- app_joint_shared_weights(tau)
  primary <- app_joint_recursive_oracle_point_score(oracle, pred$qhat, tau, weights)
  half <- app_joint_recursive_oracle_point_score(oracle, pred$qhat_half, tau, weights)
  realized_rows <- app_joint_shared_acrps(oracle$observed_y, pred$qhat, tau)
  oracle_error <- pred$qhat - oracle$true_q
  half_shift <- abs(primary$origin_marginal_dgp_integrated_acrps -
    half$origin_marginal_dgp_integrated_acrps) /
    max(abs(primary$origin_marginal_dgp_integrated_acrps), 1e-12)
  state <- fit$rhs_state
  trace <- fit$trace
  final_elbo <- if (nrow(trace) && "normal_rhs_partial_elbo" %in% names(trace)) {
    utils::tail(trace$normal_rhs_partial_elbo, 1L)
  } else NA_real_
  summary <- cbind(candidate, data.frame(status = "completed",
    method = "normal_rhs_vb_recursive_predictive_mixture",
    forecast_operator = "gaussian_posterior_predictive_mixture",
    ridge_backend = backend, n_analysis = nrow(design$X), n_train = length(tr),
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
    beta_l2 = sqrt(sum(fit$beta_mean[-1L]^2)),
    beta_max_abs = max(abs(fit$beta_mean[-1L])),
    e_inv_tau2 = as.numeric(state$e_inv_tau2),
    e_inv_xi = as.numeric(state$e_inv_xi),
    e_inv_zeta2 = as.numeric(state$e_inv_zeta2),
    prior_precision_min = min(state$prior_precision[state$penalized]),
    prior_precision_max = max(state$prior_precision[state$penalized]),
    final_partial_elbo = as.numeric(final_elbo),
    converged = isTRUE(fit$converged),
    convergence_status = if (isTRUE(fit$converged)) "pass" else "review_max_iter",
    iterations = as.integer(fit$iterations), final_delta = as.numeric(fit$final_delta),
    design_seconds = design_seconds, fit_seconds = fit_seconds,
    forecast_seconds = forecast_seconds,
    runtime_seconds = proc.time()[[3L]] - total_started,
    peak_rss_kib = app_joint_sw_vm_hwm_kib(), stringsAsFactors = FALSE))
  detail <- data.frame(full_time_index = pred$full_time_index,
    origin_index = pred$origin_index, horizon = pred$horizon,
    y = oracle$observed_y, pred_mean = pred$pred_mean, pred_sd = pred$pred_sd,
    realized_acrps = realized_rows, stringsAsFactors = FALSE)
  list(summary = summary, detail = detail, trace = trace, fit = fit, design = design)
}

app_joint_nonlinear_rhsf_read_contract <- function(control_root = app_path()) {
  table <- app_read_csv(app_joint_nonlinear_rhsf_contract_path(control_root))
  app_check_required_columns(table, c("section", "name", "value", "type", "description"),
    "Nonlinear RHS frontier contract")
  if (anyDuplicated(table$name)) stop("Nonlinear RHS frontier fields are duplicated.",
    call. = FALSE)
  value <- function(name) {
    row <- table[table$name == name, , drop = FALSE]
    if (nrow(row) != 1L) stop(sprintf("RHS frontier field '%s' is not unique.", name),
      call. = FALSE)
    as.character(row$value[[1L]])
  }
  intvec <- function(name) as.integer(strsplit(value(name), ";", fixed = TRUE)[[1L]])
  numvec <- function(name) as.numeric(strsplit(value(name), ";", fixed = TRUE)[[1L]])
  chrvec <- function(name) strsplit(value(name), ";", fixed = TRUE)[[1L]]
  out <- list(table = table, version = value("control_version"),
    scenario_id = value("scenario_id"), scientific_head = value("required_scientific_head"),
    scientific_branch = value("required_scientific_branch"),
    control_parent_head = value("required_control_parent_head"),
    control_branch = value("required_control_branch"),
    r3_manifest_sha256 = value("required_r3_manifest_sha256"),
    r3_aggregate_sha256 = value("required_r3_aggregate_sha256"),
    r3_plan_sha256 = value("required_r3_plan_sha256"),
    oracle_manifest_sha256 = value("required_oracle_manifest_sha256"),
    candidate_count = as.integer(value("r3_fit_capable_candidates")),
    fixture_count = as.integer(value("fixture_count")),
    seed_offsets = intvec("reservoir_seed_offsets"),
    canonical_offset = as.integer(value("canonical_seed_offset")),
    origins = intvec("calibration_origins"), tau0 = numvec("rhs_tau0_values"),
    zeta2 = chrvec("rhs_zeta2_values"), al_multipliers = numvec("al_scale_multipliers"),
    f1_workers = as.integer(value("f1_worker_count")),
    f1_advance = as.integer(value("f1_advance_count")),
    f2_workers = as.integer(value("f2_worker_count")),
    f2_advance = as.integer(value("f2_advance_count")),
    f3_workers = as.integer(value("f3_worker_count")),
    f3_advance = as.integer(value("f3_advance_count")),
    m1_workers = as.integer(value("m1_worker_count")),
    minimum_favorable_seeds = as.integer(value("minimum_favorable_seeds")),
    minimum_favorable_contexts = as.integer(value("minimum_favorable_contexts")),
    score_tolerance = as.numeric(value("score_improvement_tolerance")),
    rhs_max_iter = as.integer(value("rhs_max_iter")),
    rhs_min_iter = as.integer(value("rhs_min_iter")),
    rhs_tolerance = as.numeric(value("rhs_tolerance")),
    maximum_workers = as.integer(value("maximum_physical_workers")),
    minimum_reserved_cores = as.integer(value("minimum_reserved_physical_cores")),
    minimum_data_free_gib = as.numeric(value("minimum_data_free_gib")),
    minimum_memory_gib = as.numeric(value("minimum_available_memory_gib")),
    pinned_r_version = value("pinned_r_version"))
  valid <- identical(out$version, "joint_qdesn_nonlinear_rhs_frontier_v1") &&
    identical(out$scenario_id, "nonlinear_reservoir_friendly") &&
    is.finite(out$candidate_count) && out$candidate_count >= 1L &&
    out$fixture_count == 3L &&
    identical(out$seed_offsets, c(0L, 101L, 202L)) && out$canonical_offset == 0L &&
    identical(out$origins, 1:10) && length(out$tau0) == 12L &&
    length(out$zeta2) == 8L && length(out$al_multipliers) == 8L &&
    out$f1_workers == out$candidate_count * length(out$tau0) * out$fixture_count &&
    out$f2_workers == out$f1_advance * (length(out$seed_offsets) - 1L) *
      out$fixture_count &&
    out$f3_workers == out$f2_advance * length(out$zeta2) * out$fixture_count *
      length(out$seed_offsets) &&
    out$m1_workers == out$f3_advance * length(out$al_multipliers) *
      out$fixture_count * length(out$seed_offsets) && out$rhs_max_iter == 500L &&
    out$rhs_min_iter == 50L && out$rhs_tolerance == 0.001
  if (!valid) stop("Nonlinear RHS frontier contract is malformed.", call. = FALSE)
  out
}

app_joint_nonlinear_rhsf_control_state <- function(control_root) {
  git <- function(...) {
    out <- system2("git", c("-C", control_root, ...), stdout = TRUE, stderr = TRUE)
    if (!length(out) || !is.null(attr(out, "status"))) {
      stop("Could not read RHS frontier control Git state.", call. = FALSE)
    }
    trimws(out[[1L]])
  }
  list(head = git("rev-parse", "HEAD"), branch = git("branch", "--show-current"),
    module_sha256 = app_sha256_file(file.path(control_root, "application", "R",
      "joint_qdesn_nonlinear_rhs_frontier_v1.R")))
}

app_joint_nonlinear_rhsf_stage_spec <- function(stage) {
  switch(as.character(stage),
    f1 = c(plan = "rhsf_f1_worker_plan.csv", id = "rhsf_f1_worker_id"),
    f2 = c(plan = "rhsf_f2_worker_plan.csv", id = "rhsf_f2_worker_id"),
    f3 = c(plan = "rhsf_f3_worker_plan.csv", id = "rhsf_f3_worker_id"),
    m1 = c(plan = "rhsf_m1_worker_plan.csv", id = "m1_worker_id"),
    stop(sprintf("Unsupported RHS frontier stage '%s'.", stage), call. = FALSE))
}

app_joint_nonlinear_rhsf_scenario_root <- function(root, contract) file.path(
  normalizePath(root, mustWork = FALSE), "scenarios", contract$scenario_id)

app_joint_nonlinear_rhsf_source_scenario <- function(source_root, contract) file.path(
  normalizePath(source_root, mustWork = TRUE), "scenarios", contract$scenario_id)

app_joint_nonlinear_rhsf_worker_dir <- function(scenario_root, stage, worker_id) file.path(
  scenario_root, paste0("rhsf_", stage, "_workers"),
  sprintf("worker_%05d", as.integer(worker_id)))

app_joint_nonlinear_rhsf_freeze_plan <- function(scenario_root, stage, plan) {
  spec <- app_joint_nonlinear_rhsf_stage_spec(stage); id <- spec[["id"]]
  app_joint_nonlinear_rhsf_require(id %in% names(plan) && !anyNA(plan[[id]]) &&
    !anyDuplicated(plan[[id]]), sprintf("%s plan IDs are malformed", toupper(stage)))
  path <- app_write_csv(plan, file.path(scenario_root, spec[["plan"]]))
  hash <- app_sha256_file(path)
  hash_path <- file.path(scenario_root, paste0("rhsf_", stage, "_plan.sha256"))
  writeLines(hash, hash_path)
  c(plan = path, hash = hash_path)
}

app_joint_nonlinear_rhsf_verify_plan <- function(scenario_root, stage) {
  spec <- app_joint_nonlinear_rhsf_stage_spec(stage)
  path <- file.path(scenario_root, spec[["plan"]])
  hash_path <- file.path(scenario_root, paste0("rhsf_", stage, "_plan.sha256"))
  app_joint_nonlinear_rhsf_require(file.exists(path) && file.exists(hash_path) &&
    identical(readLines(hash_path, warn = FALSE)[[1L]], app_sha256_file(path)),
    sprintf("%s plan hash failed", toupper(stage)))
  invisible(TRUE)
}

app_joint_nonlinear_rhsf_health <- function(scenario_root, stage) {
  spec <- app_joint_nonlinear_rhsf_stage_spec(stage)
  plan_path <- file.path(scenario_root, spec[["plan"]])
  if (!file.exists(plan_path)) return(data.frame(stage = stage, expected = 0L,
    completed = 0L, failed = 0L, remaining = 0L, status = "not_prepared"))
  plan <- app_read_csv(plan_path); ids <- plan[[spec[["id"]]]]
  dirs <- vapply(ids, function(id) app_joint_nonlinear_rhsf_worker_dir(scenario_root, stage, id),
    character(1L))
  completed <- vapply(dirs, function(path) file.exists(file.path(path, "DONE")) &&
    file.exists(file.path(path, "summary.csv")) &&
    file.exists(file.path(path, "artifact_manifest.csv")), logical(1L))
  failed <- vapply(dirs, function(path) file.exists(file.path(path, "FAILED")), logical(1L))
  data.frame(stage = stage, expected = length(ids), completed = sum(completed),
    failed = sum(failed), remaining = sum(!completed & !failed),
    status = if (all(completed)) "complete" else if (any(failed)) "failed" else "running",
    stringsAsFactors = FALSE)
}

app_joint_nonlinear_rhsf_collect <- function(scenario_root, stage) {
  health <- app_joint_nonlinear_rhsf_health(scenario_root, stage)
  app_joint_nonlinear_rhsf_require(health$remaining[[1L]] == 0L &&
    health$failed[[1L]] == 0L && health$completed[[1L]] == health$expected[[1L]],
    sprintf("%s workers are incomplete", toupper(stage)))
  spec <- app_joint_nonlinear_rhsf_stage_spec(stage)
  plan <- app_read_csv(file.path(scenario_root, spec[["plan"]]))
  app_bind_rows_fill(lapply(plan[[spec[["id"]]]], function(id) {
    app_read_csv(file.path(app_joint_nonlinear_rhsf_worker_dir(scenario_root, stage, id),
      "summary.csv"))
  }))
}

app_joint_nonlinear_rhsf_verify_source <- function(source_root, control_root, contract) {
  source_scenario <- app_joint_nonlinear_rhsf_source_scenario(source_root, contract)
  paths <- file.path(source_scenario, c("r3_final_manifest.csv", "r3_aggregate.csv",
    "r3_worker_plan.csv", "r2_oracle_final_manifest.csv"))
  app_joint_nonlinear_rhsf_require(all(file.exists(paths)), "frozen source evidence is incomplete")
  observed <- vapply(paths, app_sha256_file, character(1L))
  expected <- c(contract$r3_manifest_sha256, contract$r3_aggregate_sha256,
    contract$r3_plan_sha256, contract$oracle_manifest_sha256)
  app_joint_nonlinear_rhsf_require(identical(unname(observed), expected),
    "frozen source identity changed")
  r3_verified <- app_joint_shared_verify_manifest(source_scenario, paths[[1L]])
  oracle_verified <- app_joint_shared_verify_manifest(source_scenario, paths[[4L]])
  app_joint_nonlinear_rhsf_require(all(r3_verified$verified) && all(oracle_verified$verified),
    "source manifests do not verify")
  aggregate <- app_read_csv(paths[[2L]])
  eligible <- aggregate[app_as_bool_vec(aggregate$fit_capable), , drop = FALSE]
  app_joint_nonlinear_rhsf_require(nrow(eligible) == contract$candidate_count &&
    !anyDuplicated(eligible$candidate_id), "R3 fit-capable frontier changed")
  list(source_scenario = source_scenario, r3_aggregate = aggregate,
    r3_plan = app_read_csv(paths[[3L]]))
}

app_joint_nonlinear_rhsf_prepare_f1 <- function(root, source_root, control_root,
    scientific_root = getwd()) {
  contract <- app_joint_nonlinear_rhsf_read_contract(control_root)
  scenario_root <- app_joint_nonlinear_rhsf_scenario_root(root, contract)
  app_ensure_dir(scenario_root)
  observed <- trimws(system2("git", c("-C", scientific_root, "rev-parse", "HEAD"),
    stdout = TRUE)[[1L]])
  app_joint_nonlinear_rhsf_require(identical(observed, contract$scientific_head),
    "scientific scorer HEAD is not frozen")
  source <- app_joint_nonlinear_rhsf_verify_source(source_root, control_root, contract)
  existing <- file.path(scenario_root, "rhsf_f1_plan.sha256")
  if (file.exists(existing)) {
    app_joint_nonlinear_rhsf_verify_plan(scenario_root, "f1")
    return(invisible(app_read_csv(file.path(scenario_root, "rhsf_f1_preparation.csv"))))
  }
  eligible <- source$r3_aggregate[app_as_bool_vec(source$r3_aggregate$fit_capable), ,
    drop = FALSE]
  eligible <- eligible[order(as.integer(eligible$rank), eligible$candidate_id), , drop = FALSE]
  eligible$frontier_rank <- seq_len(nrow(eligible))
  contexts <- source$r3_plan[source$r3_plan$candidate_id %in% eligible$candidate_id &
    as.integer(source$r3_plan$reservoir_seed_offset) == contract$canonical_offset,
    , drop = FALSE]
  key <- paste(contexts$candidate_id, contexts$replicate_id,
    contexts$reservoir_seed_offset, sep = "::")
  app_joint_nonlinear_rhsf_require(nrow(contexts) == contract$candidate_count *
    contract$fixture_count && !anyDuplicated(key), "canonical R3 contexts are incomplete")
  contexts$r3_worker_id <- NULL
  contexts$frontier_rank <- eligible$frontier_rank[match(contexts$candidate_id,
    eligible$candidate_id)]
  plan <- app_bind_rows_fill(lapply(seq_along(contract$tau0), function(j) {
    out <- contexts
    out$rhs_tau0 <- contract$tau0[[j]]; out$rhs_tau0_index <- j
    out$rhs_zeta2_profile <- "learned"; out$rhs_zeta2_fixed <- NA_real_
    out$prior_mode <- "fixed_tau0"
    out$prior_spec_id <- sprintf("f1_a%02d_t%02d", out$frontier_rank, j)
    out
  }))
  plan <- plan[order(plan$frontier_rank, plan$rhs_tau0_index, plan$replicate_id),
    , drop = FALSE]
  plan$rhsf_f1_worker_id <- seq_len(nrow(plan))
  app_joint_nonlinear_rhsf_require(nrow(plan) == contract$f1_workers,
    "F1 worker cardinality failed")
  plan_files <- app_joint_nonlinear_rhsf_freeze_plan(scenario_root, "f1", plan)
  receipt <- data.frame(status = "NONLINEAR_RHS_FRONTIER_F1_FROZEN_NOT_LAUNCHED",
    architectures = contract$candidate_count, scales = length(contract$tau0),
    contexts_per_profile = contract$fixture_count, workers = nrow(plan),
    protected_rows_opened = FALSE, f2_launched = FALSE, article_updated = FALSE,
    stringsAsFactors = FALSE)
  files <- c(plan_files,
    frontier = app_write_csv(eligible, file.path(scenario_root, "rhsf_r3_frontier.csv")),
    receipt = app_write_csv(receipt, file.path(scenario_root, "rhsf_f1_preparation.csv")))
  manifest <- app_joint_shared_write_manifest(scenario_root, files,
    filename = "rhsf_f1_preparation_manifest.csv")
  verified <- app_joint_shared_verify_manifest(scenario_root, manifest)
  app_joint_nonlinear_rhsf_require(nrow(verified) == length(files) && all(verified$verified),
    "F1 preparation manifest failed")
  invisible(receipt)
}

app_joint_nonlinear_rhsf_plan_audit <- function(scenario_root, stage, contract) {
  app_joint_nonlinear_rhsf_verify_plan(scenario_root, stage)
  spec <- app_joint_nonlinear_rhsf_stage_spec(stage)
  plan <- app_read_csv(file.path(scenario_root, spec[["plan"]]))
  expected <- switch(stage, f1 = contract$f1_workers, f2 = contract$f2_workers,
    f3 = contract$f3_workers)
  expected_offsets <- switch(stage, f1 = contract$canonical_offset,
    f2 = setdiff(contract$seed_offsets, contract$canonical_offset),
    f3 = contract$seed_offsets)
  checks <- c(rows = nrow(plan) == expected,
    ids = identical(sort(as.integer(plan[[spec[["id"]]]])), seq_len(expected)),
    scenario = all(plan$scenario_id == contract$scenario_id),
    fixtures = length(unique(plan$replicate_id)) == contract$fixture_count,
    offsets = identical(sort(unique(as.integer(plan$reservoir_seed_offset))),
      sort(expected_offsets)),
    origins = all(plan$origin_indices == paste(contract$origins, collapse = ";")),
    no_protected_paths = !any(grepl("final|evaluation|arm_b", plan$fixture_path,
      ignore.case = TRUE)),
    finite_tau0 = all(is.finite(plan$rhs_tau0) & plan$rhs_tau0 > 0),
    unique_contexts = !anyDuplicated(paste(plan$prior_spec_id, plan$replicate_id,
      plan$reservoir_seed_offset, sep = "::")))
  if (stage == "f1") checks <- c(checks,
    architectures = length(unique(plan$candidate_id)) == contract$candidate_count,
    profiles = length(unique(plan$prior_spec_id)) == contract$candidate_count *
      length(contract$tau0), learned_slab = all(plan$rhs_zeta2_profile == "learned"))
  if (stage == "f2") checks <- c(checks,
    profiles = length(unique(plan$prior_spec_id)) == contract$f1_advance,
    architectures = length(unique(plan$candidate_id)) == contract$f1_advance,
    learned_slab = all(plan$rhs_zeta2_profile == "learned"))
  if (stage == "f3") checks <- c(checks,
    parents = length(unique(plan$parent_f2_profile_id)) == contract$f2_advance,
    profiles = length(unique(plan$prior_spec_id)) == contract$f2_advance *
      length(contract$zeta2), slabs = setequal(unique(plan$rhs_zeta2_profile),
      contract$zeta2))
  data.frame(check = names(checks), passed = unname(checks), stringsAsFactors = FALSE)
}

app_joint_nonlinear_rhsf_verify_closeout <- function(scenario_root, stage, status) {
  manifest <- file.path(scenario_root, sprintf("rhsf_%s_final_manifest.csv", stage))
  decision <- file.path(scenario_root, sprintf("rhsf_%s_decision.csv", stage))
  app_joint_nonlinear_rhsf_require(file.exists(manifest) && file.exists(decision),
    sprintf("%s closeout is incomplete", toupper(stage)))
  verified <- app_joint_shared_verify_manifest(scenario_root, manifest)
  row <- app_read_csv(decision)
  app_joint_nonlinear_rhsf_require(nrow(verified) > 0L && all(verified$verified) &&
    nrow(row) == 1L && identical(row$status[[1L]], status) &&
    as.integer(row$failed_workers[[1L]]) == 0L &&
    !app_as_bool_vec(row$protected_rows_opened)[[1L]] &&
    !app_as_bool_vec(row$article_updated)[[1L]],
    sprintf("%s decision does not authorize continuation", toupper(stage)))
  invisible(TRUE)
}

app_joint_nonlinear_rhsf_preflight <- function(root, source_root, control_root,
    stage = "f1", scientific_root = getwd()) {
  if (!stage %in% c("f1", "f2", "f3")) stop("Unsupported frontier stage.", call. = FALSE)
  contract <- app_joint_nonlinear_rhsf_read_contract(control_root)
  scenario_root <- app_joint_nonlinear_rhsf_scenario_root(root, contract)
  observed_head <- trimws(system2("git", c("-C", scientific_root, "rev-parse", "HEAD"),
    stdout = TRUE)[[1L]])
  observed_branch <- trimws(system2("git", c("-C", scientific_root,
    "branch", "--show-current"), stdout = TRUE)[[1L]])
  control_state <- app_joint_nonlinear_rhsf_control_state(control_root)
  app_joint_nonlinear_rhsf_require(identical(observed_head, contract$scientific_head) &&
    identical(observed_branch, contract$scientific_branch),
    "scientific scorer worktree is not frozen")
  app_joint_nonlinear_rhsf_require(identical(control_state$branch, contract$control_branch),
    "control worktree is not on the authorized branch")
  app_joint_nonlinear_rhsf_verify_source(source_root, control_root, contract)
  if (stage == "f2") app_joint_nonlinear_rhsf_verify_closeout(scenario_root, "f1",
    "F1_COMPLETE_F2_FROZEN_NOT_LAUNCHED")
  if (stage == "f3") app_joint_nonlinear_rhsf_verify_closeout(scenario_root, "f2",
    "F2_COMPLETE_F3_FROZEN_NOT_LAUNCHED")
  audit <- app_joint_nonlinear_rhsf_plan_audit(scenario_root, stage, contract)
  app_joint_nonlinear_rhsf_require(all(audit$passed),
    sprintf("%s plan audit failed", toupper(stage)))
  expected <- switch(stage, f1 = contract$f1_workers, f2 = contract$f2_workers,
    f3 = contract$f3_workers)
  data.frame(status = sprintf("NONLINEAR_RHS_FRONTIER_%s_PREFLIGHT_PASS",
    toupper(stage)), stage = stage, workers = expected,
    profiles = length(unique(app_read_csv(file.path(scenario_root,
      app_joint_nonlinear_rhsf_stage_spec(stage)[["plan"]]))$prior_spec_id)),
    protected_rows_opened = FALSE, scientific_head = contract$scientific_head,
    control_head = control_state$head, stringsAsFactors = FALSE)
}

app_joint_nonlinear_rhsf_worker_reusable <- function(directory, scientific_head,
    plan_sha256, control_head, control_module_sha256, control_branch) {
  if (!dir.exists(directory) || !file.exists(file.path(directory, "DONE")) ||
      !file.exists(file.path(directory, "summary.csv")) ||
      !file.exists(file.path(directory, "artifact_manifest.csv"))) return(FALSE)
  verified <- tryCatch(app_joint_shared_verify_manifest(directory,
    file.path(directory, "artifact_manifest.csv")), error = function(e) NULL)
  summary <- tryCatch(app_read_csv(file.path(directory, "summary.csv")),
    error = function(e) NULL)
  !is.null(verified) && nrow(verified) > 0L && all(verified$verified) &&
    !is.null(summary) && nrow(summary) == 1L &&
    identical(summary$source_git_head[[1L]], scientific_head) &&
    identical(summary$worker_plan_sha256[[1L]], plan_sha256) &&
    identical(summary$control_git_head[[1L]], control_head) &&
    identical(summary$control_module_sha256[[1L]], control_module_sha256) &&
    identical(summary$control_git_branch[[1L]], control_branch)
}

app_joint_nonlinear_rhsf_run_worker <- function(root, source_root, control_root, stage,
    worker_id) {
  contract <- app_joint_nonlinear_rhsf_read_contract(control_root)
  scenario_root <- app_joint_nonlinear_rhsf_scenario_root(root, contract)
  source_scenario <- app_joint_nonlinear_rhsf_source_scenario(source_root, contract)
  git_state <- app_joint_shared_git_state()
  control_state <- app_joint_nonlinear_rhsf_control_state(control_root)
  expected_head <- Sys.getenv("JOINT_NONLINEAR_RHSF_CONTROL_HEAD", unset = "")
  expected_branch <- Sys.getenv("JOINT_NONLINEAR_RHSF_CONTROL_BRANCH", unset = "")
  app_joint_nonlinear_rhsf_require(identical(git_state$head[[1L]], contract$scientific_head) &&
    identical(git_state$branch[[1L]], contract$scientific_branch),
    "worker scientific source is not frozen")
  app_joint_nonlinear_rhsf_require(nzchar(expected_head) && nzchar(expected_branch) &&
    identical(control_state$head, expected_head) &&
    identical(control_state$branch, expected_branch) &&
    identical(control_state$branch, contract$control_branch),
    "worker control identity is not explicitly pinned")
  app_joint_nonlinear_rhsf_verify_plan(scenario_root, stage)
  spec <- app_joint_nonlinear_rhsf_stage_spec(stage)
  plan <- app_read_csv(file.path(scenario_root, spec[["plan"]]))
  row <- plan[plan[[spec[["id"]]]] == as.integer(worker_id), , drop = FALSE]
  app_joint_nonlinear_rhsf_require(nrow(row) == 1L, "worker ID is not unique")
  plan_hash <- readLines(file.path(scenario_root,
    paste0("rhsf_", stage, "_plan.sha256")), warn = FALSE)[[1L]]
  out <- app_joint_nonlinear_rhsf_worker_dir(scenario_root, stage, worker_id)
  if (app_joint_nonlinear_rhsf_worker_reusable(out, contract$scientific_head, plan_hash,
      control_state$head, control_state$module_sha256, contract$control_branch)) {
    return(invisible(out))
  }
  tmp <- paste0(out, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE); app_ensure_dir(tmp)
  base <- app_joint_sw_read_contract(file.path(normalizePath(source_root, mustWork = TRUE),
    "stronger_window_base_contract.csv"))
  execution <- app_joint_aoa_read_execution_contract(file.path(source_scenario,
    "frozen_execution_contract.csv"))
  registry <- app_read_csv(file.path(source_scenario, "r2_oracle_registry.csv"))
  oracle_row <- registry[registry$replicate_id == row$replicate_id[[1L]], , drop = FALSE]
  app_joint_nonlinear_rhsf_require(nrow(oracle_row) == 1L &&
    file.exists(oracle_row$oracle_path[[1L]]) &&
    identical(app_sha256_file(oracle_row$oracle_path[[1L]]),
      oracle_row$oracle_sha256[[1L]]), "worker oracle identity failed")
  oracle <- readRDS(oracle_row$oracle_path[[1L]])
  fixture <- readRDS(row$fixture_path[[1L]])
  origins <- as.integer(strsplit(row$origin_indices[[1L]], ";", fixed = TRUE)[[1L]])
  started <- Sys.time()
  captured <- app_joint_sw_capture_warnings(function() {
    tryCatch(app_joint_nonlinear_rhsf_score(fixture, row, base, origins, execution,
      oracle, contract), error = identity)
  })
  warnings <- captured$warnings
  if (inherits(captured$value, "error")) {
    summary <- cbind(row, data.frame(status = "contract_disqualified",
      disqualification_reason = conditionMessage(captured$value),
      protected_rows_loaded = 0L, recursive_state_finite = FALSE,
      training_location_mae = NA_real_, training_location_rmse = NA_real_,
      horizon1_location_mae = NA_real_, recursive_location_mae = NA_real_,
      origin_marginal_dgp_integrated_acrps = NA_real_, realized_acrps = NA_real_,
      forecast_operator = "gaussian_posterior_predictive_mixture",
      location_functionals_finite = FALSE, hard_functional_pass = FALSE,
      convergence_review_only = TRUE, warning_count = length(warnings),
      warning_messages = paste(warnings, collapse = " | "),
      runtime_seconds_total = as.numeric(difftime(Sys.time(), started, units = "secs")),
      rhs_frontier_stage = stage, stringsAsFactors = FALSE))
    trace <- data.frame(); detail <- NULL
  } else {
    result <- captured$value
    summary <- cbind(result$summary, app_joint_pht4_location_metrics(result))
    summary$rhs_frontier_stage <- stage
    summary$convergence_review_only <- !isTRUE(app_as_bool_vec(summary$converged)[[1L]])
    summary$warning_count <- length(warnings)
    summary$warning_messages <- paste(warnings, collapse = " | ")
    summary$runtime_seconds_total <- as.numeric(difftime(Sys.time(), started, units = "secs"))
    summary$hard_functional_pass <-
      isTRUE(app_as_bool_vec(summary$location_functionals_finite)[[1L]]) &&
      isTRUE(app_as_bool_vec(summary$recursive_state_finite)[[1L]]) &&
      as.integer(summary$protected_rows_loaded[[1L]]) == 0L &&
      all(is.finite(c(summary$training_location_mae[[1L]],
        summary$horizon1_location_mae[[1L]], summary$recursive_location_mae[[1L]],
        summary$origin_marginal_dgp_integrated_acrps[[1L]],
        summary$realized_acrps[[1L]])))
    summary$disqualification_reason <- ""
    trace <- result$trace; detail <- result$detail
  }
  summary$source_git_head <- contract$scientific_head
  summary$source_git_branch <- git_state$branch[[1L]]
  summary$control_git_head <- control_state$head
  summary$control_git_branch <- control_state$branch
  summary$control_module_sha256 <- control_state$module_sha256
  summary$worker_plan_sha256 <- plan_hash
  summary$fixture_sha256 <- app_sha256_file(row$fixture_path[[1L]])
  summary$oracle_sha256 <- oracle_row$oracle_sha256[[1L]]
  summary$source_r3_manifest_sha256 <- contract$r3_manifest_sha256
  files <- c(summary = app_write_csv(summary, file.path(tmp, "summary.csv")),
    warnings = app_write_csv(data.frame(warning_index = seq_along(warnings),
      warning_message = as.character(warnings), stringsAsFactors = FALSE),
      file.path(tmp, "warnings.csv")))
  if (!is.null(detail)) files <- c(files,
    detail = app_write_csv(detail, file.path(tmp, "detail.csv")))
  if (nrow(trace)) files <- c(files,
    trace = app_write_csv(trace, file.path(tmp, "vb_trace.csv")))
  manifest <- app_joint_shared_write_manifest(tmp, files)
  verified <- app_joint_shared_verify_manifest(tmp, manifest)
  app_joint_nonlinear_rhsf_require(nrow(verified) == length(files) && all(verified$verified),
    "worker artifact manifest failed")
  writeLines("completed", file.path(tmp, "DONE"))
  if (dir.exists(out)) unlink(out, recursive = TRUE, force = TRUE)
  app_ensure_dir(dirname(out))
  if (!file.rename(tmp, out)) stop("Could not publish RHS frontier worker.", call. = FALSE)
  invisible(out)
}

app_joint_nonlinear_rhsf_validate_scores <- function(scores, scenario_root, stage,
    contract, control_state) {
  expected <- switch(stage, f1 = contract$f1_workers, f2 = contract$f2_workers,
    f3 = contract$f3_workers)
  spec <- app_joint_nonlinear_rhsf_stage_spec(stage)
  plan_hash <- readLines(file.path(scenario_root,
    paste0("rhsf_", stage, "_plan.sha256")), warn = FALSE)[[1L]]
  app_joint_nonlinear_rhsf_require(nrow(scores) == expected &&
    !anyDuplicated(scores[[spec[["id"]]]]) &&
    all(scores$source_git_head == contract$scientific_head) &&
    all(scores$control_git_head == control_state$head) &&
    all(scores$control_git_branch == contract$control_branch) &&
    all(scores$control_module_sha256 == control_state$module_sha256) &&
    all(scores$worker_plan_sha256 == plan_hash) &&
    all(scores$source_r3_manifest_sha256 == contract$r3_manifest_sha256) &&
    all(as.integer(scores$protected_rows_loaded) == 0L) &&
    all(scores$forecast_operator == "gaussian_posterior_predictive_mixture"),
    sprintf("%s terminal identity failed", toupper(stage)))
  invisible(plan_hash)
}

app_joint_nonlinear_rhsf_seed_summary <- function(scores) {
  groups <- split(scores, paste(scores$prior_spec_id, scores$reservoir_seed_offset,
    sep = "::"))
  app_bind_rows_fill(lapply(groups, function(x) {
    completed <- x$status == "completed" & app_as_bool_vec(x$hard_functional_pass)
    data.frame(prior_spec_id = x$prior_spec_id[[1L]],
      candidate_id = x$candidate_id[[1L]],
      reservoir_seed_offset = as.integer(x$reservoir_seed_offset[[1L]]),
      contexts = nrow(x), completed_contexts = sum(completed),
      score_mean = if (all(completed))
        mean(x$origin_marginal_dgp_integrated_acrps) else Inf,
      score_worst = if (all(completed))
        max(x$origin_marginal_dgp_integrated_acrps) else Inf,
      hard_functional_pass_all = all(completed), stringsAsFactors = FALSE)
  }))
}

app_joint_nonlinear_rhsf_matched_rules <- function(scores, source_root, source_scenario,
    contract) {
  r3 <- app_joint_aoa_collect(source_scenario, "r3")
  scientific <- app_joint_aoa_read_contract(file.path(normalizePath(source_root,
    mustWork = TRUE), "frozen_contract.csv"))
  limit <- function(reference, relative, absolute) reference +
    max(abs(reference) * relative, absolute)
  groups <- split(scores, scores$prior_spec_id)
  aggregate <- app_bind_rows_fill(lapply(groups, function(x) {
    completed <- x$status == "completed" & app_as_bool_vec(x$hard_functional_pass)
    context <- paste(x$replicate_id, x$reservoir_seed_offset, sep = "::")
    baseline <- r3[r3$candidate_id == x$candidate_id[[1L]], , drop = FALSE]
    baseline <- baseline[match(context, paste(baseline$replicate_id,
      baseline$reservoir_seed_offset, sep = "::")), , drop = FALSE]
    app_joint_nonlinear_rhsf_require(nrow(baseline) == nrow(x) &&
      !anyNA(baseline$candidate_id), "matched R3 baseline is incomplete")
    b_train_mean <- mean(baseline$training_location_mae)
    b_train_worst <- max(baseline$training_location_mae)
    b_h1_mean <- mean(baseline$horizon1_location_mae)
    b_h1_worst <- max(baseline$horizon1_location_mae)
    train_mean <- if (all(completed)) mean(x$training_location_mae) else Inf
    train_worst <- if (all(completed)) max(x$training_location_mae) else Inf
    h1_mean <- if (all(completed)) mean(x$horizon1_location_mae) else Inf
    h1_worst <- if (all(completed)) max(x$horizon1_location_mae) else Inf
    train_mean_limit <- limit(b_train_mean, scientific$median_relative_margin,
      scientific$median_absolute_margin)
    train_worst_limit <- limit(b_train_worst, scientific$median_relative_margin,
      scientific$median_absolute_margin)
    h1_mean_limit <- limit(b_h1_mean, scientific$horizon1_relative_margin,
      scientific$horizon1_absolute_margin)
    h1_worst_limit <- limit(b_h1_worst, scientific$horizon1_relative_margin,
      scientific$horizon1_absolute_margin)
    meta <- x[1L, intersect(c("scenario_id", "candidate_id", "structural_signature",
      "architecture_signature", "D", "n", "retained_state_budget", "response_lags",
      "alpha", "rho", "pi_w", "pi_in", "input_scale", "frontier_rank",
      "rhs_tau0", "rhs_tau0_index", "rhs_zeta2_profile", "rhs_zeta2_fixed",
      "prior_spec_id", "parent_f2_profile_id"), names(x)), drop = FALSE]
    cbind(meta, data.frame(contexts = nrow(x), completed_contexts = sum(completed),
      baseline_training_mae_mean = b_train_mean,
      baseline_training_mae_worst = b_train_worst,
      baseline_horizon1_mae_mean = b_h1_mean,
      baseline_horizon1_mae_worst = b_h1_worst,
      training_location_mae_mean = train_mean,
      training_location_mae_worst = train_worst,
      horizon1_location_mae_mean = h1_mean,
      horizon1_location_mae_worst = h1_worst,
      recursive_location_mae_mean = if (all(completed))
        mean(x$recursive_location_mae) else Inf,
      recursive_location_mae_worst = if (all(completed))
        max(x$recursive_location_mae) else Inf,
      origin_marginal_dgp_integrated_acrps_mean = if (all(completed))
        mean(x$origin_marginal_dgp_integrated_acrps) else Inf,
      origin_marginal_dgp_integrated_acrps_worst = if (all(completed))
        max(x$origin_marginal_dgp_integrated_acrps) else Inf,
      training_mean_limit = train_mean_limit, training_worst_limit = train_worst_limit,
      horizon1_mean_limit = h1_mean_limit, horizon1_worst_limit = h1_worst_limit,
      hard_functional_pass_all = all(completed),
      fit_capable = all(completed) && train_mean <= train_mean_limit &&
        train_worst <= train_worst_limit && h1_mean <= h1_mean_limit &&
        h1_worst <= h1_worst_limit,
      convergence_review_contexts = sum(app_as_bool_vec(x$convergence_review_only)),
      warning_count_sum = sum(as.integer(x$warning_count)), stringsAsFactors = FALSE))
  }))
  seeds <- app_joint_nonlinear_rhsf_seed_summary(scores)
  aggregate$seed_groups_complete <- vapply(aggregate$prior_spec_id, function(id) {
    x <- seeds[seeds$prior_spec_id == id, , drop = FALSE]
    all(app_as_bool_vec(x$hard_functional_pass_all))
  }, logical(1L))
  aggregate$seed_mean_range <- vapply(aggregate$prior_spec_id, function(id) {
    x <- seeds$score_mean[seeds$prior_spec_id == id]
    if (length(x) && all(is.finite(x))) diff(range(x)) else Inf
  }, numeric(1L))
  order_index <- order(!app_as_bool_vec(aggregate$fit_capable),
    aggregate$origin_marginal_dgp_integrated_acrps_mean,
    aggregate$origin_marginal_dgp_integrated_acrps_worst,
    aggregate$seed_mean_range, aggregate$training_location_mae_mean,
    aggregate$prior_spec_id)
  aggregate$rank <- match(seq_len(nrow(aggregate)), order_index)
  list(aggregate = aggregate, seed_summary = seeds)
}

app_joint_nonlinear_rhsf_write_closeout <- function(scenario_root, stage, files) {
  manifest <- app_joint_shared_write_manifest(scenario_root, files,
    filename = sprintf("rhsf_%s_final_manifest.csv", stage))
  verified <- app_joint_shared_verify_manifest(scenario_root, manifest)
  app_joint_nonlinear_rhsf_require(nrow(verified) == length(files) && all(verified$verified),
    sprintf("%s final manifest failed", toupper(stage)))
  app_write_csv(verified, file.path(scenario_root,
    sprintf("rhsf_%s_final_manifest_verification.csv", stage)))
  invisible(manifest)
}

app_joint_nonlinear_rhsf_finalize_f1 <- function(root, source_root, control_root,
    scientific_root = getwd()) {
  contract <- app_joint_nonlinear_rhsf_read_contract(control_root)
  scenario_root <- app_joint_nonlinear_rhsf_scenario_root(root, contract)
  source_scenario <- app_joint_nonlinear_rhsf_source_scenario(source_root, contract)
  preflight <- app_joint_nonlinear_rhsf_preflight(root, source_root, control_root, "f1",
    scientific_root)
  scores <- app_joint_nonlinear_rhsf_collect(scenario_root, "f1")
  state <- app_joint_nonlinear_rhsf_control_state(control_root)
  app_joint_nonlinear_rhsf_validate_scores(scores, scenario_root, "f1", contract, state)
  rules <- app_joint_nonlinear_rhsf_matched_rules(scores, source_root, source_scenario, contract)
  eligible <- rules$aggregate[app_as_bool_vec(rules$aggregate$fit_capable), , drop = FALSE]
  eligible <- eligible[order(eligible$rank), , drop = FALSE]
  winners <- app_bind_rows_fill(lapply(split(eligible, eligible$candidate_id), function(x) {
    x[order(x$rank), , drop = FALSE][1L, , drop = FALSE]
  }))
  winners <- winners[order(winners$rank), , drop = FALSE]
  app_joint_nonlinear_rhsf_require(nrow(winners) >= contract$f1_advance,
    "F1 produced too few architecture-diverse fit-capable finalists")
  selected <- head(winners, contract$f1_advance)
  source_plan <- app_read_csv(file.path(source_scenario, "r3_worker_plan.csv"))
  f2 <- app_bind_rows_fill(lapply(seq_len(nrow(selected)), function(i) {
    out <- source_plan[source_plan$candidate_id == selected$candidate_id[[i]] &
      as.integer(source_plan$reservoir_seed_offset) != contract$canonical_offset,
      , drop = FALSE]
    out$r3_worker_id <- NULL
    out$frontier_rank <- selected$frontier_rank[[i]]
    out$rhs_tau0 <- selected$rhs_tau0[[i]]
    out$rhs_tau0_index <- selected$rhs_tau0_index[[i]]
    out$rhs_zeta2_profile <- "learned"; out$rhs_zeta2_fixed <- NA_real_
    out$prior_mode <- "fixed_tau0"; out$prior_spec_id <- selected$prior_spec_id[[i]]
    out
  }))
  f2 <- f2[order(f2$prior_spec_id, f2$reservoir_seed_offset, f2$replicate_id),
    , drop = FALSE]
  f2$rhsf_f2_worker_id <- seq_len(nrow(f2))
  app_joint_nonlinear_rhsf_require(nrow(f2) == contract$f2_workers,
    "F2 worker cardinality failed")
  next_files <- app_joint_nonlinear_rhsf_freeze_plan(scenario_root, "f2", f2)
  decision <- data.frame(status = "F1_COMPLETE_F2_FROZEN_NOT_LAUNCHED",
    workers = nrow(scores), failed_workers = 0L,
    contract_disqualified_workers = sum(scores$status == "contract_disqualified"),
    fit_capable_profiles = nrow(eligible), fit_capable_architectures = nrow(winners),
    selected_profiles = nrow(selected), best_candidate_id = selected$candidate_id[[1L]],
    best_prior_spec_id = selected$prior_spec_id[[1L]],
    best_rhs_tau0 = selected$rhs_tau0[[1L]],
    best_score = selected$origin_marginal_dgp_integrated_acrps_mean[[1L]],
    f2_workers = nrow(f2), f2_launched = FALSE, protected_rows_opened = FALSE,
    article_updated = FALSE, scientific_head = contract$scientific_head,
    control_head = state$head, stringsAsFactors = FALSE)
  files <- c(scores = app_write_csv(scores, file.path(scenario_root, "rhsf_f1_scores.csv")),
    aggregate = app_write_csv(rules$aggregate, file.path(scenario_root,
      "rhsf_f1_aggregate.csv")), seeds = app_write_csv(rules$seed_summary,
      file.path(scenario_root, "rhsf_f1_seed_summary.csv")),
    winners = app_write_csv(winners, file.path(scenario_root,
      "rhsf_f1_architecture_winners.csv")), selected = app_write_csv(selected,
      file.path(scenario_root, "rhsf_f1_selected.csv")),
    decision = app_write_csv(decision, file.path(scenario_root, "rhsf_f1_decision.csv")),
    health = app_write_csv(app_joint_nonlinear_rhsf_health(scenario_root, "f1"),
      file.path(scenario_root, "rhsf_f1_health.csv")),
    preflight = app_write_csv(preflight, file.path(scenario_root,
      "rhsf_f1_preflight.csv")), next_files)
  app_joint_nonlinear_rhsf_write_closeout(scenario_root, "f1", files)
  decision
}

app_joint_nonlinear_rhsf_finalize_f2 <- function(root, source_root, control_root,
    scientific_root = getwd()) {
  contract <- app_joint_nonlinear_rhsf_read_contract(control_root)
  scenario_root <- app_joint_nonlinear_rhsf_scenario_root(root, contract)
  source_scenario <- app_joint_nonlinear_rhsf_source_scenario(source_root, contract)
  preflight <- app_joint_nonlinear_rhsf_preflight(root, source_root, control_root, "f2",
    scientific_root)
  f2_scores <- app_joint_nonlinear_rhsf_collect(scenario_root, "f2")
  state <- app_joint_nonlinear_rhsf_control_state(control_root)
  app_joint_nonlinear_rhsf_validate_scores(f2_scores, scenario_root, "f2", contract, state)
  selected_ids <- unique(f2_scores$prior_spec_id)
  f1_scores <- app_joint_nonlinear_rhsf_collect(scenario_root, "f1")
  f1_scores <- f1_scores[f1_scores$prior_spec_id %in% selected_ids, , drop = FALSE]
  scores <- app_bind_rows_fill(list(f1_scores, f2_scores))
  app_joint_nonlinear_rhsf_require(nrow(scores) == contract$f1_advance *
    contract$fixture_count * length(contract$seed_offsets),
    "F2 combined-context cardinality failed")
  rules <- app_joint_nonlinear_rhsf_matched_rules(scores, source_root, source_scenario, contract)
  eligible <- rules$aggregate[app_as_bool_vec(rules$aggregate$fit_capable), , drop = FALSE]
  eligible <- eligible[order(eligible$rank), , drop = FALSE]
  app_joint_nonlinear_rhsf_require(nrow(eligible) >= contract$f2_advance,
    "F2 produced too few robust fit-capable architecture-prior profiles")
  selected <- head(eligible, contract$f2_advance)
  source_plan <- app_read_csv(file.path(source_scenario, "r3_worker_plan.csv"))
  f3 <- app_bind_rows_fill(lapply(seq_len(nrow(selected)), function(i) {
    base <- source_plan[source_plan$candidate_id == selected$candidate_id[[i]], , drop = FALSE]
    base$r3_worker_id <- NULL
    app_bind_rows_fill(lapply(seq_along(contract$zeta2), function(j) {
      out <- base
      out$frontier_rank <- selected$frontier_rank[[i]]
      out$rhs_tau0 <- selected$rhs_tau0[[i]]
      out$rhs_tau0_index <- selected$rhs_tau0_index[[i]]
      out$parent_f2_profile_id <- selected$prior_spec_id[[i]]
      out$rhs_zeta2_profile <- contract$zeta2[[j]]
      out$rhs_zeta2_fixed <- suppressWarnings(as.numeric(contract$zeta2[[j]]))
      if (contract$zeta2[[j]] == "learned") out$rhs_zeta2_fixed <- NA_real_
      out$prior_mode <- "fixed_tau0"
      out$prior_spec_id <- sprintf("f3_p%02d_z%02d", i, j)
      out
    }))
  }))
  f3 <- f3[order(f3$parent_f2_profile_id, f3$rhs_zeta2_profile,
    f3$reservoir_seed_offset, f3$replicate_id), , drop = FALSE]
  f3$rhsf_f3_worker_id <- seq_len(nrow(f3))
  app_joint_nonlinear_rhsf_require(nrow(f3) == contract$f3_workers,
    "F3 worker cardinality failed")
  next_files <- app_joint_nonlinear_rhsf_freeze_plan(scenario_root, "f3", f3)
  decision <- data.frame(status = "F2_COMPLETE_F3_FROZEN_NOT_LAUNCHED",
    workers_new = nrow(f2_scores), workers_combined = nrow(scores), failed_workers = 0L,
    contract_disqualified_workers = sum(scores$status == "contract_disqualified"),
    fit_capable_profiles = nrow(eligible), selected_profiles = nrow(selected),
    best_candidate_id = selected$candidate_id[[1L]],
    best_prior_spec_id = selected$prior_spec_id[[1L]],
    best_rhs_tau0 = selected$rhs_tau0[[1L]],
    best_score = selected$origin_marginal_dgp_integrated_acrps_mean[[1L]],
    f3_workers = nrow(f3), f3_launched = FALSE, protected_rows_opened = FALSE,
    article_updated = FALSE, scientific_head = contract$scientific_head,
    control_head = state$head, stringsAsFactors = FALSE)
  files <- c(new_scores = app_write_csv(f2_scores, file.path(scenario_root,
      "rhsf_f2_new_scores.csv")), combined_scores = app_write_csv(scores,
      file.path(scenario_root, "rhsf_f2_combined_scores.csv")),
    aggregate = app_write_csv(rules$aggregate, file.path(scenario_root,
      "rhsf_f2_aggregate.csv")), seeds = app_write_csv(rules$seed_summary,
      file.path(scenario_root, "rhsf_f2_seed_summary.csv")),
    selected = app_write_csv(selected, file.path(scenario_root,
      "rhsf_f2_selected.csv")), decision = app_write_csv(decision,
      file.path(scenario_root, "rhsf_f2_decision.csv")),
    health = app_write_csv(app_joint_nonlinear_rhsf_health(scenario_root, "f2"),
      file.path(scenario_root, "rhsf_f2_health.csv")),
    preflight = app_write_csv(preflight, file.path(scenario_root,
      "rhsf_f2_preflight.csv")), next_files)
  app_joint_nonlinear_rhsf_write_closeout(scenario_root, "f2", files)
  decision
}

app_joint_nonlinear_rhsf_f3_contrasts <- function(scores) {
  parents <- unique(scores$parent_f2_profile_id)
  app_bind_rows_fill(lapply(parents, function(parent) {
    x <- scores[scores$parent_f2_profile_id == parent, , drop = FALSE]
    learned <- unique(x$prior_spec_id[x$rhs_zeta2_profile == "learned"])
    app_joint_nonlinear_rhsf_require(length(learned) == 1L,
      sprintf("F3 parent %s lacks a unique learned reference", parent))
    key <- c("replicate_id", "reservoir_seed_offset")
    reference <- x[x$prior_spec_id == learned,
      c(key, "origin_marginal_dgp_integrated_acrps"), drop = FALSE]
    names(reference)[[3L]] <- "reference_score"
    merged <- merge(x[, c("prior_spec_id", key,
      "origin_marginal_dgp_integrated_acrps"), drop = FALSE], reference,
      by = key, all.x = TRUE, sort = FALSE)
    merged$delta <- merged$origin_marginal_dgp_integrated_acrps -
      merged$reference_score
    out <- app_bind_rows_fill(lapply(split(merged, merged$prior_spec_id), function(z) {
      seed <- stats::aggregate(delta ~ reservoir_seed_offset, z, mean)
      data.frame(parent_f2_profile_id = parent,
        prior_spec_id = z$prior_spec_id[[1L]], reference_spec_id = learned,
        mean_delta = mean(z$delta), favorable_contexts = sum(z$delta < 0),
        contexts = nrow(z), favorable_seeds = sum(seed$delta < 0),
        seeds = nrow(seed), stringsAsFactors = FALSE)
    }))
    out
  }))
}

app_joint_nonlinear_rhsf_finalize_f3 <- function(root, source_root, control_root,
    scientific_root = getwd()) {
  contract <- app_joint_nonlinear_rhsf_read_contract(control_root)
  scenario_root <- app_joint_nonlinear_rhsf_scenario_root(root, contract)
  source_scenario <- app_joint_nonlinear_rhsf_source_scenario(source_root, contract)
  preflight <- app_joint_nonlinear_rhsf_preflight(root, source_root, control_root, "f3",
    scientific_root)
  scores <- app_joint_nonlinear_rhsf_collect(scenario_root, "f3")
  state <- app_joint_nonlinear_rhsf_control_state(control_root)
  app_joint_nonlinear_rhsf_validate_scores(scores, scenario_root, "f3", contract, state)
  rules <- app_joint_nonlinear_rhsf_matched_rules(scores, source_root, source_scenario, contract)
  contrasts <- app_joint_nonlinear_rhsf_f3_contrasts(scores)
  aggregate <- rules$aggregate
  index <- match(aggregate$prior_spec_id, contrasts$prior_spec_id)
  app_joint_nonlinear_rhsf_require(!anyNA(index), "F3 contrasts are incomplete")
  aggregate$matched_reference_spec_id <- contrasts$reference_spec_id[index]
  aggregate$matched_mean_delta <- contrasts$mean_delta[index]
  aggregate$matched_favorable_contexts <- contrasts$favorable_contexts[index]
  aggregate$matched_favorable_seeds <- contrasts$favorable_seeds[index]
  aggregate$selection_supported <- app_as_bool_vec(aggregate$fit_capable) &
    (aggregate$rhs_zeta2_profile == "learned" |
      (aggregate$matched_mean_delta < -contract$score_tolerance &
        aggregate$matched_favorable_contexts >= contract$minimum_favorable_contexts &
        aggregate$matched_favorable_seeds >= contract$minimum_favorable_seeds))
  parent_winners <- app_bind_rows_fill(lapply(split(aggregate,
    aggregate$parent_f2_profile_id), function(x) {
    supported <- x[app_as_bool_vec(x$selection_supported), , drop = FALSE]
    app_joint_nonlinear_rhsf_require(nrow(supported) > 0L,
      sprintf("F3 parent %s has no supported fit-capable profile",
        x$parent_f2_profile_id[[1L]]))
    supported <- supported[order(supported$origin_marginal_dgp_integrated_acrps_mean,
      supported$origin_marginal_dgp_integrated_acrps_worst,
      supported$prior_spec_id), , drop = FALSE]
    supported[1L, , drop = FALSE]
  }))
  parent_winners <- parent_winners[order(
    parent_winners$origin_marginal_dgp_integrated_acrps_mean,
    parent_winners$origin_marginal_dgp_integrated_acrps_worst,
    parent_winners$prior_spec_id), , drop = FALSE]
  app_joint_nonlinear_rhsf_require(nrow(parent_winners) >= contract$f3_advance,
    "F3 produced too few parent winners")
  selected <- head(parent_winners, contract$f3_advance)
  f3_plan <- app_read_csv(file.path(scenario_root, "rhsf_f3_worker_plan.csv"))
  m1 <- app_bind_rows_fill(lapply(seq_len(nrow(selected)), function(i) {
    base <- f3_plan[f3_plan$prior_spec_id == selected$prior_spec_id[[i]], , drop = FALSE]
    base$rhsf_f3_worker_id <- NULL
    app_bind_rows_fill(lapply(seq_along(contract$al_multipliers), function(j) {
      out <- base
      out$h2_prior_spec_id <- selected$prior_spec_id[[i]]
      out$normal_rhs_tau0 <- as.numeric(out$rhs_tau0)
      out$al_tau0_multiplier <- contract$al_multipliers[[j]]
      out$rhs_tau0 <- out$normal_rhs_tau0 * out$al_tau0_multiplier
      out$quantile_spec_id <- sprintf("m1_rank%02d_scale%02d", i, j)
      out
    }))
  }))
  m1 <- m1[order(m1$h2_prior_spec_id, m1$al_tau0_multiplier,
    m1$reservoir_seed_offset, m1$replicate_id), , drop = FALSE]
  m1$m1_worker_id <- seq_len(nrow(m1))
  app_joint_nonlinear_rhsf_require(nrow(m1) == contract$m1_workers,
    "M1 worker cardinality failed")
  next_files <- app_joint_nonlinear_rhsf_freeze_plan(scenario_root, "m1", m1)
  best <- selected[1L, , drop = FALSE]
  decision <- data.frame(status = "F3_COMPLETE_M1_FROZEN_NOT_LAUNCHED",
    workers = nrow(scores), failed_workers = 0L,
    contract_disqualified_workers = sum(scores$status == "contract_disqualified"),
    fit_capable_profiles = sum(app_as_bool_vec(aggregate$fit_capable)),
    supported_profiles = sum(app_as_bool_vec(aggregate$selection_supported)),
    parent_winners = nrow(parent_winners), m1_profiles = nrow(selected),
    selected_candidate_id = best$candidate_id[[1L]],
    selected_prior_spec_id = best$prior_spec_id[[1L]],
    selected_rhs_tau0 = best$rhs_tau0[[1L]],
    selected_rhs_zeta2_profile = best$rhs_zeta2_profile[[1L]],
    selected_score = best$origin_marginal_dgp_integrated_acrps_mean[[1L]],
    m1_workers = nrow(m1), m1_launched = FALSE, protected_rows_opened = FALSE,
    article_updated = FALSE, scientific_head = contract$scientific_head,
    control_head = state$head, stringsAsFactors = FALSE)
  files <- c(scores = app_write_csv(scores, file.path(scenario_root,
      "rhsf_f3_scores.csv")), aggregate = app_write_csv(aggregate,
      file.path(scenario_root, "rhsf_f3_aggregate.csv")),
    seeds = app_write_csv(rules$seed_summary, file.path(scenario_root,
      "rhsf_f3_seed_summary.csv")), contrasts = app_write_csv(contrasts,
      file.path(scenario_root, "rhsf_f3_reference_contrasts.csv")),
    parent_winners = app_write_csv(parent_winners, file.path(scenario_root,
      "rhsf_f3_parent_winners.csv")), selected = app_write_csv(selected,
      file.path(scenario_root, "rhsf_f3_selected.csv")),
    decision = app_write_csv(decision, file.path(scenario_root,
      "rhsf_f3_decision.csv")), health = app_write_csv(
      app_joint_nonlinear_rhsf_health(scenario_root, "f3"), file.path(scenario_root,
        "rhsf_f3_health.csv")), preflight = app_write_csv(preflight,
      file.path(scenario_root, "rhsf_f3_preflight.csv")), next_files)
  app_joint_nonlinear_rhsf_write_closeout(scenario_root, "f3", files)
  decision
}

app_joint_nonlinear_rhsf_finalize <- function(root, source_root, control_root, stage,
    scientific_root = getwd()) {
  switch(as.character(stage),
    f1 = app_joint_nonlinear_rhsf_finalize_f1(root, source_root, control_root,
      scientific_root),
    f2 = app_joint_nonlinear_rhsf_finalize_f2(root, source_root, control_root,
      scientific_root),
    f3 = app_joint_nonlinear_rhsf_finalize_f3(root, source_root, control_root,
      scientific_root),
    stop("Unsupported RHS frontier finalizer stage.", call. = FALSE))
}
