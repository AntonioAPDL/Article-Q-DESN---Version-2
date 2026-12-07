# Operator-aligned median-AL calibration after the Gaussian-mixture RHS frontier.

app_joint_gaussian_mixture_m1_contract_path <- function(control_root = app_path()) file.path(
  control_root, "application", "config", "joint_qdesn_gaussian_mixture_m1_v1_execution.csv")

app_joint_gaussian_mixture_m1_require <- function(ok, message) {
  if (!isTRUE(ok)) stop(paste("JOINT_GAUSSIAN_MIXTURE_M1:", message), call. = FALSE)
}

app_joint_gaussian_mixture_m1_scenario_root <- function(root, contract) {
  root <- normalizePath(root, mustWork = TRUE)
  if (identical(basename(root), contract$scenario_id)) return(root)
  path <- file.path(root, "scenarios", contract$scenario_id)
  app_joint_gaussian_mixture_m1_require(dir.exists(path),
    "authorized Gaussian-mixture scenario runtime is absent")
  normalizePath(path, mustWork = TRUE)
}

app_joint_gaussian_mixture_m1_read_contract <- function(control_root = app_path()) {
  table <- app_read_csv(app_joint_gaussian_mixture_m1_contract_path(control_root))
  app_check_required_columns(table, c("section", "name", "value", "type", "description"),
    "Gaussian-mixture M1 contract")
  if (anyDuplicated(table$name)) stop("Gaussian-mixture M1 contract fields are duplicated.",
    call. = FALSE)
  value <- function(name) {
    row <- table[table$name == name, , drop = FALSE]
    if (nrow(row) != 1L) stop(sprintf("Gaussian-mixture M1 field '%s' is not unique.", name),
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
    f3_manifest_sha256 = value("required_f3_manifest_sha256"),
    f3_decision_sha256 = value("required_f3_decision_sha256"),
    f3_selected_sha256 = value("required_f3_selected_sha256"),
    f3_parent_winners_sha256 = value("required_f3_parent_winners_sha256"),
    m1_plan_sha256 = value("required_m1_plan_sha256"),
    r2_oracle_manifest_sha256 = value("required_r2_oracle_manifest_sha256"),
    selected_ids = charvec("selected_candidate_ids"),
    parent_profiles = as.integer(value("parent_profile_count")),
    fixture_count = as.integer(value("fixture_count")),
    reservoir_seed_offsets = intvec("reservoir_seed_offsets"),
    origins = intvec("calibration_origins"), tau = as.numeric(value("quantile_level")),
    al_multipliers = numvec("al_scale_multipliers"),
    m1_workers = as.integer(value("m1_worker_count")),
    m1_advance = as.integer(value("m1_advance_count")),
    t1_taus = numvec("t1_tail_levels"),
    t1_seed_offset = as.integer(value("t1_fixture_seed_offset")),
    t1_workers = as.integer(value("t1_worker_count")),
    minimum_favorable_seeds = as.integer(value("minimum_favorable_seeds")),
    minimum_favorable_contexts = as.integer(value("minimum_favorable_contexts")),
    score_tolerance = as.numeric(value("score_improvement_tolerance")),
    fit_safeguard_reference = value("fit_safeguard_reference"),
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
    posterior_seed_offset = as.integer(value("posterior_seed_offset")),
    transition_seed_offset = as.integer(value("transition_seed_offset")),
    mixture_method = value("mixture_quantile_method"),
    particle_half_review = as.numeric(value("particle_half_relative_review_threshold")),
    primary_score = value("primary_score"), secondary_score = value("secondary_score"),
    maximum_workers = as.integer(value("maximum_physical_workers")),
    minimum_reserved_cores = as.integer(value("minimum_reserved_physical_cores")),
    minimum_data_free_gib = as.numeric(value("minimum_data_free_gib")),
    minimum_memory_gib = as.numeric(value("minimum_available_memory_gib")),
    pinned_r_version = value("pinned_r_version"))
  valid <- identical(out$version, "joint_qdesn_gaussian_mixture_m1_v1") &&
    identical(out$scenario_id, "gaussian_mixture_bridge") && out$parent_profiles == 3L &&
    identical(out$control_branch,
      "work/joint-qdesn-gaussian-mixture-m1-v1-20261207") &&
    length(out$selected_ids) == out$parent_profiles && !anyDuplicated(out$selected_ids) &&
    out$fixture_count == 3L && identical(out$reservoir_seed_offsets, c(0L, 101L, 202L)) &&
    identical(out$origins, 1:10) && identical(out$tau, 0.5) &&
    length(out$al_multipliers) == 8L && out$m1_workers == 216L &&
    out$m1_workers == out$parent_profiles * length(out$al_multipliers) *
      out$fixture_count * length(out$reservoir_seed_offsets) &&
    out$m1_advance == 3L && identical(out$t1_taus, c(0.05, 0.95)) &&
    out$t1_workers == out$m1_advance * length(out$t1_taus) * out$fixture_count *
      length(out$reservoir_seed_offsets) &&
    out$normal_max_iter == 500L && out$al_max_iter == 500L &&
    out$normal_tolerance == 0.001 && out$al_tolerance == 0.001 &&
    out$posterior_components == 32L && out$posterior_components %% 2L == 0L &&
    identical(out$mixture_method, "exact_al_cdf_root") &&
    identical(out$fit_safeguard_reference, "matched_scale_one_al") &&
    identical(out$primary_score, "dgp_expected_median_quantile_score")
  if (!valid) stop("Gaussian-mixture M1 contract is malformed.", call. = FALSE)
  out
}

app_joint_gaussian_mixture_m1_control_state <- function(control_root) {
  git <- function(...) {
    out <- system2("git", c("-C", control_root, ...), stdout = TRUE, stderr = TRUE)
    if (!length(out) || !is.null(attr(out, "status"))) {
      stop("Could not read the Gaussian-mixture M1 control Git state.", call. = FALSE)
    }
    trimws(out[[1L]])
  }
  list(head = git("rev-parse", "HEAD"), branch = git("branch", "--show-current"),
    module_sha256 = app_sha256_file(file.path(control_root, "application", "R",
      "joint_qdesn_gaussian_mixture_m1_v1.R")))
}

app_joint_gaussian_mixture_m1_verify_plan <- function(scenario_root, contract) {
  plan <- file.path(scenario_root, "rhsf_m1_worker_plan.csv")
  receipt <- file.path(scenario_root, "rhsf_m1_plan.sha256")
  app_joint_gaussian_mixture_m1_require(file.exists(plan) && file.exists(receipt),
    "frozen private M1 plan or receipt is absent")
  app_joint_gaussian_mixture_m1_require(
    identical(app_sha256_file(plan), contract$m1_plan_sha256) &&
      identical(readLines(receipt, warn = FALSE)[[1L]], contract$m1_plan_sha256),
    "frozen private M1 plan identity changed")
  invisible(TRUE)
}

app_joint_gaussian_mixture_m1_verify_f3 <- function(scenario_root, source_scenario, contract) {
  require <- app_joint_gaussian_mixture_m1_require
  paths <- c(file.path(scenario_root, c("rhsf_f3_final_manifest.csv",
    "rhsf_f3_decision.csv", "rhsf_f3_selected.csv",
    "rhsf_f3_parent_winners.csv", "rhsf_m1_worker_plan.csv",
    "rhsf_m1_plan.sha256")), file.path(source_scenario,
      "r2_oracle_final_manifest.csv"))
  require(all(file.exists(paths)), "F3 closeout, M1 plan, or source oracle is incomplete")
  expected <- c(contract$f3_manifest_sha256, contract$f3_decision_sha256,
    contract$f3_selected_sha256, contract$f3_parent_winners_sha256,
    contract$m1_plan_sha256, NA_character_, contract$r2_oracle_manifest_sha256)
  observed <- vapply(paths, app_sha256_file, character(1L))
  require(all(observed[!is.na(expected)] == expected[!is.na(expected)]),
    "F3, M1, or oracle frozen input identity changed")
  require(identical(readLines(paths[[6L]], warn = FALSE)[[1L]],
    contract$m1_plan_sha256), "M1 plan receipt does not match the plan")
  f3_verified <- app_joint_shared_verify_manifest(scenario_root, paths[[1L]])
  oracle_verified <- app_joint_shared_verify_manifest(source_scenario, paths[[7L]])
  require(nrow(f3_verified) > 0L && all(f3_verified$verified) &&
    nrow(oracle_verified) > 0L && all(oracle_verified$verified),
    "F3 or oracle final manifest does not verify")
  decision <- app_read_csv(paths[[2L]])
  selected <- app_read_csv(paths[[3L]])
  parent_winners <- app_read_csv(paths[[4L]])
  require(nrow(decision) == 1L && nrow(selected) == 3L && nrow(parent_winners) == 4L &&
    identical(decision$status[[1L]], "F3_COMPLETE_M1_FROZEN_NOT_LAUNCHED") &&
    as.integer(decision$workers[[1L]]) == 288L &&
    as.integer(decision$failed_workers[[1L]]) == 0L &&
    as.integer(decision$contract_disqualified_workers[[1L]]) == 0L &&
    as.integer(decision$m1_workers[[1L]]) == contract$m1_workers &&
    !app_as_bool_vec(decision$m1_launched)[[1L]] &&
    !app_as_bool_vec(decision$protected_rows_opened)[[1L]] &&
    !app_as_bool_vec(decision$article_updated)[[1L]] &&
    as.integer(decision$m1_profiles[[1L]]) == contract$parent_profiles &&
    setequal(selected$candidate_id, contract$selected_ids) &&
    all(selected$prior_spec_id %in% parent_winners$prior_spec_id),
    "F3 decision does not authorize M1")
  app_joint_gaussian_mixture_m1_verify_plan(scenario_root, contract)
  invisible(TRUE)
}

app_joint_gaussian_mixture_m1_plan_audit <- function(scenario_root, contract) {
  app_joint_gaussian_mixture_m1_verify_plan(scenario_root, contract)
  plan <- app_read_csv(file.path(scenario_root, "rhsf_m1_worker_plan.csv"))
  app_check_required_columns(plan, c("m1_worker_id", "candidate_id", "h2_prior_spec_id",
    "normal_rhs_tau0", "rhs_tau0", "rhs_zeta2_profile", "rhs_zeta2_fixed",
    "al_tau0_multiplier", "quantile_spec_id", "replicate_id", "dgp_seed",
    "reservoir_seed_offset", "fixture_path", "origin_indices"), "Gaussian-mixture M1 plan")
  context <- paste(plan$replicate_id, plan$reservoir_seed_offset, sep = "::")
  profile_context <- paste(plan$quantile_spec_id, context, sep = "::")
  checks <- c(rows = nrow(plan) == contract$m1_workers,
    ids = identical(sort(as.integer(plan$m1_worker_id)), seq_len(contract$m1_workers)),
    selected_architectures = setequal(unique(plan$candidate_id), contract$selected_ids),
    parents = length(unique(plan$h2_prior_spec_id)) == contract$parent_profiles,
    profiles = length(unique(plan$quantile_spec_id)) ==
      contract$parent_profiles * length(contract$al_multipliers),
    fixtures = length(unique(plan$replicate_id)) == contract$fixture_count,
    offsets = identical(sort(unique(as.integer(plan$reservoir_seed_offset))),
      contract$reservoir_seed_offsets),
    multipliers = identical(sort(unique(as.numeric(plan$al_tau0_multiplier))),
      sort(contract$al_multipliers)),
    contexts_per_profile = all(table(plan$quantile_spec_id) ==
      contract$fixture_count * length(contract$reservoir_seed_offsets)),
    unique_contexts = !anyDuplicated(profile_context),
    scale_identity = all(abs(plan$rhs_tau0 - plan$normal_rhs_tau0 *
      plan$al_tau0_multiplier) <= pmax(abs(plan$rhs_tau0), 1) * 1e-12),
    origins = all(plan$origin_indices == paste(contract$origins, collapse = ";")),
    fixtures_exist = all(file.exists(plan$fixture_path)),
    no_protected_paths = !any(grepl("final|evaluation|arm_b", plan$fixture_path,
      ignore.case = TRUE)),
    finite_scales = all(is.finite(plan$rhs_tau0) & plan$rhs_tau0 > 0 &
      is.finite(plan$normal_rhs_tau0) & plan$normal_rhs_tau0 > 0))
  data.frame(check = names(checks), passed = unname(checks), stringsAsFactors = FALSE)
}

app_joint_gaussian_mixture_m1_preflight <- function(root, source_root, control_root,
    scientific_root = getwd()) {
  contract <- app_joint_gaussian_mixture_m1_read_contract(control_root)
  scenario_root <- app_joint_gaussian_mixture_m1_scenario_root(root, contract)
  source_scenario <- app_joint_gaussian_mixture_m1_scenario_root(source_root, contract)
  observed_head <- trimws(system2("git", c("-C", scientific_root, "rev-parse", "HEAD"),
    stdout = TRUE)[[1L]])
  observed_branch <- trimws(system2("git", c("-C", scientific_root,
    "branch", "--show-current"), stdout = TRUE)[[1L]])
  app_joint_gaussian_mixture_m1_require(identical(observed_head, contract$scientific_head) &&
    identical(observed_branch, contract$scientific_branch),
    "scientific scorer worktree is not frozen")
  app_joint_gaussian_mixture_m1_verify_f3(scenario_root, source_scenario, contract)
  audit <- app_joint_gaussian_mixture_m1_plan_audit(scenario_root, contract)
  app_joint_gaussian_mixture_m1_require(all(audit$passed), "M1 plan audit failed")
  app_joint_aoa_r3_verify_oracles(source_scenario, contract)
  data.frame(status = "GAUSSIAN_MIXTURE_M1_PREFLIGHT_PASS",
    workers = contract$m1_workers,
    profiles = contract$parent_profiles * length(contract$al_multipliers),
    parent_profiles = contract$parent_profiles, fixtures = contract$fixture_count,
    reservoir_seeds = length(contract$reservoir_seed_offsets),
    origins = length(contract$origins), posterior_components = contract$posterior_components,
    selected_candidate_ids = paste(contract$selected_ids, collapse = ";"),
    protected_rows_opened = FALSE,
    scientific_head = contract$scientific_head, stringsAsFactors = FALSE)
}

app_joint_gaussian_mixture_m1_worker_reusable <- function(directory, scientific_head,
    plan_sha256, control_head, control_module_sha256) {
  if (!app_joint_aoa_worker_reusable(directory, scientific_head, plan_sha256)) return(FALSE)
  summary <- tryCatch(app_read_csv(file.path(directory, "summary.csv")),
    error = function(e) NULL)
  !is.null(summary) && nrow(summary) == 1L &&
    all(c("control_git_head", "control_module_sha256", "posterior_target_sha256",
      "effective_sampler_control_sha256") %in% names(summary)) &&
    identical(summary$control_git_head[[1L]], control_head) &&
    identical(summary$control_module_sha256[[1L]], control_module_sha256) &&
    nzchar(summary$posterior_target_sha256[[1L]]) &&
    nzchar(summary$effective_sampler_control_sha256[[1L]])
}

app_joint_gaussian_mixture_m1_zeta2 <- function(candidate, normal_fit) {
  fixed <- suppressWarnings(as.numeric(candidate$rhs_zeta2_fixed[[1L]]))
  if (length(fixed) == 1L && is.finite(fixed) && fixed > 0) {
    return(list(value = fixed, fixed = TRUE))
  }
  learned <- as.numeric(normal_fit$rhs_state$e_inv_zeta2)
  if (!is.finite(learned) || learned <= 0) stop("Learned normal slab is invalid.", call. = FALSE)
  list(value = 1 / learned, fixed = FALSE)
}

app_joint_gaussian_mixture_m1_normal_initializer <- function(design, candidate, base_contract,
    contract) {
  tr <- design$train_local
  backend <- if (ncol(design$X) >= length(tr)) "dual" else "primal"
  ridge <- app_joint_ridge_fit_dispatch(design$X[tr, , drop = FALSE], design$y[tr],
    ridge_tau2 = base_contract$ridge_tau2,
    intercept_var = base_contract$intercept_variance,
    sigma_a = base_contract$sigma_shape, sigma_b = base_contract$sigma_rate,
    backend = backend)
  warm <- app_joint_shared_ridge_warm_start(ridge, candidate, design)
  fixed <- suppressWarnings(as.numeric(candidate$rhs_zeta2_fixed[[1L]]))
  if (length(fixed) != 1L || !is.finite(fixed) || fixed <= 0) fixed <- NULL
  fit <- app_glofas_normal_rhs_fit(design$X[tr, , drop = FALSE], design$y[tr], warm,
    tau0 = as.numeric(candidate$normal_rhs_tau0[[1L]]), zeta2_fixed = fixed,
    max_iter = contract$normal_max_iter, min_iter = contract$normal_min_iter,
    tol = contract$normal_tolerance)
  slopes <- as.numeric(fit$beta_mean[-1L])
  covariance <- as.matrix(fit$beta_cov[-1L, -1L, drop = FALSE])
  residual_sd <- sqrt(as.numeric(fit$sigma2_mean))
  alpha <- as.numeric(fit$beta_mean[[1L]])
  location <- as.numeric(alpha + design$Z[tr, , drop = FALSE] %*% slopes)
  sigma <- max(mean(app_check_loss(design$y[tr], location, contract$tau)),
    residual_sd * 1e-4, 1e-8)
  zeta <- app_joint_gaussian_mixture_m1_zeta2(candidate, fit)
  rhs_state <- app_joint_qvp_initialize_rhs_state(1L, ncol(design$Z),
    tau0 = as.numeric(candidate$rhs_tau0[[1L]]), zeta2 = zeta$value,
    slab_fixed = zeta$fixed)
  rhs_state <- app_joint_qvp_update_rhs_vb_state(rhs_state, slopes, covariance,
    K = 1L, p = ncol(design$Z), n_inner = contract$rhs_vb_inner)$state
  list(beta_mean = slopes, beta_cov = covariance, alpha_mean = alpha,
    sigma_mean = sigma, residual_sd = residual_sd,
    alpha_prior_sd = contract$alpha_prior_sd_multiplier * residual_sd,
    zeta2 = zeta$value, slab_fixed = zeta$fixed, rhs_state = rhs_state,
    normal_rhs_tau0 = as.numeric(candidate$normal_rhs_tau0[[1L]]),
    ridge_backend = backend, normal_converged = isTRUE(fit$converged),
    normal_iterations = as.integer(fit$iterations),
    normal_final_delta = as.numeric(fit$final_delta), source = "matched_normal_rhs_vb")
}

app_joint_gaussian_mixture_m1_fit_al <- function(design, candidate, normal, contract) {
  init <- list(beta_mean = normal$beta_mean, beta_cov = normal$beta_cov,
    alpha_mean = normal$alpha_mean, sigma_mean = normal$sigma_mean,
    rhs_state = normal$rhs_state, iterations_completed = 0L)
  app_joint_qvp_fit_al_vb_tiny(y = design$y[design$train_local],
    Z = design$Z[design$train_local, , drop = FALSE], tau = contract$tau,
    max_iter = contract$al_max_iter, min_iter = contract$al_min_iter,
    tol = contract$al_tolerance, kappa = 1,
    tau0 = as.numeric(candidate$rhs_tau0[[1L]]), zeta2 = normal$zeta2,
    slab_fixed = normal$slab_fixed, a_sigma = contract$a_sigma,
    b_sigma = contract$b_sigma, alpha_prior_mean = normal$alpha_mean,
    alpha_prior_sd = normal$alpha_prior_sd, alpha_min_spacing = 0,
    max_dense_dim = ncol(design$Z), rhs_vb_inner = contract$rhs_vb_inner,
    rhs_freeze_iters = 0L, init = init)
}

app_joint_gaussian_mixture_m1_open_uniform <- function(u) pmin(pmax(as.numeric(u),
  .Machine$double.eps), 1 - .Machine$double.eps)

app_joint_gaussian_mixture_m1_al_cdf <- function(q, location, scale, tau = 0.5) {
  location <- as.numeric(location); scale <- as.numeric(scale)
  if (length(location) != length(scale) || !length(location) ||
      any(!is.finite(c(q, location, scale))) || any(scale <= 0) ||
      !is.finite(tau) || tau <= 0 || tau >= 1) {
    stop("AL mixture CDF inputs are malformed.", call. = FALSE)
  }
  left <- q < location
  out <- numeric(length(location))
  out[left] <- tau * exp((1 - tau) * (q - location[left]) / scale[left])
  out[!left] <- 1 - (1 - tau) * exp(-tau * (q - location[!left]) / scale[!left])
  mean(out)
}

app_joint_gaussian_mixture_m1_al_mixture_quantile <- function(location, scale,
    probability = 0.5, tau = 0.5) {
  location <- as.numeric(location); scale <- as.numeric(scale)
  if (length(location) == 1L) {
    return(location + scale * app_joint_qvp_qal(probability, tau))
  }
  eps <- 1e-12
  lower <- min(location + scale * app_joint_qvp_qal(eps, tau))
  upper <- max(location + scale * app_joint_qvp_qal(1 - eps, tau))
  objective <- function(q) app_joint_gaussian_mixture_m1_al_cdf(q, location, scale, tau) -
    probability
  stats::uniroot(objective, interval = c(lower, upper), tol = 1e-10,
    extendInt = "yes")$root
}

app_joint_gaussian_mixture_m1_posterior_components <- function(fit, n, seed) {
  beta <- app_joint_recursive_mvn_draws(fit$beta_mean, fit$beta_cov, n, seed)
  nodes <- (seq_len(n) - 0.5) / n
  set.seed(as.integer(seed) + 1L)
  nodes <- nodes[sample.int(n)]
  precision <- stats::qgamma(app_joint_gaussian_mixture_m1_open_uniform(nodes),
    shape = fit$sigma_shape[[1L]], rate = fit$sigma_rate[[1L]])
  sigma <- 1 / precision
  if (any(!is.finite(beta)) || any(!is.finite(sigma)) || any(sigma <= 0)) {
    stop("Median AL posterior components are nonfinite.", call. = FALSE)
  }
  list(beta = beta, sigma = sigma, alpha = as.numeric(fit$alpha_mean[[1L]]),
    covariance_repair = attr(beta, "covariance_repair"),
    alpha_uncertainty_included = FALSE)
}

app_joint_gaussian_mixture_m1_recursive_al_mixture <- function(design, fixture, fit,
    base_contract, origin_indices, contract, posterior_seed, transition_seed) {
  blocks <- app_joint_sw_origin_rows(design, origin_indices,
    base_contract$calibration_max_lead)
  score_local <- unlist(blocks, use.names = FALSE)
  n_score <- length(score_local); M <- contract$posterior_components
  components <- app_joint_gaussian_mixture_m1_posterior_components(fit, M, posterior_seed)
  set.seed(as.integer(transition_seed))
  uniforms <- matrix(stats::runif(M * n_score), nrow = M)
  qhat <- qhat_half <- pred_mean <- pred_sd <- numeric(n_score)
  full_time <- origin <- horizon <- integer(n_score)
  state_count <- saturated_count <- 0L
  state_max_abs <- 0; state_finite <- TRUE; cursor <- 0L
  innovation_mean <- (1 - 2 * contract$tau) /
    (contract$tau * (1 - contract$tau))
  innovation_sd <- app_joint_qvp_al_sd(contract$tau)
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
      state_max_abs <- if (all(is.finite(values))) {
        max(c(state_max_abs, abs(values)))
      } else Inf
      location <- components$alpha + rowSums(step$z * components$beta)
      qhat[[cursor]] <- app_joint_gaussian_mixture_m1_al_mixture_quantile(location,
        components$sigma, contract$tau, contract$tau)
      half <- seq_len(M %/% 2L)
      qhat_half[[cursor]] <- app_joint_gaussian_mixture_m1_al_mixture_quantile(location[half],
        components$sigma[half], contract$tau, contract$tau)
      component_mean <- location + components$sigma * innovation_mean
      pred_mean[[cursor]] <- mean(component_mean)
      pred_sd[[cursor]] <- sqrt(max(mean((components$sigma * innovation_sd)^2 +
        component_mean^2) - pred_mean[[cursor]]^2, .Machine$double.eps))
      generated <- location + components$sigma * app_joint_qvp_qal(
        app_joint_gaussian_mixture_m1_open_uniform(uniforms[, cursor]), contract$tau)
      if (ncol(lag_buffer) > 1L) {
        lag_buffer[, -1L] <- lag_buffer[, -ncol(lag_buffer), drop = FALSE]
      }
      lag_buffer[, 1L] <- generated
      full_time[[cursor]] <- tt
      origin[[cursor]] <- origin_indices[[block_position]]
      horizon[[cursor]] <- hh
    }
  }
  if (cursor != n_score || any(!is.finite(c(qhat, qhat_half, pred_mean, pred_sd))) ||
      !state_finite) stop("Median AL recursive mixture produced nonfinite functionals.",
    call. = FALSE)
  list(qhat = qhat, qhat_half = qhat_half, pred_mean = pred_mean,
    pred_sd = pred_sd, score_local = score_local, full_time_index = full_time,
    origin_index = origin, horizon = horizon, posterior_seed = as.integer(posterior_seed),
    transition_seed = as.integer(transition_seed),
    recursive_state_saturation_fraction = saturated_count / max(state_count, 1L),
    recursive_state_max_abs = state_max_abs, recursive_state_finite = state_finite,
    covariance_repair = components$covariance_repair,
    alpha_uncertainty_included = components$alpha_uncertainty_included)
}

