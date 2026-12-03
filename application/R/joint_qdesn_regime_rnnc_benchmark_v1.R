app_rnnc_stop <- function(...) stop(..., call. = FALSE)

app_rnnc_sha256 <- function(path) {
  if (!file.exists(path)) app_rnnc_stop("Missing file: ", path)
  tolower(unname(tools::sha256sum(path)))
}

app_rnnc_read_csv <- function(path) {
  if (!file.exists(path)) app_rnnc_stop("Missing CSV: ", path)
  utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE)
}

app_rnnc_write_csv <- function(x, path) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  temporary <- paste0(path, ".tmp.", Sys.getpid())
  utils::write.csv(x, temporary, row.names = FALSE, na = "")
  if (!file.rename(temporary, path)) app_rnnc_stop("Could not publish CSV: ", path)
  invisible(path)
}

app_rnnc_save_rds <- function(x, path) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  temporary <- paste0(path, ".tmp.", Sys.getpid())
  saveRDS(x, temporary, version = 3L)
  if (!file.rename(temporary, path)) app_rnnc_stop("Could not publish RDS: ", path)
  invisible(path)
}

app_rnnc_git_value <- function(path, args) {
  value <- suppressWarnings(system2("git", c("-C", path, args), stdout = TRUE,
    stderr = TRUE))
  status <- attr(value, "status")
  if (!is.null(status) && status != 0L) app_rnnc_stop("Git query failed in ", path)
  trimws(paste(value, collapse = "\n"))
}

app_rnnc_parse_bool <- function(x, name) {
  if (length(x) != 1L || !tolower(x) %in% c("true", "false")) {
    app_rnnc_stop(name, " must be true or false.")
  }
  identical(tolower(x), "true")
}

app_rnnc_parse_numbers <- function(x, name) {
  value <- as.numeric(strsplit(x, ";", fixed = TRUE)[[1L]])
  if (!length(value) || any(!is.finite(value))) app_rnnc_stop("Invalid ", name, ".")
  value
}

app_rnnc_contract <- function(control_root) {
  path <- file.path(control_root, "application", "config",
    "joint_qdesn_regime_rnnc_benchmark_v1.csv")
  table <- app_rnnc_read_csv(path)
  if (!identical(names(table), c("section", "name", "value", "type", "description")) ||
      anyDuplicated(table$name)) app_rnnc_stop("RNNC contract is malformed.")
  value <- setNames(table$value, table$name)
  required <- c("contract_version", "run_tag", "scenario_id",
    "required_control_branch", "required_control_base_head",
    "required_selector_branch", "required_selector_head",
    "required_final_branch", "required_final_head", "rnnc_commit",
    "quantile_grid", "trapezoidal_weights", "context_rows",
    "selection_fit_rows", "selection_calibration_rows", "selection_origins",
    "final_fit_rows", "final_evaluation_rows", "final_origins",
    "forecast_horizon", "origin_stride", "mq_validation_reference_score",
    "selection_reservoir_members", "selection_paths_per_member",
    "selection_lambda_draws", "selection_lambda_warmup",
    "final_reservoir_members", "final_shards", "final_paths_per_member",
    "final_lambda_draws", "final_lambda_warmup",
    "anchor_material_inferiority_fraction", "primary_quantile_type",
    "sensitivity_quantile_type", "maximum_physical_workers",
    "minimum_reserved_physical_cores", "minimum_data_free_gib",
    "minimum_available_memory_gib", "pinned_r_version", "required_hostname")
  if (!all(required %in% names(value))) app_rnnc_stop("RNNC contract is incomplete.")
  integer_names <- c("context_rows", "selection_fit_rows",
    "selection_calibration_rows", "selection_origins", "final_fit_rows",
    "final_evaluation_rows", "final_origins", "forecast_horizon", "origin_stride",
    "selection_reservoir_members", "selection_paths_per_member",
    "selection_lambda_draws", "selection_lambda_warmup", "final_reservoir_members",
    "final_shards", "final_paths_per_member", "final_lambda_draws",
    "final_lambda_warmup", "primary_quantile_type", "sensitivity_quantile_type",
    "maximum_physical_workers", "minimum_reserved_physical_cores")
  numeric_names <- c("mq_validation_reference_score",
    "anchor_material_inferiority_fraction", "minimum_data_free_gib",
    "minimum_available_memory_gib")
  contract <- as.list(value)
  for (name in integer_names) contract[[name]] <- as.integer(value[[name]])
  for (name in numeric_names) contract[[name]] <- as.numeric(value[[name]])
  contract$tau <- app_rnnc_parse_numbers(value[["quantile_grid"]], "quantile grid")
  contract$weights <- app_rnnc_parse_numbers(value[["trapezoidal_weights"]],
    "score weights")
  contract$table <- table
  contract$path <- path
  if (contract$contract_version != "joint_qdesn_regime_rnnc_benchmark_v1" ||
      contract$scenario_id != "regime_shift" || length(contract$tau) != 7L ||
      length(contract$weights) != 7L || any(diff(contract$tau) <= 0) ||
      any(contract$weights <= 0) || contract$context_rows != 500L ||
      contract$selection_fit_rows != 1000L ||
      contract$selection_calibration_rows != 300L ||
      contract$final_fit_rows != 1300L || contract$forecast_horizon != 30L ||
      contract$origin_stride != 30L || contract$primary_quantile_type != 1L ||
      contract$sensitivity_quantile_type != 8L ||
      contract$final_reservoir_members %% contract$final_shards != 0L) {
    app_rnnc_stop("RNNC contract violates the frozen scientific invariants.")
  }
  contract
}

app_rnnc_candidate_grid <- function(control_root, stage = c("anchor", "expansion")) {
  stage <- match.arg(stage)
  file <- paste0("joint_qdesn_regime_rnnc_", stage, "_grid_v1.csv")
  grid <- app_rnnc_read_csv(file.path(control_root, "application", "config", file))
  expected <- c("candidate_id", "candidate_role", "n_units", "lags", "leak",
    "spectral_radius", "connection_probability", "input_probability",
    "input_scale", "bias_scale", "prior_shape", "prior_scale",
    "selection_eligible", "description")
  if (!identical(names(grid), expected) || anyDuplicated(grid$candidate_id)) {
    app_rnnc_stop("RNNC candidate grid is malformed: ", stage)
  }
  numeric_columns <- c("n_units", "leak", "spectral_radius",
    "connection_probability", "input_probability", "input_scale", "bias_scale",
    "prior_shape", "prior_scale")
  for (name in numeric_columns) grid[[name]] <- as.numeric(grid[[name]])
  grid$selection_eligible <- vapply(grid$selection_eligible, app_rnnc_parse_bool,
    logical(1L), name = "selection_eligible")
  if (any(!is.finite(as.matrix(grid[, numeric_columns]))) ||
      any(grid$n_units != floor(grid$n_units)) || any(grid$n_units < 1L)) {
    app_rnnc_stop("RNNC candidate grid has invalid numerical controls.")
  }
  grid
}

