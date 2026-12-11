# Final seven-level VB continuation for the frozen Gaussian-mixture selection.

app_joint_gaussian_mixture_fvb_contract_path <- function(control_root = app_path()) file.path(
  control_root, "application", "config", "joint_qdesn_gaussian_mixture_final_vb_v1_execution.csv")

app_joint_gaussian_mixture_fvb_require <- function(ok, message) {
  if (!isTRUE(ok)) stop(paste("JOINT_GAUSSIAN_MIXTURE_FINAL_VB:", message), call. = FALSE)
}

app_joint_gaussian_mixture_fvb_read_contract <- function(control_root = app_path()) {
  table <- app_read_csv(app_joint_gaussian_mixture_fvb_contract_path(control_root))
  app_check_required_columns(table, c("section", "name", "value", "type", "description"),
    "Gaussian-mixture final VB contract")
  if (anyDuplicated(table$name)) stop("Gaussian-mixture final VB contract fields are duplicated.",
    call. = FALSE)
  value <- function(name) {
    row <- table[table$name == name, , drop = FALSE]
    if (nrow(row) != 1L) stop(sprintf("Gaussian-mixture final VB field '%s' is not unique.", name),
      call. = FALSE)
    as.character(row$value[[1L]])
  }
  numvec <- function(name) as.numeric(strsplit(value(name), ";", fixed = TRUE)[[1L]])
  intvec <- function(name) as.integer(numvec(name))
  bool <- function(name) identical(tolower(value(name)), "true")
  out <- list(table = table, version = value("control_version"),
    scenario_id = value("scenario_id"), scientific_head = value("required_scientific_head"),
    scientific_branch = value("required_scientific_branch"),
    control_parent_head = value("required_control_parent_head"),
    control_branch = value("required_control_branch"),
    s1_module_sha256 = value("required_s1_module_sha256"),
    s1_manifest_sha256 = value("required_s1_manifest_sha256"),
    s1_decision_sha256 = value("required_s1_decision_sha256"),
    s1_selected_sha256 = value("required_s1_selected_sha256"),
    execution_contract_sha256 = value("required_execution_contract_sha256"),
    architecture_manifest_sha256 = value("required_architecture_manifest_sha256"),
    candidate_registry_sha256 = value("required_candidate_registry_sha256"),
    source_contract_sha256 = value("required_source_contract_sha256"),
    source_base_contract_sha256 = value("required_source_base_contract_sha256"),
    frozen_scenarios_sha256 = value("required_frozen_scenarios_sha256"),
    selected_model_id = value("selected_model_id"),
    selected_candidate_id = value("selected_candidate_id"),
    article_seed = as.integer(value("article_seed")), tau = numvec("quantile_grid"),
    fit_rows = as.integer(value("fit_rows")), evaluation_rows = as.integer(value("evaluation_rows")),
    vb_components = as.integer(value("expected_vb_components")),
    model_cells = as.integer(value("expected_model_cells")),
    normal_tau0 = as.numeric(value("normal_rhs_tau0")),
    quantile_tau0 = as.numeric(value("quantile_rhs_tau0")),
    slab_mode = value("rhs_slab_mode"),
    zeta2_fixed = as.numeric(value("rhs_zeta2_fixed")),
    prior_translation = value("joint_prior_translation"),
    vb_max_iter = as.integer(value("vb_max_iter")),
    vb_min_iter = as.integer(value("vb_min_iter")),
    vb_tolerance = as.numeric(value("vb_tolerance")),
    rhs_vb_inner = as.integer(value("rhs_vb_inner")),
    a_sigma = as.numeric(value("a_sigma")), b_sigma = as.numeric(value("b_sigma")),
    alpha_sd_multiplier = as.numeric(value("alpha_prior_sd_multiplier")),
    exal_vb_method = value("exal_vb_method"), quadrature_nodes = intvec("quadrature_nodes"),
    quadrature_tolerance = as.numeric(value("quadrature_tolerance")),
    final_models = strsplit(value("final_model_ids"), ";", fixed = TRUE)[[1L]],
    chains = as.integer(value("chains_per_cell")),
    al_n_iter = as.integer(value("al_n_iter")), al_burn = as.integer(value("al_burn")),
    exal_n_iter = as.integer(value("exal_n_iter")), exal_burn = as.integer(value("exal_burn")),
    thin = as.integer(value("thin")), exal_method = value("exal_method"),
    al_sigma_support = value("al_sigma_support"),
    protected_selection_forbidden = bool("protected_selection_forbidden"),
    automatic_mcmc_launch = bool("automatic_mcmc_launch"),
    scalar_convergence_is_hard_gate = bool("scalar_convergence_is_hard_gate"),
    required_hostname = value("required_hostname"),
    maximum_workers = as.integer(value("maximum_physical_workers")),
    minimum_reserved = as.integer(value("minimum_reserved_physical_cores")),
    minimum_data_free_gib = as.numeric(value("minimum_data_free_gib")),
    minimum_memory_gib = as.numeric(value("minimum_available_memory_gib")),
    pinned_r_version = value("pinned_r_version"))
  hashes <- unlist(out[c("s1_module_sha256", "s1_manifest_sha256",
    "s1_decision_sha256", "s1_selected_sha256", "execution_contract_sha256",
    "architecture_manifest_sha256", "candidate_registry_sha256",
    "source_contract_sha256", "source_base_contract_sha256",
    "frozen_scenarios_sha256")])
  valid <- identical(out$version, "joint_qdesn_gaussian_mixture_final_vb_v1") &&
    identical(out$scenario_id, "gaussian_mixture_bridge") &&
    identical(out$tau, c(.05, .10, .25, .50, .75, .90, .95)) &&
    out$fit_rows == 1300L && out$evaluation_rows == 990L &&
    out$vb_components == 17L && out$model_cells == 4L &&
    identical(out$control_branch,
      "work/joint-qdesn-gaussian-mixture-final-vb-v1-20261207") &&
    out$normal_tau0 == 100000 && out$quantile_tau0 == 100000 &&
    identical(out$slab_mode, "fixed") && out$zeta2_fixed == 0.01 &&
    identical(out$prior_translation,
      "selected_fixed_slab_anchor_innovation_v1") &&
    out$vb_max_iter == 500L && out$vb_min_iter == 50L &&
    out$vb_tolerance == 1e-3 &&
    identical(out$exal_vb_method, "VB1_structured_v") &&
    identical(out$exal_method, "M0_v_collapsed_support_logit") &&
    identical(out$al_sigma_support, "(0,Inf)") &&
    out$protected_selection_forbidden && !out$automatic_mcmc_launch &&
    !out$scalar_convergence_is_hard_gate && out$maximum_workers == 1L &&
    length(out$final_models) == 4L && all(grepl("^[0-9a-f]{64}$", hashes))
  if (!valid) stop("Gaussian-mixture final VB contract is malformed.", call. = FALSE)
  out
}

