# Final selected-model MCMC completion and predictive-mixture scoring for the
# asymmetric-Laplace-tail scenario.

app_joint_asymmetric_tail_final_contract_path <- function(control_root = app_path()) {
  file.path(control_root, "application", "config",
    "joint_qdesn_asymmetric_tail_final_mcmc_score_v1.csv")
}

app_joint_asymmetric_tail_final_require <- function(ok, message) {
  if (!isTRUE(ok)) stop(paste("JOINT_ASYMMETRIC_TAIL_FINAL:", message), call. = FALSE)
}

app_joint_asymmetric_tail_final_read_contract <- function(control_root = app_path()) {
  path <- app_joint_asymmetric_tail_final_contract_path(control_root)
  table <- app_read_csv(path)
  app_check_required_columns(table, c("section", "name", "value", "type", "description"),
    "asymmetric-tail final MCMC/score contract")
  app_joint_asymmetric_tail_final_require(!anyDuplicated(table$name),
    "contract names must be unique")
  value <- function(name) {
    row <- table[table$name == name, , drop = FALSE]
    app_joint_asymmetric_tail_final_require(nrow(row) == 1L,
      sprintf("contract field '%s' is not unique", name))
    as.character(row$value[[1L]])
  }
  numvec <- function(name) as.numeric(strsplit(value(name), ";", fixed = TRUE)[[1L]])
  charvec <- function(name) strsplit(value(name), ";", fixed = TRUE)[[1L]]
  bool <- function(name) identical(tolower(value(name)), "true")
  out <- list(
    path = path, table = table, version = value("contract_version"),
    run_tag = value("run_tag"), scenario_id = value("scenario_id"),
    scientific_branch = value("required_scientific_branch"),
    scientific_head = value("required_scientific_head"),
    final_vb_branch = value("required_final_vb_branch"),
    final_vb_head = value("required_final_vb_head"),
    final_vb_closeout_sha256 = value("required_final_vb_closeout_sha256"),
    vb_manifest_sha256 = value("required_vb_manifest_sha256"),
    mcmc_plan_sha256 = value("required_mcmc_plan_sha256"),
    vb_packet_sha256 = value("required_vb_packet_sha256"),
    final_design_sha256 = value("required_final_design_sha256"),
    fixture_sha256 = value("required_fixture_sha256"),
    selected_spec_sha256 = value("required_selected_spec_sha256"),
    campaign_contract_sha256 = value("required_campaign_contract_sha256"),
    campaign_execution_sha256 = value("required_campaign_execution_sha256"),
    mixture_sha256 = value("required_predictive_mixture_sha256"),
    oracle_module_sha256 = value("required_dgp_oracle_sha256"),
    score_helper_sha256 = value("required_score_helper_sha256"),
    tau = numvec("quantile_grid"), weights = numvec("trapezoidal_weights"),
    fit_rows = as.integer(value("fit_rows")),
    evaluation_rows = as.integer(value("evaluation_rows")),
    model_ids = charvec("model_ids"), chains = as.integer(value("chains_per_cell")),
    reused_workers = as.integer(value("reused_mcmc_workers")),
    remaining_workers = as.integer(value("remaining_mcmc_workers")),
    forecast_operator = value("forecast_operator"), tail_rule = value("tail_rule"),
    tail_cap = as.numeric(value("tail_slope_cap_multiplier")),
    posterior_draws = as.integer(value("posterior_draws")),
    inner_paths = as.integer(value("inner_paths_per_draw")),
    posterior_particles = as.integer(value("posterior_particles")),
    report_uniform_count = as.integer(value("report_uniform_count")),
    product_seed = as.integer(value("independent_product_posterior_seed")),
    primary_score = value("primary_score"), oracle_shards = as.integer(value("shards")),
    oracle_paths = as.integer(value("paths_per_shard")),
    oracle_seed_base = as.integer(value("seed_base")),
    oracle_split_tolerance = as.numeric(value("split_half_tolerance")),
    oracle_h1_tolerance = as.numeric(value("horizon1_analytic_tolerance")),
    tau0 = as.numeric(value("rhs_tau0")),
    zeta2 = as.numeric(value("rhs_zeta2_initial")),
    slab_fixed = bool("rhs_slab_fixed"),
    a_zeta = as.numeric(value("rhs_a_zeta")),
    b_zeta = as.numeric(value("rhs_b_zeta")),
    a_sigma = as.numeric(value("a_sigma")),
    b_sigma = as.numeric(value("b_sigma")),
    prior_translation = value("joint_prior_translation"),
    exal_method = value("exal_method"), al_sigma_support = value("al_sigma_support"),
    scalar_hard = bool("scalar_mixing_is_hard_gate"),
    selection_reopened = bool("selection_reopened"),
    scenario_promotion = bool("automatic_scenario_promotion"),
    article_promotion = bool("automatic_article_promotion"),
    dense_grid_forbidden = bool("dense_grid_forbidden"),
    hostname = value("required_hostname"),
    maximum_workers = as.integer(value("maximum_physical_workers")),
    minimum_reserved = as.integer(value("minimum_reserved_physical_cores")),
    minimum_data_free_gib = as.numeric(value("minimum_data_free_gib")),
    minimum_memory_gib = as.numeric(value("minimum_available_memory_gib")),
    pinned_r_version = value("pinned_r_version")
  )
  hashes <- unlist(out[c("scientific_head", "final_vb_head",
    "final_vb_closeout_sha256", "vb_manifest_sha256", "mcmc_plan_sha256",
    "vb_packet_sha256", "final_design_sha256",
    "fixture_sha256", "selected_spec_sha256", "campaign_contract_sha256",
    "campaign_execution_sha256", "mixture_sha256", "oracle_module_sha256",
    "score_helper_sha256")])
  valid <- identical(out$version, "joint_qdesn_asymmetric_tail_final_mcmc_score_v1") &&
    identical(out$scenario_id, "asymmetric_laplace_tail") &&
    identical(out$tau, c(.05, .10, .25, .50, .75, .90, .95)) &&
    length(out$weights) == length(out$tau) && abs(sum(out$weights) - .9) < 1e-12 &&
    identical(out$model_ids, c("independent_qdesn_rhs", "joint_qdesn_rhs",
      "independent_exqdesn_rhs", "joint_exqdesn_rhs")) &&
    out$fit_rows == 1300L && out$evaluation_rows == 990L && out$chains == 3L &&
    out$reused_workers == 0L && out$remaining_workers == 12L &&
    out$posterior_draws == 126L && out$inner_paths == 16L &&
    out$posterior_particles == out$posterior_draws * out$inner_paths &&
    out$oracle_shards == 8L && out$oracle_paths == 4096L &&
    identical(out$forecast_operator, "posterior_predictive_mixture") &&
    identical(out$tail_rule, "exponential_tail") &&
    out$tau0 == 1e6 && out$zeta2 > 0 && !out$slab_fixed &&
    out$a_zeta == 2 && out$b_zeta == 4 &&
    out$a_sigma == 2 && out$b_sigma == 1 &&
    identical(out$prior_translation,
      "selected_learned_slab_anchor_innovation_v1") &&
    identical(out$exal_method, "M0_v_collapsed_support_logit") &&
    identical(out$al_sigma_support, "(0,Inf)") && !out$scalar_hard &&
    !out$selection_reopened && !out$scenario_promotion &&
    !out$article_promotion && out$dense_grid_forbidden &&
    all(grepl("^[0-9a-f]{40}$|^[0-9a-f]{64}$", hashes))
  app_joint_asymmetric_tail_final_require(valid, "contract is malformed")
  out
}

