# Operator-aligned final selection for the persistent-heavy-tail scenario.

app_joint_ptoa_contract_path <- function() app_path(
  "application/config/joint_qdesn_persistent_tail_operator_aligned_selection_v1_contract.csv")

app_joint_ptoa_default_root <- function() app_path(
  "application/cache/joint_qdesn_persistent_tail_operator_aligned_selection_v1_20261129")

app_joint_ptoa_read_contract <- function(path = app_joint_ptoa_contract_path()) {
  tab <- app_read_csv(path)
  if (!identical(names(tab), c("name", "value")) || anyDuplicated(tab$name)) {
    stop("Operator-aligned contract is malformed.", call. = FALSE)
  }
  value <- function(name) {
    row <- tab[tab$name == name, , drop = FALSE]
    if (nrow(row) != 1L) stop(sprintf("Operator contract lacks '%s'.", name), call. = FALSE)
    as.character(row$value[[1L]])
  }
  nums <- function(name) as.numeric(strsplit(value(name), ";", fixed = TRUE)[[1L]])
  chars <- function(name) strsplit(value(name), ";", fixed = TRUE)[[1L]]
  bool <- function(name) identical(tolower(value(name)), "true")
  out <- list(
    table = tab, version = value("contract_version"), run_tag = value("run_tag"),
    scenario_id = value("scenario_id"),
    v6_branch = value("v6_source_branch"), v6_head = value("v6_source_head"),
    v6_inventory_sha256 = value("v6_transfer_inventory_sha256"),
    v7_branch = value("v7_source_branch"), v7_head = value("v7_source_head"),
    v7_inventory_sha256 = value("v7_transfer_inventory_sha256"),
    v8_branch = value("v8_source_branch"), v8_head = value("v8_source_head"),
    v8_inventory_sha256 = value("v8_transfer_inventory_sha256"),
    qmix_branch = value("predictive_mixture_source_branch"),
    qmix_head = value("predictive_mixture_source_head"),
    tau = nums("quantile_grid"), weights = nums("trapezoidal_weights"),
    architecture_candidates = as.integer(value("architecture_candidate_count")),
    architecture_replicates = as.integer(value("architecture_replicates")),
    prior_arms = as.integer(value("prior_arm_count")),
    prior_replicates = as.integer(value("prior_replicates")),
    families = chars("likelihood_families"),
    current_architecture = value("current_architecture_id"),
    current_al_arm = value("current_al_arm"), current_exal_arm = value("current_exal_arm"),
    origins = as.integer(value("forecast_origins")), horizons = as.integer(value("forecast_horizons")),
    internal_rows = as.integer(value("internal_score_rows")), tail_rule = value("tail_rule"),
    tail_cap_multiplier = as.numeric(value("tail_slope_cap_multiplier")),
    selection_inner_paths = as.integer(value("selection_inner_paths")),
    selection_report_uniforms = as.integer(value("selection_report_uniform_count")),
    particle_tolerance = as.numeric(value("selection_particle_stability_relative_tolerance")),
    oracle_paths_per_shard = as.integer(value("selection_oracle_paths_per_shard")),
    oracle_max_shards = as.integer(value("selection_oracle_max_shards")),
    oracle_split_tolerance = as.numeric(value("selection_oracle_split_tolerance")),
    oracle_analytic_tolerance = as.numeric(value("selection_oracle_analytic_tolerance")),
    minimum_favorable = as.integer(value("minimum_favorable_replicates")),
    minimum_improvement = as.numeric(value("minimum_mean_improvement")),
    fit_relative_margin = as.numeric(value("fit_relative_degradation_margin")),
    fit_absolute_margin = as.numeric(value("fit_absolute_degradation_margin")),
    maximum_crossings = as.integer(value("maximum_contract_crossings")),
    final_fit_rows = as.integer(value("final_fit_rows")),
    final_score_rows = as.integer(value("final_score_rows")),
    final_models = chars("final_model_ids"), vb_max_iter = as.integer(value("vb_max_iter")),
    vb_tolerance = as.numeric(value("vb_tolerance")),
    chains = as.integer(value("chains_per_cell")), al_n_iter = as.integer(value("al_n_iter")),
    al_burn = as.integer(value("al_burn")), exal_n_iter = as.integer(value("exal_n_iter")),
    exal_burn = as.integer(value("exal_burn")), thin = as.integer(value("thin")),
    exal_method = value("exal_method"), al_sigma_support = value("al_sigma_support"),
    posterior_draws = as.integer(value("posterior_draws")),
    inner_paths = as.integer(value("inner_paths_per_draw")),
    posterior_particles = as.integer(value("posterior_particles")),
    final_report_uniforms = as.integer(value("final_report_uniform_count")),
    product_seed = as.integer(value("independent_product_posterior_seed")),
    primary_score = value("primary_score"),
    scalar_mixing_is_hard_gate = bool("scalar_mixing_is_hard_gate"),
    article_fixture_selection_forbidden = bool("article_fixture_selection_forbidden"),
    dense_grid_forbidden = bool("dense_grid_forbidden"),
    automatic_article_promotion = bool("automatic_article_promotion"),
    max_workers = as.integer(value("maximum_physical_workers")),
    min_data_free_gib = as.numeric(value("minimum_data_free_gib")),
    min_memory_gib = as.numeric(value("minimum_available_memory_gib"))
  )
  valid <- identical(out$version, "joint_qdesn_persistent_tail_operator_aligned_selection_v1") &&
    identical(out$scenario_id, "persistent_heavy_tail") &&
    identical(out$tau, c(.05, .10, .25, .50, .75, .90, .95)) &&
    identical(out$weights, c(.025, .100, .200, .250, .200, .100, .025)) &&
    out$architecture_candidates == 3L && out$architecture_replicates == 5L &&
    out$prior_arms == 9L && out$prior_replicates == 5L &&
    identical(out$families, c("AL", "exAL")) && out$origins == 10L &&
    out$horizons == 30L && out$internal_rows == 300L &&
    out$selection_inner_paths >= 1024L && out$selection_inner_paths %% 2L == 0L &&
    out$oracle_paths_per_shard == 4096L && out$oracle_max_shards == 16L &&
    out$oracle_max_shards %% 2L == 0L && out$oracle_split_tolerance == 0.003 &&
    out$oracle_analytic_tolerance == 0.01 &&
    out$minimum_favorable == 3L && out$minimum_improvement == 0 &&
    out$final_fit_rows == 1300L && out$final_score_rows == 990L &&
    length(out$final_models) == 4L && out$chains == 3L &&
    out$posterior_draws * out$inner_paths == out$posterior_particles &&
    out$posterior_draws %% out$chains == 0L &&
    out$exal_method == "M0_v_collapsed_support_logit" && out$al_sigma_support == "(0,Inf)" &&
    !out$scalar_mixing_is_hard_gate && out$article_fixture_selection_forbidden &&
    out$dense_grid_forbidden && !out$automatic_article_promotion
  if (!valid) stop("Operator-aligned scientific contract is invalid.", call. = FALSE)
  out
}

