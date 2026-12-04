app_rnnc_v2_contract <- function(control_root) {
  path <- file.path(control_root, "application", "config",
    "joint_qdesn_regime_rnnc_calibration_v2.csv")
  table <- app_rnnc_read_csv(path)
  if (!identical(names(table), c("section", "name", "value", "type", "description")) ||
      anyDuplicated(table$name)) app_rnnc_stop("RNNC V2 contract is malformed.")
  values <- setNames(table$value, table$name)
  integer_names <- c("context_rows", "selection_fit_rows",
    "selection_calibration_rows", "selection_origins", "forecast_horizon",
    "origin_stride", "primary_quantile_type", "sensitivity_quantile_type",
    "broad_candidates", "broad_replicates", "broad_reservoir_members",
    "broad_paths_per_member", "broad_lambda_draws", "broad_lambda_warmup",
    "architecture_advance", "architecture_reservoir_members",
    "architecture_paths_per_member", "architecture_lambda_draws",
    "architecture_lambda_warmup", "calibration_architectures",
    "calibration_settings", "calibration_replicates",
    "calibration_reservoir_members", "calibration_paths_per_member",
    "calibration_lambda_draws", "calibration_lambda_warmup",
    "qualification_candidates", "qualification_reservoir_members",
    "qualification_paths_per_member", "qualification_lambda_draws",
    "qualification_lambda_warmup", "maximum_physical_workers",
    "minimum_reserved_physical_cores")
  numeric_names <- c("minimum_data_free_gib", "minimum_available_memory_gib")
  required <- c("contract_version", "run_tag", "scenario_id",
    "required_control_branch", "required_control_base_head",
    "required_selector_branch", "required_selector_head", "rnnc_commit",
    "quantile_grid", "trapezoidal_weights", integer_names, numeric_names,
    "required_hostname", "pinned_r_version")
  if (!all(required %in% names(values))) app_rnnc_stop("RNNC V2 contract is incomplete.")
  contract <- as.list(values)
  for (name in integer_names) contract[[name]] <- as.integer(values[[name]])
  for (name in numeric_names) contract[[name]] <- as.numeric(values[[name]])
  contract$tau <- app_rnnc_parse_numbers(values[["quantile_grid"]], "quantile grid")
  contract$weights <- app_rnnc_parse_numbers(values[["trapezoidal_weights"]],
    "score weights")
  contract$table <- table
  contract$path <- path
  if (contract$contract_version != "joint_qdesn_regime_rnnc_calibration_v2" ||
      contract$scenario_id != "regime_shift" ||
      !identical(contract$tau, c(.05, .10, .25, .50, .75, .90, .95)) ||
      !identical(contract$weights, c(.025, .100, .200, .250, .200, .100, .025)) ||
      contract$context_rows != 500L || contract$selection_fit_rows != 1000L ||
      contract$selection_calibration_rows != 300L ||
      contract$selection_origins != 10L || contract$forecast_horizon != 30L ||
      contract$origin_stride != 30L || contract$broad_candidates != 64L ||
      contract$architecture_advance != 12L || contract$calibration_architectures != 4L ||
      contract$calibration_settings != 9L || contract$qualification_candidates != 8L) {
    app_rnnc_stop("RNNC V2 contract violates its scientific invariants.")
  }
  contract
}

app_rnnc_v2_halton <- function(index, base) {
  value <- 0
  factor <- 1 / base
  while (index > 0L) {
    value <- value + factor * (index %% base)
    index <- index %/% base
    factor <- factor / base
  }
  value
}

