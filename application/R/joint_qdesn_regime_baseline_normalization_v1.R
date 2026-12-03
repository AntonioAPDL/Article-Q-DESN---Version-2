# Score-only arm-B normalization for the frozen regime-shift comparison.

app_joint_regime_baseline_contract_path <- function(control_root = app_path()) {
  file.path(control_root, "application", "config",
    "joint_qdesn_regime_baseline_normalization_v1.csv")
}

app_joint_regime_baseline_require <- function(ok, message) {
  if (!isTRUE(ok)) stop(paste("JOINT_REGIME_BASELINE:", message), call. = FALSE)
}

app_joint_regime_baseline_read_contract <- function(control_root = app_path()) {
  path <- app_joint_regime_baseline_contract_path(control_root)
  table <- app_read_csv(path)
  app_check_required_columns(table, c("section", "name", "value", "type",
    "description"), "regime baseline-normalization contract")
  app_joint_regime_baseline_require(!anyDuplicated(table$name),
    "contract names must be unique")
  value <- function(name) {
    row <- table[table$name == name, , drop = FALSE]
    app_joint_regime_baseline_require(nrow(row) == 1L,
      sprintf("contract field '%s' is not unique", name))
    as.character(row$value[[1L]])
  }
  numvec <- function(name) as.numeric(strsplit(value(name), ";", fixed = TRUE)[[1L]])
  intvec <- function(name) as.integer(strsplit(value(name), ";", fixed = TRUE)[[1L]])
  charvec <- function(name) strsplit(value(name), ";", fixed = TRUE)[[1L]]
  bool <- function(name) identical(tolower(value(name)), "true")
  hash_names <- c(
    "historical_model_plan_sha256", "historical_vb_packet_sha256",
    "historical_design_sha256", "historical_fixture_sha256",
    "corrected_mcmc_plan_sha256", "corrected_mcmc_summary_sha256",
    "baseline_plan_sha256", "baseline_contract_sha256",
    "baseline_provenance_sha256", "s1_decision_sha256",
    "s1_aggregate_sha256", "s1_selected_spec_sha256", "arm_a_table_sha256",
    "backbone_table_sha256", "selected_score_plan_sha256",
    "selected_score_summary_sha256", "selected_score_manifest_sha256",
    "selected_oracle_manifest_sha256", "selected_oracle_bank_sha256",
    "selected_design_sha256", "selected_fixture_sha256",
    "selected_final_decision_sha256", "score_module_sha256",
    "score_contract_sha256")
  hashes <- stats::setNames(vapply(hash_names, value, character(1L)), hash_names)
  out <- list(
    path = path, table = table, version = value("contract_version"),
    run_tag = value("run_tag"), scenario_id = value("scenario_id"),
    historical_branch = value("historical_branch"),
    historical_head = value("historical_head"),
    corrected_branch = value("corrected_mcmc_branch"),
    corrected_head = value("corrected_mcmc_head"),
    campaign_branch = value("campaign_branch"),
    campaign_head = value("campaign_head"),
    selected_branch = value("selected_branch"),
    selected_head = value("selected_head"), hashes = hashes,
    historical_candidate_id = value("historical_candidate_id"),
    historical_architecture_signature = value("historical_architecture_signature"),
    model_ids = charvec("model_ids"), worker_ids = intvec("mcmc_worker_ids"),
    score_cells = as.integer(value("score_cells")),
    chains = as.integer(value("chains_per_cell")),
    tau = numvec("quantile_grid"), weights = numvec("trapezoidal_weights"),
    fit_rows = as.integer(value("fit_rows")),
    evaluation_rows = as.integer(value("evaluation_rows")),
    forecast_operator = value("forecast_operator"),
    posterior_draws = as.integer(value("posterior_draws")),
    inner_paths = as.integer(value("inner_paths_per_draw")),
    posterior_particles = as.integer(value("posterior_particles")),
    product_seed = as.integer(value("independent_product_posterior_seed")),
    contrast_coupling = value("contrast_coupling"),
    exal_method = value("exal_method"),
    exal_scale_update = value("exal_scale_update"),
    al_sigma_support = value("al_sigma_support"),
    al_scale_update = value("al_scale_update"),
    score_only = bool("score_only"), refit_allowed = bool("refit_allowed"),
    selection_reopened = bool("selection_reopened"),
    article_promotion = bool("automatic_article_promotion"),
    dense_grid_forbidden = bool("dense_grid_forbidden"),
    hostname = value("required_hostname"),
    maximum_workers = as.integer(value("maximum_physical_workers")),
    minimum_reserved = as.integer(value("minimum_reserved_physical_cores")),
    minimum_data_free_gib = as.numeric(value("minimum_data_free_gib")),
    minimum_memory_gib = as.numeric(value("minimum_available_memory_gib")),
    pinned_r_version = value("pinned_r_version"))
  heads <- c(out$historical_head, out$corrected_head, out$campaign_head,
    out$selected_head)
  valid <- identical(out$version, "joint_qdesn_regime_baseline_normalization_v1") &&
    identical(out$scenario_id, "regime_shift") &&
    all(grepl("^[0-9a-f]{40}$", heads)) &&
    all(grepl("^[0-9a-f]{64}$", hashes)) &&
    identical(out$model_ids, c("independent_qdesn_rhs", "joint_qdesn_rhs",
      "independent_exqdesn_rhs", "joint_exqdesn_rhs")) &&
    identical(out$worker_ids, 157:168) && out$score_cells == 8L &&
    out$chains == 3L && identical(out$tau, c(.05, .10, .25, .50, .75, .90, .95)) &&
    identical(out$weights, c(.025, .100, .200, .250, .200, .100, .025)) &&
    abs(sum(out$weights) - .9) < 1e-12 && out$fit_rows == 1300L &&
    out$evaluation_rows == 990L && out$posterior_draws == 126L &&
    out$inner_paths == 16L && out$posterior_particles == 2016L &&
    identical(out$forecast_operator, "posterior_predictive_mixture") &&
    identical(out$exal_method, "M0_v_collapsed_support_logit") &&
    identical(out$exal_scale_update, "exact_M0_v_collapsed_scale_shape") &&
    identical(out$al_sigma_support, "(0,Inf)") &&
    identical(out$al_scale_update, "direct_inverse_gamma_unbounded_v1") &&
    out$score_only && !out$refit_allowed && !out$selection_reopened &&
    !out$article_promotion && out$dense_grid_forbidden
  app_joint_regime_baseline_require(valid, "contract is malformed")
  out
}