app_joint_ptoa_source_root <- function(root, source) file.path(root, "sources", source)

app_joint_ptoa_verify_inventory <- function(source_root, expected_sha256) {
  inventory <- file.path(source_root, "transfer_inventory.csv")
  if (!file.exists(inventory) || app_sha256_file(inventory) != expected_sha256) {
    stop(sprintf("Source inventory identity failed for %s.", source_root), call. = FALSE)
  }
  inv <- app_read_csv(inventory)
  paths <- file.path(source_root, inv$relative_path)
  if (any(!file.exists(paths)) || any(as.numeric(file.info(paths)$size) != inv$size_bytes) ||
      any(tolower(unname(tools::sha256sum(paths))) != tolower(inv$sha256))) {
    stop(sprintf("Source inventory verification failed for %s.", source_root), call. = FALSE)
  }
  data.frame(source_root = normalizePath(source_root), files = nrow(inv),
    bytes = sum(inv$size_bytes), inventory_sha256 = expected_sha256,
    verified = TRUE, stringsAsFactors = FALSE)
}

app_joint_ptoa_stage_spec <- function(stage) {
  switch(stage,
    architecture_context = c(plan = "architecture_context_plan.csv", id = "worker_id"),
    architecture_score = c(plan = "architecture_score_plan.csv", id = "worker_id"),
    prior_score = c(plan = "prior_score_plan.csv", id = "worker_id"),
    final_vb = c(plan = "final/vb_plan.csv", id = "worker_id"),
    final_mcmc = c(plan = "final/mcmc_plan.csv", id = "worker_id"),
    final_score = c(plan = "final/score_plan.csv", id = "worker_id"),
    stop(sprintf("Unknown operator-aligned stage '%s'.", stage), call. = FALSE))
}

app_joint_ptoa_worker_dir <- function(root, stage, worker_id) {
  directory <- if (startsWith(stage, "final_")) {
    file.path(root, "final", paste0(sub("^final_", "", stage), "_workers"))
  } else {
    file.path(root, paste0(stage, "_workers"))
  }
  file.path(directory, sprintf("worker_%05d", as.integer(worker_id)))
}

app_joint_ptoa_freeze_plan <- function(root, stage, plan) {
  spec <- app_joint_ptoa_stage_spec(stage)
  if (anyDuplicated(plan[[spec[["id"]]]])) stop("Worker plan IDs are duplicated.", call. = FALSE)
  path <- app_write_csv(plan, file.path(root, spec[["plan"]]))
  writeLines(app_sha256_file(path), paste0(path, ".sha256"))
  path
}

app_joint_ptoa_verify_plan <- function(root, stage) {
  spec <- app_joint_ptoa_stage_spec(stage)
  path <- file.path(root, spec[["plan"]]); hash_path <- paste0(path, ".sha256")
  if (!file.exists(path) || !file.exists(hash_path) ||
      app_sha256_file(path) != trimws(readLines(hash_path, warn = FALSE)[[1L]])) {
    stop(sprintf("Frozen %s plan verification failed.", stage), call. = FALSE)
  }
  invisible(path)
}

app_joint_ptoa_source_worker_dir <- function(root, source, stage, worker_id) {
  file.path(app_joint_ptoa_source_root(root, source), paste0(stage, "_workers"),
    sprintf("worker_%05d", as.integer(worker_id)))
}