app_joint_gaussian_mixture_fvb_control_state <- function(control_root) {
  git <- function(...) {
    out <- system2("git", c("-C", control_root, ...), stdout = TRUE, stderr = TRUE)
    if (!length(out) || !is.null(attr(out, "status"))) {
      stop("Could not read the Gaussian-mixture final VB control Git state.", call. = FALSE)
    }
    trimws(out[[1L]])
  }
  list(head = git("rev-parse", "HEAD"), branch = git("branch", "--show-current"),
    module_sha256 = app_sha256_file(file.path(control_root, "application", "R",
      "joint_qdesn_gaussian_mixture_final_vb_v1.R")))
}

app_joint_gaussian_mixture_fvb_git_state <- function(root) {
  root <- normalizePath(root, mustWork = TRUE)
  get <- function(...) {
    out <- system2("git", c("-C", root, ...), stdout = TRUE, stderr = TRUE)
    if (!length(out) || !is.null(attr(out, "status"))) {
      stop("Could not read the frozen scientific Git state.", call. = FALSE)
    }
    trimws(out[[1L]])
  }
  data.frame(branch = get("branch", "--show-current"),
    head = get("rev-parse", "HEAD"), stringsAsFactors = FALSE)
}

app_joint_gaussian_mixture_fvb_final_root <- function(scenario_root) file.path(scenario_root, "final")

app_joint_gaussian_mixture_fvb_scenario_root <- function(root, contract) {
  path <- file.path(normalizePath(root, mustWork = TRUE), "scenarios",
    contract$scenario_id)
  app_joint_gaussian_mixture_fvb_require(dir.exists(path),
    "Gaussian-mixture scenario runtime is absent")
  normalizePath(path, mustWork = TRUE)
}

app_joint_gaussian_mixture_fvb_roots <- function(root, source_root, contract) {
  runtime <- normalizePath(root, mustWork = TRUE)
  source <- normalizePath(source_root, mustWork = TRUE)
  list(runtime = runtime, source = source,
    scenario = app_joint_gaussian_mixture_fvb_scenario_root(runtime, contract),
    source_scenario = app_joint_gaussian_mixture_fvb_scenario_root(source, contract))
}

app_joint_gaussian_mixture_fvb_input_paths <- function(scenario_root, source_root,
    source_scenario, control_root) c(
  s1_module = file.path(control_root, "application", "R",
    "joint_qdesn_gaussian_mixture_s1_v1.R"),
  s1_manifest = file.path(scenario_root, "s1_final_manifest.csv"),
  s1_decision = file.path(scenario_root, "s1_decision.csv"),
  s1_selected = file.path(scenario_root, "s1_selected_spec.csv"),
  execution_contract = file.path(source_scenario, "frozen_execution_contract.csv"),
  architecture_manifest = file.path(scenario_root, "t1_final_manifest.csv"),
  candidate_registry = file.path(scenario_root, "s1_challenger_plan.csv"),
  source_contract = file.path(source_root, "frozen_contract.csv"),
  source_base_contract = file.path(source_root, "stronger_window_base_contract.csv"),
  frozen_scenarios = file.path(source_root, "frozen_scenarios.csv"))

app_joint_gaussian_mixture_fvb_verify_s1 <- function(scenario_root, source_root,
    source_scenario, control_root, contract) {
  paths <- app_joint_gaussian_mixture_fvb_input_paths(scenario_root, source_root,
    source_scenario, control_root)
  expected <- unname(unlist(contract[c("s1_module_sha256", "s1_manifest_sha256",
    "s1_decision_sha256", "s1_selected_sha256", "execution_contract_sha256",
    "architecture_manifest_sha256", "candidate_registry_sha256",
    "source_contract_sha256", "source_base_contract_sha256",
    "frozen_scenarios_sha256")]))
  app_joint_gaussian_mixture_fvb_require(all(file.exists(paths)) &&
    identical(unname(vapply(paths, app_sha256_file, character(1L))), expected),
    "S1 closeout identity changed")
  verified <- app_joint_shared_verify_manifest(scenario_root, paths[["s1_manifest"]])
  app_joint_gaussian_mixture_fvb_require(nrow(verified) > 0L && all(verified$verified),
    "S1 final manifest no longer verifies")
  architecture_verified <- app_joint_shared_verify_manifest(scenario_root,
    paths[["architecture_manifest"]])
  app_joint_gaussian_mixture_fvb_require(nrow(architecture_verified) > 0L &&
    all(architecture_verified$verified),
    "R3 architecture manifest no longer verifies")
  decision <- app_read_csv(paths[["s1_decision"]])
  selected <- app_read_csv(paths[["s1_selected"]])
  app_joint_gaussian_mixture_fvb_require(nrow(decision) == 1L &&
    identical(decision$status[[1L]],
      "S1_COMPLETE_CHALLENGER_SELECTED_FINAL_VB_PENDING_NOT_LAUNCHED") &&
    identical(decision$selected_model_id[[1L]], contract$selected_model_id) &&
    !app_as_bool_vec(decision$final_vb_launched)[[1L]] &&
    !app_as_bool_vec(decision$protected_rows_opened)[[1L]],
    "S1 decision does not authorize this continuation")
  app_joint_gaussian_mixture_fvb_require(nrow(selected) == 1L &&
    identical(selected$candidate_id[[1L]], contract$selected_candidate_id) &&
    identical(selected$s1_model_id[[1L]], contract$selected_model_id) &&
    isTRUE(app_as_bool_vec(selected$fit_capable)[[1L]]) &&
    isTRUE(all.equal(as.numeric(selected$normal_rhs_tau0[[1L]]), contract$normal_tau0)) &&
    isTRUE(all.equal(as.numeric(selected$rhs_tau0[[1L]]), contract$quantile_tau0)) &&
    isTRUE(all.equal(as.numeric(selected$rhs_zeta2_profile[[1L]]),
      contract$zeta2_fixed)) &&
    isTRUE(all.equal(as.numeric(selected$rhs_zeta2_fixed[[1L]]),
      contract$zeta2_fixed)),
    "S1 selected architecture or prior changed")
  registry <- app_read_csv(paths[["candidate_registry"]])
  registry <- registry[registry$candidate_id == contract$selected_candidate_id,
    , drop = FALSE]
  design_fields <- c(app_joint_pure_candidate_columns(), "structural_signature",
    "recurrent_sparsity_mode", "source_candidate_id", "base_reservoir_seed",
    "reservoir_seed_offset", "rho_requested_max", "rho_regime",
    "allow_supercritical_rho", "rho_upper_bound", "enforce_leaky_radius")
  app_joint_gaussian_mixture_fvb_require(nrow(registry) > 0L &&
    all(design_fields %in% names(registry)),
    "frozen candidate registry is missing selected design fields")
  design_spec <- unique(registry[, design_fields, drop = FALSE])
  char_fields <- c("candidate_id", "structural_signature", "architecture_signature",
    "n", "alpha", "rho", "pi_w", "pi_in")
  architecture_match <- nrow(design_spec) == 1L && all(vapply(char_fields,
    function(field) identical(as.character(design_spec[[field]][[1L]]),
      as.character(selected[[field]][[1L]])), logical(1L))) &&
    as.integer(design_spec$D[[1L]]) == as.integer(selected$D[[1L]]) &&
    as.integer(design_spec$retained_state_budget[[1L]]) ==
      as.integer(selected$retained_state_budget[[1L]]) &&
    as.integer(design_spec$response_lags[[1L]]) ==
      as.integer(selected$response_lags[[1L]]) &&
    isTRUE(all.equal(as.numeric(design_spec$input_scale[[1L]]),
      as.numeric(selected$input_scale[[1L]]), tolerance = 0))
  app_joint_gaussian_mixture_fvb_require(architecture_match &&
    identical(as.character(design_spec$feature_contract[[1L]]), "pure_recursive_v1") &&
    !app_as_bool_vec(design_spec$raw_inputs_in_readout)[[1L]] &&
    app_as_bool_vec(design_spec$full_states_all_layers)[[1L]],
    "frozen candidate registry does not reproduce the S1 architecture contract")
  list(decision = decision, selected = selected, design_spec = design_spec,
    paths = paths, verification = verified,
    architecture_verification = architecture_verified)
}