app_joint_regime_baseline_git_state <- function(path) {
  path <- normalizePath(path, mustWork = TRUE)
  run <- function(args, allow_failure = FALSE) {
    out <- suppressWarnings(system2("git", c("-C", path, args), stdout = TRUE,
      stderr = TRUE))
    status <- attr(out, "status")
    status <- if (is.null(status)) 0L else as.integer(status)
    if (!allow_failure) app_joint_regime_baseline_require(status == 0L,
      paste("could not read Git state:", paste(args, collapse = " ")))
    list(out = trimws(as.character(out)), status = status)
  }
  root <- normalizePath(run(c("rev-parse", "--show-toplevel"))$out[[1L]],
    mustWork = TRUE)
  at_root <- function(args, allow_failure = FALSE) {
    old <- path; path <<- root; on.exit(path <<- old, add = TRUE)
    run(args, allow_failure)
  }
  upstream <- at_root(c("rev-parse", "--abbrev-ref", "@{upstream}"), TRUE)
  sync <- if (upstream$status == 0L) {
    at_root(c("rev-list", "--left-right", "--count",
      paste0(upstream$out[[1L]], "...HEAD")))$out[[1L]]
  } else ""
  list(root = root, head = at_root(c("rev-parse", "HEAD"))$out[[1L]],
    branch = at_root(c("branch", "--show-current"))$out[[1L]],
    dirty = length(at_root(c("status", "--porcelain", "--untracked-files=all"))$out) > 0L,
    upstream = if (upstream$status == 0L) upstream$out[[1L]] else "",
    synchronized = identical(sync, "0\t0"))
}

app_joint_regime_baseline_verify_git <- function(path, branch, head, label) {
  state <- app_joint_regime_baseline_git_state(path)
  app_joint_regime_baseline_require(identical(state$branch, branch) &&
    identical(state$head, head) && !state$dirty && state$synchronized,
    sprintf("%s branch, commit, cleanliness, or synchronization changed", label))
  state
}

app_joint_regime_baseline_source_paths <- function(historical_root,
    corrected_root, campaign_root, selected_root) {
  campaign_git <- app_joint_regime_baseline_git_state(campaign_root)$root
  list(
    historical = c(
      model_plan = file.path(historical_root, "model_cell_plan.csv"),
      vb_packet = file.path(historical_root, "vb_workers", "worker_0014",
        "vb_packet.rds"),
      design = file.path(historical_root, "vb_workers", "worker_0014", "design.rds"),
      fixture = file.path(historical_root, "fixtures", "07_regime_shift_article.rds")),
    corrected = c(
      mcmc_plan = file.path(corrected_root, "mcmc_worker_plan.csv"),
      mcmc_summary = file.path(corrected_root, "corrected_mcmc_worker_summary.csv")),
    campaign = c(
      baseline_plan = file.path(campaign_root, "baseline_normalization_plan.csv"),
      baseline_contract = file.path(campaign_root, "baseline_contract.csv"),
      baseline_provenance = file.path(campaign_root, "baseline_provenance_audit.csv"),
      s1_decision = file.path(campaign_root, "s1_decision.csv"),
      s1_aggregate = file.path(campaign_root, "s1_aggregate.csv"),
      s1_selected = file.path(campaign_root, "s1_selected_spec.csv"),
      arm_a = file.path(campaign_git, "tables",
        "joint_qdesn_pure_desn_v1_forecast_score_summary.csv"),
      backbone = file.path(campaign_git, "tables",
        "joint_qdesn_pure_desn_v2_selected_backbones.csv")),
    selected = c(
      score_plan = file.path(selected_root, "score_plan.csv"),
      score_summary = file.path(selected_root, "final_score_summary.csv"),
      score_manifest = file.path(selected_root, "score_final_manifest.csv"),
      oracle_manifest = file.path(selected_root, "oracle_final_manifest.csv"),
      oracle_bank = file.path(selected_root, "oracle_bank.rds"),
      design = file.path(selected_root, "design.rds"),
      fixture = file.path(selected_root, "article_fixture.rds"),
      final_decision = file.path(selected_root, "final_decision.csv")))
}

app_joint_regime_baseline_hash_audit <- function(paths, contract) {
  flat <- unlist(paths, use.names = TRUE)
  expected_names <- c(
    "historical.model_plan" = "historical_model_plan_sha256",
    "historical.vb_packet" = "historical_vb_packet_sha256",
    "historical.design" = "historical_design_sha256",
    "historical.fixture" = "historical_fixture_sha256",
    "corrected.mcmc_plan" = "corrected_mcmc_plan_sha256",
    "corrected.mcmc_summary" = "corrected_mcmc_summary_sha256",
    "campaign.baseline_plan" = "baseline_plan_sha256",
    "campaign.baseline_contract" = "baseline_contract_sha256",
    "campaign.baseline_provenance" = "baseline_provenance_sha256",
    "campaign.s1_decision" = "s1_decision_sha256",
    "campaign.s1_aggregate" = "s1_aggregate_sha256",
    "campaign.s1_selected" = "s1_selected_spec_sha256",
    "campaign.arm_a" = "arm_a_table_sha256",
    "campaign.backbone" = "backbone_table_sha256",
    "selected.score_plan" = "selected_score_plan_sha256",
    "selected.score_summary" = "selected_score_summary_sha256",
    "selected.score_manifest" = "selected_score_manifest_sha256",
    "selected.oracle_manifest" = "selected_oracle_manifest_sha256",
    "selected.oracle_bank" = "selected_oracle_bank_sha256",
    "selected.design" = "selected_design_sha256",
    "selected.fixture" = "selected_fixture_sha256",
    "selected.final_decision" = "selected_final_decision_sha256")
  app_joint_regime_baseline_require(all(file.exists(flat)) &&
    identical(names(flat), names(expected_names)), "source file inventory changed")
  observed <- unname(vapply(flat, app_sha256_file, character(1L)))
  expected <- unname(contract$hashes[unname(expected_names)])
  audit <- data.frame(source_id = names(flat), path = normalizePath(flat),
    expected_sha256 = expected, observed_sha256 = observed,
    verified = observed == expected, stringsAsFactors = FALSE)
  app_joint_regime_baseline_require(all(audit$verified),
    "one or more frozen source hashes changed")
  audit
}

