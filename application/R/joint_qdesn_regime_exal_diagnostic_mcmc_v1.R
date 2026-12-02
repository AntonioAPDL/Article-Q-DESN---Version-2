# Same-target exAL basin diagnostics and exact-M0 sentinel for regime shift.

app_joint_regime_diag_contract_path <- function(control_root = app_path()) {
  file.path(control_root, "application", "config",
    "joint_qdesn_regime_exal_diagnostic_mcmc_v1.csv")
}

app_joint_regime_diag_require <- function(ok, message) {
  if (!isTRUE(ok)) stop(paste("JOINT_REGIME_EXAL_DIAGNOSTIC:", message), call. = FALSE)
}

app_joint_regime_diag_read_contract <- function(control_root = app_path()) {
  table <- app_read_csv(app_joint_regime_diag_contract_path(control_root))
  app_check_required_columns(table, c("section", "name", "value", "type", "description"),
    "regime exAL diagnostic contract")
  app_joint_regime_diag_require(!anyDuplicated(table$name),
    "contract names must be unique")
  value <- function(name) {
    row <- table[table$name == name, , drop = FALSE]
    app_joint_regime_diag_require(nrow(row) == 1L,
      sprintf("contract field '%s' is not unique", name))
    as.character(row$value[[1L]])
  }
  numvec <- function(name) as.numeric(strsplit(value(name), ";", fixed = TRUE)[[1L]])
  intvec <- function(name) as.integer(numvec(name))
  charvec <- function(name) strsplit(value(name), ";", fixed = TRUE)[[1L]]
  bool <- function(name) identical(tolower(value(name)), "true")
  out <- list(
    table = table,
    version = value("contract_version"), scenario_id = value("scenario_id"),
    source_branch = value("required_source_branch"),
    source_head = value("required_source_head"),
    control_parent = value("required_control_parent_head"),
    vb_manifest_sha256 = value("required_vb_final_manifest_sha256"),
    vb_packet_sha256 = value("required_vb_packet_sha256"),
    design_sha256 = value("required_design_sha256"),
    mcmc_plan_sha256 = value("required_mcmc_plan_sha256"),
    selected_spec_sha256 = value("required_selected_spec_sha256"),
    vb_fit_summary_sha256 = value("required_vb_fit_summary_sha256"),
    tau = numvec("quantile_grid"), fit_rows = as.integer(value("fit_rows")),
    protected_rows = as.integer(value("protected_rows")),
    tau0 = as.numeric(value("rhs_tau0")), zeta2 = as.numeric(value("rhs_zeta2")),
    a_sigma = as.numeric(value("a_sigma")), b_sigma = as.numeric(value("b_sigma")),
    exal_vb_method = value("exal_vb_method"),
    exal_mcmc_method = value("exal_mcmc_method"),
    sigma_support = value("sigma_support"),
    d1_tau = numvec("diagnostic_tau"),
    d1_gamma_policies = charvec("gamma_init_policies"),
    d1_freeze = intvec("beta_freeze_warmup_iters"),
    d1_max_iter = as.integer(value("vb_max_iter")),
    d1_min_iter = as.integer(value("vb_min_iter")),
    d1_min_beta_updates = as.integer(value("min_beta_updates")),
    d1_tolerance = as.numeric(value("vb_tolerance")),
    d1_rhs_inner = as.integer(value("rhs_vb_inner")),
    quadrature_nodes = intvec("quadrature_nodes"),
    quadrature_tolerance = as.numeric(value("quadrature_tolerance")),
    material_path_nrmse = as.numeric(value("material_path_nrmse")),
    material_check_relative_spread = as.numeric(value("material_check_relative_spread")),
    exal_n_iter = as.integer(value("exal_n_iter")),
    exal_burn = as.integer(value("exal_burn")),
    al_n_iter = as.integer(value("al_n_iter")),
    al_burn = as.integer(value("al_burn")), thin = as.integer(value("thin")),
    functional_rhat_hard = as.numeric(value("functional_rhat_hard_ceiling")),
    functional_tail_ess_hard = as.numeric(value("functional_tail_ess_hard_floor")),
    scalar_rhat_review = as.numeric(value("scalar_rhat_review_ceiling")),
    scalar_bulk_ess_review = as.numeric(value("scalar_bulk_ess_review_floor")),
    chain_path_nrmse_review = as.numeric(value("chain_path_nrmse_review")),
    protected_scoring_forbidden = bool("protected_scoring_forbidden"),
    automatic_full_mcmc_forbidden = bool("automatic_full_mcmc_forbidden"),
    automatic_target_change_forbidden = bool("automatic_target_change_forbidden"),
    required_hostname = value("required_hostname"),
    maximum_workers = as.integer(value("maximum_physical_workers")),
    minimum_reserved = as.integer(value("minimum_reserved_physical_cores")),
    minimum_data_free_gib = as.numeric(value("minimum_data_free_gib")),
    minimum_memory_gib = as.numeric(value("minimum_available_memory_gib")),
    pinned_r_version = value("pinned_r_version")
  )
  hashes <- unlist(out[c("source_head", "control_parent", "vb_manifest_sha256",
    "vb_packet_sha256", "design_sha256", "mcmc_plan_sha256",
    "selected_spec_sha256", "vb_fit_summary_sha256")])
  valid <- identical(out$version, "joint_qdesn_regime_exal_diagnostic_mcmc_v1") &&
    identical(out$scenario_id, "regime_shift") &&
    identical(out$tau, c(.05, .10, .25, .50, .75, .90, .95)) &&
    identical(out$d1_tau, c(.05, .50, .95)) &&
    identical(out$d1_gamma_policies, c("zero", "half_default", "default")) &&
    identical(out$d1_freeze, c(0L, 50L)) && out$fit_rows == 1300L &&
    out$protected_rows == 990L && out$tau0 == 2e5 && out$zeta2 == 64 &&
    out$a_sigma == 2 && out$b_sigma == 1 && out$d1_min_beta_updates >= 100L &&
    out$d1_min_iter >= max(out$d1_freeze) + out$d1_min_beta_updates &&
    identical(out$exal_vb_method, "VB1_structured_v") &&
    identical(out$exal_mcmc_method, "M0_v_collapsed_support_logit") &&
    identical(out$sigma_support, "(0,Inf)") && out$protected_scoring_forbidden &&
    out$automatic_full_mcmc_forbidden && out$automatic_target_change_forbidden &&
    out$maximum_workers == 8L && all(grepl("^[0-9a-f]{40}$|^[0-9a-f]{64}$", hashes))
  app_joint_regime_diag_require(valid, "contract is malformed")
  out
}

app_joint_regime_diag_source_paths <- function(source_scenario_root) {
  final <- file.path(source_scenario_root, "final")
  c(
    vb_manifest = file.path(final, "vb_final_manifest.csv"),
    vb_packet = file.path(source_scenario_root, "final_vb_workers", "worker_00001",
      "vb_packet.rds"),
    design = file.path(final, "design.rds"),
    mcmc_plan = file.path(final, "mcmc_plan.csv"),
    selected_spec = file.path(final, "selected_spec.csv"),
    vb_fit_summary = file.path(final, "vb_fit_summary.csv"),
    vb_decision = file.path(final, "vb_decision.csv")
  )
}

app_joint_regime_diag_git_state <- function(path) {
  root <- system2("git", c("-C", path, "rev-parse", "--show-toplevel"),
    stdout = TRUE, stderr = TRUE)
  app_joint_regime_diag_require(length(root) == 1L && is.null(attr(root, "status")),
    "could not resolve Git worktree")
  root <- normalizePath(root[[1L]], mustWork = TRUE)
  get <- function(...) {
    out <- system2("git", c("-C", root, ...), stdout = TRUE, stderr = TRUE)
    app_joint_regime_diag_require(length(out) >= 1L && is.null(attr(out, "status")),
      "could not read Git state")
    trimws(out[[1L]])
  }
  list(root = root, head = get("rev-parse", "HEAD"),
    branch = get("branch", "--show-current"),
    dirty = length(system2("git", c("-C", root, "status", "--porcelain"),
      stdout = TRUE, stderr = TRUE)) > 0L)
}