app_rnnc_v2_architecture_grid <- function(control_root) {
  base_columns <- c("candidate_id", "candidate_role", "n_units", "lags", "leak",
    "spectral_radius", "connection_probability", "input_probability",
    "input_scale", "bias_scale", "prior_shape", "prior_scale",
    "selection_eligible", "description")
  anchors <- app_rnnc_candidate_grid(control_root, "anchor")[, base_columns]
  expansion <- app_rnnc_candidate_grid(control_root, "expansion")[, base_columns]
  expansion$candidate_role <- "v1_unrun_expansion"
  explicit <- data.frame(
    candidate_id = sprintf("rnnc_mq_transfer_%02d", 1:4),
    candidate_role = "mq_informed_transfer",
    n_units = c(36, 72, 36, 72),
    lags = c("1;2;3;4;5;6;7;8;9;10;11", "1;2;3;4;5;6;7;8;9;10;11",
      "1;2;3;6;11", "1;2;3;6;11"), leak = c(.9995, .9995, .7, .7),
    spectral_radius = c(.17890468825, .17890468825, .35, .35),
    connection_probability = c(.2, .2, .1, .1),
    input_probability = c(.05, .05, .2, .2), input_scale = c(.003, .003, .03, .03),
    bias_scale = c(.1, .1, .03, .03), prior_shape = .5, prior_scale = 2.5,
    selection_eligible = TRUE,
    description = c("MQ-informed width 36 with eleven consecutive lags.",
      "MQ-informed width 72 with eleven consecutive lags.",
      "MQ-informed sparse long-lag width 36.", "MQ-informed sparse long-lag width 72."),
    stringsAsFactors = FALSE)
  units <- c(24, 36, 48, 72, 96, 120, 160, 240, 320)
  lag_sets <- c("1;2;3", "1;2;3;4;5;6", "1;2;3;4;5;6;7;8;9;10;11",
    "1;2;3;6;11", "1;2;3;4;5;6;12", "1;2;3;4;5;6;12;24",
    "1;2;3;6;12;24;36")
  sf <- do.call(rbind, lapply(seq_len(44L), function(index) {
    h <- vapply(c(2, 3, 5, 7, 11, 13, 17, 19), function(base) {
      app_rnnc_v2_halton(index + 13L, base)
    }, numeric(1L))
    log_map <- function(lo, hi, p) exp(log(lo) + p * (log(hi) - log(lo)))
    data.frame(candidate_id = sprintf("rnnc_sf_%02d", index),
      candidate_role = "deterministic_space_filling",
      n_units = units[pmin(length(units), floor(h[[1L]] * length(units)) + 1L)],
      lags = lag_sets[pmin(length(lag_sets), floor(h[[2L]] * length(lag_sets)) + 1L)],
      leak = .05 + .95 * h[[3L]], spectral_radius = .05 + .94 * h[[4L]],
      connection_probability = log_map(.03, .40, h[[5L]]),
      input_probability = log_map(.03, 1, h[[6L]]),
      input_scale = log_map(.003, .70, h[[7L]]),
      bias_scale = log_map(.003, .30, h[[8L]]), prior_shape = .5,
      prior_scale = 2.5, selection_eligible = TRUE,
      description = "Deterministic low-discrepancy architecture candidate.",
      stringsAsFactors = FALSE)
  }))
  sf[1L, c("n_units", "lags", "leak", "spectral_radius",
    "connection_probability", "input_probability", "input_scale", "bias_scale")] <-
    list(24, "1;2;3", .05, .05, .03, .03, .003, .003)
  sf[2L, c("n_units", "lags", "leak", "spectral_radius",
    "connection_probability", "input_probability", "input_scale", "bias_scale")] <-
    list(320, "1;2;3;4;5;6;12;24", 1, .99, .10, .20, .10, .10)
  sf[3L, c("n_units", "lags", "leak", "spectral_radius",
    "connection_probability", "input_probability", "input_scale", "bias_scale")] <-
    list(160, "1;2;3;6;12;24;36", .70, .50, .40, 1, .03, .03)
  sf[4L, c("n_units", "lags", "leak", "spectral_radius",
    "connection_probability", "input_probability", "input_scale", "bias_scale")] <-
    list(96, "1;2;3;6;11", .35, .80, .20, .40, .70, .30)
  sf$description[1:4] <- paste(sf$description[1:4],
    "Explicit search-boundary representative.")
  grid <- rbind(anchors, expansion, explicit, sf)
  grid$architecture_id <- grid$candidate_id
  grid$configuration_id <- grid$candidate_id
  grid$bandwidth_multiplier <- 1
  grid <- grid[, c("configuration_id", "architecture_id", base_columns,
    "bandwidth_multiplier")]
  if (nrow(grid) != 64L || anyDuplicated(grid$configuration_id) ||
      min(grid$n_units) != 24L || max(grid$n_units) != 320L ||
      !identical(range(grid$leak), c(.05, 1)) ||
      !identical(range(grid$spectral_radius), c(.05, .99)) ||
      !identical(range(grid$connection_probability), c(.03, .40)) ||
      !identical(range(grid$input_probability), c(.03, 1)) ||
      !identical(range(grid$input_scale), c(.003, .70)) ||
      !identical(range(grid$bias_scale), c(.003, .30))) {
    app_rnnc_stop("RNNC V2 architecture grid is malformed.")
  }
  grid
}

app_rnnc_v2_calibration_settings <- function() {
  data.frame(setting_id = sprintf("cal_%02d", 1:9),
    bandwidth_multiplier = c(1, .5, .75, 1.5, 2, 1, 1, 1, 1),
    prior_shape = c(.5, .5, .5, .5, .5, .3, .5, 1, 2),
    prior_scale = c(2.5, 2.5, 2.5, 2.5, 2.5, .25, 25, 1, 10),
    description = c("V1 default", "half KDE bandwidth", "three-quarter KDE bandwidth",
      "one-and-a-half KDE bandwidth", "double KDE bandwidth",
      "small-shape small-scale Weibull", "diffuse-scale default-shape Weibull",
      "unit exponential Weibull", "shape-two broad Weibull"),
    stringsAsFactors = FALSE)
}

