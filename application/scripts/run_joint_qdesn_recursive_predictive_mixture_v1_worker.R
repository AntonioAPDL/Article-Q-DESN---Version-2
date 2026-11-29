#!/usr/bin/env Rscript

source("application/scripts/_joint_qdesn_recursive_predictive_mixture_bootstrap.R")
args <- app_parse_args(list(root = "", worker_id = ""))
root <- app_resolve_path(args$root, must_work = TRUE)
worker_id <- as.integer(args$worker_id)
contract <- app_joint_qmix_read_contract(file.path(root, "frozen_contract.csv"))
plan <- app_read_csv(file.path(root, "worker_plan.csv"))
row <- plan[plan$worker_id == worker_id, , drop = FALSE]
if (nrow(row) != 1L) stop("Predictive-mixture worker is not unique.", call. = FALSE)
out <- app_joint_qmix_worker_dir(root, worker_id)
if (file.exists(file.path(out, "DONE"))) quit(save = "no", status = 0L)
tmp <- paste0(out, ".tmp_", Sys.getpid())
unlink(tmp, recursive = TRUE, force = TRUE); app_ensure_dir(tmp)

write_gzip_csv <- function(x, path) {
  con <- gzfile(path, "wt", compression = 9); on.exit(close(con), add = TRUE)
  utils::write.csv(x, con, row.names = FALSE, na = ""); path
}
long_action <- function(q, context, policy, tail_rule, posterior_mode) {
  fmap <- context$design$forecast_map
  q <- as.matrix(q)
  observed <- as.numeric(context$fixture$y[fmap$full_time_index])
  truth <- as.matrix(context$oracle$true_q)
  if (!identical(dim(q), c(nrow(fmap), length(contract$tau))) ||
      !identical(dim(truth), dim(q)) || length(observed) != nrow(q) ||
      any(!is.finite(c(q, truth, observed)))) {
    stop("Long-form forecast action does not align with frozen evidence.", call. = FALSE)
  }
  do.call(rbind, lapply(seq_along(contract$tau), function(k) data.frame(
    worker_id = worker_id, context_id = row$context_id,
    replicate_id = row$context_id - 4L,
    likelihood_family = row$likelihood_family, arm_id = row$arm_id,
    policy = policy, tail_rule = tail_rule, posterior_mode = posterior_mode,
    origin_index = fmap$origin_index, horizon = fmap$horizon,
    full_time_index = fmap$full_time_index, tau = contract$tau[[k]],
    qhat = q[, k], qtrue = truth[, k], observed_y = observed,
    stringsAsFactors = FALSE)))
}
metric_row <- function(q, context, policy, tail_rule, posterior_mode) {
  base <- app_joint_qmix_action_metrics(q, context$oracle, contract$tau, contract$weights)
  width <- q[, ncol(q)] - q[, 1L]
  truth_width <- context$oracle$true_q[, ncol(q)] - context$oracle$true_q[, 1L]
  cbind(data.frame(
    worker_id = worker_id, context_id = row$context_id,
    replicate_id = row$context_id - 4L,
    likelihood_family = row$likelihood_family, arm_id = row$arm_id,
    policy = policy, tail_rule = tail_rule, posterior_mode = posterior_mode,
    stringsAsFactors = FALSE), base,
    data.frame(mean_predicted_90_width = mean(width),
      mean_oracle_90_width = mean(truth_width),
      predicted_to_oracle_90_width_ratio = mean(width / truth_width),
      stringsAsFactors = FALSE))
}
horizon_rows <- function(q, context, policy, tail_rule, posterior_mode) {
  error <- q - context$oracle$true_q
  do.call(rbind, lapply(sort(unique(context$design$forecast_map$horizon)), function(h) {
    at <- context$design$forecast_map$horizon == h
    data.frame(worker_id = worker_id, context_id = row$context_id,
      replicate_id = row$context_id - 4L,
      likelihood_family = row$likelihood_family, arm_id = row$arm_id,
      policy = policy, tail_rule = tail_rule, posterior_mode = posterior_mode,
      horizon = h, oracle_quantile_mae = mean(abs(error[at, , drop = FALSE])),
      oracle_quantile_rmse = sqrt(mean(error[at, , drop = FALSE]^2)),
      stringsAsFactors = FALSE)
  }))
}

