# Nested 19-level joint AL VB sensitivity for the frozen regime-shift model.

app_joint_regime_d19_contract_path <- function(control_root = app_path()) {
  file.path(control_root, "application", "config",
    "joint_qdesn_regime_dense19_vb_al_v1.csv")
}

app_joint_regime_d19_require <- function(ok, message) {
  if (!isTRUE(ok)) stop(paste("JOINT_REGIME_DENSE19_VB_AL:", message), call. = FALSE)
}

app_joint_regime_d19_weights <- function(tau) {
  tau <- as.numeric(tau)
  c((tau[[2L]] - tau[[1L]]) / 2,
    (tau[3:length(tau)] - tau[1:(length(tau) - 2L)]) / 2,
    (tau[[length(tau)]] - tau[[length(tau) - 1L]]) / 2)
}

app_joint_regime_d19_read_contract <- function(control_root = app_path()) {
  table <- app_read_csv(app_joint_regime_d19_contract_path(control_root))
  app_check_required_columns(table, c("section", "name", "value", "type", "description"),
    "regime dense-19 VB contract")
  if (anyDuplicated(table$name)) stop("Dense-19 contract fields are duplicated.",
    call. = FALSE)
  value <- function(name) {
    row <- table[table$name == name, , drop = FALSE]
    if (nrow(row) != 1L) stop(sprintf("Dense-19 field '%s' is not unique.", name),
      call. = FALSE)
    as.character(row$value[[1L]])
  }
  numvec <- function(name) as.numeric(strsplit(value(name), ";", fixed = TRUE)[[1L]])
  charvec <- function(name) strsplit(value(name), ";", fixed = TRUE)[[1L]]
  bool <- function(name) identical(tolower(value(name)), "true")
  out <- list(
    table = table, version = value("contract_version"), run_tag = value("run_tag"),
    scenario_id = value("scenario_id"), scientific_branch = value("required_scientific_branch"),
    scientific_head = value("required_scientific_head"),
    score_branch = value("required_score_branch"), score_head = value("required_score_head"),
    scientific_runtime_relative = value("scientific_runtime_relative"),
    score_runtime_relative = value("score_runtime_relative"),
    design_sha256 = value("required_design_sha256"),
    fixture_sha256 = value("required_fixture_sha256"),
    selected_sha256 = value("required_selected_spec_sha256"),
    design_spec_sha256 = value("required_design_spec_sha256"),
    packet_sha256 = value("required_vb_packet_sha256"),
    packet_manifest_sha256 = value("required_vb_manifest_sha256"),
    base_sha256 = value("required_base_contract_sha256"),
    oracle_manifest_sha256 = value("required_oracle_manifest_sha256"),
    oracle_plan_sha256 = value("required_oracle_plan_sha256"),
    oracle_shard_sha256 = charvec("required_oracle_shard_sha256"),
    mixture_sha256 = value("required_predictive_mixture_sha256"),
    oracle_module_sha256 = value("required_dgp_oracle_sha256"),
    quantile_module_sha256 = value("required_quantile_fit_sha256"),
    qvp_sha256 = value("required_qvp_sha256"),
    tau7 = numvec("reference_quantile_grid"),
    weights7 = numvec("reference_trapezoidal_weights"),
    tau19 = numvec("dense_quantile_grid"),
    weights19 = numvec("dense_trapezoidal_weights"),
    fit_rows = as.integer(value("fit_rows")),
    evaluation_rows = as.integer(value("evaluation_rows")),
    model_id = value("model_id"), likelihood = value("likelihood_family"),
    inference = value("inference_method"), p = as.integer(value("retained_state_dimension")),
    normal_tau0 = as.numeric(value("normal_rhs_tau0")),
    quantile_tau0 = as.numeric(value("quantile_rhs_tau0")),
    zeta2 = as.numeric(value("rhs_zeta2")), max_iter = as.integer(value("vb_max_iter")),
    min_iter = as.integer(value("vb_min_iter")), tolerance = as.numeric(value("vb_tolerance")),
    rhs_inner = as.integer(value("rhs_vb_inner")), a_sigma = as.numeric(value("a_sigma")),
    b_sigma = as.numeric(value("b_sigma")), max_dense = as.integer(value("max_dense_dimension")),
    initializer = value("inserted_level_initializer"), operator = value("forecast_operator"),
    tail_rule = value("tail_rule"), tail_cap = as.numeric(value("tail_slope_cap_multiplier")),
    posterior_draws = as.integer(value("posterior_draws")),
    inner_paths = as.integer(value("inner_paths_per_draw")),
    particles = as.integer(value("posterior_particles")),
    report_uniforms = as.integer(value("report_uniform_count")),
    beta_seed = as.integer(value("beta_draw_seed")),
    propagation_seed = as.integer(value("propagation_seed")),
    primary_comparison = value("primary_comparison"), oracle_shards = as.integer(value("shards")),
    oracle_paths = as.integer(value("total_paths")),
    oracle_split_tolerance = as.numeric(value("split_half_tolerance")),
    oracle_h1_tolerance = as.numeric(value("horizon1_analytic_tolerance")),
    one_shot = bool("one_shot_exploratory"), automatic_promotion = bool("automatic_promotion"),
    independent_forbidden = bool("independent_comparator_forbidden"),
    mcmc_forbidden = bool("mcmc_forbidden"), article_forbidden = bool("article_changes_forbidden"),
    overleaf_forbidden = bool("overleaf_forbidden"), host = value("required_hostname"),
    maximum_workers = as.integer(value("maximum_physical_workers")),
    minimum_reserved = as.integer(value("minimum_reserved_physical_cores")),
    minimum_data = as.numeric(value("minimum_data_free_gib")),
    minimum_memory = as.numeric(value("minimum_available_memory_gib")),
    r_version = value("pinned_r_version"))
  hashes <- c(out$design_sha256, out$fixture_sha256, out$selected_sha256,
    out$design_spec_sha256, out$packet_sha256, out$packet_manifest_sha256,
    out$base_sha256, out$oracle_manifest_sha256, out$oracle_plan_sha256,
    out$oracle_shard_sha256, out$mixture_sha256, out$oracle_module_sha256,
    out$quantile_module_sha256, out$qvp_sha256)
  shared <- match(out$tau7, out$tau19)
  valid <- identical(out$version, "joint_qdesn_regime_dense19_vb_al_v1") &&
    identical(out$scenario_id, "regime_shift") && length(out$tau7) == 7L &&
    length(out$tau19) == 19L && all(diff(out$tau7) > 0) && all(diff(out$tau19) > 0) &&
    !anyNA(shared) && identical(out$tau19[shared], out$tau7) &&
    isTRUE(all.equal(out$weights7, app_joint_regime_d19_weights(out$tau7), tolerance = 1e-14)) &&
    isTRUE(all.equal(out$weights19, app_joint_regime_d19_weights(out$tau19), tolerance = 1e-14)) &&
    isTRUE(all.equal(sum(out$weights7), .9, tolerance = 1e-14)) &&
    isTRUE(all.equal(sum(out$weights19), .9, tolerance = 1e-14)) &&
    out$fit_rows == 1300L && out$evaluation_rows == 990L && out$p == 72L &&
    out$max_dense == length(out$tau19) * out$p && out$particles ==
      out$posterior_draws * out$inner_paths && out$oracle_shards == 8L &&
    length(out$oracle_shard_sha256) == out$oracle_shards && out$oracle_paths == 32768L &&
    identical(out$model_id, "joint_qdesn_rhs") && identical(out$likelihood, "AL") &&
    identical(out$inference, "VB") && identical(out$operator, "posterior_predictive_mixture") &&
    identical(out$tail_rule, "exponential_tail") && out$one_shot &&
    !out$automatic_promotion && out$independent_forbidden && out$mcmc_forbidden &&
    out$article_forbidden && out$overleaf_forbidden && out$maximum_workers == 1L &&
    all(grepl("^[0-9a-f]{64}$", hashes))
  if (!valid) stop("Regime dense-19 VB contract is malformed.", call. = FALSE)
  out$shared_index <- shared
  out
}