app_rnnc_v2_fit_member <- function(y_context, y_fit, candidate, n_draws, warmup, seed) {
  if (!exists("fit_margin_kde", mode = "function", inherits = TRUE)) {
    app_rnnc_stop("Verified RNNC source has not been loaded.")
  }
  bandwidth <- stats::bw.nrd0(y_fit) * as.numeric(candidate$bandwidth_multiplier)
  margin <- fit_margin_kde(y_fit, bandwidth = bandwidth)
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
      bandwidth_multiplier = as.numeric(candidate$bandwidth_multiplier),
      feature_contract = "b_t=(h_t,h_t^2); no intercept")),
    class = "copula_esn_pipeline")
}

app_rnnc_v2_fit_ensemble <- function(y_context, y_fit, candidate, members,
                                     n_draws, warmup, seed_base) {
  lapply(seq_len(members), function(member) app_rnnc_v2_fit_member(y_context, y_fit,
    candidate, n_draws, warmup, seed_base + member * 1009L))
}

app_rnnc_v2_recursive <- function(fits, observed_blocks, horizon,
                                  paths_per_member, tau, seed_base,
                                  include_integrated = FALSE) {
  if (isTRUE(include_integrated)) {
    return(app_rnnc_ensemble_recursive(fits, observed_blocks, horizon,
      paths_per_member, tau, seed_base))
  }
  states <- lapply(fits, `[[`, "state")
  rows <- nrow(observed_blocks) * horizon
  plugin_type1 <- plugin_type8 <- matrix(NA_real_, rows, length(tau))
  for (origin in seq_len(nrow(observed_blocks))) {
    plugin <- do.call(rbind, lapply(seq_along(fits), function(member) {
      app_rnnc_plugin_paths(fits[[member]], states[[member]], horizon,
        paths_per_member, seed_base + origin * 100003L + member * 1009L)
    }))
    at <- seq.int((origin - 1L) * horizon + 1L, origin * horizon)
    plugin_type1[at, ] <- app_rnnc_quantiles(plugin, tau, 1L)
    plugin_type8[at, ] <- app_rnnc_quantiles(plugin, tau, 8L)
    for (member in seq_along(fits)) {
      states[[member]] <- app_rnnc_advance_state(fits[[member]], states[[member]],
        observed_blocks[origin, ])
    }
  }
  list(plugin_type1 = plugin_type1, plugin_type8 = plugin_type8,
    final_states = states)
}

app_rnnc_v2_plan <- function(configurations, source_ids, stage, members,
                             paths, draws, warmup, seed_base) {
  configurations <- configurations[order(configurations$configuration_id), , drop = FALSE]
  plan <- merge(data.frame(source_id = source_ids, stringsAsFactors = FALSE),
    configurations, by = NULL, sort = FALSE)
  plan <- plan[order(plan$configuration_id, plan$source_id), , drop = FALSE]
  plan$worker_id <- seq_len(nrow(plan))
  plan$stage <- stage
  plan$reservoir_members <- as.integer(members)
  plan$paths_per_member <- as.integer(paths)
  plan$lambda_draws <- as.integer(draws)
  plan$lambda_warmup <- as.integer(warmup)
  plan$seed <- as.integer(seed_base + plan$worker_id * 100003L)
  plan[, c("worker_id", "stage", "source_id", "seed", "reservoir_members",
    "paths_per_member", "lambda_draws", "lambda_warmup", names(configurations))]
}

app_rnnc_v2_state <- function(runtime_root, status, note = "") {
  app_rnnc_state(runtime_root, status, 0L, note)
}

