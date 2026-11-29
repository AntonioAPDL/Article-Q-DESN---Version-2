# Protected confirmation of the recursive predictive-mixture forecast operator.

app_joint_qmixpc_contract_path <- function() app_path(
  "application/config/joint_qdesn_recursive_predictive_mixture_protected_v1_contract.csv")

app_joint_qmixpc_read_contract <- function(path = app_joint_qmixpc_contract_path()) {
  tab <- app_read_csv(path)
  if (!identical(names(tab), c("name", "value")) || anyDuplicated(tab$name)) {
    stop("Protected predictive-mixture contract is malformed.", call. = FALSE)
  }
  value <- function(name) {
    row <- tab[tab$name == name, , drop = FALSE]
    if (nrow(row) != 1L) stop(sprintf("Protected contract lacks '%s'.", name), call. = FALSE)
    as.character(row$value[[1L]])
  }
  nums <- function(name) as.numeric(strsplit(value(name), ";", fixed = TRUE)[[1L]])
  bool <- function(name) identical(tolower(value(name)), "true")
  out <- list(table = tab, version = value("contract_version"), run_tag = value("run_tag"),
    source_branch = value("source_branch"), source_head = value("source_head"),
    source_runtime_tag = value("source_runtime_tag"),
    source_inventory_sha256 = value("source_transfer_inventory_sha256"),
    development_branch = value("development_branch"),
    development_head = value("development_head"),
    development_inventory_sha256 = value("development_transfer_inventory_sha256"),
    scenario_id = value("scenario_id"), seed_offsets = as.integer(nums("fresh_seed_offsets")),
    expected_dgp_seeds = as.integer(nums("expected_dgp_seeds")),
    replicates = as.integer(value("replicates")),
    likelihood_families = strsplit(value("likelihood_families"), ";", fixed = TRUE)[[1L]],
    selected_al_arm = value("selected_al_arm"), selected_exal_arm = value("selected_exal_arm"),
    tau = nums("quantile_grid"), weights = nums("trapezoidal_weights"),
    origins = as.integer(value("forecast_origins")), horizons = as.integer(value("forecast_horizons")),
    score_rows = as.integer(value("score_rows")), tail_rule = value("tail_rule"),
    tail_cap_multiplier = as.numeric(value("tail_slope_cap_multiplier")),
    posterior_draws = as.integer(value("posterior_draws")), inner_paths = as.integer(value("inner_paths_per_draw")),
    posterior_particles = as.integer(value("posterior_particles")),
    report_uniform_count = as.integer(value("report_uniform_count")),
    chains_per_cell = as.integer(value("chains_per_cell")),
    al_n_iter = as.integer(value("al_n_iter")), al_burn = as.integer(value("al_burn")),
    exal_n_iter = as.integer(value("exal_n_iter")), exal_burn = as.integer(value("exal_burn")),
    thin = as.integer(value("thin")), exal_method = value("exal_method"),
    al_sigma_support = value("al_sigma_support"), primary_score = value("primary_score"),
    minimum_favorable = as.integer(value("minimum_favorable_replicates")),
    minimum_mean_improvement = as.numeric(value("minimum_mean_improvement")),
    maximum_contract_crossings = as.integer(value("maximum_contract_crossings")),
    functional_rhat_review = as.numeric(value("functional_rhat_review")),
    scalar_mixing_is_hard_gate = bool("scalar_mixing_is_hard_gate"),
    article_fixture_forbidden = bool("article_fixture_forbidden"),
    dense_grid_forbidden = bool("dense_grid_forbidden"), retuning_forbidden = bool("retuning_forbidden"),
    max_workers = as.integer(value("maximum_physical_workers")),
    min_data_free_gib = as.numeric(value("minimum_data_free_gib")),
    min_memory_gib = as.numeric(value("minimum_available_memory_gib")),
    automatic_article_promotion = bool("automatic_article_promotion"))
  valid <- identical(out$version, "joint_qdesn_recursive_predictive_mixture_protected_v1") &&
    identical(out$seed_offsets, 93000:93002) && identical(out$expected_dgp_seeds, 202724600:202724602) &&
    out$replicates == 3L && identical(out$likelihood_families, c("AL", "exAL")) &&
    identical(out$tau, c(.05, .10, .25, .50, .75, .90, .95)) &&
    abs(sum(out$weights) - .9) < 1e-12 && out$posterior_draws * out$inner_paths == out$posterior_particles &&
    out$posterior_draws %% out$chains_per_cell == 0L && out$exal_method == "M0_v_collapsed_support_logit" &&
    out$al_sigma_support == "(0,Inf)" && out$minimum_favorable == 2L &&
    !out$scalar_mixing_is_hard_gate && out$article_fixture_forbidden && out$dense_grid_forbidden &&
    out$retuning_forbidden && !out$automatic_article_promotion
  if (!valid) stop("Protected predictive-mixture scientific contract is invalid.", call. = FALSE)
  out
}