app_joint_asymmetric_tail_final_root <- function(runtime_root) {
  normalizePath(runtime_root, mustWork = TRUE)
}

app_joint_asymmetric_tail_final_worker_dir <- function(runtime_root, stage, worker_id) {
  file.path(app_joint_asymmetric_tail_final_root(runtime_root), paste0(stage, "_workers"),
    sprintf("worker_%04d", as.integer(worker_id)))
}

app_joint_asymmetric_tail_final_verify_manifest <- function(directory, filename) {
  path <- file.path(directory, filename)
  app_joint_asymmetric_tail_final_require(file.exists(path),
    sprintf("required manifest is absent: %s", path))
  receipt <- app_joint_shared_verify_manifest(directory, path)
  app_joint_asymmetric_tail_final_require(nrow(receipt) > 0L && all(receipt$verified),
    sprintf("manifest verification failed: %s", path))
  invisible(receipt)
}

app_joint_asymmetric_tail_final_source_paths <- function(scientific_root,
    final_vb_root) {
  final <- file.path(scientific_root, "final")
  list(
    fixture = file.path(final, "article_fixture.rds"),
    design = file.path(final, "design.rds"),
    selected = file.path(final, "selected_spec.csv"),
    vb_packet = file.path(scientific_root, "final_vb_workers", "worker_00001",
      "vb_packet.rds"),
    vb_manifest = file.path(final, "vb_final_manifest.csv"),
    mcmc_plan = file.path(final, "mcmc_plan.csv"),
    final_vb_closeout = file.path(final_vb_root, "docs", "implementation_notes",
      "joint_qdesn_asymmetric_tail_final_vb_v1_closeout_20261204.md")
  )
}

app_joint_asymmetric_tail_final_verify_tracked_hashes <- function(contract,
    control_root = app_path()) {
  paths <- c(
    campaign_contract = file.path(control_root, "application", "config",
      "joint_qdesn_all_scenario_operator_aligned_v1_contract.csv"),
    campaign_execution = file.path(control_root, "application", "config",
      "joint_qdesn_all_scenario_operator_aligned_v1_execution.csv"),
    mixture = file.path(control_root, "application", "R",
      "joint_qdesn_recursive_predictive_mixture.R"),
    oracle = file.path(control_root, "application", "R",
      "joint_qdesn_recursive_dgp_oracle.R"),
    score_helper = file.path(control_root, "application", "R",
      "joint_qdesn_recursive_predictive_mixture_protected_v1.R"))
  expected <- c(contract$campaign_contract_sha256,
    contract$campaign_execution_sha256, contract$mixture_sha256,
    contract$oracle_module_sha256, contract$score_helper_sha256)
  observed <- unname(vapply(paths, app_sha256_file, character(1L)))
  app_joint_asymmetric_tail_final_require(identical(observed, expected),
    "tracked scientific implementation hashes changed")
  data.frame(label = names(paths), path = normalizePath(paths), sha256 = observed,
    verified = TRUE, stringsAsFactors = FALSE)
}

app_joint_asymmetric_tail_final_verify_sources <- function(scientific_root,
    final_vb_root, control_root = app_path()) {
  contract <- app_joint_asymmetric_tail_final_read_contract(control_root)
  scientific_root <- normalizePath(scientific_root, mustWork = TRUE)
  final_vb_root <- normalizePath(final_vb_root, mustWork = TRUE)
  paths <- app_joint_asymmetric_tail_final_source_paths(scientific_root,
    final_vb_root)
  app_joint_asymmetric_tail_final_require(all(file.exists(unlist(paths))),
    "frozen source files are incomplete")
  scientific_git <- app_joint_asymmetric_tail_final_git_state(scientific_root)
  final_vb_git <- app_joint_asymmetric_tail_final_git_state(final_vb_root)
  app_joint_asymmetric_tail_final_require(
    identical(scientific_git$branch, contract$scientific_branch) &&
      identical(scientific_git$head, contract$scientific_head) &&
      !scientific_git$dirty,
    "scientific source worktree identity changed")
  app_joint_asymmetric_tail_final_require(
    identical(final_vb_git$branch, contract$final_vb_branch) &&
      identical(final_vb_git$head, contract$final_vb_head) &&
      !final_vb_git$dirty,
    "final-VB closeout worktree identity changed")
  expected <- c(contract$fixture_sha256, contract$final_design_sha256,
    contract$selected_spec_sha256, contract$vb_packet_sha256,
    contract$vb_manifest_sha256, contract$mcmc_plan_sha256,
    contract$final_vb_closeout_sha256)
  hash_paths <- paths[c("fixture", "design", "selected", "vb_packet",
    "vb_manifest", "mcmc_plan", "final_vb_closeout")]
  observed <- unname(vapply(hash_paths, app_sha256_file, character(1L)))
  app_joint_asymmetric_tail_final_require(identical(observed, expected),
    "frozen source hashes changed")
  app_joint_asymmetric_tail_final_verify_manifest(dirname(paths$vb_manifest),
    basename(paths$vb_manifest))
  decision <- app_read_csv(file.path(dirname(paths$vb_manifest), "vb_decision.csv"))
  app_joint_asymmetric_tail_final_require(nrow(decision) == 1L &&
    decision$status[[1L]] == "FINAL_VB_COMPLETE_MCMC_FROZEN_NOT_LAUNCHED" &&
    decision$vb_components[[1L]] == 17L &&
    decision$mcmc_workers[[1L]] == 12L &&
    !app_as_bool_vec(decision$mcmc_launched)[[1L]] &&
    !app_as_bool_vec(decision$protected_scores_computed)[[1L]],
    "final VB packet did not authorize the frozen MCMC plan")
  list(contract = contract, paths = paths, scientific_git = scientific_git,
    final_vb_git = final_vb_git,
    tracked = app_joint_asymmetric_tail_final_verify_tracked_hashes(contract, control_root))
}

app_joint_asymmetric_tail_final_copy_file <- function(source, target) {
  app_joint_asymmetric_tail_final_require(!file.exists(target),
    sprintf("refusing to overwrite %s", target))
  app_ensure_dir(dirname(target))
  app_joint_asymmetric_tail_final_require(file.copy(source, target, overwrite = FALSE),
    sprintf("could not copy %s", source))
  app_joint_asymmetric_tail_final_require(
    identical(app_sha256_file(source), app_sha256_file(target)),
    sprintf("localized copy differs for %s", basename(source)))
  normalizePath(target, mustWork = TRUE)
}

app_joint_asymmetric_tail_final_freeze_plan <- function(runtime_root, name, plan) {
  path <- file.path(runtime_root, paste0(name, ".csv"))
  receipt <- paste0(path, ".sha256")
  app_joint_asymmetric_tail_final_require(!file.exists(path) && !file.exists(receipt),
    sprintf("%s already exists", name))
  app_write_csv(plan, path)
  writeLines(app_sha256_file(path), receipt)
  c(plan = path, hash = receipt)
}

app_joint_asymmetric_tail_final_verify_plan <- function(runtime_root, name) {
  path <- file.path(runtime_root, paste0(name, ".csv"))
  receipt <- paste0(path, ".sha256")
  app_joint_asymmetric_tail_final_require(file.exists(path) && file.exists(receipt) &&
    identical(trimws(readLines(receipt, warn = FALSE)[[1L]]),
      app_sha256_file(path)), sprintf("%s receipt failed", name))
  invisible(path)
}

