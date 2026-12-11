# Final four-model refit and predictive-mixture score packet.

app_joint_ptoa_final_root <- function(root) file.path(root, "final")

app_joint_ptoa_verify_manifest <- function(directory, filename) {
  path <- file.path(directory, filename)
  if (!file.exists(path)) stop(sprintf("Required manifest is absent: %s", path), call. = FALSE)
  receipt <- app_joint_shared_verify_manifest(directory, path)
  if (!nrow(receipt) || any(!receipt$verified)) {
    stop(sprintf("Manifest verification failed: %s", path), call. = FALSE)
  }
  invisible(receipt)
}

app_joint_ptoa_prepare_final <- function(root = app_joint_ptoa_default_root()) {
  root <- normalizePath(root, mustWork = TRUE)
  decision_path <- file.path(root, "selection_decision.csv")
  if (!file.exists(decision_path)) stop("Operator-aligned selection is not frozen.", call. = FALSE)
  app_joint_ptoa_verify_manifest(root, "selection_manifest.csv")
  decision <- app_read_csv(decision_path)
  if (nrow(decision) != 1L || !app_as_bool_vec(decision$final_refit_authorized) ||
      decision$status != "OPERATOR_ALIGNED_SELECTION_COMPLETE_FINAL_REFIT_AUTHORIZED") {
    stop("Final refit is blocked until architecture-specific prior selection is complete.",
      call. = FALSE)
  }
  final <- app_joint_ptoa_final_root(root)
  if (dir.exists(final) && length(list.files(final, all.files = TRUE, no.. = TRUE))) {
    stop("Final runtime already exists; refusing to overwrite it.", call. = FALSE)
  }
  app_ensure_dir(final)
  contract <- app_joint_ptoa_read_contract(file.path(root, "frozen_contract.csv"))
  v7 <- app_joint_ptoa_source_root(root, "v7")
  app_joint_ptoa_verify_inventory(v7, contract$v7_inventory_sha256)
  candidate <- app_read_csv(file.path(root, "frozen_selected_candidate.csv"))
  arms <- app_read_csv(file.path(root, "frozen_selected_prior_arms.csv"))
  if (nrow(candidate) != 1L || nrow(arms) != 2L ||
      !setequal(arms$likelihood_family, contract$families)) {
    stop("Frozen final candidate or prior arms are incomplete.", call. = FALSE)
  }
  fixture_source <- file.path(v7, "full_confirmation", "article_fixture.rds")
  oracle_source <- file.path(v7, "full_confirmation", "score_packet", "oracle_banks",
    paste0(contract$scenario_id, ".rds"))
  fixture <- readRDS(fixture_source)
  base <- app_joint_sw_read_contract()
  design <- app_joint_pure_full_design(fixture, candidate, base)
  oracle <- app_joint_qmix_align_oracle(readRDS(oracle_source), fixture,
    design$forecast_map)
  if (length(design$train_local) != contract$final_fit_rows ||
      nrow(design$forecast_map) != contract$final_score_rows ||
      !identical(as.numeric(design$tau), contract$tau) ||
      any(design$train_local %in% design$score_local)) {
    stop("Final fit/test boundary does not match the frozen contract.", call. = FALSE)
  }
  context <- list(design = design, fixture = fixture, oracle = oracle,
    candidate = candidate)
  context_path <- file.path(final, "context.rds")
  saveRDS(context, context_path, version = 3L, compress = "xz")
  candidate_path <- app_write_csv(candidate, file.path(final, "selected_candidate.csv"))
  arms_path <- app_write_csv(arms, file.path(final, "selected_prior_arms.csv"))
  vb_plan <- data.frame(worker_id = 1L, scenario_id = contract$scenario_id,
    candidate_id = candidate$candidate_id, component_seed = 2026120101L,
    fit_rows = length(design$train_local), protected_score_rows = nrow(design$forecast_map),
    protected_rows_used_for_selection = 0L, stringsAsFactors = FALSE)
  vb_plan_path <- app_joint_ptoa_freeze_plan(root, "final_vb", vb_plan)
  readiness <- data.frame(status = "FINAL_CONTEXT_FROZEN_VB_READY_NOT_LAUNCHED",
    fit_rows = length(design$train_local), score_rows = nrow(design$forecast_map),
    model_cells = length(contract$final_models), article_authority_changed = FALSE,
    automatic_downstream_launch = FALSE, stringsAsFactors = FALSE)
  readiness_path <- app_write_csv(readiness, file.path(final, "vb_readiness.csv"))
  manifest <- app_joint_shared_write_manifest(final, c(context = context_path,
    candidate = candidate_path, arms = arms_path, vb_plan = vb_plan_path,
    vb_plan_hash = paste0(vb_plan_path, ".sha256"), readiness = readiness_path),
    filename = "final_preparation_manifest.csv")
  app_joint_ptoa_verify_manifest(final, basename(manifest))
  readiness
}

app_joint_ptoa_level_controls <- function(candidate, tau, base, contract) {
  prior <- app_joint_pht6_prior_row(candidate, tau)
  controls <- app_joint_pht3_quantile_controls(base, prior)
  controls$quantile_max_iter <- contract$vb_max_iter
  controls$median_max_iter <- contract$vb_max_iter
  controls$vb_tolerance <- contract$vb_tolerance
  list(prior = prior, controls = controls)
}