app_joint_regime_d19_git_state <- function(root) {
  root <- normalizePath(root, mustWork = TRUE)
  get <- function(...) {
    ans <- system2("git", c("-C", root, ...), stdout = TRUE, stderr = TRUE)
    if (!length(ans) || !is.null(attr(ans, "status"))) stop("Could not read Git state.",
      call. = FALSE)
    trimws(ans[[1L]])
  }
  data.frame(branch = get("branch", "--show-current"), head = get("rev-parse", "HEAD"),
    stringsAsFactors = FALSE)
}

app_joint_regime_d19_runtime_root <- function(control_root, contract = NULL) {
  if (is.null(contract)) contract <- app_joint_regime_d19_read_contract(control_root)
  file.path(control_root, "application", "cache", contract$run_tag)
}

app_joint_regime_d19_source_paths <- function(scientific_root, score_root, contract) {
  scenario <- file.path(scientific_root, contract$scientific_runtime_relative)
  score <- file.path(score_root, contract$score_runtime_relative)
  final <- file.path(scenario, "final")
  packet_worker <- file.path(scenario, "final_vb_workers", "worker_00001")
  list(
    scenario = scenario, score = score,
    design = file.path(final, "design.rds"),
    fixture = file.path(final, "article_fixture.rds"),
    selected = file.path(final, "selected_spec.csv"),
    design_spec = file.path(final, "design_spec.csv"),
    packet = file.path(packet_worker, "vb_packet.rds"),
    packet_manifest = file.path(packet_worker, "artifact_manifest.csv"),
    base = file.path(dirname(dirname(scenario)), "stronger_window_base_contract.csv"),
    oracle_manifest = file.path(score, "oracle_final_manifest.csv"),
    oracle_plan = file.path(score, "oracle_plan.csv"),
    oracle_decision = file.path(score, "oracle_decision.csv"),
    oracle_shards = file.path(score, "oracle_workers",
      sprintf("worker_%04d", seq_len(contract$oracle_shards)), "oracle_shard.rds"))
}

app_joint_regime_d19_verify_sources <- function(scientific_root, score_root,
    control_root = app_path()) {
  contract <- app_joint_regime_d19_read_contract(control_root)
  scientific_root <- normalizePath(scientific_root, mustWork = TRUE)
  score_root <- normalizePath(score_root, mustWork = TRUE)
  scientific_git <- app_joint_regime_d19_git_state(scientific_root)
  score_git <- app_joint_regime_d19_git_state(score_root)
  app_joint_regime_d19_require(scientific_git$branch[[1L]] == contract$scientific_branch &&
    scientific_git$head[[1L]] == contract$scientific_head,
    "selected-model source worktree is not frozen")
  app_joint_regime_d19_require(score_git$branch[[1L]] == contract$score_branch &&
    score_git$head[[1L]] == contract$score_head,
    "oracle source worktree is not frozen")
  paths <- app_joint_regime_d19_source_paths(scientific_root, score_root, contract)
  files <- c(paths[c("design", "fixture", "selected", "design_spec", "packet",
    "packet_manifest", "base", "oracle_manifest", "oracle_plan")],
    as.list(paths$oracle_shards))
  app_joint_regime_d19_require(all(file.exists(unlist(files, use.names = FALSE))),
    "one or more frozen source artifacts are absent")
  expected <- c(contract$design_sha256, contract$fixture_sha256,
    contract$selected_sha256, contract$design_spec_sha256, contract$packet_sha256,
    contract$packet_manifest_sha256, contract$base_sha256,
    contract$oracle_manifest_sha256, contract$oracle_plan_sha256,
    contract$oracle_shard_sha256)
  observed <- vapply(unlist(files, use.names = FALSE), app_sha256_file, character(1L))
  app_joint_regime_d19_require(identical(unname(observed), expected),
    "frozen source artifact identity changed")
  module_paths <- c(
    mixture = file.path(control_root, "application", "R",
      "joint_qdesn_recursive_predictive_mixture.R"),
    oracle = file.path(control_root, "application", "R", "joint_qdesn_recursive_dgp_oracle.R"),
    quantile = file.path(control_root, "application", "R",
      "joint_qdesn_stronger_window_quantile.R"),
    qvp = file.path(control_root, "application", "R", "joint_qvp_qdesn.R"))
  module_expected <- c(contract$mixture_sha256, contract$oracle_module_sha256,
    contract$quantile_module_sha256, contract$qvp_sha256)
  app_joint_regime_d19_require(identical(unname(vapply(module_paths,
    app_sha256_file, character(1L))), module_expected),
    "frozen numerical implementation changed")
  decision <- app_read_csv(paths$oracle_decision)
  app_joint_regime_d19_require(nrow(decision) == 1L &&
    decision$status[[1L]] == "DGP_ORACLE_COMPLETE_SCORE_READY" &&
    as.integer(decision$shards[[1L]]) == contract$oracle_shards &&
    as.integer(decision$paths[[1L]]) == contract$oracle_paths &&
    as.integer(decision$evaluation_rows[[1L]]) == contract$evaluation_rows,
    "DGP oracle stage is not finalized")
  list(contract = contract, paths = paths, scientific_git = scientific_git,
    score_git = score_git, artifact_sha256 = observed)
}