app_joint_regime_baseline_equal_numeric <- function(a, b) {
  identical(dim(a), dim(b)) && length(a) == length(b) &&
    all(is.finite(as.numeric(a))) && all(is.finite(as.numeric(b))) &&
    max(abs(as.numeric(a) - as.numeric(b))) == 0
}

app_joint_regime_baseline_historical_spec <- function(model_plan, contract) {
  rows <- model_plan[model_plan$scenario_id == contract$scenario_id &
    model_plan$candidate_id == contract$historical_candidate_id &
    model_plan$specification_role == "new_geometry_parity", , drop = FALSE]
  app_joint_regime_baseline_require(nrow(rows) == 4L &&
    setequal(rows$model_id, contract$model_ids) &&
    length(unique(rows$architecture_signature)) == 1L &&
    unique(rows$architecture_signature) == contract$historical_architecture_signature,
    "historical model geometry no longer matches arm B")
  fields <- c("scenario_id", "candidate_id", "rhs_tau0", "D", "n", "n_tilde",
    "retained_state_budget", "width_shape", "response_lags", "exogenous_lags",
    "alpha", "rho", "pi_w", "pi_in", "input_scale", "candidate_role",
    "feature_contract", "design_class", "state_reduction",
    "recurrent_sparsity_mode", "reservoir_seed", "raw_inputs_in_readout",
    "full_states_all_layers", "source_rhs_tau0", "structural_signature",
    "architecture_signature", "execution_signature", "specification_role")
  spec <- unique(rows[, fields, drop = FALSE])
  app_joint_regime_baseline_require(nrow(spec) == 1L && spec$D == 2L &&
    spec$n == "16;8" && spec$response_lags == 10L &&
    abs(spec$rhs_tau0 - 1e-4) < 1e-15,
    "historical arm-B specification is not the frozen authority")
  spec
}

app_joint_regime_baseline_verify_workers <- function(corrected_root,
    plan, summary, contract) {
  plan <- plan[plan$worker_id %in% contract$worker_ids, , drop = FALSE]
  summary <- summary[summary$worker_id %in% contract$worker_ids, , drop = FALSE]
  app_joint_regime_baseline_require(nrow(plan) == 12L && nrow(summary) == 12L &&
    setequal(plan$worker_id, contract$worker_ids) &&
    setequal(summary$worker_id, contract$worker_ids) &&
    all(table(plan$model_id) == contract$chains) &&
    setequal(plan$model_id, contract$model_ids),
    "historical MCMC plan does not contain twelve required chains")
  receipts <- lapply(contract$worker_ids, function(worker_id) {
    directory <- file.path(corrected_root, "mcmc_workers",
      sprintf("worker_%04d", worker_id))
    app_joint_regime_final_verify_manifest(directory, "artifact_manifest.csv")
    app_joint_regime_baseline_require(file.exists(file.path(directory, "DONE")),
      sprintf("historical MCMC worker %d is incomplete", worker_id))
    worker <- app_read_csv(file.path(directory, "summary.csv"))
    draws <- app_read_csv(file.path(directory, "posterior_draws.csv.gz"))
    app_joint_regime_baseline_require(nrow(worker) == 1L &&
      worker$worker_id[[1L]] == worker_id &&
      all(is.finite(as.matrix(draws[, -1L, drop = FALSE]))),
      sprintf("historical MCMC worker %d is malformed", worker_id))
    data.frame(worker_id = worker_id,
      model_id = worker$model_id, chain_id = worker$chain_id,
      retained_draws = nrow(draws), finite_draws = worker$finite_draws,
      inference_method_id = worker$inference_method_id,
      sigma_support = worker$sigma_support, sigma_update_id = worker$sigma_update_id,
      complete_posterior_target_sha256 = worker$complete_posterior_target_sha256,
      effective_sampler_control_sha256 = worker$effective_sampler_control_sha256,
      fit_contract_crossing_pairs = worker$fit_contract_crossing_pairs,
      source_manifest_sha256 = app_sha256_file(file.path(directory,
        "artifact_manifest.csv")), stringsAsFactors = FALSE)
  })
  receipts <- app_bind_rows_fill(receipts)
  app_joint_regime_baseline_require(all(app_as_bool_vec(receipts$finite_draws)) &&
    all(receipts$fit_contract_crossing_pairs == 0L) &&
    all(receipts$sigma_support == contract$al_sigma_support),
    "historical MCMC hard gates failed")
  al <- receipts$model_id %in% c("independent_qdesn_rhs", "joint_qdesn_rhs")
  exal <- !al
  app_joint_regime_baseline_require(
    all(receipts$inference_method_id[al] == "AL_MCMC") &&
      all(receipts$sigma_update_id[al] == contract$al_scale_update) &&
      all(receipts$inference_method_id[exal] == contract$exal_method) &&
      all(receipts$sigma_update_id[exal] == contract$exal_scale_update),
    "historical AL or exAL kernel identity changed")
  for (model_id in contract$model_ids) {
    rows <- receipts[receipts$model_id == model_id, , drop = FALSE]
    app_joint_regime_baseline_require(nrow(rows) == contract$chains &&
      length(unique(rows$complete_posterior_target_sha256)) == 1L &&
      length(unique(rows$effective_sampler_control_sha256)) == 1L,
      sprintf("target or kernel mismatch for %s", model_id))
  }
  list(plan = plan[order(plan$worker_id), , drop = FALSE],
    summary = summary[order(summary$worker_id), , drop = FALSE],
    receipts = receipts[order(receipts$worker_id), , drop = FALSE])
}