app_rnnc_v2_prepare <- function(selector_root, module_root, runtime_root, control_root) {
  contract <- app_rnnc_v2_contract(control_root)
  if (file.exists(runtime_root)) app_rnnc_stop("Runtime already exists: ", runtime_root)
  source_receipt <- app_rnnc_verify_selector_inputs(selector_root, control_root)
  external_receipt <- app_rnnc_verify_external_source(module_root, control_root)
  source_ids <- unique(source_receipt$source_id)
  if (!identical(source_ids, sprintf("s1_rep%02d", 1:5))) {
    app_rnnc_stop("Expected exactly five ordered S1 sources.")
  }
  dir.create(runtime_root, recursive = TRUE, showWarnings = FALSE)
  app_rnnc_write_csv(source_receipt, file.path(runtime_root, "selector_source_receipt.csv"))
  app_rnnc_write_csv(external_receipt,
    file.path(runtime_root, "rnnc_external_source_receipt.csv"))
  metadata <- list(control_root = normalizePath(control_root),
    selector_root = normalizePath(selector_root), module_root = normalizePath(module_root),
    selector_source = source_receipt,
    control_head = app_rnnc_git_value(control_root, c("rev-parse", "HEAD")),
    protected_source_recorded = FALSE, protected_rows_loaded = 0L)
  app_rnnc_save_rds(metadata, file.path(runtime_root, "runtime_metadata.rds"))
  grid <- app_rnnc_v2_architecture_grid(control_root)
  app_rnnc_freeze_plan(runtime_root, "architecture_registry", grid)
  broad_sources <- source_ids[c(1L, 5L)]
  plan <- app_rnnc_v2_plan(grid, broad_sources, "broad",
    contract$broad_reservoir_members, contract$broad_paths_per_member,
    contract$broad_lambda_draws, contract$broad_lambda_warmup, 202612031L)
  app_rnnc_freeze_plan(runtime_root, "broad_plan", plan)
  frozen_files <- c(contract$path,
    file.path(control_root, "application/R/joint_qdesn_regime_rnnc_calibration_v2.R"),
    file.path(control_root, "application/scripts/run_joint_qdesn_regime_rnnc_calibration_v2.R"),
    file.path(control_root, "application/config/joint_qdesn_regime_rnnc_source_manifest_v1.csv"),
    file.path(control_root, "application/config/joint_qdesn_regime_rnnc_external_source_v1.csv"))
  app_rnnc_write_csv(data.frame(relative_path = sub(paste0("^", control_root, "/"), "",
    frozen_files), sha256 = vapply(frozen_files, app_rnnc_sha256, character(1L)),
    stringsAsFactors = FALSE), file.path(runtime_root, "frozen_contract_receipt.csv"))
  app_rnnc_v2_state(runtime_root, "BROAD_READY",
    "Mandatory broad screen is frozen; no protected source is recorded or loaded.")
  data.frame(stage = "broad", workers = nrow(plan), candidates = nrow(grid),
    protected_rows_loaded = 0L, stringsAsFactors = FALSE)
}

app_rnnc_v2_worker_directory <- function(runtime_root, stage, worker_id) {
  file.path(runtime_root, paste0(stage, "_workers"),
    sprintf("worker_%05d", as.integer(worker_id)))
}

app_rnnc_v2_run_worker <- function(runtime_root, stage, worker_id, control_root) {
  if (!stage %in% c("broad", "architecture", "calibration", "qualification")) {
    app_rnnc_stop("Invalid RNNC V2 stage.")
  }
  contract <- app_rnnc_v2_contract(control_root)
  plan <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root, paste0(stage, "_plan")))
  row <- plan[plan$worker_id == as.integer(worker_id), , drop = FALSE]
  if (nrow(row) != 1L) app_rnnc_stop("Unknown RNNC V2 worker.")
  directory <- app_rnnc_v2_worker_directory(runtime_root, stage, worker_id)
  if (file.exists(file.path(directory, "DONE"))) {
    app_rnnc_verify_artifact_manifest(directory)
    return(invisible(app_rnnc_read_csv(file.path(directory, "score_summary.csv"))))
  }
  if (file.exists(directory)) app_rnnc_stop("Partial worker output exists: ", directory)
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
  if (any(vapply(c(fixture_path, oracle_path), app_rnnc_sha256,
      character(1L)) != expected)) app_rnnc_stop("Selection source changed after prepare.")
  fixture <- readRDS(fixture_path)
  oracle <- readRDS(oracle_path)
  total <- contract$context_rows + contract$selection_fit_rows +
    contract$selection_calibration_rows
  if (fixture$scenario_id != contract$scenario_id || length(fixture$y) != total ||
      fixture$protected_rows_persisted != 0L ||
      nrow(oracle$true_q) != contract$selection_calibration_rows ||
      oracle$n_paths != 32768L || !identical(as.numeric(fixture$tau), contract$tau)) {
    app_rnnc_stop("Selection fixture/oracle violates the frozen split contract.")
  }
  context <- seq_len(contract$context_rows)
  fit_rows <- seq.int(contract$context_rows + 1L,
    contract$context_rows + contract$selection_fit_rows)
  calibration <- seq.int(max(fit_rows) + 1L, total)
  started <- proc.time()[["elapsed"]]
  fits <- app_rnnc_v2_fit_ensemble(fixture$y[context], fixture$y[fit_rows], row,
    as.integer(row$reservoir_members), as.integer(row$lambda_draws),
    as.integer(row$lambda_warmup), as.integer(row$seed))
  fit_paths <- app_rnnc_ensemble_fit_paths(fits, as.integer(row$paths_per_member),
    as.integer(row$seed) + 30000000L)
  fit_q1 <- app_rnnc_quantiles(fit_paths, contract$tau, contract$primary_quantile_type)
  fit_q8 <- app_rnnc_quantiles(fit_paths, contract$tau,
    contract$sensitivity_quantile_type)
  observed_blocks <- matrix(fixture$y[calibration],
    nrow = contract$selection_origins, byrow = TRUE)
  recursive <- app_rnnc_v2_recursive(fits, observed_blocks,
    contract$forecast_horizon, as.integer(row$paths_per_member), contract$tau,
    as.integer(row$seed) + 60000000L, include_integrated = stage == "qualification")
  actions <- list(plugin_type1 = recursive$plugin_type1,
    plugin_type8 = recursive$plugin_type8)
  if (stage == "qualification") {
    actions$integrated_type1 <- recursive$integrated_type1
    actions$integrated_type8 <- recursive$integrated_type8
  }
  action_metadata <- data.frame(action = names(actions),
    operator = ifelse(grepl("integrated", names(actions)), "posterior_integrated",
      "parameter_mean_plugin"),
    quantile_type = ifelse(grepl("type8", names(actions)), 8L, 1L),
    stringsAsFactors = FALSE)
  fit_primary <- app_rnnc_fit_metrics(fit_q1,
    fixture$true_q[fit_rows, , drop = FALSE])
  scores <- do.call(rbind, lapply(seq_along(actions), function(index) {
    cbind(action_metadata[index, , drop = FALSE],
      app_rnnc_score_action(oracle, actions[[index]], contract))
  }))
  scores$worker_id <- as.integer(worker_id)
  scores$stage <- stage
  scores$configuration_id <- row$configuration_id
  scores$architecture_id <- row$architecture_id
  scores$source_id <- row$source_id
  scores$fit_mae <- fit_primary$fit_mae
  scores$fit_rmse <- fit_primary$fit_rmse
  scores$protected_rows_loaded <- 0L
  scores$elapsed_seconds <- proc.time()[["elapsed"]] - started
  fit_metrics <- rbind(cbind(quantile_type = 1L, fit_primary),
    cbind(quantile_type = 8L, app_rnnc_fit_metrics(fit_q8,
      fixture$true_q[fit_rows, , drop = FALSE])))
  diagnostics <- do.call(rbind, lapply(seq_along(fits), function(member) {
    cbind(member = member, summarize_copula_chain(fits[[member]]$readout))
  }))
  dir.create(directory, recursive = TRUE)
  app_rnnc_write_csv(scores, file.path(directory, "score_summary.csv"))
  app_rnnc_write_csv(fit_metrics, file.path(directory, "fit_summary.csv"))
  app_rnnc_write_csv(diagnostics, file.path(directory, "lambda_diagnostics.csv"))
  app_rnnc_save_rds(list(actions = actions, fit_type1 = fit_q1,
    fit_type8 = fit_q8, forecast_map = oracle$forecast_map,
    source_id = row$source_id, configuration_id = row$configuration_id,
    protected_rows_loaded = 0L), file.path(directory, "quantile_actions.rds"))
  manifest <- app_rnnc_artifact_manifest(directory, c("score_summary.csv",
    "fit_summary.csv", "lambda_diagnostics.csv", "quantile_actions.rds"))
  app_rnnc_write_csv(manifest, file.path(directory, "artifact_manifest.csv"))
  file.create(file.path(directory, "DONE"))
  invisible(scores)
}

