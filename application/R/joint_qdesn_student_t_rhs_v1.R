# Operator-aligned normal-RHS calibration after student-t location-scale R3.

app_joint_student_t_rhs_contract_path <- function(control_root = app_path()) file.path(
  control_root, "application", "config", "joint_qdesn_student_t_rhs_v1_execution.csv")

app_joint_student_t_rhs_require <- function(ok, message) {
  if (!isTRUE(ok)) stop(paste("JOINT_STUDENT_T_RHS:", message), call. = FALSE)
}

app_joint_student_t_rhs_read_contract <- function(control_root = app_path()) {
  table <- app_read_csv(app_joint_student_t_rhs_contract_path(control_root))
  app_check_required_columns(table, c("section", "name", "value", "type", "description"),
    "student-t RHS contract")
  if (anyDuplicated(table$name)) stop("Student-t RHS contract fields are duplicated.",
    call. = FALSE)
  value <- function(name) {
    row <- table[table$name == name, , drop = FALSE]
    if (nrow(row) != 1L) stop(sprintf("Student-t RHS field '%s' is not unique.", name),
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
    r3_decision_sha256 = value("required_r3_decision_sha256"),
    r3_selected_sha256 = value("required_r3_selected_sha256"),
    r2_oracle_manifest_sha256 = value("required_r2_oracle_manifest_sha256"),
    selected_id = value("selected_candidate_id"),
    authority_id = value("historical_authority_id"),
    incumbent_id = value("r2_incumbent_id"),
    fixture_count = as.integer(value("fixture_count")),
    reservoir_seed_offsets = intvec("reservoir_seed_offsets"),
    origins = intvec("calibration_origins"), tau0 = numvec("rhs_tau0_values"),
    zeta2 = chrvec("rhs_zeta2_values"),
    al_multipliers = numvec("al_scale_multipliers"),
    h1_workers = as.integer(value("h1_worker_count")),
    h1_advance = as.integer(value("h1_advance_count")),
    h2_workers = as.integer(value("h2_worker_count")),
    h2_advance = as.integer(value("h2_advance_count")),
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
  valid <- identical(out$version, "joint_qdesn_student_t_rhs_v1") &&
    out$fixture_count == 3L && identical(out$reservoir_seed_offsets, c(0L, 101L, 202L)) &&
    identical(out$origins, 1:10) && length(out$tau0) == 12L &&
    length(out$zeta2) == 8L && length(out$al_multipliers) == 8L &&
    out$h1_workers == length(out$tau0) * out$fixture_count *
      length(out$reservoir_seed_offsets) &&
    out$h2_workers == out$h1_advance * length(out$zeta2) * out$fixture_count *
      length(out$reservoir_seed_offsets) &&
    out$m1_workers == out$h2_advance * length(out$al_multipliers) *
      out$fixture_count * length(out$reservoir_seed_offsets) &&
    out$rhs_max_iter == 500L && out$rhs_tolerance == 0.001
  if (!valid) stop("Student-t RHS contract is malformed.", call. = FALSE)
  out
}

app_joint_student_t_rhs_control_state <- function(control_root) {
  git <- function(...) {
    out <- system2("git", c("-C", control_root, ...), stdout = TRUE, stderr = TRUE)
    if (!length(out) || !is.null(attr(out, "status"))) {
      stop("Could not read the student-t RHS control Git state.", call. = FALSE)
    }
    trimws(out[[1L]])
  }
  list(head = git("rev-parse", "HEAD"), branch = git("branch", "--show-current"),
    module_sha256 = app_sha256_file(file.path(control_root, "application", "R",
      "joint_qdesn_student_t_rhs_v1.R")))
}

app_joint_student_t_rhs_verify_r3 <- function(scenario_root, contract) {
  require <- app_joint_student_t_rhs_require
  paths <- file.path(scenario_root, c("r3_final_manifest.csv", "r3_decision.csv",
    "r3_selected_architecture.csv", "r2_oracle_final_manifest.csv"))
  require(all(file.exists(paths)), "R3 or oracle closeout is incomplete")
  require(identical(app_sha256_file(paths[[1L]]), contract$r3_manifest_sha256) &&
    identical(app_sha256_file(paths[[2L]]), contract$r3_decision_sha256) &&
    identical(app_sha256_file(paths[[3L]]), contract$r3_selected_sha256) &&
    identical(app_sha256_file(paths[[4L]]), contract$r2_oracle_manifest_sha256),
    "R3 or oracle identity changed")
  r3_verified <- app_joint_shared_verify_manifest(scenario_root, paths[[1L]])
  oracle_verified <- app_joint_shared_verify_manifest(scenario_root, paths[[4L]])
  require(nrow(r3_verified) > 0L && all(r3_verified$verified) &&
    nrow(oracle_verified) > 0L && all(oracle_verified$verified),
    "R3 or oracle manifest does not verify")
  decision <- app_read_csv(paths[[2L]])
  selected <- app_read_csv(paths[[3L]])
  require(nrow(decision) == 1L && nrow(selected) == 1L &&
    identical(decision$status[[1L]],
      "R3_COMPLETE_ARCHITECTURE_SELECTED_DOWNSTREAM_NOT_LAUNCHED") &&
    as.integer(decision$terminal_workers[[1L]]) == 576L &&
    as.integer(decision$failed_workers[[1L]]) == 0L &&
    as.integer(decision$contract_disqualified_workers[[1L]]) == 0L &&
    identical(decision$selected_candidate_id[[1L]], contract$selected_id) &&
    identical(selected$candidate_id[[1L]], contract$selected_id) &&
    isTRUE(app_as_bool_vec(selected$fit_capable)[[1L]]) &&
    !app_as_bool_vec(decision$protected_rows_opened)[[1L]] &&
    !app_as_bool_vec(decision$article_updated)[[1L]],
    "R3 decision does not authorize RHS calibration")
  invisible(TRUE)
}

app_joint_student_t_rhs_verify_h1_closeout <- function(scenario_root) {
  require <- app_joint_student_t_rhs_require
  paths <- file.path(scenario_root, c("h1_final_manifest.csv", "h1_decision.csv",
    "h2_worker_plan.csv", "h2_plan.sha256"))
  require(all(file.exists(paths)), "H1 closeout or frozen H2 plan is incomplete")
  verified <- app_joint_shared_verify_manifest(scenario_root, paths[[1L]])
  require(nrow(verified) > 0L && all(verified$verified),
    "H1 final manifest does not verify")
  decision <- app_read_csv(paths[[2L]])
  require(nrow(decision) == 1L &&
    identical(decision$status[[1L]], "H1_COMPLETE_H2_FROZEN_NOT_LAUNCHED") &&
    as.integer(decision$failed_workers[[1L]]) == 0L &&
    !app_as_bool_vec(decision$h2_launched)[[1L]] &&
    !app_as_bool_vec(decision$protected_rows_opened)[[1L]] &&
    !app_as_bool_vec(decision$article_updated)[[1L]],
    "H1 decision does not authorize H2")
  app_joint_aoa_verify_plan(scenario_root, "h2")
  invisible(TRUE)
}

app_joint_student_t_rhs_worker_reusable <- function(directory, scientific_head,
    plan_sha256, control_head, control_module_sha256, control_branch) {
  if (!app_joint_aoa_worker_reusable(directory, scientific_head, plan_sha256)) {
    return(FALSE)
  }
  summary <- tryCatch(app_read_csv(file.path(directory, "summary.csv")),
    error = function(e) NULL)
  !is.null(summary) && nrow(summary) == 1L &&
    "control_git_head" %in% names(summary) &&
    "control_module_sha256" %in% names(summary) &&
    "control_git_branch" %in% names(summary) &&
    identical(summary$control_git_head[[1L]], control_head) &&
    identical(summary$control_module_sha256[[1L]], control_module_sha256) &&
    identical(summary$control_git_branch[[1L]], control_branch)
}

app_joint_student_t_rhs_prepare_h1 <- function(root, control_root,
    scientific_root = getwd()) {
  contract <- app_joint_student_t_rhs_read_contract(control_root)
  scenario_root <- app_joint_aoa_scenario_root(root, contract$scenario_id)
  observed <- system2("git", c("-C", scientific_root, "rev-parse", "HEAD"),
    stdout = TRUE)
  app_joint_student_t_rhs_require(identical(trimws(observed[[1L]]),
    contract$scientific_head), "scientific scorer HEAD is not frozen")
  app_joint_student_t_rhs_verify_r3(scenario_root, contract)
  existing <- file.path(scenario_root, "h1_plan.sha256")
  if (file.exists(existing)) {
    app_joint_aoa_verify_plan(scenario_root, "h1")
    return(invisible(app_read_csv(file.path(scenario_root, "rhs_h1_preparation.csv"))))
  }
  r3_plan <- app_read_csv(file.path(scenario_root, "r3_worker_plan.csv"))
  contexts <- r3_plan[r3_plan$candidate_id == contract$selected_id, , drop = FALSE]
  key <- paste(contexts$replicate_id, contexts$reservoir_seed_offset, sep = "::")
  app_joint_student_t_rhs_require(nrow(contexts) == contract$fixture_count *
    length(contract$reservoir_seed_offsets) && !anyDuplicated(key),
    "selected R3 contexts are incomplete")
  contexts$r3_worker_id <- NULL
  profiles <- data.frame(rhs_tau0 = contract$tau0,
    rhs_tau0_index = seq_along(contract$tau0),
    prior_spec_id = sprintf("h1_tau_%02d", seq_along(contract$tau0)),
    stringsAsFactors = FALSE)
  plan <- app_bind_rows_fill(lapply(seq_len(nrow(profiles)), function(i) {
    out <- contexts
    out$rhs_tau0 <- profiles$rhs_tau0[[i]]
    out$rhs_tau0_index <- profiles$rhs_tau0_index[[i]]
    out$prior_spec_id <- profiles$prior_spec_id[[i]]
    out$rhs_zeta2_profile <- "learned"
    out$rhs_zeta2_fixed <- NA_real_
    out$prior_mode <- "fixed_tau0"
    out
  }))
  plan <- plan[order(plan$rhs_tau0_index, plan$reservoir_seed_offset,
    plan$replicate_id), , drop = FALSE]
  plan$h1_worker_id <- seq_len(nrow(plan))
  app_joint_student_t_rhs_require(nrow(plan) == contract$h1_workers,
    "H1 worker cardinality failed")
  plan_files <- app_joint_aoa_freeze_plan(scenario_root, "h1", plan)
  receipt <- data.frame(status = "STUDENT_T_RHS_H1_FROZEN_NOT_LAUNCHED",
    selected_candidate_id = contract$selected_id, contexts = nrow(contexts),
    tau0_profiles = nrow(profiles), workers = nrow(plan), protected_rows_opened = FALSE,
    h2_launched = FALSE, article_updated = FALSE, stringsAsFactors = FALSE)
  receipt_path <- app_write_csv(receipt, file.path(scenario_root,
    "rhs_h1_preparation.csv"))
  manifest <- app_joint_shared_write_manifest(scenario_root,
    c(plan_files, receipt = receipt_path), filename = "rhs_h1_preparation_manifest.csv")
  verified <- app_joint_shared_verify_manifest(scenario_root, manifest)
  app_joint_student_t_rhs_require(nrow(verified) == 3L && all(verified$verified),
    "H1 preparation manifest failed")
  invisible(receipt)
}

app_joint_student_t_rhs_plan_audit <- function(scenario_root, stage, contract) {
  app_joint_aoa_verify_plan(scenario_root, stage)
  spec <- app_joint_aoa_stage_spec(stage)
  plan <- app_read_csv(file.path(scenario_root, spec[["plan"]]))
  expected <- if (stage == "h1") contract$h1_workers else contract$h2_workers
  context <- paste(plan$replicate_id, plan$reservoir_seed_offset, sep = "::")
  profiles <- unique(plan$prior_spec_id)
  checks <- c(rows = nrow(plan) == expected,
    ids = identical(sort(as.integer(plan[[spec[["id"]]]])), seq_len(expected)),
    selected_architecture = all(plan$candidate_id == contract$selected_id),
    fixtures = length(unique(plan$replicate_id)) == contract$fixture_count,
    offsets = identical(sort(unique(as.integer(plan$reservoir_seed_offset))),
      contract$reservoir_seed_offsets),
    contexts_per_profile = all(table(plan$prior_spec_id) ==
      contract$fixture_count * length(contract$reservoir_seed_offsets)),
    contexts_unique = !anyDuplicated(paste(plan$prior_spec_id, context, sep = "::")),
    origins = all(plan$origin_indices == paste(contract$origins, collapse = ";")),
    no_protected_paths = !any(grepl("final|evaluation|arm_b", plan$fixture_path,
      ignore.case = TRUE)),
    finite_tau0 = all(is.finite(plan$rhs_tau0) & plan$rhs_tau0 > 0))
  if (stage == "h1") {
    checks <- c(checks,
      profiles = length(profiles) == length(contract$tau0),
      tau0 = identical(sort(unique(as.numeric(plan$rhs_tau0))),
        sort(contract$tau0)),
      learned_slab = all(plan$rhs_zeta2_profile == "learned"))
  } else {
    checks <- c(checks,
      profiles = length(profiles) == contract$h1_advance * length(contract$zeta2),
      parent_profiles = length(unique(plan$h1_prior_spec_id)) == contract$h1_advance,
      slabs = setequal(unique(plan$rhs_zeta2_profile), contract$zeta2))
  }
  data.frame(check = names(checks), passed = unname(checks), stringsAsFactors = FALSE)
}

app_joint_student_t_rhs_preflight <- function(root, control_root, stage = "h1",
    scientific_root = getwd()) {
  contract <- app_joint_student_t_rhs_read_contract(control_root)
  scenario_root <- app_joint_aoa_scenario_root(root, contract$scenario_id)
  observed_head <- trimws(system2("git", c("-C", scientific_root, "rev-parse", "HEAD"),
    stdout = TRUE)[[1L]])
  observed_branch <- trimws(system2("git", c("-C", scientific_root,
    "branch", "--show-current"), stdout = TRUE)[[1L]])
  app_joint_student_t_rhs_require(identical(observed_head, contract$scientific_head) &&
    identical(observed_branch, contract$scientific_branch),
    "scientific scorer worktree is not frozen")
  app_joint_student_t_rhs_verify_r3(scenario_root, contract)
  if (stage == "h2") app_joint_student_t_rhs_verify_h1_closeout(scenario_root)
  audit <- app_joint_student_t_rhs_plan_audit(scenario_root, stage, contract)
  app_joint_student_t_rhs_require(all(audit$passed),
    sprintf("%s plan audit failed", toupper(stage)))
  app_joint_aoa_r3_verify_oracles(scenario_root, contract)
  data.frame(status = sprintf("STUDENT_T_RHS_%s_PREFLIGHT_PASS", toupper(stage)),
    stage = stage, workers = if (stage == "h1") contract$h1_workers else contract$h2_workers,
    profiles = if (stage == "h1") length(contract$tau0) else
      contract$h1_advance * length(contract$zeta2),
    fixtures = contract$fixture_count,
    reservoir_seeds = length(contract$reservoir_seed_offsets),
    origins = length(contract$origins), selected_candidate_id = contract$selected_id,
    protected_rows_opened = FALSE, scientific_head = contract$scientific_head,
    stringsAsFactors = FALSE)
}

app_joint_student_t_rhs_score <- function(fixture, candidate, base_contract,
    origin_indices, execution, oracle, contract) {
  total_started <- proc.time()[[3L]]
  design_started <- proc.time()[[3L]]
  design <- app_joint_pure_build_design(fixture, candidate, base_contract, selector = TRUE)
  design_seconds <- proc.time()[[3L]] - design_started
  tr <- design$train_local
  app_joint_student_t_rhs_require(ncol(design$X) - 1L <=
    base_contract$ordinary_promotion_dimension,
    "selected architecture exceeds the frozen joint-backend ceiling")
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
  app_joint_student_t_rhs_require(identical(oracle$forecast_map, map),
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

app_joint_student_t_rhs_run_worker <- function(root, control_root, stage, worker_id) {
  if (!stage %in% c("h1", "h2")) stop("Unsupported student-t RHS stage.", call. = FALSE)
  contract <- app_joint_student_t_rhs_read_contract(control_root)
  scenario_root <- app_joint_aoa_scenario_root(root, contract$scenario_id)
  git_state <- app_joint_shared_git_state()
  app_joint_student_t_rhs_require(identical(git_state$head[[1L]], contract$scientific_head) &&
    identical(git_state$branch[[1L]], contract$scientific_branch),
    "worker is not running from the frozen scientific source")
  control_state <- app_joint_student_t_rhs_control_state(control_root)
  expected_control_head <- Sys.getenv("JOINT_STUDENT_T_RHS_CONTROL_HEAD", unset = "")
  expected_control_branch <- Sys.getenv("JOINT_STUDENT_T_RHS_CONTROL_BRANCH", unset = "")
  app_joint_student_t_rhs_require(nzchar(expected_control_head) &&
    nzchar(expected_control_branch) &&
    identical(control_state$head, expected_control_head) &&
    identical(control_state$branch, expected_control_branch) &&
    identical(control_state$branch, contract$control_branch),
    "worker control commit is not explicitly pinned")
  app_joint_aoa_verify_plan(scenario_root, stage)
  spec <- app_joint_aoa_stage_spec(stage)
  plan <- app_read_csv(file.path(scenario_root, spec[["plan"]]))
  row <- plan[plan[[spec[["id"]]]] == as.integer(worker_id), , drop = FALSE]
  app_joint_student_t_rhs_require(nrow(row) == 1L, "worker ID is not unique")
  out <- app_joint_aoa_worker_dir(scenario_root, stage, worker_id)
  plan_hash <- readLines(file.path(scenario_root, paste0(stage, "_plan.sha256")),
    warn = FALSE)[[1L]]
  if (app_joint_student_t_rhs_worker_reusable(out, contract$scientific_head,
      plan_hash, control_state$head, control_state$module_sha256,
      contract$control_branch)) {
    return(invisible(out))
  }
  tmp <- paste0(out, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE); app_ensure_dir(tmp)
  campaign_root <- app_joint_aoa_campaign_root(scenario_root)
  base <- app_joint_sw_read_contract(file.path(campaign_root,
    "stronger_window_base_contract.csv"))
  execution <- app_joint_aoa_read_execution_contract(file.path(scenario_root,
    "frozen_execution_contract.csv"))
  oracle_registry <- app_read_csv(file.path(scenario_root, "r2_oracle_registry.csv"))
  oracle_row <- oracle_registry[oracle_registry$replicate_id == row$replicate_id[[1L]],
    , drop = FALSE]
  app_joint_student_t_rhs_require(nrow(oracle_row) == 1L &&
    file.exists(oracle_row$oracle_path[[1L]]) &&
    identical(app_sha256_file(oracle_row$oracle_path[[1L]]),
      oracle_row$oracle_sha256[[1L]]), "worker oracle identity failed")
  oracle <- readRDS(oracle_row$oracle_path[[1L]])
  fixture <- readRDS(row$fixture_path[[1L]])
  origins <- as.integer(strsplit(row$origin_indices[[1L]], ";", fixed = TRUE)[[1L]])
  started <- Sys.time()
  captured <- app_joint_sw_capture_warnings(function() {
    tryCatch(app_joint_student_t_rhs_score(fixture, row, base, origins,
      execution, oracle, contract), error = identity)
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
      aoa_stage = stage, stringsAsFactors = FALSE))
    trace <- data.frame()
    detail <- NULL
  } else {
    result <- captured$value
    summary <- cbind(result$summary, app_joint_pht4_location_metrics(result))
    summary$aoa_stage <- stage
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
    trace <- result$trace
    detail <- result$detail
  }
  summary$source_git_head <- contract$scientific_head
  summary$source_git_branch <- git_state$branch[[1L]]
  summary$control_git_head <- control_state$head
  summary$control_git_branch <- control_state$branch
  summary$control_module_sha256 <- control_state$module_sha256
  summary$worker_plan_sha256 <- plan_hash
  summary$fixture_sha256 <- app_sha256_file(row$fixture_path[[1L]])
  summary$oracle_sha256 <- oracle_row$oracle_sha256[[1L]]
  summary$r2_oracle_manifest_sha256 <- contract$r2_oracle_manifest_sha256
  files <- c(summary = app_write_csv(summary, file.path(tmp, "summary.csv")),
    warnings = app_write_csv(data.frame(warning_index = seq_along(warnings),
      warning_message = as.character(warnings), stringsAsFactors = FALSE),
      file.path(tmp, "warnings.csv")))
  if (!is.null(detail)) {
    files <- c(files, detail = app_write_csv(detail, file.path(tmp, "detail.csv")))
  }
  if (nrow(trace)) {
    files <- c(files, trace = app_write_csv(trace, file.path(tmp, "vb_trace.csv")))
  }
  app_joint_shared_write_manifest(tmp, files)
  verified <- app_joint_shared_verify_manifest(tmp, file.path(tmp, "artifact_manifest.csv"))
  app_joint_student_t_rhs_require(nrow(verified) == length(files) && all(verified$verified),
    "worker artifact manifest failed")
  writeLines("completed", file.path(tmp, "DONE"))
  if (dir.exists(out)) unlink(out, recursive = TRUE, force = TRUE)
  app_ensure_dir(dirname(out))
  if (!file.rename(tmp, out)) stop("Could not publish student-t RHS worker.", call. = FALSE)
  invisible(out)
}

app_joint_student_t_rhs_seed_summary <- function(scores) {
  groups <- split(scores, paste(scores$prior_spec_id, scores$reservoir_seed_offset,
    sep = "::"))
  app_bind_rows_fill(lapply(groups, function(x) {
    completed <- x$status == "completed" & app_as_bool_vec(x$hard_functional_pass)
    data.frame(prior_spec_id = x$prior_spec_id[[1L]],
      rhs_tau0 = as.numeric(x$rhs_tau0[[1L]]),
      rhs_zeta2_profile = x$rhs_zeta2_profile[[1L]],
      reservoir_seed_offset = as.integer(x$reservoir_seed_offset[[1L]]),
      contexts = nrow(x), completed_contexts = sum(completed),
      score_mean = if (all(completed))
        mean(x$origin_marginal_dgp_integrated_acrps) else Inf,
      score_worst = if (all(completed))
        max(x$origin_marginal_dgp_integrated_acrps) else Inf,
      training_mae_mean = if (all(completed)) mean(x$training_location_mae) else Inf,
      horizon1_mae_mean = if (all(completed)) mean(x$horizon1_location_mae) else Inf,
      recursive_mae_mean = if (all(completed)) mean(x$recursive_location_mae) else Inf,
      hard_functional_pass_all = all(completed), stringsAsFactors = FALSE)
  }))
}

app_joint_student_t_rhs_apply_rules <- function(scores, scenario_root, contract) {
  groups <- split(scores, scores$prior_spec_id)
  aggregate <- app_bind_rows_fill(lapply(groups, function(x) {
    completed <- x$status == "completed" & app_as_bool_vec(x$hard_functional_pass)
    mean_or_inf <- function(field) if (all(completed)) mean(as.numeric(x[[field]])) else Inf
    max_or_inf <- function(field) if (all(completed)) max(as.numeric(x[[field]])) else Inf
    meta <- x[1L, intersect(c("scenario_id", "candidate_id", "structural_signature",
      "architecture_signature", "D", "n", "retained_state_budget", "response_lags",
      "alpha", "rho", "pi_w", "pi_in", "input_scale", "rhs_tau0",
      "rhs_tau0_index", "rhs_zeta2_profile", "rhs_zeta2_fixed", "prior_spec_id",
      "h1_prior_spec_id"), names(x)), drop = FALSE]
    cbind(meta, data.frame(contexts = nrow(x), completed_contexts = sum(completed),
      training_location_mae_mean = mean_or_inf("training_location_mae"),
      training_location_mae_worst = max_or_inf("training_location_mae"),
      horizon1_location_mae_mean = mean_or_inf("horizon1_location_mae"),
      horizon1_location_mae_worst = max_or_inf("horizon1_location_mae"),
      recursive_location_mae_mean = mean_or_inf("recursive_location_mae"),
      recursive_location_mae_worst = max_or_inf("recursive_location_mae"),
      origin_marginal_dgp_integrated_acrps_mean =
        mean_or_inf("origin_marginal_dgp_integrated_acrps"),
      origin_marginal_dgp_integrated_acrps_worst =
        max_or_inf("origin_marginal_dgp_integrated_acrps"),
      realized_acrps_mean = mean_or_inf("realized_acrps"),
      hard_functional_pass_all = all(completed),
      convergence_review_contexts = sum(app_as_bool_vec(x$convergence_review_only)),
      warning_count_sum = sum(as.integer(x$warning_count)),
      runtime_seconds_mean = mean(as.numeric(x$runtime_seconds_total)),
      stringsAsFactors = FALSE))
  }))
  seed_summary <- app_joint_student_t_rhs_seed_summary(scores)
  baseline <- app_read_csv(file.path(scenario_root, "r3_selected_architecture.csv"))
  scientific <- app_joint_aoa_read_contract(file.path(
    app_joint_aoa_campaign_root(scenario_root), "frozen_contract.csv"))
  limit <- function(reference, relative, absolute) {
    reference + max(abs(reference) * relative, absolute)
  }
  training_mean_limit <- limit(baseline$training_location_mae_mean[[1L]],
    scientific$median_relative_margin, scientific$median_absolute_margin)
  training_worst_limit <- limit(baseline$training_location_mae_worst[[1L]],
    scientific$median_relative_margin, scientific$median_absolute_margin)
  horizon_mean_limit <- limit(baseline$horizon1_location_mae_mean[[1L]],
    scientific$horizon1_relative_margin, scientific$horizon1_absolute_margin)
  horizon_worst_limit <- limit(baseline$horizon1_location_mae_worst[[1L]],
    scientific$horizon1_relative_margin, scientific$horizon1_absolute_margin)
  aggregate$seed_groups_complete <- vapply(aggregate$prior_spec_id, function(id) {
    x <- seed_summary[seed_summary$prior_spec_id == id, , drop = FALSE]
    nrow(x) == length(contract$reservoir_seed_offsets) &&
      all(app_as_bool_vec(x$hard_functional_pass_all))
  }, logical(1L))
  aggregate$seed_mean_range <- vapply(aggregate$prior_spec_id, function(id) {
    x <- seed_summary$score_mean[seed_summary$prior_spec_id == id]
    if (length(x) == length(contract$reservoir_seed_offsets) && all(is.finite(x))) {
      diff(range(x))
    } else Inf
  }, numeric(1L))
  aggregate$fit_capable <- app_as_bool_vec(aggregate$hard_functional_pass_all) &
    aggregate$seed_groups_complete &
    aggregate$training_location_mae_mean <= training_mean_limit &
    aggregate$training_location_mae_worst <= training_worst_limit &
    aggregate$horizon1_location_mae_mean <= horizon_mean_limit &
    aggregate$horizon1_location_mae_worst <= horizon_worst_limit
  order_index <- order(!aggregate$fit_capable,
    aggregate$origin_marginal_dgp_integrated_acrps_mean,
    aggregate$origin_marginal_dgp_integrated_acrps_worst,
    aggregate$seed_mean_range, aggregate$recursive_location_mae_worst,
    aggregate$training_location_mae_mean, aggregate$prior_spec_id)
  aggregate$rank <- match(seq_len(nrow(aggregate)), order_index)
  limits <- data.frame(training_mean_limit = training_mean_limit,
    training_worst_limit = training_worst_limit,
    horizon1_mean_limit = horizon_mean_limit,
    horizon1_worst_limit = horizon_worst_limit, stringsAsFactors = FALSE)
  list(aggregate = aggregate, seed_summary = seed_summary, limits = limits)
}

app_joint_student_t_rhs_contrast <- function(scores, reference_spec_id) {
  context <- c("replicate_id", "reservoir_seed_offset")
  reference <- scores[scores$prior_spec_id == reference_spec_id,
    c(context, "origin_marginal_dgp_integrated_acrps"), drop = FALSE]
  names(reference)[[3L]] <- "reference_score"
  merged <- merge(scores[, c("prior_spec_id", context,
    "origin_marginal_dgp_integrated_acrps"), drop = FALSE], reference,
    by = context, all.x = TRUE, sort = FALSE)
  merged$delta <- merged$origin_marginal_dgp_integrated_acrps - merged$reference_score
  app_bind_rows_fill(lapply(split(merged, merged$prior_spec_id), function(x) {
    seed <- stats::aggregate(delta ~ reservoir_seed_offset, x, mean)
    data.frame(prior_spec_id = x$prior_spec_id[[1L]],
      reference_spec_id = reference_spec_id, mean_delta = mean(x$delta),
      favorable_contexts = sum(x$delta < 0), tied_contexts = sum(x$delta == 0),
      contexts = nrow(x), favorable_seeds = sum(seed$delta < 0),
      tied_seeds = sum(seed$delta == 0), seeds = nrow(seed),
      stringsAsFactors = FALSE)
  }))
}

app_joint_student_t_rhs_h2_contrasts <- function(scores) {
  parents <- unique(scores$h1_prior_spec_id)
  app_bind_rows_fill(lapply(parents, function(parent_id) {
    subset <- scores[scores$h1_prior_spec_id == parent_id, , drop = FALSE]
    learned <- unique(subset$prior_spec_id[subset$rhs_zeta2_profile == "learned"])
    app_joint_student_t_rhs_require(length(learned) == 1L,
      sprintf("H2 parent %s has no unique learned-slab reference", parent_id))
    out <- app_joint_student_t_rhs_contrast(subset, learned[[1L]])
    out$h1_prior_spec_id <- parent_id
    out
  }))
}

app_joint_student_t_rhs_validate_scores <- function(scores, stage, contract,
    control_state, plan_hash) {
  expected <- if (stage == "h1") contract$h1_workers else contract$h2_workers
  app_joint_student_t_rhs_require(nrow(scores) == expected &&
    !anyDuplicated(scores[[app_joint_aoa_stage_spec(stage)[["id"]]]]) &&
    all(scores$source_git_head == contract$scientific_head) &&
    all(scores$control_git_head == control_state$head) &&
    all(scores$control_module_sha256 == control_state$module_sha256) &&
    all(scores$control_git_branch == contract$control_branch) &&
    all(scores$worker_plan_sha256 == plan_hash) &&
    all(scores$r2_oracle_manifest_sha256 == contract$r2_oracle_manifest_sha256) &&
    all(as.integer(scores$protected_rows_loaded) == 0L) &&
    all(scores$forecast_operator == "gaussian_posterior_predictive_mixture"),
    sprintf("%s terminal identity failed", toupper(stage)))
  invisible(TRUE)
}

app_joint_student_t_rhs_finalize_h1 <- function(root, control_root,
    scientific_root = getwd()) {
  contract <- app_joint_student_t_rhs_read_contract(control_root)
  scenario_root <- app_joint_aoa_scenario_root(root, contract$scenario_id)
  preflight <- app_joint_student_t_rhs_preflight(root, control_root, "h1", scientific_root)
  scores <- app_joint_aoa_collect(scenario_root, "h1")
  control_state <- app_joint_student_t_rhs_control_state(control_root)
  plan_hash <- readLines(file.path(scenario_root, "h1_plan.sha256"), warn = FALSE)[[1L]]
  app_joint_student_t_rhs_validate_scores(scores, "h1", contract, control_state, plan_hash)
  rules <- app_joint_student_t_rhs_apply_rules(scores, scenario_root, contract)
  eligible <- rules$aggregate[app_as_bool_vec(rules$aggregate$fit_capable), , drop = FALSE]
  eligible <- eligible[order(eligible$rank), , drop = FALSE]
  app_joint_student_t_rhs_require(nrow(eligible) >= contract$h1_advance,
    "H1 produced too few fit-capable scales")
  selected <- head(eligible, contract$h1_advance)
  h1_plan <- app_read_csv(file.path(scenario_root, "h1_worker_plan.csv"))
  h2 <- app_bind_rows_fill(lapply(seq_len(nrow(selected)), function(i) {
    base <- h1_plan[h1_plan$prior_spec_id == selected$prior_spec_id[[i]], , drop = FALSE]
    base$h1_worker_id <- NULL
    app_bind_rows_fill(lapply(seq_along(contract$zeta2), function(j) {
      out <- base
      out$h1_prior_spec_id <- selected$prior_spec_id[[i]]
      out$rhs_zeta2_profile <- contract$zeta2[[j]]
      out$rhs_zeta2_fixed <- suppressWarnings(as.numeric(contract$zeta2[[j]]))
      if (contract$zeta2[[j]] == "learned") out$rhs_zeta2_fixed <- NA_real_
      out$prior_spec_id <- sprintf("h2_rank%02d_zeta%02d", i, j)
      out
    }))
  }))
  h2 <- h2[order(h2$h1_prior_spec_id, h2$rhs_zeta2_profile,
    h2$reservoir_seed_offset, h2$replicate_id), , drop = FALSE]
  h2$h2_worker_id <- seq_len(nrow(h2))
  app_joint_student_t_rhs_require(nrow(h2) == contract$h2_workers,
    "H2 worker cardinality failed")
  next_files <- app_joint_aoa_freeze_plan(scenario_root, "h2", h2)
  decision <- data.frame(status = "H1_COMPLETE_H2_FROZEN_NOT_LAUNCHED",
    workers = nrow(scores), failed_workers = 0L,
    contract_disqualified_workers = sum(scores$status == "contract_disqualified"),
    fit_capable_profiles = nrow(eligible), selected_profiles = nrow(selected),
    best_prior_spec_id = selected$prior_spec_id[[1L]],
    best_rhs_tau0 = selected$rhs_tau0[[1L]],
    best_score = selected$origin_marginal_dgp_integrated_acrps_mean[[1L]],
    h2_workers = nrow(h2), h2_launched = FALSE, m1_launched = FALSE,
    protected_rows_opened = FALSE, article_updated = FALSE,
    scientific_head = contract$scientific_head, control_head = control_state$head,
    stringsAsFactors = FALSE)
  files <- c(scores = app_write_csv(scores, file.path(scenario_root, "h1_scores.csv")),
    aggregate = app_write_csv(rules$aggregate, file.path(scenario_root, "h1_aggregate.csv")),
    seeds = app_write_csv(rules$seed_summary, file.path(scenario_root,
      "h1_seed_summary.csv")),
    limits = app_write_csv(rules$limits, file.path(scenario_root, "h1_fit_limits.csv")),
    selected = app_write_csv(selected, file.path(scenario_root, "h1_selected.csv")),
    decision = app_write_csv(decision, file.path(scenario_root, "h1_decision.csv")),
    health = app_write_csv(app_joint_aoa_health(scenario_root, "h1"),
      file.path(scenario_root, "h1_health.csv")),
    preflight = app_write_csv(preflight, file.path(scenario_root, "h1_preflight.csv")),
    next_files)
  manifest <- app_joint_shared_write_manifest(scenario_root, files,
    filename = "h1_final_manifest.csv")
  verified <- app_joint_shared_verify_manifest(scenario_root, manifest)
  app_joint_student_t_rhs_require(nrow(verified) == length(files) && all(verified$verified),
    "H1 final manifest failed")
  app_write_csv(verified, file.path(scenario_root, "h1_final_manifest_verification.csv"))
  decision
}

app_joint_student_t_rhs_finalize_h2 <- function(root, control_root,
    scientific_root = getwd()) {
  contract <- app_joint_student_t_rhs_read_contract(control_root)
  scenario_root <- app_joint_aoa_scenario_root(root, contract$scenario_id)
  preflight <- app_joint_student_t_rhs_preflight(root, control_root, "h2", scientific_root)
  scores <- app_joint_aoa_collect(scenario_root, "h2")
  control_state <- app_joint_student_t_rhs_control_state(control_root)
  plan_hash <- readLines(file.path(scenario_root, "h2_plan.sha256"), warn = FALSE)[[1L]]
  app_joint_student_t_rhs_validate_scores(scores, "h2", contract, control_state, plan_hash)
  rules <- app_joint_student_t_rhs_apply_rules(scores, scenario_root, contract)
  eligible <- rules$aggregate[app_as_bool_vec(rules$aggregate$fit_capable), , drop = FALSE]
  eligible <- eligible[order(eligible$rank), , drop = FALSE]
  app_joint_student_t_rhs_require(nrow(eligible) >= contract$h2_advance,
    "H2 produced too few fit-capable profiles")
  contrasts <- app_joint_student_t_rhs_h2_contrasts(scores)
  contrast_index <- match(eligible$prior_spec_id, contrasts$prior_spec_id)
  app_joint_student_t_rhs_require(!anyNA(contrast_index),
    "H2 profile contrasts are incomplete")
  eligible$matched_reference_spec_id <- contrasts$reference_spec_id[contrast_index]
  eligible$matched_mean_delta <- contrasts$mean_delta[contrast_index]
  eligible$matched_favorable_seeds <- contrasts$favorable_seeds[contrast_index]
  eligible$matched_favorable_contexts <- contrasts$favorable_contexts[contrast_index]
  eligible$selection_supported <- eligible$rhs_zeta2_profile == "learned" |
    (eligible$matched_mean_delta < -contract$score_tolerance &
      eligible$matched_favorable_seeds >= contract$minimum_favorable_seeds &
      eligible$matched_favorable_contexts >= contract$minimum_favorable_contexts)
  supported <- eligible[app_as_bool_vec(eligible$selection_supported), , drop = FALSE]
  supported <- supported[order(supported$rank), , drop = FALSE]
  app_joint_student_t_rhs_require(nrow(supported) >= contract$h2_advance,
    "H2 produced too few supported profiles for M1")
  ranking_winner <- eligible[1L, , drop = FALSE]
  selected <- supported[1L, , drop = FALSE]
  selected_contrast <- contrasts[contrasts$prior_spec_id ==
    selected$prior_spec_id[[1L]], , drop = FALSE]
  reason <- if (selected$rhs_zeta2_profile[[1L]] == "learned") {
    "learned_slab_ranked_first"
  } else {
    "fixed_slab_supported_mean_improvement"
  }
  shortlist_ids <- unique(c(selected$prior_spec_id,
    supported$prior_spec_id[supported$prior_spec_id != selected$prior_spec_id]))
  shortlist_ids <- head(shortlist_ids, contract$h2_advance)
  shortlist <- supported[match(shortlist_ids, supported$prior_spec_id), , drop = FALSE]
  app_joint_student_t_rhs_require(nrow(shortlist) == contract$h2_advance &&
    !anyNA(shortlist$prior_spec_id), "H2 M1 shortlist is incomplete")
  h2_plan <- app_read_csv(file.path(scenario_root, "h2_worker_plan.csv"))
  m1 <- app_bind_rows_fill(lapply(seq_len(nrow(shortlist)), function(i) {
    base <- h2_plan[h2_plan$prior_spec_id == shortlist$prior_spec_id[[i]], , drop = FALSE]
    base$h2_worker_id <- NULL
    app_bind_rows_fill(lapply(seq_along(contract$al_multipliers), function(j) {
      out <- base
      out$h2_prior_spec_id <- shortlist$prior_spec_id[[i]]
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
  app_joint_student_t_rhs_require(nrow(m1) == contract$m1_workers,
    "M1 worker cardinality failed")
  next_files <- app_joint_aoa_freeze_plan(scenario_root, "m1", m1)
  decision <- data.frame(status = "H2_COMPLETE_M1_FROZEN_NOT_LAUNCHED",
    workers = nrow(scores), failed_workers = 0L,
    contract_disqualified_workers = sum(scores$status == "contract_disqualified"),
    fit_capable_profiles = nrow(eligible), supported_profiles = nrow(supported),
    ranking_winner_id = ranking_winner$prior_spec_id[[1L]],
    selected_prior_spec_id = selected$prior_spec_id[[1L]],
    selected_rhs_tau0 = selected$rhs_tau0[[1L]],
    selected_rhs_zeta2_profile = selected$rhs_zeta2_profile[[1L]],
    selected_score = selected$origin_marginal_dgp_integrated_acrps_mean[[1L]],
    reference_prior_spec_id = selected_contrast$reference_spec_id[[1L]],
    selection_reason = reason,
    selected_mean_delta = selected_contrast$mean_delta[[1L]],
    m1_profiles = nrow(shortlist), m1_workers = nrow(m1), m1_launched = FALSE,
    protected_rows_opened = FALSE, article_updated = FALSE,
    scientific_head = contract$scientific_head, control_head = control_state$head,
    stringsAsFactors = FALSE)
  files <- c(scores = app_write_csv(scores, file.path(scenario_root, "h2_scores.csv")),
    aggregate = app_write_csv(rules$aggregate, file.path(scenario_root, "h2_aggregate.csv")),
    seeds = app_write_csv(rules$seed_summary, file.path(scenario_root,
      "h2_seed_summary.csv")),
    limits = app_write_csv(rules$limits, file.path(scenario_root, "h2_fit_limits.csv")),
    contrasts = app_write_csv(contrasts, file.path(scenario_root,
      "h2_reference_contrasts.csv")),
    shortlist = app_write_csv(shortlist, file.path(scenario_root, "h2_shortlist.csv")),
    selected = app_write_csv(selected, file.path(scenario_root, "h2_selected.csv")),
    decision = app_write_csv(decision, file.path(scenario_root, "h2_decision.csv")),
    health = app_write_csv(app_joint_aoa_health(scenario_root, "h2"),
      file.path(scenario_root, "h2_health.csv")),
    preflight = app_write_csv(preflight, file.path(scenario_root, "h2_preflight.csv")),
    next_files)
  manifest <- app_joint_shared_write_manifest(scenario_root, files,
    filename = "h2_final_manifest.csv")
  verified <- app_joint_shared_verify_manifest(scenario_root, manifest)
  app_joint_student_t_rhs_require(nrow(verified) == length(files) && all(verified$verified),
    "H2 final manifest failed")
  app_write_csv(verified, file.path(scenario_root, "h2_final_manifest_verification.csv"))
  decision
}

app_joint_student_t_rhs_finalize <- function(root, control_root, stage,
    scientific_root = getwd()) {
  switch(as.character(stage),
    h1 = app_joint_student_t_rhs_finalize_h1(root, control_root, scientific_root),
    h2 = app_joint_student_t_rhs_finalize_h2(root, control_root, scientific_root),
    stop("Unsupported student-t RHS finalizer stage.", call. = FALSE))
}