app_joint_regime_baseline_verify_sources <- function(historical_root,
    corrected_root, campaign_root, selected_root, control_root = app_path()) {
  contract <- app_joint_regime_baseline_read_contract(control_root)
  roots <- lapply(list(historical_root, corrected_root, campaign_root, selected_root),
    normalizePath, mustWork = TRUE)
  names(roots) <- c("historical", "corrected", "campaign", "selected")
  states <- list(
    historical = app_joint_regime_baseline_verify_git(roots$historical,
      contract$historical_branch, contract$historical_head, "historical VB source"),
    corrected = app_joint_regime_baseline_verify_git(roots$corrected,
      contract$corrected_branch, contract$corrected_head, "corrected MCMC source"),
    campaign = app_joint_regime_baseline_verify_git(roots$campaign,
      contract$campaign_branch, contract$campaign_head, "campaign source"),
    selected = app_joint_regime_baseline_verify_git(roots$selected,
      contract$selected_branch, contract$selected_head, "selected score source"))
  paths <- app_joint_regime_baseline_source_paths(roots$historical,
    roots$corrected, roots$campaign, roots$selected)
  hash_audit <- app_joint_regime_baseline_hash_audit(paths, contract)
  tracked_paths <- c(
    score_module = file.path(control_root, "application", "R",
      "joint_qdesn_regime_final_mcmc_score_v1.R"),
    score_contract = file.path(control_root, "application", "config",
      "joint_qdesn_regime_final_mcmc_score_v1.csv"))
  tracked_observed <- unname(vapply(tracked_paths, app_sha256_file, character(1L)))
  tracked_expected <- unname(contract$hashes[c("score_module_sha256",
    "score_contract_sha256")])
  app_joint_regime_baseline_require(identical(tracked_observed, tracked_expected),
    "reused scoring implementation changed")

  app_joint_regime_final_verify_manifest(dirname(paths$selected[["score_manifest"]]),
    basename(paths$selected[["score_manifest"]]))
  app_joint_regime_final_verify_manifest(dirname(paths$selected[["oracle_manifest"]]),
    basename(paths$selected[["oracle_manifest"]]))
  app_joint_regime_final_verify_manifest(dirname(paths$historical[["vb_packet"]]),
    "artifact_manifest.csv")

  baseline_plan <- app_read_csv(paths$campaign[["baseline_plan"]])
  app_joint_regime_baseline_require(nrow(baseline_plan) == contract$score_cells &&
    setequal(tolower(baseline_plan$inference_method), c("vb", "mcmc")) &&
    setequal(baseline_plan$model_id, contract$model_ids) &&
    all(baseline_plan$arm == "B") &&
    all(baseline_plan$operator == contract$forecast_operator) &&
    all(baseline_plan$status == "FROZEN_NOT_LAUNCHED"),
    "frozen arm-B plan changed")
  s1 <- app_read_csv(paths$campaign[["s1_decision"]])
  app_joint_regime_baseline_require(nrow(s1) == 1L &&
    s1$status == "S1_COMPLETE_CHALLENGER_SELECTED_FINAL_VB_PENDING_NOT_LAUNCHED" &&
    s1$selected_model_id == "m1_rank01_scale06" &&
    s1$selected_score < s1$authority_score && s1$promotion_eligible_challengers >= 1L &&
    s1$contract_crossing_pairs == 0L && !app_as_bool_vec(s1$protected_rows_opened) &&
    !app_as_bool_vec(s1$article_updated), "internal selection evidence changed")
  provenance <- app_read_csv(paths$campaign[["baseline_provenance"]])
  app_joint_regime_baseline_require(nrow(provenance) == 1L &&
    provenance$authority_source_candidate_id == contract$historical_candidate_id &&
    provenance$architecture_fields_match &&
    !app_as_bool_vec(provenance$protected_arm_b_score_opened),
    "arm-B provenance no longer matches the historical authority")

  model_plan <- app_read_csv(paths$historical[["model_plan"]])
  historical_spec <- app_joint_regime_baseline_historical_spec(model_plan, contract)
  mcmc <- app_joint_regime_baseline_verify_workers(roots$corrected,
    app_read_csv(paths$corrected[["mcmc_plan"]]),
    app_read_csv(paths$corrected[["mcmc_summary"]]), contract)
  old_design <- readRDS(paths$historical[["design"]])
  old_fixture <- readRDS(paths$historical[["fixture"]])
  new_design <- readRDS(paths$selected[["design"]])
  new_fixture <- readRDS(paths$selected[["fixture"]])
  oracle <- readRDS(paths$selected[["oracle_bank"]])
  fixture_fields <- c("y", "Z", "true_q", "mu", "sigma", "innovation",
    "innovation_raw", "q_standardized")
  fixture_equal <- vapply(fixture_fields, function(field)
    app_joint_regime_baseline_equal_numeric(old_fixture[[field]],
      new_fixture[[field]]), logical(1L))
  app_joint_regime_baseline_require(all(fixture_equal) &&
    identical(old_design$forecast_map, new_design$forecast_map) &&
    identical(old_design$forecast_map, oracle$forecast_map) &&
    app_joint_regime_baseline_equal_numeric(old_design$y, new_design$y) &&
    app_joint_regime_baseline_equal_numeric(old_design$true_q, new_design$true_q) &&
    nrow(old_design$Z) == 2800L && ncol(old_design$Z) == 24L &&
    length(old_design$train_local) == contract$fit_rows &&
    nrow(old_design$forecast_map) == contract$evaluation_rows,
    "historical design and protected evaluation do not align exactly")
  teacher <- app_joint_qmix_teacher_forced_audit(old_design, new_fixture,
    historical_spec, old_design$score_local)
  app_joint_regime_baseline_require(teacher$status[[1L]] == "pass" &&
    teacher$teacher_forced_max_abs_diff[[1L]] <= 1e-10 &&
    teacher$origin_snapshot_design_max_abs_diff[[1L]] <= 1e-10,
    "historical recursive design does not replay its teacher-forced states")

  packet <- readRDS(paths$historical[["vb_packet"]])
  final_contract <- app_joint_regime_final_read_contract(control_root)
  vb_ok <- vapply(seq_along(contract$model_ids), function(index) {
    draws <- app_joint_regime_final_vb_draws(packet, contract$model_ids[[index]],
      final_contract, 2026129009L + (index - 1L) * 1009L)
    nrow(draws$beta) == contract$posterior_draws &&
      ncol(draws$beta) == ncol(old_design$Z) * length(contract$tau) &&
      ncol(draws$alpha) == length(contract$tau) &&
      all(is.finite(c(draws$beta, draws$alpha)))
  }, logical(1L))
  app_joint_regime_baseline_require(all(vb_ok),
    "historical VB posterior draws are not score-compatible")
  selected_summary <- app_read_csv(paths$selected[["score_summary"]])
  selected_decision <- app_read_csv(paths$selected[["final_decision"]])
  app_joint_regime_baseline_require(nrow(selected_summary) == contract$score_cells &&
    all(is.finite(selected_summary$posterior_score_mean)) &&
    all(selected_summary$canonical_contract_crossing_pairs == 0L) &&
    !any(app_as_bool_vec(selected_summary$functional_review)) &&
    selected_decision$status ==
      "SELECTED_MODEL_FINAL_SCORE_COMPLETE_BASELINE_NORMALIZATION_PENDING",
    "selected arm-C packet is not ready for baseline normalization")
  compatibility <- data.frame(
    check = c("frozen_git_sources", "source_hashes", "arm_b_plan",
      "internal_selection", "historical_architecture", "fixture_identity",
      "forecast_map_identity", "teacher_forced_replay", "vb_draws",
      "corrected_al_kernel", "exact_m0_exal", "selected_score_packet"),
    verified = TRUE, stringsAsFactors = FALSE)
  list(contract = contract, roots = roots, states = states, paths = paths,
    hash_audit = hash_audit, compatibility = compatibility,
    historical_spec = historical_spec, old_design = old_design,
    new_fixture = new_fixture, mcmc = mcmc, selected_summary = selected_summary)
}