app_joint_gaussian_mixture_m1_identity_hashes <- function(candidate, design, normal, contract) {
  fmt <- function(x) paste(format(as.numeric(x), digits = 17L, scientific = TRUE),
    collapse = ";")
  design_sha <- app_joint_qvp_sha256_text(paste(dim(design$Z), fmt(design$y[design$train_local]),
    fmt(design$Z[design$train_local, , drop = FALSE]), sep = "|"))
  target <- app_joint_qvp_sha256_text(paste("independent_al_rhs_vb", contract$tau,
    candidate$rhs_tau0[[1L]], normal$zeta2, normal$slab_fixed, contract$a_sigma,
    contract$b_sigma, fmt(normal$alpha_mean), fmt(normal$alpha_prior_sd), design_sha,
    sep = "|"))
  control <- app_joint_qvp_sha256_text(paste(contract$al_max_iter,
    contract$al_min_iter, contract$al_tolerance, contract$rhs_vb_inner,
    contract$posterior_components, contract$posterior_seed_offset,
    contract$transition_seed_offset, contract$mixture_method, sep = "|"))
  list(design_sha256 = design_sha, posterior_target_sha256 = target,
    effective_sampler_control_sha256 = control)
}

app_joint_gaussian_mixture_m1_score <- function(fixture, candidate, base_contract,
    origin_indices, oracle, contract) {
  total_started <- proc.time()[[3L]]
  design_started <- proc.time()[[3L]]
  design <- app_joint_pure_build_design(fixture, candidate, base_contract, selector = TRUE)
  design_seconds <- proc.time()[[3L]] - design_started
  app_joint_gaussian_mixture_m1_require(ncol(design$Z) <= base_contract$ordinary_promotion_dimension,
    "selected architecture exceeds the frozen joint-backend ceiling")
  normal_started <- proc.time()[[3L]]
  normal <- app_joint_gaussian_mixture_m1_normal_initializer(design, candidate, base_contract,
    contract)
  normal_seconds <- proc.time()[[3L]] - normal_started
  identity <- app_joint_gaussian_mixture_m1_identity_hashes(candidate, design, normal, contract)
  fit_started <- proc.time()[[3L]]
  fit <- app_joint_gaussian_mixture_m1_fit_al(design, candidate, normal, contract)
  fit_seconds <- proc.time()[[3L]] - fit_started
  posterior_seed <- as.integer(candidate$dgp_seed[[1L]]) + contract$posterior_seed_offset
  transition_seed <- as.integer(candidate$dgp_seed[[1L]]) + contract$transition_seed_offset
  forecast_started <- proc.time()[[3L]]
  pred <- app_joint_gaussian_mixture_m1_recursive_al_mixture(design, fixture, fit,
    base_contract, origin_indices, contract, posterior_seed, transition_seed)
  forecast_seconds <- proc.time()[[3L]] - forecast_started
  map <- data.frame(origin_index = pred$origin_index, horizon = pred$horizon,
    full_time_index = pred$full_time_index, stringsAsFactors = FALSE)
  app_joint_gaussian_mixture_m1_require(identical(oracle$forecast_map, map),
    "M1 forecast does not align with the frozen DGP oracle")
  median_index <- match(contract$tau, oracle$tau)
  app_joint_gaussian_mixture_m1_require(!is.na(median_index), "oracle has no median level")
  primary <- app_joint_recursive_oracle_point_score(oracle, matrix(pred$qhat, ncol = 1L),
    contract$tau, 1)
  half <- app_joint_recursive_oracle_point_score(oracle,
    matrix(pred$qhat_half, ncol = 1L), contract$tau, 1)
  realized_rows <- 2 * app_check_loss(oracle$observed_y, pred$qhat, contract$tau)
  half_shift <- abs(primary$origin_marginal_dgp_integrated_acrps -
    half$origin_marginal_dgp_integrated_acrps) /
    max(abs(primary$origin_marginal_dgp_integrated_acrps), 1e-12)
  tr <- design$train_local
  fit_hat <- as.numeric(fit$alpha_mean[[1L]] +
    design$Z[tr, , drop = FALSE] %*% as.numeric(fit$beta_mean))
  fit_truth <- design$true_q[tr, match(contract$tau, design$tau)]
  forecast_truth <- oracle$true_q[, median_index]
  h1 <- pred$horizon == 1L
  repair <- pred$covariance_repair
  trace <- fit$trace
  summary <- cbind(candidate, data.frame(status = "completed", tau = contract$tau,
    method = "independent_al_rhs_vb_recursive_predictive_mixture",
    forecast_operator = "al_vb_posterior_predictive_mixture_exact_cdf_median",
    mixture_quantile_method = contract$mixture_method,
    initialization_source = "matched_fixed_h2_normal_rhs_vb",
    ridge_backend = normal$ridge_backend, n_analysis = nrow(design$Z),
    n_train = length(tr), n_calibration_scored = length(pred$score_local),
    origin_indices = paste(origin_indices, collapse = ";"),
    protected_rows_loaded = design$diagnostic$protected_rows_loaded,
    n_features = ncol(design$Z), effective_rank = design$diagnostic$effective_rank,
    condition_number = design$diagnostic$condition_number,
    state_saturation_fraction = design$diagnostic$state_saturation_fraction,
    recursive_state_saturation_fraction = pred$recursive_state_saturation_fraction,
    recursive_state_max_abs = pred$recursive_state_max_abs,
    recursive_state_finite = pred$recursive_state_finite,
    posterior_components = contract$posterior_components,
    posterior_seed = pred$posterior_seed, transition_seed = pred$transition_seed,
    alpha_uncertainty_included = pred$alpha_uncertainty_included,
    dgp_expected_median_quantile_score =
      primary$origin_marginal_dgp_integrated_acrps,
    realized_median_quantile_score = primary$realized_acrps,
    calibration_median_quantile_score_mean = mean(realized_rows),
    calibration_median_quantile_score_sd = stats::sd(realized_rows),
    particle_half_dgp_expected_median_score =
      half$origin_marginal_dgp_integrated_acrps,
    particle_half_relative_shift = half_shift,
    particle_stability_review = half_shift > contract$particle_half_review,
    training_quantile_mae = mean(abs(fit_hat - fit_truth)),
    training_quantile_rmse = sqrt(mean((fit_hat - fit_truth)^2)),
    horizon1_quantile_mae = mean(abs(pred$qhat[h1] - forecast_truth[h1])),
    horizon1_quantile_rmse = sqrt(mean((pred$qhat[h1] - forecast_truth[h1])^2)),
    recursive_quantile_mae = mean(abs(pred$qhat - forecast_truth)),
    recursive_quantile_rmse = sqrt(mean((pred$qhat - forecast_truth)^2)),
    quantile_functionals_finite = all(is.finite(c(fit_hat, fit_truth, pred$qhat,
      forecast_truth))), normal_rhs_converged = normal$normal_converged,
    normal_rhs_iterations = normal$normal_iterations,
    normal_rhs_final_delta = normal$normal_final_delta,
    converged = isTRUE(fit$converged),
    convergence_status = if (isTRUE(fit$converged)) "pass" else "review_max_iter",
    iterations = as.integer(fit$iterations_completed),
    final_delta = as.numeric(utils::tail(trace$max_beta_change, 1L)),
    beta_l2 = sqrt(sum(fit$beta_mean^2)), beta_max_abs = max(abs(fit$beta_mean)),
    sigma_mean = as.numeric(fit$sigma_mean[[1L]]),
    covariance_min_eigenvalue = repair$min_eigenvalue[[1L]],
    covariance_clipped_eigenvalues = repair$clipped_eigenvalues[[1L]],
    posterior_target_sha256 = identity$posterior_target_sha256,
    effective_sampler_control_sha256 = identity$effective_sampler_control_sha256,
    posterior_data_design_sha256 = identity$design_sha256,
    design_seconds = design_seconds, normal_fit_seconds = normal_seconds,
    al_fit_seconds = fit_seconds, forecast_seconds = forecast_seconds,
    runtime_seconds = proc.time()[[3L]] - total_started,
    peak_rss_kib = app_joint_sw_vm_hwm_kib(), stringsAsFactors = FALSE))
  detail <- data.frame(full_time_index = pred$full_time_index,
    origin_index = pred$origin_index, horizon = pred$horizon, tau = contract$tau,
    y = oracle$observed_y, qhat = pred$qhat, qhat_half = pred$qhat_half,
    predictive_mean = pred$pred_mean, predictive_sd = pred$pred_sd,
    true_origin_marginal_quantile = forecast_truth,
    realized_median_quantile_score = realized_rows, stringsAsFactors = FALSE)
  list(summary = summary, detail = detail, trace = trace,
    fit = app_joint_shared_quantile_compact_fit(fit), normal_initializer = normal,
    design = design)
}