app_joint_asymmetric_tail_final_fit_only_design <- function(design) {
  tr <- design$train_local
  list(
    scenario_id = design$scenario_id, candidate_id = design$candidate_id,
    tau = design$tau, y = as.numeric(design$y[tr]),
    Z = as.matrix(design$Z[tr, , drop = FALSE]),
    true_q = as.matrix(design$true_q[tr, , drop = FALSE]),
    train_local = seq_along(tr), score_local = integer(),
    posterior_data_design_fingerprint =
      design$posterior_data_design_fingerprint,
    source_design_fingerprint = design$design_fingerprint,
    protected_rows_written = 0L)
}

app_joint_asymmetric_tail_final_prepare <- function(scientific_root,
    final_vb_root, runtime_root, control_root = app_path()) {
  source <- app_joint_asymmetric_tail_final_verify_sources(scientific_root,
    final_vb_root, control_root)
  contract <- source$contract
  if (dir.exists(runtime_root) && length(list.files(runtime_root, all.files = TRUE,
      no.. = TRUE))) stop("Final runtime root must be new and empty.", call. = FALSE)
  app_ensure_dir(runtime_root)
  runtime_root <- normalizePath(runtime_root, mustWork = TRUE)
  localized <- c(
    frozen_contract = app_joint_asymmetric_tail_final_copy_file(contract$path,
      file.path(runtime_root, "frozen_contract.csv")),
    fixture = app_joint_asymmetric_tail_final_copy_file(source$paths$fixture,
      file.path(runtime_root, "article_fixture.rds")),
    design = app_joint_asymmetric_tail_final_copy_file(source$paths$design,
      file.path(runtime_root, "design.rds")),
    selected = app_joint_asymmetric_tail_final_copy_file(source$paths$selected,
      file.path(runtime_root, "selected_spec.csv")),
    vb_packet = app_joint_asymmetric_tail_final_copy_file(source$paths$vb_packet,
      file.path(runtime_root, "vb_packet.rds")),
    mcmc_plan = app_joint_asymmetric_tail_final_copy_file(source$paths$mcmc_plan,
      file.path(runtime_root, "mcmc_plan.csv")))
  full_design <- readRDS(localized[["design"]])
  fit_design <- app_joint_asymmetric_tail_final_fit_only_design(full_design)
  app_joint_asymmetric_tail_final_require(
    length(fit_design$y) == contract$fit_rows &&
      !length(fit_design$score_local) &&
      fit_design$protected_rows_written == 0L,
    "fit-only design leaked protected rows")
  fit_design_path <- file.path(runtime_root, "fit_only_design.rds")
  saveRDS(fit_design, fit_design_path, version = 3L, compress = "xz")
  localized <- c(localized, fit_design = normalizePath(fit_design_path))
  full_plan <- app_read_csv(localized[["mcmc_plan"]])
  app_joint_asymmetric_tail_final_require(nrow(full_plan) == 12L &&
    all(table(full_plan$model_id) == contract$chains) &&
    setequal(full_plan$model_id, contract$model_ids),
    "frozen MCMC plan cardinality changed")
  app_joint_asymmetric_tail_final_require(
    all(full_plan$scenario_id == contract$scenario_id) &&
      all(full_plan$rhs_tau0 == contract$tau0) &&
      all(full_plan$rhs_slab_mode == "learned") &&
      all(abs(full_plan$rhs_zeta2_initial - contract$zeta2) < 1e-12) &&
      all(full_plan$sigma_support == contract$al_sigma_support) &&
      all(full_plan$inference_method_id[full_plan$likelihood_family == "exAL"] ==
        contract$exal_method),
    "frozen MCMC plan disagrees with the selected target")
  app_ensure_dir(file.path(runtime_root, "mcmc_workers"))
  full_plan$start_policy <- "deterministic_overdispersed_vb_start"
  full_plan_files <- app_joint_asymmetric_tail_final_freeze_plan(runtime_root,
    "full_mcmc_plan", full_plan)
  oracle_plan <- data.frame(worker_id = seq_len(contract$oracle_shards),
    scenario_id = contract$scenario_id, shard_id = seq_len(contract$oracle_shards),
    seed = as.integer(contract$oracle_seed_base +
      seq_len(contract$oracle_shards) * 1009L),
    paths = contract$oracle_paths, stringsAsFactors = FALSE)
  oracle_files <- app_joint_asymmetric_tail_final_freeze_plan(runtime_root,
    "oracle_plan", oracle_plan)
  score_plan <- expand.grid(model_id = contract$model_ids,
    inference_method = c("vb", "mcmc"), KEEP.OUT.ATTRS = FALSE,
    stringsAsFactors = FALSE)
  score_plan <- score_plan[order(match(score_plan$inference_method,
    c("vb", "mcmc")), match(score_plan$model_id, contract$model_ids)), , drop = FALSE]
  score_plan$worker_id <- seq_len(nrow(score_plan))
  score_plan$fit_structure <- ifelse(startsWith(score_plan$model_id,
    "independent_"), "independent", "joint")
  score_plan$likelihood_family <- ifelse(grepl("exqdesn", score_plan$model_id),
    "exAL", "AL")
  score_plan$draw_seed <- as.integer(2026128400L + score_plan$worker_id * 1009L)
  score_plan$uniform_seed <- as.integer(2026129400L + score_plan$worker_id * 1009L)
  score_plan$product_seed <- contract$product_seed
  score_files <- app_joint_asymmetric_tail_final_freeze_plan(runtime_root,
    "score_plan", score_plan)
  app_ensure_dir(file.path(runtime_root, "oracle_workers"))
  app_ensure_dir(file.path(runtime_root, "score_workers"))
  reuse <- data.frame(worker_id = integer(), reused_without_refit = logical(),
    stringsAsFactors = FALSE)
  reuse_path <- app_write_csv(reuse,
    file.path(runtime_root, "mcmc_reuse_registry.csv"))
  tracked_path <- app_write_csv(source$tracked, file.path(runtime_root,
    "tracked_source_hash_audit.csv"))
  binding <- data.frame(
    scientific_root = normalizePath(scientific_root),
    scientific_branch = source$scientific_git$branch,
    scientific_head = source$scientific_git$head,
    final_vb_root = normalizePath(final_vb_root),
    final_vb_branch = source$final_vb_git$branch,
    final_vb_head = source$final_vb_git$head,
    reused_mcmc_workers = 0L, remaining_mcmc_workers = nrow(full_plan),
    protected_evaluation_rows = contract$evaluation_rows,
    selection_reopened = FALSE, article_authority_changed = FALSE,
    stringsAsFactors = FALSE)
  binding_path <- app_write_csv(binding, file.path(runtime_root,
    "source_binding.csv"))
  readiness <- data.frame(
    status = "ASYMMETRIC_TAIL_FINAL_MCMC_SCORE_READY_NOT_LAUNCHED",
    reused_mcmc_workers = 0L, remaining_mcmc_workers = nrow(full_plan),
    oracle_workers = nrow(oracle_plan), score_workers = nrow(score_plan),
    selection_reopened = FALSE, scenario_promotion_authorized = FALSE,
    article_promotion_authorized = FALSE, stringsAsFactors = FALSE)
  readiness_path <- app_write_csv(readiness, file.path(runtime_root,
    "launch_readiness.csv"))
  manifest <- app_joint_shared_write_manifest(runtime_root, c(localized,
    full_plan = full_plan_files[["plan"]],
    full_plan_hash = full_plan_files[["hash"]],
    oracle_plan = oracle_files[["plan"]], oracle_plan_hash = oracle_files[["hash"]],
    score_plan = score_files[["plan"]], score_plan_hash = score_files[["hash"]],
    reuse = reuse_path, tracked = tracked_path, binding = binding_path,
    readiness = readiness_path), filename = "preparation_manifest.csv")
  app_joint_asymmetric_tail_final_verify_manifest(runtime_root, basename(manifest))
  readiness
}