app_joint_regime_diag_verify_source <- function(source_scenario_root,
    control_root = app_path(), require_clean_source = TRUE) {
  source_scenario_root <- normalizePath(source_scenario_root, mustWork = TRUE)
  contract <- app_joint_regime_diag_read_contract(control_root)
  paths <- app_joint_regime_diag_source_paths(source_scenario_root)
  app_joint_regime_diag_require(all(file.exists(paths)), "frozen source files are missing")
  expected <- unname(unlist(contract[c("vb_manifest_sha256", "vb_packet_sha256",
    "design_sha256", "mcmc_plan_sha256", "selected_spec_sha256",
    "vb_fit_summary_sha256")]))
  observed <- unname(vapply(paths[names(paths) != "vb_decision"],
    app_sha256_file, character(1L)))
  app_joint_regime_diag_require(identical(observed, expected),
    "frozen source hashes changed")
  verified <- app_joint_shared_verify_manifest(dirname(paths[["vb_manifest"]]),
    paths[["vb_manifest"]])
  app_joint_regime_diag_require(nrow(verified) == 9L && all(verified$verified),
    "frozen final-VB manifest no longer verifies")
  decision <- app_read_csv(paths[["vb_decision"]])
  app_joint_regime_diag_require(nrow(decision) == 1L &&
    identical(decision$status[[1L]], "FINAL_VB_COMPLETE_MCMC_FROZEN_NOT_LAUNCHED") &&
    !app_as_bool_vec(decision$mcmc_launched)[[1L]] &&
    !app_as_bool_vec(decision$protected_scores_computed)[[1L]],
    "frozen final-VB decision does not authorize diagnostics")
  design <- readRDS(paths[["design"]])
  app_joint_regime_diag_require(length(design$train_local) == contract$fit_rows &&
    length(design$score_local) == contract$protected_rows &&
    !length(intersect(design$train_local, design$score_local)) &&
    identical(as.numeric(design$tau), contract$tau),
    "fit/protected boundary changed")
  source_git <- app_joint_regime_diag_git_state(source_scenario_root)
  app_joint_regime_diag_require(identical(source_git$head, contract$source_head) &&
    identical(source_git$branch, contract$source_branch) &&
    (!require_clean_source || !source_git$dirty), "frozen source worktree identity changed")
  list(paths = paths, design = design, source_git = source_git, verification = verified)
}

app_joint_regime_diag_root <- function(runtime_root) {
  normalizePath(runtime_root, mustWork = TRUE)
}

app_joint_regime_diag_worker_dir <- function(runtime_root, stage, worker_id) {
  file.path(app_joint_regime_diag_root(runtime_root), paste0(stage, "_workers"),
    sprintf("worker_%04d", as.integer(worker_id)))
}

app_joint_regime_diag_plan_hash <- function(path) {
  app_joint_regime_diag_require(file.exists(path), "plan is absent")
  app_sha256_file(path)
}

app_joint_regime_diag_freeze_plan <- function(runtime_root, name, plan) {
  path <- file.path(runtime_root, paste0(name, ".csv"))
  hash_path <- paste0(path, ".sha256")
  app_joint_regime_diag_require(!file.exists(path) && !file.exists(hash_path),
    sprintf("%s already exists", name))
  app_write_csv(plan, path)
  writeLines(app_sha256_file(path), hash_path)
  c(plan = path, hash = hash_path)
}

app_joint_regime_diag_verify_plan <- function(runtime_root, name) {
  path <- file.path(runtime_root, paste0(name, ".csv"))
  hash_path <- paste0(path, ".sha256")
  app_joint_regime_diag_require(file.exists(path) && file.exists(hash_path) &&
    identical(trimws(readLines(hash_path, warn = FALSE)[[1L]]), app_sha256_file(path)),
    sprintf("%s hash receipt failed", name))
  invisible(path)
}

app_joint_regime_diag_fit_only_design <- function(design) {
  tr <- design$train_local
  list(
    scenario_id = design$scenario_id, candidate_id = design$candidate_id,
    tau = design$tau, y = as.numeric(design$y[tr]),
    Z = as.matrix(design$Z[tr, , drop = FALSE]),
    true_q = as.matrix(design$true_q[tr, , drop = FALSE]),
    train_local = seq_along(tr), score_local = integer(),
    posterior_data_design_fingerprint = design$posterior_data_design_fingerprint,
    source_design_fingerprint = design$design_fingerprint,
    protected_rows_written = 0L
  )
}

app_joint_regime_diag_prepare <- function(source_scenario_root, runtime_root,
    control_root = app_path()) {
  contract <- app_joint_regime_diag_read_contract(control_root)
  source <- app_joint_regime_diag_verify_source(source_scenario_root, control_root)
  if (dir.exists(runtime_root) && length(list.files(runtime_root, all.files = TRUE,
      no.. = TRUE))) stop("Diagnostic runtime root must be new and empty.", call. = FALSE)
  app_ensure_dir(runtime_root)
  runtime_root <- normalizePath(runtime_root, mustWork = TRUE)
  fit_design <- app_joint_regime_diag_fit_only_design(source$design)
  app_joint_regime_diag_require(length(fit_design$y) == contract$fit_rows &&
    !length(fit_design$score_local) && fit_design$protected_rows_written == 0L,
    "fit-only design leaked protected rows")
  design_path <- file.path(runtime_root, "fit_only_design.rds")
  packet_path <- file.path(runtime_root, "frozen_vb_packet.rds")
  mcmc_plan_path <- file.path(runtime_root, "frozen_mcmc_plan.csv")
  saveRDS(fit_design, design_path, version = 3L, compress = "xz")
  app_joint_regime_diag_require(file.copy(source$paths[["vb_packet"]], packet_path,
    overwrite = FALSE), "could not localize frozen VB packet")
  app_joint_regime_diag_require(file.copy(source$paths[["mcmc_plan"]], mcmc_plan_path,
    overwrite = FALSE), "could not localize frozen MCMC plan")
  grid <- expand.grid(tau = contract$d1_tau,
    gamma_init_policy = contract$d1_gamma_policies,
    freeze_beta_warmup_iters = contract$d1_freeze,
    KEEP.OUT.ATTRS = FALSE, stringsAsFactors = FALSE)
  grid <- grid[order(grid$tau, grid$gamma_init_policy,
    grid$freeze_beta_warmup_iters), , drop = FALSE]
  grid$worker_id <- seq_len(nrow(grid))
  grid$fit_structure <- "independent"
  grid$likelihood_family <- "exAL"
  grid$target_id <- sprintf("regime_shift__independent_exAL__tau_%0.2f", grid$tau)
  grid$worker_seed <- as.integer(2026122000L + grid$worker_id * 1009L)
  grid$max_iter <- contract$d1_max_iter
  grid$min_iter <- contract$d1_min_iter
  grid$min_beta_updates <- contract$d1_min_beta_updates
  plan <- app_joint_regime_diag_freeze_plan(runtime_root, "d1_independent_plan", grid)
  app_ensure_dir(file.path(runtime_root, "d1_independent_workers"))
  binding <- data.frame(
    source_scenario_root = normalizePath(source_scenario_root),
    source_branch = source$source_git$branch, source_head = source$source_git$head,
    source_vb_packet_sha256 = app_sha256_file(source$paths[["vb_packet"]]),
    localized_vb_packet_sha256 = app_sha256_file(packet_path),
    source_design_sha256 = app_sha256_file(source$paths[["design"]]),
    fit_only_design_sha256 = app_sha256_file(design_path),
    fit_rows = length(fit_design$y), protected_rows_written = 0L,
    protected_scores_computed = FALSE, stringsAsFactors = FALSE)
  binding_path <- app_write_csv(binding, file.path(runtime_root, "source_binding.csv"))
  readiness <- data.frame(status = "D1_INDEPENDENT_READY_NOT_LAUNCHED",
    d1_workers = nrow(grid), d2_workers = 8L, protected_rows_written = 0L,
    protected_scores_computed = FALSE, production_mcmc_launched = FALSE,
    stringsAsFactors = FALSE)
  readiness_path <- app_write_csv(readiness, file.path(runtime_root, "readiness.csv"))
  config_path <- app_joint_regime_diag_contract_path(control_root)
  localized_contract_path <- file.path(runtime_root, "contract.csv")
  app_joint_regime_diag_require(file.copy(config_path, localized_contract_path,
    overwrite = FALSE), "could not localize the diagnostic contract")
  app_joint_regime_diag_require(
    identical(app_sha256_file(config_path), app_sha256_file(localized_contract_path)),
    "localized diagnostic contract hash changed")
  manifest <- app_joint_shared_write_manifest(runtime_root, c(
    contract = localized_contract_path, source_binding = binding_path, design = design_path,
    packet = packet_path, frozen_mcmc_plan = mcmc_plan_path,
    d1_plan = plan[["plan"]], d1_plan_hash = plan[["hash"]],
    readiness = readiness_path), filename = "preparation_manifest.csv")
  verified <- app_joint_shared_verify_manifest(runtime_root, manifest)
  app_joint_regime_diag_require(nrow(verified) == 8L && all(verified$verified),
    "preparation manifest failed")
  readiness
}

app_joint_regime_diag_gamma_init <- function(tau, policy) {
  app_joint_qdesn_gamma_init_for_policy(tau, list(gamma_init_policy = policy))
}