app_joint_ptoa_prepare <- function(root = app_joint_ptoa_default_root()) {
  root <- normalizePath(root, mustWork = TRUE)
  if (file.exists(file.path(root, "frozen_contract.csv"))) {
    stop("Operator-aligned runtime is already prepared.", call. = FALSE)
  }
  contract <- app_joint_ptoa_read_contract()
  v6 <- app_joint_ptoa_source_root(root, "v6")
  v7 <- app_joint_ptoa_source_root(root, "v7")
  v8 <- app_joint_ptoa_source_root(root, "v8")
  receipts <- app_bind_rows_fill(list(
    cbind(source = "v6", app_joint_ptoa_verify_inventory(v6, contract$v6_inventory_sha256)),
    cbind(source = "v7", app_joint_ptoa_verify_inventory(v7, contract$v7_inventory_sha256)),
    cbind(source = "v8", app_joint_ptoa_verify_inventory(v8, contract$v8_inventory_sha256))))

  v6_plan <- app_read_csv(file.path(v6, "seven_worker_plan.csv"))
  if (nrow(v6_plan) != contract$architecture_candidates * contract$architecture_replicates ||
      length(unique(v6_plan$candidate_id)) != contract$architecture_candidates ||
      length(unique(v6_plan$replicate_id)) != contract$architecture_replicates) {
    stop("V6 architecture packet does not match the frozen contract.", call. = FALSE)
  }
  current <- v6_plan[v6_plan$candidate_id == contract$current_architecture, , drop = FALSE]
  current <- current[order(current$replicate_id), , drop = FALSE]
  if (nrow(current) != contract$architecture_replicates) {
    stop("Current architecture is absent from the V6 packet.", call. = FALSE)
  }
  context_plan <- data.frame(worker_id = seq_len(nrow(current)),
    replicate_id = current$replicate_id, dgp_seed = current$dgp_seed,
    fixture_basename = basename(current$fixture_path), stringsAsFactors = FALSE)
  architecture_plan <- v6_plan
  architecture_plan$source_worker_id <- architecture_plan$seven_worker_id
  architecture_plan$worker_id <- seq_len(nrow(architecture_plan))
  architecture_plan <- architecture_plan[, c("worker_id", "source_worker_id",
    setdiff(names(architecture_plan), c("worker_id", "source_worker_id"))), drop = FALSE]

  prior_plan <- app_read_csv(file.path(v8, "qualification_plan.csv"))
  if (nrow(prior_plan) != contract$prior_arms * contract$prior_replicates *
      length(contract$families) || length(unique(prior_plan$arm_id)) != contract$prior_arms) {
    stop("V12 prior packet does not match the frozen contract.", call. = FALSE)
  }
  prior_plan$source_worker_id <- prior_plan$worker_id
  prior_plan$worker_id <- seq_len(nrow(prior_plan))
  prior_plan <- prior_plan[, c("worker_id", "source_worker_id",
    setdiff(names(prior_plan), c("worker_id", "source_worker_id"))), drop = FALSE]

  contract_path <- app_write_csv(contract$table, file.path(root, "frozen_contract.csv"))
  source_path <- app_write_csv(receipts, file.path(root, "source_verification.csv"))
  plans <- c(
    architecture_context = app_joint_ptoa_freeze_plan(root, "architecture_context", context_plan),
    architecture_score = app_joint_ptoa_freeze_plan(root, "architecture_score", architecture_plan),
    prior_score = app_joint_ptoa_freeze_plan(root, "prior_score", prior_plan))
  readiness <- data.frame(status = "OPERATOR_ALIGNED_SELECTION_PREPARED",
    architecture_context_workers = nrow(context_plan),
    architecture_score_workers = nrow(architecture_plan), prior_score_workers = nrow(prior_plan),
    selection_uses_article_fixture = FALSE, model_refits_started = FALSE,
    automatic_downstream_launch = FALSE, stringsAsFactors = FALSE)
  readiness_path <- app_write_csv(readiness, file.path(root, "launch_readiness.csv"))
  manifest <- app_joint_shared_write_manifest(root, c(contract = contract_path,
    sources = source_path, plans, readiness = readiness_path),
    filename = "preparation_manifest.csv")
  if (any(!app_joint_shared_verify_manifest(root, manifest)$verified)) {
    stop("Operator-aligned preparation manifest failed.", call. = FALSE)
  }
  readiness
}

app_joint_ptoa_health <- function(root, stage) {
  spec <- app_joint_ptoa_stage_spec(stage)
  path <- file.path(root, spec[["plan"]])
  if (!file.exists(path)) return(data.frame(stage = stage, expected = 0L,
    completed = 0L, failed = 0L, remaining = 0L, status = "not_prepared"))
  plan <- app_read_csv(path)
  dirs <- vapply(plan[[spec[["id"]]]], function(id)
    app_joint_ptoa_worker_dir(root, stage, id), character(1L))
  done <- file.exists(file.path(dirs, "DONE")); failed <- file.exists(file.path(dirs, "FAILED"))
  data.frame(stage = stage, expected = nrow(plan), completed = sum(done), failed = sum(failed),
    remaining = sum(!(done | failed)), status = if (any(failed)) "failed" else if (all(done))
      "complete" else "running", stringsAsFactors = FALSE)
}

app_joint_ptoa_subset_oracle <- function(oracle, rows) {
  rows <- as.integer(rows)
  out <- oracle
  out$forecast_map <- oracle$forecast_map[rows, , drop = FALSE]
  out$sorted_response <- oracle$sorted_response[, rows, drop = FALSE]
  out$prefix_response <- oracle$prefix_response[, rows, drop = FALSE]
  out$true_q <- oracle$true_q[rows, , drop = FALSE]
  out$observed_y <- oracle$observed_y[rows]
  out
}