source_root <- row$source_root[[1L]]
context <- readRDS(app_joint_pht8_context_path(source_root, row$context_id[[1L]]))
context$oracle <- app_joint_qmix_align_oracle(
  context$oracle, context$fixture, context$design$forecast_map)
ids <- as.integer(strsplit(row$chain_worker_ids[[1L]], ";", fixed = TRUE)[[1L]])
frames <- lapply(ids, function(id) app_read_csv(file.path(
  app_joint_pht8_worker_dir(source_root, "mcmc", id), "posterior_draws.csv.gz")))
beta_frames <- lapply(frames, app_joint_recursive_select_block, block = "beta")
alpha_frames <- lapply(frames, app_joint_recursive_select_block, block = "alpha")
beta_all <- do.call(rbind, beta_frames); alpha_all <- do.call(rbind, alpha_frames)
chain_id <- rep(seq_along(frames), vapply(frames, nrow, integer(1L)))
beta_mean <- matrix(colMeans(beta_all), nrow = 1L)
alpha_mean <- matrix(colMeans(alpha_all), nrow = 1L)

source_contract <- app_joint_pht8_read_contract(file.path(source_root, "frozen_contract.csv"))
per_chain_state <- min(source_contract$qualification_state_draws,
  vapply(frames, nrow, integer(1L)))
state_rows <- unlist(lapply(split(seq_along(chain_id), chain_id), function(index) {
  index[app_joint_qdesn_postscore_even_indices(length(index), per_chain_state)]
}), use.names = FALSE)
reconstruction_seed <- 881000000L + row$context_id[[1L]] * 10000L +
  if (row$likelihood_family[[1L]] == "exAL") 5000L else 0L
set.seed(reconstruction_seed)
state_uniforms <- matrix(runif(length(state_rows) * contract$score_rows),
  nrow = length(state_rows))
mean_result <- app_joint_recursive_mean_design(
  context$design, context$fixture, context$candidate,
  beta_all[state_rows, , drop = FALSE], alpha_all[state_rows, , drop = FALSE],
  state_uniforms,
  half_assignment = app_joint_recursive_half_assignment(chain_id[state_rows]),
  diagnostic_group = chain_id[state_rows])
current_q <- app_joint_qdesn_predict_fit(
  list(beta_mean = as.numeric(beta_mean), alpha_mean = as.numeric(alpha_mean)),
  mean_result$mean_design, contract$tau)
current_q <- app_joint_qmix_contract_rows(current_q, contract$tau)
receipt <- app_read_csv(file.path(source_root, "v8_mcmc_score_summary.csv"))
receipt <- receipt[receipt$context_id == row$context_id &
  receipt$likelihood_family == row$likelihood_family &
  receipt$arm_id == row$arm_id, , drop = FALSE]
current_metric <- metric_row(current_q, context, "current_mean_state",
  "endpoint_clamp", "posterior_mean_readout")
if (nrow(receipt) != 1L || abs(current_metric$origin_marginal_dgp_integrated_acrps -
    receipt$canonical_score[[1L]]) > 1e-10) {
  stop("Historical canonical score reconstruction failed.", call. = FALSE)
}

teacher_audit <- app_joint_qmix_teacher_forced_audit(
  context$design, context$fixture, context$candidate,
  score_local = context$design$calibration_local,
  tolerance = contract$teacher_tolerance)
if (teacher_audit$status[[1L]] != "pass") {
  stop("Teacher-forced design reconstruction failed.", call. = FALSE)
}

score_local <- context$design$calibration_local
if (!identical(as.integer(context$design$row_meta$full_time_index[score_local]),
    as.integer(context$design$forecast_map$full_time_index))) {
  stop("Oracle-input rows do not align with the forecast map.", call. = FALSE)
}
oracle_input_q <- app_joint_qdesn_predict_fit(
  list(beta_mean = as.numeric(beta_mean), alpha_mean = as.numeric(alpha_mean)),
  context$design$Z[score_local, , drop = FALSE], contract$tau)