app_joint_asymmetric_tail_final_init <- function(packet, row, tau) {
  init <- app_joint_swcf_packet_init(packet, row$model_id[[1L]])
  app_joint_posterior_assert_initialization_only(init)
  init <- app_joint_article_overdispersed_start(init, row, tau)
  app_joint_posterior_assert_initialization_only(init)
  init
}

app_joint_asymmetric_tail_final_initialization_contract <- function(init, row,
    contract) {
  hash_numeric <- function(x) app_joint_qvp_sha256_text(paste(
    app_joint_posterior_format_numeric(x), collapse = ";"))
  fields <- data.frame(
    field = c("contract_version", "start_policy", "chain_start_seed",
      "rhs_zeta2_initial",
      "beta_sha256", "alpha_sha256", "sigma_sha256", "gamma_sha256"),
    value = c("joint_asymmetric_tail_final_initialization_v1",
      row$start_policy, row$chain_start_seed,
      app_joint_posterior_format_numeric(contract$zeta2),
      hash_numeric(init$beta_mean),
      hash_numeric(init$alpha_mean), hash_numeric(init$sigma_mean),
      if (length(init$gamma_mean %||% numeric())) hash_numeric(init$gamma_mean)
      else "not_applicable"), stringsAsFactors = FALSE)
  canonical <- paste(paste(fields$field, fields$value, sep = "="), collapse = "\n")
  list(fields = fields, hash = app_joint_qvp_sha256_text(canonical))
}

app_joint_asymmetric_tail_final_target <- function(row, design, packet,
    contract) {
  joint <- row$fit_structure[[1L]] == "joint"
  exal <- row$likelihood_family[[1L]] == "exAL"
  normal <- packet$normal$initializer
  target <- app_joint_posterior_contract(
    likelihood_family = row$likelihood_family[[1L]],
    fit_structure = row$fit_structure[[1L]], tau = design$tau,
    design_fingerprint = design$posterior_data_design_fingerprint,
    tau0 = contract$tau0, zeta2 = Inf,
    slab_fixed = contract$slab_fixed,
    a_sigma = contract$a_sigma, b_sigma = contract$b_sigma,
    alpha_prior_mean = normal$alpha_mean,
    alpha_prior_sd = rep(normal$alpha_prior_sd, length(design$tau)),
    alpha_min_spacing = 0, sigma_bounds = c(0, Inf), kappa = 1,
    coefficient_hierarchy = if (joint)
      "first_quantile_anchor_adjacent_differences" else
      "independent_quantile_specific_rhs",
    ordered_intercepts = joint,
    gamma_prior_type = if (exal)
      "quantile_fixed_bounded_shape_support" else "none",
    score_definition = "fit_target_only_final_scores_separate",
    projection_rule = "weighted_isotonic_equal_weights",
    draw_coupling = if (joint) "native_joint_rows" else
      "independent_quantile_specific_chains",
    contract_version = "joint_asymmetric_tail_final_complete_target_v1")
  target$fields$value[target$fields$field == "zeta2"] <-
    "learned_inverse_gamma"
  target$zeta2 <- NA_real_
  extra <- data.frame(field = c("anchor_tau0", "innovation_tau0",
    "anchor_slab_hyperprior", "innovation_slab_hyperprior", "rhs_a_zeta",
    "rhs_b_zeta", "rhs_slab_update", "joint_prior_translation"),
    value = c(app_joint_posterior_format_numeric(contract$tau0),
      app_joint_posterior_format_numeric(contract$tau0),
      "inverse_gamma", "inverse_gamma",
      app_joint_posterior_format_numeric(contract$a_zeta),
      app_joint_posterior_format_numeric(contract$b_zeta),
      "inverse_gamma_each_sweep", contract$prior_translation),
    stringsAsFactors = FALSE)
  target$fields <- rbind(target$fields, extra)
  canonical <- paste(paste(target$fields$field, target$fields$value, sep = "="),
    collapse = "\n")
  target$hash <- app_joint_qvp_sha256_text(canonical)
  target
}

app_joint_asymmetric_tail_final_sampler <- function(row, contract) {
  exal <- row$likelihood_family[[1L]] == "exAL"
  precision <- app_joint_article_mcmc_precision_repair_controls()
  fields <- data.frame(field = c("contract_version", "likelihood_family",
    "fit_structure", "inference_method_id", "scale_update_id",
    "sigma_support", "n_iter", "burn", "thin", "beta_update",
    "rhs_slab_fixed", "rhs_slab_update", "gamma_refresh_repeats",
    "gamma_refresh_block", "precision_repair", "precision_repair_start_rel",
    "precision_repair_max_rel", "precision_repair_growth", "tau_seed_stride"),
    value = c("joint_asymmetric_tail_final_sampler_v1",
      row$likelihood_family, row$fit_structure,
      if (exal) contract$exal_method else "AL_MCMC",
      if (exal) "exact_M0_v_collapsed_scale_shape" else
        "direct_inverse_gamma_unbounded_v1", contract$al_sigma_support,
      row$n_iter, row$burn, row$thin, "every_sweep",
      tolower(as.character(contract$slab_fixed)),
      "inverse_gamma_a2_b4_each_sweep", if (exal) "1" else "NA",
      if (exal) "none" else "NA",
      tolower(as.character(isTRUE(precision$precision_repair))),
      app_joint_posterior_format_numeric(precision$precision_repair_start_rel),
      app_joint_posterior_format_numeric(precision$precision_repair_max_rel),
      app_joint_posterior_format_numeric(precision$precision_repair_growth),
      if (row$fit_structure == "independent") "1009" else "NA"),
    stringsAsFactors = FALSE)
  canonical <- paste(paste(fields$field, fields$value, sep = "="), collapse = "\n")
  list(fields = fields, hash = app_joint_qvp_sha256_text(canonical))
}

app_joint_asymmetric_tail_final_fit <- function(row, design, packet, init,
    target, contract) {
  common <- list(y = design$y, Z = design$Z, tau = design$tau,
    n_iter = as.integer(row$n_iter[[1L]]), burn = as.integer(row$burn[[1L]]),
    thin = as.integer(row$thin[[1L]]), seed = as.integer(row$chain_seed[[1L]]),
    kappa = 1, tau0 = contract$tau0, zeta2 = contract$zeta2,
    anchor_tau0 = contract$tau0, innovation_tau0 = contract$tau0,
    anchor_zeta2 = contract$zeta2, innovation_zeta2 = contract$zeta2,
    slab_fixed = contract$slab_fixed, a_sigma = contract$a_sigma,
    b_sigma = contract$b_sigma, alpha_prior_mean = target$alpha_prior_mean,
    alpha_prior_sd = target$alpha_prior_sd, alpha_min_spacing = 0,
    max_dense_dim = 0L, sigma_bounds = c(0, Inf), init = init)
  common <- c(common, app_joint_article_mcmc_precision_repair_controls())
  exal <- row$likelihood_family[[1L]] == "exAL"
  joint <- row$fit_structure[[1L]] == "joint"
  if (exal) {
    common$gamma_init <- init$gamma_mean
    common$gamma_slice_width <- 1
    common$gamma_slice_max_steps <- 100L
    if (joint) return(do.call(app_joint_exqdesn_fit_mcmc_dispatch,
      c(list(method_id = contract$exal_method), common)))
    common$tau_seed_stride <- 1009L
    return(do.call(app_joint_exqdesn_fit_independent_mcmc_dispatch,
      c(list(method_id = contract$exal_method), common)))
  }
  if (joint) return(do.call(app_joint_qvp_fit_al_mcmc_tiny, common))
  fits <- lapply(seq_along(design$tau), function(k) {
    one <- common
    one$tau <- design$tau[[k]]
    one$seed <- as.integer(row$chain_seed[[1L]] + 1009L * k)
    one$alpha_prior_mean <- target$alpha_prior_mean[[k]]
    one$alpha_prior_sd <- target$alpha_prior_sd[[k]]
    one$init <- init$fits[[k]]
    do.call(app_joint_qvp_fit_al_mcmc_tiny, one)
  })
  app_joint_qdesn_phase122_combine_independent_chain(fits, design$Z,
    design$tau, row$chain_id[[1L]], row$chain_seed[[1L]])
}