app_joint_regime_baseline_copy_selected_draws <- function(selected_root,
    runtime_root, score_plan) {
  rows <- lapply(score_plan$worker_id, function(worker_id) {
    source <- app_joint_regime_final_worker_dir(selected_root, "score", worker_id)
    app_joint_regime_final_verify_manifest(source, "artifact_manifest.csv")
    target <- file.path(runtime_root, "selected_score_workers",
      sprintf("worker_%04d", worker_id))
    app_ensure_dir(target)
    source_draws <- file.path(source, "posterior_score_draws.csv.gz")
    source_summary <- file.path(source, "summary.csv")
    draw_path <- app_joint_regime_final_copy_file(source_draws,
      file.path(target, "posterior_score_draws.csv.gz"))
    summary_path <- app_joint_regime_final_copy_file(source_summary,
      file.path(target, "summary.csv"))
    data.frame(worker_id = worker_id,
      posterior_score_draws = draw_path,
      posterior_score_draws_sha256 = app_sha256_file(draw_path),
      summary = summary_path, summary_sha256 = app_sha256_file(summary_path),
      source_artifact_manifest_sha256 = app_sha256_file(file.path(source,
        "artifact_manifest.csv")), stringsAsFactors = FALSE)
  })
  app_bind_rows_fill(rows)
}