app_rnnc_v2_collect <- function(runtime_root, stage) {
  plan <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root, paste0(stage, "_plan")))
  rows <- lapply(plan$worker_id, function(worker_id) {
    directory <- app_rnnc_v2_worker_directory(runtime_root, stage, worker_id)
    if (!file.exists(file.path(directory, "DONE"))) {
      app_rnnc_stop("Missing ", stage, " worker ", worker_id, ".")
    }
    app_rnnc_verify_artifact_manifest(directory)
    table <- app_rnnc_read_csv(file.path(directory, "score_summary.csv"))
    primary <- table$operator == "parameter_mean_plugin" & table$quantile_type == 1L
    if (sum(primary) != 1L || table$protected_rows_loaded[primary] != 0L) {
      app_rnnc_stop("RNNC V2 worker primary action is malformed.")
    }
    table[primary, , drop = FALSE]
  })
  do.call(rbind, rows)
}

app_rnnc_v2_aggregate <- function(scores, expected_replicates) {
  ids <- unique(scores$configuration_id)
  aggregate <- do.call(rbind, lapply(ids, function(id) {
    rows <- scores[scores$configuration_id == id, , drop = FALSE]
    values <- rows$dgp_integrated_acrps
    n <- length(values)
    se <- if (n > 1L) stats::sd(values) / sqrt(n) else NA_real_
    critical <- if (n > 1L) stats::qt(.975, n - 1L) else NA_real_
    data.frame(configuration_id = id, architecture_id = rows$architecture_id[[1L]],
      replicates = n, mean_dgp_integrated_acrps = mean(values),
      median_dgp_integrated_acrps = stats::median(values),
      lower_95_replicate_interval = mean(values) - critical * se,
      upper_95_replicate_interval = mean(values) + critical * se,
      mean_realized_acrps = mean(rows$realized_acrps),
      mean_oracle_quantile_rmse = mean(rows$oracle_quantile_rmse),
      mean_fit_rmse = mean(rows$fit_rmse),
      total_raw_crossing_pairs = sum(rows$raw_crossing_pairs),
      mean_elapsed_seconds = mean(rows$elapsed_seconds),
      eligible = n == expected_replicates && all(is.finite(unlist(rows[, c(
        "dgp_integrated_acrps", "realized_acrps", "oracle_quantile_rmse",
        "fit_rmse")]))) && sum(rows$raw_crossing_pairs) == 0L,
      stringsAsFactors = FALSE)
  }))
  aggregate[order(!aggregate$eligible, aggregate$mean_dgp_integrated_acrps,
    aggregate$configuration_id), , drop = FALSE]
}