app_joint_gaussian_mixture_m1_run_worker <- function(root, source_root, control_root, worker_id) {
  contract <- app_joint_gaussian_mixture_m1_read_contract(control_root)
  scenario_root <- app_joint_gaussian_mixture_m1_scenario_root(root, contract)
  source_scenario <- app_joint_gaussian_mixture_m1_scenario_root(source_root, contract)
  git_state <- app_joint_shared_git_state()
  app_joint_gaussian_mixture_m1_require(identical(git_state$head[[1L]], contract$scientific_head) &&
    identical(git_state$branch[[1L]], contract$scientific_branch),
    "worker is not running from the frozen scientific source")
  control_state <- app_joint_gaussian_mixture_m1_control_state(control_root)
  expected_control_head <- Sys.getenv("JOINT_GAUSSIAN_MIXTURE_M1_CONTROL_HEAD", unset = "")
  app_joint_gaussian_mixture_m1_require(nzchar(expected_control_head) &&
    identical(control_state$head, expected_control_head),
    "worker control commit is not explicitly pinned")
  app_joint_gaussian_mixture_m1_verify_plan(scenario_root, contract)
  plan <- app_read_csv(file.path(scenario_root, "rhsf_m1_worker_plan.csv"))
  row <- plan[plan$m1_worker_id == as.integer(worker_id), , drop = FALSE]
  app_joint_gaussian_mixture_m1_require(nrow(row) == 1L, "worker ID is not unique")
  out <- app_joint_aoa_worker_dir(scenario_root, "m1", worker_id)
  plan_hash <- readLines(file.path(scenario_root, "rhsf_m1_plan.sha256"), warn = FALSE)[[1L]]
  if (app_joint_gaussian_mixture_m1_worker_reusable(out, contract$scientific_head, plan_hash,
      control_state$head, control_state$module_sha256)) return(invisible(out))
  tmp <- paste0(out, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE); app_ensure_dir(tmp)
  base <- app_joint_sw_read_contract(file.path(source_root,
    "stronger_window_base_contract.csv"))
  oracle_registry <- app_read_csv(file.path(source_scenario, "r2_oracle_registry.csv"))
  oracle_row <- oracle_registry[oracle_registry$replicate_id == row$replicate_id[[1L]],
    , drop = FALSE]
  app_joint_gaussian_mixture_m1_require(nrow(oracle_row) == 1L &&
    file.exists(oracle_row$oracle_path[[1L]]) &&
    identical(app_sha256_file(oracle_row$oracle_path[[1L]]),
      oracle_row$oracle_sha256[[1L]]), "worker oracle identity failed")
  oracle <- readRDS(oracle_row$oracle_path[[1L]])
  fixture <- readRDS(row$fixture_path[[1L]])
  origins <- as.integer(strsplit(row$origin_indices[[1L]], ";", fixed = TRUE)[[1L]])
  started <- Sys.time()
  captured <- app_joint_sw_capture_warnings(function() {
    tryCatch(app_joint_gaussian_mixture_m1_score(fixture, row, base, origins, oracle, contract),
      error = identity)
  })
  warnings <- captured$warnings
  if (inherits(captured$value, "error")) {
    summary <- cbind(row, data.frame(status = "contract_disqualified", tau = contract$tau,
      disqualification_reason = conditionMessage(captured$value),
      protected_rows_loaded = 0L, recursive_state_finite = FALSE,
      dgp_expected_median_quantile_score = NA_real_,
      realized_median_quantile_score = NA_real_, training_quantile_mae = NA_real_,
      horizon1_quantile_mae = NA_real_, recursive_quantile_mae = NA_real_,
      quantile_functionals_finite = FALSE, hard_functional_pass = FALSE,
      convergence_review_only = TRUE, warning_count = length(warnings),
      warning_messages = paste(warnings, collapse = " | "),
      posterior_target_sha256 = "disqualified_before_target",
      effective_sampler_control_sha256 = "disqualified_before_control",
      runtime_seconds_total = as.numeric(difftime(Sys.time(), started, units = "secs")),
      stringsAsFactors = FALSE))
    detail <- NULL; trace <- data.frame(); fit <- normal <- NULL
  } else {
    result <- captured$value
    summary <- result$summary
    summary$convergence_review_only <- !isTRUE(app_as_bool_vec(summary$converged)[[1L]]) ||
      !isTRUE(app_as_bool_vec(summary$normal_rhs_converged)[[1L]]) ||
      isTRUE(app_as_bool_vec(summary$particle_stability_review)[[1L]])
    summary$warning_count <- length(warnings)
    summary$warning_messages <- paste(warnings, collapse = " | ")
    summary$runtime_seconds_total <- as.numeric(difftime(Sys.time(), started, units = "secs"))
    summary$hard_functional_pass <-
      isTRUE(app_as_bool_vec(summary$quantile_functionals_finite)[[1L]]) &&
      isTRUE(app_as_bool_vec(summary$recursive_state_finite)[[1L]]) &&
      as.integer(summary$protected_rows_loaded[[1L]]) == 0L &&
      all(is.finite(c(summary$training_quantile_mae[[1L]],
        summary$horizon1_quantile_mae[[1L]], summary$recursive_quantile_mae[[1L]],
        summary$dgp_expected_median_quantile_score[[1L]],
        summary$realized_median_quantile_score[[1L]])))
    summary$disqualification_reason <- ""
    detail <- result$detail; trace <- result$trace
    fit <- result$fit; normal <- result$normal_initializer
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
  if (!is.null(detail)) files <- c(files,
    detail = app_write_csv(detail, file.path(tmp, "detail.csv")))
  if (nrow(trace)) files <- c(files,
    trace = app_write_csv(trace, file.path(tmp, "vb_trace.csv")))
  if (!is.null(fit)) {
    fit_path <- file.path(tmp, "fit_initializer.rds")
    saveRDS(fit, fit_path, version = 3L, compress = "xz")
    normal_path <- file.path(tmp, "normal_initializer.rds")
    saveRDS(normal, normal_path, version = 3L, compress = "xz")
    files <- c(files, fit_initializer = fit_path, normal_initializer = normal_path)
  }
  app_joint_shared_write_manifest(tmp, files)
  verified <- app_joint_shared_verify_manifest(tmp, file.path(tmp, "artifact_manifest.csv"))
  app_joint_gaussian_mixture_m1_require(nrow(verified) == length(files) && all(verified$verified),
    "worker artifact manifest failed")
  writeLines("completed", file.path(tmp, "DONE"))
  if (dir.exists(out)) unlink(out, recursive = TRUE, force = TRUE)
  app_ensure_dir(dirname(out))
  if (!file.rename(tmp, out)) stop("Could not publish Gaussian-mixture M1 worker.", call. = FALSE)
  invisible(out)
}

app_joint_gaussian_mixture_m1_seed_summary <- function(scores) {
  groups <- split(scores, paste(scores$quantile_spec_id, scores$reservoir_seed_offset,
    sep = "::"))
  app_bind_rows_fill(lapply(groups, function(x) {
    completed <- x$status == "completed" & app_as_bool_vec(x$hard_functional_pass)
    data.frame(quantile_spec_id = x$quantile_spec_id[[1L]],
      h2_prior_spec_id = x$h2_prior_spec_id[[1L]],
      rhs_tau0 = as.numeric(x$rhs_tau0[[1L]]),
      al_tau0_multiplier = as.numeric(x$al_tau0_multiplier[[1L]]),
      reservoir_seed_offset = as.integer(x$reservoir_seed_offset[[1L]]),
      contexts = nrow(x), completed_contexts = sum(completed),
      score_mean = if (all(completed))
        mean(x$dgp_expected_median_quantile_score) else Inf,
      score_worst = if (all(completed))
        max(x$dgp_expected_median_quantile_score) else Inf,
      training_mae_mean = if (all(completed)) mean(x$training_quantile_mae) else Inf,
      horizon1_mae_mean = if (all(completed)) mean(x$horizon1_quantile_mae) else Inf,
      recursive_mae_mean = if (all(completed)) mean(x$recursive_quantile_mae) else Inf,
      hard_functional_pass_all = all(completed), stringsAsFactors = FALSE)
  }))
}

app_joint_gaussian_mixture_m1_contrasts <- function(scores) {
  contexts <- c("replicate_id", "reservoir_seed_offset")
  app_bind_rows_fill(lapply(split(scores, scores$h2_prior_spec_id), function(parent) {
    reference_ids <- unique(parent$quantile_spec_id[
      abs(parent$al_tau0_multiplier - 1) <= 1e-12])
    app_joint_gaussian_mixture_m1_require(length(reference_ids) == 1L,
      "M1 parent has no unique scale-one reference")
    reference <- parent[parent$quantile_spec_id == reference_ids[[1L]],
      c(contexts, "dgp_expected_median_quantile_score"), drop = FALSE]
    names(reference)[[3L]] <- "reference_score"
    merged <- merge(parent[, c("quantile_spec_id", contexts,
      "dgp_expected_median_quantile_score"), drop = FALSE], reference,
      by = contexts, all.x = TRUE, sort = FALSE)
    merged$delta <- merged$dgp_expected_median_quantile_score - merged$reference_score
    app_bind_rows_fill(lapply(split(merged, merged$quantile_spec_id), function(x) {
      seed <- stats::aggregate(delta ~ reservoir_seed_offset, x, mean)
      data.frame(h2_prior_spec_id = parent$h2_prior_spec_id[[1L]],
        quantile_spec_id = x$quantile_spec_id[[1L]],
        reference_quantile_spec_id = reference_ids[[1L]], mean_delta = mean(x$delta),
        favorable_contexts = sum(x$delta < 0), tied_contexts = sum(x$delta == 0),
        contexts = nrow(x), favorable_seeds = sum(seed$delta < 0),
        tied_seeds = sum(seed$delta == 0), seeds = nrow(seed),
        stringsAsFactors = FALSE)
    }))
  }))
}

app_joint_gaussian_mixture_m1_apply_rules <- function(scores, scenario_root, source_root, contract) {
  groups <- split(scores, scores$quantile_spec_id)
  aggregate <- app_bind_rows_fill(lapply(groups, function(x) {
    completed <- x$status == "completed" & app_as_bool_vec(x$hard_functional_pass)
    mean_or_inf <- function(field) if (all(completed)) mean(as.numeric(x[[field]])) else Inf
    max_or_inf <- function(field) if (all(completed)) max(as.numeric(x[[field]])) else Inf
    meta <- x[1L, intersect(c("scenario_id", "candidate_id", "structural_signature",
      "architecture_signature", "D", "n", "retained_state_budget", "response_lags",
      "alpha", "rho", "pi_w", "pi_in", "input_scale", "normal_rhs_tau0",
      "rhs_tau0", "rhs_zeta2_profile", "rhs_zeta2_fixed", "h2_prior_spec_id",
      "quantile_spec_id", "al_tau0_multiplier"), names(x)), drop = FALSE]
    cbind(meta, data.frame(contexts = nrow(x), completed_contexts = sum(completed),
      training_quantile_mae_mean = mean_or_inf("training_quantile_mae"),
      training_quantile_mae_worst = max_or_inf("training_quantile_mae"),
      horizon1_quantile_mae_mean = mean_or_inf("horizon1_quantile_mae"),
      horizon1_quantile_mae_worst = max_or_inf("horizon1_quantile_mae"),
      recursive_quantile_mae_mean = mean_or_inf("recursive_quantile_mae"),
      recursive_quantile_mae_worst = max_or_inf("recursive_quantile_mae"),
      dgp_expected_median_quantile_score_mean =
        mean_or_inf("dgp_expected_median_quantile_score"),
      dgp_expected_median_quantile_score_worst =
        max_or_inf("dgp_expected_median_quantile_score"),
      realized_median_quantile_score_mean = mean_or_inf("realized_median_quantile_score"),
      particle_half_relative_shift_mean = mean_or_inf("particle_half_relative_shift"),
      particle_half_relative_shift_worst = max_or_inf("particle_half_relative_shift"),
      hard_functional_pass_all = all(completed),
      convergence_review_contexts = sum(app_as_bool_vec(x$convergence_review_only)),
      particle_review_contexts = sum(app_as_bool_vec(x$particle_stability_review)),
      warning_count_sum = sum(as.integer(x$warning_count)),
      runtime_seconds_mean = mean(as.numeric(x$runtime_seconds_total)),
      stringsAsFactors = FALSE))
  }))
  seed_summary <- app_joint_gaussian_mixture_m1_seed_summary(scores)
  f3 <- app_read_csv(file.path(scenario_root, "rhsf_f3_aggregate.csv"))
  scientific <- app_joint_aoa_read_contract(file.path(source_root, "frozen_contract.csv"))
  limit <- function(reference, relative, absolute) {
    reference + max(abs(reference) * relative, absolute)
  }
  aggregate$training_mean_limit <- aggregate$training_worst_limit <-
    aggregate$horizon1_mean_limit <- aggregate$horizon1_worst_limit <- NA_real_
  aggregate$normal_parent_training_mean <- aggregate$normal_parent_training_worst <-
    aggregate$normal_parent_horizon1_mean <- aggregate$normal_parent_horizon1_worst <- NA_real_
  for (i in seq_len(nrow(aggregate))) {
    parent <- f3[f3$prior_spec_id == aggregate$h2_prior_spec_id[[i]], , drop = FALSE]
    app_joint_gaussian_mixture_m1_require(nrow(parent) == 1L,
      "M1 parent is absent from the frozen F3 aggregate")
    reference <- aggregate[aggregate$h2_prior_spec_id == aggregate$h2_prior_spec_id[[i]] &
      abs(aggregate$al_tau0_multiplier - 1) <= 1e-12, , drop = FALSE]
    app_joint_gaussian_mixture_m1_require(nrow(reference) == 1L &&
      app_as_bool_vec(reference$hard_functional_pass_all)[[1L]],
      "M1 matched scale-one AL fit reference is unavailable")
    aggregate$training_mean_limit[[i]] <- limit(reference$training_quantile_mae_mean[[1L]],
      scientific$median_relative_margin, scientific$median_absolute_margin)
    aggregate$training_worst_limit[[i]] <- limit(reference$training_quantile_mae_worst[[1L]],
      scientific$median_relative_margin, scientific$median_absolute_margin)
    aggregate$horizon1_mean_limit[[i]] <- limit(reference$horizon1_quantile_mae_mean[[1L]],
      scientific$horizon1_relative_margin, scientific$horizon1_absolute_margin)
    aggregate$horizon1_worst_limit[[i]] <- limit(reference$horizon1_quantile_mae_worst[[1L]],
      scientific$horizon1_relative_margin, scientific$horizon1_absolute_margin)
    aggregate$normal_parent_training_mean[[i]] <- parent$training_location_mae_mean[[1L]]
    aggregate$normal_parent_training_worst[[i]] <- parent$training_location_mae_worst[[1L]]
    aggregate$normal_parent_horizon1_mean[[i]] <- parent$horizon1_location_mae_mean[[1L]]
    aggregate$normal_parent_horizon1_worst[[i]] <- parent$horizon1_location_mae_worst[[1L]]
  }
  aggregate$seed_groups_complete <- vapply(aggregate$quantile_spec_id, function(id) {
    x <- seed_summary[seed_summary$quantile_spec_id == id, , drop = FALSE]
    nrow(x) == length(contract$reservoir_seed_offsets) &&
      all(app_as_bool_vec(x$hard_functional_pass_all))
  }, logical(1L))
  aggregate$fit_capable <- app_as_bool_vec(aggregate$hard_functional_pass_all) &
    aggregate$seed_groups_complete &
    aggregate$training_quantile_mae_mean <= aggregate$training_mean_limit &
    aggregate$training_quantile_mae_worst <= aggregate$training_worst_limit &
    aggregate$horizon1_quantile_mae_mean <= aggregate$horizon1_mean_limit &
    aggregate$horizon1_quantile_mae_worst <= aggregate$horizon1_worst_limit
  contrasts <- app_joint_gaussian_mixture_m1_contrasts(scores)
  index <- match(aggregate$quantile_spec_id, contrasts$quantile_spec_id)
  app_joint_gaussian_mixture_m1_require(!anyNA(index), "M1 matched contrasts are incomplete")
  aggregate$reference_quantile_spec_id <- contrasts$reference_quantile_spec_id[index]
  aggregate$matched_mean_delta <- contrasts$mean_delta[index]
  aggregate$matched_favorable_contexts <- contrasts$favorable_contexts[index]
  aggregate$matched_favorable_seeds <- contrasts$favorable_seeds[index]
  aggregate$selection_supported <- abs(aggregate$al_tau0_multiplier - 1) <= 1e-12 |
    (aggregate$matched_mean_delta < -contract$score_tolerance &
      aggregate$matched_favorable_contexts >= contract$minimum_favorable_contexts &
      aggregate$matched_favorable_seeds >= contract$minimum_favorable_seeds)
  ordering <- order(!aggregate$fit_capable, !aggregate$selection_supported,
    aggregate$dgp_expected_median_quantile_score_mean,
    aggregate$dgp_expected_median_quantile_score_worst,
    aggregate$particle_half_relative_shift_worst,
    aggregate$recursive_quantile_mae_worst,
    aggregate$training_quantile_mae_mean, aggregate$quantile_spec_id)
  aggregate$rank <- match(seq_len(nrow(aggregate)), ordering)
  list(aggregate = aggregate, seed_summary = seed_summary, contrasts = contrasts)
}

app_joint_gaussian_mixture_m1_materialize_t1_fixtures <- function(scenario_root, source_root,
    contract) {
  base <- app_joint_sw_read_contract(file.path(source_root,
    "stronger_window_base_contract.csv"))
  derived <- app_joint_sw_derived_dgp_registry(base, app_joint_sw_read_registry())
  source <- derived[derived$scenario_id == contract$scenario_id, , drop = FALSE]
  scenario <- app_joint_aoa_read_scenarios()
  scenario <- scenario[scenario$scenario_id == contract$scenario_id, , drop = FALSE]
  app_joint_gaussian_mixture_m1_require(nrow(source) == 1L && nrow(scenario) == 1L,
    "T1 fixture source is absent")
  directory <- file.path(scenario_root, "fixtures", "gaussian_mixture_bridge_t1")
  app_ensure_dir(directory)
  app_bind_rows_fill(lapply(seq_len(contract$fixture_count), function(replicate_id) {
    row <- source
    row$seed <- as.integer(scenario$selector_seed_base[[1L]]) +
      contract$t1_seed_offset + replicate_id - 1L
    row$seed_role <- sprintf("aoa_gaussian_mixture_bridge_t1_rep%02d", replicate_id)
    fixture <- app_joint_qdesn_fixture_from_registry_row(row)
    fixture$registry_row <- row
    selector <- app_joint_aoa_selector_fixture(fixture, base)
    path <- file.path(directory, sprintf("t1_rep%02d.rds", replicate_id))
    saveRDS(selector, path, version = 3L, compress = "xz")
    data.frame(scenario_id = contract$scenario_id, replicate_id = replicate_id,
      dgp_seed = row$seed[[1L]], seed_role = row$seed_role[[1L]],
      fixture_path = normalizePath(path, mustWork = TRUE),
      size_bytes = file.info(path)$size, sha256 = app_sha256_file(path),
      protected_rows_persisted = selector$protected_rows_persisted,
      stringsAsFactors = FALSE)
  }))
}

app_joint_gaussian_mixture_m1_selected_initializers <- function(scenario_root, selected) {
  plan <- app_read_csv(file.path(scenario_root, "rhsf_m1_worker_plan.csv"))
  rows <- plan[plan$quantile_spec_id %in% selected$quantile_spec_id, , drop = FALSE]
  app_bind_rows_fill(lapply(seq_len(nrow(rows)), function(i) {
    worker <- app_joint_aoa_worker_dir(scenario_root, "m1", rows$m1_worker_id[[i]])
    fit <- file.path(worker, "fit_initializer.rds")
    normal <- file.path(worker, "normal_initializer.rds")
    manifest <- file.path(worker, "artifact_manifest.csv")
    app_joint_gaussian_mixture_m1_require(all(file.exists(c(fit, normal, manifest))),
      "selected M1 initializer artifact is absent")
    data.frame(quantile_spec_id = rows$quantile_spec_id[[i]],
      m1_worker_id = rows$m1_worker_id[[i]], replicate_id = rows$replicate_id[[i]],
      reservoir_seed_offset = rows$reservoir_seed_offset[[i]],
      fit_initializer_path = normalizePath(fit), fit_initializer_sha256 = app_sha256_file(fit),
      normal_initializer_path = normalizePath(normal),
      normal_initializer_sha256 = app_sha256_file(normal),
      worker_manifest_sha256 = app_sha256_file(manifest), stringsAsFactors = FALSE)
  }))
}

app_joint_gaussian_mixture_m1_freeze_t1 <- function(scenario_root, source_root, selected,
    contract) {
  fixtures <- app_joint_gaussian_mixture_m1_materialize_t1_fixtures(scenario_root,
    source_root, contract)
  m1_plan <- app_read_csv(file.path(scenario_root, "rhsf_m1_worker_plan.csv"))
  rows <- list()
  for (i in seq_len(nrow(selected))) {
    profile <- selected$quantile_spec_id[[i]]
    source <- m1_plan[m1_plan$quantile_spec_id == profile, , drop = FALSE]
    for (offset in contract$reservoir_seed_offsets) {
      template <- source[source$reservoir_seed_offset == offset, , drop = FALSE][1L, , drop = FALSE]
      template$m1_worker_id <- NULL
      for (fixture_index in seq_len(nrow(fixtures))) {
        for (tau in contract$t1_taus) {
          out <- template
          out$replicate_id <- fixtures$replicate_id[[fixture_index]]
          out$dgp_seed <- fixtures$dgp_seed[[fixture_index]]
          out$fixture_path <- fixtures$fixture_path[[fixture_index]]
          out$seed_role <- fixtures$seed_role[[fixture_index]]
          out$protected_rows_persisted <- fixtures$protected_rows_persisted[[fixture_index]]
          out$m1_quantile_spec_id <- profile
          out$tau <- tau
          rows[[length(rows) + 1L]] <- out
        }
      }
    }
  }
  plan <- app_bind_rows_fill(rows)
  plan <- plan[order(plan$m1_quantile_spec_id, plan$tau,
    plan$reservoir_seed_offset, plan$replicate_id), , drop = FALSE]
  plan$t1_worker_id <- seq_len(nrow(plan))
  app_joint_gaussian_mixture_m1_require(nrow(plan) == contract$t1_workers &&
    !anyNA(plan$fixture_path) && all(file.exists(plan$fixture_path)) &&
    all(as.integer(plan$protected_rows_persisted) == 0L), "T1 plan cardinality failed")
  files <- app_joint_aoa_freeze_plan(scenario_root, "t1", plan)
  fixture_path <- app_write_csv(fixtures, file.path(scenario_root, "t1_fixture_manifest.csv"))
  c(files, fixtures = fixture_path)
}

app_joint_gaussian_mixture_m1_validate_scores <- function(scores, contract, control_state,
    plan_hash) {
  required <- c("m1_worker_id", "status", "source_git_head", "control_git_head",
    "control_module_sha256", "worker_plan_sha256", "posterior_target_sha256",
    "effective_sampler_control_sha256", "forecast_operator", "tau",
    "protected_rows_loaded")
  app_check_required_columns(scores, required, "Gaussian-mixture M1 terminal scores")
  app_joint_gaussian_mixture_m1_require(nrow(scores) == contract$m1_workers &&
    !anyDuplicated(scores$m1_worker_id) &&
    all(scores$source_git_head == contract$scientific_head) &&
    all(scores$control_git_head == control_state$head) &&
    all(scores$control_module_sha256 == control_state$module_sha256) &&
    all(scores$worker_plan_sha256 == plan_hash) &&
    all(scores$r2_oracle_manifest_sha256 == contract$r2_oracle_manifest_sha256) &&
    all(as.integer(scores$protected_rows_loaded) == 0L) &&
    all(scores$forecast_operator ==
      "al_vb_posterior_predictive_mixture_exact_cdf_median") &&
    all(abs(scores$tau - contract$tau) <= 1e-12) &&
    all(nzchar(scores$posterior_target_sha256)) &&
    all(nzchar(scores$effective_sampler_control_sha256)),
    "M1 terminal identity failed")
  invisible(TRUE)
}

app_joint_gaussian_mixture_m1_plan <- function(scenario_root, required = TRUE) {
  path <- file.path(scenario_root, "rhsf_m1_worker_plan.csv")
  receipt <- file.path(scenario_root, "rhsf_m1_plan.sha256")
  present <- file.exists(c(path, receipt))
  if (!all(present)) {
    if (!required && !any(present)) return(NULL)
    stop("Gaussian-mixture private M1 plan or hash receipt is absent.", call. = FALSE)
  }
  expected <- trimws(readLines(receipt, warn = FALSE)[[1L]])
  observed <- app_sha256_file(path)
  app_joint_gaussian_mixture_m1_require(nzchar(expected) && identical(observed, expected),
    "Gaussian-mixture private M1 plan hash failed")
  plan <- app_read_csv(path)
  app_check_required_columns(plan, "m1_worker_id", "Gaussian-mixture private M1 plan")
  app_joint_gaussian_mixture_m1_require(nrow(plan) > 0L && !anyNA(plan$m1_worker_id) &&
    !anyDuplicated(plan$m1_worker_id), "Gaussian-mixture private M1 plan IDs are malformed")
  list(data = plan, path = path, receipt = receipt, sha256 = expected)
}

app_joint_gaussian_mixture_m1_health <- function(scenario_root) {
  frozen <- app_joint_gaussian_mixture_m1_plan(scenario_root, required = FALSE)
  if (is.null(frozen)) {
    return(data.frame(stage = "m1", expected = 0L, completed = 0L,
      failed = 0L, remaining = 0L, status = "not_prepared",
      stringsAsFactors = FALSE))
  }
  ids <- frozen$data$m1_worker_id
  directories <- vapply(ids, function(id) {
    app_joint_aoa_worker_dir(scenario_root, "m1", id)
  }, character(1L))
  completed <- file.exists(file.path(directories, "DONE")) &
    file.exists(file.path(directories, "artifact_manifest.csv"))
  failed <- file.exists(file.path(directories, "FAILED")) |
    file.exists(file.path(directories, "failure.csv"))
  data.frame(stage = "m1", expected = length(ids), completed = sum(completed),
    failed = sum(failed), remaining = sum(!completed & !failed),
    status = if (any(failed)) "failed" else if (all(completed)) "complete" else
      if (any(completed)) "running" else "ready", stringsAsFactors = FALSE)
}

app_joint_gaussian_mixture_m1_collect <- function(scenario_root) {
  health <- app_joint_gaussian_mixture_m1_health(scenario_root)
  app_joint_gaussian_mixture_m1_require(health$failed[[1L]] == 0L &&
    health$completed[[1L]] == health$expected[[1L]] &&
    health$expected[[1L]] > 0L, "Gaussian-mixture M1 is not complete and failure-free")
  frozen <- app_joint_gaussian_mixture_m1_plan(scenario_root)
  app_bind_rows_fill(lapply(frozen$data$m1_worker_id, function(worker_id) {
    directory <- app_joint_aoa_worker_dir(scenario_root, "m1", worker_id)
    manifest <- file.path(directory, "artifact_manifest.csv")
    verified <- app_joint_shared_verify_manifest(directory, manifest)
    app_joint_gaussian_mixture_m1_require(nrow(verified) > 0L && all(verified$verified),
      "Gaussian-mixture M1 worker artifact mismatch")
    summary <- app_read_csv(file.path(directory, "summary.csv"))
    app_joint_gaussian_mixture_m1_require(nrow(summary) == 1L &&
      as.integer(summary$m1_worker_id[[1L]]) == as.integer(worker_id),
      "Gaussian-mixture M1 worker summary identity failed")
    summary
  }))
}

app_joint_gaussian_mixture_m1_finalize <- function(root, source_root, control_root,
    scientific_root = getwd()) {
  contract <- app_joint_gaussian_mixture_m1_read_contract(control_root)
  scenario_root <- app_joint_gaussian_mixture_m1_scenario_root(root, contract)
  preflight <- app_joint_gaussian_mixture_m1_preflight(root, source_root, control_root,
    scientific_root)
  scores <- app_joint_gaussian_mixture_m1_collect(scenario_root)
  control_state <- app_joint_gaussian_mixture_m1_control_state(control_root)
  plan_hash <- readLines(file.path(scenario_root, "rhsf_m1_plan.sha256"),
    warn = FALSE)[[1L]]
  app_joint_gaussian_mixture_m1_validate_scores(scores, contract, control_state, plan_hash)
  app_joint_gaussian_mixture_m1_require(all(scores$status == "completed") &&
    all(app_as_bool_vec(scores$hard_functional_pass)),
    "M1 has contract-disqualified or nonfunctional workers")
  rules <- app_joint_gaussian_mixture_m1_apply_rules(scores, scenario_root, source_root, contract)
  eligible <- rules$aggregate[app_as_bool_vec(rules$aggregate$fit_capable) &
    app_as_bool_vec(rules$aggregate$selection_supported), , drop = FALSE]
  eligible <- eligible[order(eligible$rank), , drop = FALSE]
  app_joint_gaussian_mixture_m1_require(nrow(eligible) >= contract$m1_advance,
    "M1 produced too few supported fit-capable profiles")
  selected <- head(eligible, contract$m1_advance)
  initializers <- app_joint_gaussian_mixture_m1_selected_initializers(scenario_root, selected)
  next_files <- app_joint_gaussian_mixture_m1_freeze_t1(scenario_root, source_root, selected,
    contract)
  decision <- data.frame(status = "M1_COMPLETE_T1_FROZEN_NOT_LAUNCHED",
    workers = nrow(scores), failed_workers = 0L, contract_disqualified_workers = 0L,
    fit_capable_profiles = sum(app_as_bool_vec(rules$aggregate$fit_capable)),
    supported_profiles = nrow(eligible), selected_profiles = nrow(selected),
    selected_quantile_spec_id = selected$quantile_spec_id[[1L]],
    selected_h2_prior_spec_id = selected$h2_prior_spec_id[[1L]],
    selected_al_tau0 = selected$rhs_tau0[[1L]],
    selected_al_tau0_multiplier = selected$al_tau0_multiplier[[1L]],
    selected_score = selected$dgp_expected_median_quantile_score_mean[[1L]],
    selected_reference = selected$reference_quantile_spec_id[[1L]],
    selected_mean_delta = selected$matched_mean_delta[[1L]],
    fit_safeguard_reference = contract$fit_safeguard_reference,
    t1_workers = contract$t1_workers, t1_launched = FALSE,
    protected_rows_opened = FALSE, article_updated = FALSE,
    scientific_head = contract$scientific_head, control_head = control_state$head,
    stringsAsFactors = FALSE)
  files <- c(scores = app_write_csv(scores, file.path(scenario_root, "m1_scores.csv")),
    aggregate = app_write_csv(rules$aggregate, file.path(scenario_root,
      "m1_aggregate.csv")),
    seeds = app_write_csv(rules$seed_summary, file.path(scenario_root,
      "m1_seed_summary.csv")),
    contrasts = app_write_csv(rules$contrasts, file.path(scenario_root,
      "m1_reference_contrasts.csv")),
    selected = app_write_csv(selected, file.path(scenario_root, "m1_selected.csv")),
    initializers = app_write_csv(initializers, file.path(scenario_root,
      "m1_selected_initializer_registry.csv")),
    decision = app_write_csv(decision, file.path(scenario_root, "m1_decision.csv")),
    health = app_write_csv(app_joint_gaussian_mixture_m1_health(scenario_root),
      file.path(scenario_root, "m1_health.csv")),
    preflight = app_write_csv(preflight, file.path(scenario_root, "m1_preflight.csv")),
    next_files)
  manifest <- app_joint_shared_write_manifest(scenario_root, files,
    filename = "m1_final_manifest.csv")
  verified <- app_joint_shared_verify_manifest(scenario_root, manifest)
  app_joint_gaussian_mixture_m1_require(nrow(verified) == length(files) && all(verified$verified),
    "M1 final manifest failed")
  app_write_csv(verified, file.path(scenario_root, "m1_final_manifest_verification.csv"))
  decision
}