app_joint_regime_d19_prepare <- function(scientific_root, score_root,
    control_root = app_path()) {
  source <- app_joint_regime_d19_verify_sources(scientific_root, score_root, control_root)
  contract <- source$contract
  runtime <- app_joint_regime_d19_runtime_root(control_root, contract)
  if (dir.exists(runtime) && length(list.files(runtime, all.files = TRUE, no.. = TRUE))) {
    stop("Dense-19 runtime already exists; refusing to overwrite it.", call. = FALSE)
  }
  app_ensure_dir(runtime)
  localized <- c(
    design7 = file.path(runtime, "source_design_k7.rds"),
    fixture7 = file.path(runtime, "source_fixture_k7.rds"),
    selected = file.path(runtime, "selected_spec.csv"),
    design_spec = file.path(runtime, "design_spec.csv"),
    packet7 = file.path(runtime, "source_vb_packet_k7.rds"),
    base = file.path(runtime, "stronger_window_base_contract.csv"))
  source_files <- unlist(source$paths[c("design", "fixture", "selected", "design_spec",
    "packet", "base")], use.names = FALSE)
  copied <- mapply(file.copy, source_files, localized,
    MoreArgs = list(overwrite = FALSE), SIMPLIFY = TRUE)
  app_joint_regime_d19_require(all(copied), "could not localize frozen source inputs")

  fixture7 <- readRDS(localized[["fixture7"]])
  design7 <- readRDS(localized[["design7"]])
  design_spec <- app_read_csv(localized[["design_spec"]])
  base <- app_joint_sw_read_contract(localized[["base"]])
  registry <- fixture7$registry_row
  registry$tau_grid <- paste(format(contract$tau19, digits = 17L, trim = TRUE,
    scientific = FALSE), collapse = ",")
  registry$seed_role <- "regime_dense19_vb_al_one_shot_sensitivity"
  fixture19 <- app_joint_qdesn_fixture_from_registry_row(registry)
  fixture19$registry_row <- registry
  design19 <- app_joint_pure_full_design(fixture19, design_spec, base)
  app_joint_regime_d19_require(identical(as.numeric(design19$tau), contract$tau19) &&
    length(design19$train_local) == contract$fit_rows &&
    nrow(design19$forecast_map) == contract$evaluation_rows &&
    identical(design19$forecast_map, design7$forecast_map) &&
    identical(design19$train_local, design7$train_local) &&
    max(abs(fixture19$y - fixture7$y)) == 0 &&
    max(abs(fixture19$mu - fixture7$mu)) == 0 &&
    max(abs(fixture19$sigma - fixture7$sigma)) == 0 &&
    max(abs(design19$Z - design7$Z)) <= 1e-12 && ncol(design19$Z) == contract$p &&
    max(abs(design19$true_q[, contract$shared_index, drop = FALSE] -
      design7$true_q)) <= 1e-12,
    "dense-grid fixture or design differs beyond the quantile grid")
  fixture19_path <- file.path(runtime, "fixture_k19.rds")
  design19_path <- file.path(runtime, "design_k19.rds")
  saveRDS(fixture19, fixture19_path, version = 3L, compress = "xz")
  saveRDS(design19, design19_path, version = 3L, compress = "xz")
  binding <- data.frame(
    source_role = c("selected_model", "finalized_oracle"),
    branch = c(contract$scientific_branch, contract$score_branch),
    head = c(contract$scientific_head, contract$score_head),
    worktree = c(normalizePath(scientific_root), normalizePath(score_root)),
    stringsAsFactors = FALSE)
  binding_path <- app_write_csv(binding, file.path(runtime, "source_binding.csv"))
  plan <- data.frame(worker_id = 1L, scenario_id = contract$scenario_id,
    model_id = contract$model_id, likelihood_family = contract$likelihood,
    inference_method = contract$inference, grid_levels = length(contract$tau19),
    inserted_levels = length(setdiff(contract$tau19, contract$tau7)),
    protected_selection_forbidden = TRUE, component_seed = contract$beta_seed,
    stringsAsFactors = FALSE)
  plan_path <- app_write_csv(plan, file.path(runtime, "worker_plan.csv"))
  readiness <- data.frame(status = "DENSE19_VB_AL_PREPARED_NOT_LAUNCHED",
    reference_levels = length(contract$tau7), dense_levels = length(contract$tau19),
    fit_rows = contract$fit_rows, evaluation_rows = contract$evaluation_rows,
    dgp_simulation_required = FALSE, mcmc_launched = FALSE,
    article_updated = FALSE, authoritative_replacement = FALSE,
    stringsAsFactors = FALSE)
  readiness_path <- app_write_csv(readiness, file.path(runtime, "readiness.csv"))
  manifest <- app_joint_shared_write_manifest(runtime, c(localized,
    fixture19 = fixture19_path, design19 = design19_path, binding = binding_path,
    plan = plan_path, readiness = readiness_path), filename = "preparation_manifest.csv")
  verified <- app_joint_shared_verify_manifest(runtime, manifest)
  app_joint_regime_d19_require(nrow(verified) == 11L && all(verified$verified),
    "preparation manifest failed")
  readiness
}

