app_tt500_final_design <- function(info, spec, p, generated = FALSE) {
  registry <- app_joint_mq_tt500_dgp_row(app_joint_sw_derived_dgp_registry(registry = info))
  registry$seed <- if (generated) info$selector_seed_base + 884401L else info$article_seed
  registry$seed_role <- if (generated) "tt500_final_generated_only" else "tt500_fit_projection"
  full <- app_joint_qdesn_fixture_from_registry_row(registry)
  full$registry_row <- registry
  # Only the trusted fixture preparer can materialize the canonical DGP.
  # The fitting kernel receives no outcome, feature or truth beyond cutoff.
  keep <- full$detailed_split$full_time_index %in% c(p$base$washout, p$base$fit)
  view <- list(scenario_id = full$scenario_id, tau = full$tau, registry_row = registry,
    detailed_split = full$detailed_split[keep, , drop = FALSE], y = full$y[keep],
    y_history = full$y[seq_len(max(p$base$fit))],
    true_q = full$true_q[keep, , drop = FALSE])
  design <- app_joint_pure_build_design(view, spec, p$base, selector = FALSE)
  tr <- design$train_local
  stopifnot(identical(design$row_meta$full_time_index[tr], p$base$fit),
    length(tr) == 500L, max(design$row_meta$full_time_index) == max(p$base$fit),
    !length(design$calibration_local), design$diagnostic$protected_rows_loaded == 0L)
  hash <- function(object) {
    file <- tempfile("tt500_design_")
    on.exit(unlink(file))
    saveRDS(object, file, version = 3L, compress = FALSE)
    app_joint_fc_sha256(file)
  }
  design$posterior_data_design_fingerprint <- hash(list(size = "T500",
    time = p$base$fit, tau = design$tau, y = design$y[tr], Z = design$Z[tr, , drop = FALSE]))
  design$design_fingerprint <- hash(list(architecture = spec$architecture_signature,
    posterior_data = design$posterior_data_design_fingerprint, scaling = design$scale_params,
    center = design$state_center, scale = design$state_scale))
  design
}

app_tt500_final_vb <- function(design, spec, p, smoke = FALSE) {
  stopifnot(length(design$train_local) == 500L, !length(design$forecast_map),
    !length(design$score_local), all(design$row_meta$full_time_index <= 11000L),
    design$diagnostic$protected_rows_loaded == 0L, nrow(spec) == 1L,
    is.finite(spec$normal_rhs_tau0) && spec$normal_rhs_tau0 > 0,
    is.finite(spec$quantile_rhs_tau0) && spec$quantile_rhs_tau0 > 0)
  fixed <- !is.na(spec$rhs_zeta2_fixed)
  stopifnot(!fixed || (is.finite(spec$rhs_zeta2_fixed) && spec$rhs_zeta2_fixed > 0))
  spec$s1_model_id <- paste(spec$candidate_id, spec$multiplier, sep = "_")
  contract <- list(tau = p$science$tau, normal_tau0 = spec$normal_rhs_tau0,
    quantile_tau0 = spec$quantile_rhs_tau0, slab_mode = if (fixed) "fixed" else "learned",
    zeta2_fixed = spec$rhs_zeta2_fixed,
    prior_translation = "selected_scale_and_slab_anchor_adjacent_v1",
    vb_max_iter = if (smoke) 3L else 500L, vb_min_iter = if (smoke) 1L else 50L,
    vb_tolerance = 1e-3, rhs_vb_inner = 10L, alpha_sd_multiplier = 4,
    a_sigma = 2, b_sigma = 1, exal_vb_method = "VB1_structured_v",
    quadrature_nodes = if (smoke) c(4L, 8L) else c(4L, 8L, 12L),
    quadrature_tolerance = 1e-5)
  priors <- app_joint_normal_fvb_prior_map(spec, contract)
  # Adapt via the numerical reader's existing file interface. Its base
  # contract supplies estimator constants; actual rows come from design.
  work <- tempfile("tt500_vb_inputs_")
  dir.create(work, mode = "0700")
  on.exit(unlink(work, recursive = TRUE))
  final <- app_joint_normal_fvb_final_root(work)
  app_write_csv(spec, file.path(final, "selected_spec.csv"))
  app_write_csv(priors, file.path(final, "joint_prior_translation.csv"))
  app_write_csv(p$base$table, file.path(work, "stronger_window_base_contract.csv"))
  saveRDS(design, file.path(final, "design.rds"), compress = FALSE)
  result <- app_joint_normal_fvb_fit_packet(work, work, contract)
  stopifnot(setequal(names(result$full), p$science$final_models),
    all(vapply(result$full, app_joint_normal_fvb_finite, logical(1))))
  result$fit_only <- app_joint_normal_final_fit_only_design(design)
  result$vb_contract <- contract
  result
}

app_tt500_final_mcmc_contract <- function(vb) {
  normal <- vb$packet$normal$initializer
  list(tau0 = vb$vb_contract$quantile_tau0, zeta2 = normal$zeta2,
    slab_fixed = normal$slab_fixed, a_sigma = vb$vb_contract$a_sigma,
    b_sigma = vb$vb_contract$b_sigma,
    prior_translation = vb$vb_contract$prior_translation, a_zeta = 2, b_zeta = 1,
    al_sigma_support = "(0,Inf)", exal_method = "M0_v_collapsed_support_logit")
}

app_tt500_final_bind_score <- function(fixture, spec, p, fit_design, oracle) {
  keys <- app_joint_mq_window_map(p$base$protected)
  stopifnot(identical(app_joint_review_map(oracle$forecast_map), app_joint_review_map(keys)),
    identical(as.numeric(oracle$observed_y), fixture$y[keys$full_time_index]),
    identical(oracle$scenario_id, fit_design$scenario_id),
    identical(as.numeric(oracle$tau), p$science$tau),
    app_joint_review_equal(oracle$weights, p$science$weights, 1e-13))
  d <- app_joint_mq_tt500_score_design(fixture, spec, p$base, keys)
  tr <- d$train_local
  ft <- fit_design$train_local
  for (name in c("scale_params", "state_center", "state_scale", "reservoir")) {
    stopifnot(identical(d[[name]], fit_design[[name]]))
  }
  stopifnot(identical(d$X[tr, , drop = FALSE], fit_design$X[ft, , drop = FALSE]),
    identical(d$Z[tr, , drop = FALSE], fit_design$Z[ft, , drop = FALSE]),
    identical(d$y[tr], fit_design$y[ft]),
    identical(d$true_q[tr, , drop = FALSE], fit_design$true_q[ft, , drop = FALSE]))
  d
}