app_rnnc_v2_diverse_ids <- function(configurations, selected_ids, count) {
  remaining <- configurations[!configurations$configuration_id %in% selected_ids, , drop = FALSE]
  if (!nrow(remaining) || count < 1L) return(character())
  encode <- function(x) {
    lags <- strsplit(x$lags, ";", fixed = TRUE)
    matrix(c(log(x$n_units), vapply(lags, length, integer(1L)),
      vapply(lags, function(z) max(as.numeric(z)), numeric(1L)), x$leak,
      x$spectral_radius, log(x$connection_probability), log(x$input_probability),
      log(x$input_scale), log(x$bias_scale)), nrow = nrow(x))
  }
  all_x <- configurations
  z <- scale(encode(all_x))
  rownames(z) <- all_x$configuration_id
  chosen <- selected_ids
  additions <- character()
  for (step in seq_len(min(count, nrow(remaining)))) {
    pool <- setdiff(remaining$configuration_id, chosen)
    distance <- vapply(pool, function(id) {
      min(sqrt(rowSums((z[chosen, , drop = FALSE] -
        matrix(z[id, ], nrow = length(chosen), ncol = ncol(z), byrow = TRUE))^2)))
    }, numeric(1L))
    next_id <- sort(pool[distance == max(distance)])[1L]
    chosen <- c(chosen, next_id)
    additions <- c(additions, next_id)
  }
  additions
}

app_rnnc_v2_plan_from_ids <- function(runtime_root, ids) {
  registry <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root,
    "architecture_registry"))
  selected <- registry[match(ids, registry$configuration_id), , drop = FALSE]
  if (anyNA(selected$configuration_id)) app_rnnc_stop("Unknown architecture selection.")
  selected
}

app_rnnc_v2_finalize_broad <- function(runtime_root, control_root) {
  contract <- app_rnnc_v2_contract(control_root)
  scores <- app_rnnc_v2_collect(runtime_root, "broad")
  aggregate <- app_rnnc_v2_aggregate(scores, contract$broad_replicates)
  app_rnnc_write_csv(scores, file.path(runtime_root, "broad_scores.csv"))
  app_rnnc_write_csv(aggregate, file.path(runtime_root, "broad_aggregate.csv"))
  eligible <- aggregate[aggregate$eligible, , drop = FALSE]
  if (nrow(eligible) < contract$architecture_advance) {
    app_rnnc_stop("Too few broad candidates passed the hard gates.")
  }
  baseline <- "rnnc_paper_anchor"
  if (!baseline %in% eligible$configuration_id) {
    app_rnnc_stop("The V1 baseline failed the broad hard gates.")
  }
  ranked <- eligible$configuration_id
  top <- unique(c(baseline, ranked))[seq_len(8L)]
  registry <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root,
    "architecture_registry"))
  diverse <- app_rnnc_v2_diverse_ids(registry, top, 4L)
  ids <- c(top, diverse)
  if (length(unique(ids)) != contract$architecture_advance) {
    app_rnnc_stop("Broad advancement did not produce twelve unique architectures.")
  }
  configurations <- app_rnnc_v2_plan_from_ids(runtime_root, ids)
  metadata <- readRDS(file.path(runtime_root, "runtime_metadata.rds"))
  plan <- app_rnnc_v2_plan(configurations, unique(metadata$selector_source$source_id),
    "architecture", contract$architecture_reservoir_members,
    contract$architecture_paths_per_member, contract$architecture_lambda_draws,
    contract$architecture_lambda_warmup, 202612131L)
  app_rnnc_freeze_plan(runtime_root, "architecture_plan", plan)
  app_rnnc_write_csv(data.frame(configuration_id = ids,
    advancement_role = c(rep("top_score_or_baseline", 8L), rep("diversity", 4L)),
    stringsAsFactors = FALSE), file.path(runtime_root, "broad_advancement.csv"))
  app_rnnc_v2_state(runtime_root, "ARCHITECTURE_READY",
    "Twelve broad candidates advanced; protected data remain unavailable.")
  data.frame(status = "ARCHITECTURE_READY", workers = nrow(plan), stringsAsFactors = FALSE)
}