app_joint_gaussian_mixture_fvb_preflight <- function(root, source_root, control_root,
    scientific_root = getwd(), require_prepared = FALSE) {
  control_root <- normalizePath(control_root, mustWork = TRUE)
  scientific_root <- normalizePath(scientific_root, mustWork = TRUE)
  contract <- app_joint_gaussian_mixture_fvb_read_contract(control_root)
  roots <- app_joint_gaussian_mixture_fvb_roots(root, source_root, contract)
  git_state <- app_joint_gaussian_mixture_fvb_git_state(scientific_root)
  app_joint_gaussian_mixture_fvb_require(identical(git_state$head[[1L]], contract$scientific_head) &&
    identical(git_state$branch[[1L]], contract$scientific_branch),
    "scientific worktree is not the frozen source")
  scenario_root <- roots$scenario
  s1 <- app_joint_gaussian_mixture_fvb_verify_s1(scenario_root, roots$source,
    roots$source_scenario, control_root, contract)
  if (require_prepared) {
    app_joint_aoa_verify_plan(scenario_root, "final_vb")
    manifest <- file.path(app_joint_gaussian_mixture_fvb_final_root(scenario_root),
      "preparation_manifest.csv")
    app_joint_gaussian_mixture_fvb_require(file.exists(manifest) &&
      all(app_joint_shared_verify_manifest(dirname(manifest), manifest)$verified),
      "final VB preparation manifest is absent or invalid")
  }
  data.frame(status = "GAUSSIAN_MIXTURE_FINAL_VB_PREFLIGHT_PASS",
    scientific_head = git_state$head[[1L]], control_parent = contract$control_parent_head,
    selected_model_id = s1$selected$s1_model_id[[1L]],
    selected_candidate_id = s1$selected$candidate_id[[1L]],
    prepared = require_prepared, stringsAsFactors = FALSE)
}

app_joint_gaussian_mixture_fvb_prior_map <- function(selected, contract) {
  app_joint_gaussian_mixture_fvb_require(nrow(selected) == 1L, "selected prior row is not unique")
  data.frame(likelihood_family = c("AL", "exAL"),
    arm_id = c("gaussian_mixture_fixed_al_v1",
      "gaussian_mixture_fixed_exal_v1"),
    anchor_tau0 = contract$quantile_tau0,
    innovation_tau0 = contract$quantile_tau0,
    anchor_slab_mode = contract$slab_mode,
    innovation_slab_mode = contract$slab_mode,
    anchor_zeta2 = contract$zeta2_fixed,
    innovation_zeta2 = contract$zeta2_fixed,
    slab_initialization = "s1_selected_fixed_zeta2",
    translation_id = contract$prior_translation, joint_prior_tuned = FALSE,
    source_model_id = selected$s1_model_id[[1L]],
    source_normal_rhs_tau0 = contract$normal_tau0,
    source_quantile_rhs_tau0 = contract$quantile_tau0,
    source_rhs_slab_mode = contract$slab_mode, stringsAsFactors = FALSE)
}