app_joint_qmixpc_verify_inventory <- function(root, expected_sha256) {
  path <- file.path(root, "transfer_inventory.csv")
  if (!file.exists(path) || app_sha256_file(path) != expected_sha256) {
    stop("Frozen source transfer-inventory identity failed.", call. = FALSE)
  }
  inv <- app_read_csv(path)
  paths <- file.path(root, inv$relative_path)
  if (any(!file.exists(paths)) || any(as.numeric(file.info(paths)$size) != inv$size_bytes) ||
      any(tolower(unname(tools::sha256sum(paths))) != tolower(inv$sha256))) {
    stop("Frozen source runtime verification failed.", call. = FALSE)
  }
  invisible(inv)
}

app_joint_qmixpc_copy_source <- function(source_root, root) {
  direct <- c("frozen_contract.csv", "frozen_candidate.csv", "frozen_prior_arms.csv")
  imported <- c("frozen_contract.csv", "frozen_registry.csv", "derived_dgp_registry.csv")
  app_ensure_dir(root); app_ensure_dir(file.path(root, "imported_sources"))
  for (name in direct) if (!file.copy(file.path(source_root, name), file.path(root, name))) {
    stop(sprintf("Could not freeze source file %s.", name), call. = FALSE)
  }
  for (name in imported) if (!file.copy(file.path(source_root, "imported_sources", name),
      file.path(root, "imported_sources", name))) {
    stop(sprintf("Could not freeze imported source file %s.", name), call. = FALSE)
  }
  paths <- c(file.path(root, direct), file.path(root, "imported_sources", imported))
  data.frame(relative_path = substring(paths, nchar(root) + 2L),
    sha256 = unname(tools::sha256sum(paths)), stringsAsFactors = FALSE)
}

