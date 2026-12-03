# Nested K73 joint AL VB sensitivity for the frozen regime-shift K19 model.

app_joint_regime_d73_contract_path <- function(control_root = app_path()) {
  file.path(control_root, "application", "config",
    "joint_qdesn_regime_dense73_vb_al_v1.csv")
}

app_joint_regime_d73_require <- function(ok, message) {
  if (!isTRUE(ok)) stop(paste("JOINT_REGIME_DENSE73_VB_AL:", message), call. = FALSE)
}

app_joint_regime_d73_weights <- function(tau) {
  tau <- as.numeric(tau)
  c((tau[[2L]] - tau[[1L]]) / 2,
    (tau[3:length(tau)] - tau[1:(length(tau) - 2L)]) / 2,
    (tau[[length(tau)]] - tau[[length(tau) - 1L]]) / 2)
}

app_joint_regime_d73_read_contract <- function(control_root = app_path()) {
  table <- app_read_csv(app_joint_regime_d73_contract_path(control_root))
  app_check_required_columns(table, c("section", "name", "value", "type", "description"),
    "regime dense-73 VB contract")
  if (anyDuplicated(table$name)) stop("Dense-73 contract fields are duplicated.",
    call. = FALSE)
  value <- function(name) {
    row <- table[table$name == name, , drop = FALSE]
    if (nrow(row) != 1L) stop(sprintf("Dense-73 field '%s' is not unique.", name),
      call. = FALSE)
    as.character(row$value[[1L]])
  }
  numvec <- function(name) as.numeric(strsplit(value(name), ";", fixed = TRUE)[[1L]])
  charvec <- function(name) strsplit(value(name), ";", fixed = TRUE)[[1L]]
  bool <- function(name) identical(tolower(value(name)), "true")
  out <- list(
    table = table, version = value("contract_version"), run_tag = value("run_tag"),
    scenario_id = value("scenario_id"), dense19_branch = value("required_dense19_branch"),
    dense19_head = value("required_dense19_head"),
    score_branch = value("required_score_branch"), score_head = value("required_score_head"),
    dense19_runtime_relative = value("dense19_runtime_relative"),
    score_runtime_relative = value("score_runtime_relative"),
    design19_sha256 = value("required_design19_sha256"),
    fixture19_sha256 = value("required_fixture19_sha256"),
    packet19_sha256 = value("required_packet19_sha256"),
    packet7_sha256 = value("required_packet7_sha256"),
    design7_sha256 = value("required_design7_sha256"),
    fixture7_sha256 = value("required_fixture7_sha256"),
    selected_sha256 = value("required_selected_spec_sha256"),
    design_spec_sha256 = value("required_design_spec_sha256"),
    base_sha256 = value("required_base_contract_sha256"),
    dense19_preparation_sha256 = value("required_dense19_preparation_manifest_sha256"),
    dense19_final_sha256 = value("required_dense19_final_manifest_sha256"),
    dense19_verification_sha256 = value("required_dense19_final_verification_sha256"),
    dense19_canonical_sha256 = value("required_dense19_canonical_sha256"),
    dense19_intervals_sha256 = value("required_dense19_intervals_sha256"),
    dense19_fit_draws_sha256 = value("required_dense19_fit_draws_sha256"),
    dense19_forecast_draws_sha256 = value("required_dense19_forecast_draws_sha256"),
    oracle_manifest_sha256 = value("required_oracle_manifest_sha256"),
    oracle_plan_sha256 = value("required_oracle_plan_sha256"),
    oracle_shard_sha256 = charvec("required_oracle_shard_sha256"),
    dense19_module_sha256 = value("required_dense19_module_sha256"),
    mixture_sha256 = value("required_predictive_mixture_sha256"),
    oracle_module_sha256 = value("required_dgp_oracle_sha256"),
    quantile_module_sha256 = value("required_quantile_fit_sha256"),
    qvp_sha256 = value("required_qvp_sha256"),
    tau7 = numvec("reference_quantile_grid"),
    weights7 = numvec("reference_trapezoidal_weights"),
    tau19 = numvec("source_quantile_grid"),
    weights19 = numvec("source_trapezoidal_weights"),
    tau73 = numvec("dense_quantile_grid"),
    weights73 = numvec("dense_trapezoidal_weights"),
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
    initializer = value("inserted_level_initializer"),
    joint_initializer = value("joint_initializer"),
    prior_discretization = value("prior_discretization"),
    operator = value("forecast_operator"), tail_rule = value("tail_rule"),
    tail_cap = as.numeric(value("tail_slope_cap_multiplier")),
    posterior_draws = as.integer(value("posterior_draws")),
    inner_paths = as.integer(value("inner_paths_per_draw")),
    particles = as.integer(value("posterior_particles")),
    report_uniforms = as.integer(value("report_uniform_count")),
    source_k7_seed = as.integer(value("source_k7_beta_draw_seed")),
    source_k19_seed = as.integer(value("source_k19_beta_draw_seed")),
    dense_seed = as.integer(value("dense_beta_draw_seed")),
    propagation_seed = as.integer(value("propagation_seed")),
    reproduction_tolerance = as.numeric(value("source_reproduction_tolerance")),
    primary_comparison = value("primary_comparison"),
    secondary_comparison = value("secondary_comparison"),
    quadrature_control = value("quadrature_control"),
    oracle_shards = as.integer(value("shards")), oracle_paths = as.integer(value("total_paths")),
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
  hashes <- c(out$design19_sha256, out$fixture19_sha256, out$packet19_sha256,
    out$packet7_sha256, out$design7_sha256, out$fixture7_sha256, out$selected_sha256,
    out$design_spec_sha256, out$base_sha256, out$dense19_preparation_sha256,
    out$dense19_final_sha256, out$dense19_verification_sha256,
    out$dense19_canonical_sha256, out$dense19_intervals_sha256,
    out$dense19_fit_draws_sha256, out$dense19_forecast_draws_sha256,
    out$oracle_manifest_sha256, out$oracle_plan_sha256, out$oracle_shard_sha256,
    out$dense19_module_sha256, out$mixture_sha256, out$oracle_module_sha256,
    out$quantile_module_sha256, out$qvp_sha256)
  expected73 <- c(unlist(lapply(seq_len(length(out$tau19) - 1L), function(i) {
    seq(out$tau19[[i]], out$tau19[[i + 1L]], length.out = 5L)[1:4]
  }), use.names = FALSE), out$tau19[[length(out$tau19)]])
  index7in19 <- match(out$tau7, out$tau19)
  index19in73 <- match(out$tau19, out$tau73)
  index7in73 <- match(out$tau7, out$tau73)
  valid <- identical(out$version, "joint_qdesn_regime_dense73_vb_al_v1") &&
    identical(out$scenario_id, "regime_shift") && length(out$tau7) == 7L &&
    length(out$tau19) == 19L && length(out$tau73) == 73L &&
    all(diff(out$tau7) > 0) && all(diff(out$tau19) > 0) && all(diff(out$tau73) > 0) &&
    !anyNA(c(index7in19, index19in73, index7in73)) &&
    isTRUE(all.equal(out$tau73, expected73, tolerance = 1e-14)) &&
    isTRUE(all.equal(out$weights7, app_joint_regime_d73_weights(out$tau7), tolerance = 1e-14)) &&
    isTRUE(all.equal(out$weights19, app_joint_regime_d73_weights(out$tau19), tolerance = 1e-14)) &&
    isTRUE(all.equal(out$weights73, app_joint_regime_d73_weights(out$tau73), tolerance = 1e-14)) &&
    all(abs(c(sum(out$weights7), sum(out$weights19), sum(out$weights73)) - .9) < 1e-14) &&
    out$fit_rows == 1300L && out$evaluation_rows == 990L && out$p == 72L &&
    out$max_dense == length(out$tau73) * out$p &&
    out$particles == out$posterior_draws * out$inner_paths && out$oracle_shards == 8L &&
    length(out$oracle_shard_sha256) == out$oracle_shards && out$oracle_paths == 32768L &&
    identical(out$model_id, "joint_qdesn_rhs") && identical(out$likelihood, "AL") &&
    identical(out$inference, "VB") && identical(out$operator, "posterior_predictive_mixture") &&
    identical(out$tail_rule, "exponential_tail") && out$one_shot &&
    !out$automatic_promotion && out$independent_forbidden && out$mcmc_forbidden &&
    out$article_forbidden && out$overleaf_forbidden && out$maximum_workers == 1L &&
    all(grepl("^[0-9a-f]{64}$", hashes))
  if (!valid) stop("Regime dense-73 VB contract is malformed.", call. = FALSE)
  out$index7in19 <- index7in19
  out$index19in73 <- index19in73
  out$index7in73 <- index7in73
  out
}

app_joint_regime_d73_git_state <- app_joint_regime_d19_git_state

app_joint_regime_d73_runtime_root <- function(control_root, contract = NULL) {
  if (is.null(contract)) contract <- app_joint_regime_d73_read_contract(control_root)
  file.path(control_root, "application", "cache", contract$run_tag)
}

app_joint_regime_d73_source_paths <- function(dense19_root, score_root, contract) {
  dense <- file.path(dense19_root, contract$dense19_runtime_relative)
  score <- file.path(score_root, contract$score_runtime_relative)
  list(
    dense = dense, score = score,
    design19 = file.path(dense, "design_k19.rds"),
    fixture19 = file.path(dense, "fixture_k19.rds"),
    packet19 = file.path(dense, "worker_0001", "dense19_vb_packet.rds"),
    packet7 = file.path(dense, "source_vb_packet_k7.rds"),
    design7 = file.path(dense, "source_design_k7.rds"),
    fixture7 = file.path(dense, "source_fixture_k7.rds"),
    selected = file.path(dense, "selected_spec.csv"),
    design_spec = file.path(dense, "design_spec.csv"),
    base = file.path(dense, "stronger_window_base_contract.csv"),
    dense19_preparation = file.path(dense, "preparation_manifest.csv"),
    dense19_final = file.path(dense, "final", "final_manifest.csv"),
    dense19_verification = file.path(dense, "final", "final_manifest_verification.csv"),
    dense19_decision = file.path(dense, "final", "decision.csv"),
    dense19_canonical = file.path(dense, "final", "canonical_action_summary.csv"),
    dense19_intervals = file.path(dense, "final", "posterior_interval_summary.csv"),
    dense19_fit_draws = file.path(dense, "worker_0001", "fit_score_draws.csv"),
    dense19_forecast_draws = file.path(dense, "worker_0001", "forecast_score_draws.csv"),
    oracle_manifest = file.path(score, "oracle_final_manifest.csv"),
    oracle_plan = file.path(score, "oracle_plan.csv"),
    oracle_decision = file.path(score, "oracle_decision.csv"),
    oracle_shards = file.path(score, "oracle_workers",
      sprintf("worker_%04d", seq_len(contract$oracle_shards)), "oracle_shard.rds"))
}

app_joint_regime_d73_verify_sources <- function(dense19_root, score_root,
    control_root = app_path()) {
  contract <- app_joint_regime_d73_read_contract(control_root)
  dense19_root <- normalizePath(dense19_root, mustWork = TRUE)
  score_root <- normalizePath(score_root, mustWork = TRUE)
  dense19_git <- app_joint_regime_d73_git_state(dense19_root)
  score_git <- app_joint_regime_d73_git_state(score_root)
  app_joint_regime_d73_require(dense19_git$branch[[1L]] == contract$dense19_branch &&
    dense19_git$head[[1L]] == contract$dense19_head,
    "K19 source worktree is not frozen")
  app_joint_regime_d73_require(score_git$branch[[1L]] == contract$score_branch &&
    score_git$head[[1L]] == contract$score_head,
    "oracle source worktree is not frozen")
  paths <- app_joint_regime_d73_source_paths(dense19_root, score_root, contract)
  named_files <- c(paths[c("design19", "fixture19", "packet19", "packet7", "design7",
    "fixture7", "selected", "design_spec", "base", "dense19_preparation",
    "dense19_final", "dense19_verification", "dense19_canonical", "dense19_intervals",
    "dense19_fit_draws", "dense19_forecast_draws", "oracle_manifest", "oracle_plan")],
    as.list(paths$oracle_shards))
  files <- unlist(named_files, use.names = FALSE)
  app_joint_regime_d73_require(all(file.exists(files)),
    "one or more frozen source artifacts are absent")
  expected <- c(contract$design19_sha256, contract$fixture19_sha256,
    contract$packet19_sha256, contract$packet7_sha256, contract$design7_sha256,
    contract$fixture7_sha256, contract$selected_sha256, contract$design_spec_sha256,
    contract$base_sha256, contract$dense19_preparation_sha256,
    contract$dense19_final_sha256, contract$dense19_verification_sha256,
    contract$dense19_canonical_sha256, contract$dense19_intervals_sha256,
    contract$dense19_fit_draws_sha256, contract$dense19_forecast_draws_sha256,
    contract$oracle_manifest_sha256, contract$oracle_plan_sha256,
    contract$oracle_shard_sha256)
  observed <- vapply(files, app_sha256_file, character(1L))
  app_joint_regime_d73_require(identical(unname(observed), expected),
    "frozen source artifact identity changed")
  prep_receipt <- app_joint_shared_verify_manifest(paths$dense, paths$dense19_preparation)
  final_receipt <- app_joint_shared_verify_manifest(file.path(paths$dense, "final"),
    paths$dense19_final)
  recorded_receipt <- app_read_csv(paths$dense19_verification)
  app_joint_regime_d73_require(all(prep_receipt$verified) && all(final_receipt$verified) &&
    all(app_as_bool_vec(recorded_receipt$verified)), "K19 source manifests do not verify")
  dense_decision <- app_read_csv(paths$dense19_decision)
  app_joint_regime_d73_require(nrow(dense_decision) == 1L &&
    dense_decision$status[[1L]] == "DENSE19_VB_AL_COMPLETE_EXPLORATORY_REVIEW_READY",
    "K19 source is not finalized")
  module_paths <- c(
    dense19 = file.path(control_root, "application", "R",
      "joint_qdesn_regime_dense19_vb_al_v1.R"),
    mixture = file.path(control_root, "application", "R",
      "joint_qdesn_recursive_predictive_mixture.R"),
    oracle = file.path(control_root, "application", "R",
      "joint_qdesn_recursive_dgp_oracle.R"),
    quantile = file.path(control_root, "application", "R",
      "joint_qdesn_stronger_window_quantile.R"),
    qvp = file.path(control_root, "application", "R", "joint_qvp_qdesn.R"))
  module_expected <- c(contract$dense19_module_sha256, contract$mixture_sha256,
    contract$oracle_module_sha256, contract$quantile_module_sha256, contract$qvp_sha256)
  app_joint_regime_d73_require(identical(unname(vapply(module_paths,
    app_sha256_file, character(1L))), module_expected),
    "frozen numerical implementation changed")
  oracle_decision <- app_read_csv(paths$oracle_decision)
  app_joint_regime_d73_require(nrow(oracle_decision) == 1L &&
    oracle_decision$status[[1L]] == "DGP_ORACLE_COMPLETE_SCORE_READY" &&
    as.integer(oracle_decision$shards[[1L]]) == contract$oracle_shards &&
    as.integer(oracle_decision$paths[[1L]]) == contract$oracle_paths &&
    as.integer(oracle_decision$evaluation_rows[[1L]]) == contract$evaluation_rows,
    "DGP oracle stage is not finalized")
  list(contract = contract, paths = paths, dense19_git = dense19_git,
    score_git = score_git, artifact_sha256 = observed)
}

app_joint_regime_d73_prepare <- function(dense19_root, score_root,
    control_root = app_path()) {
  source <- app_joint_regime_d73_verify_sources(dense19_root, score_root, control_root)
  contract <- source$contract
  runtime <- app_joint_regime_d73_runtime_root(control_root, contract)
  if (dir.exists(runtime) && length(list.files(runtime, all.files = TRUE, no.. = TRUE))) {
    stop("Dense-73 runtime already exists; refusing to overwrite it.", call. = FALSE)
  }
  app_ensure_dir(runtime)
  localized <- c(
    design19 = file.path(runtime, "source_design_k19.rds"),
    fixture19 = file.path(runtime, "source_fixture_k19.rds"),
    packet19 = file.path(runtime, "source_vb_packet_k19.rds"),
    packet7 = file.path(runtime, "source_vb_packet_k7.rds"),
    design7 = file.path(runtime, "source_design_k7.rds"),
    fixture7 = file.path(runtime, "source_fixture_k7.rds"),
    selected = file.path(runtime, "selected_spec.csv"),
    design_spec = file.path(runtime, "design_spec.csv"),
    base = file.path(runtime, "stronger_window_base_contract.csv"),
    source_canonical = file.path(runtime, "source_canonical_action_summary.csv"),
    source_intervals = file.path(runtime, "source_posterior_interval_summary.csv"),
    source_fit_draws = file.path(runtime, "source_fit_score_draws.csv"),
    source_forecast_draws = file.path(runtime, "source_forecast_score_draws.csv"))
  source_names <- c("design19", "fixture19", "packet19", "packet7", "design7",
    "fixture7", "selected", "design_spec", "base", "dense19_canonical",
    "dense19_intervals", "dense19_fit_draws", "dense19_forecast_draws")
  copied <- mapply(file.copy, unlist(source$paths[source_names], use.names = FALSE), localized,
    MoreArgs = list(overwrite = FALSE), SIMPLIFY = TRUE)
  app_joint_regime_d73_require(all(copied), "could not localize frozen K7/K19 inputs")
  fixture19 <- readRDS(localized[["fixture19"]])
  design19 <- readRDS(localized[["design19"]])
  design_spec <- app_read_csv(localized[["design_spec"]])
  base <- app_joint_sw_read_contract(localized[["base"]])
  registry <- fixture19$registry_row
  registry$tau_grid <- paste(format(contract$tau73, digits = 17L, trim = TRUE,
    scientific = FALSE), collapse = ",")
  registry$seed_role <- "regime_dense73_vb_al_one_shot_sensitivity"
  fixture73 <- app_joint_qdesn_fixture_from_registry_row(registry)
  fixture73$registry_row <- registry
  design73 <- app_joint_pure_full_design(fixture73, design_spec, base)
  app_joint_regime_d73_require(identical(as.numeric(design73$tau), contract$tau73) &&
    identical(as.numeric(design19$tau), contract$tau19) &&
    length(design73$train_local) == contract$fit_rows &&
    nrow(design73$forecast_map) == contract$evaluation_rows &&
    identical(design73$forecast_map, design19$forecast_map) &&
    identical(design73$train_local, design19$train_local) &&
    max(abs(fixture73$y - fixture19$y)) == 0 &&
    max(abs(fixture73$mu - fixture19$mu)) == 0 &&
    max(abs(fixture73$sigma - fixture19$sigma)) == 0 &&
    max(abs(design73$Z - design19$Z)) <= 1e-12 && ncol(design73$Z) == contract$p &&
    max(abs(design73$true_q[, contract$index19in73, drop = FALSE] -
      design19$true_q)) <= 1e-12,
    "K73 fixture or design differs beyond the quantile grid")
  fixture73_path <- file.path(runtime, "fixture_k73.rds")
  design73_path <- file.path(runtime, "design_k73.rds")
  saveRDS(fixture73, fixture73_path, version = 3L, compress = "xz")
  saveRDS(design73, design73_path, version = 3L, compress = "xz")
  binding <- data.frame(source_role = c("completed_k19", "finalized_oracle"),
    branch = c(contract$dense19_branch, contract$score_branch),
    head = c(contract$dense19_head, contract$score_head),
    worktree = c(normalizePath(dense19_root), normalizePath(score_root)),
    stringsAsFactors = FALSE)
  binding_path <- app_write_csv(binding, file.path(runtime, "source_binding.csv"))
  plan <- data.frame(worker_id = 1L, scenario_id = contract$scenario_id,
    model_id = contract$model_id, likelihood_family = contract$likelihood,
    inference_method = contract$inference, source_levels = length(contract$tau19),
    dense_levels = length(contract$tau73),
    inserted_levels = length(setdiff(contract$tau73, contract$tau19)),
    protected_selection_forbidden = TRUE, dense_beta_seed = contract$dense_seed,
    stringsAsFactors = FALSE)
  plan_path <- app_write_csv(plan, file.path(runtime, "worker_plan.csv"))
  readiness <- data.frame(status = "DENSE73_VB_AL_PREPARED_NOT_LAUNCHED",
    reference_levels = length(contract$tau7), source_levels = length(contract$tau19),
    dense_levels = length(contract$tau73), fit_rows = contract$fit_rows,
    evaluation_rows = contract$evaluation_rows, dgp_simulation_required = FALSE,
    mcmc_launched = FALSE, article_updated = FALSE, authoritative_replacement = FALSE,
    stringsAsFactors = FALSE)
  readiness_path <- app_write_csv(readiness, file.path(runtime, "readiness.csv"))
  manifest <- app_joint_shared_write_manifest(runtime, c(localized,
    fixture73 = fixture73_path, design73 = design73_path, binding = binding_path,
    plan = plan_path, readiness = readiness_path), filename = "preparation_manifest.csv")
  verified <- app_joint_shared_verify_manifest(runtime, manifest)
  app_joint_regime_d73_require(nrow(verified) == length(localized) + 5L &&
    all(verified$verified), "preparation manifest failed")
  readiness
}

app_joint_regime_d73_normal <- function(packet19, design, contract) {
  normal <- packet19$normal
  tr <- design$train_local
  slopes <- as.numeric(normal$initializer$beta_mean)
  covariance <- as.matrix(normal$initializer$beta_cov)
  residual_sd <- as.numeric(normal$initializer$residual_sd)
  intercept <- as.numeric(normal$normal_fit$beta_mean[[1L]])
  alpha <- intercept + residual_sd * stats::qnorm(contract$tau73)
  location <- as.numeric(design$Z[tr, , drop = FALSE] %*% slopes)
  qhat <- matrix(location, nrow = length(tr), ncol = length(contract$tau73)) +
    matrix(alpha, nrow = length(tr), ncol = length(contract$tau73), byrow = TRUE)
  sigma <- vapply(seq_along(contract$tau73), function(k) max(
    mean(app_check_loss(design$y[tr], qhat[, k], contract$tau73[[k]])),
    residual_sd * 1e-4, 1e-8), numeric(1L))
  normal$initializer$beta_mean <- slopes
  normal$initializer$beta_cov <- covariance
  normal$initializer$alpha_mean <- alpha
  normal$initializer$sigma_mean <- sigma
  normal$initializer$tau <- contract$tau73
  normal$initializer$zeta2 <- contract$zeta2
  normal$initializer$source <- "frozen_k19_normal_rhs_extended_analytically_to_k73"
  normal$rhs_tau0 <- contract$quantile_tau0
  normal
}

app_joint_regime_d73_key <- function(tau) sprintf("%.8f", as.numeric(tau))

app_joint_regime_d73_interpolate_init <- function(tau, source_fits, source_tau, normal) {
  lower_tau <- max(source_tau[source_tau < tau])
  upper_tau <- min(source_tau[source_tau > tau])
  lower <- source_fits[[app_joint_regime_d73_key(lower_tau)]]
  upper <- source_fits[[app_joint_regime_d73_key(upper_tau)]]
  weight <- (tau - lower_tau) / (upper_tau - lower_tau)
  k <- match(tau, normal$initializer$tau)
  covariance <- (1 - weight) * as.matrix(lower$beta_cov) +
    weight * as.matrix(upper$beta_cov)
  covariance <- (covariance + t(covariance)) / 2
  list(beta_mean = (1 - weight) * as.numeric(lower$beta_mean) +
      weight * as.numeric(upper$beta_mean), beta_cov = covariance,
    alpha_mean = normal$initializer$alpha_mean[[k]],
    sigma_mean = (1 - weight) * lower$sigma_mean[[1L]] +
      weight * upper$sigma_mean[[1L]],
    rhs_state = if (weight <= .5) lower$rhs_state else upper$rhs_state,
    iterations_completed = 0L, interpolation_lower_tau = lower_tau,
    interpolation_upper_tau = upper_tau, interpolation_weight = weight)
}

app_joint_regime_d73_fit <- function(runtime, contract) {
  design <- readRDS(file.path(runtime, "design_k73.rds"))
  fixture <- readRDS(file.path(runtime, "fixture_k73.rds"))
  packet19 <- readRDS(file.path(runtime, "source_vb_packet_k19.rds"))
  base <- app_joint_sw_read_contract(file.path(runtime, "stronger_window_base_contract.csv"))
  normal <- app_joint_regime_d73_normal(packet19, design, contract)
  controls <- app_joint_swq_controls(base)
  controls$tau <- contract$tau73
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
  source_fits <- packet19$independent_qdesn_rhs
  app_joint_regime_d73_require(identical(as.numeric(packet19$joint_qdesn_rhs$tau),
    contract$tau19) && identical(as.numeric(normal$initializer$tau), contract$tau73),
    "source packet grids are malformed")
  fits <- setNames(vector("list", length(contract$tau73)),
    app_joint_regime_d73_key(contract$tau73))
  for (tau in contract$tau19) {
    fits[[app_joint_regime_d73_key(tau)]] <-
      source_fits[[app_joint_regime_d73_key(tau)]]
  }
  inserted <- setdiff(contract$tau73, contract$tau19)
  inserted_summary <- vector("list", length(inserted))
  for (i in seq_along(inserted)) {
    tau <- inserted[[i]]
    init <- app_joint_regime_d73_interpolate_init(tau, source_fits,
      contract$tau19, normal)
    started <- proc.time()[[3L]]
    one <- app_joint_swq_fit_al(design, normal, controls, tau, init, contract$max_iter)
    fits[[app_joint_regime_d73_key(tau)]] <- one
    inserted_summary[[i]] <- data.frame(tau = tau,
      lower_tau = init$interpolation_lower_tau,
      upper_tau = init$interpolation_upper_tau,
      interpolation_weight = init$interpolation_weight,
      converged = isTRUE(one$converged),
      iterations = as.integer(one$iterations_completed %||% NA_integer_),
      finite = app_joint_regime_fvb_finite(one),
      runtime_seconds = proc.time()[[3L]] - started, stringsAsFactors = FALSE)
  }
  app_joint_regime_d73_require(all(vapply(fits, app_joint_regime_fvb_finite, logical(1L))) &&
    all(vapply(fits, function(x) isTRUE(x$converged), logical(1L))),
    "one or more K73 initializer components failed convergence or finite gates")
  stacked <- app_joint_regime_fvb_stack(fits)
  started <- proc.time()[[3L]]
  joint <- app_joint_qvp_fit_al_vb_tiny(
    y = design$y[design$train_local], Z = design$Z[design$train_local, , drop = FALSE],
    tau = contract$tau73, max_iter = contract$max_iter, tol = contract$tolerance,
    kappa = 1, tau0 = contract$quantile_tau0, zeta2 = contract$zeta2,
    anchor_tau0 = contract$quantile_tau0, innovation_tau0 = contract$quantile_tau0,
    anchor_init_tau = contract$quantile_tau0,
    innovation_init_tau = contract$quantile_tau0,
    anchor_zeta2 = contract$zeta2, innovation_zeta2 = contract$zeta2,
    slab_fixed = TRUE, a_sigma = contract$a_sigma, b_sigma = contract$b_sigma,
    alpha_prior_mean = normal$initializer$alpha_mean,
    alpha_prior_sd = rep(normal$initializer$alpha_prior_sd, length(contract$tau73)),
    alpha_min_spacing = 0, max_dense_dim = contract$max_dense,
    rhs_vb_inner = contract$rhs_inner, rhs_freeze_iters = 0L,
    init = app_joint_shared_quantile_reset_init(stacked))
  joint_seconds <- proc.time()[[3L]] - started
  app_joint_regime_d73_require(app_joint_regime_fvb_finite(joint) &&
    isTRUE(joint$converged) && length(joint$beta_mean) == contract$max_dense &&
    identical(as.numeric(joint$tau), contract$tau73),
    "joint K73 AL VB fit failed convergence, finite, or dimension gates")
  packet73 <- list(
    independent_qdesn_rhs = lapply(fits, app_joint_shared_quantile_compact_fit),
    joint_qdesn_rhs = app_joint_shared_quantile_compact_fit(joint), normal = normal,
    prior_profile = data.frame(tau = contract$tau73,
      normal_rhs_tau0 = contract$normal_tau0, rhs_tau0 = contract$quantile_tau0,
      rhs_zeta2 = contract$zeta2, stringsAsFactors = FALSE),
    candidate_id = packet19$candidate_id, selected_model_id = packet19$selected_model_id,
    grid_sensitivity = "nested_k73_one_shot_exploratory")
  component <- rbind(
    data.frame(tau = contract$tau19, source = "frozen_k19_component",
      converged = vapply(source_fits, function(x) isTRUE(x$converged), logical(1L)),
      iterations = vapply(source_fits, function(x) as.integer(
        x$iterations_completed %||% NA_integer_), integer(1L)), finite = TRUE,
      runtime_seconds = 0, stringsAsFactors = FALSE),
    transform(app_bind_rows_fill(inserted_summary), source = "inserted_k73_refit")[,
      c("tau", "source", "converged", "iterations", "finite", "runtime_seconds")])
  component <- component[order(component$tau), , drop = FALSE]
  list(packet19 = packet19, packet73 = packet73, joint = joint, fits = fits,
    normal = normal, design = design, fixture = fixture, component = component,
    inserted = app_bind_rows_fill(inserted_summary), joint_seconds = joint_seconds)
}

app_joint_regime_d73_interpolation_matrix <- function(source_tau, target_tau) {
  source_tau <- as.numeric(source_tau)
  target_tau <- as.numeric(target_tau)
  W <- matrix(0, nrow = length(target_tau), ncol = length(source_tau))
  for (i in seq_along(target_tau)) {
    exact <- match(target_tau[[i]], source_tau)
    if (!is.na(exact)) {
      W[i, exact] <- 1
    } else {
      lower <- max(which(source_tau < target_tau[[i]]))
      upper <- min(which(source_tau > target_tau[[i]]))
      weight <- (target_tau[[i]] - source_tau[[lower]]) /
        (source_tau[[upper]] - source_tau[[lower]])
      W[i, lower] <- 1 - weight
      W[i, upper] <- weight
    }
  }
  W
}

app_joint_regime_d73_interpolate_q <- function(qhat, source_tau, target_tau) {
  qhat <- as.matrix(qhat)
  W <- app_joint_regime_d73_interpolation_matrix(source_tau, target_tau)
  app_joint_regime_d73_require(ncol(qhat) == ncol(W),
    "quantile action does not align with interpolation source grid")
  qhat %*% t(W)
}

app_joint_regime_d73_qhat_draw <- app_joint_regime_d19_qhat_draw
app_joint_regime_d73_fit_metrics <- app_joint_regime_d19_fit_metrics
app_joint_regime_d73_forecast_metrics <- app_joint_regime_d19_forecast_metrics
app_joint_regime_d73_interval_summary <- app_joint_regime_d19_interval_summary
app_joint_regime_d73_path_rows <- app_joint_regime_d19_path_rows

app_joint_regime_d73_oracles <- function(paths, fixture73, contract) {
  oracle73 <- app_joint_recursive_combine_oracle_shards(paths$oracle_shards, fixture73,
    contract$tau73, contract$weights73, contract$oracle_h1_tolerance,
    contract$oracle_split_tolerance)
  app_joint_regime_d73_require(oracle73$diagnostics$status[[1L]] == "pass" &&
    oracle73$n_paths == contract$oracle_paths, "K73 oracle precision gate failed")
  reduce <- function(tau, weights) {
    out <- oracle73
    out$tau <- tau
    out$weights <- weights
    out$true_q <- t(apply(oracle73$sorted_response, 2L, stats::quantile,
      probs = tau, names = FALSE, type = 8))
    out
  }
  list(reference7 = reduce(contract$tau7, contract$weights7),
    source19 = reduce(contract$tau19, contract$weights19), dense73 = oracle73)
}

app_joint_regime_d73_source_rows <- function(runtime, stage) {
  path <- file.path(runtime, paste0("source_", stage, "_score_draws.csv"))
  out <- app_read_csv(path)
  out$action_id[out$action_id == "dense_k19_shared7"] <- "source_k19_shared7"
  out$action_id[out$action_id == "dense_k19_full19"] <- "source_k19_full19"
  out
}

app_joint_regime_d73_source_canonical <- function(runtime) {
  out <- app_read_csv(file.path(runtime, "source_canonical_action_summary.csv"))
  out$action_id[out$action_id == "dense_k19_shared7"] <- "source_k19_shared7"
  out$action_id[out$action_id == "dense_k19_full19"] <- "source_k19_full19"
  out
}

app_joint_regime_d73_compare <- function(rows, contract) {
  pairs <- data.frame(
    comparison_id = c(contract$primary_comparison, contract$secondary_comparison,
      "dense73_full73_minus_source19_interpolated73", contract$quadrature_control),
    candidate = c("dense_k73_shared19", "dense_k73_shared7", "dense_k73_full73",
      "source_k19_interpolated73"),
    reference = c("source_k19_full19", "reference_k7", "source_k19_interpolated73",
      "source_k19_full19"),
    comparison_type = c("model_grid_effect_shared_k19", "model_grid_effect_shared_k7",
      "refit_effect_same_k73_score_grid", "quadrature_refinement_same_k19_action"),
    same_score_grid = c(TRUE, TRUE, TRUE, FALSE), stringsAsFactors = FALSE)
  metrics <- c("dgp_integrated_acrps", "realized_acrps", "oracle_quantile_mae",
    "oracle_quantile_rmse", "raw_crossing_rate")
  app_bind_rows_fill(lapply(unique(rows$stage), function(stage) {
    x <- rows[rows$stage == stage, , drop = FALSE]
    app_bind_rows_fill(lapply(seq_len(nrow(pairs)), function(i) {
      candidate <- x[x$action_id == pairs$candidate[[i]], , drop = FALSE]
      reference <- x[x$action_id == pairs$reference[[i]], , drop = FALSE]
      app_joint_regime_d73_require(nrow(candidate) == 1L && nrow(reference) == 1L,
        "canonical comparison action is absent or duplicated")
      delta <- as.data.frame(as.list(vapply(metrics,
        function(metric) candidate[[metric]][[1L]] - reference[[metric]][[1L]], numeric(1L))),
        stringsAsFactors = FALSE)
      names(delta) <- paste0("candidate_minus_reference_", metrics)
      cbind(data.frame(stage = stage, comparison_id = pairs$comparison_id[[i]],
        candidate_action = pairs$candidate[[i]], reference_action = pairs$reference[[i]],
        comparison_type = pairs$comparison_type[[i]],
        same_score_grid = pairs$same_score_grid[[i]], promotion_authorized = FALSE,
        stringsAsFactors = FALSE), delta)
    }))
  }))
}

app_joint_regime_d73_delta_summary <- function(draws, comparisons) {
  metrics <- c("dgp_integrated_acrps", "realized_acrps", "oracle_quantile_mae",
    "oracle_quantile_rmse", "raw_crossing_rate")
  app_bind_rows_fill(lapply(seq_len(nrow(comparisons)), function(i) {
    stage <- comparisons$stage[[i]]
    candidate <- draws[draws$stage == stage &
      draws$action_id == comparisons$candidate_action[[i]], , drop = FALSE]
    reference <- draws[draws$stage == stage &
      draws$action_id == comparisons$reference_action[[i]], , drop = FALSE]
    candidate <- candidate[order(candidate$posterior_draw_index), , drop = FALSE]
    reference <- reference[order(reference$posterior_draw_index), , drop = FALSE]
    app_joint_regime_d73_require(nrow(candidate) > 0L &&
      identical(candidate$posterior_draw_index, reference$posterior_draw_index),
      "posterior comparison draws are not paired by index")
    app_bind_rows_fill(lapply(metrics, function(metric) {
      delta <- candidate[[metric]] - reference[[metric]]
      q <- stats::quantile(delta, c(.025, .5, .975), names = FALSE, type = 8)
      data.frame(stage = stage, comparison_id = comparisons$comparison_id[[i]],
        comparison_type = comparisons$comparison_type[[i]],
        same_score_grid = comparisons$same_score_grid[[i]], metric = metric,
        posterior_draws = length(delta), mean_delta = mean(delta), median_delta = q[[2L]],
        lower_95 = q[[1L]], upper_95 = q[[3L]],
        candidate_better_fraction = mean(delta < 0),
        interval_interpretation = "common_random_number_posterior_delta_not_formal_test",
        stringsAsFactors = FALSE)
    }))
  }))
}

app_joint_regime_d73_reproduction <- function(frozen, reconstructed, scope, tolerance) {
  metrics <- c("dgp_integrated_acrps", "realized_acrps", "oracle_quantile_mae",
    "oracle_quantile_rmse", "raw_crossing_rate")
  actions <- c("source_k19_shared7", "source_k19_full19")
  frozen <- frozen[frozen$action_id %in% actions, , drop = FALSE]
  reconstructed <- reconstructed[reconstructed$action_id %in% actions, , drop = FALSE]
  key <- function(x) paste(x$stage, x$action_id,
    ifelse(is.na(x$posterior_draw_index), "canonical", x$posterior_draw_index), sep = "::")
  frozen <- frozen[order(key(frozen)), , drop = FALSE]
  reconstructed <- reconstructed[order(key(reconstructed)), , drop = FALSE]
  app_joint_regime_d73_require(identical(key(frozen), key(reconstructed)),
    paste(scope, "source reproduction keys do not align"))
  out <- app_bind_rows_fill(lapply(metrics, function(metric) {
    difference <- abs(frozen[[metric]] - reconstructed[[metric]])
    data.frame(scope = scope, metric = metric, rows = length(difference),
      max_abs_difference = max(difference), tolerance = tolerance,
      verified = max(difference) <= tolerance, stringsAsFactors = FALSE)
  }))
  app_joint_regime_d73_require(all(out$verified),
    paste(scope, "K19 source reconstruction exceeded tolerance"))
  out
}

app_joint_regime_d73_prior_audit <- function(contract) {
  data.frame(source_levels = length(contract$tau19), dense_levels = length(contract$tau73),
    source_innovations = length(contract$tau19) - 1L,
    dense_innovations = length(contract$tau73) - 1L,
    rhs_tau0 = contract$quantile_tau0, rhs_zeta2 = contract$zeta2,
    prior_discretization = contract$prior_discretization,
    continuous_grid_prior_equivalence_claimed = FALSE,
    interpretation = paste("This is sensitivity of the declared finite indexed-innovation",
      "model; unchanged hyperparameters do not assert a continuous-process prior limit."),
    stringsAsFactors = FALSE)
}

app_joint_regime_d73_run <- function(dense19_root, score_root,
    control_root = app_path()) {
  source <- app_joint_regime_d73_verify_sources(dense19_root, score_root, control_root)
  contract <- source$contract
  runtime <- app_joint_regime_d73_runtime_root(control_root, contract)
  preparation <- file.path(runtime, "preparation_manifest.csv")
  app_joint_regime_d73_require(file.exists(preparation) &&
    all(app_joint_shared_verify_manifest(runtime, preparation)$verified),
    "prepared runtime does not verify")
  expected_head <- Sys.getenv("JOINT_REGIME_DENSE73_CONTROL_HEAD", unset = "")
  control_git <- app_joint_regime_d73_git_state(control_root)
  app_joint_regime_d73_require(nzchar(expected_head) &&
    control_git$head[[1L]] == expected_head, "control commit is not explicitly pinned")
  out <- file.path(runtime, "worker_0001")
  if (file.exists(file.path(out, "DONE"))) return(invisible(out))
  tmp <- paste0(out, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE)
  app_ensure_dir(tmp)
  started <- Sys.time()
  captured <- tryCatch(app_joint_sw_capture_warnings(function() {
    fit <- app_joint_regime_d73_fit(runtime, contract)
    design7 <- readRDS(file.path(runtime, "source_design_k7.rds"))
    fixture7 <- readRDS(file.path(runtime, "source_fixture_k7.rds"))
    design19 <- readRDS(file.path(runtime, "source_design_k19.rds"))
    fixture19 <- readRDS(file.path(runtime, "source_fixture_k19.rds"))
    design73 <- fit$design
    fixture73 <- fit$fixture
    selected <- app_read_csv(file.path(runtime, "design_spec.csv"))
    source_canonical <- app_joint_regime_d73_source_canonical(runtime)
    source_fit_draws <- app_joint_regime_d73_source_rows(runtime, "fit")
    source_forecast_draws <- app_joint_regime_d73_source_rows(runtime, "forecast")
    source19 <- fit$packet19$joint_qdesn_rhs
    q19 <- app_joint_qdesn_predict_fit(source19,
      design19$Z[design19$train_local, , drop = FALSE], contract$tau19)
    q73 <- app_joint_qdesn_predict_fit(fit$joint,
      design73$Z[design73$train_local, , drop = FALSE], contract$tau73)
    q19i73 <- app_joint_regime_d73_interpolate_q(q19, contract$tau19, contract$tau73)
    reconstructed_fit_canonical <- app_bind_rows_fill(list(
      app_joint_regime_d73_fit_metrics(q19[, contract$index7in19, drop = FALSE],
        design7, fixture7, contract$tau7, contract$weights7, "source_k19_shared7"),
      app_joint_regime_d73_fit_metrics(q19, design19, fixture19, contract$tau19,
        contract$weights19, "source_k19_full19")))
    new_fit_canonical <- app_bind_rows_fill(list(
      app_joint_regime_d73_fit_metrics(q19i73, design73, fixture73, contract$tau73,
        contract$weights73, "source_k19_interpolated73"),
      app_joint_regime_d73_fit_metrics(q73[, contract$index7in73, drop = FALSE],
        design7, fixture7, contract$tau7, contract$weights7, "dense_k73_shared7"),
      app_joint_regime_d73_fit_metrics(q73[, contract$index19in73, drop = FALSE],
        design19, fixture19, contract$tau19, contract$weights19, "dense_k73_shared19"),
      app_joint_regime_d73_fit_metrics(q73, design73, fixture73, contract$tau73,
        contract$weights73, "dense_k73_full73")))
    draws19 <- app_joint_swscore_vb_draws(fit$packet19, contract$model_id,
      contract$posterior_draws, contract$source_k19_seed)
    draws73 <- app_joint_swscore_vb_draws(fit$packet73, contract$model_id,
      contract$posterior_draws, contract$dense_seed)
    source_fit_reconstructed <- vector("list", contract$posterior_draws * 2L)
    new_fit_draws <- vector("list", contract$posterior_draws * 4L)
    at_source <- 0L
    at_new <- 0L
    for (s in seq_len(contract$posterior_draws)) {
      source_q <- app_joint_regime_d73_qhat_draw(draws19$beta[s, ], draws19$alpha[s, ],
        design19$Z[design19$train_local, , drop = FALSE], contract$tau19)
      dense_q <- app_joint_regime_d73_qhat_draw(draws73$beta[s, ], draws73$alpha[s, ],
        design73$Z[design73$train_local, , drop = FALSE], contract$tau73)
      source_interp <- app_joint_regime_d73_interpolate_q(source_q,
        contract$tau19, contract$tau73)
      at_source <- at_source + 1L
      source_fit_reconstructed[[at_source]] <- app_joint_regime_d73_fit_metrics(
        source_q[, contract$index7in19, drop = FALSE], design7, fixture7,
        contract$tau7, contract$weights7, "source_k19_shared7", s)
      at_source <- at_source + 1L
      source_fit_reconstructed[[at_source]] <- app_joint_regime_d73_fit_metrics(
        source_q, design19, fixture19, contract$tau19, contract$weights19,
        "source_k19_full19", s)
      at_new <- at_new + 1L
      new_fit_draws[[at_new]] <- app_joint_regime_d73_fit_metrics(source_interp,
        design73, fixture73, contract$tau73, contract$weights73,
        "source_k19_interpolated73", s)
      at_new <- at_new + 1L
      new_fit_draws[[at_new]] <- app_joint_regime_d73_fit_metrics(
        dense_q[, contract$index7in73, drop = FALSE], design7, fixture7,
        contract$tau7, contract$weights7, "dense_k73_shared7", s)
      at_new <- at_new + 1L
      new_fit_draws[[at_new]] <- app_joint_regime_d73_fit_metrics(
        dense_q[, contract$index19in73, drop = FALSE], design19, fixture19,
        contract$tau19, contract$weights19, "dense_k73_shared19", s)
      at_new <- at_new + 1L
      new_fit_draws[[at_new]] <- app_joint_regime_d73_fit_metrics(dense_q,
        design73, fixture73, contract$tau73, contract$weights73,
        "dense_k73_full73", s)
    }
    source_fit_reconstructed <- app_bind_rows_fill(source_fit_reconstructed)
    new_fit_draws <- app_bind_rows_fill(new_fit_draws)
    oracles <- app_joint_regime_d73_oracles(source$paths, fixture73, contract)
    set.seed(contract$propagation_seed)
    uniforms <- matrix(stats::runif(contract$particles * contract$evaluation_rows),
      nrow = contract$particles, ncol = contract$evaluation_rows)
    report_uniforms <- (seq_len(contract$report_uniforms) - .5) /
      contract$report_uniforms
    forecast19 <- app_joint_qmix_particle_forecast(design19, fixture19, selected,
      draws19$beta, draws19$alpha, uniforms, contract$inner_paths, contract$tail_rule,
      report_uniforms, contract$tail_cap)
    forecast73 <- app_joint_qmix_particle_forecast(design73, fixture73, selected,
      draws73$beta, draws73$alpha, uniforms, contract$inner_paths, contract$tail_rule,
      report_uniforms, contract$tail_cap)
    canonical19i73 <- app_joint_regime_d73_interpolate_q(forecast19$canonical_q,
      contract$tau19, contract$tau73)
    reconstructed_forecast_canonical <- app_bind_rows_fill(list(
      app_joint_regime_d73_forecast_metrics(
        forecast19$canonical_q[, contract$index7in19, drop = FALSE],
        oracles$reference7, contract$tau7, contract$weights7, "source_k19_shared7"),
      app_joint_regime_d73_forecast_metrics(forecast19$canonical_q,
        oracles$source19, contract$tau19, contract$weights19, "source_k19_full19")))
    new_forecast_canonical <- app_bind_rows_fill(list(
      app_joint_regime_d73_forecast_metrics(canonical19i73, oracles$dense73,
        contract$tau73, contract$weights73, "source_k19_interpolated73"),
      app_joint_regime_d73_forecast_metrics(
        forecast73$canonical_q[, contract$index7in73, drop = FALSE],
        oracles$reference7, contract$tau7, contract$weights7, "dense_k73_shared7"),
      app_joint_regime_d73_forecast_metrics(
        forecast73$canonical_q[, contract$index19in73, drop = FALSE],
        oracles$source19, contract$tau19, contract$weights19, "dense_k73_shared19"),
      app_joint_regime_d73_forecast_metrics(forecast73$canonical_q,
        oracles$dense73, contract$tau73, contract$weights73, "dense_k73_full73")))
    source_forecast_reconstructed <- vector("list", contract$posterior_draws * 2L)
    new_forecast_draws <- vector("list", contract$posterior_draws * 4L)
    at_source <- 0L
    at_new <- 0L
    for (s in seq_len(contract$posterior_draws)) {
      source_q <- forecast19$posterior_q[, , s]
      dense_q <- forecast73$posterior_q[, , s]
      source_interp <- app_joint_regime_d73_interpolate_q(source_q,
        contract$tau19, contract$tau73)
      at_source <- at_source + 1L
      source_forecast_reconstructed[[at_source]] <- app_joint_regime_d73_forecast_metrics(
        source_q[, contract$index7in19, drop = FALSE], oracles$reference7,
        contract$tau7, contract$weights7, "source_k19_shared7", s)
      at_source <- at_source + 1L
      source_forecast_reconstructed[[at_source]] <- app_joint_regime_d73_forecast_metrics(
        source_q, oracles$source19, contract$tau19, contract$weights19,
        "source_k19_full19", s)
      at_new <- at_new + 1L
      new_forecast_draws[[at_new]] <- app_joint_regime_d73_forecast_metrics(source_interp,
        oracles$dense73, contract$tau73, contract$weights73,
        "source_k19_interpolated73", s)
      at_new <- at_new + 1L
      new_forecast_draws[[at_new]] <- app_joint_regime_d73_forecast_metrics(
        dense_q[, contract$index7in73, drop = FALSE], oracles$reference7,
        contract$tau7, contract$weights7, "dense_k73_shared7", s)
      at_new <- at_new + 1L
      new_forecast_draws[[at_new]] <- app_joint_regime_d73_forecast_metrics(
        dense_q[, contract$index19in73, drop = FALSE], oracles$source19,
        contract$tau19, contract$weights19, "dense_k73_shared19", s)
      at_new <- at_new + 1L
      new_forecast_draws[[at_new]] <- app_joint_regime_d73_forecast_metrics(dense_q,
        oracles$dense73, contract$tau73, contract$weights73,
        "dense_k73_full73", s)
    }
    source_forecast_reconstructed <- app_bind_rows_fill(source_forecast_reconstructed)
    new_forecast_draws <- app_bind_rows_fill(new_forecast_draws)
    canonical <- rbind(source_canonical, new_fit_canonical, new_forecast_canonical)
    fit_draws <- rbind(source_fit_draws, new_fit_draws)
    forecast_draws <- rbind(source_forecast_draws, new_forecast_draws)
    draws <- rbind(fit_draws, forecast_draws)
    intervals <- app_joint_regime_d73_interval_summary(draws)
    comparison <- app_joint_regime_d73_compare(canonical, contract)
    delta <- app_joint_regime_d73_delta_summary(draws, comparison)
    reproduction <- rbind(
      app_joint_regime_d73_reproduction(
        source_canonical, rbind(reconstructed_fit_canonical,
          reconstructed_forecast_canonical), "canonical", contract$reproduction_tolerance),
      app_joint_regime_d73_reproduction(source_fit_draws,
        source_fit_reconstructed, "fit_posterior", contract$reproduction_tolerance),
      app_joint_regime_d73_reproduction(source_forecast_draws,
        source_forecast_reconstructed, "forecast_posterior", contract$reproduction_tolerance))
    paths <- app_bind_rows_fill(list(
      app_joint_regime_d73_path_rows("source_k19_full19", forecast19$canonical_q,
        oracles$source19, contract$tau19),
      app_joint_regime_d73_path_rows("source_k19_interpolated73", canonical19i73,
        oracles$dense73, contract$tau73),
      app_joint_regime_d73_path_rows("dense_k73_full73", forecast73$canonical_q,
        oracles$dense73, contract$tau73)))
    list(fit = fit, canonical = canonical, fit_draws = fit_draws,
      forecast_draws = forecast_draws, intervals = intervals,
      comparison = comparison, delta = delta, reproduction = reproduction,
      prior_audit = app_joint_regime_d73_prior_audit(contract), paths = paths,
      forecast_diagnostics = rbind(transform(forecast19$diagnostics,
        action_id = "source_k19_full19"), transform(forecast73$diagnostics,
        action_id = "dense_k73_full73")),
      oracle_diagnostics = oracles$dense73$diagnostics)
  }), error = identity)
  if (inherits(captured, "error")) {
    app_ensure_dir(out)
    writeLines(conditionMessage(captured), file.path(out, "failure.txt"))
    writeLines("failed", file.path(out, "FAILED"))
    unlink(tmp, recursive = TRUE, force = TRUE)
    stop(conditionMessage(captured), call. = FALSE)
  }
  result <- captured$value
  app_joint_regime_d73_require(nrow(result$canonical) == 14L &&
    all(is.finite(unlist(result$canonical[c("dgp_integrated_acrps", "realized_acrps",
      "oracle_quantile_mae", "oracle_quantile_rmse")], use.names = FALSE))) &&
    all(result$canonical$contract_crossing_pairs == 0L) &&
    nrow(result$intervals) == 70L && nrow(result$comparison) == 8L &&
    all(result$reproduction$verified),
    "K73 comparison output failed cardinality, finite, crossing, or reproduction gates")
  packet_path <- file.path(tmp, "dense73_vb_packet.rds")
  saveRDS(result$fit$packet73, packet_path, version = 3L, compress = "xz")
  warning_path <- app_write_csv(data.frame(warning_index = seq_along(captured$warnings),
    warning_message = as.character(captured$warnings), stringsAsFactors = FALSE),
    file.path(tmp, "warnings.csv"))
  objective <- result$fit$joint$objective_diagnostics
  objective$joint_runtime_seconds <- result$fit$joint_seconds
  provenance <- data.frame(control_head = control_git$head[[1L]],
    control_branch = control_git$branch[[1L]], source_dense19_head = contract$dense19_head,
    oracle_source_head = contract$score_head, model_id = contract$model_id,
    likelihood_family = contract$likelihood, inference_method = contract$inference,
    reference_levels = length(contract$tau7), source_levels = length(contract$tau19),
    dense_levels = length(contract$tau73), inserted_levels = length(setdiff(
      contract$tau73, contract$tau19)), evaluation_rows_used_for_selection = 0L,
    one_shot_exploratory = TRUE, automatic_promotion = FALSE, mcmc_launched = FALSE,
    article_updated = FALSE, runtime_seconds = as.numeric(difftime(Sys.time(), started,
      units = "secs")), stringsAsFactors = FALSE)
  files <- c(packet = packet_path,
    components = app_write_csv(result$fit$component, file.path(tmp, "component_summary.csv")),
    inserted = app_write_csv(result$fit$inserted, file.path(tmp, "inserted_level_summary.csv")),
    canonical = app_write_csv(result$canonical, file.path(tmp, "canonical_action_summary.csv")),
    fit_draws = app_write_csv(result$fit_draws, file.path(tmp, "fit_score_draws.csv")),
    forecast_draws = app_write_csv(result$forecast_draws,
      file.path(tmp, "forecast_score_draws.csv")),
    intervals = app_write_csv(result$intervals, file.path(tmp, "posterior_interval_summary.csv")),
    comparison = app_write_csv(result$comparison, file.path(tmp, "shared_grid_comparison.csv")),
    delta = app_write_csv(result$delta, file.path(tmp, "posterior_delta_summary.csv")),
    paths = app_write_csv(result$paths, file.path(tmp, "forecast_paths.csv")),
    forecast_diagnostics = app_write_csv(result$forecast_diagnostics,
      file.path(tmp, "forecast_diagnostics.csv")),
    oracle_diagnostics = app_write_csv(result$oracle_diagnostics,
      file.path(tmp, "oracle_diagnostics.csv")),
    reproduction = app_write_csv(result$reproduction,
      file.path(tmp, "source_reproduction.csv")),
    prior_audit = app_write_csv(result$prior_audit, file.path(tmp, "prior_grid_audit.csv")),
    objective = app_write_csv(objective, file.path(tmp, "objective_diagnostics.csv")),
    warnings = warning_path,
    provenance = app_write_csv(provenance, file.path(tmp, "provenance.csv")))
  manifest <- app_joint_shared_write_manifest(tmp, files)
  verified <- app_joint_shared_verify_manifest(tmp, manifest)
  app_joint_regime_d73_require(nrow(verified) == length(files) && all(verified$verified),
    "worker artifact manifest failed")
  writeLines("completed", file.path(tmp, "DONE"))
  if (dir.exists(out)) unlink(out, recursive = TRUE, force = TRUE)
  if (!file.rename(tmp, out)) stop("Could not publish K73 worker.", call. = FALSE)
  invisible(out)
}

app_joint_regime_d73_finalize <- function(control_root = app_path()) {
  contract <- app_joint_regime_d73_read_contract(control_root)
  runtime <- app_joint_regime_d73_runtime_root(control_root, contract)
  worker <- file.path(runtime, "worker_0001")
  app_joint_regime_d73_require(file.exists(file.path(worker, "DONE")) &&
    !file.exists(file.path(worker, "FAILED")), "K73 worker is incomplete")
  manifest <- file.path(worker, "artifact_manifest.csv")
  verified <- app_joint_shared_verify_manifest(worker, manifest)
  app_joint_regime_d73_require(nrow(verified) == 17L && all(verified$verified),
    "K73 worker manifest does not verify")
  canonical <- app_read_csv(file.path(worker, "canonical_action_summary.csv"))
  intervals <- app_read_csv(file.path(worker, "posterior_interval_summary.csv"))
  comparison <- app_read_csv(file.path(worker, "shared_grid_comparison.csv"))
  reproduction <- app_read_csv(file.path(worker, "source_reproduction.csv"))
  provenance <- app_read_csv(file.path(worker, "provenance.csv"))
  app_joint_regime_d73_require(nrow(canonical) == 14L &&
    all(canonical$contract_crossing_pairs == 0L) && nrow(intervals) == 70L &&
    nrow(comparison) == 8L && all(app_as_bool_vec(reproduction$verified)) &&
    nrow(provenance) == 1L && provenance$evaluation_rows_used_for_selection[[1L]] == 0L &&
    !app_as_bool_vec(provenance$automatic_promotion)[[1L]],
    "K73 final scientific gate failed")
  final <- file.path(runtime, "final")
  if (dir.exists(final) && length(list.files(final, all.files = TRUE, no.. = TRUE))) {
    stop("K73 final directory already exists; refusing to overwrite it.", call. = FALSE)
  }
  app_ensure_dir(final)
  names <- c("canonical_action_summary.csv", "posterior_interval_summary.csv",
    "shared_grid_comparison.csv", "posterior_delta_summary.csv", "component_summary.csv",
    "inserted_level_summary.csv", "forecast_diagnostics.csv", "oracle_diagnostics.csv",
    "source_reproduction.csv", "prior_grid_audit.csv", "objective_diagnostics.csv",
    "provenance.csv")
  copied <- file.copy(file.path(worker, names), file.path(final, names), overwrite = FALSE)
  app_joint_regime_d73_require(all(copied), "could not localize final summaries")
  worker_manifest <- file.path(final, "worker_artifact_manifest.csv")
  app_joint_regime_d73_require(file.copy(manifest, worker_manifest, overwrite = FALSE),
    "could not localize worker manifest")
  decision <- data.frame(status = "DENSE73_VB_AL_COMPLETE_EXPLORATORY_REVIEW_READY",
    scenario_id = contract$scenario_id, model_id = contract$model_id,
    reference_levels = length(contract$tau7), source_levels = length(contract$tau19),
    dense_levels = length(contract$tau73),
    inserted_levels_fitted = length(setdiff(contract$tau73, contract$tau19)),
    evaluation_rows = contract$evaluation_rows, automatic_promotion = FALSE,
    authoritative_models = "reference_k7_and_source_k19_unchanged",
    independent_dense_comparator = FALSE, mcmc_launched = FALSE,
    article_updated = FALSE, stringsAsFactors = FALSE)
  decision_path <- app_write_csv(decision, file.path(final, "decision.csv"))
  files <- c(setNames(file.path(final, names), sub("\\.csv$", "", names)),
    worker_manifest = worker_manifest, decision = decision_path)
  final_manifest <- app_joint_shared_write_manifest(final, files,
    filename = "final_manifest.csv")
  receipt <- app_joint_shared_verify_manifest(final, final_manifest)
  app_joint_regime_d73_require(nrow(receipt) == length(files) && all(receipt$verified),
    "K73 final manifest failed")
  app_write_csv(receipt, file.path(final, "final_manifest_verification.csv"))
  decision
}

app_joint_regime_d73_status <- function(control_root = app_path()) {
  contract <- app_joint_regime_d73_read_contract(control_root)
  runtime <- app_joint_regime_d73_runtime_root(control_root, contract)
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