app_joint_regime_d19_normal <- function(packet, design, fixture, contract) {
  normal <- packet$normal
  tr <- design$train_local
  slopes <- as.numeric(normal$initializer$beta_mean)
  covariance <- as.matrix(normal$initializer$beta_cov)
  residual_sd <- as.numeric(normal$initializer$residual_sd)
  intercept <- as.numeric(normal$normal_fit$beta_mean[[1L]])
  alpha <- intercept + residual_sd * stats::qnorm(contract$tau19)
  location <- as.numeric(design$Z[tr, , drop = FALSE] %*% slopes)
  qhat <- matrix(location, nrow = length(tr), ncol = length(contract$tau19)) +
    matrix(alpha, nrow = length(tr), ncol = length(contract$tau19), byrow = TRUE)
  sigma <- vapply(seq_along(contract$tau19), function(k) max(
    mean(app_check_loss(design$y[tr], qhat[, k], contract$tau19[[k]])),
    residual_sd * 1e-4, 1e-8), numeric(1L))
  normal$initializer$beta_mean <- slopes
  normal$initializer$beta_cov <- covariance
  normal$initializer$alpha_mean <- alpha
  normal$initializer$sigma_mean <- sigma
  normal$initializer$tau <- contract$tau19
  normal$initializer$zeta2 <- contract$zeta2
  normal$initializer$source <- "frozen_k7_normal_rhs_extended_analytically_to_k19"
  normal$rhs_tau0 <- contract$quantile_tau0
  normal
}

app_joint_regime_d19_interpolate_init <- function(tau, source_fits, tau7, normal) {
  lower_tau <- max(tau7[tau7 < tau])
  upper_tau <- min(tau7[tau7 > tau])
  lower <- source_fits[[sprintf("%.2f", lower_tau)]]
  upper <- source_fits[[sprintf("%.2f", upper_tau)]]
  weight <- (tau - lower_tau) / (upper_tau - lower_tau)
  k <- match(tau, normal$initializer$tau)
  covariance <- (1 - weight) * as.matrix(lower$beta_cov) +
    weight * as.matrix(upper$beta_cov)
  covariance <- (covariance + t(covariance)) / 2
  list(beta_mean = (1 - weight) * as.numeric(lower$beta_mean) +
      weight * as.numeric(upper$beta_mean),
    beta_cov = covariance, alpha_mean = normal$initializer$alpha_mean[[k]],
    sigma_mean = (1 - weight) * lower$sigma_mean[[1L]] +
      weight * upper$sigma_mean[[1L]],
    rhs_state = if (weight <= .5) lower$rhs_state else upper$rhs_state,
    iterations_completed = 0L, interpolation_lower_tau = lower_tau,
    interpolation_upper_tau = upper_tau, interpolation_weight = weight)
}

app_joint_regime_d19_fit <- function(runtime, contract) {
  design <- readRDS(file.path(runtime, "design_k19.rds"))
  fixture <- readRDS(file.path(runtime, "fixture_k19.rds"))
  packet7 <- readRDS(file.path(runtime, "source_vb_packet_k7.rds"))
  base <- app_joint_sw_read_contract(file.path(runtime, "stronger_window_base_contract.csv"))
  normal <- app_joint_regime_d19_normal(packet7, design, fixture, contract)
  controls <- app_joint_swq_controls(base)
  controls$tau <- contract$tau19
  controls$rhs_slab_fixed <- TRUE
  controls$rhs_slab_variance <- contract$zeta2
  controls$vb_tolerance <- contract$tolerance
  controls$quantile_max_iter <- contract$max_iter
  controls$median_max_iter <- contract$max_iter
  controls$rhs_vb_inner <- contract$rhs_inner
  controls$rhs_freeze_iters <- 0L
  controls$max_dense_dim <- contract$max_dense
  controls$a_sigma <- contract$a_sigma
  controls$b_sigma <- contract$b_sigma
  source_fits <- packet7$independent_qdesn_rhs
  app_joint_regime_d19_require(identical(as.numeric(packet7$joint_qdesn_rhs$tau),
    contract$tau7) && identical(as.numeric(normal$initializer$tau), contract$tau19),
    "source packet grids are malformed")
  fits <- setNames(vector("list", length(contract$tau19)),
    sprintf("%.8f", contract$tau19))
  for (tau in contract$tau7) {
    fits[[sprintf("%.8f", tau)]] <- source_fits[[sprintf("%.2f", tau)]]
  }
  inserted <- setdiff(contract$tau19, contract$tau7)
  inserted_summary <- vector("list", length(inserted))
  for (i in seq_along(inserted)) {
    tau <- inserted[[i]]
    init <- app_joint_regime_d19_interpolate_init(tau, source_fits, contract$tau7, normal)
    started <- proc.time()[[3L]]
    fit <- app_joint_swq_fit_al(design, normal, controls, tau, init, contract$max_iter)
    fits[[sprintf("%.8f", tau)]] <- fit
    inserted_summary[[i]] <- data.frame(tau = tau,
      lower_tau = init$interpolation_lower_tau,
      upper_tau = init$interpolation_upper_tau,
      interpolation_weight = init$interpolation_weight,
      converged = isTRUE(fit$converged),
      iterations = as.integer(fit$iterations_completed %||% NA_integer_),
      finite = app_joint_regime_fvb_finite(fit),
      runtime_seconds = proc.time()[[3L]] - started, stringsAsFactors = FALSE)
  }
  app_joint_regime_d19_require(all(vapply(fits, app_joint_regime_fvb_finite, logical(1L))),
    "one or more 19-level initializer components are nonfinite")
  stacked <- app_joint_regime_fvb_stack(fits)
  started <- proc.time()[[3L]]
  joint <- app_joint_qvp_fit_al_vb_tiny(
    y = design$y[design$train_local], Z = design$Z[design$train_local, , drop = FALSE],
    tau = contract$tau19, max_iter = contract$max_iter, tol = contract$tolerance,
    kappa = 1, tau0 = contract$quantile_tau0, zeta2 = contract$zeta2,
    anchor_tau0 = contract$quantile_tau0, innovation_tau0 = contract$quantile_tau0,
    anchor_init_tau = contract$quantile_tau0,
    innovation_init_tau = contract$quantile_tau0,
    anchor_zeta2 = contract$zeta2, innovation_zeta2 = contract$zeta2,
    slab_fixed = TRUE, a_sigma = contract$a_sigma, b_sigma = contract$b_sigma,
    alpha_prior_mean = normal$initializer$alpha_mean,
    alpha_prior_sd = rep(normal$initializer$alpha_prior_sd, length(contract$tau19)),
    alpha_min_spacing = 0, max_dense_dim = contract$max_dense,
    rhs_vb_inner = contract$rhs_inner, rhs_freeze_iters = 0L,
    init = app_joint_shared_quantile_reset_init(stacked))
  joint_seconds <- proc.time()[[3L]] - started
  app_joint_regime_d19_require(app_joint_regime_fvb_finite(joint) &&
    length(joint$beta_mean) == contract$max_dense &&
    identical(as.numeric(joint$tau), contract$tau19),
    "joint dense-19 AL VB fit is malformed")
  packet19 <- list(
    independent_qdesn_rhs = lapply(fits, app_joint_shared_quantile_compact_fit),
    joint_qdesn_rhs = app_joint_shared_quantile_compact_fit(joint), normal = normal,
    prior_profile = data.frame(tau = contract$tau19,
      normal_rhs_tau0 = contract$normal_tau0, rhs_tau0 = contract$quantile_tau0,
      rhs_zeta2 = contract$zeta2, stringsAsFactors = FALSE),
    candidate_id = packet7$candidate_id, selected_model_id = packet7$selected_model_id,
    grid_sensitivity = "nested_k19_one_shot_exploratory")
  component <- rbind(
    data.frame(tau = contract$tau7, source = "frozen_k7_component",
      converged = vapply(source_fits, function(x) isTRUE(x$converged), logical(1L)),
      iterations = vapply(source_fits, function(x) as.integer(
        x$iterations_completed %||% NA_integer_), integer(1L)), finite = TRUE,
      runtime_seconds = 0, stringsAsFactors = FALSE),
    transform(app_bind_rows_fill(inserted_summary), source = "inserted_k19_refit")[,
      c("tau", "source", "converged", "iterations", "finite", "runtime_seconds")])
  component <- component[order(component$tau), , drop = FALSE]
  list(packet7 = packet7, packet19 = packet19, joint = joint, fits = fits,
    normal = normal, design = design, fixture = fixture, component = component,
    inserted = app_bind_rows_fill(inserted_summary), joint_seconds = joint_seconds)
}