app_joint_gaussian_mixture_fvb_prepare <- function(root, source_root, control_root,
    scientific_root = getwd()) {
  app_joint_gaussian_mixture_fvb_preflight(root, source_root, control_root,
    scientific_root, FALSE)
  contract <- app_joint_gaussian_mixture_fvb_read_contract(control_root)
  roots <- app_joint_gaussian_mixture_fvb_roots(root, source_root, contract)
  scenario_root <- roots$scenario
  final <- app_joint_gaussian_mixture_fvb_final_root(scenario_root)
  if (dir.exists(final) && length(list.files(final, all.files = TRUE, no.. = TRUE))) {
    stop("Final runtime already exists; refusing to overwrite it.", call. = FALSE)
  }
  app_ensure_dir(final)
  s1 <- app_joint_gaussian_mixture_fvb_verify_s1(scenario_root, roots$source,
    roots$source_scenario, control_root, contract)
  selected <- s1$selected
  campaign_root <- roots$source
  base <- app_joint_sw_read_contract(file.path(campaign_root,
    "stronger_window_base_contract.csv"))
  scenarios <- app_read_csv(file.path(campaign_root, "frozen_scenarios.csv"))
  scenario <- scenarios[scenarios$scenario_id == contract$scenario_id, , drop = FALSE]
  app_joint_gaussian_mixture_fvb_require(nrow(scenario) == 1L &&
    as.integer(scenario$article_seed[[1L]]) == contract$article_seed,
    "frozen article seed disagrees with the execution contract")
  derived <- app_joint_sw_derived_dgp_registry(base, app_joint_sw_read_registry())
  row <- derived[derived$scenario_id == contract$scenario_id, , drop = FALSE]
  app_joint_gaussian_mixture_fvb_require(nrow(row) == 1L,
    "Gaussian-mixture DGP registry row is absent")
  row$seed <- contract$article_seed
  row$seed_role <- "gaussian_mixture_final_vb_canonical_evaluation"
  fixture <- app_joint_qdesn_fixture_from_registry_row(row)
  fixture$registry_row <- row
  design <- app_joint_pure_full_design(fixture, s1$design_spec, base)
  app_joint_gaussian_mixture_fvb_require(length(design$train_local) == contract$fit_rows &&
    nrow(design$forecast_map) == contract$evaluation_rows &&
    !length(intersect(design$train_local, design$score_local)) &&
    identical(as.numeric(design$tau), contract$tau),
    "final fit/evaluation boundary is malformed")
  fixture_path <- file.path(final, "article_fixture.rds")
  design_path <- file.path(final, "design.rds")
  saveRDS(fixture, fixture_path, version = 3L, compress = "xz")
  saveRDS(design, design_path, version = 3L, compress = "xz")
  selected_path <- app_write_csv(selected, file.path(final, "selected_spec.csv"))
  design_spec_path <- app_write_csv(s1$design_spec,
    file.path(final, "design_spec.csv"))
  prior_path <- app_write_csv(app_joint_gaussian_mixture_fvb_prior_map(selected, contract),
    file.path(final, "joint_prior_translation.csv"))
  plan <- data.frame(worker_id = 1L, scenario_id = contract$scenario_id,
    selected_model_id = contract$selected_model_id,
    candidate_id = contract$selected_candidate_id, component_seed = 2026120701L,
    fit_rows = contract$fit_rows, evaluation_rows_materialized = contract$evaluation_rows,
    evaluation_rows_used_for_selection = 0L, score_computed = FALSE,
    stringsAsFactors = FALSE)
  plan_files <- app_joint_aoa_freeze_plan(scenario_root, "final_vb", plan)
  plan_hash_receipt <- file.path(final, "vb_plan.sha256")
  app_joint_gaussian_mixture_fvb_require(file.copy(plan_files[["hash"]], plan_hash_receipt,
    overwrite = FALSE), "could not localize the final VB plan-hash receipt")
  readiness <- data.frame(status = "FINAL_CONTEXT_FROZEN_VB_READY_NOT_LAUNCHED",
    fit_rows = contract$fit_rows, evaluation_rows = contract$evaluation_rows,
    expected_components = contract$vb_components, expected_model_cells = contract$model_cells,
    mcmc_launched = FALSE, protected_scores_computed = FALSE,
    joint_prior_translation = contract$prior_translation, stringsAsFactors = FALSE)
  readiness_path <- app_write_csv(readiness, file.path(final, "vb_readiness.csv"))
  manifest <- app_joint_shared_write_manifest(final, c(fixture = fixture_path,
    design = design_path, selected = selected_path, design_spec = design_spec_path,
    prior = prior_path,
    plan = plan_files[["plan"]], plan_hash = plan_hash_receipt,
    readiness = readiness_path), filename = "preparation_manifest.csv")
  verified <- app_joint_shared_verify_manifest(final, manifest)
  app_joint_gaussian_mixture_fvb_require(nrow(verified) == 8L && all(verified$verified),
    "final VB preparation manifest failed")
  readiness
}

app_joint_gaussian_mixture_fvb_normal <- function(design, selected, base, contract) {
  tr <- design$train_local
  backend <- if (ncol(design$X) >= length(tr)) "dual" else "primal"
  ridge <- app_joint_ridge_fit_dispatch(design$X[tr, , drop = FALSE], design$y[tr],
    ridge_tau2 = base$ridge_tau2, intercept_var = base$intercept_variance,
    sigma_a = base$sigma_shape, sigma_b = base$sigma_rate, backend = backend)
  warm <- app_joint_shared_ridge_warm_start(ridge, selected, design)
  fit <- app_glofas_normal_rhs_fit(design$X[tr, , drop = FALSE], design$y[tr], warm,
    tau0 = contract$normal_tau0, zeta2_fixed = contract$zeta2_fixed,
    max_iter = contract$vb_max_iter, min_iter = contract$vb_min_iter,
    tol = contract$vb_tolerance)
  slopes <- as.numeric(fit$beta_mean[-1L])
  covariance <- as.matrix(fit$beta_cov[-1L, -1L, drop = FALSE])
  residual_sd <- sqrt(as.numeric(fit$sigma2_mean))
  alpha <- as.numeric(fit$beta_mean[[1L]] + residual_sd * stats::qnorm(contract$tau))
  location <- as.numeric(design$Z[tr, , drop = FALSE] %*% slopes)
  qhat <- matrix(location, nrow = length(tr), ncol = length(contract$tau)) +
    matrix(alpha, nrow = length(tr), ncol = length(contract$tau), byrow = TRUE)
  sigma <- vapply(seq_along(contract$tau), function(k) max(
    mean(app_check_loss(design$y[tr], qhat[, k], contract$tau[[k]])),
    residual_sd * 1e-4, 1e-8), numeric(1L))
  zeta <- app_joint_gaussian_mixture_m1_zeta2(selected, fit)
  app_joint_gaussian_mixture_fvb_require(zeta$fixed && is.finite(zeta$value) &&
    isTRUE(all.equal(zeta$value, contract$zeta2_fixed)),
    "selected fixed-slab initializer is invalid")
  rhs_state <- app_joint_qvp_initialize_rhs_state(1L, ncol(design$Z),
    tau0 = contract$quantile_tau0, zeta2 = zeta$value, slab_fixed = TRUE)
  rhs_state <- app_joint_qvp_update_rhs_vb_state(rhs_state, slopes, covariance,
    K = 1L, p = ncol(design$Z), n_inner = contract$rhs_vb_inner)$state
  list(rhs_tau0 = contract$quantile_tau0, normal_rhs_tau0 = contract$normal_tau0,
    rhs_converged = isTRUE(fit$converged), rhs_iterations = as.integer(fit$iterations),
    rhs_final_delta = as.numeric(fit$final_delta), rhs_trace = fit$trace,
    ridge_backend = backend, normal_fit = fit,
    initializer = list(beta_mean = slopes, beta_cov = covariance,
      alpha_mean = alpha, sigma_mean = sigma, rhs_anchor = rhs_state$anchor,
      tau = contract$tau, residual_sd = residual_sd, zeta2 = zeta$value,
      slab_fixed = TRUE,
      alpha_prior_sd = contract$alpha_sd_multiplier * residual_sd,
      source = "gaussian_mixture_s1_selected_normal_rhs_full_grid_v1"))
}