app_rnnc_v2_finalize_architecture <- function(runtime_root, control_root) {
  contract <- app_rnnc_v2_contract(control_root)
  scores <- app_rnnc_v2_collect(runtime_root, "architecture")
  aggregate <- app_rnnc_v2_aggregate(scores, 5L)
  app_rnnc_write_csv(scores, file.path(runtime_root, "architecture_scores.csv"))
  app_rnnc_write_csv(aggregate, file.path(runtime_root, "architecture_aggregate.csv"))
  eligible <- aggregate[aggregate$eligible, , drop = FALSE]
  if (nrow(eligible) < contract$calibration_architectures) {
    app_rnnc_stop("Too few architectures passed qualification.")
  }
  if (!"rnnc_paper_anchor" %in% eligible$configuration_id) {
    app_rnnc_stop("The V1 baseline failed architecture qualification.")
  }
  ids <- unique(c("rnnc_paper_anchor", eligible$configuration_id))[seq_len(
    contract$calibration_architectures)]
  architectures <- app_rnnc_v2_plan_from_ids(runtime_root, ids)
  settings <- app_rnnc_v2_calibration_settings()
  configurations <- do.call(rbind, lapply(seq_len(nrow(architectures)), function(index) {
    rows <- architectures[rep(index, nrow(settings)), , drop = FALSE]
    rows$configuration_id <- paste(rows$architecture_id, settings$setting_id, sep = "__")
    rows$bandwidth_multiplier <- settings$bandwidth_multiplier
    rows$prior_shape <- settings$prior_shape
    rows$prior_scale <- settings$prior_scale
    rows$description <- paste(rows$description, settings$description, sep = " | ")
    rows
  }))
  app_rnnc_freeze_plan(runtime_root, "calibration_registry", configurations)
  metadata <- readRDS(file.path(runtime_root, "runtime_metadata.rds"))
  sources <- unique(metadata$selector_source$source_id)[c(1L, 3L, 5L)]
  plan <- app_rnnc_v2_plan(configurations, sources, "calibration",
    contract$calibration_reservoir_members, contract$calibration_paths_per_member,
    contract$calibration_lambda_draws, contract$calibration_lambda_warmup, 202612231L)
  app_rnnc_freeze_plan(runtime_root, "calibration_plan", plan)
  app_rnnc_write_csv(data.frame(architecture_id = ids, selection_rank = seq_along(ids),
    stringsAsFactors = FALSE), file.path(runtime_root, "architecture_advancement.csv"))
  app_rnnc_v2_state(runtime_root, "CALIBRATION_READY",
    "Four architectures entered prespecified margin/prior calibration.")
  data.frame(status = "CALIBRATION_READY", workers = nrow(plan), stringsAsFactors = FALSE)
}

app_rnnc_v2_finalize_calibration <- function(runtime_root, control_root) {
  contract <- app_rnnc_v2_contract(control_root)
  scores <- app_rnnc_v2_collect(runtime_root, "calibration")
  aggregate <- app_rnnc_v2_aggregate(scores, contract$calibration_replicates)
  app_rnnc_write_csv(scores, file.path(runtime_root, "calibration_scores.csv"))
  app_rnnc_write_csv(aggregate, file.path(runtime_root, "calibration_aggregate.csv"))
  eligible <- aggregate[aggregate$eligible, , drop = FALSE]
  if (nrow(eligible) < contract$qualification_candidates) {
    app_rnnc_stop("Too few calibrated configurations passed hard gates.")
  }
  baseline <- "rnnc_paper_anchor__cal_01"
  if (!baseline %in% eligible$configuration_id) {
    app_rnnc_stop("The V1 default failed margin/prior calibration.")
  }
  best_per_architecture <- vapply(split(eligible, eligible$architecture_id), function(rows) {
    rows$configuration_id[which.min(rows$mean_dgp_integrated_acrps)]
  }, character(1L))
  forced <- unique(c(baseline, best_per_architecture))
  ids <- unique(c(forced, eligible$configuration_id))[seq_len(
    contract$qualification_candidates)]
  registry <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root,
    "calibration_registry"))
  configurations <- registry[match(ids, registry$configuration_id), , drop = FALSE]
  metadata <- readRDS(file.path(runtime_root, "runtime_metadata.rds"))
  plan <- app_rnnc_v2_plan(configurations, unique(metadata$selector_source$source_id),
    "qualification", contract$qualification_reservoir_members,
    contract$qualification_paths_per_member, contract$qualification_lambda_draws,
    contract$qualification_lambda_warmup, 202612331L)
  app_rnnc_freeze_plan(runtime_root, "qualification_plan", plan)
  app_rnnc_write_csv(data.frame(configuration_id = ids,
    forced_for_comparability = ids %in% forced, stringsAsFactors = FALSE),
    file.path(runtime_root, "calibration_advancement.csv"))
  app_rnnc_v2_state(runtime_root, "QUALIFICATION_READY",
    "Eight calibrated configurations entered five-replicate qualification.")
  data.frame(status = "QUALIFICATION_READY", workers = nrow(plan), stringsAsFactors = FALSE)
}