app_joint_ptoa_stack_independent <- function(fits, tau) {
  keys <- sprintf("%.2f", tau)
  if (!all(keys %in% names(fits))) stop("Independent fit packet lacks quantile levels.", call. = FALSE)
  fits <- fits[keys]
  list(beta_mean = unlist(lapply(fits, `[[`, "beta_mean"), use.names = FALSE),
    beta_cov = as.matrix(Matrix::bdiag(lapply(fits, function(x) as.matrix(x$beta_cov)))),
    alpha_mean = vapply(fits, function(x) as.numeric(x$alpha_mean[[1L]]), numeric(1L)),
    fits = fits)
}

app_joint_ptoa_fit_metrics <- function(design, fit, tau) {
  raw <- app_joint_qdesn_predict_fit(fit,
    design$Z[design$train_local, , drop = FALSE], tau)
  contracted <- app_joint_qdesn_apply_monotone_contract(raw, tau)
  error <- abs(contracted$qhat_contract -
    design$true_q[design$train_local, , drop = FALSE])
  bands <- list(lower = 1:2, middle = 3:5, upper = 6:7)
  values <- vapply(bands, function(index) mean(error[, index, drop = FALSE]), numeric(1L))
  data.frame(fit_mae = mean(error), lower_fit_mae = values[["lower"]],
    middle_fit_mae = values[["middle"]], upper_fit_mae = values[["upper"]],
    worst_band_fit_mae = max(values),
    fit_raw_crossing_pairs = sum(contracted$raw_crossing$n_crossing_pairs),
    fit_contract_crossing_pairs = sum(contracted$contract_crossing$n_crossing_pairs),
    stringsAsFactors = FALSE)
}

app_joint_ptoa_fixed_score <- function(context, fit, candidate, contract, seed) {
  design <- context$design
  M <- contract$selection_inner_paths
  set.seed(as.integer(seed))
  uniforms <- matrix(runif(M * nrow(design$forecast_map)), nrow = M)
  report_uniforms <- (seq_len(contract$selection_report_uniforms) - .5) /
    contract$selection_report_uniforms
  forecast <- app_joint_qmix_particle_forecast(design, context$fixture, candidate,
    matrix(fit$beta_mean, nrow = 1L), matrix(fit$alpha_mean, nrow = 1L),
    uniforms, M, contract$tail_rule, report_uniforms,
    contract$tail_cap_multiplier, particle_subsets = M %/% 2L)
  full <- app_joint_qmix_action_metrics(forecast$canonical_q, context$oracle,
    contract$tau, contract$weights)
  half <- app_joint_qmix_action_metrics(forecast$subset_q[[as.character(M %/% 2L)]],
    context$oracle, contract$tau, contract$weights)
  horizon <- design$forecast_map$horizon
  groups <- list(h1 = which(horizon == 1L), h2_5 = which(horizon >= 2L & horizon <= 5L),
    h6_15 = which(horizon >= 6L & horizon <= 15L),
    h16_30 = which(horizon >= 16L & horizon <= 30L))
  band_scores <- vapply(groups, function(rows) {
    app_joint_qmix_action_metrics(forecast$canonical_q[rows, , drop = FALSE],
      app_joint_ptoa_subset_oracle(context$oracle, rows), contract$tau,
      contract$weights)$origin_marginal_dgp_integrated_acrps[[1L]]
  }, numeric(1L))
  stability <- abs(full$origin_marginal_dgp_integrated_acrps -
    half$origin_marginal_dgp_integrated_acrps) /
    max(abs(full$origin_marginal_dgp_integrated_acrps), 1e-12)
  cbind(full, data.frame(score_1024 = half$origin_marginal_dgp_integrated_acrps,
    particle_relative_shift = stability,
    particle_stability_pass = stability <= contract$particle_tolerance,
    horizon1_score = band_scores[["h1"]], horizon2_5_score = band_scores[["h2_5"]],
    horizon6_15_score = band_scores[["h6_15"]],
    horizon16_30_score = band_scores[["h16_30"]], stringsAsFactors = FALSE),
    app_joint_ptoa_fit_metrics(design, fit, contract$tau), forecast$diagnostics)
}

app_joint_ptoa_internal_oracle_fixture <- function(selector_fixture, expected_seed) {
  registry <- selector_fixture$registry_row
  if (!is.data.frame(registry) || nrow(registry) != 1L ||
      !identical(as.integer(registry$seed[[1L]]), as.integer(expected_seed)) ||
      !identical(as.character(registry$scenario_id[[1L]]),
        as.character(selector_fixture$scenario_id))) {
    stop("Architecture selector fixture does not match its frozen DGP identity.",
      call. = FALSE)
  }
  full_fixture <- app_joint_qdesn_fixture_from_registry_row(registry)
  full_fixture$registry_row <- registry
  oracle_fixture <- app_joint_pht8_internal_oracle_fixture(full_fixture,
    selector_fixture)
  full_index <- as.integer(selector_fixture$detailed_split$full_time_index)
  if (length(full_index) != length(selector_fixture$y) ||
      any(!is.finite(full_index)) || anyDuplicated(full_index) ||
      min(full_index) < 1L || max(full_index) > length(oracle_fixture$y) ||
      !isTRUE(all.equal(as.numeric(selector_fixture$y),
        as.numeric(oracle_fixture$y[full_index]), tolerance = 0)) ||
      !isTRUE(all.equal(as.matrix(selector_fixture$true_q),
        as.matrix(oracle_fixture$true_q[full_index, , drop = FALSE]),
        tolerance = 0))) {
    stop("Reconstructed oracle fixture does not reproduce the frozen selector.",
      call. = FALSE)
  }
  oracle_fixture
}