app_joint_regime_d19_qhat_draw <- function(beta, alpha, Z, tau) {
  beta <- as.numeric(beta); alpha <- as.numeric(alpha); Z <- as.matrix(Z)
  p <- ncol(Z); K <- length(tau)
  app_joint_regime_d19_require(length(beta) == p * K && length(alpha) == K,
    "VB draw does not align with the requested grid")
  out <- matrix(NA_real_, nrow(Z), K)
  for (k in seq_len(K)) {
    cols <- ((k - 1L) * p + 1L):(k * p)
    out[, k] <- alpha[[k]] + as.numeric(Z %*% beta[cols])
  }
  out
}

app_joint_regime_d19_fit_metrics <- function(qhat, design, fixture, tau, weights,
    action_id, posterior_draw_index = NA_integer_) {
  tr <- design$train_local
  qhat <- as.matrix(qhat)
  truth <- design$true_q[tr, match(tau, design$tau), drop = FALSE]
  monotone <- app_joint_qdesn_apply_monotone_contract(qhat, tau)
  contracted <- monotone$qhat_contract
  score <- app_joint_qdesn_postscore_score_matrix(contracted, design$y[tr],
    design$mu[tr], design$sigma[tr], fixture$registry_row, tau, weights)
  error <- contracted - truth
  opportunities <- nrow(qhat) * (length(tau) - 1L)
  data.frame(stage = "fit", action_id = action_id,
    posterior_draw_index = posterior_draw_index, grid_levels = length(tau),
    dgp_integrated_acrps = score$dgp_integrated_acrps,
    realized_acrps = score$realized_acrps,
    oracle_quantile_mae = mean(abs(error)), oracle_quantile_rmse = sqrt(mean(error^2)),
    raw_crossing_pairs = sum(monotone$raw_crossing$n_crossing_pairs),
    raw_crossing_opportunities = opportunities,
    raw_crossing_rate = sum(monotone$raw_crossing$n_crossing_pairs) / opportunities,
    contract_crossing_pairs = sum(monotone$contract_crossing$n_crossing_pairs),
    adjusted_quantiles = monotone$n_adjusted_quantiles, stringsAsFactors = FALSE)
}

app_joint_regime_d19_forecast_metrics <- function(qhat, oracle, tau, weights,
    action_id, posterior_draw_index = NA_integer_) {
  metrics <- app_joint_qmix_action_metrics(qhat, oracle, tau, weights)
  opportunities <- nrow(qhat) * (length(tau) - 1L)
  data.frame(stage = "forecast", action_id = action_id,
    posterior_draw_index = posterior_draw_index, grid_levels = length(tau),
    dgp_integrated_acrps = metrics$origin_marginal_dgp_integrated_acrps,
    realized_acrps = metrics$realized_acrps,
    oracle_quantile_mae = metrics$origin_marginal_oracle_quantile_mae,
    oracle_quantile_rmse = metrics$origin_marginal_oracle_quantile_rmse,
    raw_crossing_pairs = metrics$raw_crossing_pairs,
    raw_crossing_opportunities = opportunities,
    raw_crossing_rate = metrics$raw_crossing_pairs / opportunities,
    contract_crossing_pairs = metrics$contract_crossing_pairs,
    adjusted_quantiles = NA_integer_, stringsAsFactors = FALSE)
}

app_joint_regime_d19_interval_summary <- function(draws) {
  metrics <- c("dgp_integrated_acrps", "realized_acrps", "oracle_quantile_mae",
    "oracle_quantile_rmse", "raw_crossing_rate")
  groups <- split(draws, interaction(draws$stage, draws$action_id, drop = TRUE))
  app_bind_rows_fill(lapply(groups, function(x) {
    rows <- lapply(metrics, function(metric) {
      value <- as.numeric(x[[metric]])
      quantile <- stats::quantile(value, c(.025, .5, .975), names = FALSE, type = 8)
      data.frame(stage = x$stage[[1L]], action_id = x$action_id[[1L]],
        grid_levels = x$grid_levels[[1L]], metric = metric, posterior_draws = length(value),
        posterior_mean = mean(value), posterior_median = quantile[[2L]],
        posterior_lower_95 = quantile[[1L]], posterior_upper_95 = quantile[[3L]],
        interval_interpretation = "posterior_score_interval_not_sampling_confidence_interval",
        stringsAsFactors = FALSE)
    })
    app_bind_rows_fill(rows)
  }))
}