app_joint_ptoa_joint_vb <- function(design, normals, independent, arm, family,
    base, contract) {
  controls <- app_joint_swq_controls(base)
  alpha_mean <- vapply(seq_along(contract$tau), function(k)
    normals[[k]]$initializer$alpha_mean[[k]], numeric(1L))
  alpha_sd <- vapply(normals, function(x) x$initializer$alpha_prior_sd, numeric(1L))
  common <- list(y = design$y[design$train_local],
    Z = design$Z[design$train_local, , drop = FALSE], tau = contract$tau,
    max_iter = contract$vb_max_iter, tol = contract$vb_tolerance, kappa = 1,
    tau0 = arm$innovation_tau0[[1L]], zeta2 = arm$innovation_zeta2[[1L]],
    anchor_tau0 = arm$anchor_tau0[[1L]],
    innovation_tau0 = arm$innovation_tau0[[1L]],
    anchor_init_tau = arm$anchor_tau0[[1L]],
    innovation_init_tau = arm$innovation_tau0[[1L]],
    anchor_zeta2 = arm$anchor_zeta2[[1L]],
    innovation_zeta2 = arm$innovation_zeta2[[1L]], slab_fixed = TRUE,
    a_sigma = controls$a_sigma, b_sigma = controls$b_sigma,
    alpha_prior_mean = alpha_mean, alpha_prior_sd = alpha_sd,
    alpha_min_spacing = controls$alpha_min_spacing,
    max_dense_dim = max(1000L, controls$max_dense_dim),
    rhs_vb_inner = controls$rhs_vb_inner,
    rhs_freeze_iters = controls$rhs_freeze_iters)
  init <- app_joint_shared_quantile_reset_init(independent)
  if (family == "AL") {
    return(do.call(app_joint_qvp_fit_al_vb_tiny, c(common, list(init = init))))
  }
  do.call(app_joint_exqdesn_fit_vb_dispatch, c(
    list(method_id = "VB1_structured_v"), common,
    list(gamma_init = app_joint_qdesn_gamma_init_for_policy(contract$tau,
      list(gamma_init_policy = controls$gamma_init_policy)),
      diagnostic_stride = 20L, quadrature_nodes = c(4L, 8L, 12L),
      quadrature_tolerance = 1e-5, init = init)))
}

app_joint_ptoa_fit_final_vb <- function(root) {
  contract <- app_joint_ptoa_read_contract(file.path(root, "frozen_contract.csv"))
  context <- readRDS(file.path(app_joint_ptoa_final_root(root), "context.rds"))
  candidate <- context$candidate
  design <- context$design
  base <- app_joint_sw_read_contract()
  continuation <- app_joint_swq_continuation_order()
  al <- exal <- normals <- profiles <- list()
  for (ii in seq_len(nrow(continuation))) {
    tau <- continuation$tau[[ii]]
    key <- sprintf("%.2f", tau)
    level <- app_joint_ptoa_level_controls(candidate, tau, base, contract)
    normal <- app_joint_pht3_fit_normal_initializer(design, level$prior, base,
      level$controls)
    init <- app_joint_swq_single_init(normal, tau, design)
    if (!is.na(continuation$parent_tau[[ii]])) {
      parent <- al[[sprintf("%.2f", continuation$parent_tau[[ii]])]]
      init$beta_mean <- parent$beta_mean
      init$beta_cov <- parent$beta_cov
    }
    al[[key]] <- app_joint_swq_fit_al(design, normal, level$controls, tau, init,
      contract$vb_max_iter)
    k <- match(tau, design$tau)
    exal[[key]] <- app_joint_exqdesn_fit_vb_dispatch(
      method_id = level$controls$exal_vb_method,
      y = design$y[design$train_local],
      Z = design$Z[design$train_local, , drop = FALSE], tau = tau,
      max_iter = contract$vb_max_iter, tol = contract$vb_tolerance, kappa = 1,
      tau0 = normal$rhs_tau0, zeta2 = normal$initializer$zeta2,
      slab_fixed = level$controls$rhs_slab_fixed,
      a_sigma = level$controls$a_sigma, b_sigma = level$controls$b_sigma,
      alpha_prior_mean = normal$initializer$alpha_mean[[k]],
      alpha_prior_sd = normal$initializer$alpha_prior_sd, alpha_min_spacing = 0,
      gamma_init = app_joint_qdesn_gamma_init_for_policy(tau,
        list(gamma_init_policy = level$controls$gamma_init_policy)),
      max_dense_dim = level$controls$max_dense_dim,
      rhs_vb_inner = level$controls$rhs_vb_inner,
      rhs_freeze_iters = level$controls$rhs_freeze_iters,
      diagnostic_stride = 20L, quadrature_nodes = c(4L, 8L, 12L),
      quadrature_tolerance = 1e-5,
      init = app_joint_shared_quantile_reset_init(al[[key]]))
    normals[[key]] <- normal
    profiles[[key]] <- data.frame(tau = tau, normal_rhs_tau0 = normal$rhs_tau0,
      rhs_tau0 = as.numeric(level$prior$rhs_tau0[[1L]]),
      rhs_zeta2 = normal$initializer$zeta2, stringsAsFactors = FALSE)
  }
  keys <- sprintf("%.2f", contract$tau)
  al <- al[keys]; exal <- exal[keys]; normals <- normals[keys]
  profile <- app_bind_rows_fill(profiles[keys])
  arms <- app_read_csv(file.path(app_joint_ptoa_final_root(root),
    "selected_prior_arms.csv"))
  al_arm <- arms[arms$likelihood_family == "AL", , drop = FALSE]
  exal_arm <- arms[arms$likelihood_family == "exAL", , drop = FALSE]
  independent_al <- app_joint_pht7_stack(al)
  independent_exal <- app_joint_pht7_stack(exal)
  joint_al <- app_joint_ptoa_joint_vb(design, normals, independent_al, al_arm,
    "AL", base, contract)
  joint_exal <- app_joint_ptoa_joint_vb(design, normals, independent_exal, exal_arm,
    "exAL", base, contract)
  full <- list(
    independent_qdesn_rhs = independent_al,
    independent_exqdesn_rhs = independent_exal,
    joint_qdesn_rhs = joint_al,
    joint_exqdesn_rhs = joint_exal
  )
  packet <- list(
    independent_qdesn_rhs = lapply(al, app_joint_shared_quantile_compact_fit),
    independent_exqdesn_rhs = lapply(exal, app_joint_shared_quantile_compact_fit),
    joint_qdesn_rhs = app_joint_shared_quantile_compact_fit(joint_al),
    joint_exqdesn_rhs = app_joint_shared_quantile_compact_fit(joint_exal),
    normal_by_tau = normals, prior_profile = profile,
    joint_prior_by_family = arms,
    candidate_id = candidate$candidate_id[[1L]])
  list(packet = packet, full = full)
}