app_joint_regime_diag_target <- function(design, packet, fit_structure, tau,
    contract) {
  normal <- packet$normal
  k <- match(tau, contract$tau)
  alpha_mean <- if (length(tau) == 1L) normal$initializer$alpha_mean[[k]] else
    normal$initializer$alpha_mean
  alpha_sd <- rep(normal$initializer$alpha_prior_sd, length(tau))
  app_joint_posterior_contract(
    likelihood_family = "exAL", fit_structure = fit_structure, tau = tau,
    design_fingerprint = design$posterior_data_design_fingerprint,
    tau0 = contract$tau0, zeta2 = contract$zeta2, slab_fixed = TRUE,
    a_sigma = contract$a_sigma, b_sigma = contract$b_sigma,
    alpha_prior_mean = alpha_mean, alpha_prior_sd = alpha_sd,
    alpha_min_spacing = 0, sigma_bounds = c(0, Inf), kappa = 1,
    coefficient_hierarchy = if (fit_structure == "joint")
      "first_quantile_anchor_adjacent_differences" else
      "independent_quantile_specific_rhs",
    ordered_intercepts = fit_structure == "joint",
    gamma_prior_type = "quantile_fixed_bounded_shape_support",
    score_definition = "training_fit_diagnostic_only",
    projection_rule = "weighted_isotonic_equal_weights",
    draw_coupling = "not_applicable_d1",
    contract_version = "joint_regime_exal_diagnostic_target_v1")
}

app_joint_regime_diag_optimization_contract <- function(row, contract) {
  fields <- data.frame(field = c("contract_version", "gamma_init_policy",
    "freeze_beta_warmup_iters", "max_iter", "min_iter", "min_beta_updates",
    "tolerance", "rhs_vb_inner", "quadrature_nodes", "quadrature_tolerance"),
    value = c("joint_regime_exal_d1_optimization_v1", row$gamma_init_policy,
      row$freeze_beta_warmup_iters, row$max_iter, row$min_iter,
      row$min_beta_updates, app_joint_posterior_format_numeric(contract$d1_tolerance),
      contract$d1_rhs_inner, paste(contract$quadrature_nodes, collapse = ";"),
      app_joint_posterior_format_numeric(contract$quadrature_tolerance)),
    stringsAsFactors = FALSE)
  canonical <- paste(paste(fields$field, fields$value, sep = "="), collapse = "\n")
  list(fields = fields, hash = app_joint_qvp_sha256_text(canonical))
}

app_joint_regime_diag_seal_worker <- function(tmp, out, files) {
  app_joint_shared_write_manifest(tmp, files)
  verified <- app_joint_shared_verify_manifest(tmp,
    file.path(tmp, "artifact_manifest.csv"))
  app_joint_regime_diag_require(nrow(verified) == length(files) && all(verified$verified),
    "worker manifest failed")
  writeLines("completed", file.path(tmp, "DONE"))
  if (dir.exists(out)) unlink(out, recursive = TRUE, force = TRUE)
  app_ensure_dir(dirname(out))
  app_joint_regime_diag_require(file.rename(tmp, out),
    "could not publish worker atomically")
  invisible(out)
}

app_joint_regime_diag_plan_row <- function(runtime_root, stage, worker_id) {
  name <- if (stage == "independent") "d1_independent_plan" else "d1_joint_plan"
  app_joint_regime_diag_verify_plan(runtime_root, name)
  plan <- app_read_csv(file.path(runtime_root, paste0(name, ".csv")))
  row <- plan[plan$worker_id == as.integer(worker_id), , drop = FALSE]
  app_joint_regime_diag_require(nrow(row) == 1L, "D1 worker ID is not unique")
  row
}

app_joint_regime_diag_run_d1 <- function(runtime_root, stage = c("independent", "joint"),
    worker_id, control_root = app_path()) {
  stage <- match.arg(stage)
  runtime_root <- app_joint_regime_diag_root(runtime_root)
  contract <- app_joint_regime_diag_read_contract(control_root)
  row <- app_joint_regime_diag_plan_row(runtime_root, stage, worker_id)
  out <- app_joint_regime_diag_worker_dir(runtime_root, paste0("d1_", stage), worker_id)
  if (file.exists(file.path(out, "DONE"))) return(invisible(out))
  tmp <- paste0(out, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE)
  app_ensure_dir(tmp)
  started <- Sys.time()
  design <- readRDS(file.path(runtime_root, "fit_only_design.rds"))
  packet <- readRDS(file.path(runtime_root, "frozen_vb_packet.rds"))
  app_joint_regime_diag_require(length(design$y) == contract$fit_rows &&
    !length(design$score_local) && design$protected_rows_written == 0L,
    "D1 worker received protected rows")
  set.seed(as.integer(row$worker_seed[[1L]]))
  tau <- if (stage == "independent") as.numeric(row$tau[[1L]]) else contract$tau
  if (stage == "independent") {
    key <- sprintf("%.2f", tau)
    init <- packet$independent_qdesn_rhs[[key]]
    k <- match(tau, contract$tau)
    alpha_prior_mean <- packet$normal$initializer$alpha_mean[[k]]
    alpha_prior_sd <- packet$normal$initializer$alpha_prior_sd
    y <- design$y
    Z <- design$Z
    truth <- design$true_q[, k, drop = FALSE]
  } else {
    init <- packet$joint_qdesn_rhs
    alpha_prior_mean <- packet$normal$initializer$alpha_mean
    alpha_prior_sd <- rep(packet$normal$initializer$alpha_prior_sd, length(tau))
    y <- design$y
    Z <- design$Z
    truth <- design$true_q
  }
  init <- app_joint_shared_quantile_reset_init(init)
  gamma_init <- app_joint_regime_diag_gamma_init(tau,
    as.character(row$gamma_init_policy[[1L]]))
  captured <- tryCatch(app_joint_sw_capture_warnings(function() {
    app_joint_exqdesn_fit_vb_dispatch(
      method_id = contract$exal_vb_method, y = y, Z = Z, tau = tau,
      max_iter = as.integer(row$max_iter[[1L]]), min_iter = as.integer(row$min_iter[[1L]]),
      tol = contract$d1_tolerance, kappa = 1, tau0 = contract$tau0,
      zeta2 = contract$zeta2, anchor_tau0 = contract$tau0,
      innovation_tau0 = contract$tau0, anchor_init_tau = contract$tau0,
      innovation_init_tau = contract$tau0, anchor_zeta2 = contract$zeta2,
      innovation_zeta2 = contract$zeta2, slab_fixed = TRUE,
      a_sigma = contract$a_sigma, b_sigma = contract$b_sigma,
      alpha_prior_mean = alpha_prior_mean, alpha_prior_sd = alpha_prior_sd,
      alpha_min_spacing = 0, gamma_init = gamma_init,
      max_dense_dim = max(1000L, length(tau) * ncol(Z)),
      rhs_vb_inner = contract$d1_rhs_inner, rhs_freeze_iters = 0L,
      quadrature_nodes = contract$quadrature_nodes,
      quadrature_tolerance = contract$quadrature_tolerance,
      diagnostic_stride = 20L, init = init,
      freeze_beta_warmup_iters = as.integer(row$freeze_beta_warmup_iters[[1L]]),
      min_beta_updates = as.integer(row$min_beta_updates[[1L]]))
  }), error = identity)
  if (inherits(captured, "error")) {
    app_ensure_dir(out)
    app_write_csv(cbind(row, data.frame(error_message = conditionMessage(captured),
      stringsAsFactors = FALSE)), file.path(out, "failure.csv"))
    writeLines("failed", file.path(out, "FAILED"))
    unlink(tmp, recursive = TRUE, force = TRUE)
    stop(conditionMessage(captured), call. = FALSE)
  }
  fit <- captured$value
  qhat <- as.matrix(fit$qhat_mean)
  app_joint_regime_diag_require(identical(dim(qhat), dim(truth)) &&
    all(is.finite(qhat)) && all(is.finite(fit$gamma_mean)) &&
    all(is.finite(fit$sigma_mean)) && all(fit$sigma_mean > 0) &&
    as.integer(fit$beta_update_count) >= contract$d1_min_beta_updates,
    "D1 fit output is incomplete or nonfinite")
  check <- mean(vapply(seq_along(tau), function(k) mean(
    app_check_loss(y, qhat[, k], tau[[k]])), numeric(1L)))
  fit_mae <- mean(abs(qhat - truth))
  fit_rmse <- sqrt(mean((qhat - truth)^2))
  target <- app_joint_regime_diag_target(design, packet, stage, tau, contract)
  optimization <- app_joint_regime_diag_optimization_contract(row, contract)
  compact <- app_joint_shared_quantile_compact_fit(fit)
  qhat_path <- file.path(tmp, "qhat.rds")
  fit_path <- file.path(tmp, "fit_compact.rds")
  saveRDS(qhat, qhat_path, version = 3L, compress = "xz")
  saveRDS(compact, fit_path, version = 3L, compress = "xz")
  summary <- cbind(row, data.frame(
    converged = isTRUE(fit$converged), iterations = nrow(fit$trace),
    beta_update_count = as.integer(fit$beta_update_count),
    fit_check_loss_mean = check, fit_truth_mae = fit_mae, fit_truth_rmse = fit_rmse,
    gamma_mean = paste(app_joint_posterior_format_numeric(fit$gamma_mean), collapse = ";"),
    sigma_mean = paste(app_joint_posterior_format_numeric(fit$sigma_mean), collapse = ";"),
    target_sha256 = target$hash, optimization_control_sha256 = optimization$hash,
    warning_count = length(captured$warnings), protected_rows_loaded = 0L,
    protected_scores_computed = FALSE,
    runtime_seconds = as.numeric(difftime(Sys.time(), started, units = "secs")),
    stringsAsFactors = FALSE))
  warnings <- data.frame(warning_index = seq_along(captured$warnings),
    warning_message = as.character(captured$warnings), stringsAsFactors = FALSE)
  trace <- fit$trace %||% data.frame()
  trace$gamma_init_policy <- row$gamma_init_policy[[1L]]
  trace$freeze_beta_warmup_iters <- row$freeze_beta_warmup_iters[[1L]]
  gamma_trace <- as.data.frame(fit$gamma_trace %||% matrix(numeric(), 0L, length(tau)))
  sigma_trace <- as.data.frame(fit$sigma_trace %||% matrix(numeric(), 0L, length(tau)))
  files <- c(summary = app_write_csv(summary, file.path(tmp, "summary.csv")),
    qhat = qhat_path, fit = fit_path,
    trace = app_write_csv(trace, file.path(tmp, "optimization_trace.csv")),
    gamma_trace = app_write_csv(gamma_trace, file.path(tmp, "gamma_trace.csv")),
    sigma_trace = app_write_csv(sigma_trace, file.path(tmp, "sigma_trace.csv")),
    target = app_write_csv(target$fields, file.path(tmp, "posterior_target_contract.csv")),
    optimization = app_write_csv(optimization$fields,
      file.path(tmp, "optimization_control_contract.csv")),
    warnings = app_write_csv(warnings, file.path(tmp, "warnings.csv")))
  app_joint_regime_diag_seal_worker(tmp, out, files)
}