app_joint_qmixpc_prepare <- function(source_root, root) {
  contract <- app_joint_qmixpc_read_contract()
  if (dir.exists(root) && length(list.files(root, all.files = TRUE, no.. = TRUE))) {
    stop("Protected confirmation requires a new empty runtime root.", call. = FALSE)
  }
  app_joint_qmixpc_verify_inventory(source_root, contract$source_inventory_sha256)
  source_files <- app_joint_qmixpc_copy_source(source_root, root)
  v8 <- app_joint_pht8_read_contract(file.path(root, "frozen_contract.csv"))
  if (v8$scenario_id != contract$scenario_id || v8$exal_method != contract$exal_method) {
    stop("Frozen V8 source contract is incompatible.", call. = FALSE)
  }
  registry <- app_read_csv(file.path(root, "imported_sources", "frozen_registry.csv"))
  seed_base <- as.integer(registry$selector_seed_base[registry$scenario_id == contract$scenario_id])
  dgp_seeds <- seed_base + contract$seed_offsets
  if (!identical(dgp_seeds, contract$expected_dgp_seeds)) stop("Fresh DGP seed derivation changed.", call. = FALSE)
  contexts <- data.frame(worker_id = seq_len(contract$replicates), context_id = seq_len(contract$replicates),
    panel = "protected_confirmation", replicate_id = seq_len(contract$replicates), dgp_seed = dgp_seeds,
    stringsAsFactors = FALSE)
  arms <- app_read_csv(file.path(root, "frozen_prior_arms.csv"))
  selected_ids <- c(AL = contract$selected_al_arm, exAL = contract$selected_exal_arm)
  qrows <- lapply(seq_len(nrow(contexts)), function(i) lapply(contract$likelihood_families, function(family) {
    arm <- arms[arms$arm_id == selected_ids[[family]], , drop = FALSE]
    if (nrow(arm) != 1L) stop("Selected frozen prior arm is absent.", call. = FALSE)
    cbind(context_id = contexts$context_id[[i]], likelihood_family = family, arm)
  }))
  qualification <- app_bind_rows_fill(unlist(qrows, recursive = FALSE)); qualification$worker_id <- seq_len(nrow(qualification))
  qualification <- qualification[, c("worker_id", setdiff(names(qualification), "worker_id")), drop = FALSE]
  mrows <- list(); at <- 0L
  for (i in seq_len(nrow(qualification))) for (chain in seq_len(contract$chains_per_cell)) {
    at <- at + 1L; row <- qualification[i, , drop = FALSE]
    row$vb_worker_id <- row$worker_id; row$chain_id <- chain
    row$chain_seed <- 891000000L + at * 1009L; row$chain_start_seed <- 892000000L + at * 1013L
    family <- row$likelihood_family[[1L]]
    row$n_iter <- if (family == "AL") contract$al_n_iter else contract$exal_n_iter
    row$burn <- if (family == "AL") contract$al_burn else contract$exal_burn
    row$thin <- contract$thin; row$n_keep <- ceiling((row$n_iter - row$burn) / row$thin)
    mrows[[at]] <- row
  }
  mcmc <- app_bind_rows_fill(mrows); mcmc$worker_id <- seq_len(nrow(mcmc))
  score <- unique(mcmc[, c("context_id", "likelihood_family", "arm_id"), drop = FALSE])
  score <- score[order(score$context_id, score$likelihood_family), , drop = FALSE]
  score$worker_id <- seq_len(nrow(score)); score$chain_worker_ids <- vapply(seq_len(nrow(score)), function(i) {
    paste(mcmc$worker_id[mcmc$context_id == score$context_id[[i]] &
      mcmc$likelihood_family == score$likelihood_family[[i]]], collapse = ";")
  }, character(1L))
  app_joint_pht8_freeze_plan(root, "qualification_context", contexts)
  app_joint_pht8_freeze_plan(root, "qualification", qualification)
  app_joint_pht8_freeze_plan(root, "mcmc", mcmc)
  app_joint_pht8_freeze_plan(root, "mcmc_score", score)
  files <- c(contract = app_write_csv(contract$table, file.path(root, "protected_contract.csv")),
    source = app_write_csv(source_files, file.path(root, "source_files.csv")),
    contexts = file.path(root, "qualification_context_plan.csv"),
    qualification = file.path(root, "qualification_plan.csv"), mcmc = file.path(root, "mcmc_plan.csv"),
    score = file.path(root, "mcmc_score_plan.csv"),
    git = app_write_csv(app_joint_shared_git_state(), file.path(root, "source_git_state.csv")))
  readiness <- data.frame(status = "PROTECTED_CONFIRMATION_FROZEN_CONTEXT_READY",
    context_workers = nrow(contexts), vb_workers = nrow(qualification), mcmc_workers = nrow(mcmc),
    score_workers = nrow(score), protected_dgp_replicates = contract$replicates,
    article_fixture_used = FALSE, retuning_performed = FALSE, stringsAsFactors = FALSE)
  files <- c(files, readiness = app_write_csv(readiness, file.path(root, "launch_readiness.csv")))
  manifest <- app_joint_shared_write_manifest(root, files, filename = "preparation_manifest.csv")
  if (any(!app_joint_shared_verify_manifest(root, manifest)$verified)) stop("Preparation manifest failed.", call. = FALSE)
  readiness
}

app_joint_qmixpc_stage_health <- function(root, stage) app_joint_pht8_health(root, stage)