app_joint_ptoa_run_final_vb <- function(root, worker_id = 1L) {
  root <- normalizePath(root, mustWork = TRUE)
  app_joint_ptoa_verify_plan(root, "final_vb")
  if (as.integer(worker_id) != 1L) stop("Final VB has one packet worker.", call. = FALSE)
  out <- app_joint_ptoa_worker_dir(root, "final_vb", worker_id)
  if (file.exists(file.path(out, "DONE"))) return(invisible(out))
  tmp <- paste0(out, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE); app_ensure_dir(tmp)
  started <- Sys.time(); set.seed(2026120101L)
  captured <- tryCatch(app_joint_sw_capture_warnings(function()
    app_joint_ptoa_fit_final_vb(root)), error = identity)
  if (inherits(captured, "error")) {
    app_ensure_dir(out); writeLines(conditionMessage(captured), file.path(out, "failure.txt"))
    writeLines("failed", file.path(out, "FAILED")); unlink(tmp, recursive = TRUE, force = TRUE)
    stop(conditionMessage(captured), call. = FALSE)
  }
  result <- captured$value
  packet <- result$packet
  components <- c(packet$independent_qdesn_rhs, packet$independent_exqdesn_rhs,
    list(packet$joint_qdesn_rhs, packet$joint_exqdesn_rhs))
  models <- c(rep("independent_qdesn_rhs", 7L),
    rep("independent_exqdesn_rhs", 7L), "joint_qdesn_rhs", "joint_exqdesn_rhs")
  tau <- c(app_joint_ptoa_read_contract()$tau, app_joint_ptoa_read_contract()$tau,
    NA_real_, NA_real_)
  summary <- data.frame(component_id = seq_along(components), model_id = models,
    tau = tau, finite_output = vapply(components, function(x) all(is.finite(c(
      x$beta_mean, x$alpha_mean, x$sigma_mean, x$gamma_mean %||% numeric()))) &&
      all(x$sigma_mean > 0), logical(1L)),
    converged = vapply(components, function(x) isTRUE(x$converged), logical(1L)),
    inference_method_id = vapply(components, function(x) x$inference_method_id %||%
      if (is.null(x$gamma_mean)) "AL_VB" else "VB1_structured_v", character(1L)),
    protected_rows_used_for_selection = 0L,
    runtime_seconds = as.numeric(difftime(Sys.time(), started, units = "secs")),
    stringsAsFactors = FALSE)
  normal_finite <- all(vapply(packet$normal_by_tau, function(x) all(is.finite(c(
    x$initializer$beta_mean, x$initializer$alpha_mean,
    x$initializer$sigma_mean))), logical(1L)))
  summary <- rbind(data.frame(component_id = 0L,
    model_id = "gaussian_rhs_initializer", tau = NA_real_,
    finite_output = normal_finite,
    converged = all(vapply(packet$normal_by_tau,
      function(x) isTRUE(x$rhs_converged), logical(1L))),
    inference_method_id = "level_specific_gaussian_rhs_vb",
    protected_rows_used_for_selection = 0L,
    runtime_seconds = as.numeric(difftime(Sys.time(), started, units = "secs")),
    stringsAsFactors = FALSE), summary)
  if (nrow(summary) != 17L || any(!summary$finite_output)) {
    stop("Final VB packet failed its finite 17-component gate.", call. = FALSE)
  }
  packet_path <- file.path(tmp, "vb_packet.rds")
  saveRDS(packet, packet_path, version = 3L, compress = "xz")
  diagnostics <- app_joint_shared_quantile_write_diagnostic_sidecars(
    result$full, app_joint_ptoa_read_contract()$tau, tmp)
  warnings <- data.frame(warning_index = seq_along(captured$warnings),
    warning_message = as.character(captured$warnings), stringsAsFactors = FALSE)
  app_joint_ptoa_seal_worker(tmp, out, c(packet = packet_path,
    summary = app_write_csv(summary, file.path(tmp, "summary.csv")),
    warnings = app_write_csv(warnings, file.path(tmp, "warnings.csv")),
    diagnostics))
}

app_joint_ptoa_model_metadata <- function(model_id) {
  data.frame(model_id = model_id,
    fit_structure = if (startsWith(model_id, "joint_")) "joint" else "independent",
    likelihood_family = if (grepl("exqdesn", model_id, fixed = TRUE)) "exAL" else "AL",
    stringsAsFactors = FALSE)
}

app_joint_ptoa_finalize_final_vb <- function(root) {
  root <- normalizePath(root, mustWork = TRUE)
  health <- app_joint_ptoa_health(root, "final_vb")
  if (health$completed != 1L || health$failed != 0L) stop("Final VB is incomplete.", call. = FALSE)
  worker <- app_joint_ptoa_worker_dir(root, "final_vb", 1L)
  app_joint_ptoa_verify_manifest(worker, "artifact_manifest.csv")
  summary <- app_read_csv(file.path(worker, "summary.csv"))
  if (nrow(summary) != 17L || any(!summary$finite_output) ||
      any(summary$protected_rows_used_for_selection != 0L)) {
    stop("Final VB scientific gate failed.", call. = FALSE)
  }
  contract <- app_joint_ptoa_read_contract(file.path(root, "frozen_contract.csv"))
  candidate <- app_read_csv(file.path(app_joint_ptoa_final_root(root),
    "selected_candidate.csv"))
  cells <- app_bind_rows_fill(lapply(seq_along(contract$final_models), function(i) {
    meta <- app_joint_ptoa_model_metadata(contract$final_models[[i]])
    data.frame(cell_id = paste(contract$scenario_id, meta$model_id, sep = "__"),
      cell_index = i, scenario_id = contract$scenario_id,
      candidate_id = candidate$candidate_id, model_id = meta$model_id,
      fit_structure = meta$fit_structure, likelihood_family = meta$likelihood_family,
      arm_id = if (meta$fit_structure == "joint") {
        arms <- app_read_csv(file.path(app_joint_ptoa_final_root(root),
          "selected_prior_arms.csv"))
        arms$arm_id[arms$likelihood_family == meta$likelihood_family]
      } else "level_specific_rhs",
      stringsAsFactors = FALSE)
  }))
  workers <- app_bind_rows_fill(lapply(seq_len(nrow(cells)), function(i) {
    app_bind_rows_fill(lapply(seq_len(contract$chains), function(chain) {
      row <- cells[i, , drop = FALSE]
      exal <- row$likelihood_family == "exAL"
      row$chain_id <- chain
      row$chain_seed <- as.integer(2026121000L + i * 100000L + chain * 1000L)
      row$chain_start_seed <- as.integer(2026122000L + i * 100000L + chain * 1000L)
      row$n_iter <- if (exal) contract$exal_n_iter else contract$al_n_iter
      row$burn <- if (exal) contract$exal_burn else contract$al_burn
      row$thin <- contract$thin
      row$n_keep <- as.integer((row$n_iter - row$burn) / row$thin)
      row$tau_seed_stride <- 1009L
      row$inference_method_id <- if (exal) contract$exal_method else "AL_MCMC"
      row
    }))
  }))
  workers$worker_id <- seq_len(nrow(workers))
  if (nrow(cells) != 4L || nrow(workers) != 12L || anyDuplicated(workers$chain_seed) ||
      any(workers$likelihood_family == "exAL" &
        workers$inference_method_id != contract$exal_method)) {
    stop("Final MCMC plan is malformed.", call. = FALSE)
  }
  final <- app_joint_ptoa_final_root(root)
  cells_path <- app_write_csv(cells, file.path(final, "model_cells.csv"))
  plan_path <- app_joint_ptoa_freeze_plan(root, "final_mcmc", workers)
  summary_path <- app_write_csv(summary, file.path(final, "vb_summary.csv"))
  readiness <- data.frame(status = "FINAL_VB_COMPLETE_MCMC_READY_NOT_LAUNCHED",
    vb_components = nrow(summary), model_cells = nrow(cells),
    mcmc_workers = nrow(workers), stringsAsFactors = FALSE)
  readiness_path <- app_write_csv(readiness, file.path(final, "mcmc_readiness.csv"))
  manifest <- app_joint_shared_write_manifest(final, c(cells = cells_path,
    plan = plan_path, plan_hash = paste0(plan_path, ".sha256"),
    vb_summary = summary_path, readiness = readiness_path),
    filename = "vb_finalization_manifest.csv")
  app_joint_ptoa_verify_manifest(final, basename(manifest))
  readiness
}