app_joint_regime_diag_health <- function(runtime_root, stage) {
  runtime_root <- app_joint_regime_diag_root(runtime_root)
  plan_name <- switch(stage,
    d1_independent = "d1_independent_plan",
    d1_joint = "d1_joint_plan",
    d2 = "d2_sentinel_plan",
    stop("Unknown regime diagnostic stage.", call. = FALSE))
  plan_path <- file.path(runtime_root, paste0(plan_name, ".csv"))
  if (!file.exists(plan_path)) return(data.frame(stage = stage, expected = 0L,
    completed = 0L, failed = 0L, remaining = 0L, status = "not_prepared"))
  app_joint_regime_diag_verify_plan(runtime_root, plan_name)
  plan <- app_read_csv(plan_path)
  id <- if (stage == "d2") plan$diagnostic_worker_id else plan$worker_id
  dirs <- vapply(id, function(x) app_joint_regime_diag_worker_dir(runtime_root, stage, x),
    character(1L))
  done <- file.exists(file.path(dirs, "DONE")) &
    file.exists(file.path(dirs, "artifact_manifest.csv"))
  failed <- file.exists(file.path(dirs, "FAILED")) |
    file.exists(file.path(dirs, "failure.csv"))
  data.frame(stage = stage, expected = nrow(plan), completed = sum(done),
    failed = sum(failed), remaining = sum(!done & !failed),
    status = if (any(failed)) "failed" else if (all(done)) "complete" else "running",
    stringsAsFactors = FALSE)
}

app_joint_regime_diag_pairwise_nrmse <- function(paths, scale) {
  if (length(paths) < 2L) return(0)
  pairs <- utils::combn(seq_along(paths), 2L)
  max(vapply(seq_len(ncol(pairs)), function(j) {
    a <- as.numeric(paths[[pairs[1L, j]]])
    b <- as.numeric(paths[[pairs[2L, j]]])
    sqrt(mean((a - b)^2)) / max(as.numeric(scale), 1e-12)
  }, numeric(1L)))
}

app_joint_regime_diag_first_serialized_numeric <- function(x) {
  vapply(strsplit(as.character(x), ";", fixed = TRUE), function(parts) {
    as.numeric(parts[[1L]])
  }, numeric(1L))
}

app_joint_regime_diag_collect_d1 <- function(runtime_root, stage) {
  health <- app_joint_regime_diag_health(runtime_root, paste0("d1_", stage))
  app_joint_regime_diag_require(health$completed == health$expected && health$failed == 0L,
    sprintf("D1 %s workers are incomplete", stage))
  plan <- app_read_csv(file.path(runtime_root, paste0("d1_", stage, "_plan.csv")))
  rows <- lapply(plan$worker_id, function(id) {
    worker <- app_joint_regime_diag_worker_dir(runtime_root, paste0("d1_", stage), id)
    verified <- app_joint_shared_verify_manifest(worker,
      file.path(worker, "artifact_manifest.csv"))
    app_joint_regime_diag_require(nrow(verified) == 9L && all(verified$verified),
      sprintf("D1 %s worker %d is not verified", stage, id))
    list(summary = app_read_csv(file.path(worker, "summary.csv")),
      qhat = readRDS(file.path(worker, "qhat.rds")))
  })
  list(summary = app_bind_rows_fill(lapply(rows, `[[`, "summary")),
    qhat = lapply(rows, `[[`, "qhat"), health = health)
}

app_joint_regime_diag_prepare_joint_d1 <- function(runtime_root, contract) {
  grid <- expand.grid(gamma_init_policy = contract$d1_gamma_policies,
    freeze_beta_warmup_iters = contract$d1_freeze,
    KEEP.OUT.ATTRS = FALSE, stringsAsFactors = FALSE)
  grid <- grid[order(grid$gamma_init_policy, grid$freeze_beta_warmup_iters), , drop = FALSE]
  grid$worker_id <- seq_len(nrow(grid))
  grid$tau <- paste(contract$tau, collapse = ";")
  grid$fit_structure <- "joint"
  grid$likelihood_family <- "exAL"
  grid$target_id <- "regime_shift__joint_exAL__seven_level"
  grid$worker_seed <- as.integer(2026123000L + grid$worker_id * 1013L)
  grid$max_iter <- contract$d1_max_iter
  grid$min_iter <- contract$d1_min_iter
  grid$min_beta_updates <- contract$d1_min_beta_updates
  plan <- app_joint_regime_diag_freeze_plan(runtime_root, "d1_joint_plan", grid)
  app_ensure_dir(file.path(runtime_root, "d1_joint_workers"))
  plan
}

app_joint_regime_diag_finalize_d1_independent <- function(runtime_root,
    control_root = app_path()) {
  runtime_root <- app_joint_regime_diag_root(runtime_root)
  contract <- app_joint_regime_diag_read_contract(control_root)
  collected <- app_joint_regime_diag_collect_d1(runtime_root, "independent")
  design <- readRDS(file.path(runtime_root, "fit_only_design.rds"))
  summaries <- lapply(contract$d1_tau, function(tau) {
    idx <- which(abs(collected$summary$tau - tau) < 1e-12)
    checks <- collected$summary$fit_check_loss_mean[idx]
    data.frame(tau = tau, runs = length(idx),
      maximum_path_nrmse = app_joint_regime_diag_pairwise_nrmse(
        collected$qhat[idx], stats::sd(design$y)),
      relative_check_loss_spread = (max(checks) - min(checks)) /
        max(abs(mean(checks)), 1e-12),
      gamma_range = diff(range(app_joint_regime_diag_first_serialized_numeric(
        collected$summary$gamma_mean[idx]))),
      stringsAsFactors = FALSE)
  })
  basin <- app_bind_rows_fill(summaries)
  basin$material_path_difference <- basin$maximum_path_nrmse > contract$material_path_nrmse
  basin$material_score_difference <- basin$relative_check_loss_spread >
    contract$material_check_relative_spread
  material <- any(basin$material_path_difference | basin$material_score_difference)
  summary_path <- app_write_csv(collected$summary,
    file.path(runtime_root, "d1_independent_worker_summary.csv"))
  basin_path <- app_write_csv(basin,
    file.path(runtime_root, "d1_independent_basin_summary.csv"))
  if (material) app_joint_regime_diag_prepare_joint_d1(runtime_root, contract)
  decision <- data.frame(status = if (material)
      "D1_INDEPENDENT_MATERIAL_BASIN_JOINT_FOLLOWUP_REQUIRED" else
      "D1_INDEPENDENT_STABLE_D2_AUTHORIZED",
    material_basin_difference = material, independent_workers = nrow(collected$summary),
    joint_followup_workers = if (material) 6L else 0L,
    protected_scores_computed = FALSE, d2_authorized = !material,
    stringsAsFactors = FALSE)
  decision_path <- app_write_csv(decision,
    file.path(runtime_root, "d1_independent_decision.csv"))
  files <- c(summary = summary_path, basin = basin_path, decision = decision_path)
  if (material) files <- c(files,
    joint_plan = file.path(runtime_root, "d1_joint_plan.csv"),
    joint_plan_hash = file.path(runtime_root, "d1_joint_plan.csv.sha256"))
  manifest <- app_joint_shared_write_manifest(runtime_root, files,
    filename = "d1_independent_final_manifest.csv")
  verified <- app_joint_shared_verify_manifest(runtime_root, manifest)
  app_joint_regime_diag_require(nrow(verified) == length(files) && all(verified$verified),
    "D1 independent final manifest failed")
  decision
}