app_joint_qmixpc_finalize_mcmc <- function(root) {
  summary <- app_joint_pht8_collect(root, "mcmc")
  plan <- app_read_csv(file.path(root, "mcmc_plan.csv")); contract <- app_joint_qmixpc_read_contract(file.path(root, "protected_contract.csv"))
  score <- app_read_csv(file.path(root, "mcmc_score_plan.csv"))
  for (i in seq_len(nrow(score))) {
    x <- summary[summary$context_id == score$context_id[[i]] &
      summary$likelihood_family == score$likelihood_family[[i]], , drop = FALSE]
    app_joint_pht8_validate_chain_metadata(x, score$likelihood_family[[i]], score$arm_id[[i]], contract$chains_per_cell)
  }
  if (any(summary$likelihood_family == "exAL" & summary$inference_method_id != contract$exal_method) ||
      any(summary$sigma_support != "(0,Inf)")) stop("Protected chain kernel identity failed.", call. = FALSE)
  decision <- data.frame(status = "PROTECTED_MCMC_COMPLETE_SCORE_AUTHORIZED",
    mcmc_workers = nrow(summary), failures = 0L, stringsAsFactors = FALSE)
  files <- c(summary = app_write_csv(summary, file.path(root, "mcmc_summary.csv")),
    decision = app_write_csv(decision, file.path(root, "mcmc_decision.csv")))
  app_joint_shared_write_manifest(root, files, filename = "mcmc_finalization_manifest.csv")
  decision
}

app_joint_qmixpc_score_summary <- function(draws, policy) {
  score <- draws$origin_marginal_dgp_integrated_acrps
  data.frame(policy = policy, posterior_score_mean = mean(score), posterior_score_median = stats::median(score),
    posterior_score_lower = stats::quantile(score, .025, names = FALSE),
    posterior_score_upper = stats::quantile(score, .975, names = FALSE),
    posterior_score_interval_width = diff(stats::quantile(score, c(.025, .975), names = FALSE)),
    stringsAsFactors = FALSE)
}

app_joint_qmixpc_long_paths <- function(q, context, policy) {
  map <- context$design$forecast_map
  app_bind_rows_fill(lapply(seq_along(context$design$tau), function(k) data.frame(
    origin_index = map$origin_index, horizon = map$horizon, full_time_index = map$full_time_index,
    tau = context$design$tau[[k]], policy = policy, qhat = q[, k],
    qtrue = context$oracle$true_q[, k], observed_y = context$oracle$observed_y,
    stringsAsFactors = FALSE)))
}

app_joint_qmixpc_functional_diagnostics <- function(posterior_q, chain_id, tau, policy) {
  if (length(dim(posterior_q)) != 3L || dim(posterior_q)[[3L]] != length(chain_id) ||
      dim(posterior_q)[[2L]] != length(tau)) {
    stop("Posterior quantile functionals do not align.", call. = FALSE)
  }
  chains <- sort(unique(chain_id))
  if (length(chains) < 2L || length(unique(table(chain_id))) != 1L) {
    stop("Posterior functional chains are incomplete or unbalanced.", call. = FALSE)
  }
  probes <- unique(round(seq(1, dim(posterior_q)[[1L]],
    length.out = min(9L, dim(posterior_q)[[1L]]))))
  rows <- lapply(seq_along(tau), function(k) lapply(probes, function(t) {
    values <- posterior_q[t, k, ]
    matrix_by_chain <- do.call(cbind, lapply(chains, function(chain)
      values[chain_id == chain]))
    split <- app_joint_exqdesn_split_chains(matrix_by_chain)
    data.frame(policy = policy, forecast_row = t, tau = tau[[k]],
      rank_rhat = app_joint_exqdesn_classic_rhat(
        app_joint_exqdesn_rank_normalize(split)),
      folded_rhat = app_joint_exqdesn_classic_rhat(
        app_joint_exqdesn_rank_normalize(abs(split - stats::median(split)))),
      stringsAsFactors = FALSE)
  }))
  app_bind_rows_fill(unlist(rows, recursive = FALSE))
}