oracle_input_q <- app_joint_qmix_contract_rows(oracle_input_q, contract$tau)

per_chain_outer <- contract$posterior_draws %/% length(frames)
outer_rows <- unlist(lapply(split(seq_along(chain_id), chain_id), function(index) {
  index[app_joint_qdesn_postscore_even_indices(length(index), per_chain_outer)]
}), use.names = FALSE)
beta_outer <- beta_all[outer_rows, , drop = FALSE]
alpha_outer <- alpha_all[outer_rows, , drop = FALSE]
report_uniforms <- (seq_len(contract$report_uniform_count) - 0.5) /
  contract$report_uniform_count
set.seed(row$fixed_uniform_seed[[1L]])
fixed_uniforms <- matrix(runif(contract$fixed_particles * contract$score_rows),
  nrow = contract$fixed_particles)
set.seed(row$posterior_uniform_seed[[1L]])
posterior_uniforms <- matrix(runif(contract$posterior_particles * contract$score_rows),
  nrow = contract$posterior_particles)

metrics <- list(current_metric,
  metric_row(oracle_input_q, context, "oracle_input_diagnostic", "none",
    "posterior_mean_readout"))
paths <- list(
  long_action(current_q, context, "current_mean_state", "endpoint_clamp",
    "posterior_mean_readout"),
  long_action(oracle_input_q, context, "oracle_input_diagnostic", "none",
    "posterior_mean_readout"))
horizons <- list(
  horizon_rows(current_q, context, "current_mean_state", "endpoint_clamp",
    "posterior_mean_readout"),
  horizon_rows(oracle_input_q, context, "oracle_input_diagnostic", "none",
    "posterior_mean_readout"))
diagnostics <- convergence <- posterior_scores <- h1_audits <- list()

for (tail_rule in contract$tail_rules) {
  fixed <- app_joint_qmix_particle_forecast(
    context$design, context$fixture, context$candidate,
    beta_mean, alpha_mean, fixed_uniforms, contract$fixed_particles,
    tail_rule, report_uniforms, contract$tail_cap_multiplier,
    contract$fixed_particle_counts)
  at_h1 <- context$design$forecast_map$horizon == 1L
  h1_max_diff <- max(abs(
    fixed$canonical_q[at_h1, , drop = FALSE] -
      current_q[at_h1, , drop = FALSE]))
  h1_audits[[length(h1_audits) + 1L]] <- data.frame(
    tail_rule = tail_rule,
    horizon_one_rows = sum(at_h1),
    maximum_absolute_quantile_difference = h1_max_diff,
    tolerance = contract$horizon_one_tolerance,
    status = if (is.finite(h1_max_diff) &&
      h1_max_diff <= contract$horizon_one_tolerance) "pass" else "fail",
    stringsAsFactors = FALSE)
  actions <- list(
    fixed_mean_conditional = fixed$mean_conditional_q,
    fixed_empirical_response = fixed$empirical_response_q,
    fixed_predictive_mixture = fixed$canonical_q)
  for (policy in names(actions)) {
    metrics[[length(metrics) + 1L]] <- metric_row(actions[[policy]], context,
      policy, tail_rule, "posterior_mean_coefficients")
    paths[[length(paths) + 1L]] <- long_action(actions[[policy]], context,
      policy, tail_rule, "posterior_mean_coefficients")
    horizons[[length(horizons) + 1L]] <- horizon_rows(actions[[policy]], context,
      policy, tail_rule, "posterior_mean_coefficients")
  }
  for (subset_name in names(fixed$subset_q)) {
    convergence[[length(convergence) + 1L]] <- cbind(
      particles = as.integer(subset_name),
      metric_row(fixed$subset_q[[subset_name]], context,
        "fixed_predictive_mixture", tail_rule, "posterior_mean_coefficients"))
  }
  fixed$diagnostics$worker_id <- worker_id
  fixed$diagnostics$context_id <- row$context_id
  fixed$diagnostics$likelihood_family <- row$likelihood_family
  fixed$diagnostics$posterior_mode <- "posterior_mean_coefficients"
  diagnostics[[length(diagnostics) + 1L]] <- fixed$diagnostics

  posterior <- app_joint_qmix_particle_forecast(
    context$design, context$fixture, context$candidate,
    beta_outer, alpha_outer, posterior_uniforms, contract$inner_paths,
    tail_rule, report_uniforms, contract$tail_cap_multiplier)
  posterior_actions <- list(
    posterior_mean_conditional = posterior$mean_conditional_q,
    posterior_empirical_response = posterior$empirical_response_q,
    posterior_predictive_mixture = posterior$canonical_q)
  for (policy in names(posterior_actions)) {
    metrics[[length(metrics) + 1L]] <- metric_row(posterior_actions[[policy]], context,
      policy, tail_rule, "posterior_integrated")
    paths[[length(paths) + 1L]] <- long_action(posterior_actions[[policy]], context,
      policy, tail_rule, "posterior_integrated")
    horizons[[length(horizons) + 1L]] <- horizon_rows(posterior_actions[[policy]], context,
      policy, tail_rule, "posterior_integrated")
  }
  draw_scores <- app_joint_qmix_posterior_score_draws(
    posterior$posterior_q, context$oracle, contract$tau, contract$weights)
  draw_scores$worker_id <- worker_id
  draw_scores$context_id <- row$context_id
  draw_scores$replicate_id <- row$context_id - 4L
  draw_scores$likelihood_family <- row$likelihood_family
  draw_scores$arm_id <- row$arm_id
  draw_scores$policy <- "posterior_predictive_mixture"
  draw_scores$tail_rule <- tail_rule
  posterior_scores[[length(posterior_scores) + 1L]] <- draw_scores
  posterior$diagnostics$worker_id <- worker_id
  posterior$diagnostics$context_id <- row$context_id
  posterior$diagnostics$likelihood_family <- row$likelihood_family
  posterior$diagnostics$posterior_mode <- "posterior_integrated"
  diagnostics[[length(diagnostics) + 1L]] <- posterior$diagnostics
}