app_joint_asymmetric_tail_final_run_mcmc <- function(runtime_root, worker_id,
    control_root = app_path()) {
  runtime_root <- app_joint_asymmetric_tail_final_root(runtime_root)
  contract <- app_joint_asymmetric_tail_final_read_contract(control_root)
  app_joint_asymmetric_tail_final_verify_plan(runtime_root, "full_mcmc_plan")
  plan <- app_read_csv(file.path(runtime_root, "full_mcmc_plan.csv"))
  row <- plan[plan$worker_id == as.integer(worker_id), , drop = FALSE]
  app_joint_asymmetric_tail_final_require(nrow(row) == 1L,
    "MCMC worker is not unique")
  out <- app_joint_asymmetric_tail_final_worker_dir(runtime_root, "mcmc", worker_id)
  if (file.exists(file.path(out, "DONE"))) return(invisible(out))
  tmp <- paste0(out, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE)
  app_ensure_dir(tmp)
  started <- Sys.time()
  design <- readRDS(file.path(runtime_root, "fit_only_design.rds"))
  packet <- readRDS(file.path(runtime_root, "vb_packet.rds"))
  app_joint_asymmetric_tail_final_require(length(design$y) == contract$fit_rows &&
    !length(design$score_local) && design$protected_rows_written == 0L,
    "MCMC worker received protected rows")
  init <- app_joint_asymmetric_tail_final_init(packet, row, design$tau)
  initialization <- app_joint_asymmetric_tail_final_initialization_contract(
    init, row, contract)
  target <- app_joint_asymmetric_tail_final_target(row, design, packet, contract)
  sampler <- app_joint_asymmetric_tail_final_sampler(row, contract)
  captured <- tryCatch(app_joint_sw_capture_warnings(function() {
    app_joint_asymmetric_tail_final_fit(row, design, packet, init, target, contract)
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
  expected_keep <- as.integer((row$n_iter[[1L]] - row$burn[[1L]]) /
    row$thin[[1L]])
  app_joint_asymmetric_tail_final_require(nrow(draws) == expected_keep &&
    all(is.finite(as.matrix(draws[, -1L, drop = FALSE]))),
    "MCMC draws violate the frozen budget")
  functional <- app_joint_asymmetric_tail_final_fit_functionals(fit, design)
  crossing <- app_joint_qdesn_apply_monotone_contract(functional$qhat_mean,
    design$tau)
  observed_method <- fit$inference_method_id %||%
    if (row$likelihood_family[[1L]] == "exAL") contract$exal_method else "AL_MCMC"
  app_joint_asymmetric_tail_final_require(
    row$likelihood_family[[1L]] != "exAL" ||
      identical(observed_method, contract$exal_method),
    "exAL chain did not use exact M0")
  sigma_update <- fit$sigma_update_id %||%
    if (row$likelihood_family[[1L]] == "exAL")
      "exact_M0_v_collapsed_scale_shape" else "direct_inverse_gamma_unbounded_v1"
  summary <- cbind(row, data.frame(source_worker_id = row$worker_id,
    retained_draws = nrow(draws), finite_draws = TRUE,
    observed_inference_method_id = observed_method,
    sigma_support = contract$al_sigma_support,
    sigma_update_id = sigma_update,
    complete_posterior_target_sha256 = target$hash,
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
  app_joint_asymmetric_tail_final_seal_worker(tmp, out, files)
}

app_joint_asymmetric_tail_final_read_mcmc_worker <- function(runtime_root, worker_id) {
  worker <- app_joint_asymmetric_tail_final_worker_dir(runtime_root, "mcmc", worker_id)
  app_joint_asymmetric_tail_final_verify_manifest(worker, "artifact_manifest.csv")
  app_joint_asymmetric_tail_final_require(file.exists(file.path(worker, "DONE")),
    sprintf("MCMC worker %d is incomplete", worker_id))
  list(summary = app_read_csv(file.path(worker, "summary.csv")),
    draws = app_read_csv(file.path(worker, "posterior_draws.csv.gz")),
    functional = app_read_csv(file.path(worker, "fit_functional_draws.csv.gz")),
    qhat = readRDS(file.path(worker, "posterior_mean_qhat.rds")))
}

app_joint_asymmetric_tail_final_finalize_mcmc <- function(runtime_root,
    control_root = app_path()) {
  runtime_root <- app_joint_asymmetric_tail_final_root(runtime_root)
  contract <- app_joint_asymmetric_tail_final_read_contract(control_root)
  app_joint_asymmetric_tail_final_verify_plan(runtime_root, "full_mcmc_plan")
  plan <- app_read_csv(file.path(runtime_root, "full_mcmc_plan.csv"))
  workers <- lapply(plan$worker_id,
    function(id) app_joint_asymmetric_tail_final_read_mcmc_worker(runtime_root, id))
  summary <- app_bind_rows_fill(lapply(workers, `[[`, "summary"))
  app_joint_asymmetric_tail_final_require(nrow(summary) == 12L &&
    all(app_as_bool_vec(summary$finite_draws)) &&
    all(app_as_bool_vec(summary$beta_updated_every_sweep)) &&
    all(summary$fit_contract_crossing_pairs == 0L) &&
    all(summary$protected_rows_loaded == 0L) &&
    !any(app_as_bool_vec(summary$protected_scores_computed)) &&
    all(summary$sigma_support == contract$al_sigma_support),
    "full MCMC scientific hard gate failed")
  identities <- functional <- list()
  for (model_id in contract$model_ids) {
    idx <- which(summary$model_id == model_id)
    app_joint_asymmetric_tail_final_require(length(idx) == contract$chains &&
      length(unique(summary$complete_posterior_target_sha256[idx])) == 1L &&
      length(unique(summary$effective_sampler_control_sha256[idx])) == 1L &&
      length(unique(summary$initialization_contract_sha256[idx])) == contract$chains,
      sprintf("target, kernel, or initialization identity failed for %s", model_id))
    if (grepl("exqdesn", model_id)) {
      app_joint_asymmetric_tail_final_require(all(
        summary$observed_inference_method_id[idx] == contract$exal_method),
        sprintf("%s did not use exact M0", model_id))
    } else {
      app_joint_asymmetric_tail_final_require(all(summary$sigma_update_id[idx] ==
        "direct_inverse_gamma_unbounded_v1"),
        sprintf("%s did not use corrected AL scale update", model_id))
    }
    fframes <- lapply(workers[idx], `[[`, "functional")
    diagnostic <- app_joint_asymmetric_tail_final_functional_rows(fframes,
      summary$cell_id[idx[[1L]]])
    diagnostic$model_id <- model_id
    functional[[length(functional) + 1L]] <- diagnostic
    identities[[length(identities) + 1L]] <- data.frame(model_id = model_id,
      chains = length(idx), retained_draws = sum(summary$retained_draws[idx]),
      complete_posterior_target_sha256 =
        unique(summary$complete_posterior_target_sha256[idx]),
      effective_sampler_control_sha256 =
        unique(summary$effective_sampler_control_sha256[idx]),
      distinct_initialization_contracts =
        length(unique(summary$initialization_contract_sha256[idx])),
      exact_m0 = grepl("exqdesn", model_id), verified = TRUE,
      stringsAsFactors = FALSE)
  }
  functional <- app_bind_rows_fill(functional)
  identities <- app_bind_rows_fill(identities)
  functional_review <- any((is.finite(functional$rank_rhat) &
      functional$rank_rhat > 1.25) |
    (is.finite(functional$folded_rhat) & functional$folded_rhat > 1.25) |
    (is.finite(functional$tail_ess) & functional$tail_ess < 50))
  summary_path <- app_write_csv(summary, file.path(runtime_root,
    "mcmc_worker_summary.csv"))
  identity_path <- app_write_csv(identities, file.path(runtime_root,
    "mcmc_chain_identity_audit.csv"))
  functional_path <- app_write_csv(functional, file.path(runtime_root,
    "mcmc_fit_functional_diagnostics.csv"))
  decision <- data.frame(status = "FULL_MCMC_COMPLETE_SCORE_READY",
    workers = nrow(summary), reused_workers = contract$reused_workers,
    newly_computed_workers = contract$remaining_workers,
    functional_review = functional_review,
    scalar_mixing_is_hard_gate = contract$scalar_hard,
    protected_scores_computed = FALSE, stringsAsFactors = FALSE)
  decision_path <- app_write_csv(decision, file.path(runtime_root,
    "mcmc_decision.csv"))
  manifest <- app_joint_shared_write_manifest(runtime_root, c(summary = summary_path,
    identities = identity_path, functional = functional_path,
    decision = decision_path), filename = "mcmc_final_manifest.csv")
  app_joint_asymmetric_tail_final_verify_manifest(runtime_root, basename(manifest))
  decision
}

app_joint_asymmetric_tail_final_run_oracle <- function(runtime_root, worker_id,
    control_root = app_path()) {
  runtime_root <- app_joint_asymmetric_tail_final_root(runtime_root)
  contract <- app_joint_asymmetric_tail_final_read_contract(control_root)
  app_joint_asymmetric_tail_final_verify_plan(runtime_root, "oracle_plan")
  plan <- app_read_csv(file.path(runtime_root, "oracle_plan.csv"))
  row <- plan[plan$worker_id == as.integer(worker_id), , drop = FALSE]
  app_joint_asymmetric_tail_final_require(nrow(row) == 1L, "oracle worker is not unique")
  out <- app_joint_asymmetric_tail_final_worker_dir(runtime_root, "oracle", worker_id)
  if (file.exists(file.path(out, "DONE"))) return(invisible(out))
  tmp <- paste0(out, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE)
  app_ensure_dir(tmp)
  fixture <- readRDS(file.path(runtime_root, "article_fixture.rds"))
  design <- readRDS(file.path(runtime_root, "design.rds"))
  shard <- app_joint_recursive_dgp_shard(fixture, design$forecast_map,
    as.integer(row$paths[[1L]]), as.integer(row$seed[[1L]]))
  shard_path <- file.path(tmp, "oracle_shard.rds")
  saveRDS(shard, shard_path, version = 3L, compress = "xz")
  summary <- data.frame(worker_id = worker_id, scenario_id = contract$scenario_id,
    shard_id = row$shard_id, seed = row$seed, n_paths = shard$n_paths,
    rows = ncol(shard$response), finite = all(is.finite(shard$response)),
    stringsAsFactors = FALSE)
  app_joint_asymmetric_tail_final_seal_worker(tmp, out, c(oracle_shard = shard_path,
    summary = app_write_csv(summary, file.path(tmp, "summary.csv"))))
}

app_joint_asymmetric_tail_final_finalize_oracle <- function(runtime_root,
    control_root = app_path()) {
  runtime_root <- app_joint_asymmetric_tail_final_root(runtime_root)
  contract <- app_joint_asymmetric_tail_final_read_contract(control_root)
  plan <- app_read_csv(file.path(runtime_root, "oracle_plan.csv"))
  paths <- vapply(plan$worker_id, function(id) {
    worker <- app_joint_asymmetric_tail_final_worker_dir(runtime_root, "oracle", id)
    app_joint_asymmetric_tail_final_verify_manifest(worker, "artifact_manifest.csv")
    app_joint_asymmetric_tail_final_require(file.exists(file.path(worker, "DONE")),
      sprintf("oracle worker %d is incomplete", id))
    file.path(worker, "oracle_shard.rds")
  }, character(1L))
  fixture <- readRDS(file.path(runtime_root, "article_fixture.rds"))
  oracle <- app_joint_recursive_combine_oracle_shards(paths, fixture,
    contract$tau, contract$weights, contract$oracle_h1_tolerance,
    contract$oracle_split_tolerance)
  app_joint_asymmetric_tail_final_require(oracle$diagnostics$status[[1L]] == "pass",
    "final DGP oracle precision gate failed")
  design <- readRDS(file.path(runtime_root, "design.rds"))
  oracle <- app_joint_qmix_align_oracle(oracle, fixture, design$forecast_map)
  oracle_path <- file.path(runtime_root, "oracle_bank.rds")
  saveRDS(oracle, oracle_path, version = 3L, compress = "xz")
  diagnostic_path <- app_write_csv(oracle$diagnostics,
    file.path(runtime_root, "oracle_diagnostics.csv"))
  decision <- data.frame(status = "DGP_ORACLE_COMPLETE_SCORE_READY",
    shards = nrow(plan), paths = oracle$n_paths,
    evaluation_rows = nrow(design$forecast_map), stringsAsFactors = FALSE)
  decision_path <- app_write_csv(decision, file.path(runtime_root,
    "oracle_decision.csv"))
  manifest <- app_joint_shared_write_manifest(runtime_root, c(oracle = oracle_path,
    diagnostics = diagnostic_path, decision = decision_path),
    filename = "oracle_final_manifest.csv")
  app_joint_asymmetric_tail_final_verify_manifest(runtime_root, basename(manifest))
  decision
}

app_joint_asymmetric_tail_final_vb_draws <- function(packet, model_id, contract, seed) {
  app_joint_swscore_vb_draws(packet, model_id, contract$posterior_draws, seed)
}

app_joint_asymmetric_tail_final_mcmc_draws <- function(runtime_root, model_id,
    contract, product_seed) {
  app_joint_asymmetric_tail_final_verify_plan(runtime_root, "full_mcmc_plan")
  plan <- app_read_csv(file.path(runtime_root, "full_mcmc_plan.csv"))
  jobs <- plan[plan$model_id == model_id, , drop = FALSE]
  jobs <- jobs[order(jobs$chain_id), , drop = FALSE]
  app_joint_asymmetric_tail_final_require(nrow(jobs) == contract$chains &&
    contract$posterior_draws %% contract$chains == 0L,
    "MCMC score draw allocation is malformed")
  per_chain <- contract$posterior_draws %/% contract$chains
  design <- readRDS(file.path(runtime_root, "design.rds"))
  blocks <- lapply(seq_len(nrow(jobs)), function(i) {
    worker <- app_joint_asymmetric_tail_final_worker_dir(runtime_root, "mcmc",
      jobs$worker_id[[i]])
    app_joint_asymmetric_tail_final_verify_manifest(worker, "artifact_manifest.csv")
    draws <- app_read_csv(file.path(worker, "posterior_draws.csv.gz"))
    selected <- app_joint_qdesn_postscore_even_indices(nrow(draws), per_chain)
    beta <- app_joint_recursive_select_block(draws, "beta")[selected, , drop = FALSE]
    alpha <- app_joint_recursive_select_block(draws, "alpha")[selected, , drop = FALSE]
    if (startsWith(model_id, "independent_")) {
      coupled <- app_joint_recursive_couple_independent(beta, alpha,
        ncol(design$Z), product_seed + 1009L * i)
      beta <- coupled$beta
      alpha <- coupled$alpha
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

app_joint_asymmetric_tail_final_fit_draw_metrics <- function(design, beta, alpha, tau) {
  p <- ncol(design$Z)
  K <- length(tau)
  Z <- design$Z[design$train_local, , drop = FALSE]
  truth <- design$true_q[design$train_local, , drop = FALSE]
  rows <- lapply(seq_len(nrow(beta)), function(s) {
    q <- matrix(NA_real_, nrow = nrow(Z), ncol = K)
    for (k in seq_len(K)) {
      cols <- ((k - 1L) * p + 1L):(k * p)
      q[, k] <- as.numeric(Z %*% beta[s, cols]) + alpha[s, k]
    }
    contracted <- app_joint_qdesn_apply_monotone_contract(q, tau)
    error <- contracted$qhat_contract - truth
    data.frame(draw_index = s, fit_mae = mean(abs(error)),
      fit_rmse = sqrt(mean(error^2)),
      fit_raw_crossing_pairs = sum(contracted$raw_crossing$n_crossing_pairs),
      fit_contract_crossing_pairs =
        sum(contracted$contract_crossing$n_crossing_pairs),
      stringsAsFactors = FALSE)
  })
  app_bind_rows_fill(rows)
}

app_joint_asymmetric_tail_final_run_score <- function(runtime_root, worker_id,
    control_root = app_path()) {
  runtime_root <- app_joint_asymmetric_tail_final_root(runtime_root)
  contract <- app_joint_asymmetric_tail_final_read_contract(control_root)
  app_joint_asymmetric_tail_final_verify_plan(runtime_root, "score_plan")
  app_joint_asymmetric_tail_final_verify_manifest(runtime_root, "mcmc_final_manifest.csv")
  app_joint_asymmetric_tail_final_verify_manifest(runtime_root, "oracle_final_manifest.csv")
  plan <- app_read_csv(file.path(runtime_root, "score_plan.csv"))
  row <- plan[plan$worker_id == as.integer(worker_id), , drop = FALSE]
  app_joint_asymmetric_tail_final_require(nrow(row) == 1L, "score worker is not unique")
  out <- app_joint_asymmetric_tail_final_worker_dir(runtime_root, "score", worker_id)
  if (file.exists(file.path(out, "DONE"))) return(invisible(out))
  tmp <- paste0(out, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE)
  app_ensure_dir(tmp)
  design <- readRDS(file.path(runtime_root, "design.rds"))
  fixture <- readRDS(file.path(runtime_root, "article_fixture.rds"))
  selected <- app_read_csv(file.path(runtime_root, "selected_spec.csv"))
  oracle <- readRDS(file.path(runtime_root, "oracle_bank.rds"))
  packet <- readRDS(file.path(runtime_root, "vb_packet.rds"))
  draws <- if (row$inference_method[[1L]] == "vb") {
    app_joint_asymmetric_tail_final_vb_draws(packet, row$model_id[[1L]], contract,
      row$draw_seed[[1L]])
  } else {
    app_joint_asymmetric_tail_final_mcmc_draws(runtime_root, row$model_id[[1L]], contract,
      row$product_seed[[1L]])
  }
  app_joint_asymmetric_tail_final_require(nrow(draws$beta) == contract$posterior_draws,
    "score posterior draw count is wrong")
  set.seed(as.integer(row$uniform_seed[[1L]]))
  uniforms <- matrix(runif(contract$posterior_particles * contract$evaluation_rows),
    nrow = contract$posterior_particles)
  report_uniforms <- (seq_len(contract$report_uniform_count) - .5) /
    contract$report_uniform_count
  forecast <- app_joint_qmix_particle_forecast(design, fixture, selected,
    draws$beta, draws$alpha, uniforms, contract$inner_paths,
    contract$tail_rule, report_uniforms, contract$tail_cap)
  score_draws <- app_joint_qmix_posterior_score_draws(forecast$posterior_q,
    oracle, contract$tau, contract$weights)
  score_draws$chain_id <- draws$chain_id
  score_draws$source_draw_index <- draws$source_draw_index
  summary <- app_joint_qmixpc_score_summary(score_draws,
    contract$forecast_operator)
  canonical <- app_joint_qmix_action_metrics(forecast$canonical_q, oracle,
    contract$tau, contract$weights)
  names(canonical) <- paste0("canonical_", names(canonical))
  summary <- cbind(summary, canonical)
  fit_draws <- app_joint_asymmetric_tail_final_fit_draw_metrics(design, draws$beta,
    draws$alpha, contract$tau)
  fit_interval <- stats::quantile(fit_draws$fit_mae, c(.025, .5, .975),
    names = FALSE)
  summary$posterior_fit_mae_mean <- mean(fit_draws$fit_mae)
  summary$posterior_fit_mae_median <- fit_interval[[2L]]
  summary$posterior_fit_mae_lower <- fit_interval[[1L]]
  summary$posterior_fit_mae_upper <- fit_interval[[3L]]
  summary$posterior_fit_rmse_mean <- mean(fit_draws$fit_rmse)
  summary$fit_raw_crossing_pairs_mean <- mean(fit_draws$fit_raw_crossing_pairs)
  summary$fit_contract_crossing_pairs_max <- max(fit_draws$fit_contract_crossing_pairs)
  summary$worker_id <- worker_id
  summary$scenario_id <- contract$scenario_id
  summary$model_id <- row$model_id
  summary$fit_structure <- row$fit_structure
  summary$likelihood_family <- row$likelihood_family
  summary$inference_method <- row$inference_method
  summary$draw_coupling <- if (row$fit_structure == "joint")
    "native_joint_rows" else "frozen_product_posterior_per_tau"
  summary$score_rank_rhat <- NA_real_
  summary$quantile_functional_max_rhat <- NA_real_
  functionals <- data.frame()
  if (row$inference_method[[1L]] == "mcmc") {
    split_score <- split(score_draws$origin_marginal_dgp_integrated_acrps,
      score_draws$chain_id)
    score_diag <- app_joint_exqdesn_modern_diagnostics(do.call(cbind, split_score))
    summary$score_rank_rhat <- score_diag$rank_rhat
    functionals <- app_joint_qmixpc_functional_diagnostics(
      forecast$posterior_q, draws$chain_id, contract$tau,
      contract$forecast_operator)
    summary$quantile_functional_max_rhat <- max(functionals$rank_rhat,
      functionals$folded_rhat)
  }
  summary$functional_review <- row$inference_method[[1L]] == "mcmc" &&
    (summary$score_rank_rhat > 1.25 ||
      summary$quantile_functional_max_rhat > 1.25)
  summary$tail_cap_count <- forecast$diagnostics$tail_cap_count
  summary$state_saturation_fraction <-
    forecast$diagnostics$state_saturation_fraction
  context <- list(design = design, oracle = oracle)
  paths <- app_joint_qmixpc_long_paths(forecast$canonical_q, context,
    contract$forecast_operator)
  paths$model_id <- row$model_id
  paths$inference_method <- row$inference_method
  score_path <- file.path(tmp, "posterior_score_draws.csv.gz")
  fit_path <- file.path(tmp, "posterior_fit_draws.csv.gz")
  paths_path <- file.path(tmp, "forecast_paths.csv.gz")
  app_joint_article_write_gzip_csv(score_draws, score_path)
  app_joint_article_write_gzip_csv(fit_draws, fit_path)
  app_joint_article_write_gzip_csv(paths, paths_path)
  posterior_q_path <- file.path(tmp, "posterior_quantile_action.rds")
  saveRDS(forecast$posterior_q, posterior_q_path, version = 3L, compress = "xz")
  files <- c(summary = app_write_csv(summary, file.path(tmp, "summary.csv")),
    posterior_scores = score_path, posterior_fit = fit_path,
    forecast_paths = paths_path, posterior_quantiles = posterior_q_path,
    forecast_diagnostics = app_write_csv(forecast$diagnostics,
      file.path(tmp, "forecast_diagnostics.csv")),
    functional_diagnostics = app_write_csv(functionals,
      file.path(tmp, "functional_diagnostics.csv")))
  app_joint_asymmetric_tail_final_seal_worker(tmp, out, files)
}

app_joint_asymmetric_tail_final_finalize_score <- function(runtime_root,
    control_root = app_path()) {
  runtime_root <- app_joint_asymmetric_tail_final_root(runtime_root)
  contract <- app_joint_asymmetric_tail_final_read_contract(control_root)
  plan <- app_read_csv(file.path(runtime_root, "score_plan.csv"))
  summaries <- lapply(plan$worker_id, function(id) {
    worker <- app_joint_asymmetric_tail_final_worker_dir(runtime_root, "score", id)
    app_joint_asymmetric_tail_final_verify_manifest(worker, "artifact_manifest.csv")
    app_joint_asymmetric_tail_final_require(file.exists(file.path(worker, "DONE")),
      sprintf("score worker %d is incomplete", id))
    app_read_csv(file.path(worker, "summary.csv"))
  })
  summary <- app_bind_rows_fill(summaries)
  app_joint_asymmetric_tail_final_require(nrow(summary) == 8L &&
    !anyDuplicated(summary[, c("model_id", "inference_method")]) &&
    all(is.finite(summary$posterior_score_mean)) &&
    all(summary$canonical_contract_crossing_pairs == 0L),
    "final selected-model score packet failed")
  contrasts <- app_bind_rows_fill(lapply(c("vb", "mcmc"), function(method) {
    app_bind_rows_fill(lapply(c("AL", "exAL"), function(family) {
      rows <- summary[summary$inference_method == method &
        summary$likelihood_family == family, , drop = FALSE]
      joint <- rows[rows$fit_structure == "joint", , drop = FALSE]
      independent <- rows[rows$fit_structure == "independent", , drop = FALSE]
      data.frame(inference_method = method, likelihood_family = family,
        joint_score = joint$posterior_score_mean,
        independent_score = independent$posterior_score_mean,
        joint_minus_independent = joint$posterior_score_mean -
          independent$posterior_score_mean,
        marginal_intervals_overlap = max(joint$posterior_score_lower,
          independent$posterior_score_lower) <= min(joint$posterior_score_upper,
          independent$posterior_score_upper), stringsAsFactors = FALSE)
    }))
  }))
  winners <- app_bind_rows_fill(lapply(c("vb", "mcmc"), function(method) {
    rows <- summary[summary$inference_method == method, , drop = FALSE]
    rows <- rows[order(rows$posterior_score_mean), , drop = FALSE]
    data.frame(inference_method = method, model_id = rows$model_id[[1L]],
      posterior_score_mean = rows$posterior_score_mean[[1L]],
      descriptive_only = TRUE, stringsAsFactors = FALSE)
  }))
  summary_path <- app_write_csv(summary, file.path(runtime_root,
    "final_score_summary.csv"))
  contrast_path <- app_write_csv(contrasts, file.path(runtime_root,
    "joint_independent_contrasts.csv"))
  winner_path <- app_write_csv(winners, file.path(runtime_root,
    "descriptive_winners.csv"))
  decision <- data.frame(
    status = "ASYMMETRIC_TAIL_FINAL_SCORE_COMPLETE_NOT_INTEGRATED",
    score_cells = nrow(summary), mcmc_cells = sum(summary$inference_method == "mcmc"),
    vb_cells = sum(summary$inference_method == "vb"),
    selection_reopened = FALSE,
    scenario_promotion_authorized = FALSE,
    article_promotion_authorized = FALSE, stringsAsFactors = FALSE)
  decision_path <- app_write_csv(decision, file.path(runtime_root,
    "final_decision.csv"))
  status_path <- file.path(runtime_root, "FINAL_STATUS.txt")
  writeLines(decision$status[[1L]], status_path)
  manifest <- app_joint_shared_write_manifest(runtime_root, c(summary = summary_path,
    contrasts = contrast_path, winners = winner_path, decision = decision_path,
    status = status_path), filename = "score_final_manifest.csv")
  app_joint_asymmetric_tail_final_verify_manifest(runtime_root, basename(manifest))
  decision
}

app_joint_asymmetric_tail_final_stage_health <- function(runtime_root, stage, expected) {
  ids <- seq_len(expected)
  rows <- lapply(ids, function(id) {
    directory <- app_joint_asymmetric_tail_final_worker_dir(runtime_root, stage, id)
    data.frame(worker_id = id,
      status = if (file.exists(file.path(directory, "DONE")) &&
        file.exists(file.path(directory, "artifact_manifest.csv"))) "complete" else if (
          file.exists(file.path(directory, "FAILED"))) "failed" else "pending",
      stringsAsFactors = FALSE)
  })
  table <- app_bind_rows_fill(rows)
  data.frame(stage = stage, expected = expected,
    completed = sum(table$status == "complete"), failed = sum(table$status == "failed"),
    remaining = sum(table$status == "pending"), stringsAsFactors = FALSE)
}

app_joint_asymmetric_tail_final_status <- function(runtime_root,
    control_root = app_path()) {
  runtime_root <- app_joint_asymmetric_tail_final_root(runtime_root)
  contract <- app_joint_asymmetric_tail_final_read_contract(control_root)
  health <- app_bind_rows_fill(list(
    app_joint_asymmetric_tail_final_stage_health(runtime_root, "mcmc", 12L),
    app_joint_asymmetric_tail_final_stage_health(runtime_root, "oracle",
      contract$oracle_shards),
    app_joint_asymmetric_tail_final_stage_health(runtime_root, "score", 8L)))
  final <- file.path(runtime_root, "final_decision.csv")
  current <- if (file.exists(final)) app_read_csv(final)$status[[1L]] else if (
    file.exists(file.path(runtime_root, "mcmc_decision.csv")) &&
      file.exists(file.path(runtime_root, "oracle_decision.csv"))) {
    "MCMC_AND_ORACLE_COMPLETE_SCORE_READY_OR_RUNNING"
  } else "MCMC_AND_ORACLE_READY_OR_RUNNING"
  health$current_status <- current
  health
}