app_joint_ptoa_build_architecture_context <- function(root, row) {
  contract <- app_joint_ptoa_read_contract(file.path(root, "frozen_contract.csv"))
  source <- app_joint_ptoa_source_root(root, "v6")
  fixture <- readRDS(file.path(source, "fixtures", row$fixture_basename[[1L]]))
  plan <- app_read_csv(file.path(root, "architecture_score_plan.csv"))
  candidate <- plan[plan$replicate_id == row$replicate_id[[1L]] &
    plan$candidate_id == contract$current_architecture, , drop = FALSE][1L, , drop = FALSE]
  base <- app_joint_sw_read_contract(file.path(source, "frozen_contract.csv"))
  design <- app_joint_pure_build_design(fixture, candidate, base, selector = TRUE)
  design$forecast_map <- app_joint_pht8_internal_forecast_map(design)
  oracle_fixture <- app_joint_ptoa_internal_oracle_fixture(fixture,
    row$dgp_seed[[1L]])
  if (max(design$forecast_map$full_time_index) > length(oracle_fixture$y) ||
      max(design$forecast_map$full_time_index) >
        max(fixture$detailed_split$full_time_index)) {
    stop("Architecture oracle map leaves the frozen internal-selection window.",
      call. = FALSE)
  }
  oracle_contract <- app_joint_pht8_read_contract(file.path(
    app_joint_ptoa_source_root(root, "v8"), "frozen_contract.csv"))
  oracle_contract$oracle_paths_per_shard <- contract$oracle_paths_per_shard
  oracle_contract$oracle_max_shards <- contract$oracle_max_shards
  oracle_contract$oracle_split_tolerance <- contract$oracle_split_tolerance
  oracle_contract$oracle_analytic_tolerance <- contract$oracle_analytic_tolerance
  context <- list(design = design, fixture = oracle_fixture, candidate = candidate)
  oracle <- app_joint_pht8_build_oracle(context, oracle_contract,
    204611290L + as.integer(row$replicate_id[[1L]]) * 10000L)
  list(selector_fixture = fixture, forecast_fixture = oracle_fixture,
    oracle = oracle, forecast_map = design$forecast_map,
    replicate_id = row$replicate_id[[1L]], dgp_seed = row$dgp_seed[[1L]])
}

app_joint_ptoa_seal_worker <- function(tmp, out, files) {
  manifest <- app_joint_shared_write_manifest(tmp, files)
  if (any(!app_joint_shared_verify_manifest(tmp, manifest)$verified)) {
    stop("Operator-aligned worker manifest failed.", call. = FALSE)
  }
  writeLines("completed", file.path(tmp, "DONE"))
  if (dir.exists(out)) unlink(out, recursive = TRUE, force = TRUE)
  if (!file.rename(tmp, out)) stop("Could not atomically publish worker.", call. = FALSE)
  invisible(out)
}

app_joint_ptoa_run_context <- function(root, worker_id) {
  root <- normalizePath(root, mustWork = TRUE)
  app_joint_ptoa_verify_plan(root, "architecture_context")
  plan <- app_read_csv(file.path(root, "architecture_context_plan.csv"))
  row <- plan[plan$worker_id == as.integer(worker_id), , drop = FALSE]
  if (nrow(row) != 1L) stop("Architecture context worker is not unique.", call. = FALSE)
  out <- app_joint_ptoa_worker_dir(root, "architecture_context", worker_id)
  if (file.exists(file.path(out, "DONE"))) return(invisible(out))
  tmp <- paste0(out, ".tmp_", Sys.getpid()); unlink(tmp, recursive = TRUE, force = TRUE); app_ensure_dir(tmp)
  captured <- tryCatch(app_joint_ptoa_build_architecture_context(root, row), error = identity)
  if (inherits(captured, "error")) {
    app_ensure_dir(out); writeLines(conditionMessage(captured), file.path(out, "failure.txt"))
    writeLines("failed", file.path(out, "FAILED")); unlink(tmp, recursive = TRUE, force = TRUE)
    stop(conditionMessage(captured), call. = FALSE)
  }
  context_path <- file.path(tmp, "context.rds"); saveRDS(captured, context_path, version = 3L, compress = "xz")
  summary <- data.frame(worker_id = worker_id, replicate_id = row$replicate_id,
    dgp_seed = row$dgp_seed, oracle_paths = captured$oracle$n_paths,
    oracle_status = captured$oracle$diagnostics$status,
    score_rows = nrow(captured$forecast_map), protected_rows_used = 0L,
    stringsAsFactors = FALSE)
  app_joint_ptoa_seal_worker(tmp, out, c(context = context_path,
    summary = app_write_csv(summary, file.path(tmp, "summary.csv"))))
}