metrics <- app_bind_rows_fill(metrics)
paths <- app_bind_rows_fill(paths)
horizons <- app_bind_rows_fill(horizons)
diagnostics <- app_bind_rows_fill(diagnostics)
convergence <- app_bind_rows_fill(convergence)
posterior_scores <- app_bind_rows_fill(posterior_scores)
h1_audit <- app_bind_rows_fill(h1_audits)
if (any(h1_audit$status != "pass")) stop("Fixed-theta horizon-one identity failed.", call. = FALSE)

files <- c(
  policy_summary = app_write_csv(metrics, file.path(tmp, "policy_summary.csv")),
  horizon_metrics = app_write_csv(horizons, file.path(tmp, "horizon_metrics.csv")),
  convergence = app_write_csv(convergence, file.path(tmp, "particle_convergence.csv")),
  diagnostics = app_write_csv(diagnostics, file.path(tmp, "operator_diagnostics.csv")),
  posterior_scores = write_gzip_csv(posterior_scores,
    file.path(tmp, "posterior_score_draws.csv.gz")),
  paths = write_gzip_csv(paths, file.path(tmp, "canonical_paths.csv.gz")),
  h1_audit = app_write_csv(h1_audit, file.path(tmp, "horizon_one_audit.csv")),
  teacher_audit = app_write_csv(teacher_audit,
    file.path(tmp, "teacher_forced_design_audit.csv")))
app_joint_shared_write_manifest(tmp, files)
if (!all(app_joint_shared_verify_manifest(tmp,
    file.path(tmp, "artifact_manifest.csv"))$verified)) {
  stop("Predictive-mixture worker manifest failed.", call. = FALSE)
}
writeLines("completed", file.path(tmp, "DONE"))
if (dir.exists(out)) unlink(out, recursive = TRUE, force = TRUE)
if (!file.rename(tmp, out)) stop("Could not publish predictive-mixture worker.", call. = FALSE)
cat(sprintf("Completed predictive-mixture worker %d (%s / context %d).\n",
  worker_id, row$likelihood_family, row$context_id))