app_joint_regime_baseline_prepare <- function(historical_root, corrected_root,
    campaign_root, selected_root, runtime_root, control_root = app_path()) {
  source <- app_joint_regime_baseline_verify_sources(historical_root,
    corrected_root, campaign_root, selected_root, control_root)
  contract <- source$contract
  if (dir.exists(runtime_root) && length(list.files(runtime_root, all.files = TRUE,
      no.. = TRUE))) stop("Baseline runtime root must be new and empty.", call. = FALSE)
  app_ensure_dir(runtime_root)
  runtime_root <- normalizePath(runtime_root, mustWork = TRUE)
  localized <- c(
    frozen_contract = app_joint_regime_final_copy_file(contract$path,
      file.path(runtime_root, "frozen_contract.csv")),
    design = app_joint_regime_final_copy_file(source$paths$historical[["design"]],
      file.path(runtime_root, "design.rds")),
    fixture = app_joint_regime_final_copy_file(source$paths$selected[["fixture"]],
      file.path(runtime_root, "article_fixture.rds")),
    vb_packet = app_joint_regime_final_copy_file(
      source$paths$historical[["vb_packet"]], file.path(runtime_root, "vb_packet.rds")),
    oracle_bank = app_joint_regime_final_copy_file(
      source$paths$selected[["oracle_bank"]], file.path(runtime_root, "oracle_bank.rds")),
    oracle_diagnostics = app_joint_regime_final_copy_file(
      file.path(source$roots$selected, "oracle_diagnostics.csv"),
      file.path(runtime_root, "oracle_diagnostics.csv")),
    oracle_decision = app_joint_regime_final_copy_file(
      file.path(source$roots$selected, "oracle_decision.csv"),
      file.path(runtime_root, "oracle_decision.csv")),
    oracle_manifest = app_joint_regime_final_copy_file(
      source$paths$selected[["oracle_manifest"]],
      file.path(runtime_root, "oracle_final_manifest.csv")),
    score_plan = app_joint_regime_final_copy_file(
      source$paths$selected[["score_plan"]], file.path(runtime_root, "score_plan.csv")),
    score_plan_hash = app_joint_regime_final_copy_file(
      paste0(source$paths$selected[["score_plan"]], ".sha256"),
      file.path(runtime_root, "score_plan.csv.sha256")),
    selected_summary = app_joint_regime_final_copy_file(
      source$paths$selected[["score_summary"]],
      file.path(runtime_root, "selected_score_summary.csv")),
    arm_a = app_joint_regime_final_copy_file(source$paths$campaign[["arm_a"]],
      file.path(runtime_root, "arm_a_historical_score_summary.csv")),
    baseline_plan = app_joint_regime_final_copy_file(
      source$paths$campaign[["baseline_plan"]],
      file.path(runtime_root, "frozen_baseline_plan.csv")),
    baseline_contract = app_joint_regime_final_copy_file(
      source$paths$campaign[["baseline_contract"]],
      file.path(runtime_root, "frozen_baseline_contract.csv")),
    s1_decision = app_joint_regime_final_copy_file(
      source$paths$campaign[["s1_decision"]],
      file.path(runtime_root, "frozen_s1_decision.csv")),
    s1_aggregate = app_joint_regime_final_copy_file(
      source$paths$campaign[["s1_aggregate"]],
      file.path(runtime_root, "frozen_s1_aggregate.csv")))
  app_joint_regime_final_verify_plan(runtime_root, "score_plan")
  app_joint_regime_final_verify_manifest(runtime_root, "oracle_final_manifest.csv")
  spec_path <- app_write_csv(source$historical_spec,
    file.path(runtime_root, "selected_spec.csv"))
  mcmc_plan_path <- app_write_csv(source$mcmc$plan,
    file.path(runtime_root, "mcmc_plan.csv"))
  app_ensure_dir(file.path(runtime_root, "mcmc_workers"))
  copies <- lapply(contract$worker_ids, function(worker_id) {
    from <- file.path(source$roots$corrected, "mcmc_workers",
      sprintf("worker_%04d", worker_id))
    to <- app_joint_regime_final_worker_dir(runtime_root, "mcmc", worker_id)
    app_joint_regime_final_copy_worker(from, to)
    data.frame(worker_id = worker_id, source_directory = normalizePath(from),
      destination_directory = normalizePath(to),
      source_manifest_sha256 = app_sha256_file(file.path(from,
        "artifact_manifest.csv")),
      destination_manifest_sha256 = app_sha256_file(file.path(to,
        "artifact_manifest.csv")), reused_without_refit = TRUE,
      stringsAsFactors = FALSE)
  })
  copies <- app_bind_rows_fill(copies)
  worker_summary_path <- app_write_csv(source$mcmc$receipts,
    file.path(runtime_root, "mcmc_worker_summary.csv"))
  identities <- app_bind_rows_fill(lapply(contract$model_ids, function(model_id) {
    rows <- source$mcmc$receipts[source$mcmc$receipts$model_id == model_id, ,
      drop = FALSE]
    data.frame(model_id = model_id, chains = nrow(rows),
      retained_draws = sum(rows$retained_draws),
      complete_posterior_target_sha256 = unique(rows$complete_posterior_target_sha256),
      effective_sampler_control_sha256 = unique(rows$effective_sampler_control_sha256),
      exact_m0 = grepl("exqdesn", model_id), verified = TRUE,
      stringsAsFactors = FALSE)
  }))
  identity_path <- app_write_csv(identities,
    file.path(runtime_root, "mcmc_chain_identity_audit.csv"))
  mcmc_decision <- data.frame(status = "HISTORICAL_MCMC_REUSED_SCORE_READY",
    workers = nrow(copies), newly_computed_workers = 0L,
    reused_without_refit = TRUE, protected_scores_computed = FALSE,
    stringsAsFactors = FALSE)
  mcmc_decision_path <- app_write_csv(mcmc_decision,
    file.path(runtime_root, "mcmc_decision.csv"))
  mcmc_manifest <- app_joint_shared_write_manifest(runtime_root,
    c(summary = worker_summary_path, identities = identity_path,
      decision = mcmc_decision_path, plan = mcmc_plan_path),
    filename = "mcmc_final_manifest.csv")
  app_joint_regime_final_verify_manifest(runtime_root, basename(mcmc_manifest))
  score_plan <- app_read_csv(localized[["score_plan"]])
  selected_draws <- app_joint_regime_baseline_copy_selected_draws(
    source$roots$selected, runtime_root, score_plan)
  selected_draws_path <- app_write_csv(selected_draws,
    file.path(runtime_root, "selected_score_draw_registry.csv"))
  copies_path <- app_write_csv(copies, file.path(runtime_root,
    "mcmc_reuse_registry.csv"))
  source_audit_path <- app_write_csv(source$hash_audit,
    file.path(runtime_root, "source_hash_audit.csv"))
  compatibility_path <- app_write_csv(source$compatibility,
    file.path(runtime_root, "compatibility_audit.csv"))
  state_rows <- app_bind_rows_fill(lapply(names(source$states), function(label) {
    state <- source$states[[label]]
    data.frame(source = label, root = state$root, branch = state$branch,
      head = state$head, upstream = state$upstream, clean = !state$dirty,
      synchronized = state$synchronized, stringsAsFactors = FALSE)
  }))
  state_path <- app_write_csv(state_rows,
    file.path(runtime_root, "source_git_state.csv"))
  readiness <- data.frame(
    status = "BASELINE_RESCORE_PREPARED_REFIT_NOT_REQUIRED",
    score_workers = contract$score_cells, vb_fits = 0L, mcmc_fits = 0L,
    oracle_workers = 0L, reused_mcmc_workers = length(contract$worker_ids),
    selection_reopened = FALSE, protected_scores_opened = FALSE,
    article_promotion_authorized = FALSE, stringsAsFactors = FALSE)
  readiness_path <- app_write_csv(readiness,
    file.path(runtime_root, "launch_readiness.csv"))
  manifest <- app_joint_shared_write_manifest(runtime_root,
    c(localized, selected_spec = spec_path, mcmc_plan = mcmc_plan_path,
      mcmc_manifest = mcmc_manifest, selected_draws = selected_draws_path,
      reuse = copies_path, source_audit = source_audit_path,
      compatibility = compatibility_path, git_state = state_path,
      readiness = readiness_path), filename = "preparation_manifest.csv")
  app_joint_regime_final_verify_manifest(runtime_root, basename(manifest))
  readiness
}

app_joint_regime_baseline_run_score <- function(runtime_root, worker_id,
    control_root = app_path()) {
  app_joint_regime_final_verify_manifest(runtime_root, "preparation_manifest.csv")
  app_joint_regime_final_run_score(runtime_root, worker_id, control_root)
}

app_joint_regime_baseline_score_draws <- function(runtime_root, arm, worker_id) {
  path <- if (arm == "B") {
    file.path(app_joint_regime_final_worker_dir(runtime_root, "score", worker_id),
      "posterior_score_draws.csv.gz")
  } else {
    file.path(runtime_root, "selected_score_workers",
      sprintf("worker_%04d", worker_id), "posterior_score_draws.csv.gz")
  }
  app_read_csv(path)
}