app_joint_ptoa_architecture_context_path <- function(root, replicate_id) {
  plan <- app_read_csv(file.path(root, "architecture_context_plan.csv"))
  row <- plan[plan$replicate_id == replicate_id, , drop = FALSE]
  if (nrow(row) != 1L) stop("Architecture context cannot be resolved.", call. = FALSE)
  file.path(app_joint_ptoa_worker_dir(root, "architecture_context", row$worker_id), "context.rds")
}

app_joint_ptoa_run_score <- function(root, stage, worker_id) {
  root <- normalizePath(root, mustWork = TRUE)
  if (!stage %in% c("architecture_score", "prior_score")) stop("Unsupported score stage.", call. = FALSE)
  app_joint_ptoa_verify_plan(root, stage)
  contract <- app_joint_ptoa_read_contract(file.path(root, "frozen_contract.csv"))
  spec <- app_joint_ptoa_stage_spec(stage); plan <- app_read_csv(file.path(root, spec[["plan"]]))
  row <- plan[plan$worker_id == as.integer(worker_id), , drop = FALSE]
  if (nrow(row) != 1L) stop("Operator score worker is not unique.", call. = FALSE)
  out <- app_joint_ptoa_worker_dir(root, stage, worker_id)
  if (file.exists(file.path(out, "DONE"))) return(invisible(out))
  tmp <- paste0(out, ".tmp_", Sys.getpid()); unlink(tmp, recursive = TRUE, force = TRUE); app_ensure_dir(tmp)
  captured <- tryCatch({
    if (stage == "architecture_score") {
      context <- readRDS(app_joint_ptoa_architecture_context_path(root, row$replicate_id[[1L]]))
      source <- app_joint_ptoa_source_root(root, "v6")
      worker <- app_joint_ptoa_source_worker_dir(root, "v6", "seven", row$source_worker_id[[1L]])
      if (any(!app_joint_shared_verify_manifest(worker,
          file.path(worker, "artifact_manifest.csv"))$verified)) stop("V6 worker verification failed.")
      selector_fixture <- context$selector_fixture
      forecast_fixture <- context$forecast_fixture
      base <- app_joint_sw_read_contract(file.path(source, "frozen_contract.csv"))
      design <- app_joint_pure_build_design(selector_fixture, row, base, selector = TRUE)
      design$forecast_map <- context$forecast_map
      fit <- app_joint_ptoa_stack_independent(readRDS(file.path(worker, "fit_initializer.rds")), contract$tau)
      candidate <- row; context <- list(design = design,
        fixture = forecast_fixture, oracle = context$oracle)
      seed <- 204700000L + as.integer(row$replicate_id[[1L]]) * 1009L
    } else {
      worker <- app_joint_ptoa_source_worker_dir(root, "v8", "qualification", row$source_worker_id[[1L]])
      if (any(!app_joint_shared_verify_manifest(worker,
          file.path(worker, "artifact_manifest.csv"))$verified)) stop("V12 worker verification failed.")
      source <- app_joint_ptoa_source_root(root, "v8")
      context <- readRDS(app_joint_pht8_context_path(source, row$context_id[[1L]]))
      context$oracle <- app_joint_qmix_align_oracle(context$oracle, context$fixture,
        context$design$forecast_map)
      fit <- readRDS(file.path(worker, "fit.rds")); candidate <- context$candidate
      seed <- 204800000L + as.integer(row$context_id[[1L]]) * 1009L
    }
    score <- app_joint_ptoa_fixed_score(context, fit, candidate, contract, seed)
    score$worker_id <- worker_id; score$stage <- stage
    score$source_worker_id <- row$source_worker_id
    if (stage == "architecture_score") {
      score$candidate_id <- row$candidate_id; score$replicate_id <- row$replicate_id
      score$likelihood_family <- "AL"; score$arm_id <- NA_character_
    } else {
      score$candidate_id <- contract$current_architecture; score$replicate_id <- row$context_id
      score$likelihood_family <- row$likelihood_family; score$arm_id <- row$arm_id
    }
    list(score = score)
  }, error = identity)
  if (inherits(captured, "error")) {
    app_ensure_dir(out); writeLines(conditionMessage(captured), file.path(out, "failure.txt"))
    writeLines("failed", file.path(out, "FAILED")); unlink(tmp, recursive = TRUE, force = TRUE)
    stop(conditionMessage(captured), call. = FALSE)
  }
  app_joint_ptoa_seal_worker(tmp, out, c(summary = app_write_csv(captured$score,
    file.path(tmp, "summary.csv"))))
}

app_joint_ptoa_collect <- function(root, stage) {
  health <- app_joint_ptoa_health(root, stage)
  if (health$failed != 0L || health$remaining != 0L || health$completed != health$expected) {
    stop(sprintf("Stage %s is incomplete.", stage), call. = FALSE)
  }
  plan <- app_read_csv(file.path(root, app_joint_ptoa_stage_spec(stage)[["plan"]]))
  app_bind_rows_fill(lapply(plan$worker_id, function(id) {
    worker <- app_joint_ptoa_worker_dir(root, stage, id)
    if (any(!app_joint_shared_verify_manifest(worker,
        file.path(worker, "artifact_manifest.csv"))$verified)) stop("Worker manifest failed.")
    app_read_csv(file.path(worker, "summary.csv"))
  }))
}