app_joint_regime_d19_oracles <- function(paths, fixture19, contract) {
  oracle19 <- app_joint_recursive_combine_oracle_shards(paths$oracle_shards, fixture19,
    contract$tau19, contract$weights19, contract$oracle_h1_tolerance,
    contract$oracle_split_tolerance)
  app_joint_regime_d19_require(oracle19$diagnostics$status[[1L]] == "pass" &&
    oracle19$n_paths == contract$oracle_paths,
    "dense-grid oracle precision gate failed")
  oracle7 <- oracle19
  oracle7$tau <- contract$tau7
  oracle7$weights <- contract$weights7
  oracle7$true_q <- t(apply(oracle19$sorted_response, 2L, stats::quantile,
    probs = contract$tau7, names = FALSE, type = 8))
  list(reference = oracle7, dense = oracle19)
}

app_joint_regime_d19_path_rows <- function(action_id, qhat, oracle, tau) {
  map <- oracle$forecast_map
  app_bind_rows_fill(lapply(seq_along(tau), function(k) data.frame(
    action_id = action_id, grid_levels = length(tau),
    origin_index = map$origin_index, horizon = map$horizon,
    full_time_index = map$full_time_index, tau = tau[[k]],
    observed_y = oracle$observed_y, qhat = qhat[, k], true_quantile = oracle$true_q[, k],
    stringsAsFactors = FALSE)))
}