app_joint_qmixpc_run_score <- function(root, worker_id) {
  plan <- app_read_csv(file.path(root, "mcmc_score_plan.csv")); row <- plan[plan$worker_id == as.integer(worker_id), , drop = FALSE]
  if (nrow(row) != 1L) stop("Protected score worker is not unique.", call. = FALSE)
  out <- app_joint_pht8_worker_dir(root, "mcmc_score", worker_id)
  if (file.exists(file.path(out, "DONE"))) return(invisible(out))
  tmp <- paste0(out, ".tmp_", Sys.getpid()); unlink(tmp, recursive = TRUE, force = TRUE); app_ensure_dir(tmp)
  contract <- app_joint_qmixpc_read_contract(file.path(root, "protected_contract.csv"))
  v8 <- app_joint_pht8_read_contract(file.path(root, "frozen_contract.csv"))
  context <- readRDS(app_joint_pht8_context_path(root, row$context_id[[1L]]))
  context$oracle <- app_joint_qmix_align_oracle(context$oracle, context$fixture, context$design$forecast_map)
  ids <- as.integer(strsplit(row$chain_worker_ids[[1L]], ";", fixed = TRUE)[[1L]])
  dirs <- vapply(ids, function(id) app_joint_pht8_worker_dir(root, "mcmc", id), character(1L))
  frames <- lapply(dirs, function(path) app_read_csv(file.path(path, "posterior_draws.csv.gz")))
  metadata <- app_bind_rows_fill(lapply(dirs, function(path) app_read_csv(file.path(path, "summary.csv"))))
  app_joint_pht8_validate_chain_metadata(metadata, row$likelihood_family[[1L]], row$arm_id[[1L]], contract$chains_per_cell)
  beta_all <- do.call(rbind, lapply(frames, app_joint_recursive_select_block, block = "beta"))
  alpha_all <- do.call(rbind, lapply(frames, app_joint_recursive_select_block, block = "alpha"))
  chain_id <- rep(seq_along(frames), vapply(frames, nrow, integer(1L)))
  source_index <- unlist(lapply(frames, function(x) x$draw_index), use.names = FALSE)
  per_chain <- contract$posterior_draws %/% contract$chains_per_cell
  outer <- unlist(lapply(split(seq_along(chain_id), chain_id), function(index)
    index[app_joint_qdesn_postscore_even_indices(length(index), per_chain)]), use.names = FALSE)
  beta <- beta_all[outer, , drop = FALSE]; alpha <- alpha_all[outer, , drop = FALSE]
  outer_chain <- chain_id[outer]; outer_source <- source_index[outer]
  particle_index <- rep(seq_len(nrow(beta)), each = contract$inner_paths)
  seed <- 1911290000L + row$context_id[[1L]] * 10000L +
    if (row$likelihood_family[[1L]] == "exAL") 5000L else 0L
  set.seed(seed); uniforms <- matrix(runif(contract$posterior_particles * contract$score_rows),
    nrow = contract$posterior_particles)
  mean_state <- app_joint_recursive_mean_design(context$design, context$fixture, context$candidate,
    beta[particle_index, , drop = FALSE], alpha[particle_index, , drop = FALSE], uniforms,
    half_assignment = app_joint_recursive_half_assignment(outer_chain[particle_index]),
    diagnostic_group = outer_chain[particle_index])
  current_q <- app_joint_qdesn_predict_fit(list(beta_mean = colMeans(beta), alpha_mean = colMeans(alpha)),
    mean_state$mean_design, contract$tau)
  current_q <- app_joint_qmix_contract_rows(current_q, contract$tau)
  current_draws <- app_joint_recursive_score_draws(mean_state$mean_design, beta, alpha,
    context$oracle, contract$tau, contract$weights, 100L, outer_chain, outer_source)
  current_draws$policy <- "current_mean_state"
  current_posterior <- array(NA_real_, dim = c(contract$score_rows,
    length(contract$tau), nrow(beta)))
  p <- ncol(mean_state$mean_design)
  for (k in seq_along(contract$tau)) {
    cols <- ((k - 1L) * p + 1L):(k * p)
    current_posterior[, k, ] <- t(beta[, cols, drop = FALSE] %*%
      t(mean_state$mean_design) + alpha[, k])
  }
  report_uniforms <- (seq_len(contract$report_uniform_count) - .5) / contract$report_uniform_count
  candidate <- app_joint_qmix_particle_forecast(context$design, context$fixture, context$candidate,
    beta, alpha, uniforms, contract$inner_paths, contract$tail_rule, report_uniforms,
    contract$tail_cap_multiplier)
  candidate_draws <- app_joint_qmix_posterior_score_draws(candidate$posterior_q,
    context$oracle, contract$tau, contract$weights)
  candidate_draws$chain_id <- outer_chain; candidate_draws$source_draw_index <- outer_source
  candidate_draws$policy <- "posterior_predictive_mixture"
  functionals <- rbind(
    app_joint_qmixpc_functional_diagnostics(current_posterior, outer_chain,
      contract$tau, "current_mean_state"),
    app_joint_qmixpc_functional_diagnostics(candidate$posterior_q, outer_chain,
      contract$tau, "posterior_predictive_mixture"))
  current_metric <- app_joint_qmix_action_metrics(current_q, context$oracle, contract$tau, contract$weights)
  candidate_metric <- app_joint_qmix_action_metrics(candidate$canonical_q, context$oracle, contract$tau, contract$weights)
  summaries <- rbind(app_joint_qmixpc_score_summary(current_draws, "current_mean_state"),
    app_joint_qmixpc_score_summary(candidate_draws, "posterior_predictive_mixture"))
  metric <- rbind(cbind(policy = "current_mean_state", current_metric),
    cbind(policy = "posterior_predictive_mixture", candidate_metric))
  summary <- merge(summaries, metric, by = "policy", sort = FALSE)
  summary$worker_id <- worker_id; summary$context_id <- row$context_id; summary$replicate_id <- row$context_id
  summary$likelihood_family <- row$likelihood_family; summary$arm_id <- row$arm_id
  policy_rhat <- c(current_mean_state =
    app_joint_exqdesn_modern_diagnostics(do.call(cbind, split(current_draws$origin_marginal_dgp_integrated_acrps,
      current_draws$chain_id)))$rank_rhat,
    posterior_predictive_mixture =
    app_joint_exqdesn_modern_diagnostics(do.call(cbind, split(candidate_draws$origin_marginal_dgp_integrated_acrps,
      candidate_draws$chain_id)))$rank_rhat)
  summary$score_rank_rhat <- unname(policy_rhat[summary$policy])
  summary$quantile_functional_max_rhat <- vapply(summary$policy, function(policy) {
    x <- functionals[functionals$policy == policy, , drop = FALSE]
    max(x$rank_rhat, x$folded_rhat)
  }, numeric(1L))
  fit_raw <- app_joint_qdesn_predict_fit(list(beta_mean = colMeans(beta), alpha_mean = colMeans(alpha)),
    context$design$Z[context$design$train_local, , drop = FALSE], contract$tau)
  fit_contract <- app_joint_qdesn_apply_monotone_contract(fit_raw, contract$tau)
  fit_error <- fit_contract$qhat_contract - context$design$true_q[context$design$train_local, , drop = FALSE]
  summary$fit_mae <- mean(abs(fit_error)); summary$fit_rmse <- sqrt(mean(fit_error^2))
  summary$fit_contract_crossing_pairs <- sum(fit_contract$contract_crossing$n_crossing_pairs)
  summary$target_sha256 <- unique(metadata$complete_posterior_target_sha256)
  summary$effective_sampler_control_sha256 <- unique(metadata$effective_sampler_control_sha256)
  summary$state_half_rms <- mean_state$diagnostics$standardized_rms_half_difference
  summary$tail_cap_count <- c(NA_integer_, candidate$diagnostics$tail_cap_count)
  summary$state_saturation_fraction <- c(NA_real_, candidate$diagnostics$state_saturation_fraction)
  summary$score_git_head <- app_joint_shared_git_state()$head[[1L]]
  draws <- app_bind_rows_fill(list(current_draws, candidate_draws))
  draws$worker_id <- worker_id; draws$context_id <- row$context_id
  draws$likelihood_family <- row$likelihood_family; draws$arm_id <- row$arm_id
  paths <- rbind(app_joint_qmixpc_long_paths(current_q, context, "current_mean_state"),
    app_joint_qmixpc_long_paths(candidate$canonical_q, context, "posterior_predictive_mixture"))
  paths$worker_id <- worker_id; paths$context_id <- row$context_id
  paths$likelihood_family <- row$likelihood_family
  write_gzip <- function(x, path) { con <- gzfile(path, "wt"); on.exit(close(con)); utils::write.csv(x, con, row.names = FALSE); path }
  files <- c(summary = app_write_csv(summary, file.path(tmp, "summary.csv")),
    draws = write_gzip(draws, file.path(tmp, "score_draws.csv.gz")),
    paths = write_gzip(paths, file.path(tmp, "canonical_paths.csv.gz")),
    diagnostics = app_write_csv(candidate$diagnostics, file.path(tmp, "operator_diagnostics.csv")),
    functionals = app_write_csv(functionals,
      file.path(tmp, "quantile_functional_diagnostics.csv")))
  app_joint_pht8_seal_worker(tmp, out, files)
}