app_joint_regime_baseline_contrasts <- function(runtime_root, baseline, selected,
    contract) {
  baseline <- baseline[order(baseline$worker_id), , drop = FALSE]
  selected <- selected[order(selected$worker_id), , drop = FALSE]
  app_joint_regime_baseline_require(identical(baseline$worker_id,
    selected$worker_id), "arm-B and arm-C worker identities differ")
  app_bind_rows_fill(lapply(baseline$worker_id, function(worker_id) {
    b <- baseline[baseline$worker_id == worker_id, , drop = FALSE]
    c <- selected[selected$worker_id == worker_id, , drop = FALSE]
    bd <- app_joint_regime_baseline_score_draws(runtime_root, "B", worker_id)
    cd <- app_joint_regime_baseline_score_draws(runtime_root, "C", worker_id)
    metric <- "origin_marginal_dgp_integrated_acrps"
    app_joint_regime_baseline_require(nrow(bd) == nrow(cd) &&
      nrow(bd) == contract$posterior_draws &&
      all(is.finite(c(bd[[metric]], cd[[metric]]))),
      sprintf("paired score draws are malformed for worker %d", worker_id))
    delta <- cd[[metric]] - bd[[metric]]
    interval <- stats::quantile(delta, c(.025, .5, .975), names = FALSE)
    data.frame(worker_id = worker_id, scenario_id = contract$scenario_id,
      model_id = b$model_id, fit_structure = b$fit_structure,
      likelihood_family = b$likelihood_family,
      inference_method = b$inference_method,
      arm_b_score_mean = b$posterior_score_mean,
      arm_c_score_mean = c$posterior_score_mean,
      arm_c_minus_b_mean = mean(delta), arm_c_minus_b_median = interval[[2L]],
      arm_c_minus_b_lower = interval[[1L]], arm_c_minus_b_upper = interval[[3L]],
      arm_c_lower_mean_score = c$posterior_score_mean < b$posterior_score_mean,
      marginal_intervals_overlap = max(b$posterior_score_lower,
        c$posterior_score_lower) <= min(b$posterior_score_upper,
          c$posterior_score_upper),
      contrast_coupling = contract$contrast_coupling,
      formal_predictive_equivalence_established = FALSE,
      stringsAsFactors = FALSE)
  }))
}

app_joint_regime_baseline_arm_a <- function(runtime_root) {
  arm <- app_read_csv(file.path(runtime_root, "arm_a_historical_score_summary.csv"))
  arm <- arm[arm$scenario_id == "regime_shift", , drop = FALSE]
  mapping <- c(joint_qdesn_rhs_mcmc = "joint_qdesn_rhs",
    qdesn_rhs_independent_mcmc = "independent_qdesn_rhs",
    joint_exqdesn_rhs_mcmc = "joint_exqdesn_rhs",
    exqdesn_rhs_independent_mcmc = "independent_exqdesn_rhs")
  arm$model_id <- unname(mapping[arm$model_id])
  app_joint_regime_baseline_require(nrow(arm) == 8L && !anyNA(arm$model_id),
    "historical arm-A rows are incomplete")
  data.frame(arm = "A", scenario_id = arm$scenario_id, model_id = arm$model_id,
    fit_structure = arm$fit_structure, likelihood_family = arm$likelihood_family,
    inference_method = arm$inference_method, operator = "recursive_mean_state",
    posterior_score_mean = arm$posterior_score_mean,
    posterior_score_lower = arm$posterior_score_q025,
    posterior_score_upper = arm$posterior_score_q975,
    canonical_score = arm$canonical_origin_marginal_dgp_integrated_acrps,
    canonical_contract_crossing_pairs = arm$canonical_contract_crossing_pairs,
    directly_comparable_to_promotion_reference = FALSE,
    selection_evidence = FALSE, stringsAsFactors = FALSE)
}

app_joint_regime_baseline_arm_rows <- function(summary, arm) {
  data.frame(arm = arm, scenario_id = summary$scenario_id,
    model_id = summary$model_id, fit_structure = summary$fit_structure,
    likelihood_family = summary$likelihood_family,
    inference_method = summary$inference_method, operator = summary$policy,
    posterior_score_mean = summary$posterior_score_mean,
    posterior_score_lower = summary$posterior_score_lower,
    posterior_score_upper = summary$posterior_score_upper,
    canonical_score = summary$canonical_origin_marginal_dgp_integrated_acrps,
    canonical_contract_crossing_pairs = summary$canonical_contract_crossing_pairs,
    directly_comparable_to_promotion_reference = TRUE,
    selection_evidence = FALSE, stringsAsFactors = FALSE)
}

app_joint_regime_baseline_transfer_inventory <- function(runtime_root) {
  files <- list.files(runtime_root, recursive = TRUE, full.names = TRUE,
    all.files = TRUE, no.. = TRUE)
  files <- files[!file.info(files)$isdir]
  files <- files[basename(files) != "transfer_inventory.csv"]
  relative <- substring(normalizePath(files), nchar(normalizePath(runtime_root)) + 2L)
  order_index <- order(relative, method = "radix")
  files <- files[order_index]; relative <- relative[order_index]
  data.frame(relative_path = relative,
    size_bytes = as.numeric(file.info(files)$size),
    sha256 = unname(tools::sha256sum(files)), stringsAsFactors = FALSE)
}