app_joint_regime_diag_finalize_d1_joint <- function(runtime_root,
    control_root = app_path()) {
  runtime_root <- app_joint_regime_diag_root(runtime_root)
  contract <- app_joint_regime_diag_read_contract(control_root)
  collected <- app_joint_regime_diag_collect_d1(runtime_root, "joint")
  design <- readRDS(file.path(runtime_root, "fit_only_design.rds"))
  checks <- collected$summary$fit_check_loss_mean
  basin <- data.frame(runs = nrow(collected$summary),
    maximum_path_nrmse = app_joint_regime_diag_pairwise_nrmse(collected$qhat,
      stats::sd(design$y)),
    relative_check_loss_spread = (max(checks) - min(checks)) /
      max(abs(mean(checks)), 1e-12), stringsAsFactors = FALSE)
  basin$material_path_difference <- basin$maximum_path_nrmse > contract$material_path_nrmse
  basin$material_score_difference <- basin$relative_check_loss_spread >
    contract$material_check_relative_spread
  material <- basin$material_path_difference | basin$material_score_difference
  summary_path <- app_write_csv(collected$summary,
    file.path(runtime_root, "d1_joint_worker_summary.csv"))
  basin_path <- app_write_csv(basin, file.path(runtime_root, "d1_joint_basin_summary.csv"))
  decision <- data.frame(status = if (material)
      "D1_JOINT_MATERIAL_BASIN_REVIEW_D2_BLOCKED" else
      "D1_JOINT_STABLE_D2_AUTHORIZED",
    material_basin_difference = material, joint_workers = nrow(collected$summary),
    protected_scores_computed = FALSE, d2_authorized = !material,
    stringsAsFactors = FALSE)
  decision_path <- app_write_csv(decision, file.path(runtime_root, "d1_joint_decision.csv"))
  manifest <- app_joint_shared_write_manifest(runtime_root, c(summary = summary_path,
    basin = basin_path, decision = decision_path),
    filename = "d1_joint_final_manifest.csv")
  verified <- app_joint_shared_verify_manifest(runtime_root, manifest)
  app_joint_regime_diag_require(nrow(verified) == 3L && all(verified$verified),
    "D1 joint final manifest failed")
  decision
}

app_joint_regime_diag_d1_authorized <- function(runtime_root) {
  independent <- file.path(runtime_root, "d1_independent_decision.csv")
  app_joint_regime_diag_require(file.exists(independent), "D1 independent decision is absent")
  independent_manifest <- file.path(runtime_root, "d1_independent_final_manifest.csv")
  independent_verified <- app_joint_shared_verify_manifest(runtime_root,
    independent_manifest)
  app_joint_regime_diag_require(nrow(independent_verified) %in% c(3L, 5L) &&
    all(independent_verified$verified), "D1 independent decision manifest failed")
  decision <- app_read_csv(independent)
  if (isTRUE(app_as_bool_vec(decision$d2_authorized)[[1L]])) return(TRUE)
  joint <- file.path(runtime_root, "d1_joint_decision.csv")
  app_joint_regime_diag_require(file.exists(joint), "D1 joint follow-up is required")
  joint_verified <- app_joint_shared_verify_manifest(runtime_root,
    file.path(runtime_root, "d1_joint_final_manifest.csv"))
  app_joint_regime_diag_require(nrow(joint_verified) == 3L &&
    all(joint_verified$verified), "D1 joint decision manifest failed")
  isTRUE(app_as_bool_vec(app_read_csv(joint)$d2_authorized)[[1L]])
}

app_joint_regime_diag_prepare_d2 <- function(runtime_root,
    control_root = app_path()) {
  runtime_root <- app_joint_regime_diag_root(runtime_root)
  contract <- app_joint_regime_diag_read_contract(control_root)
  app_joint_regime_diag_require(app_joint_regime_diag_d1_authorized(runtime_root),
    "D1 has not authorized the exact-M0 sentinel")
  frozen <- app_read_csv(file.path(runtime_root, "frozen_mcmc_plan.csv"))
  keep <- (frozen$likelihood_family == "exAL") |
    (frozen$likelihood_family == "AL" & frozen$chain_id == 1L)
  plan <- frozen[keep, , drop = FALSE]
  plan <- plan[order(match(plan$model_id, c("independent_qdesn_rhs", "joint_qdesn_rhs",
    "independent_exqdesn_rhs", "joint_exqdesn_rhs")), plan$chain_id), , drop = FALSE]
  app_joint_regime_diag_require(nrow(plan) == 8L &&
    sum(plan$likelihood_family == "exAL") == 6L &&
    sum(plan$likelihood_family == "AL") == 2L,
    "D2 sentinel is not the declared six-exAL/two-AL packet")
  plan$source_worker_id <- plan$worker_id
  plan$diagnostic_worker_id <- seq_len(nrow(plan))
  plan$start_policy <- ifelse(plan$likelihood_family == "AL", "vb_exact",
    ifelse(plan$chain_id == 1L, "vb_exact",
      ifelse(plan$chain_id == 2L, "gamma_zero_sigma_0p75",
        "gamma_half_sigma_1p50")))
  plan$protected_rows_loaded <- 0L
  plan$protected_scores_computed <- FALSE
  plan$worker_id <- NULL
  files <- app_joint_regime_diag_freeze_plan(runtime_root, "d2_sentinel_plan", plan)
  app_ensure_dir(file.path(runtime_root, "d2_workers"))
  readiness <- data.frame(status = "D2_EXACT_M0_SENTINEL_READY_NOT_LAUNCHED",
    workers = nrow(plan), exal_workers = sum(plan$likelihood_family == "exAL"),
    al_control_workers = sum(plan$likelihood_family == "AL"),
    full_mcmc_auto_launch = FALSE, protected_scores_computed = FALSE,
    stringsAsFactors = FALSE)
  readiness_path <- app_write_csv(readiness,
    file.path(runtime_root, "d2_readiness.csv"))
  manifest <- app_joint_shared_write_manifest(runtime_root, c(plan = files[["plan"]],
    plan_hash = files[["hash"]], readiness = readiness_path),
    filename = "d2_preparation_manifest.csv")
  verified <- app_joint_shared_verify_manifest(runtime_root, manifest)
  app_joint_regime_diag_require(nrow(verified) == 3L && all(verified$verified),
    "D2 preparation manifest failed")
  readiness
}

app_joint_regime_diag_d2_init <- function(packet, row, tau) {
  init <- app_joint_swcf_packet_init(packet, row$model_id[[1L]])
  app_joint_posterior_assert_initialization_only(init)
  policy <- as.character(row$start_policy[[1L]])
  if (row$likelihood_family[[1L]] == "exAL") {
    if (policy == "gamma_zero_sigma_0p75") {
      init$gamma_mean <- rep(0, length(tau))
      init$sigma_mean <- pmax(init$sigma_mean * 0.75, 1e-8)
    } else if (policy == "gamma_half_sigma_1p50") {
      init$gamma_mean <- 0.5 * init$gamma_mean
      init$sigma_mean <- pmax(init$sigma_mean * 1.5, 1e-8)
    } else if (policy != "vb_exact") {
      stop("Unknown D2 exAL initialization policy.", call. = FALSE)
    }
  } else if (policy != "vb_exact") {
    stop("AL controls must use the exact frozen VB start.", call. = FALSE)
  }
  if (!is.null(init$fits)) {
    p <- length(init$beta_mean) / length(tau)
    init$fits <- lapply(seq_along(tau), function(k) {
      idx <- ((k - 1L) * p + 1L):(k * p)
      one <- list(beta_mean = init$beta_mean[idx], alpha_mean = init$alpha_mean[[k]],
        sigma_mean = init$sigma_mean[[k]])
      if (!is.null(init$gamma_mean) && length(init$gamma_mean)) {
        one$gamma_mean <- init$gamma_mean[[k]]
      }
      one
    })
  }
  app_joint_posterior_assert_initialization_only(init)
  init
}