app_joint_gaussian_mixture_fvb_stack <- function(fits, rhs_state = NULL) {
  out <- list(beta_mean = unlist(lapply(fits, `[[`, "beta_mean"), use.names = FALSE),
    beta_cov = as.matrix(Matrix::bdiag(lapply(fits, function(x) as.matrix(x$beta_cov)))),
    alpha_mean = vapply(fits, function(x) x$alpha_mean[[1L]], numeric(1L)),
    sigma_mean = vapply(fits, function(x) x$sigma_mean[[1L]], numeric(1L)),
    fits = fits, iterations_completed = 0L)
  if (all(vapply(fits, function(x) length(x$gamma_mean %||% numeric()) == 1L,
      logical(1L)))) {
    out$gamma_mean <- vapply(fits, function(x) x$gamma_mean[[1L]], numeric(1L))
  }
  if (!is.null(rhs_state)) out$rhs_state <- rhs_state
  out
}

app_joint_gaussian_mixture_fvb_fit_packet <- function(scenario_root, source_root, contract) {
  final <- app_joint_gaussian_mixture_fvb_final_root(scenario_root)
  selected <- app_read_csv(file.path(final, "selected_spec.csv"))
  design <- readRDS(file.path(final, "design.rds"))
  campaign_root <- normalizePath(source_root, mustWork = TRUE)
  base <- app_joint_sw_read_contract(file.path(campaign_root,
    "stronger_window_base_contract.csv"))
  controls <- app_joint_swq_controls(base)
  controls$tau <- contract$tau
  controls$rhs_slab_fixed <- TRUE
  controls$rhs_slab_variance <- contract$zeta2_fixed
  controls$vb_tolerance <- contract$vb_tolerance
  controls$quantile_max_iter <- contract$vb_max_iter
  controls$median_max_iter <- contract$vb_max_iter
  controls$rhs_vb_inner <- contract$rhs_vb_inner
  controls$rhs_freeze_iters <- 0L
  controls$max_dense_dim <- max(1000L, 7L * ncol(design$Z))
  controls$a_sigma <- contract$a_sigma
  controls$b_sigma <- contract$b_sigma
  normal <- app_joint_gaussian_mixture_fvb_normal(design, selected, base, contract)
  continuation <- app_joint_swq_continuation_order()
  al <- exal <- list()
  for (ii in seq_len(nrow(continuation))) {
    tau <- continuation$tau[[ii]]
    key <- sprintf("%.2f", tau)
    init <- app_joint_swq_single_init(normal, tau, design)
    if (!is.na(continuation$parent_tau[[ii]])) {
      parent <- al[[sprintf("%.2f", continuation$parent_tau[[ii]])]]
      init$beta_mean <- parent$beta_mean
      init$beta_cov <- parent$beta_cov
    }
    al[[key]] <- app_joint_swq_fit_al(design, normal, controls, tau, init,
      contract$vb_max_iter)
    k <- match(tau, contract$tau)
    exal[[key]] <- app_joint_exqdesn_fit_vb_dispatch(
      method_id = contract$exal_vb_method,
      y = design$y[design$train_local],
      Z = design$Z[design$train_local, , drop = FALSE], tau = tau,
      max_iter = contract$vb_max_iter, tol = contract$vb_tolerance, kappa = 1,
      tau0 = contract$quantile_tau0, zeta2 = normal$initializer$zeta2,
      slab_fixed = TRUE,
      a_sigma = contract$a_sigma, b_sigma = contract$b_sigma,
      alpha_prior_mean = normal$initializer$alpha_mean[[k]],
      alpha_prior_sd = normal$initializer$alpha_prior_sd, alpha_min_spacing = 0,
      gamma_init = app_joint_qdesn_gamma_init_for_policy(tau,
        list(gamma_init_policy = controls$gamma_init_policy)),
      max_dense_dim = controls$max_dense_dim, rhs_vb_inner = contract$rhs_vb_inner,
      rhs_freeze_iters = 0L, diagnostic_stride = 20L,
      quadrature_nodes = contract$quadrature_nodes,
      quadrature_tolerance = contract$quadrature_tolerance,
      init = app_joint_shared_quantile_reset_init(al[[key]]))
  }
  keys <- sprintf("%.2f", contract$tau)
  al <- al[keys]
  exal <- exal[keys]
  independent_al <- app_joint_gaussian_mixture_fvb_stack(al)
  independent_exal <- app_joint_gaussian_mixture_fvb_stack(exal)
  priors <- app_read_csv(file.path(final, "joint_prior_translation.csv"))
  fit_joint <- function(family, init) {
    arm <- priors[priors$likelihood_family == family, , drop = FALSE]
    common <- list(y = design$y[design$train_local],
      Z = design$Z[design$train_local, , drop = FALSE], tau = contract$tau,
      max_iter = contract$vb_max_iter, tol = contract$vb_tolerance, kappa = 1,
      tau0 = arm$innovation_tau0[[1L]], zeta2 = normal$initializer$zeta2,
      anchor_tau0 = arm$anchor_tau0[[1L]],
      innovation_tau0 = arm$innovation_tau0[[1L]],
      anchor_init_tau = arm$anchor_tau0[[1L]],
      innovation_init_tau = arm$innovation_tau0[[1L]],
      anchor_zeta2 = arm$anchor_zeta2[[1L]],
      innovation_zeta2 = arm$innovation_zeta2[[1L]], slab_fixed = TRUE,
      a_sigma = contract$a_sigma, b_sigma = contract$b_sigma,
      alpha_prior_mean = normal$initializer$alpha_mean,
      alpha_prior_sd = rep(normal$initializer$alpha_prior_sd, length(contract$tau)),
      alpha_min_spacing = 0, max_dense_dim = controls$max_dense_dim,
      rhs_vb_inner = contract$rhs_vb_inner, rhs_freeze_iters = 0L)
    if (family == "AL") {
      return(do.call(app_joint_qvp_fit_al_vb_tiny,
        c(common, list(init = app_joint_shared_quantile_reset_init(init)))))
    }
    do.call(app_joint_exqdesn_fit_vb_dispatch, c(
      list(method_id = contract$exal_vb_method), common,
      list(gamma_init = app_joint_qdesn_gamma_init_for_policy(contract$tau,
        list(gamma_init_policy = controls$gamma_init_policy)),
        diagnostic_stride = 20L, quadrature_nodes = contract$quadrature_nodes,
        quadrature_tolerance = contract$quadrature_tolerance,
        init = app_joint_shared_quantile_reset_init(init))))
  }
  joint_al <- fit_joint("AL", independent_al)
  joint_exal <- fit_joint("exAL",
    app_joint_gaussian_mixture_fvb_stack(exal, rhs_state = joint_al$rhs_state))
  full <- list(independent_qdesn_rhs = independent_al,
    independent_exqdesn_rhs = independent_exal, joint_qdesn_rhs = joint_al,
    joint_exqdesn_rhs = joint_exal)
  packet <- list(
    independent_qdesn_rhs = lapply(al, app_joint_shared_quantile_compact_fit),
    independent_exqdesn_rhs = lapply(exal, app_joint_shared_quantile_compact_fit),
    joint_qdesn_rhs = app_joint_shared_quantile_compact_fit(joint_al),
    joint_exqdesn_rhs = app_joint_shared_quantile_compact_fit(joint_exal),
    normal = normal, normal_by_tau = setNames(rep(list(normal), length(contract$tau)), keys),
    prior_profile = data.frame(tau = contract$tau,
      normal_rhs_tau0 = contract$normal_tau0, rhs_tau0 = contract$quantile_tau0,
      rhs_slab_mode = contract$slab_mode,
      rhs_zeta2_initial = normal$initializer$zeta2, stringsAsFactors = FALSE),
    joint_prior_by_family = priors, candidate_id = selected$candidate_id[[1L]],
    selected_model_id = selected$s1_model_id[[1L]])
  list(packet = packet, full = full, normal = normal, design = design)
}