app_joint_ptoa_aggregate <- function(scores, keys) {
  groups <- split(scores, interaction(scores[, keys, drop = FALSE], drop = TRUE, lex.order = TRUE))
  app_bind_rows_fill(lapply(groups, function(x) {
    meta <- x[1L, keys, drop = FALSE]
    cbind(meta, data.frame(replicates = nrow(x),
      score_mean = mean(x$origin_marginal_dgp_integrated_acrps),
      score_sd = stats::sd(x$origin_marginal_dgp_integrated_acrps),
      score_q025 = stats::quantile(x$origin_marginal_dgp_integrated_acrps, .025, names = FALSE),
      score_q975 = stats::quantile(x$origin_marginal_dgp_integrated_acrps, .975, names = FALSE),
      fit_mae_mean = mean(x$fit_mae), lower_fit_mae_mean = mean(x$lower_fit_mae),
      middle_fit_mae_mean = mean(x$middle_fit_mae), upper_fit_mae_mean = mean(x$upper_fit_mae),
      worst_band_fit_mae_mean = mean(x$worst_band_fit_mae),
      horizon1_score_mean = mean(x$horizon1_score), horizon2_5_score_mean = mean(x$horizon2_5_score),
      horizon6_15_score_mean = mean(x$horizon6_15_score), horizon16_30_score_mean = mean(x$horizon16_30_score),
      maximum_particle_relative_shift = max(x$particle_relative_shift),
      particle_stability_all = all(app_as_bool_vec(x$particle_stability_pass)),
      contract_crossings = sum(x$contract_crossing_pairs), finite_all = all(is.finite(
        unlist(x[, c("origin_marginal_dgp_integrated_acrps", "fit_mae"), drop = FALSE]))),
      stringsAsFactors = FALSE))
  }))
}

app_joint_ptoa_matched_favorable <- function(scores, key, value, reference) {
  candidate <- scores[scores[[key]] == value, c("replicate_id",
    "origin_marginal_dgp_integrated_acrps"), drop = FALSE]
  parity <- scores[scores[[key]] == reference, c("replicate_id",
    "origin_marginal_dgp_integrated_acrps"), drop = FALSE]
  names(candidate)[[2L]] <- "candidate"; names(parity)[[2L]] <- "parity"
  paired <- merge(candidate, parity, by = "replicate_id", all = FALSE)
  sum(paired$candidate < paired$parity)
}

app_joint_ptoa_fit_gate <- function(aggregate, reference, contract) {
  metrics <- c("fit_mae_mean", "lower_fit_mae_mean", "middle_fit_mae_mean",
    "upper_fit_mae_mean", "worst_band_fit_mae_mean")
  if (nrow(reference) != 1L) stop("Selection reference is not unique.", call. = FALSE)
  pass <- rep(TRUE, nrow(aggregate))
  for (metric in metrics) {
    limit <- reference[[metric]][[1L]] * (1 + contract$fit_relative_margin) +
      contract$fit_absolute_margin
    pass <- pass & aggregate[[metric]] <= limit
  }
  pass & aggregate$finite_all & aggregate$particle_stability_all &
    aggregate$contract_crossings <= contract$maximum_crossings
}

app_joint_ptoa_finalize_architecture <- function(root) {
  contract <- app_joint_ptoa_read_contract(file.path(root, "frozen_contract.csv"))
  scores <- app_joint_ptoa_collect(root, "architecture_score")
  aggregate <- app_joint_ptoa_aggregate(scores, "candidate_id")
  reference <- aggregate[aggregate$candidate_id == contract$current_architecture, , drop = FALSE]
  aggregate$fit_eligible <- app_joint_ptoa_fit_gate(aggregate, reference, contract)
  aggregate$favorable_vs_current <- vapply(aggregate$candidate_id, function(id)
    app_joint_ptoa_matched_favorable(scores, "candidate_id", id,
      contract$current_architecture), integer(1L))
  eligible <- aggregate[aggregate$fit_eligible, , drop = FALSE]
  eligible <- eligible[order(eligible$score_mean, eligible$worst_band_fit_mae_mean,
    eligible$candidate_id), , drop = FALSE]
  if (!nrow(eligible)) stop("No architecture survives the operator-aligned fit gate.", call. = FALSE)
  challenger <- eligible[1L, , drop = FALSE]
  promote <- challenger$candidate_id != contract$current_architecture &&
    challenger$score_mean < reference$score_mean - contract$minimum_improvement &&
    challenger$favorable_vs_current >= contract$minimum_favorable
  selected <- if (promote) challenger$candidate_id else contract$current_architecture
  decision <- data.frame(status = "ARCHITECTURE_OPERATOR_RERANK_COMPLETE",
    selected_candidate_id = selected, current_candidate_id = contract$current_architecture,
    selected_changed = selected != contract$current_architecture,
    selection_uses_article_fixture = FALSE, stringsAsFactors = FALSE)
  files <- c(scores = app_write_csv(scores, file.path(root, "architecture_operator_scores.csv")),
    aggregate = app_write_csv(aggregate, file.path(root, "architecture_operator_aggregate.csv")),
    decision = app_write_csv(decision, file.path(root, "architecture_operator_decision.csv")))
  app_joint_shared_write_manifest(root, files, filename = "architecture_finalization_manifest.csv")
  decision
}