app_joint_regime_diag_initialization_contract <- function(init, row) {
  fields <- data.frame(field = c("contract_version", "start_policy", "chain_start_seed",
    "beta_sha256", "alpha_sha256", "sigma_sha256", "gamma_sha256"),
    value = c("joint_regime_exal_d2_initialization_v1", row$start_policy,
      row$chain_start_seed,
      app_joint_qvp_sha256_text(paste(app_joint_posterior_format_numeric(init$beta_mean),
        collapse = ";")),
      app_joint_qvp_sha256_text(paste(app_joint_posterior_format_numeric(init$alpha_mean),
        collapse = ";")),
      app_joint_qvp_sha256_text(paste(app_joint_posterior_format_numeric(init$sigma_mean),
        collapse = ";")),
      if (length(init$gamma_mean %||% numeric())) app_joint_qvp_sha256_text(paste(
        app_joint_posterior_format_numeric(init$gamma_mean), collapse = ";")) else "not_applicable"),
    stringsAsFactors = FALSE)
  canonical <- paste(paste(fields$field, fields$value, sep = "="), collapse = "\n")
  list(fields = fields, hash = app_joint_qvp_sha256_text(canonical))
}

app_joint_regime_diag_d2_target <- function(row, design, packet, contract) {
  joint <- row$fit_structure[[1L]] == "joint"
  exal <- row$likelihood_family[[1L]] == "exAL"
  app_joint_posterior_contract(
    likelihood_family = row$likelihood_family[[1L]],
    fit_structure = row$fit_structure[[1L]], tau = design$tau,
    design_fingerprint = design$posterior_data_design_fingerprint,
    tau0 = contract$tau0, zeta2 = contract$zeta2, slab_fixed = TRUE,
    a_sigma = contract$a_sigma, b_sigma = contract$b_sigma,
    alpha_prior_mean = packet$normal$initializer$alpha_mean,
    alpha_prior_sd = rep(packet$normal$initializer$alpha_prior_sd, length(design$tau)),
    alpha_min_spacing = 0, sigma_bounds = c(0, Inf), kappa = 1,
    coefficient_hierarchy = if (joint)
      "first_quantile_anchor_adjacent_differences" else
      "independent_quantile_specific_rhs",
    ordered_intercepts = joint,
    gamma_prior_type = if (exal) "quantile_fixed_bounded_shape_support" else "none",
    score_definition = "training_fit_functionals_only",
    projection_rule = "weighted_isotonic_equal_weights",
    draw_coupling = "within_chain_fit_functionals",
    contract_version = "joint_regime_exal_d2_complete_target_v1")
}

app_joint_regime_diag_d2_sampler <- function(row) {
  exal <- row$likelihood_family[[1L]] == "exAL"
  precision <- app_joint_article_mcmc_precision_repair_controls()
  fields <- data.frame(field = c("contract_version", "likelihood_family",
    "fit_structure", "inference_method_id", "scale_update_id", "sigma_support",
    "n_iter", "burn", "thin", "slab_fixed", "gamma_refresh_repeats",
    "gamma_refresh_block", "precision_repair", "precision_repair_start_rel",
    "precision_repair_max_rel", "precision_repair_growth", "tau_seed_stride"),
    value = c("joint_regime_exal_d2_sampler_v1", row$likelihood_family,
      row$fit_structure, if (exal) "M0_v_collapsed_support_logit" else "AL_MCMC",
      if (exal) "exact_M0_v_collapsed_scale_shape" else
        "direct_inverse_gamma_unbounded_v1", "(0,Inf)", row$n_iter, row$burn,
      row$thin, "true", if (exal) "1" else "NA", if (exal) "none" else "NA",
      tolower(as.character(isTRUE(precision$precision_repair))),
      app_joint_posterior_format_numeric(precision$precision_repair_start_rel),
      app_joint_posterior_format_numeric(precision$precision_repair_max_rel),
      app_joint_posterior_format_numeric(precision$precision_repair_growth),
      if (row$fit_structure == "independent") "1009" else "NA"),
    stringsAsFactors = FALSE)
  canonical <- paste(paste(fields$field, fields$value, sep = "="), collapse = "\n")
  list(fields = fields, hash = app_joint_qvp_sha256_text(canonical))
}

app_joint_regime_diag_d2_fit <- function(row, design, packet, init, contract) {
  common <- list(y = design$y, Z = design$Z, tau = design$tau,
    n_iter = as.integer(row$n_iter[[1L]]), burn = as.integer(row$burn[[1L]]),
    thin = as.integer(row$thin[[1L]]), seed = as.integer(row$chain_seed[[1L]]),
    kappa = 1, tau0 = contract$tau0, zeta2 = contract$zeta2,
    anchor_tau0 = contract$tau0, innovation_tau0 = contract$tau0,
    anchor_zeta2 = contract$zeta2, innovation_zeta2 = contract$zeta2,
    slab_fixed = TRUE, a_sigma = contract$a_sigma, b_sigma = contract$b_sigma,
    alpha_prior_mean = packet$normal$initializer$alpha_mean,
    alpha_prior_sd = rep(packet$normal$initializer$alpha_prior_sd, length(design$tau)),
    alpha_min_spacing = 0, max_dense_dim = 0L, sigma_bounds = c(0, Inf), init = init)
  common <- c(common, app_joint_article_mcmc_precision_repair_controls())
  exal <- row$likelihood_family[[1L]] == "exAL"
  joint <- row$fit_structure[[1L]] == "joint"
  if (exal) {
    common$gamma_init <- init$gamma_mean
    common$gamma_slice_width <- 1
    common$gamma_slice_max_steps <- 100L
    if (joint) return(do.call(app_joint_exqdesn_fit_mcmc_dispatch,
      c(list(method_id = contract$exal_mcmc_method), common)))
    common$tau_seed_stride <- 1009L
    return(do.call(app_joint_exqdesn_fit_independent_mcmc_dispatch,
      c(list(method_id = contract$exal_mcmc_method), common)))
  }
  if (joint) return(do.call(app_joint_qvp_fit_al_mcmc_tiny, common))
  fits <- lapply(seq_along(design$tau), function(k) {
    one <- common
    one$tau <- design$tau[[k]]
    one$seed <- as.integer(row$chain_seed[[1L]] + 1009L * k)
    one$alpha_prior_mean <- packet$normal$initializer$alpha_mean[[k]]
    one$alpha_prior_sd <- packet$normal$initializer$alpha_prior_sd
    one$init <- init$fits[[k]]
    do.call(app_joint_qvp_fit_al_mcmc_tiny, one)
  })
  app_joint_qdesn_phase122_combine_independent_chain(fits, design$Z, design$tau,
    row$chain_id[[1L]], row$chain_seed[[1L]])
}

app_joint_regime_diag_fit_functionals <- function(fit, design) {
  beta <- as.matrix(fit$beta_draws)
  alpha <- as.matrix(fit$alpha_draws)
  K <- length(design$tau)
  p <- ncol(design$Z)
  n_keep <- nrow(beta)
  app_joint_regime_diag_require(ncol(beta) == K * p &&
    identical(dim(alpha), c(n_keep, K)), "posterior draw dimensions are malformed")
  predictions <- vector("list", K)
  check <- mae <- matrix(0, n_keep, K)
  for (k in seq_len(K)) {
    idx <- ((k - 1L) * p + 1L):(k * p)
    pred <- design$Z %*% t(beta[, idx, drop = FALSE])
    pred <- pred + matrix(alpha[, k], nrow = nrow(design$Z), ncol = n_keep,
      byrow = TRUE)
    predictions[[k]] <- pred
    residual <- matrix(design$y, nrow(design$Z), n_keep) - pred
    loss <- ifelse(residual >= 0, design$tau[[k]] * residual,
      (design$tau[[k]] - 1) * residual)
    check[, k] <- colMeans(loss)
    mae[, k] <- colMeans(abs(pred - matrix(design$true_q[, k],
      nrow(design$Z), n_keep)))
  }
  crossings <- rep(0L, n_keep)
  for (k in seq_len(K - 1L)) {
    crossings <- crossings + colSums(predictions[[k]] > predictions[[k + 1L]])
  }
  qhat_mean <- do.call(cbind, lapply(predictions, rowMeans))
  list(draws = data.frame(draw_index = seq_len(n_keep),
    fit_check_loss_mean = rowMeans(check), fit_oracle_mae = rowMeans(mae),
    raw_crossing_pairs = crossings, stringsAsFactors = FALSE),
    qhat_mean = qhat_mean)
}