app_joint_gaussian_mixture_fvb_finite <- function(fit) {
  values <- c(fit$beta_mean, fit$beta_cov, fit$alpha_mean, fit$sigma_mean,
    fit$gamma_mean %||% numeric())
  all(is.finite(values)) && all(as.numeric(fit$sigma_mean) > 0)
}

app_joint_gaussian_mixture_fvb_component_summary <- function(result, contract) {
  al <- result$full$independent_qdesn_rhs$fits
  exal <- result$full$independent_exqdesn_rhs$fits
  fits <- c(al, exal, list(result$full$joint_qdesn_rhs,
    result$full$joint_exqdesn_rhs))
  model <- c(rep("independent_qdesn_rhs", 7L),
    rep("independent_exqdesn_rhs", 7L), "joint_qdesn_rhs", "joint_exqdesn_rhs")
  tau <- c(contract$tau, contract$tau, NA_real_, NA_real_)
  components <- data.frame(component_id = seq_along(fits), model_id = model, tau = tau,
    finite_output = vapply(fits, app_joint_gaussian_mixture_fvb_finite, logical(1L)),
    converged = vapply(fits, function(x) isTRUE(x$converged), logical(1L)),
    iterations = vapply(fits, function(x) as.integer(
      x$iterations_completed %||% x$iterations %||% NA_integer_), integer(1L)),
    inference_method_id = vapply(fits, function(x) as.character(
      x$inference_method_id %||% if (length(x$gamma_mean %||% numeric()))
        contract$exal_vb_method else "AL_VB"), character(1L)),
    evaluation_rows_used_for_selection = 0L, score_computed = FALSE,
    stringsAsFactors = FALSE)
  rbind(data.frame(component_id = 0L, model_id = "gaussian_rhs_initializer",
    tau = NA_real_, finite_output = app_joint_gaussian_mixture_fvb_finite(list(
      beta_mean = result$normal$initializer$beta_mean,
      beta_cov = result$normal$initializer$beta_cov,
      alpha_mean = result$normal$initializer$alpha_mean,
      sigma_mean = result$normal$initializer$sigma_mean)),
    converged = isTRUE(result$normal$rhs_converged),
    iterations = result$normal$rhs_iterations,
    inference_method_id = "gaussian_rhs_vb", evaluation_rows_used_for_selection = 0L,
    score_computed = FALSE, stringsAsFactors = FALSE), components)
}

app_joint_gaussian_mixture_fvb_fit_summary <- function(result, contract) {
  tr <- result$design$train_local
  truth <- result$design$true_q[tr, match(contract$tau, result$design$tau), drop = FALSE]
  summaries <- levels <- list()
  at <- 0L
  for (model_id in names(result$full)) {
    at <- at + 1L
    fit <- result$full[[model_id]]
    qhat <- app_joint_qdesn_predict_fit(fit,
      result$design$Z[tr, , drop = FALSE], contract$tau)
    monotone <- app_joint_qdesn_apply_monotone_contract(qhat, contract$tau)
    error <- monotone$qhat_contract - truth
    summaries[[at]] <- data.frame(model_id = model_id,
      fit_structure = if (startsWith(model_id, "joint_")) "joint" else "independent",
      likelihood_family = if (grepl("exqdesn", model_id, fixed = TRUE)) "exAL" else "AL",
      fit_mae = mean(abs(error)), fit_rmse = sqrt(mean(error^2)),
      raw_crossing_pairs = sum(monotone$raw_crossing$n_crossing_pairs),
      contract_crossing_pairs = sum(monotone$contract_crossing$n_crossing_pairs),
      adjusted_quantiles = monotone$n_adjusted_quantiles,
      quantile_functionals_finite = all(is.finite(c(qhat, monotone$qhat_contract, error))),
      evaluation_rows_scored = 0L, stringsAsFactors = FALSE)
    levels[[at]] <- data.frame(model_id = model_id, tau = contract$tau,
      fit_mae = colMeans(abs(error)), fit_rmse = sqrt(colMeans(error^2)),
      stringsAsFactors = FALSE)
  }
  list(summary = app_bind_rows_fill(summaries), levels = app_bind_rows_fill(levels))
}

app_joint_gaussian_mixture_fvb_worker_dir <- function(scenario_root, worker_id = 1L) {
  app_joint_aoa_worker_dir(scenario_root, "final_vb", worker_id)
}

app_joint_gaussian_mixture_fvb_health <- function(scenario_root) {
  path <- file.path(app_joint_gaussian_mixture_fvb_final_root(scenario_root), "vb_plan.csv")
  if (!file.exists(path)) return(data.frame(stage = "final_vb", expected = 0L,
    completed = 0L, failed = 0L, remaining = 0L, status = "not_prepared"))
  plan <- app_read_csv(path)
  dirs <- vapply(plan$worker_id,
    function(id) app_joint_gaussian_mixture_fvb_worker_dir(scenario_root, id), character(1L))
  done <- file.exists(file.path(dirs, "DONE")) &
    file.exists(file.path(dirs, "artifact_manifest.csv"))
  failed <- file.exists(file.path(dirs, "FAILED")) | file.exists(file.path(dirs, "failure.txt"))
  data.frame(stage = "final_vb", expected = nrow(plan), completed = sum(done),
    failed = sum(failed), remaining = sum(!done & !failed),
    status = if (any(failed)) "failed" else if (all(done)) "complete" else "ready",
    stringsAsFactors = FALSE)
}