app_joint_ptoa_finalize_prior <- function(root) {
  contract <- app_joint_ptoa_read_contract(file.path(root, "frozen_contract.csv"))
  scores <- app_joint_ptoa_collect(root, "prior_score")
  aggregate <- app_joint_ptoa_aggregate(scores, c("likelihood_family", "arm_id"))
  decision_rows <- vector("list", length(contract$families))
  for (family_index in seq_along(contract$families)) {
    family <- contract$families[[family_index]]
    x <- aggregate[aggregate$likelihood_family == family, , drop = FALSE]
    raw <- scores[scores$likelihood_family == family, , drop = FALSE]
    current <- if (family == "AL") contract$current_al_arm else contract$current_exal_arm
    reference <- x[x$arm_id == current, , drop = FALSE]
    x$fit_eligible <- app_joint_ptoa_fit_gate(x, reference, contract)
    x$favorable_vs_current <- vapply(x$arm_id, function(id)
      app_joint_ptoa_matched_favorable(raw, "arm_id", id, current), integer(1L))
    index <- aggregate$likelihood_family == family
    aggregate[index, "fit_eligible"] <- x$fit_eligible
    aggregate[index, "favorable_vs_current"] <- x$favorable_vs_current
    eligible <- x[x$fit_eligible, , drop = FALSE]
    eligible <- eligible[order(eligible$score_mean, eligible$worst_band_fit_mae_mean,
      eligible$arm_id), , drop = FALSE]
    if (!nrow(eligible)) stop(sprintf("No %s prior survives the fit gate.", family), call. = FALSE)
    challenger <- eligible[1L, , drop = FALSE]
    promote <- challenger$arm_id != current && challenger$score_mean <
      reference$score_mean - contract$minimum_improvement &&
      challenger$favorable_vs_current >= contract$minimum_favorable
    decision_rows[[family_index]] <- data.frame(likelihood_family = family,
      selected_arm_id = if (promote) challenger$arm_id else current,
      current_arm_id = current, selected_changed = if (promote) TRUE else FALSE,
      selection_uses_article_fixture = FALSE, stringsAsFactors = FALSE)
  }
  decisions <- app_bind_rows_fill(decision_rows)
  files <- c(scores = app_write_csv(scores, file.path(root, "prior_operator_scores.csv")),
    aggregate = app_write_csv(aggregate, file.path(root, "prior_operator_aggregate.csv")),
    decision = app_write_csv(decisions, file.path(root, "prior_operator_decision.csv")))
  app_joint_shared_write_manifest(root, files, filename = "prior_finalization_manifest.csv")
  decisions
}

app_joint_ptoa_finalize_selection <- function(root) {
  contract <- app_joint_ptoa_read_contract(file.path(root, "frozen_contract.csv"))
  architecture <- app_read_csv(file.path(root, "architecture_operator_decision.csv"))
  priors <- app_read_csv(file.path(root, "prior_operator_decision.csv"))
  if (nrow(architecture) != 1L || nrow(priors) != 2L) stop("Selection decisions are incomplete.", call. = FALSE)
  selected_candidate <- architecture$selected_candidate_id[[1L]]
  v6_plan <- app_read_csv(file.path(root, "architecture_score_plan.csv"))
  candidate <- v6_plan[v6_plan$candidate_id == selected_candidate, , drop = FALSE][1L, , drop = FALSE]
  arms <- app_read_csv(file.path(app_joint_ptoa_source_root(root, "v8"), "frozen_prior_arms.csv"))
  selected_arms <- arms[match(priors$selected_arm_id, arms$arm_id), , drop = FALSE]
  selected_arms$likelihood_family <- priors$likelihood_family
  if (nrow(selected_arms) != length(contract$families) || anyNA(selected_arms$arm_id)) {
    stop("Selected family-specific prior arms cannot be resolved.", call. = FALSE)
  }
  same_architecture <- identical(selected_candidate, contract$current_architecture)
  status <- if (same_architecture) "OPERATOR_ALIGNED_SELECTION_COMPLETE_FINAL_REFIT_AUTHORIZED" else
    "OPERATOR_ALIGNED_SELECTION_COMPLETE_NEW_ARCHITECTURE_PRIOR_REFIT_REQUIRED"
  decision <- data.frame(status = status, selected_candidate_id = selected_candidate,
    selected_al_arm = priors$selected_arm_id[priors$likelihood_family == "AL"],
    selected_exal_arm = priors$selected_arm_id[priors$likelihood_family == "exAL"],
    final_refit_authorized = same_architecture, article_authority_changed = FALSE,
    stringsAsFactors = FALSE)
  files <- c(candidate = app_write_csv(candidate, file.path(root, "frozen_selected_candidate.csv")),
    arms = app_write_csv(selected_arms, file.path(root, "frozen_selected_prior_arms.csv")),
    decision = app_write_csv(decision, file.path(root, "selection_decision.csv")))
  app_joint_shared_write_manifest(root, files, filename = "selection_manifest.csv")
  writeLines(status, file.path(root, "SELECTION_STATUS.txt"))
  decision
}

app_joint_ptoa_transfer_inventory <- function(root) {
  files <- list.files(root, recursive = TRUE, full.names = TRUE, all.files = FALSE)
  files <- files[file.info(files)$isdir %in% FALSE]
  files <- files[basename(files) != "transfer_inventory.csv"]
  data.frame(relative_path = substring(files, nchar(root) + 2L),
    size_bytes = as.numeric(file.info(files)$size),
    sha256 = unname(tools::sha256sum(files)), stringsAsFactors = FALSE) |>
    app_write_csv(file.path(root, "transfer_inventory.csv"))
}