app_joint_ptoa_target_contract <- function(row, packet, design) {
  profile <- packet$prior_profile[order(packet$prior_profile$tau), , drop = FALSE]
  arm <- packet$joint_prior_by_family[
    packet$joint_prior_by_family$likelihood_family == row$likelihood_family[[1L]],
    , drop = FALSE]
  joint <- row$fit_structure[[1L]] == "joint"
  fields <- data.frame(field = c("contract_version", "scenario_id", "candidate_id",
    "model_id", "likelihood_id", "fit_structure", "design_fingerprint",
    "quantile_grid", "level_tau0", "level_zeta2", "joint_arm_id",
    "anchor_tau0", "innovation_tau0", "anchor_zeta2", "innovation_zeta2",
    "a_sigma", "b_sigma", "sigma_support", "coefficient_hierarchy",
    "ordered_intercepts", "exal_method"), value = c(
      "joint_qdesn_ptoa_final_target_v1", row$scenario_id[[1L]],
      row$candidate_id[[1L]], row$model_id[[1L]], row$likelihood_family[[1L]],
      row$fit_structure[[1L]], design$posterior_data_design_fingerprint,
      paste(format(design$tau, digits = 17), collapse = ";"),
      paste(format(profile$rhs_tau0, digits = 17, scientific = TRUE), collapse = ";"),
      paste(format(profile$rhs_zeta2, digits = 17, scientific = TRUE), collapse = ";"),
      if (joint) arm$arm_id[[1L]] else "NA",
      if (joint) format(arm$anchor_tau0[[1L]], digits = 17, scientific = TRUE) else "NA",
      if (joint) format(arm$innovation_tau0[[1L]], digits = 17, scientific = TRUE) else "NA",
      if (joint) format(arm$anchor_zeta2[[1L]], digits = 17, scientific = TRUE) else "NA",
      if (joint) format(arm$innovation_zeta2[[1L]], digits = 17, scientific = TRUE) else "NA",
      "2", "1", "(0,Inf)",
      if (joint) "first_quantile_anchor_adjacent_differences" else
        "independent_quantile_specific_rhs", tolower(as.character(joint)),
      if (row$likelihood_family[[1L]] == "exAL")
        app_joint_ptoa_read_contract()$exal_method else "NA"),
    stringsAsFactors = FALSE)
  canonical <- paste(paste(fields$field, fields$value, sep = "="), collapse = "\n")
  list(fields = fields, hash = app_joint_qvp_sha256_text(canonical))
}

app_joint_ptoa_sampler_contract <- function(row) {
  fields <- data.frame(field = c("contract_version", "model_id", "likelihood_family",
    "fit_structure", "inference_method_id", "scale_update_id", "n_iter", "burn",
    "thin", "sigma_support", "precision_repair", "tau_seed_stride"), value = c(
      "joint_qdesn_ptoa_final_sampler_v1", row$model_id[[1L]],
      row$likelihood_family[[1L]], row$fit_structure[[1L]],
      row$inference_method_id[[1L]],
      if (row$likelihood_family[[1L]] == "exAL")
        "exact_M0_v_collapsed_scale_shape" else "direct_inverse_gamma_unbounded_v1",
      row$n_iter[[1L]], row$burn[[1L]], row$thin[[1L]], "(0,Inf)", "true",
      if (row$fit_structure[[1L]] == "independent")
        row$tau_seed_stride[[1L]] else "NA"), stringsAsFactors = FALSE)
  canonical <- paste(paste(fields$field, fields$value, sep = "="), collapse = "\n")
  list(fields = fields, hash = app_joint_qvp_sha256_text(canonical))
}