app_joint_gaussian_mixture_fvb_run <- function(root, source_root, control_root,
    worker_id = 1L) {
  contract <- app_joint_gaussian_mixture_fvb_read_contract(control_root)
  app_joint_gaussian_mixture_fvb_preflight(root, source_root, control_root, getwd(), TRUE)
  scenario_root <- app_joint_gaussian_mixture_fvb_scenario_root(root, contract)
  app_joint_aoa_verify_plan(scenario_root, "final_vb")
  plan <- app_read_csv(file.path(app_joint_gaussian_mixture_fvb_final_root(scenario_root), "vb_plan.csv"))
  row <- plan[plan$worker_id == as.integer(worker_id), , drop = FALSE]
  app_joint_gaussian_mixture_fvb_require(nrow(row) == 1L, "worker ID is not unique")
  control <- app_joint_gaussian_mixture_fvb_control_state(control_root)
  expected_control <- Sys.getenv("JOINT_GAUSSIAN_MIXTURE_FINAL_VB_CONTROL_HEAD", unset = "")
  app_joint_gaussian_mixture_fvb_require(nzchar(expected_control) && control$head == expected_control,
    "control commit is not explicitly pinned")
  out <- app_joint_gaussian_mixture_fvb_worker_dir(scenario_root, worker_id)
  if (file.exists(file.path(out, "DONE"))) return(invisible(out))
  tmp <- paste0(out, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE)
  app_ensure_dir(tmp)
  started <- Sys.time()
  set.seed(as.integer(row$component_seed[[1L]]))
  captured <- tryCatch(app_joint_sw_capture_warnings(function()
    app_joint_gaussian_mixture_fvb_fit_packet(scenario_root, source_root, contract)),
    error = identity)
  if (inherits(captured, "error")) {
    app_ensure_dir(out)
    writeLines(conditionMessage(captured), file.path(out, "failure.txt"))
    writeLines("failed", file.path(out, "FAILED"))
    unlink(tmp, recursive = TRUE, force = TRUE)
    stop(conditionMessage(captured), call. = FALSE)
  }
  result <- captured$value
  components <- app_joint_gaussian_mixture_fvb_component_summary(result, contract)
  fit <- app_joint_gaussian_mixture_fvb_fit_summary(result, contract)
  app_joint_gaussian_mixture_fvb_require(nrow(components) == contract$vb_components &&
    all(components$finite_output) && nrow(fit$summary) == contract$model_cells &&
    all(fit$summary$quantile_functionals_finite) &&
    all(fit$summary$contract_crossing_pairs == 0L),
    "final VB component or fit-functional gate failed")
  packet_path <- file.path(tmp, "vb_packet.rds")
  saveRDS(result$packet, packet_path, version = 3L, compress = "xz")
  diagnostics <- app_joint_shared_quantile_write_diagnostic_sidecars(
    result$full, contract$tau, tmp)
  warnings <- data.frame(warning_index = seq_along(captured$warnings),
    warning_message = as.character(captured$warnings), stringsAsFactors = FALSE)
  provenance <- data.frame(scientific_head = contract$scientific_head,
    scientific_branch = contract$scientific_branch, control_head = control$head,
    control_branch = control$branch, control_module_sha256 = control$module_sha256,
    worker_plan_sha256 = app_sha256_file(file.path(app_joint_gaussian_mixture_fvb_final_root(
      scenario_root), "vb_plan.csv")), selected_spec_sha256 = contract$s1_selected_sha256,
    joint_prior_translation = contract$prior_translation,
    evaluation_rows_used_for_selection = 0L, protected_scores_computed = FALSE,
    runtime_seconds = as.numeric(difftime(Sys.time(), started, units = "secs")),
    stringsAsFactors = FALSE)
  files <- c(packet = packet_path,
    components = app_write_csv(components, file.path(tmp, "component_summary.csv")),
    fit = app_write_csv(fit$summary, file.path(tmp, "fit_summary.csv")),
    levels = app_write_csv(fit$levels, file.path(tmp, "fit_level_summary.csv")),
    warnings = app_write_csv(warnings, file.path(tmp, "warnings.csv")),
    provenance = app_write_csv(provenance, file.path(tmp, "provenance.csv")),
    diagnostics)
  app_joint_shared_write_manifest(tmp, files)
  verified <- app_joint_shared_verify_manifest(tmp, file.path(tmp, "artifact_manifest.csv"))
  app_joint_gaussian_mixture_fvb_require(nrow(verified) == length(files) && all(verified$verified),
    "final VB worker manifest failed")
  writeLines("completed", file.path(tmp, "DONE"))
  if (dir.exists(out)) unlink(out, recursive = TRUE, force = TRUE)
  app_ensure_dir(dirname(out))
  if (!file.rename(tmp, out)) stop("Could not publish final VB worker.", call. = FALSE)
  invisible(out)
}