app_rnnc_verify_git_source <- function(path, branch, head, label) {
  path <- normalizePath(path, mustWork = TRUE)
  observed_head <- app_rnnc_git_value(path, c("rev-parse", "HEAD"))
  observed_branch <- app_rnnc_git_value(path, c("branch", "--show-current"))
  tracked <- app_rnnc_git_value(path, c("status", "--porcelain", "--untracked-files=no"))
  if (observed_head != head || observed_branch != branch || nzchar(tracked)) {
    app_rnnc_stop(label, " identity or tracked cleanliness changed.")
  }
  path
}

app_rnnc_verify_external_source <- function(module_root, control_root) {
  module_root <- normalizePath(module_root, mustWork = TRUE)
  expected <- app_rnnc_read_csv(file.path(control_root, "application", "config",
    "joint_qdesn_regime_rnnc_external_source_v1.csv"))
  paths <- file.path(module_root, expected$relative_path)
  observed <- vapply(paths, app_rnnc_sha256, character(1L))
  if (any(observed != tolower(expected$sha256))) {
    app_rnnc_stop("RNNC external source hash mismatch.")
  }
  contract <- app_rnnc_contract(control_root)
  observed_head <- app_rnnc_git_value(module_root, c("rev-parse", "HEAD"))
  if (observed_head != contract$rnnc_commit) app_rnnc_stop("RNNC source commit changed.")
  data.frame(relative_path = expected$relative_path, sha256 = observed,
    stringsAsFactors = FALSE)
}

app_rnnc_load_external_source <- function(module_root, control_root) {
  app_rnnc_verify_external_source(module_root, control_root)
  target <- environment(app_rnnc_load_external_source)
  for (file in c("R/marginal.R", "R/copula.R", "R/copula_pipeline.R")) {
    sys.source(file.path(module_root, file), envir = target)
  }
  invisible(TRUE)
}

app_rnnc_source_manifest <- function(control_root) {
  app_rnnc_read_csv(file.path(control_root, "application", "config",
    "joint_qdesn_regime_rnnc_source_manifest_v1.csv"))
}

app_rnnc_selector_scenario_root <- function(selector_root, contract) {
  file.path(selector_root, "application", "cache",
    "joint_qdesn_all_scenario_operator_aligned_v1_20261129", "scenarios",
    contract$scenario_id)
}

app_rnnc_verify_selector_inputs <- function(selector_root, control_root) {
  contract <- app_rnnc_contract(control_root)
  selector_root <- app_rnnc_verify_git_source(selector_root,
    contract$required_selector_branch, contract$required_selector_head,
    "Frozen S1 selector source")
  scenario_root <- app_rnnc_selector_scenario_root(selector_root, contract)
  manifest <- app_rnnc_source_manifest(control_root)
  selected <- manifest$kind %in% c("selector_fixture", "selector_oracle")
  paths <- file.path(scenario_root, manifest$relative_path[selected])
  observed <- vapply(paths, app_rnnc_sha256, character(1L))
  if (any(observed != tolower(manifest$sha256[selected]))) {
    app_rnnc_stop("Frozen selector fixture/oracle hash mismatch.")
  }
  data.frame(source_id = manifest$source_id[selected], kind = manifest$kind[selected],
    path = normalizePath(paths), sha256 = observed, seed = manifest$seed[selected],
    stringsAsFactors = FALSE)
}

app_rnnc_verify_final_inputs <- function(final_root, control_root) {
  contract <- app_rnnc_contract(control_root)
  final_root <- app_rnnc_verify_git_source(final_root, contract$required_final_branch,
    contract$required_final_head, "Frozen final regime source")
  manifest <- app_rnnc_source_manifest(control_root)
  selected <- manifest$kind %in% c("final_input", "final_reference")
  paths <- file.path(final_root, manifest$relative_path[selected])
  observed <- vapply(paths, app_rnnc_sha256, character(1L))
  if (any(observed != tolower(manifest$sha256[selected]))) {
    app_rnnc_stop("Frozen final input hash mismatch.")
  }
  data.frame(source_id = manifest$source_id[selected], kind = manifest$kind[selected],
    path = normalizePath(paths), sha256 = observed, stringsAsFactors = FALSE)
}

app_rnnc_freeze_plan <- function(runtime_root, name, plan) {
  path <- file.path(runtime_root, paste0(name, ".csv"))
  app_rnnc_write_csv(plan, path)
  receipt <- data.frame(plan = basename(path), rows = nrow(plan),
    sha256 = app_rnnc_sha256(path), stringsAsFactors = FALSE)
  app_rnnc_write_csv(receipt, file.path(runtime_root, paste0(name, "_receipt.csv")))
  invisible(path)
}

app_rnnc_verify_plan <- function(runtime_root, name) {
  path <- file.path(runtime_root, paste0(name, ".csv"))
  receipt <- app_rnnc_read_csv(file.path(runtime_root, paste0(name, "_receipt.csv")))
  if (nrow(receipt) != 1L || receipt$rows != nrow(app_rnnc_read_csv(path)) ||
      receipt$sha256 != app_rnnc_sha256(path)) app_rnnc_stop(name, " changed after freeze.")
  path
}

app_rnnc_artifact_manifest <- function(directory, files) {
  paths <- file.path(directory, files)
  if (!all(file.exists(paths))) app_rnnc_stop("Worker artifact set is incomplete.")
  data.frame(relative_path = files, size_bytes = file.info(paths)$size,
    sha256 = vapply(paths, app_rnnc_sha256, character(1L)), stringsAsFactors = FALSE)
}

app_rnnc_verify_artifact_manifest <- function(directory) {
  manifest <- app_rnnc_read_csv(file.path(directory, "artifact_manifest.csv"))
  paths <- file.path(directory, manifest$relative_path)
  if (!all(file.exists(paths)) || any(file.info(paths)$size != manifest$size_bytes) ||
      any(vapply(paths, app_rnnc_sha256, character(1L)) != manifest$sha256)) {
    app_rnnc_stop("Artifact manifest failed: ", directory)
  }
  invisible(manifest)
}

app_rnnc_config_row <- function(grid, candidate_id) {
  row <- grid[grid$candidate_id == candidate_id, , drop = FALSE]
  if (nrow(row) != 1L) app_rnnc_stop("Unknown RNNC candidate: ", candidate_id)
  row
}

app_rnnc_reservoir_control <- function(candidate) {
  list(n_units = as.integer(candidate$n_units),
    lags = as.integer(strsplit(candidate$lags, ";", fixed = TRUE)[[1L]]),
    leak = as.numeric(candidate$leak),
    spectral_radius = as.numeric(candidate$spectral_radius),
    connection_probability = as.numeric(candidate$connection_probability),
    input_probability = as.numeric(candidate$input_probability),
    input_scale = as.numeric(candidate$input_scale),
    bias_scale = as.numeric(candidate$bias_scale), washout = 0L)
}