app_joint_regime_diag_run_d2 <- function(runtime_root, diagnostic_worker_id,
    control_root = app_path()) {
  runtime_root <- app_joint_regime_diag_root(runtime_root)
  contract <- app_joint_regime_diag_read_contract(control_root)
  app_joint_regime_diag_verify_plan(runtime_root, "d2_sentinel_plan")
  plan <- app_read_csv(file.path(runtime_root, "d2_sentinel_plan.csv"))
  row <- plan[plan$diagnostic_worker_id == as.integer(diagnostic_worker_id), , drop = FALSE]
  app_joint_regime_diag_require(nrow(row) == 1L, "D2 worker ID is not unique")
  out <- app_joint_regime_diag_worker_dir(runtime_root, "d2", diagnostic_worker_id)
  if (file.exists(file.path(out, "DONE"))) return(invisible(out))
  tmp <- paste0(out, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE)
  app_ensure_dir(tmp)
  started <- Sys.time()
  design <- readRDS(file.path(runtime_root, "fit_only_design.rds"))
  packet <- readRDS(file.path(runtime_root, "frozen_vb_packet.rds"))
  app_joint_regime_diag_require(length(design$y) == contract$fit_rows &&
    !length(design$score_local) && design$protected_rows_written == 0L,
    "D2 worker received protected rows")
  init <- app_joint_regime_diag_d2_init(packet, row, design$tau)
  initialization <- app_joint_regime_diag_initialization_contract(init, row)
  target <- app_joint_regime_diag_d2_target(row, design, packet, contract)
  sampler <- app_joint_regime_diag_d2_sampler(row)
  captured <- tryCatch(app_joint_sw_capture_warnings(function() {
    app_joint_regime_diag_d2_fit(row, design, packet, init, contract)
  }), error = identity)
  if (inherits(captured, "error")) {
    app_ensure_dir(out)
    app_write_csv(cbind(row, data.frame(error_message = conditionMessage(captured),
      stringsAsFactors = FALSE)), file.path(out, "failure.csv"))
    writeLines("failed", file.path(out, "FAILED"))
    unlink(tmp, recursive = TRUE, force = TRUE)
    stop(conditionMessage(captured), call. = FALSE)
  }
  fit <- captured$value
  draws <- app_joint_article_draw_frame(fit)
  expected_keep <- as.integer((row$n_iter[[1L]] - row$burn[[1L]]) / row$thin[[1L]])
  app_joint_regime_diag_require(nrow(draws) == expected_keep &&
    all(is.finite(as.matrix(draws[, -1L, drop = FALSE]))),
    "D2 retained draws violate the frozen budget")
  functional <- app_joint_regime_diag_fit_functionals(fit, design)
  crossing <- app_joint_qdesn_apply_monotone_contract(functional$qhat_mean, design$tau)
  observed_method <- fit$inference_method_id %||%
    if (row$likelihood_family[[1L]] == "exAL") contract$exal_mcmc_method else "AL_MCMC"
  app_joint_regime_diag_require(row$likelihood_family[[1L]] != "exAL" ||
    identical(observed_method, contract$exal_mcmc_method),
    "D2 exAL chain did not use exact M0")
  sigma_update <- fit$sigma_update_id %||%
    if (row$likelihood_family[[1L]] == "exAL")
      "exact_M0_v_collapsed_scale_shape" else "direct_inverse_gamma_unbounded_v1"
  summary <- cbind(row, data.frame(retained_draws = nrow(draws), finite_draws = TRUE,
    observed_inference_method_id = observed_method, sigma_support = "(0,Inf)",
    sigma_update_id = sigma_update, complete_posterior_target_sha256 = target$hash,
    effective_sampler_control_sha256 = sampler$hash,
    initialization_contract_sha256 = initialization$hash,
    fit_raw_crossing_pairs = sum(crossing$raw_crossing$n_crossing_pairs),
    fit_contract_crossing_pairs = sum(crossing$contract_crossing$n_crossing_pairs),
    precision_repair_count = as.integer(fit$precision_repair_count %||% 0L),
    warning_count = length(captured$warnings), beta_updated_every_sweep = TRUE,
    protected_rows_loaded = 0L, protected_scores_computed = FALSE,
    runtime_seconds = as.numeric(difftime(Sys.time(), started, units = "secs")),
    stringsAsFactors = FALSE))
  warnings <- data.frame(warning_index = seq_along(captured$warnings),
    warning_message = as.character(captured$warnings), stringsAsFactors = FALSE)
  draws_path <- file.path(tmp, "posterior_draws.csv.gz")
  functional_path <- file.path(tmp, "fit_functional_draws.csv.gz")
  qhat_path <- file.path(tmp, "posterior_mean_qhat.rds")
  precision_path <- file.path(tmp, "precision_diagnostics.rds")
  app_joint_article_write_gzip_csv(draws, draws_path)
  app_joint_article_write_gzip_csv(functional$draws, functional_path)
  saveRDS(functional$qhat_mean, qhat_path, version = 3L, compress = "xz")
  saveRDS(fit$precision_repair_diagnostics %||% data.frame(), precision_path,
    version = 3L, compress = "xz")
  files <- c(posterior_draws = draws_path, functional_draws = functional_path,
    qhat = qhat_path, summary = app_write_csv(summary, file.path(tmp, "summary.csv")),
    target = app_write_csv(target$fields,
      file.path(tmp, "complete_posterior_target_contract.csv")),
    sampler = app_write_csv(sampler$fields,
      file.path(tmp, "effective_sampler_control_contract.csv")),
    initialization = app_write_csv(initialization$fields,
      file.path(tmp, "initialization_contract.csv")),
    warnings = app_write_csv(warnings, file.path(tmp, "warnings.csv")),
    precision = precision_path)
  app_joint_regime_diag_seal_worker(tmp, out, files)
}

app_joint_regime_diag_read_d2_worker <- function(runtime_root, id) {
  worker <- app_joint_regime_diag_worker_dir(runtime_root, "d2", id)
  verified <- app_joint_shared_verify_manifest(worker,
    file.path(worker, "artifact_manifest.csv"))
  app_joint_regime_diag_require(nrow(verified) == 9L && all(verified$verified),
    sprintf("D2 worker %d is not verified", id))
  list(summary = app_read_csv(file.path(worker, "summary.csv")),
    draws = app_read_csv(file.path(worker, "posterior_draws.csv.gz")),
    functional = app_read_csv(file.path(worker, "fit_functional_draws.csv.gz")),
    qhat = readRDS(file.path(worker, "posterior_mean_qhat.rds")))
}

app_joint_regime_diag_drift_rows <- function(frames, model_cell_id, parameter) {
  cols <- grep(paste0("^", parameter, "_"), names(frames[[1L]]), value = TRUE)
  if (!length(cols)) return(data.frame())
  rows <- list()
  for (chain in seq_along(frames)) {
    for (k in seq_along(cols)) {
      x <- as.numeric(frames[[chain]][[cols[[k]]]])
      half <- floor(length(x) / 2L)
      scale <- max(stats::sd(x), 1e-12)
      rows[[length(rows) + 1L]] <- data.frame(model_cell_id = model_cell_id,
        parameter = parameter, quantile_index = k, chain_index = chain,
        standardized_early_late_drift = abs(mean(x[(half + 1L):length(x)]) -
          mean(x[seq_len(half)])) / scale, stringsAsFactors = FALSE)
    }
  }
  app_bind_rows_fill(rows)
}

app_joint_regime_diag_scalar_rows <- function(frames, model_cell_id, parameter,
    tau) {
  cols <- grep(paste0("^", parameter, "_"), names(frames[[1L]]), value = TRUE)
  if (!length(cols)) return(data.frame())
  rows <- lapply(seq_along(cols), function(k) {
    matrix_draws <- do.call(cbind, lapply(frames, function(x) as.numeric(x[[cols[[k]]]])))
    cbind(data.frame(model_cell_id = model_cell_id, parameter = parameter,
      quantile_index = k, tau = tau[[k]], stringsAsFactors = FALSE),
      app_joint_exqdesn_modern_diagnostics(matrix_draws))
  })
  app_bind_rows_fill(rows)
}

app_joint_regime_diag_functional_rows <- function(frames, model_cell_id) {
  fields <- c("fit_check_loss_mean", "fit_oracle_mae", "raw_crossing_pairs")
  app_bind_rows_fill(lapply(fields, function(field) {
    matrix_draws <- do.call(cbind, lapply(frames, function(x) as.numeric(x[[field]])))
    constant <- all(is.finite(matrix_draws)) &&
      (max(matrix_draws) - min(matrix_draws) <=
        sqrt(.Machine$double.eps) * max(1, max(abs(matrix_draws))))
    diagnostics <- suppressWarnings(
      app_joint_exqdesn_modern_diagnostics(matrix_draws))
    cbind(data.frame(model_cell_id = model_cell_id, functional = field,
      constant_across_all_draws = constant, stringsAsFactors = FALSE),
      diagnostics)
  }))
}