app_joint_regime_baseline_finalize <- function(runtime_root,
    control_root = app_path()) {
  runtime_root <- app_joint_regime_final_root(runtime_root)
  contract <- app_joint_regime_baseline_read_contract(control_root)
  app_joint_regime_final_verify_manifest(runtime_root, "preparation_manifest.csv")
  plan <- app_read_csv(file.path(runtime_root, "score_plan.csv"))
  summaries <- lapply(plan$worker_id, function(worker_id) {
    worker <- app_joint_regime_final_worker_dir(runtime_root, "score", worker_id)
    app_joint_regime_final_verify_manifest(worker, "artifact_manifest.csv")
    app_joint_regime_baseline_require(file.exists(file.path(worker, "DONE")),
      sprintf("baseline score worker %d is incomplete", worker_id))
    app_read_csv(file.path(worker, "summary.csv"))
  })
  baseline <- app_bind_rows_fill(summaries)
  selected <- app_read_csv(file.path(runtime_root, "selected_score_summary.csv"))
  hard <- nrow(baseline) == contract$score_cells &&
    nrow(selected) == contract$score_cells &&
    !anyDuplicated(baseline[, c("model_id", "inference_method")]) &&
    !anyDuplicated(selected[, c("model_id", "inference_method")]) &&
    all(is.finite(c(baseline$posterior_score_mean,
      selected$posterior_score_mean))) &&
    all(c(baseline$canonical_contract_crossing_pairs,
      selected$canonical_contract_crossing_pairs) == 0L) &&
    !any(app_as_bool_vec(selected$functional_review))
  app_joint_regime_baseline_require(hard,
    "arm-B or arm-C score packet failed a scientific hard gate")
  contrasts <- app_joint_regime_baseline_contrasts(runtime_root, baseline,
    selected, contract)
  abc <- app_bind_rows_fill(list(app_joint_regime_baseline_arm_a(runtime_root),
    app_joint_regime_baseline_arm_rows(baseline, "B"),
    app_joint_regime_baseline_arm_rows(selected, "C")))
  s1 <- app_read_csv(file.path(runtime_root, "frozen_s1_decision.csv"))
  internal_selection_pass <- nrow(s1) == 1L &&
    s1$selected_model_id == "m1_rank01_scale06" &&
    s1$selected_score < s1$authority_score &&
    s1$promotion_eligible_challengers >= 1L &&
    s1$contract_crossing_pairs == 0L
  app_joint_regime_baseline_require(internal_selection_pass,
    "frozen internal selection no longer authorizes arm C")
  baseline_path <- app_write_csv(baseline,
    file.path(runtime_root, "baseline_score_summary.csv"))
  contrast_path <- app_write_csv(contrasts,
    file.path(runtime_root, "arm_bc_score_comparison.csv"))
  abc_path <- app_write_csv(abc, file.path(runtime_root, "abc_score_summary.csv"))
  scientific_notes <- data.frame(
    topic = c("selection", "evaluation", "intervals", "arm_a", "attribution"),
    statement = c(
      "Arm C was selected only on the frozen internal rolling-origin validation.",
      "The final 990-row evaluation is reported and does not reopen model selection.",
      "Overlapping marginal intervals do not establish formal predictive equivalence.",
      "Arm A used recursive mean-state forecasting and is provenance evidence only.",
      "Architecture and shrinkage changed together; effects are not separately attributable."),
    stringsAsFactors = FALSE)
  notes_path <- app_write_csv(scientific_notes,
    file.path(runtime_root, "scientific_interpretation_notes.csv"))
  decision <- data.frame(
    status = "REGIME_SHIFT_BASELINE_NORMALIZATION_COMPLETE_INTEGRATION_CANDIDATE",
    baseline_score_cells = nrow(baseline), selected_score_cells = nrow(selected),
    arm_c_lower_mean_score_cells = sum(contrasts$arm_c_lower_mean_score),
    interval_overlap_cells = sum(contrasts$marginal_intervals_overlap),
    baseline_functional_review_cells = sum(app_as_bool_vec(baseline$functional_review)),
    selected_functional_review_cells = sum(app_as_bool_vec(selected$functional_review)),
    internal_selection_pass = internal_selection_pass,
    baseline_normalization_complete = TRUE,
    final_evaluation_used_for_selection = FALSE,
    scenario_promotion_authorized = TRUE,
    scenario_integration_candidate = TRUE,
    article_promotion_authorized = FALSE,
    next_scenario = "asymmetric_laplace_tail",
    dense_grid_experiments_in_scope = FALSE, stringsAsFactors = FALSE)
  decision_path <- app_write_csv(decision,
    file.path(runtime_root, "promotion_decision.csv"))
  status_path <- file.path(runtime_root, "FINAL_STATUS.txt")
  writeLines(decision$status[[1L]], status_path)
  health <- data.frame(stage = c("source_compatibility", "baseline_score",
    "arm_bc_reconciliation"), expected = c(12L, 8L, 8L),
    completed = c(12L, 8L, 8L), failed = 0L, remaining = 0L,
    stringsAsFactors = FALSE)
  health_path <- app_write_csv(health, file.path(runtime_root, "final_health.csv"))
  manifest <- app_joint_shared_write_manifest(runtime_root,
    c(baseline = baseline_path, comparison = contrast_path, abc = abc_path,
      notes = notes_path, decision = decision_path, health = health_path,
      status = status_path), filename = "baseline_final_manifest.csv")
  app_joint_regime_final_verify_manifest(runtime_root, basename(manifest))
  inventory <- app_joint_regime_baseline_transfer_inventory(runtime_root)
  inventory_path <- app_write_csv(inventory,
    file.path(runtime_root, "transfer_inventory.csv"))
  verification <- data.frame(files = nrow(inventory),
    size_bytes = sum(inventory$size_bytes), all_hashes_finite = all(nzchar(inventory$sha256)),
    inventory_sha256 = app_sha256_file(inventory_path), stringsAsFactors = FALSE)
  app_write_csv(verification, file.path(runtime_root, "transfer_verification.csv"))
  decision
}

app_joint_regime_baseline_status <- function(runtime_root,
    control_root = app_path()) {
  runtime_root <- app_joint_regime_final_root(runtime_root)
  contract <- app_joint_regime_baseline_read_contract(control_root)
  workers <- vapply(seq_len(contract$score_cells), function(worker_id) {
    directory <- app_joint_regime_final_worker_dir(runtime_root, "score", worker_id)
    if (file.exists(file.path(directory, "DONE")) &&
        file.exists(file.path(directory, "artifact_manifest.csv"))) "complete" else if (
          file.exists(file.path(directory, "FAILED"))) "failed" else "pending"
  }, character(1L))
  final <- file.path(runtime_root, "promotion_decision.csv")
  data.frame(stage = "baseline_score", expected = contract$score_cells,
    completed = sum(workers == "complete"), failed = sum(workers == "failed"),
    remaining = sum(workers == "pending"),
    current_status = if (file.exists(final)) app_read_csv(final)$status[[1L]] else if (
      file.exists(file.path(runtime_root, "launch_readiness.csv"))) {
      app_read_csv(file.path(runtime_root, "launch_readiness.csv"))$status[[1L]]
    } else "NOT_PREPARED", stringsAsFactors = FALSE)
}