app_rnnc_fit_member <- function(y_context, y_fit, candidate, n_draws, warmup, seed) {
  if (!exists("fit_margin_kde", mode = "function", inherits = TRUE)) {
    app_rnnc_stop("Verified RNNC source has not been loaded.")
  }
  if (any(!is.finite(c(y_context, y_fit))) || length(y_context) < 1L ||
      length(y_fit) < 3L) app_rnnc_stop("RNNC fit data are invalid.")
  margin <- fit_margin_kde(y_fit)
  reservoir <- .cp_reservoir(app_rnnc_reservoir_control(candidate), seed)
  h <- rep(0, reservoir$n_units)
  history <- rep(0, max(reservoir$lags))
  for (z in margin_to_z(margin, y_context)) {
    h <- .cp_step(h, history, reservoir)
    history <- .cp_push_history(history, z)
  }
  z_fit <- margin_to_z(margin, y_fit)
  features <- matrix(NA_real_, length(y_fit), 2L * reservoir$n_units)
  for (index in seq_along(y_fit)) {
    h <- .cp_step(h, history, reservoir)
    features[index, ] <- .cp_features(h)
    history <- .cp_push_history(history, z_fit[[index]])
  }
  colnames(features) <- c(paste0("h", seq_len(reservoir$n_units)),
    paste0("h", seq_len(reservoir$n_units), "_squared"))
  readout <- fit_copula_ridge(features, y_fit, margin, n_draws = n_draws,
    warmup = warmup, seed = seed + 1L,
    prior_shape = as.numeric(candidate$prior_shape),
    prior_scale = as.numeric(candidate$prior_scale))
  signature <- serialize(list(W = reservoir$W, U = reservoir$U,
    lags = reservoir$lags, leak = reservoir$leak, margin_training = y_fit,
    bandwidth = margin$bandwidth), NULL, version = 2L)
  structure(list(margin = margin, readout = readout, reservoir = reservoir,
    training = list(n = length(y_context) + length(y_fit), y = y_fit,
      z = z_fit, features = features),
    state = list(h = h, z_history = history,
      time = length(y_context) + length(y_fit), signature = signature),
    provenance = list(marginal_rows = seq_along(y_fit),
      context_rows_excluded_from_margin = length(y_context),
      readout_rows = seq_along(y_fit), seed = seed,
      feature_contract = "b_t=(h_t,h_t^2); no intercept")),
    class = "copula_esn_pipeline")
}

app_rnnc_advance_state <- function(fit, state, observed_y) {
  state <- .cp_state(fit, state)
  for (z in margin_to_z(fit$margin, observed_y)) {
    state$h <- .cp_step(state$h, state$z_history, fit$reservoir)
    state$z_history <- .cp_push_history(state$z_history, z)
    state$time <- state$time + 1L
  }
  state
}

app_rnnc_plugin_paths <- function(fit, state, horizon, n_paths, seed) {
  state <- .cp_state(fit, state)
  set.seed(as.integer(seed))
  lambda <- mean(fit$readout$lambda_draws)
  beta <- colMeans(fit$readout$beta_draws)
  reservoir <- fit$reservoir
  H <- matrix(state$h, n_paths, length(state$h), byrow = TRUE)
  history <- matrix(state$z_history, n_paths, length(state$z_history), byrow = TRUE)
  Z <- matrix(NA_real_, n_paths, horizon)
  for (step in seq_len(horizon)) {
    input <- cbind(1, history[, reservoir$lags, drop = FALSE])
    H <- (1 - reservoir$leak) * H + reservoir$leak *
      tanh(H %*% t(reservoir$W) + input %*% t(reservoir$U))
    features <- cbind(H, H * H)
    scale <- 1 / sqrt(1 + lambda * rowSums(features * features))
    Z[, step] <- scale * (drop(features %*% beta) + stats::rnorm(n_paths))
    history <- cbind(Z[, step], if (ncol(history) > 1L) {
      history[, -ncol(history), drop = FALSE]
    } else matrix(numeric(), n_paths, 0L))
  }
  matrix(margin_from_z(fit$margin, as.vector(Z)), n_paths, horizon)
}

app_rnnc_fit_paths <- function(fit, n_paths, seed) {
  set.seed(as.integer(seed))
  lambda <- mean(fit$readout$lambda_draws)
  beta <- colMeans(fit$readout$beta_draws)
  features <- fit$training$features
  scale <- 1 / sqrt(1 + lambda * rowSums(features * features))
  mean_z <- scale * drop(features %*% beta)
  z <- matrix(stats::rnorm(n_paths * nrow(features)), n_paths, nrow(features))
  z <- sweep(z, 2L, scale, `*`)
  z <- sweep(z, 2L, mean_z, `+`)
  matrix(margin_from_z(fit$margin, as.vector(z)), n_paths, nrow(features))
}

app_rnnc_quantiles <- function(paths, tau, type) {
  if (!is.matrix(paths) || any(!is.finite(paths))) app_rnnc_stop("RNNC paths are nonfinite.")
  t(vapply(seq_len(ncol(paths)), function(column) {
    as.numeric(stats::quantile(paths[, column], probs = tau, names = FALSE,
      type = type))
  }, numeric(length(tau))))
}

app_rnnc_crossings <- function(q) sum(q[, -1L, drop = FALSE] < q[, -ncol(q), drop = FALSE])

app_rnnc_fit_metrics <- function(q, truth) {
  difference <- as.matrix(q) - as.matrix(truth)
  data.frame(fit_mae = mean(abs(difference)), fit_rmse = sqrt(mean(difference^2)),
    fit_raw_crossing_pairs = app_rnnc_crossings(q), stringsAsFactors = FALSE)
}

app_rnnc_fit_ensemble <- function(y_context, y_fit, candidate, members,
                                  n_draws, warmup, seed_base) {
  lapply(seq_len(members), function(member) app_rnnc_fit_member(y_context, y_fit,
    candidate, n_draws, warmup, seed_base + member * 1009L))
}

app_rnnc_ensemble_fit_paths <- function(fits, paths_per_member, seed_base) {
  do.call(rbind, lapply(seq_along(fits), function(member) {
    app_rnnc_fit_paths(fits[[member]], paths_per_member,
      seed_base + member * 2017L)
  }))
}

app_rnnc_ensemble_recursive <- function(fits, observed_blocks, horizon,
                                        paths_per_member, tau, seed_base) {
  states <- lapply(fits, `[[`, "state")
  n_origins <- nrow(observed_blocks)
  rows <- n_origins * horizon
  plugin_type1 <- plugin_type8 <- integrated_type1 <- integrated_type8 <-
    matrix(NA_real_, rows, length(tau))
  plugin_paths <- integrated_paths <- vector("list", n_origins)
  for (origin in seq_len(n_origins)) {
    plugin <- do.call(rbind, lapply(seq_along(fits), function(member) {
      app_rnnc_plugin_paths(fits[[member]], states[[member]], horizon,
        paths_per_member, seed_base + origin * 100003L + member * 1009L)
    }))
    integrated <- do.call(rbind, lapply(seq_along(fits), function(member) {
      sample_copula_esn_paths(fits[[member]], horizon, paths_per_member,
        seed = seed_base + 50000000L + origin * 100003L + member * 1009L,
        state = states[[member]], probs = tau)$y
    }))
    at <- seq.int((origin - 1L) * horizon + 1L, origin * horizon)
    plugin_type1[at, ] <- app_rnnc_quantiles(plugin, tau, 1L)
    plugin_type8[at, ] <- app_rnnc_quantiles(plugin, tau, 8L)
    integrated_type1[at, ] <- app_rnnc_quantiles(integrated, tau, 1L)
    integrated_type8[at, ] <- app_rnnc_quantiles(integrated, tau, 8L)
    plugin_paths[[origin]] <- plugin
    integrated_paths[[origin]] <- integrated
    for (member in seq_along(fits)) {
      states[[member]] <- app_rnnc_advance_state(fits[[member]], states[[member]],
        observed_blocks[origin, ])
    }
  }
  list(plugin_type1 = plugin_type1, plugin_type8 = plugin_type8,
    integrated_type1 = integrated_type1, integrated_type8 = integrated_type8,
    plugin_paths = plugin_paths, integrated_paths = integrated_paths,
    final_states = states)
}