app_joint_regime_d19_run <- function(scientific_root, score_root,
    control_root = app_path()) {
  source <- app_joint_regime_d19_verify_sources(scientific_root, score_root, control_root)
  contract <- source$contract
  runtime <- app_joint_regime_d19_runtime_root(control_root, contract)
  preparation <- file.path(runtime, "preparation_manifest.csv")
  app_joint_regime_d19_require(file.exists(preparation) &&
    all(app_joint_shared_verify_manifest(runtime, preparation)$verified),
    "prepared runtime does not verify")
  expected_head <- Sys.getenv("JOINT_REGIME_DENSE19_CONTROL_HEAD", unset = "")
  control_git <- app_joint_regime_d19_git_state(control_root)
  app_joint_regime_d19_require(nzchar(expected_head) &&
    control_git$head[[1L]] == expected_head,
    "control commit is not explicitly pinned")
  out <- file.path(runtime, "worker_0001")
  if (file.exists(file.path(out, "DONE"))) return(invisible(out))
  tmp <- paste0(out, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE)
  app_ensure_dir(tmp)
  started <- Sys.time()
  captured <- tryCatch(app_joint_sw_capture_warnings(function() {
    fit <- app_joint_regime_d19_fit(runtime, contract)
    design7 <- readRDS(file.path(runtime, "source_design_k7.rds"))
    fixture7 <- readRDS(file.path(runtime, "source_fixture_k7.rds"))
    selected <- app_read_csv(file.path(runtime, "design_spec.csv"))
    design19 <- fit$design
    fixture19 <- fit$fixture

    q7 <- app_joint_qdesn_predict_fit(fit$packet7$joint_qdesn_rhs,
      design7$Z[design7$train_local, , drop = FALSE], contract$tau7)
    q19 <- app_joint_qdesn_predict_fit(fit$joint,
      design19$Z[design19$train_local, , drop = FALSE], contract$tau19)
    canonical_fit <- app_bind_rows_fill(list(
      app_joint_regime_d19_fit_metrics(q7, design7, fixture7, contract$tau7,
        contract$weights7, "reference_k7"),
      app_joint_regime_d19_fit_metrics(q19[, contract$shared_index, drop = FALSE],
        design7, fixture7, contract$tau7, contract$weights7, "dense_k19_shared7"),
      app_joint_regime_d19_fit_metrics(q19, design19, fixture19, contract$tau19,
        contract$weights19, "dense_k19_full19")))

    draws7 <- app_joint_swscore_vb_draws(fit$packet7, contract$model_id,
      contract$posterior_draws, contract$beta_seed)
    draws19 <- app_joint_swscore_vb_draws(fit$packet19, contract$model_id,
      contract$posterior_draws, contract$beta_seed + 1L)
    fit_draws <- vector("list", contract$posterior_draws * 3L)
    at <- 0L
    for (s in seq_len(contract$posterior_draws)) {
      at <- at + 1L
      q <- app_joint_regime_d19_qhat_draw(draws7$beta[s, ], draws7$alpha[s, ],
        design7$Z[design7$train_local, , drop = FALSE], contract$tau7)
      fit_draws[[at]] <- app_joint_regime_d19_fit_metrics(q, design7, fixture7,
        contract$tau7, contract$weights7, "reference_k7", s)
      at <- at + 1L
      q <- app_joint_regime_d19_qhat_draw(draws19$beta[s, ], draws19$alpha[s, ],
        design19$Z[design19$train_local, , drop = FALSE], contract$tau19)
      fit_draws[[at]] <- app_joint_regime_d19_fit_metrics(
        q[, contract$shared_index, drop = FALSE], design7, fixture7,
        contract$tau7, contract$weights7, "dense_k19_shared7", s)
      at <- at + 1L
      fit_draws[[at]] <- app_joint_regime_d19_fit_metrics(q, design19, fixture19,
        contract$tau19, contract$weights19, "dense_k19_full19", s)
    }
    fit_draws <- app_bind_rows_fill(fit_draws)

    oracles <- app_joint_regime_d19_oracles(source$paths, fixture19, contract)
    set.seed(contract$propagation_seed)
    uniforms <- matrix(stats::runif(contract$particles * contract$evaluation_rows),
      nrow = contract$particles, ncol = contract$evaluation_rows)
    report_uniforms <- (seq_len(contract$report_uniforms) - .5) /
      contract$report_uniforms
    forecast7 <- app_joint_qmix_particle_forecast(design7, fixture7, selected,
      draws7$beta, draws7$alpha, uniforms, contract$inner_paths, contract$tail_rule,
      report_uniforms, contract$tail_cap)
    forecast19 <- app_joint_qmix_particle_forecast(design19, fixture19, selected,
      draws19$beta, draws19$alpha, uniforms, contract$inner_paths, contract$tail_rule,
      report_uniforms, contract$tail_cap)
    canonical_forecast <- app_bind_rows_fill(list(
      app_joint_regime_d19_forecast_metrics(forecast7$canonical_q,
        oracles$reference, contract$tau7, contract$weights7, "reference_k7"),
      app_joint_regime_d19_forecast_metrics(
        forecast19$canonical_q[, contract$shared_index, drop = FALSE],
        oracles$reference, contract$tau7, contract$weights7, "dense_k19_shared7"),
      app_joint_regime_d19_forecast_metrics(forecast19$canonical_q, oracles$dense,
        contract$tau19, contract$weights19, "dense_k19_full19")))
    forecast_draws <- app_bind_rows_fill(lapply(seq_len(contract$posterior_draws),
      function(s) app_bind_rows_fill(list(
        app_joint_regime_d19_forecast_metrics(forecast7$posterior_q[, , s],
          oracles$reference, contract$tau7, contract$weights7, "reference_k7", s),
        app_joint_regime_d19_forecast_metrics(
          forecast19$posterior_q[, contract$shared_index, s, drop = FALSE][, , 1L],
          oracles$reference, contract$tau7, contract$weights7,
          "dense_k19_shared7", s),
        app_joint_regime_d19_forecast_metrics(forecast19$posterior_q[, , s],
          oracles$dense, contract$tau19, contract$weights19,
          "dense_k19_full19", s)))))
    intervals <- app_joint_regime_d19_interval_summary(rbind(fit_draws, forecast_draws))
    canonical <- rbind(canonical_fit, canonical_forecast)
    comparable <- canonical[canonical$action_id %in%
      c("reference_k7", "dense_k19_shared7"), , drop = FALSE]
    comparison <- app_bind_rows_fill(lapply(split(comparable, comparable$stage), function(x) {
      reference <- x[x$action_id == "reference_k7", , drop = FALSE]
      dense <- x[x$action_id == "dense_k19_shared7", , drop = FALSE]
      data.frame(stage = x$stage[[1L]], comparison_id = contract$primary_comparison,
        dense_minus_reference_dgp_integrated_acrps =
          dense$dgp_integrated_acrps - reference$dgp_integrated_acrps,
        dense_minus_reference_realized_acrps = dense$realized_acrps - reference$realized_acrps,
        dense_minus_reference_oracle_quantile_mae =
          dense$oracle_quantile_mae - reference$oracle_quantile_mae,
        dense_minus_reference_oracle_quantile_rmse =
          dense$oracle_quantile_rmse - reference$oracle_quantile_rmse,
        reference_raw_crossing_rate = reference$raw_crossing_rate,
        dense_raw_crossing_rate = dense$raw_crossing_rate,
        promotion_authorized = FALSE, stringsAsFactors = FALSE)
    }))
    paths <- app_bind_rows_fill(list(
      app_joint_regime_d19_path_rows("reference_k7", forecast7$canonical_q,
        oracles$reference, contract$tau7),
      app_joint_regime_d19_path_rows("dense_k19_shared7",
        forecast19$canonical_q[, contract$shared_index, drop = FALSE],
        oracles$reference, contract$tau7),
      app_joint_regime_d19_path_rows("dense_k19_full19", forecast19$canonical_q,
        oracles$dense, contract$tau19)))
    list(fit = fit, canonical = canonical, fit_draws = fit_draws,
      forecast_draws = forecast_draws, intervals = intervals,
      comparison = comparison, paths = paths,
      forecast_diagnostics = rbind(transform(forecast7$diagnostics,
        action_id = "reference_k7"), transform(forecast19$diagnostics,
        action_id = "dense_k19_full19")), oracle_diagnostics = oracles$dense$diagnostics)
  }), error = identity)
  if (inherits(captured, "error")) {
    app_ensure_dir(out)
    writeLines(conditionMessage(captured), file.path(out, "failure.txt"))
    writeLines("failed", file.path(out, "FAILED"))
    unlink(tmp, recursive = TRUE, force = TRUE)
    stop(conditionMessage(captured), call. = FALSE)
  }
  result <- captured$value
  app_joint_regime_d19_require(nrow(result$canonical) == 6L &&
    all(is.finite(unlist(result$canonical[c("dgp_integrated_acrps", "realized_acrps",
      "oracle_quantile_mae", "oracle_quantile_rmse")], use.names = FALSE))) &&
    all(result$canonical$contract_crossing_pairs == 0L) &&
    nrow(result$intervals) == 30L && nrow(result$comparison) == 2L,
    "dense-grid comparison output failed its cardinality or finite gate")
  packet_path <- file.path(tmp, "dense19_vb_packet.rds")
  saveRDS(result$fit$packet19, packet_path, version = 3L, compress = "xz")
  warning_path <- app_write_csv(data.frame(warning_index = seq_along(captured$warnings),
    warning_message = as.character(captured$warnings), stringsAsFactors = FALSE),
    file.path(tmp, "warnings.csv"))
  provenance <- data.frame(control_head = control_git$head[[1L]],
    control_branch = control_git$branch[[1L]],
    selected_source_head = contract$scientific_head,
    oracle_source_head = contract$score_head, model_id = contract$model_id,
    likelihood_family = contract$likelihood, inference_method = contract$inference,
    reference_levels = length(contract$tau7), dense_levels = length(contract$tau19),
    evaluation_rows_used_for_selection = 0L, one_shot_exploratory = TRUE,
    automatic_promotion = FALSE, mcmc_launched = FALSE, article_updated = FALSE,
    runtime_seconds = as.numeric(difftime(Sys.time(), started, units = "secs")),
    stringsAsFactors = FALSE)
  files <- c(packet = packet_path,
    components = app_write_csv(result$fit$component, file.path(tmp, "component_summary.csv")),
    inserted = app_write_csv(result$fit$inserted, file.path(tmp, "inserted_level_summary.csv")),
    canonical = app_write_csv(result$canonical, file.path(tmp, "canonical_action_summary.csv")),
    fit_draws = app_write_csv(result$fit_draws, file.path(tmp, "fit_score_draws.csv")),
    forecast_draws = app_write_csv(result$forecast_draws,
      file.path(tmp, "forecast_score_draws.csv")),
    intervals = app_write_csv(result$intervals, file.path(tmp, "posterior_interval_summary.csv")),
    comparison = app_write_csv(result$comparison, file.path(tmp, "shared_grid_comparison.csv")),
    paths = app_write_csv(result$paths, file.path(tmp, "forecast_paths.csv")),
    forecast_diagnostics = app_write_csv(result$forecast_diagnostics,
      file.path(tmp, "forecast_diagnostics.csv")),
    oracle_diagnostics = app_write_csv(result$oracle_diagnostics,
      file.path(tmp, "oracle_diagnostics.csv")), warnings = warning_path,
    provenance = app_write_csv(provenance, file.path(tmp, "provenance.csv")))
  manifest <- app_joint_shared_write_manifest(tmp, files)
  verified <- app_joint_shared_verify_manifest(tmp, manifest)
  app_joint_regime_d19_require(nrow(verified) == length(files) && all(verified$verified),
    "worker artifact manifest failed")
  writeLines("completed", file.path(tmp, "DONE"))
  if (dir.exists(out)) unlink(out, recursive = TRUE, force = TRUE)
  if (!file.rename(tmp, out)) stop("Could not publish dense-19 worker.", call. = FALSE)
  invisible(out)
}