app_joint_ptoa_mcmc_fit <- function(row, packet, design, init, contract) {
  controls <- app_joint_swq_controls(app_joint_sw_read_contract())
  profile <- packet$prior_profile[order(packet$prior_profile$tau), , drop = FALSE]
  normals <- packet$normal_by_tau
  alpha_mean <- vapply(seq_along(design$tau), function(k)
    normals[[k]]$initializer$alpha_mean[[k]], numeric(1L))
  alpha_sd <- vapply(normals, function(x) x$initializer$alpha_prior_sd, numeric(1L))
  common <- list(y = design$y[design$train_local],
    Z = design$Z[design$train_local, , drop = FALSE], tau = design$tau,
    n_iter = as.integer(row$n_iter[[1L]]), burn = as.integer(row$burn[[1L]]),
    thin = as.integer(row$thin[[1L]]), seed = as.integer(row$chain_seed[[1L]]),
    kappa = 1, a_sigma = controls$a_sigma, b_sigma = controls$b_sigma,
    alpha_prior_mean = alpha_mean, alpha_prior_sd = alpha_sd,
    alpha_min_spacing = if (row$fit_structure[[1L]] == "joint")
      controls$alpha_min_spacing else 0, max_dense_dim = 0L,
    sigma_bounds = c(0, Inf), init = init)
  common <- c(common, app_joint_article_mcmc_precision_repair_controls())
  exal <- row$likelihood_family[[1L]] == "exAL"
  joint <- row$fit_structure[[1L]] == "joint"
  if (joint) {
    arm <- packet$joint_prior_by_family[
      packet$joint_prior_by_family$likelihood_family == row$likelihood_family[[1L]],
      , drop = FALSE]
    common$tau0 <- arm$innovation_tau0[[1L]]
    common$zeta2 <- arm$innovation_zeta2[[1L]]
    common$anchor_tau0 <- arm$anchor_tau0[[1L]]
    common$innovation_tau0 <- arm$innovation_tau0[[1L]]
    common$anchor_zeta2 <- arm$anchor_zeta2[[1L]]
    common$innovation_zeta2 <- arm$innovation_zeta2[[1L]]
    common$slab_fixed <- TRUE
    if (exal) {
      common$gamma_init <- init$gamma_mean
      common$gamma_slice_width <- 1
      common$gamma_slice_max_steps <- 100L
      return(do.call(app_joint_exqdesn_fit_mcmc_dispatch,
        c(list(method_id = contract$exal_method), common)))
    }
    return(do.call(app_joint_qvp_fit_al_mcmc_tiny, common))
  }
  fits <- lapply(seq_along(design$tau), function(k) {
    one <- common
    one$tau <- design$tau[[k]]
    one$seed <- as.integer(row$chain_seed[[1L]] + k * row$tau_seed_stride[[1L]])
    one$tau0 <- profile$rhs_tau0[[k]]
    one$zeta2 <- profile$rhs_zeta2[[k]]
    one$slab_fixed <- TRUE
    one$alpha_prior_mean <- alpha_mean[[k]]
    one$alpha_prior_sd <- alpha_sd[[k]]
    one$alpha_min_spacing <- 0
    one$init <- init$fits[[k]]
    if (exal) {
      one$gamma_init <- init$fits[[k]]$gamma_mean
      one$gamma_slice_width <- 1
      one$gamma_slice_max_steps <- 100L
      return(do.call(app_joint_exqdesn_fit_mcmc_dispatch,
        c(list(method_id = contract$exal_method), one)))
    }
    do.call(app_joint_qvp_fit_al_mcmc_tiny, one)
  })
  app_joint_qdesn_phase122_combine_independent_chain(fits,
    design$Z[design$train_local, , drop = FALSE], design$tau,
    row$chain_id[[1L]], row$chain_seed[[1L]])
}

app_joint_ptoa_run_final_mcmc <- function(root, worker_id) {
  root <- normalizePath(root, mustWork = TRUE)
  app_joint_ptoa_verify_plan(root, "final_mcmc")
  plan <- app_read_csv(file.path(app_joint_ptoa_final_root(root), "mcmc_plan.csv"))
  row <- plan[plan$worker_id == as.integer(worker_id), , drop = FALSE]
  if (nrow(row) != 1L) stop("Final MCMC worker is not unique.", call. = FALSE)
  out <- app_joint_ptoa_worker_dir(root, "final_mcmc", worker_id)
  if (file.exists(file.path(out, "DONE"))) return(invisible(out))
  tmp <- paste0(out, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE); app_ensure_dir(tmp)
  started <- Sys.time()
  final <- app_joint_ptoa_final_root(root)
  context <- readRDS(file.path(final, "context.rds"))
  packet <- readRDS(file.path(app_joint_ptoa_worker_dir(root, "final_vb", 1L),
    "vb_packet.rds"))
  init <- app_joint_swcf_packet_init(packet, row$model_id[[1L]])
  init <- app_joint_article_overdispersed_start(init, row, context$design$tau)
  contract <- app_joint_ptoa_read_contract(file.path(root, "frozen_contract.csv"))
  target <- app_joint_ptoa_target_contract(row, packet, context$design)
  sampler <- app_joint_ptoa_sampler_contract(row)
  captured <- tryCatch(app_joint_sw_capture_warnings(function()
    app_joint_ptoa_mcmc_fit(row, packet, context$design, init, contract)),
    error = identity)
  if (inherits(captured, "error")) {
    app_ensure_dir(out); writeLines(conditionMessage(captured), file.path(out, "failure.txt"))
    writeLines("failed", file.path(out, "FAILED")); unlink(tmp, recursive = TRUE, force = TRUE)
    stop(conditionMessage(captured), call. = FALSE)
  }
  fit <- captured$value
  draws <- app_joint_article_draw_frame(fit)
  observed_method <- fit$inference_method_id %||% row$inference_method_id[[1L]]
  if (nrow(draws) != row$n_keep[[1L]] ||
      any(!is.finite(as.matrix(draws[, -1L, drop = FALSE]))) ||
      (row$likelihood_family[[1L]] == "exAL" &&
        observed_method != contract$exal_method)) {
    stop("Final MCMC retained-draw or kernel gate failed.", call. = FALSE)
  }
  fit_q <- app_joint_qdesn_predict_fit(fit,
    context$design$Z[context$design$train_local, , drop = FALSE], context$design$tau)
  crossing <- app_joint_qdesn_apply_monotone_contract(fit_q, context$design$tau)
  summary <- cbind(row, data.frame(retained_draws = nrow(draws), finite_draws = TRUE,
    inference_method_id = observed_method,
    complete_posterior_target_sha256 = target$hash,
    effective_sampler_control_sha256 = sampler$hash,
    sigma_support = "(0,Inf)",
    sigma_update_id = fit$sigma_update_id %||%
      if (row$likelihood_family[[1L]] == "exAL")
        "exact_M0_v_collapsed_scale_shape" else "direct_inverse_gamma_unbounded_v1",
    fit_raw_crossing_pairs = sum(crossing$raw_crossing$n_crossing_pairs),
    fit_contract_crossing_pairs = sum(crossing$contract_crossing$n_crossing_pairs),
    precision_repair_count = as.integer(fit$precision_repair_count %||% 0L),
    warning_count = length(captured$warnings),
    runtime_seconds = as.numeric(difftime(Sys.time(), started, units = "secs")),
    stringsAsFactors = FALSE))
  warnings <- data.frame(warning_index = seq_along(captured$warnings),
    warning_message = as.character(captured$warnings), stringsAsFactors = FALSE)
  precision <- fit$precision_repair_diagnostics %||% data.frame()
  app_joint_ptoa_seal_worker(tmp, out, c(
    draws = app_joint_article_write_gzip_csv(draws,
      file.path(tmp, "posterior_draws.csv.gz")),
    summary = app_write_csv(summary, file.path(tmp, "summary.csv")),
    target = app_write_csv(target$fields,
      file.path(tmp, "complete_posterior_target_contract.csv")),
    sampler = app_write_csv(sampler$fields,
      file.path(tmp, "effective_sampler_control_contract.csv")),
    warnings = app_write_csv(warnings, file.path(tmp, "warnings.csv")),
    precision = app_write_csv(precision,
      file.path(tmp, "precision_repair_diagnostics.csv"))))
}