app_rnnc_score_action <- function(oracle, q, contract) {
  score <- app_joint_recursive_oracle_point_score(oracle, q, contract$tau,
    contract$weights)
  data.frame(dgp_integrated_acrps = score$origin_marginal_dgp_integrated_acrps,
    realized_acrps = score$realized_acrps,
    oracle_quantile_mae = mean(abs(q - oracle$true_q)),
    oracle_quantile_rmse = sqrt(mean((q - oracle$true_q)^2)),
    raw_crossing_pairs = app_rnnc_crossings(q), stringsAsFactors = FALSE)
}

app_rnnc_state <- function(runtime_root, status, protected_rows_loaded = 0L,
                           note = "") {
  app_rnnc_write_csv(data.frame(recorded_at_utc = format(Sys.time(), tz = "UTC",
    usetz = TRUE), status = status, protected_rows_loaded = protected_rows_loaded,
    article_promotion_authorized = FALSE, note = note, stringsAsFactors = FALSE),
    file.path(runtime_root, "workflow_state.csv"))
}

app_rnnc_worker_plan <- function(grid, source_ids, stage, seed_base) {
  plan <- expand.grid(candidate_id = grid$candidate_id, source_id = source_ids,
    stringsAsFactors = FALSE)
  plan <- plan[order(plan$candidate_id, plan$source_id), , drop = FALSE]
  plan$worker_id <- seq_len(nrow(plan))
  plan$stage <- stage
  plan$seed <- as.integer(seed_base + plan$worker_id * 100003L)
  plan[, c("worker_id", "stage", "candidate_id", "source_id", "seed")]
}

app_rnnc_prepare_selection <- function(selector_root, module_root, runtime_root,
                                       control_root) {
  contract <- app_rnnc_contract(control_root)
  if (file.exists(runtime_root)) app_rnnc_stop("Runtime already exists: ", runtime_root)
  source_receipt <- app_rnnc_verify_selector_inputs(selector_root, control_root)
  external_receipt <- app_rnnc_verify_external_source(module_root, control_root)
  dir.create(runtime_root, recursive = TRUE, showWarnings = FALSE)
  app_rnnc_write_csv(source_receipt, file.path(runtime_root,
    "selector_source_receipt.csv"))
  app_rnnc_write_csv(external_receipt, file.path(runtime_root,
    "rnnc_external_source_receipt.csv"))
  metadata <- list(control_root = normalizePath(control_root),
    selector_root = normalizePath(selector_root), module_root = normalizePath(module_root),
    selector_source = source_receipt,
    control_head = app_rnnc_git_value(control_root, c("rev-parse", "HEAD")),
    protected_source_recorded = FALSE, protected_rows_loaded = 0L)
  app_rnnc_save_rds(metadata, file.path(runtime_root, "runtime_metadata.rds"))
  source_ids <- unique(source_receipt$source_id)
  if (!identical(source_ids, sprintf("s1_rep%02d", 1:5))) {
    app_rnnc_stop("Expected exactly five ordered S1 sources.")
  }
  plan <- app_rnnc_worker_plan(app_rnnc_candidate_grid(control_root, "anchor"),
    source_ids, "anchor", 202612030L)
  app_rnnc_freeze_plan(runtime_root, "anchor_plan", plan)
  app_rnnc_write_csv(data.frame(name = c("contract", "anchor_grid",
    "expansion_grid", "source_manifest", "external_manifest"),
    relative_path = c(
      "application/config/joint_qdesn_regime_rnnc_benchmark_v1.csv",
      "application/config/joint_qdesn_regime_rnnc_anchor_grid_v1.csv",
      "application/config/joint_qdesn_regime_rnnc_expansion_grid_v1.csv",
      "application/config/joint_qdesn_regime_rnnc_source_manifest_v1.csv",
      "application/config/joint_qdesn_regime_rnnc_external_source_v1.csv"),
    sha256 = vapply(c(contract$path,
      file.path(control_root, "application/config/joint_qdesn_regime_rnnc_anchor_grid_v1.csv"),
      file.path(control_root, "application/config/joint_qdesn_regime_rnnc_expansion_grid_v1.csv"),
      file.path(control_root, "application/config/joint_qdesn_regime_rnnc_source_manifest_v1.csv"),
      file.path(control_root, "application/config/joint_qdesn_regime_rnnc_external_source_v1.csv")),
      app_rnnc_sha256, character(1L)), stringsAsFactors = FALSE),
    file.path(runtime_root, "frozen_contract_receipt.csv"))
  app_rnnc_state(runtime_root, "ANCHOR_READY", 0L,
    "Final design and oracle are neither recorded nor loaded.")
  data.frame(stage = "anchor", workers = nrow(plan), protected_rows_loaded = 0L,
    stringsAsFactors = FALSE)
}

app_rnnc_selection_worker_directory <- function(runtime_root, stage, worker_id) {
  file.path(runtime_root, paste0(stage, "_workers"),
    sprintf("worker_%05d", as.integer(worker_id)))
}