app_joint_regime_d19_finalize <- function(control_root = app_path()) {
  contract <- app_joint_regime_d19_read_contract(control_root)
  runtime <- app_joint_regime_d19_runtime_root(control_root, contract)
  worker <- file.path(runtime, "worker_0001")
  app_joint_regime_d19_require(file.exists(file.path(worker, "DONE")) &&
    !file.exists(file.path(worker, "FAILED")), "dense-19 worker is incomplete")
  manifest <- file.path(worker, "artifact_manifest.csv")
  verified <- app_joint_shared_verify_manifest(worker, manifest)
  app_joint_regime_d19_require(nrow(verified) == 13L && all(verified$verified),
    "dense-19 worker manifest does not verify")
  canonical <- app_read_csv(file.path(worker, "canonical_action_summary.csv"))
  intervals <- app_read_csv(file.path(worker, "posterior_interval_summary.csv"))
  comparison <- app_read_csv(file.path(worker, "shared_grid_comparison.csv"))
  provenance <- app_read_csv(file.path(worker, "provenance.csv"))
  app_joint_regime_d19_require(nrow(canonical) == 6L &&
    all(canonical$contract_crossing_pairs == 0L) && nrow(intervals) == 30L &&
    nrow(comparison) == 2L && nrow(provenance) == 1L &&
    provenance$evaluation_rows_used_for_selection[[1L]] == 0L &&
    !app_as_bool_vec(provenance$automatic_promotion)[[1L]],
    "dense-19 final scientific gate failed")
  final <- file.path(runtime, "final")
  if (dir.exists(final) && length(list.files(final, all.files = TRUE, no.. = TRUE))) {
    stop("Dense-19 final directory already exists; refusing to overwrite it.", call. = FALSE)
  }
  app_ensure_dir(final)
  names <- c("canonical_action_summary.csv", "posterior_interval_summary.csv",
    "shared_grid_comparison.csv", "component_summary.csv", "inserted_level_summary.csv",
    "forecast_diagnostics.csv", "oracle_diagnostics.csv", "provenance.csv")
  copied <- file.copy(file.path(worker, names), file.path(final, names), overwrite = FALSE)
  app_joint_regime_d19_require(all(copied), "could not localize final summaries")
  worker_manifest <- file.path(final, "worker_artifact_manifest.csv")
  app_joint_regime_d19_require(file.copy(manifest, worker_manifest, overwrite = FALSE),
    "could not localize worker manifest")
  decision <- data.frame(status = "DENSE19_VB_AL_COMPLETE_EXPLORATORY_REVIEW_READY",
    scenario_id = contract$scenario_id, model_id = contract$model_id,
    reference_levels = length(contract$tau7), dense_levels = length(contract$tau19),
    inserted_levels_fitted = length(setdiff(contract$tau19, contract$tau7)),
    evaluation_rows = contract$evaluation_rows, automatic_promotion = FALSE,
    authoritative_model = "reference_k7", independent_dense_fit = FALSE,
    mcmc_launched = FALSE, article_updated = FALSE, stringsAsFactors = FALSE)
  decision_path <- app_write_csv(decision, file.path(final, "decision.csv"))
  files <- c(setNames(file.path(final, names), sub("\\.csv$", "", names)),
    worker_manifest = worker_manifest, decision = decision_path)
  final_manifest <- app_joint_shared_write_manifest(final, files,
    filename = "final_manifest.csv")
  receipt <- app_joint_shared_verify_manifest(final, final_manifest)
  app_joint_regime_d19_require(nrow(receipt) == length(files) && all(receipt$verified),
    "dense-19 final manifest failed")
  app_write_csv(receipt, file.path(final, "final_manifest_verification.csv"))
  decision
}

app_joint_regime_d19_status <- function(control_root = app_path()) {
  contract <- app_joint_regime_d19_read_contract(control_root)
  runtime <- app_joint_regime_d19_runtime_root(control_root, contract)
  worker <- file.path(runtime, "worker_0001")
  final <- file.path(runtime, "final", "decision.csv")
  data.frame(run_tag = contract$run_tag, expected = 1L,
    completed = as.integer(file.exists(file.path(worker, "DONE"))),
    failed = as.integer(file.exists(file.path(worker, "FAILED")) ||
      file.exists(file.path(worker, "failure.txt"))),
    remaining = as.integer(!file.exists(file.path(worker, "DONE")) &&
      !file.exists(file.path(worker, "FAILED"))),
    status = if (file.exists(final)) app_read_csv(final)$status[[1L]] else if
      (file.exists(file.path(worker, "FAILED"))) "failed" else if
      (file.exists(file.path(worker, "DONE"))) "worker_complete_finalization_pending" else if
      (file.exists(file.path(runtime, "preparation_manifest.csv"))) "prepared_or_running" else
      "not_prepared", stringsAsFactors = FALSE)
}