app_joint_qmixpc_finalize <- function(root) {
  contract <- app_joint_qmixpc_read_contract(file.path(root, "protected_contract.csv"))
  scores <- app_joint_pht8_collect(root, "mcmc_score")
  wide <- reshape(scores[, c("context_id", "likelihood_family", "arm_id", "policy",
    "origin_marginal_dgp_integrated_acrps", "posterior_score_interval_width",
    "origin_marginal_oracle_quantile_mae", "origin_marginal_oracle_quantile_rmse",
    "contract_crossing_pairs", "fit_mae", "fit_rmse", "score_rank_rhat",
    "quantile_functional_max_rhat", "score_git_head")],
    idvar = c("context_id", "likelihood_family", "arm_id"), timevar = "policy", direction = "wide")
  current <- "origin_marginal_dgp_integrated_acrps.current_mean_state"
  candidate <- "origin_marginal_dgp_integrated_acrps.posterior_predictive_mixture"
  wide$score_difference <- wide[[candidate]] - wide[[current]]
  wide$relative_improvement <- (wide[[current]] - wide[[candidate]]) / wide[[current]]
  wide$favors_predictive_mixture <- wide$score_difference < 0
  decisions <- app_bind_rows_fill(lapply(contract$likelihood_families, function(family) {
    x <- wide[wide$likelihood_family == family, , drop = FALSE]
    mean_current <- mean(x[[current]]); mean_candidate <- mean(x[[candidate]])
    favorable <- sum(x$favors_predictive_mixture)
    crossings <- sum(x$contract_crossing_pairs.current_mean_state,
      x$contract_crossing_pairs.posterior_predictive_mixture)
    candidate_rhat <- pmax(x$score_rank_rhat.posterior_predictive_mixture,
      x$quantile_functional_max_rhat.posterior_predictive_mixture)
    functional_review <- any(!is.finite(candidate_rhat) |
      candidate_rhat > contract$functional_rhat_review)
    promote <- mean_candidate < mean_current - contract$minimum_mean_improvement &&
      favorable >= contract$minimum_favorable && crossings <= contract$maximum_contract_crossings &&
      !functional_review
    data.frame(likelihood_family = family, replicate_count = nrow(x), favorable_replicates = favorable,
      mean_current_score = mean_current, mean_candidate_score = mean_candidate,
      relative_improvement = (mean_current - mean_candidate) / mean_current,
      contract_crossings = crossings, functional_review = functional_review,
      decision = if (promote) "PROMOTE_PREDICTIVE_MIXTURE_OPERATOR" else "RETAIN_CURRENT_OPERATOR",
      stringsAsFactors = FALSE)
  }))
  status <- if (all(decisions$decision == "PROMOTE_PREDICTIVE_MIXTURE_OPERATOR")) {
    "PROTECTED_CONFIRMATION_COMPLETE_OPERATOR_PROMOTION_QUALIFIED"
  } else if (any(decisions$decision == "PROMOTE_PREDICTIVE_MIXTURE_OPERATOR")) {
    "PROTECTED_CONFIRMATION_COMPLETE_LIKELIHOOD_SPECIFIC_DECISION"
  } else "PROTECTED_CONFIRMATION_COMPLETE_RETAIN_CURRENT_OPERATOR"
  closeout <- file.path(root, "closeout"); app_ensure_dir(closeout)
  files <- c(scores = app_write_csv(scores, file.path(closeout, "score_summary.csv")),
    contrasts = app_write_csv(wide, file.path(closeout, "matched_operator_contrasts.csv")),
    decisions = app_write_csv(decisions, file.path(closeout, "likelihood_decisions.csv")),
    status = app_write_csv(data.frame(status = status, article_authority_changed = FALSE,
      article_assets_modified = FALSE, dense_grid_started = FALSE, stringsAsFactors = FALSE),
      file.path(closeout, "decision.csv")))
  manifest <- app_joint_shared_write_manifest(closeout, files, filename = "closeout_manifest.csv")
  if (any(!app_joint_shared_verify_manifest(closeout, manifest)$verified)) stop("Closeout manifest failed.", call. = FALSE)
  writeLines(status, file.path(closeout, "CLOSEOUT_STATUS.txt"))
  app_joint_pht8_transfer_inventory(root)
  list(status = status, decisions = decisions)
}