app_rnnc_run_selection_worker <- function(runtime_root, stage, worker_id,
                                          control_root) {
  if (!stage %in% c("anchor", "expansion")) app_rnnc_stop("Invalid selection stage.")
  contract <- app_rnnc_contract(control_root)
  plan_path <- app_rnnc_verify_plan(runtime_root, paste0(stage, "_plan"))
  plan <- app_rnnc_read_csv(plan_path)
  row <- plan[plan$worker_id == as.integer(worker_id), , drop = FALSE]
  if (nrow(row) != 1L) app_rnnc_stop("Unknown selection worker.")
  metadata <- readRDS(file.path(runtime_root, "runtime_metadata.rds"))
  if (!identical(metadata$protected_rows_loaded, 0L) ||
      isTRUE(metadata$protected_source_recorded)) {
    app_rnnc_stop("Selection runtime has recorded protected data.")
  }
  app_rnnc_verify_external_source(metadata$module_root, control_root)
  app_rnnc_load_external_source(metadata$module_root, control_root)
  receipt <- metadata$selector_source
  fixture_path <- receipt$path[receipt$source_id == row$source_id &
    receipt$kind == "selector_fixture"]
  oracle_path <- receipt$path[receipt$source_id == row$source_id &
    receipt$kind == "selector_oracle"]
  if (length(fixture_path) != 1L || length(oracle_path) != 1L) {
    app_rnnc_stop("Selection source receipt is incomplete.")
  }
  expected <- receipt$sha256[match(c(fixture_path, oracle_path), receipt$path)]
  if (any(vapply(c(fixture_path, oracle_path), app_rnnc_sha256, character(1L)) != expected)) {
    app_rnnc_stop("Selection source changed after prepare.")
  }
  fixture <- readRDS(fixture_path)
  oracle <- readRDS(oracle_path)
  total <- contract$context_rows + contract$selection_fit_rows +
    contract$selection_calibration_rows
  if (fixture$scenario_id != contract$scenario_id || length(fixture$y) != total ||
      fixture$protected_rows_persisted != 0L || nrow(oracle$true_q) !=
      contract$selection_calibration_rows || oracle$n_paths != 32768L ||
      !identical(as.numeric(fixture$tau), contract$tau)) {
    app_rnnc_stop("Selection fixture/oracle violates the frozen split contract.")
  }
  grid <- app_rnnc_candidate_grid(control_root, stage)
  candidate <- app_rnnc_config_row(grid, row$candidate_id)
  context <- seq_len(contract$context_rows)
  fit_rows <- seq.int(contract$context_rows + 1L,
    contract$context_rows + contract$selection_fit_rows)
  calibration <- seq.int(max(fit_rows) + 1L, total)
  fits <- app_rnnc_fit_ensemble(fixture$y[context], fixture$y[fit_rows], candidate,
    contract$selection_reservoir_members, contract$selection_lambda_draws,
    contract$selection_lambda_warmup, as.integer(row$seed))
  fit_paths <- app_rnnc_ensemble_fit_paths(fits,
    contract$selection_paths_per_member, as.integer(row$seed) + 30000000L)
  fit_q1 <- app_rnnc_quantiles(fit_paths, contract$tau,
    contract$primary_quantile_type)
  fit_q8 <- app_rnnc_quantiles(fit_paths, contract$tau,
    contract$sensitivity_quantile_type)
  observed_blocks <- matrix(fixture$y[calibration],
    nrow = contract$selection_origins, byrow = TRUE)
  recursive <- app_rnnc_ensemble_recursive(fits, observed_blocks,
    contract$forecast_horizon, contract$selection_paths_per_member,
    contract$tau, as.integer(row$seed) + 60000000L)
  actions <- list(plugin_type1 = recursive$plugin_type1,
    plugin_type8 = recursive$plugin_type8,
    integrated_type1 = recursive$integrated_type1,
    integrated_type8 = recursive$integrated_type8)
  action_metadata <- data.frame(action = names(actions),
    operator = c("parameter_mean_plugin", "parameter_mean_plugin",
      "posterior_integrated", "posterior_integrated"),
    quantile_type = c(1L, 8L, 1L, 8L), stringsAsFactors = FALSE)
  scores <- do.call(rbind, lapply(seq_along(actions), function(index) {
    cbind(action_metadata[index, , drop = FALSE],
      app_rnnc_score_action(oracle, actions[[index]], contract))
  }))
  scores$worker_id <- as.integer(worker_id)
  scores$stage <- stage
  scores$candidate_id <- row$candidate_id
  scores$source_id <- row$source_id
  scores$protected_rows_loaded <- 0L
  fit_metrics <- rbind(cbind(quantile_type = 1L,
    app_rnnc_fit_metrics(fit_q1, fixture$true_q[fit_rows, , drop = FALSE])),
    cbind(quantile_type = 8L,
      app_rnnc_fit_metrics(fit_q8, fixture$true_q[fit_rows, , drop = FALSE])))
  diagnostics <- do.call(rbind, lapply(seq_along(fits), function(member) {
    cbind(member = member, summarize_copula_chain(fits[[member]]$readout))
  }))
  directory <- app_rnnc_selection_worker_directory(runtime_root, stage, worker_id)
  if (file.exists(directory)) app_rnnc_stop("Selection worker output already exists.")
  dir.create(directory, recursive = TRUE)
  app_rnnc_write_csv(scores, file.path(directory, "score_summary.csv"))
  app_rnnc_write_csv(fit_metrics, file.path(directory, "fit_summary.csv"))
  app_rnnc_write_csv(diagnostics, file.path(directory, "lambda_diagnostics.csv"))
  app_rnnc_save_rds(list(actions = actions, fit_type1 = fit_q1,
    fit_type8 = fit_q8, forecast_map = oracle$forecast_map,
    source_id = row$source_id, candidate_id = row$candidate_id,
    protected_rows_loaded = 0L), file.path(directory, "quantile_actions.rds"))
  manifest <- app_rnnc_artifact_manifest(directory, c("score_summary.csv",
    "fit_summary.csv", "lambda_diagnostics.csv", "quantile_actions.rds"))
  app_rnnc_write_csv(manifest, file.path(directory, "artifact_manifest.csv"))
  file.create(file.path(directory, "DONE"))
  invisible(scores)
}

app_rnnc_collect_selection <- function(runtime_root, stage) {
  plan <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root,
    paste0(stage, "_plan")))
  scores <- lapply(plan$worker_id, function(worker_id) {
    directory <- app_rnnc_selection_worker_directory(runtime_root, stage, worker_id)
    if (!file.exists(file.path(directory, "DONE"))) {
      app_rnnc_stop("Missing ", stage, " worker ", worker_id, ".")
    }
    app_rnnc_verify_artifact_manifest(directory)
    table <- app_rnnc_read_csv(file.path(directory, "score_summary.csv"))
    primary <- table$operator == "parameter_mean_plugin" & table$quantile_type == 1L
    if (sum(primary) != 1L || table$protected_rows_loaded[primary] != 0L) {
      app_rnnc_stop("Selection worker primary action is malformed.")
    }
    table[primary, , drop = FALSE]
  })
  do.call(rbind, scores)
}

app_rnnc_aggregate_selection <- function(scores, control_root) {
  candidates <- unique(scores$candidate_id)
  aggregate <- do.call(rbind, lapply(candidates, function(candidate) {
    rows <- scores[scores$candidate_id == candidate, , drop = FALSE]
    values <- rows$dgp_integrated_acrps
    n <- length(values)
    standard_error <- if (n > 1L) stats::sd(values) / sqrt(n) else NA_real_
    critical <- if (n > 1L) stats::qt(.975, n - 1L) else NA_real_
    data.frame(candidate_id = candidate, replicates = n,
      mean_dgp_integrated_acrps = mean(values),
      median_dgp_integrated_acrps = stats::median(values),
      lower_95_replicate_interval = mean(values) - critical * standard_error,
      upper_95_replicate_interval = mean(values) + critical * standard_error,
      mean_realized_acrps = mean(rows$realized_acrps),
      mean_oracle_quantile_rmse = mean(rows$oracle_quantile_rmse),
      total_raw_crossing_pairs = sum(rows$raw_crossing_pairs),
      finite = all(is.finite(values)), stringsAsFactors = FALSE)
  }))
  grid <- rbind(app_rnnc_candidate_grid(control_root, "anchor"),
    app_rnnc_candidate_grid(control_root, "expansion"))
  aggregate$selection_eligible <- grid$selection_eligible[
    match(aggregate$candidate_id, grid$candidate_id)]
  aggregate[order(aggregate$mean_dgp_integrated_acrps, aggregate$candidate_id), ,
    drop = FALSE]
}