app_joint_ptoa_finalize_final_mcmc <- function(root) {
  root <- normalizePath(root, mustWork = TRUE)
  contract <- app_joint_ptoa_read_contract(file.path(root, "frozen_contract.csv"))
  summaries <- app_joint_ptoa_collect(root, "final_mcmc")
  if (nrow(summaries) != 12L || any(!summaries$finite_draws) ||
      any(summaries$fit_contract_crossing_pairs != 0L) ||
      any(summaries$sigma_support != "(0,Inf)") ||
      any(summaries$likelihood_family == "exAL" &
        summaries$inference_method_id != contract$exal_method)) {
    stop("Final MCMC scientific gate failed.", call. = FALSE)
  }
  groups <- split(summaries, summaries$cell_id)
  identity <- app_bind_rows_fill(lapply(groups, function(x) {
    if (nrow(x) != contract$chains || anyDuplicated(x$chain_id) ||
        length(unique(x$complete_posterior_target_sha256)) != 1L ||
        length(unique(x$effective_sampler_control_sha256)) != 1L) {
      stop("Incompatible final MCMC chains cannot be combined.", call. = FALSE)
    }
    data.frame(cell_id = x$cell_id[[1L]], model_id = x$model_id[[1L]],
      chains = nrow(x), complete_posterior_target_sha256 =
        x$complete_posterior_target_sha256[[1L]],
      effective_sampler_control_sha256 =
        x$effective_sampler_control_sha256[[1L]], stringsAsFactors = FALSE)
  }))
  cells <- app_read_csv(file.path(app_joint_ptoa_final_root(root), "model_cells.csv"))
  score <- app_bind_rows_fill(lapply(seq_len(nrow(cells)), function(i) {
    app_bind_rows_fill(lapply(c("vb", "mcmc"), function(method) {
      row <- cells[i, , drop = FALSE]
      row$inference_method <- method
      row$draw_seed <- as.integer(2026123000L + if (method == "mcmc") 100000L else 0L)
      row$uniform_seed <- as.integer(2026124000L + if (method == "mcmc") 100000L else 0L)
      row$product_seed <- contract$product_seed
      row
    }))
  }))
  score$worker_id <- seq_len(nrow(score))
  if (nrow(score) != 8L || anyDuplicated(score[, c("model_id", "inference_method")])) {
    stop("Final score plan is malformed.", call. = FALSE)
  }
  final <- app_joint_ptoa_final_root(root)
  plan_path <- app_joint_ptoa_freeze_plan(root, "final_score", score)
  summary_path <- app_write_csv(summaries, file.path(final, "mcmc_summary.csv"))
  identity_path <- app_write_csv(identity, file.path(final, "chain_identity_audit.csv"))
  readiness <- data.frame(status = "FINAL_MCMC_COMPLETE_SCORE_READY_NOT_LAUNCHED",
    mcmc_workers = nrow(summaries), compatible_cells = nrow(identity),
    score_workers = nrow(score), stringsAsFactors = FALSE)
  readiness_path <- app_write_csv(readiness, file.path(final, "score_readiness.csv"))
  manifest <- app_joint_shared_write_manifest(final, c(plan = plan_path,
    plan_hash = paste0(plan_path, ".sha256"), mcmc = summary_path,
    identity = identity_path, readiness = readiness_path),
    filename = "mcmc_finalization_manifest.csv")
  app_joint_ptoa_verify_manifest(final, basename(manifest))
  readiness
}

app_joint_ptoa_vb_draws <- function(packet, model_id, contract, seed) {
  app_joint_swscore_vb_draws(packet, model_id, contract$posterior_draws, seed)
}

app_joint_ptoa_mcmc_draws <- function(root, row, contract) {
  plan <- app_read_csv(file.path(app_joint_ptoa_final_root(root), "mcmc_plan.csv"))
  jobs <- plan[plan$cell_id == row$cell_id[[1L]], , drop = FALSE]
  jobs <- jobs[order(jobs$chain_id), , drop = FALSE]
  if (nrow(jobs) != contract$chains) stop("Final score lacks complete chains.", call. = FALSE)
  per_chain <- contract$posterior_draws %/% contract$chains
  blocks <- lapply(seq_len(nrow(jobs)), function(i) {
    worker <- app_joint_ptoa_worker_dir(root, "final_mcmc", jobs$worker_id[[i]])
    app_joint_ptoa_verify_manifest(worker, "artifact_manifest.csv")
    draws <- app_read_csv(file.path(worker, "posterior_draws.csv.gz"))
    selected <- app_joint_qdesn_postscore_even_indices(nrow(draws), per_chain)
    beta <- app_joint_recursive_select_block(draws, "beta")[selected, , drop = FALSE]
    alpha <- app_joint_recursive_select_block(draws, "alpha")[selected, , drop = FALSE]
    if (row$fit_structure[[1L]] == "independent") {
      context <- readRDS(file.path(app_joint_ptoa_final_root(root), "context.rds"))
      coupled <- app_joint_recursive_couple_independent(beta, alpha,
        ncol(context$design$Z), row$product_seed[[1L]] + 1009L * i)
      beta <- coupled$beta; alpha <- coupled$alpha
    }
    list(beta = beta, alpha = alpha,
      chain_id = rep(jobs$chain_id[[i]], nrow(beta)),
      source_draw_index = selected)
  })
  list(beta = do.call(rbind, lapply(blocks, `[[`, "beta")),
    alpha = do.call(rbind, lapply(blocks, `[[`, "alpha")),
    chain_id = unlist(lapply(blocks, `[[`, "chain_id"), use.names = FALSE),
    source_draw_index = unlist(lapply(blocks, `[[`, "source_draw_index"),
      use.names = FALSE))
}