app_joint_gaussian_mixture_fvb_finalize <- function(root, source_root, control_root,
    scientific_root = getwd()) {
  contract <- app_joint_gaussian_mixture_fvb_read_contract(control_root)
  app_joint_gaussian_mixture_fvb_preflight(root, source_root, control_root,
    scientific_root, TRUE)
  scenario_root <- app_joint_gaussian_mixture_fvb_scenario_root(root, contract)
  health <- app_joint_gaussian_mixture_fvb_health(scenario_root)
  app_joint_gaussian_mixture_fvb_require(health$completed[[1L]] == 1L && health$failed[[1L]] == 0L,
    "final VB is incomplete")
  worker <- app_joint_gaussian_mixture_fvb_worker_dir(scenario_root, 1L)
  verified <- app_joint_shared_verify_manifest(worker,
    file.path(worker, "artifact_manifest.csv"))
  app_joint_gaussian_mixture_fvb_require(nrow(verified) == 6L && all(verified$verified),
    "final VB worker manifest does not verify")
  components <- app_read_csv(file.path(worker, "component_summary.csv"))
  fit <- app_read_csv(file.path(worker, "fit_summary.csv"))
  provenance <- app_read_csv(file.path(worker, "provenance.csv"))
  app_joint_gaussian_mixture_fvb_require(nrow(components) == contract$vb_components &&
    all(app_as_bool_vec(components$finite_output)) &&
    all(components$evaluation_rows_used_for_selection == 0L) &&
    !any(app_as_bool_vec(components$score_computed)) &&
    nrow(fit) == contract$model_cells && all(fit$contract_crossing_pairs == 0L) &&
    all(app_as_bool_vec(fit$quantile_functionals_finite)) &&
    nrow(provenance) == 1L && provenance$evaluation_rows_used_for_selection[[1L]] == 0L,
    "final VB scientific gate failed")
  final <- app_joint_gaussian_mixture_fvb_final_root(scenario_root)
  selected <- app_read_csv(file.path(final, "selected_spec.csv"))
  priors <- app_read_csv(file.path(final, "joint_prior_translation.csv"))
  packet <- readRDS(file.path(worker, "vb_packet.rds"))
  fixed_zeta2 <- as.numeric(packet$normal$initializer$zeta2)[[1L]]
  app_joint_gaussian_mixture_fvb_require(is.finite(fixed_zeta2) &&
    isTRUE(all.equal(fixed_zeta2, contract$zeta2_fixed)) &&
    isTRUE(packet$normal$initializer$slab_fixed),
    "final fixed-slab initializer is malformed")
  cells <- app_bind_rows_fill(lapply(seq_along(contract$final_models), function(i) {
    model_id <- contract$final_models[[i]]
    structure <- if (startsWith(model_id, "joint_")) "joint" else "independent"
    family <- if (grepl("exqdesn", model_id, fixed = TRUE)) "exAL" else "AL"
    data.frame(cell_id = paste(contract$scenario_id, model_id, sep = "__"),
      cell_index = i, scenario_id = contract$scenario_id,
      candidate_id = selected$candidate_id[[1L]], selected_model_id = selected$s1_model_id[[1L]],
      model_id = model_id, fit_structure = structure, likelihood_family = family,
      arm_id = if (structure == "joint") priors$arm_id[priors$likelihood_family == family]
        else "level_specific_s1_prior",
      normal_rhs_tau0 = contract$normal_tau0, rhs_tau0 = contract$quantile_tau0,
      rhs_slab_mode = contract$slab_mode, rhs_zeta2_initial = fixed_zeta2,
      joint_prior_translation = if (structure == "joint")
        contract$prior_translation else "not_applicable", stringsAsFactors = FALSE)
  }))
  workers <- app_bind_rows_fill(lapply(seq_len(nrow(cells)), function(i) {
    app_bind_rows_fill(lapply(seq_len(contract$chains), function(chain) {
      row <- cells[i, , drop = FALSE]
      exal <- row$likelihood_family[[1L]] == "exAL"
      row$chain_id <- chain
      row$chain_seed <- as.integer(2026120700L + i * 100000L + chain * 1009L)
      row$chain_start_seed <- as.integer(2026121400L + i * 100000L + chain * 1013L)
      row$n_iter <- if (exal) contract$exal_n_iter else contract$al_n_iter
      row$burn <- if (exal) contract$exal_burn else contract$al_burn
      row$thin <- contract$thin
      row$n_keep <- as.integer((row$n_iter - row$burn) / row$thin)
      row$inference_method_id <- if (exal) contract$exal_method else "AL_MCMC"
      row$sigma_support <- contract$al_sigma_support
      row
    }))
  }))
  workers$worker_id <- seq_len(nrow(workers))
  app_joint_gaussian_mixture_fvb_require(nrow(cells) == 4L && nrow(workers) == 12L &&
    !anyDuplicated(workers$chain_seed) &&
    all(workers$inference_method_id[workers$likelihood_family == "exAL"] ==
      contract$exal_method) && all(workers$sigma_support == "(0,Inf)"),
    "frozen MCMC plan is malformed")
  component_path <- app_write_csv(components, file.path(final, "vb_component_summary.csv"))
  fit_path <- app_write_csv(fit, file.path(final, "vb_fit_summary.csv"))
  level_path <- app_write_csv(app_read_csv(file.path(worker, "fit_level_summary.csv")),
    file.path(final, "vb_fit_level_summary.csv"))
  cells_path <- app_write_csv(cells, file.path(final, "model_cells.csv"))
  plan_files <- app_joint_aoa_freeze_plan(scenario_root, "final_mcmc", workers)
  plan_hash_receipt <- file.path(final, "mcmc_plan.sha256")
  worker_manifest_receipt <- file.path(final, "vb_worker_manifest.csv")
  app_joint_gaussian_mixture_fvb_require(file.copy(plan_files[["hash"]], plan_hash_receipt,
    overwrite = FALSE) && file.copy(file.path(worker, "artifact_manifest.csv"),
      worker_manifest_receipt, overwrite = FALSE),
    "could not localize the final closeout receipts")
  decision <- data.frame(status = "FINAL_VB_COMPLETE_MCMC_FROZEN_NOT_LAUNCHED",
    vb_components = nrow(components), finite_components = sum(components$finite_output),
    converged_components = sum(app_as_bool_vec(components$converged)),
    model_cells = nrow(cells), mcmc_workers = nrow(workers),
    joint_prior_translation = contract$prior_translation,
    joint_prior_tuned = FALSE, mcmc_launched = FALSE, protected_scores_computed = FALSE,
    article_updated = FALSE, stringsAsFactors = FALSE)
  decision_path <- app_write_csv(decision, file.path(final, "vb_decision.csv"))
  health_path <- app_write_csv(health, file.path(final, "vb_health.csv"))
  manifest <- app_joint_shared_write_manifest(final, c(components = component_path,
    fit = fit_path, levels = level_path, cells = cells_path,
    mcmc_plan = plan_files[["plan"]], mcmc_plan_hash = plan_hash_receipt,
    decision = decision_path, health = health_path,
    worker_manifest = worker_manifest_receipt),
    filename = "vb_final_manifest.csv")
  receipt <- app_joint_shared_verify_manifest(final, manifest)
  app_joint_gaussian_mixture_fvb_require(nrow(receipt) == 9L && all(receipt$verified),
    "final VB closeout manifest failed")
  app_write_csv(receipt, file.path(final, "vb_final_manifest_verification.csv"))
  decision
}

app_joint_gaussian_mixture_fvb_status <- function(root, control_root) {
  contract <- app_joint_gaussian_mixture_fvb_read_contract(control_root)
  scenario_root <- app_joint_gaussian_mixture_fvb_scenario_root(root, contract)
  health <- app_joint_gaussian_mixture_fvb_health(scenario_root)
  decision_path <- file.path(app_joint_gaussian_mixture_fvb_final_root(scenario_root), "vb_decision.csv")
  data.frame(scenario_id = contract$scenario_id, stage = health$stage,
    expected = health$expected, completed = health$completed, failed = health$failed,
    remaining = health$remaining, status = if (file.exists(decision_path))
      app_read_csv(decision_path)$status[[1L]] else health$status,
    stringsAsFactors = FALSE)
}