app_rnnc_freeze_selection <- function(runtime_root, aggregate, source_stage,
                                      control_root) {
  eligible <- aggregate$finite & aggregate$selection_eligible &
    aggregate$replicates == 5L & aggregate$total_raw_crossing_pairs == 0L
  if (!any(eligible)) app_rnnc_stop("No RNNC candidate is eligible for selection.")
  selected <- aggregate[which(eligible)[which.min(
    aggregate$mean_dgp_integrated_acrps[eligible])], , drop = FALSE]
  grid <- rbind(app_rnnc_candidate_grid(control_root, "anchor"),
    app_rnnc_candidate_grid(control_root, "expansion"))
  controls <- grid[grid$candidate_id == selected$candidate_id, , drop = FALSE]
  freeze <- cbind(selection_stage = source_stage, selected, controls[, setdiff(
    names(controls), "candidate_id"), drop = FALSE],
    selection_uses_protected_rows = FALSE,
    final_test_opened_during_selection = FALSE,
    article_promotion_authorized = FALSE)
  app_rnnc_freeze_plan(runtime_root, "selection_freeze", freeze)
  app_rnnc_state(runtime_root, "SELECTION_FROZEN", 0L,
    paste("Selected", freeze$candidate_id, "using only five S1 replicates."))
  freeze
}

app_rnnc_finalize_anchor <- function(runtime_root, control_root) {
  contract <- app_rnnc_contract(control_root)
  scores <- app_rnnc_collect_selection(runtime_root, "anchor")
  aggregate <- app_rnnc_aggregate_selection(scores, control_root)
  app_rnnc_write_csv(scores, file.path(runtime_root, "anchor_scores.csv"))
  app_rnnc_write_csv(aggregate, file.path(runtime_root, "anchor_aggregate.csv"))
  best <- min(aggregate$mean_dgp_integrated_acrps[aggregate$finite &
    aggregate$selection_eligible])
  threshold <- contract$mq_validation_reference_score *
    (1 + contract$anchor_material_inferiority_fraction)
  if (!is.finite(best) || best > threshold) {
    metadata <- readRDS(file.path(runtime_root, "runtime_metadata.rds"))
    source_ids <- unique(metadata$selector_source$source_id)
    plan <- app_rnnc_worker_plan(app_rnnc_candidate_grid(control_root, "expansion"),
      source_ids, "expansion", 202612130L)
    app_rnnc_freeze_plan(runtime_root, "expansion_plan", plan)
    app_rnnc_write_csv(data.frame(anchor_best = best, trigger_threshold = threshold,
      expansion_required = TRUE, reason = "all_anchor_scores_materially_inferior",
      stringsAsFactors = FALSE), file.path(runtime_root, "expansion_decision.csv"))
    app_rnnc_state(runtime_root, "EXPANSION_REQUIRED", 0L,
      "One prespecified expansion is authorized; final test remains unopened.")
    return(data.frame(status = "EXPANSION_REQUIRED", workers = nrow(plan),
      anchor_best = best, threshold = threshold))
  }
  app_rnnc_write_csv(data.frame(anchor_best = best, trigger_threshold = threshold,
    expansion_required = FALSE, reason = "anchor_is_not_materially_inferior",
    stringsAsFactors = FALSE), file.path(runtime_root, "expansion_decision.csv"))
  app_rnnc_freeze_selection(runtime_root, aggregate, "anchor", control_root)
}

app_rnnc_finalize_expansion <- function(runtime_root, control_root) {
  decision <- app_rnnc_read_csv(file.path(runtime_root, "expansion_decision.csv"))
  if (nrow(decision) != 1L || !isTRUE(decision$expansion_required[[1L]])) {
    app_rnnc_stop("Expansion was not authorized by the anchor gate.")
  }
  anchor <- app_rnnc_collect_selection(runtime_root, "anchor")
  expansion <- app_rnnc_collect_selection(runtime_root, "expansion")
  scores <- rbind(anchor, expansion)
  aggregate <- app_rnnc_aggregate_selection(scores, control_root)
  app_rnnc_write_csv(expansion, file.path(runtime_root, "expansion_scores.csv"))
  app_rnnc_write_csv(aggregate, file.path(runtime_root,
    "combined_selection_aggregate.csv"))
  app_rnnc_freeze_selection(runtime_root, aggregate, "bounded_expansion",
    control_root)
}

app_rnnc_verify_selection_freeze <- function(runtime_root) {
  path <- app_rnnc_verify_plan(runtime_root, "selection_freeze")
  freeze <- app_rnnc_read_csv(path)
  if (nrow(freeze) != 1L || isTRUE(freeze$selection_uses_protected_rows[[1L]]) ||
      isTRUE(freeze$final_test_opened_during_selection[[1L]]) ||
      isTRUE(freeze$article_promotion_authorized[[1L]])) {
    app_rnnc_stop("Selection freeze violates the protected-data boundary.")
  }
  freeze
}

app_rnnc_prepare_final <- function(runtime_root, final_root, control_root) {
  contract <- app_rnnc_contract(control_root)
  freeze <- app_rnnc_verify_selection_freeze(runtime_root)
  state <- app_rnnc_read_csv(file.path(runtime_root, "workflow_state.csv"))
  if (state$status[[1L]] != "SELECTION_FROZEN" || state$protected_rows_loaded[[1L]] != 0L) {
    app_rnnc_stop("Final preparation requires a clean frozen selection state.")
  }
  final_source <- app_rnnc_verify_final_inputs(final_root, control_root)
  metadata <- readRDS(file.path(runtime_root, "runtime_metadata.rds"))
  metadata$final_root <- normalizePath(final_root)
  metadata$final_source <- final_source
  metadata$protected_source_recorded <- TRUE
  metadata$protected_rows_loaded <- 0L
  metadata$selection_freeze_sha256 <- app_rnnc_sha256(file.path(runtime_root,
    "selection_freeze.csv"))
  app_rnnc_save_rds(metadata, file.path(runtime_root, "runtime_metadata.rds"))
  app_rnnc_write_csv(final_source, file.path(runtime_root, "final_source_receipt.csv"))
  members_per_shard <- contract$final_reservoir_members %/% contract$final_shards
  plan <- data.frame(worker_id = seq_len(contract$final_shards),
    candidate_id = freeze$candidate_id,
    first_member = seq.int(1L, contract$final_reservoir_members,
      by = members_per_shard), stringsAsFactors = FALSE)
  plan$last_member <- plan$first_member + members_per_shard - 1L
  plan$seed <- as.integer(202612230L + plan$worker_id * 100003L)
  app_rnnc_freeze_plan(runtime_root, "final_plan", plan)
  app_rnnc_state(runtime_root, "FINAL_READY", 0L,
    "Selection is immutable; protected paths are recorded but not yet loaded.")
  data.frame(status = "FINAL_READY", selected_candidate = freeze$candidate_id,
    workers = nrow(plan), members = contract$final_reservoir_members,
    stringsAsFactors = FALSE)
}