app_joint_regime_diag_finalize_d2 <- function(runtime_root,
    control_root = app_path()) {
  runtime_root <- app_joint_regime_diag_root(runtime_root)
  contract <- app_joint_regime_diag_read_contract(control_root)
  health <- app_joint_regime_diag_health(runtime_root, "d2")
  app_joint_regime_diag_require(health$completed == 8L && health$failed == 0L,
    "D2 sentinel is incomplete")
  plan <- app_read_csv(file.path(runtime_root, "d2_sentinel_plan.csv"))
  workers <- lapply(plan$diagnostic_worker_id,
    function(id) app_joint_regime_diag_read_d2_worker(runtime_root, id))
  summary <- app_bind_rows_fill(lapply(workers, `[[`, "summary"))
  app_joint_regime_diag_require(nrow(summary) == 8L &&
    all(app_as_bool_vec(summary$finite_draws)) &&
    all(app_as_bool_vec(summary$beta_updated_every_sweep)) &&
    all(summary$fit_contract_crossing_pairs == 0L) &&
    all(summary$protected_rows_loaded == 0L) &&
    !any(app_as_bool_vec(summary$protected_scores_computed)) &&
    all(summary$sigma_support == "(0,Inf)") &&
    all(summary$observed_inference_method_id[summary$likelihood_family == "exAL"] ==
      contract$exal_mcmc_method), "D2 worker scientific gate failed")
  exal_cells <- unique(summary$model_id[summary$likelihood_family == "exAL"])
  scalar <- functional <- drift <- path <- identities <- list()
  for (model_id in exal_cells) {
    idx <- which(summary$model_id == model_id)
    app_joint_regime_diag_require(length(idx) == 3L,
      sprintf("%s lacks three exact-M0 chains", model_id))
    targets <- unique(summary$complete_posterior_target_sha256[idx])
    samplers <- unique(summary$effective_sampler_control_sha256[idx])
    starts <- unique(summary$initialization_contract_sha256[idx])
    app_joint_regime_diag_require(length(targets) == 1L && length(samplers) == 1L &&
      length(starts) == 3L, "D2 chain identity or initialization diversity failed")
    frames <- lapply(workers[idx], `[[`, "draws")
    fframes <- lapply(workers[idx], `[[`, "functional")
    qhats <- lapply(workers[idx], `[[`, "qhat")
    cell_id <- summary$cell_id[idx[[1L]]]
    scalar[[length(scalar) + 1L]] <- app_bind_rows_fill(list(
      app_joint_regime_diag_scalar_rows(frames, cell_id, "gamma", contract$tau),
      app_joint_regime_diag_scalar_rows(frames, cell_id, "sigma", contract$tau)))
    functional[[length(functional) + 1L]] <-
      app_joint_regime_diag_functional_rows(fframes, cell_id)
    drift[[length(drift) + 1L]] <- app_bind_rows_fill(list(
      app_joint_regime_diag_drift_rows(frames, cell_id, "gamma"),
      app_joint_regime_diag_drift_rows(frames, cell_id, "sigma")))
    path[[length(path) + 1L]] <- data.frame(model_cell_id = cell_id,
      model_id = model_id, maximum_chain_path_nrmse =
        app_joint_regime_diag_pairwise_nrmse(qhats,
          stats::sd(readRDS(file.path(runtime_root, "fit_only_design.rds"))$y)),
      stringsAsFactors = FALSE)
    identities[[length(identities) + 1L]] <- data.frame(model_cell_id = cell_id,
      model_id = model_id, chains = length(idx),
      complete_posterior_target_sha256 = targets,
      effective_sampler_control_sha256 = samplers,
      distinct_initialization_contracts = length(starts), verified = TRUE,
      stringsAsFactors = FALSE)
  }
  scalar <- app_bind_rows_fill(scalar)
  functional <- app_bind_rows_fill(functional)
  drift <- app_bind_rows_fill(drift)
  path <- app_bind_rows_fill(path)
  identities <- app_bind_rows_fill(identities)
  functional_constant <- app_as_bool_vec(functional$constant_across_all_draws)
  functional_hard <- any((!functional_constant &
      (!is.finite(functional$rank_rhat) | !is.finite(functional$folded_rhat) |
        !is.finite(functional$tail_ess))) |
    (is.finite(functional$rank_rhat) &
      functional$rank_rhat > contract$functional_rhat_hard) |
    (is.finite(functional$folded_rhat) &
      functional$folded_rhat > contract$functional_rhat_hard) |
    (is.finite(functional$tail_ess) &
      functional$tail_ess < contract$functional_tail_ess_hard))
  path_review <- any(!is.finite(path$maximum_chain_path_nrmse) |
    path$maximum_chain_path_nrmse > contract$chain_path_nrmse_review)
  scalar_review <- any(!is.finite(scalar$rank_rhat) | !is.finite(scalar$bulk_ess) |
    scalar$rank_rhat > contract$scalar_rhat_review |
    scalar$folded_rhat > contract$scalar_rhat_review |
    scalar$bulk_ess < contract$scalar_bulk_ess_review)
  full_ready <- !functional_hard && !path_review
  status <- if (functional_hard) {
    "D2_FUNCTIONAL_INSTABILITY_D3_QUALIFICATION_REQUIRED"
  } else if (path_review) {
    "D2_CHAIN_PATH_REVIEW_REQUIRED_NO_PRODUCTION"
  } else if (scalar_review) {
    "D2_FUNCTIONAL_PASS_SCALAR_REVIEW_FULL_PLAN_READY"
  } else {
    "D2_PASS_FULL_PLAN_READY"
  }
  summary_path <- app_write_csv(summary, file.path(runtime_root, "d2_worker_summary.csv"))
  scalar_path <- app_write_csv(scalar, file.path(runtime_root, "d2_scalar_diagnostics.csv"))
  functional_path <- app_write_csv(functional,
    file.path(runtime_root, "d2_functional_diagnostics.csv"))
  drift_path <- app_write_csv(drift, file.path(runtime_root, "d2_early_late_drift.csv"))
  path_path <- app_write_csv(path, file.path(runtime_root, "d2_chain_path_distances.csv"))
  identity_path <- app_write_csv(identities,
    file.path(runtime_root, "d2_chain_identity_audit.csv"))
  decision <- data.frame(status = status, sentinel_workers = nrow(summary),
    exact_m0_workers = sum(summary$likelihood_family == "exAL"),
    corrected_al_controls = sum(summary$likelihood_family == "AL"),
    functional_pathology = functional_hard, chain_path_review = path_review,
    scalar_mixing_review = scalar_review, full_plan_ready = full_ready,
    reusable_frozen_plan_workers = if (full_ready) 8L else 0L,
    remaining_frozen_plan_workers = if (full_ready) 4L else 12L,
    full_mcmc_auto_launched = FALSE, target_change_auto_launched = FALSE,
    protected_scores_computed = FALSE, stringsAsFactors = FALSE)
  decision_path <- app_write_csv(decision, file.path(runtime_root, "d2_decision.csv"))
  manifest <- app_joint_shared_write_manifest(runtime_root, c(summary = summary_path,
    scalar = scalar_path, functional = functional_path, drift = drift_path,
    paths = path_path, identities = identity_path, decision = decision_path),
    filename = "d2_final_manifest.csv")
  verified <- app_joint_shared_verify_manifest(runtime_root, manifest)
  app_joint_regime_diag_require(nrow(verified) == 7L && all(verified$verified),
    "D2 final manifest failed")
  decision
}

app_joint_regime_diag_status <- function(runtime_root) {
  runtime_root <- app_joint_regime_diag_root(runtime_root)
  stages <- c("d1_independent", "d1_joint", "d2")
  health <- app_bind_rows_fill(lapply(stages,
    function(stage) app_joint_regime_diag_health(runtime_root, stage)))
  d2_decision <- file.path(runtime_root, "d2_decision.csv")
  d1_joint <- file.path(runtime_root, "d1_joint_decision.csv")
  d1_independent <- file.path(runtime_root, "d1_independent_decision.csv")
  current <- if (file.exists(d2_decision)) app_read_csv(d2_decision)$status[[1L]] else
    if (file.exists(d1_joint)) app_read_csv(d1_joint)$status[[1L]] else
    if (file.exists(d1_independent)) app_read_csv(d1_independent)$status[[1L]] else
    "D1_INDEPENDENT_READY_OR_RUNNING"
  health$current_decision <- current
  health
}