app_rnnc_v2_finalize_qualification <- function(runtime_root, control_root) {
  contract <- app_rnnc_v2_contract(control_root)
  scores <- app_rnnc_v2_collect(runtime_root, "qualification")
  aggregate <- app_rnnc_v2_aggregate(scores, 5L)
  app_rnnc_write_csv(scores, file.path(runtime_root, "qualification_scores.csv"))
  app_rnnc_write_csv(aggregate, file.path(runtime_root, "qualification_aggregate.csv"))
  eligible <- aggregate[aggregate$eligible, , drop = FALSE]
  baseline_id <- "rnnc_paper_anchor__cal_01"
  baseline <- eligible[eligible$configuration_id == baseline_id, , drop = FALSE]
  if (nrow(baseline) != 1L || !nrow(eligible)) app_rnnc_stop("Baseline qualification is missing.")
  best <- eligible[which.min(eligible$mean_dgp_integrated_acrps), , drop = FALSE]
  selected <- if (best$mean_dgp_integrated_acrps < baseline$mean_dgp_integrated_acrps) {
    best
  } else baseline
  selected_rows <- scores[scores$configuration_id == selected$configuration_id,
    c("source_id", "dgp_integrated_acrps")]
  baseline_rows <- scores[scores$configuration_id == baseline_id,
    c("source_id", "dgp_integrated_acrps")]
  matched <- merge(selected_rows, baseline_rows, by = "source_id",
    suffixes = c("_selected", "_baseline"))
  replicate_wins <- sum(matched$dgp_integrated_acrps_selected <
    matched$dgp_integrated_acrps_baseline)
  plan <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root, "qualification_plan"))
  controls <- unique(plan[plan$configuration_id == selected$configuration_id,
    setdiff(names(plan), c("worker_id", "stage", "source_id", "seed",
      "reservoir_members", "paths_per_member", "lambda_draws", "lambda_warmup")),
    drop = FALSE])
  freeze <- cbind(selected, controls[, setdiff(names(controls), c("configuration_id",
    "architecture_id")), drop = FALSE], baseline_configuration_id = baseline_id,
    baseline_mean_dgp_integrated_acrps = baseline$mean_dgp_integrated_acrps,
    mean_improvement = baseline$mean_dgp_integrated_acrps -
      selected$mean_dgp_integrated_acrps,
    matched_replicate_wins = replicate_wins,
    evidence_label = if (replicate_wins >= 3L) "replicate_supported" else "descriptive_mean_minimum",
    selection_uses_protected_rows = FALSE, protected_confirmation_required = TRUE,
    article_promotion_authorized = FALSE)
  app_rnnc_freeze_plan(runtime_root, "selection_freeze", freeze)
  output_files <- c("selection_freeze.csv", "selection_freeze_receipt.csv",
    "broad_aggregate.csv", "architecture_aggregate.csv", "calibration_aggregate.csv",
    "qualification_aggregate.csv", "selector_source_receipt.csv",
    "rnnc_external_source_receipt.csv", "frozen_contract_receipt.csv")
  manifest <- app_rnnc_artifact_manifest(runtime_root, output_files)
  app_rnnc_write_csv(manifest, file.path(runtime_root, "selection_manifest.csv"))
  app_rnnc_v2_state(runtime_root, "SELECTION_FROZEN_AWAITING_FRESH_PROTECTED_CONFIRMATION",
    paste("Selected", selected$configuration_id,
      "using only unprotected S1 evidence; fresh protected confirmation is required."))
  freeze
}

app_rnnc_v2_status <- function(runtime_root, control_root) {
  app_rnnc_v2_contract(control_root)
  stages <- c("broad", "architecture", "calibration", "qualification")
  rows <- lapply(stages, function(stage) {
    plan_path <- file.path(runtime_root, paste0(stage, "_plan.csv"))
    if (!file.exists(plan_path)) return(data.frame(stage = stage, expected = 0L,
      completed = 0L, failed = 0L, remaining = 0L))
    plan <- app_rnnc_read_csv(plan_path)
    directories <- file.path(runtime_root, paste0(stage, "_workers"),
      sprintf("worker_%05d", plan$worker_id))
    completed <- sum(file.exists(file.path(directories, "DONE")))
    failed <- sum(file.exists(file.path(directories, "FAILED")))
    data.frame(stage = stage, expected = nrow(plan), completed = completed,
      failed = failed, remaining = nrow(plan) - completed)
  })
  result <- do.call(rbind, rows)
  state_path <- file.path(runtime_root, "workflow_state.csv")
  result$workflow_status <- if (file.exists(state_path)) {
    app_rnnc_read_csv(state_path)$status[[1L]]
  } else "NOT_PREPARED"
  result$protected_rows_loaded <- 0L
  result$article_promotion_authorized <- FALSE
  result
}