app_joint_ptoa_fit_draw_metrics <- function(design, beta, alpha, tau) {
  p <- ncol(design$Z); K <- length(tau); n <- nrow(beta)
  rows <- lapply(seq_len(n), function(s) {
    q <- matrix(NA_real_, nrow = length(design$train_local), ncol = K)
    for (k in seq_len(K)) {
      cols <- ((k - 1L) * p + 1L):(k * p)
      q[, k] <- as.numeric(design$Z[design$train_local, , drop = FALSE] %*%
        beta[s, cols]) + alpha[s, k]
    }
    contracted <- app_joint_qdesn_apply_monotone_contract(q, tau)
    error <- contracted$qhat_contract -
      design$true_q[design$train_local, , drop = FALSE]
    data.frame(draw_index = s, fit_mae = mean(abs(error)),
      fit_rmse = sqrt(mean(error^2)),
      fit_raw_crossing_pairs = sum(contracted$raw_crossing$n_crossing_pairs),
      fit_contract_crossing_pairs =
        sum(contracted$contract_crossing$n_crossing_pairs),
      stringsAsFactors = FALSE)
  })
  app_bind_rows_fill(rows)
}

app_joint_ptoa_run_final_score <- function(root, worker_id) {
  root <- normalizePath(root, mustWork = TRUE)
  app_joint_ptoa_verify_plan(root, "final_score")
  plan <- app_read_csv(file.path(app_joint_ptoa_final_root(root), "score_plan.csv"))
  row <- plan[plan$worker_id == as.integer(worker_id), , drop = FALSE]
  if (nrow(row) != 1L) stop("Final score worker is not unique.", call. = FALSE)
  out <- app_joint_ptoa_worker_dir(root, "final_score", worker_id)
  if (file.exists(file.path(out, "DONE"))) return(invisible(out))
  tmp <- paste0(out, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE); app_ensure_dir(tmp)
  contract <- app_joint_ptoa_read_contract(file.path(root, "frozen_contract.csv"))
  context <- readRDS(file.path(app_joint_ptoa_final_root(root), "context.rds"))
  packet <- readRDS(file.path(app_joint_ptoa_worker_dir(root, "final_vb", 1L),
    "vb_packet.rds"))
  draws <- if (row$inference_method[[1L]] == "vb") {
    app_joint_ptoa_vb_draws(packet, row$model_id[[1L]], contract,
      row$draw_seed[[1L]])
  } else app_joint_ptoa_mcmc_draws(root, row, contract)
  if (nrow(draws$beta) != contract$posterior_draws ||
      nrow(draws$alpha) != contract$posterior_draws) {
    stop("Final posterior draw count is wrong.", call. = FALSE)
  }
  set.seed(row$uniform_seed[[1L]])
  uniforms <- matrix(runif(contract$posterior_particles * contract$final_score_rows),
    nrow = contract$posterior_particles)
  report_uniforms <- (seq_len(contract$final_report_uniforms) - .5) /
    contract$final_report_uniforms
  forecast <- app_joint_qmix_particle_forecast(context$design, context$fixture,
    context$candidate, draws$beta, draws$alpha, uniforms, contract$inner_paths,
    contract$tail_rule, report_uniforms, contract$tail_cap_multiplier)
  score_draws <- app_joint_qmix_posterior_score_draws(forecast$posterior_q,
    context$oracle, contract$tau, contract$weights)
  score_draws$chain_id <- draws$chain_id
  score_draws$source_draw_index <- draws$source_draw_index
  canonical <- app_joint_qmix_action_metrics(forecast$canonical_q,
    context$oracle, contract$tau, contract$weights)
  summary <- app_joint_qmixpc_score_summary(score_draws,
    "posterior_predictive_mixture")
  names(canonical) <- paste0("canonical_", names(canonical))
  summary <- cbind(summary, canonical)
  fit_draws <- app_joint_ptoa_fit_draw_metrics(context$design, draws$beta,
    draws$alpha, contract$tau)
  fit_quantiles <- stats::quantile(fit_draws$fit_mae, c(.025, .5, .975),
    names = FALSE)
  summary$posterior_fit_mae_mean <- mean(fit_draws$fit_mae)
  summary$posterior_fit_mae_median <- fit_quantiles[[2L]]
  summary$posterior_fit_mae_q025 <- fit_quantiles[[1L]]
  summary$posterior_fit_mae_q975 <- fit_quantiles[[3L]]
  summary$posterior_fit_rmse_mean <- mean(fit_draws$fit_rmse)
  summary$fit_raw_crossing_pairs_mean <- mean(fit_draws$fit_raw_crossing_pairs)
  summary$fit_contract_crossing_pairs_max <- max(fit_draws$fit_contract_crossing_pairs)
  summary$worker_id <- worker_id
  summary$scenario_id <- row$scenario_id
  summary$candidate_id <- row$candidate_id
  summary$model_id <- row$model_id
  summary$fit_structure <- row$fit_structure
  summary$likelihood_family <- row$likelihood_family
  summary$arm_id <- row$arm_id
  summary$inference_method <- row$inference_method
  summary$draw_coupling <- if (row$fit_structure[[1L]] == "joint")
    "native_joint_rows" else "frozen_product_posterior_per_tau"
  summary$score_rank_rhat <- NA_real_
  summary$quantile_functional_max_rhat <- NA_real_
  functionals <- data.frame(policy = character(), forecast_row = integer(),
    tau = numeric(), rank_rhat = numeric(), folded_rhat = numeric(),
    stringsAsFactors = FALSE)
  if (row$inference_method[[1L]] == "mcmc") {
    score_matrix <- do.call(cbind, lapply(sort(unique(draws$chain_id)), function(chain)
      score_draws$origin_marginal_dgp_integrated_acrps[draws$chain_id == chain]))
    summary$score_rank_rhat <-
      app_joint_exqdesn_modern_diagnostics(score_matrix)$rank_rhat
    functionals <- app_joint_qmixpc_functional_diagnostics(forecast$posterior_q,
      draws$chain_id, contract$tau, "posterior_predictive_mixture")
    summary$quantile_functional_max_rhat <- max(functionals$rank_rhat,
      functionals$folded_rhat)
  }
  summary$scalar_mixing_hard_gate <- FALSE
  summary$functional_review <- row$inference_method[[1L]] == "mcmc" &&
    (!is.finite(summary$score_rank_rhat) ||
      !is.finite(summary$quantile_functional_max_rhat) ||
      summary$score_rank_rhat > 1.25 ||
      summary$quantile_functional_max_rhat > 1.25)
  summary$tail_cap_count <- forecast$diagnostics$tail_cap_count
  summary$state_saturation_fraction <- forecast$diagnostics$state_saturation_fraction
  paths <- app_joint_qmixpc_long_paths(forecast$canonical_q, context,
    "posterior_predictive_mixture")
  paths$model_id <- row$model_id
  paths$inference_method <- row$inference_method
  write_gzip <- function(x, path) {
    con <- gzfile(path, "wt"); on.exit(close(con), add = TRUE)
    utils::write.csv(x, con, row.names = FALSE); path
  }
  app_joint_ptoa_seal_worker(tmp, out, c(
    summary = app_write_csv(summary, file.path(tmp, "summary.csv")),
    score_draws = write_gzip(score_draws, file.path(tmp, "score_draws.csv.gz")),
    fit_draws = write_gzip(fit_draws, file.path(tmp, "fit_draws.csv.gz")),
    paths = write_gzip(paths, file.path(tmp, "canonical_paths.csv.gz")),
    diagnostics = app_write_csv(forecast$diagnostics,
      file.path(tmp, "operator_diagnostics.csv")),
    functionals = app_write_csv(functionals,
      file.path(tmp, "quantile_functional_diagnostics.csv"))))
}