app_rnnc_final_worker_directory <- function(runtime_root, worker_id) {
  file.path(runtime_root, "final_workers", sprintf("worker_%05d", as.integer(worker_id)))
}

app_rnnc_run_final_worker <- function(runtime_root, worker_id, control_root) {
  contract <- app_rnnc_contract(control_root)
  freeze <- app_rnnc_verify_selection_freeze(runtime_root)
  plan <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root, "final_plan"))
  row <- plan[plan$worker_id == as.integer(worker_id), , drop = FALSE]
  if (nrow(row) != 1L || row$candidate_id != freeze$candidate_id) {
    app_rnnc_stop("Final worker is incompatible with the frozen selection.")
  }
  metadata <- readRDS(file.path(runtime_root, "runtime_metadata.rds"))
  app_rnnc_verify_external_source(metadata$module_root, control_root)
  app_rnnc_load_external_source(metadata$module_root, control_root)
  source <- metadata$final_source
  for (index in seq_len(nrow(source))) {
    if (app_rnnc_sha256(source$path[[index]]) != source$sha256[[index]]) {
      app_rnnc_stop("Final source changed after preparation.")
    }
  }
  design_path <- source$path[source$source_id == "final_design"]
  if (length(design_path) != 1L) app_rnnc_stop("Final design receipt is missing.")
  design <- readRDS(design_path)
  expected_score_rows <- contract$final_origins * contract$forecast_horizon
  if (design$scenario_id != contract$scenario_id ||
      length(design$fit_local) != contract$final_fit_rows ||
      length(design$score_local) != expected_score_rows ||
      !identical(as.numeric(design$tau), contract$tau) ||
      any(design$fit_local %in% design$score_local)) {
    app_rnnc_stop("Final design violates the frozen split contract.")
  }
  grid <- rbind(app_rnnc_candidate_grid(control_root, "anchor"),
    app_rnnc_candidate_grid(control_root, "expansion"))
  candidate <- app_rnnc_config_row(grid, freeze$candidate_id)
  context_rows <- seq_len(contract$context_rows)
  member_ids <- seq.int(row$first_member, row$last_member)
  fits <- lapply(member_ids, function(member) {
    app_rnnc_fit_member(design$y[context_rows], design$y[design$fit_local],
      candidate, contract$final_lambda_draws, contract$final_lambda_warmup,
      202612330L + member * 1009L)
  })
  fit_paths <- app_rnnc_ensemble_fit_paths(fits, contract$final_paths_per_member,
    as.integer(row$seed) + 30000000L)
  observed_blocks <- matrix(design$y[design$score_local],
    nrow = contract$final_origins, byrow = TRUE)
  recursive <- app_rnnc_ensemble_recursive(fits, observed_blocks,
    contract$forecast_horizon, contract$final_paths_per_member, contract$tau,
    as.integer(row$seed) + 60000000L)
  payload <- list(
    worker_id = as.integer(worker_id), candidate_id = freeze$candidate_id,
    member_ids = member_ids,
    plugin_forecast_paths = do.call(cbind, recursive$plugin_paths),
    integrated_forecast_paths = do.call(cbind, recursive$integrated_paths),
    plugin_fit_paths = fit_paths,
    score_local = design$score_local, fit_local = design$fit_local,
    protected_rows_loaded = length(design$score_local),
    parameter_scope = list(plugin = "posterior means fixed for whole path",
      integrated = "one paired beta-lambda draw fixed for whole path"))
  diagnostics <- do.call(rbind, lapply(seq_along(fits), function(index) {
    cbind(member_id = member_ids[[index]],
      summarize_copula_chain(fits[[index]]$readout))
  }))
  directory <- app_rnnc_final_worker_directory(runtime_root, worker_id)
  if (file.exists(directory)) app_rnnc_stop("Final worker output already exists.")
  dir.create(directory, recursive = TRUE)
  app_rnnc_save_rds(payload, file.path(directory, "predictive_paths.rds"))
  app_rnnc_write_csv(diagnostics, file.path(directory, "lambda_diagnostics.csv"))
  app_rnnc_write_csv(data.frame(worker_id = as.integer(worker_id),
    candidate_id = freeze$candidate_id, first_member = min(member_ids),
    last_member = max(member_ids), forecast_paths = nrow(payload$plugin_forecast_paths),
    forecast_rows = ncol(payload$plugin_forecast_paths),
    fit_rows = ncol(payload$plugin_fit_paths), protected_rows_loaded =
      length(design$score_local), stringsAsFactors = FALSE),
    file.path(directory, "summary.csv"))
  manifest <- app_rnnc_artifact_manifest(directory, c("predictive_paths.rds",
    "lambda_diagnostics.csv", "summary.csv"))
  app_rnnc_write_csv(manifest, file.path(directory, "artifact_manifest.csv"))
  file.create(file.path(directory, "DONE"))
  invisible(payload)
}

app_rnnc_collect_final_payloads <- function(runtime_root) {
  plan <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root, "final_plan"))
  payloads <- lapply(plan$worker_id, function(worker_id) {
    directory <- app_rnnc_final_worker_directory(runtime_root, worker_id)
    if (!file.exists(file.path(directory, "DONE"))) {
      app_rnnc_stop("Missing final worker ", worker_id, ".")
    }
    app_rnnc_verify_artifact_manifest(directory)
    readRDS(file.path(directory, "predictive_paths.rds"))
  })
  member_ids <- unlist(lapply(payloads, `[[`, "member_ids"), use.names = FALSE)
  if (!identical(sort(member_ids), seq_len(100L)) || anyDuplicated(member_ids)) {
    app_rnnc_stop("Final reservoir-member allocation is incomplete or duplicated.")
  }
  payloads
}

app_rnnc_final_score_rows <- function(plugin_paths, integrated_paths, oracle,
                                      contract) {
  actions <- list(plugin_type1 = app_rnnc_quantiles(plugin_paths, contract$tau, 1L),
    plugin_type8 = app_rnnc_quantiles(plugin_paths, contract$tau, 8L),
    integrated_type1 = app_rnnc_quantiles(integrated_paths, contract$tau, 1L),
    integrated_type8 = app_rnnc_quantiles(integrated_paths, contract$tau, 8L))
  metadata <- data.frame(action = names(actions),
    operator = c("parameter_mean_plugin", "parameter_mean_plugin",
      "posterior_integrated", "posterior_integrated"),
    quantile_type = c(1L, 8L, 1L, 8L), stringsAsFactors = FALSE)
  scores <- do.call(rbind, lapply(seq_along(actions), function(index) {
    cbind(metadata[index, , drop = FALSE],
      app_rnnc_score_action(oracle, actions[[index]], contract))
  }))
  list(actions = actions, scores = scores)
}