app_joint_ptoa_interval_overlap <- function(a_lo, a_hi, b_lo, b_hi) {
  as.numeric(a_lo) <= as.numeric(b_hi) && as.numeric(b_lo) <= as.numeric(a_hi)
}

app_joint_ptoa_finalize_final_score <- function(root) {
  root <- normalizePath(root, mustWork = TRUE)
  contract <- app_joint_ptoa_read_contract(file.path(root, "frozen_contract.csv"))
  scores <- app_joint_ptoa_collect(root, "final_score")
  required <- c("posterior_score_mean", "posterior_score_median",
    "posterior_score_lower", "posterior_score_upper",
    "canonical_origin_marginal_dgp_integrated_acrps", "posterior_fit_mae_mean")
  if (nrow(scores) != 8L || any(!is.finite(as.matrix(scores[, required]))) ||
      any(scores$canonical_contract_crossing_pairs != 0L) ||
      any(scores$fit_contract_crossing_pairs_max != 0L)) {
    stop("Final score functional gate failed.", call. = FALSE)
  }
  contrasts <- app_bind_rows_fill(lapply(c("vb", "mcmc"), function(method) {
    app_bind_rows_fill(lapply(contract$families, function(family) {
      x <- scores[scores$inference_method == method &
        scores$likelihood_family == family, , drop = FALSE]
      joint <- x[x$fit_structure == "joint", , drop = FALSE]
      independent <- x[x$fit_structure == "independent", , drop = FALSE]
      if (nrow(joint) != 1L || nrow(independent) != 1L) {
        stop("Final joint/independent contrast is incomplete.", call. = FALSE)
      }
      data.frame(inference_method = method, likelihood_family = family,
        joint_score_mean = joint$posterior_score_mean,
        independent_score_mean = independent$posterior_score_mean,
        joint_minus_independent = joint$posterior_score_mean -
          independent$posterior_score_mean,
        joint_canonical_score = joint$canonical_origin_marginal_dgp_integrated_acrps,
        independent_canonical_score =
          independent$canonical_origin_marginal_dgp_integrated_acrps,
        marginal_intervals_overlap = app_joint_ptoa_interval_overlap(
          joint$posterior_score_lower, joint$posterior_score_upper,
          independent$posterior_score_lower, independent$posterior_score_upper),
        interval_overlap_is_equivalence = FALSE, stringsAsFactors = FALSE)
    }))
  }))
  winners <- app_bind_rows_fill(lapply(c("vb", "mcmc"), function(method) {
    x <- scores[scores$inference_method == method, , drop = FALSE]
    x <- x[order(x$posterior_score_mean, x$model_id), , drop = FALSE]
    data.frame(inference_method = method, model_id = x$model_id[[1L]],
      posterior_score_mean = x$posterior_score_mean[[1L]],
      winner_is_descriptive = TRUE, stringsAsFactors = FALSE)
  }))
  final <- app_joint_ptoa_final_root(root)
  decision <- data.frame(
    status = "PERSISTENT_TAIL_OPERATOR_ALIGNED_PACKET_COMPLETE_READY_FOR_CROSS_SCENARIO_AUDIT",
    scenario_id = contract$scenario_id, score_rows = nrow(scores),
    mcmc_cells = sum(scores$inference_method == "mcmc"),
    functional_review_cells = sum(app_as_bool_vec(scores$functional_review)),
    contract_crossings = sum(scores$canonical_contract_crossing_pairs),
    article_authority_changed = FALSE, article_assets_modified = FALSE,
    automatic_article_promotion = FALSE, stringsAsFactors = FALSE)
  files <- c(scores = app_write_csv(scores, file.path(final, "final_score_summary.csv")),
    contrasts = app_write_csv(contrasts, file.path(final,
      "joint_independent_contrasts.csv")),
    winners = app_write_csv(winners, file.path(final, "descriptive_winners.csv")),
    decision = app_write_csv(decision, file.path(final, "final_decision.csv")))
  manifest <- app_joint_shared_write_manifest(final, files,
    filename = "score_finalization_manifest.csv")
  app_joint_ptoa_verify_manifest(final, basename(manifest))
  writeLines(decision$status, file.path(final, "FINAL_STATUS.txt"))
  app_joint_ptoa_transfer_inventory(root)
  decision
}

app_joint_ptoa_check <- function(root = app_joint_ptoa_default_root()) {
  root <- normalizePath(root, mustWork = TRUE)
  stages <- c("architecture_context", "architecture_score", "prior_score",
    "final_vb", "final_mcmc", "final_score")
  health <- app_bind_rows_fill(lapply(stages, function(stage)
    app_joint_ptoa_health(root, stage)))
  selection <- if (file.exists(file.path(root, "selection_decision.csv"))) {
    app_read_csv(file.path(root, "selection_decision.csv"))$status[[1L]]
  } else "not_frozen"
  final <- if (file.exists(file.path(app_joint_ptoa_final_root(root),
      "final_decision.csv"))) {
    app_read_csv(file.path(app_joint_ptoa_final_root(root),
      "final_decision.csv"))$status[[1L]]
  } else "not_complete"
  list(health = health, selection_status = selection, final_status = final)
}