app_rnnc_finalize_final <- function(runtime_root, control_root) {
  contract <- app_rnnc_contract(control_root)
  freeze <- app_rnnc_verify_selection_freeze(runtime_root)
  payloads <- app_rnnc_collect_final_payloads(runtime_root)
  metadata <- readRDS(file.path(runtime_root, "runtime_metadata.rds"))
  source <- metadata$final_source
  oracle_path <- source$path[source$source_id == "final_oracle"]
  design_path <- source$path[source$source_id == "final_design"]
  reference_path <- source$path[source$source_id == "final_mq_scores"]
  if (length(oracle_path) != 1L || length(design_path) != 1L ||
      length(reference_path) != 1L) app_rnnc_stop("Final source receipt is incomplete.")
  oracle <- readRDS(oracle_path)
  design <- readRDS(design_path)
  if (oracle$n_paths != 32768L || nrow(oracle$true_q) !=
      contract$final_evaluation_rows || !identical(as.numeric(oracle$tau),
      contract$tau)) app_rnnc_stop("Final oracle violates the frozen contract.")
  plugin <- do.call(rbind, lapply(payloads, `[[`, "plugin_forecast_paths"))
  integrated <- do.call(rbind, lapply(payloads, `[[`, "integrated_forecast_paths"))
  fit_paths <- do.call(rbind, lapply(payloads, `[[`, "plugin_fit_paths"))
  expected_paths <- contract$final_reservoir_members * contract$final_paths_per_member
  if (nrow(plugin) != expected_paths || nrow(integrated) != expected_paths ||
      ncol(plugin) != contract$final_evaluation_rows ||
      ncol(integrated) != contract$final_evaluation_rows) {
    app_rnnc_stop("Final pooled predictive paths have the wrong dimensions.")
  }
  result <- app_rnnc_final_score_rows(plugin, integrated, oracle, contract)
  result$scores$candidate_id <- freeze$candidate_id
  result$scores$scenario_id <- contract$scenario_id
  result$scores$reservoir_members <- contract$final_reservoir_members
  result$scores$paths_per_origin <- expected_paths
  result$scores$article_promotion_authorized <- FALSE
  fit_type1 <- app_rnnc_quantiles(fit_paths, contract$tau, 1L)
  fit_type8 <- app_rnnc_quantiles(fit_paths, contract$tau, 8L)
  fit_summary <- rbind(cbind(action = "plugin_type1", quantile_type = 1L,
    app_rnnc_fit_metrics(fit_type1, design$true_q[design$fit_local, , drop = FALSE])),
    cbind(action = "plugin_type8", quantile_type = 8L,
      app_rnnc_fit_metrics(fit_type8, design$true_q[design$fit_local, , drop = FALSE])))
  reference <- app_rnnc_read_csv(reference_path)
  mcmc <- reference$inference_method == "mcmc"
  reference_comparison <- reference[mcmc, c("model_id", "fit_structure",
    "likelihood_family", "canonical_origin_marginal_dgp_integrated_acrps",
    "canonical_realized_acrps", "canonical_origin_marginal_oracle_quantile_rmse",
    "canonical_raw_crossing_pairs", "canonical_contract_crossing_pairs")]
  primary <- result$scores$operator == "parameter_mean_plugin" &
    result$scores$quantile_type == 1L
  reference_comparison$rnnc_primary_dgp_integrated_acrps <-
    result$scores$dgp_integrated_acrps[primary]
  reference_comparison$rnnc_minus_mq <-
    reference_comparison$rnnc_primary_dgp_integrated_acrps -
    reference_comparison$canonical_origin_marginal_dgp_integrated_acrps
  app_rnnc_write_csv(result$scores, file.path(runtime_root, "final_score_summary.csv"))
  app_rnnc_write_csv(fit_summary, file.path(runtime_root, "final_fit_summary.csv"))
  app_rnnc_write_csv(reference_comparison, file.path(runtime_root,
    "mq_reference_comparison.csv"))
  app_rnnc_save_rds(list(forecast_actions = result$actions,
    fit_actions = list(plugin_type1 = fit_type1, plugin_type8 = fit_type8),
    forecast_map = oracle$forecast_map, tau = contract$tau,
    selected_candidate = freeze$candidate_id,
    interpretation = "RNNC is an independent reconstruction, not a verified MATLAB port."),
    file.path(runtime_root, "final_quantile_actions.rds"))
  output_files <- c("selection_freeze.csv", "selection_freeze_receipt.csv",
    "final_plan.csv", "final_plan_receipt.csv", "final_score_summary.csv",
    "final_fit_summary.csv", "mq_reference_comparison.csv",
    "final_quantile_actions.rds", "selector_source_receipt.csv",
    "final_source_receipt.csv", "rnnc_external_source_receipt.csv",
    "frozen_contract_receipt.csv")
  manifest <- app_rnnc_artifact_manifest(runtime_root, output_files)
  app_rnnc_write_csv(manifest, file.path(runtime_root, "final_manifest.csv"))
  app_rnnc_state(runtime_root, "COMPLETE_REVIEW_ONLY",
    contract$final_evaluation_rows,
    "Benchmark complete; no automatic scenario or article promotion is authorized.")
  result$scores
}

app_rnnc_status <- function(runtime_root, control_root) {
  app_rnnc_contract(control_root)
  count_stage <- function(plan_name, directory_name) {
    plan_path <- file.path(runtime_root, paste0(plan_name, ".csv"))
    if (!file.exists(plan_path)) return(c(expected = 0L, completed = 0L))
    plan <- app_rnnc_read_csv(plan_path)
    directories <- file.path(runtime_root, directory_name,
      sprintf("worker_%05d", plan$worker_id))
    c(expected = nrow(plan), completed = sum(file.exists(file.path(directories, "DONE"))))
  }
  anchor <- count_stage("anchor_plan", "anchor_workers")
  expansion <- count_stage("expansion_plan", "expansion_workers")
  final <- count_stage("final_plan", "final_workers")
  result <- data.frame(stage = c("anchor_selection", "bounded_expansion",
    "final_evaluation"), expected = c(anchor[[1L]], expansion[[1L]], final[[1L]]),
    completed = c(anchor[[2L]], expansion[[2L]], final[[2L]]),
    stringsAsFactors = FALSE)
  result$remaining <- result$expected - result$completed
  result$failed <- 0L
  for (index in seq_len(nrow(result))) {
    directory <- c("anchor_workers", "expansion_workers", "final_workers")[[index]]
    root <- file.path(runtime_root, directory)
    if (dir.exists(root)) result$failed[[index]] <- length(list.files(root,
      pattern = "^FAILED$", recursive = TRUE, full.names = TRUE))
  }
  state_path <- file.path(runtime_root, "workflow_state.csv")
  result$workflow_status <- if (file.exists(state_path)) {
    app_rnnc_read_csv(state_path)$status[[1L]]
  } else "NOT_PREPARED"
  result$article_promotion_authorized <- FALSE
  result
}

app_rnnc_matched_feature_fit_diagnostic <- function(features, y, margin = NULL,
                                                    seed = 1L) {
  if (!is.matrix(features) || nrow(features) != length(y) || any(!is.finite(features)) ||
      any(!is.finite(y))) app_rnnc_stop("Matched-feature diagnostic inputs are invalid.")
  if (is.null(margin)) margin <- fit_margin_kde(y)
  readout <- fit_copula_ridge(cbind(features, features^2), y, margin,
    n_draws = 400L, warmup = 400L, seed = seed)
  list(readout = readout,
    scope = "one-step readout diagnostic only; cannot select the native RNNC or claim recursive comparability",
    input_intercept = FALSE, squared_features_added = TRUE)
}
