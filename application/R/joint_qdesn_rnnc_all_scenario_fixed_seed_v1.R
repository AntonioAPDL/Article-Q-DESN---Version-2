app_rnnc_all_contract_path <- function(control_root) file.path(control_root,
  "application/config/joint_qdesn_rnnc_all_scenario_fixed_seed_v1.csv")

app_rnnc_all_registry_path <- function(control_root) file.path(control_root,
  "application/config/joint_qdesn_rnnc_all_scenario_fixed_seed_v1_registry.csv")

app_rnnc_all_value <- function(table, name) {
  row <- table[table$name == name, , drop = FALSE]
  if (nrow(row) != 1L) app_rnnc_stop("RNNC all-scenario contract requires one '",
    name, "'.")
  as.character(row$value[[1L]])
}

app_rnnc_all_contract <- function(control_root) {
  path <- app_rnnc_all_contract_path(control_root)
  table <- app_rnnc_read_csv(path)
  if (!identical(names(table), c("section", "name", "value", "type", "description")) ||
      anyDuplicated(table$name)) app_rnnc_stop("RNNC all-scenario contract is malformed.")
  value <- function(name) app_rnnc_all_value(table, name)
  integer_names <- c("scenario_count", "selection_scenario_count", "context_rows",
    "selection_fit_rows", "selection_calibration_rows", "selection_origins",
    "final_fit_rows", "final_evaluation_rows", "final_origins", "forecast_horizon",
    "origin_stride", "primary_quantile_type", "sensitivity_quantile_type",
    "oracle_shards", "oracle_paths_per_shard", "oracle_seed_offset",
    "seed_replicates", "selector_seed_offset", "broad_candidates",
    "broad_reservoir_members", "broad_paths_per_member", "broad_lambda_draws",
    "broad_lambda_warmup", "architecture_advance", "architecture_reservoir_members",
    "architecture_paths_per_member", "architecture_lambda_draws",
    "architecture_lambda_warmup", "calibration_architectures",
    "calibration_settings", "calibration_reservoir_members",
    "calibration_paths_per_member", "calibration_lambda_draws",
    "calibration_lambda_warmup", "qualification_candidates",
    "qualification_reservoir_members", "qualification_paths_per_member",
    "qualification_lambda_draws", "qualification_lambda_warmup",
    "optional_expansion_candidates", "final_reservoir_members", "final_shards",
    "final_paths_per_member", "final_lambda_draws", "final_lambda_warmup",
    "posterior_draws", "uq_workers", "inner_paths_per_member",
    "maximum_physical_workers", "minimum_launch_workers",
    "preferred_launch_workers", "minimum_reserved_physical_cores")
  numeric_names <- c("oracle_split_tolerance", "oracle_analytic_tolerance",
    "fit_relative_margin", "fit_absolute_margin", "boundary_fraction_trigger",
    "minimum_data_free_gib", "minimum_available_memory_gib")
  logical_names <- c("pool_paths_before_quantiles",
    "test_rows_forbidden_until_selection_freeze", "automatic_article_promotion")
  out <- list(table = table, path = path)
  for (name in integer_names) out[[name]] <- as.integer(value(name))
  for (name in numeric_names) out[[name]] <- as.numeric(value(name))
  for (name in logical_names) out[[name]] <- app_rnnc_parse_bool(value(name), name)
  character_names <- setdiff(table$name, c(integer_names, numeric_names, logical_names,
    "quantile_grid", "trapezoidal_weights"))
  for (name in character_names) out[[name]] <- value(name)
  out$tau <- app_rnnc_parse_numbers(value("quantile_grid"), "quantile grid")
  out$weights <- app_rnnc_parse_numbers(value("trapezoidal_weights"), "score weights")
  valid <- identical(out$contract_version,
      "joint_qdesn_rnnc_all_scenario_fixed_seed_v1") &&
    out$scenario_count == 8L && out$selection_scenario_count == 7L &&
    out$seed_replicates == 1L && out$context_rows == 500L &&
    out$selection_fit_rows == 1000L && out$selection_calibration_rows == 300L &&
    out$selection_origins * out$forecast_horizon == out$selection_calibration_rows &&
    out$final_fit_rows == 1300L &&
    out$final_origins * out$forecast_horizon == out$final_evaluation_rows &&
    identical(out$tau, c(.05, .10, .25, .50, .75, .90, .95)) &&
    identical(out$weights, c(.025, .100, .200, .250, .200, .100, .025)) &&
    out$broad_candidates == 96L && out$architecture_advance == 12L &&
    out$calibration_architectures == 4L && out$calibration_settings == 12L &&
    out$qualification_candidates == 6L &&
    out$final_reservoir_members %% out$final_shards == 0L &&
    out$posterior_draws %% out$uq_workers == 0L &&
    out$test_rows_forbidden_until_selection_freeze &&
    !out$automatic_article_promotion
  if (!valid) app_rnnc_stop("RNNC all-scenario scientific invariants failed.")
  out
}

app_rnnc_all_registry <- function(control_root, enabled_only = FALSE) {
  table <- app_rnnc_read_csv(app_rnnc_all_registry_path(control_root))
  expected <- c("enabled", "scenario_id", "campaign_order", "status",
    "selector_seed_base", "article_seed", "canonical_reservoir_seed")
  if (!identical(names(table), expected) || nrow(table) != 8L ||
      anyDuplicated(table$scenario_id) || anyDuplicated(table$campaign_order)) {
    app_rnnc_stop("RNNC all-scenario registry is malformed.")
  }
  table$enabled <- vapply(table$enabled, app_rnnc_parse_bool, logical(1L),
    name = "enabled")
  for (name in c("campaign_order", "selector_seed_base", "article_seed",
                 "canonical_reservoir_seed")) table[[name]] <- as.integer(table[[name]])
  table <- table[order(table$campaign_order), , drop = FALSE]
  if (enabled_only) table <- table[table$enabled, , drop = FALSE]
  table
}

app_rnnc_all_scenario <- function(control_root, scenario_id) {
  row <- app_rnnc_all_registry(control_root)
  row <- row[row$scenario_id == scenario_id, , drop = FALSE]
  if (nrow(row) != 1L) app_rnnc_stop("Unknown RNNC mechanism: ", scenario_id)
  row
}

app_rnnc_all_verify_external_source <- function(module_root, control_root) {
  contract <- app_rnnc_all_contract(control_root)
  module_root <- normalizePath(module_root, mustWork = TRUE)
  observed_head <- app_rnnc_git_value(module_root, c("rev-parse", "HEAD"))
  observed_branch <- app_rnnc_git_value(module_root, c("branch", "--show-current"))
  tracked <- app_rnnc_git_value(module_root,
    c("status", "--porcelain", "--untracked-files=no"))
  if (observed_head != contract$rnnc_commit || observed_branch != contract$rnnc_branch ||
      nzchar(tracked)) app_rnnc_stop("Frozen RNNC source identity changed.")
  expected <- app_rnnc_read_csv(file.path(control_root, "application/config",
    "joint_qdesn_regime_rnnc_external_source_v1.csv"))
  paths <- file.path(module_root, expected$relative_path)
  observed <- vapply(paths, app_rnnc_sha256, character(1L))
  if (any(observed != tolower(expected$sha256))) {
    app_rnnc_stop("Frozen RNNC source hashes changed.")
  }
  data.frame(relative_path = expected$relative_path, sha256 = observed,
    stringsAsFactors = FALSE)
}

app_rnnc_all_load_external_source <- function(module_root, control_root) {
  app_rnnc_all_verify_external_source(module_root, control_root)
  target <- environment(app_rnnc_all_load_external_source)
  for (file in c("R/marginal.R", "R/copula.R", "R/copula_pipeline.R")) {
    sys.source(file.path(module_root, file), envir = target)
  }
  invisible(TRUE)
}

app_rnnc_all_halton <- app_rnnc_v2_halton

app_rnnc_all_projection_rows <- function(control_root, scenario_id) {
  path <- file.path(control_root, "application/config",
    "joint_qdesn_pure_recursive_historical_anchors_v1.csv")
  source <- app_rnnc_read_csv(path)
  source <- source[source$scenario_id == scenario_id, , drop = FALSE]
  if (nrow(source) != 1L) app_rnnc_stop("Missing scenario projection source.")
  widths <- suppressWarnings(as.integer(strsplit(source$n[[1L]], ";", fixed = TRUE)[[1L]]))
  if (!length(widths) || anyNA(widths)) widths <- 72L
  total <- max(16L, min(512L, sum(widths)))
  first <- max(16L, min(512L, widths[[1L]]))
  leak <- suppressWarnings(as.numeric(source$alpha[[1L]])); if (!is.finite(leak)) leak <- .7
  rho <- suppressWarnings(as.numeric(source$rho[[1L]])); if (!is.finite(rho)) rho <- .5
  connection <- suppressWarnings(as.numeric(source$pi_w[[1L]]))
  input_probability <- suppressWarnings(as.numeric(source$pi_in[[1L]]))
  input_scale <- suppressWarnings(as.numeric(source$input_scale[[1L]]))
  if (!is.finite(connection)) connection <- .1
  if (!is.finite(input_probability)) input_probability <- .2
  if (!is.finite(input_scale)) input_scale <- .1
  data.frame(
    candidate_id = sprintf("rnnc_mq_projection_%02d", 1:4),
    candidate_role = "scenario_mq_projection",
    n_units = c(total, min(512L, 2L * total), first, max(36L, total)),
    lags = c("1;2;3;4;5;6", "1;2;3;4;5;6;7;8;9;10;11;12",
      "1;2;3;6;12;24", "1;2;3;6;12;24;36;60"),
    leak = pmin(1, pmax(.02, c(leak, leak, .7 * leak + .15, .5 * leak + .25))),
    spectral_radius = pmin(1.1, pmax(.05, c(rho, min(1.1, 1.05 * rho),
      .75 * rho + .1, min(1.1, rho + .1)))),
    connection_probability = pmin(.5, pmax(.01,
      c(connection, connection, max(.03, connection / 2), min(.5, 2 * connection)))),
    input_probability = pmin(1, pmax(.02, c(input_probability, .5,
      input_probability, 1))),
    input_scale = pmin(1, pmax(.001, c(input_scale, input_scale,
      max(.001, input_scale / 3), min(1, 3 * input_scale)))),
    bias_scale = c(.03, .10, .01, .30), prior_shape = .5, prior_scale = 2.5,
    selection_eligible = TRUE,
    description = paste("Single-layer projection anchor from",
      source$source_candidate_id[[1L]]), stringsAsFactors = FALSE)
}

app_rnnc_all_architecture_grid <- function(control_root, scenario_id,
                                            optional = FALSE) {
  base_columns <- c("candidate_id", "candidate_role", "n_units", "lags", "leak",
    "spectral_radius", "connection_probability", "input_probability",
    "input_scale", "bias_scale", "prior_shape", "prior_scale",
    "selection_eligible", "description")
  if (isTRUE(optional)) {
    count <- app_rnnc_all_contract(control_root)$optional_expansion_candidates
    units <- c(240L, 320L, 512L)
    lag_sets <- c("1;2;3;6;12;24;36", "1;2;3;6;12;24;36;60",
      "1;2;3;6;12;24;36;60;90", paste(1:12, collapse = ";"))
    rows <- lapply(seq_len(count), function(index) {
      h <- vapply(c(2, 3, 5, 7, 11, 13, 17, 19), function(base) {
        app_rnnc_all_halton(index + 211L, base)
      }, numeric(1L))
      log_map <- function(lo, hi, p) exp(log(lo) + p * (log(hi) - log(lo)))
      data.frame(candidate_id = sprintf("rnnc_boundary_%02d", index),
        candidate_role = "optional_boundary_expansion",
        n_units = units[pmin(length(units), floor(h[[1L]] * length(units)) + 1L)],
        lags = lag_sets[pmin(length(lag_sets), floor(h[[2L]] * length(lag_sets)) + 1L)],
        leak = .70 + .30 * h[[3L]], spectral_radius = .85 + .25 * h[[4L]],
        connection_probability = log_map(.01, .20, h[[5L]]),
        input_probability = log_map(.02, 1, h[[6L]]),
        input_scale = log_map(.001, 1, h[[7L]]),
        bias_scale = log_map(.001, .5, h[[8L]]), prior_shape = .5,
        prior_scale = 2.5, selection_eligible = TRUE,
        description = "Predeclared high-capacity and long-memory boundary expansion.",
        stringsAsFactors = FALSE)
    })
    grid <- do.call(rbind, rows)
  } else {
    anchors <- app_rnnc_candidate_grid(control_root, "anchor")[, base_columns]
    expansion <- app_rnnc_candidate_grid(control_root, "expansion")[, base_columns]
    expansion$candidate_role <- "established_unrun_expansion"
    projections <- app_rnnc_all_projection_rows(control_root, scenario_id)
    units <- c(16L, 24L, 36L, 48L, 72L, 96L, 120L, 160L, 240L, 320L, 512L)
    lag_sets <- c("1", "1;2;3", "1;2;3;4;5;6",
      paste(1:12, collapse = ";"), "1;2;3;6;12", "1;2;3;6;12;24",
      "1;2;3;6;12;24;36", "1;2;3;6;12;24;36;60",
      "1;2;3;6;12;24;36;60;90")
    sf <- do.call(rbind, lapply(seq_len(76L), function(index) {
      h <- vapply(c(2, 3, 5, 7, 11, 13, 17, 19), function(base) {
        app_rnnc_all_halton(index + 37L, base)
      }, numeric(1L))
      log_map <- function(lo, hi, p) exp(log(lo) + p * (log(hi) - log(lo)))
      data.frame(candidate_id = sprintf("rnnc_spacefill_%02d", index),
        candidate_role = "deterministic_space_filling",
        n_units = units[pmin(length(units), floor(h[[1L]] * length(units)) + 1L)],
        lags = lag_sets[pmin(length(lag_sets), floor(h[[2L]] * length(lag_sets)) + 1L)],
        leak = .02 + .98 * h[[3L]], spectral_radius = .05 + 1.05 * h[[4L]],
        connection_probability = log_map(.01, .5, h[[5L]]),
        input_probability = log_map(.02, 1, h[[6L]]),
        input_scale = log_map(.001, 1, h[[7L]]),
        bias_scale = log_map(.001, .5, h[[8L]]), prior_shape = .5,
        prior_scale = 2.5, selection_eligible = TRUE,
        description = "Deterministic low-discrepancy RNNC architecture candidate.",
        stringsAsFactors = FALSE)
    }))
    grid <- rbind(anchors, expansion, projections, sf)
  }
  grid$architecture_id <- grid$candidate_id
  grid$configuration_id <- grid$candidate_id
  grid$bandwidth_multiplier <- 1
  grid$on_search_boundary <- grid$n_units %in% c(16L, 512L) |
    grid$leak <= .021 | grid$leak >= .999 | grid$spectral_radius <= .051 |
    grid$spectral_radius >= 1.099 | grid$connection_probability <= .011 |
    grid$connection_probability >= .499 | grid$input_scale <= .0011 |
    grid$input_scale >= .999
  grid <- grid[, c("configuration_id", "architecture_id", base_columns,
    "bandwidth_multiplier", "on_search_boundary")]
  expected <- if (optional) app_rnnc_all_contract(control_root)$optional_expansion_candidates else 96L
  signatures <- apply(grid[, c("n_units", "lags", "leak", "spectral_radius",
    "connection_probability", "input_probability", "input_scale", "bias_scale")],
    1L, paste, collapse = "|")
  if (nrow(grid) != expected || anyDuplicated(grid$configuration_id) ||
      anyDuplicated(signatures) || min(grid$n_units) < 16L || max(grid$n_units) > 512L ||
      any(grid$leak < .02 | grid$leak > 1) ||
      any(grid$spectral_radius < .05 | grid$spectral_radius > 1.1)) {
    app_rnnc_stop("RNNC all-scenario architecture grid is malformed.")
  }
  grid
}

app_rnnc_all_calibration_settings <- function() {
  data.frame(setting_id = sprintf("cal_%02d", 1:12),
    bandwidth_multiplier = c(1, .5, .75, 1.25, 1.5, 2, 1, 1, 1, 1, .75, 1.5),
    prior_shape = c(.5, .5, .5, .5, .5, .5, .3, .5, 1, 2, .3, 1),
    prior_scale = c(2.5, 2.5, 2.5, 2.5, 2.5, 2.5, .25, 25, 1, 10, 10, 25),
    description = c("native default", "half KDE bandwidth",
      "three-quarter KDE bandwidth", "five-quarter KDE bandwidth",
      "one-and-a-half KDE bandwidth", "double KDE bandwidth",
      "small-shape small-scale Weibull", "diffuse-scale default-shape Weibull",
      "unit exponential Weibull", "shape-two broad Weibull",
      "narrow KDE with heavy-tailed lambda prior",
      "wide KDE with broad exponential lambda prior"), stringsAsFactors = FALSE)
}

app_rnnc_all_plan <- function(configurations, stage, contract, master_seed,
                              members, paths, draws, warmup) {
  configurations <- configurations[order(configurations$configuration_id), , drop = FALSE]
  plan <- configurations
  plan$worker_id <- seq_len(nrow(plan))
  plan$stage <- stage
  plan$source_id <- "fixed_seed"
  plan$seed <- as.integer(master_seed)
  plan$reservoir_members <- as.integer(members)
  plan$paths_per_member <- as.integer(paths)
  plan$lambda_draws <- as.integer(draws)
  plan$lambda_warmup <- as.integer(warmup)
  plan[, c("worker_id", "stage", "source_id", "seed", "reservoir_members",
    "paths_per_member", "lambda_draws", "lambda_warmup", names(configurations))]
}

app_rnnc_all_state <- function(runtime_root, status, protected_rows_loaded = 0L,
                               note = "") {
  app_rnnc_write_csv(data.frame(
    recorded_at_utc = format(Sys.time(), tz = "UTC", usetz = TRUE),
    status = as.character(status),
    protected_rows_loaded = as.integer(protected_rows_loaded),
    article_promotion_authorized = FALSE,
    note = as.character(note), stringsAsFactors = FALSE),
    file.path(runtime_root, "workflow_state.csv"))
  invisible(status)
}

app_rnnc_all_make_oracle <- function(full_fixture, forecast_map, contract,
                                     seed_base, destination) {
  temporary <- tempfile("rnnc_oracle_shards_", tmpdir = dirname(destination))
  dir.create(temporary, recursive = TRUE)
  on.exit(unlink(temporary, recursive = TRUE, force = TRUE), add = TRUE)
  seeds <- as.integer(seed_base + seq_len(contract$oracle_shards) - 1L)
  shard_paths <- vapply(seq_along(seeds), function(index) {
    shard <- app_joint_recursive_dgp_shard(full_fixture, forecast_map,
      n_paths = contract$oracle_paths_per_shard, seed = seeds[[index]])
    path <- file.path(temporary, sprintf("shard_%02d.rds", index))
    saveRDS(shard, path, version = 3L, compress = "gzip")
    path
  }, character(1L))
  oracle <- app_joint_recursive_combine_oracle_shards(shard_paths, full_fixture,
    contract$tau, contract$weights,
    analytic_tolerance = contract$oracle_analytic_tolerance,
    split_half_tolerance = contract$oracle_split_tolerance)
  if (!identical(oracle$diagnostics$status[[1L]], "pass")) {
    app_rnnc_stop("RNNC DGP oracle failed its frozen stability gate.")
  }
  app_rnnc_save_rds(oracle, destination)
  data.frame(path = normalizePath(destination), sha256 = app_rnnc_sha256(destination),
    n_paths = oracle$n_paths, first_seed = min(seeds), last_seed = max(seeds),
    split_half_relative_difference = oracle$diagnostics$split_half_relative_difference,
    horizon1_relative_difference = oracle$diagnostics$horizon1_relative_difference,
    status = oracle$diagnostics$status, stringsAsFactors = FALSE)
}

app_rnnc_all_selection_sources <- function(control_root, scenario_id,
                                           runtime_root, contract) {
  scenario <- app_rnnc_all_scenario(control_root, scenario_id)
  base_contract <- app_joint_sw_read_contract()
  source_registry <- app_joint_sw_read_registry()
  source_row <- source_registry[source_registry$scenario_id == scenario_id, , drop = FALSE]
  if (nrow(source_row) != 1L ||
      source_row$selector_seed_base[[1L]] != scenario$selector_seed_base[[1L]] ||
      source_row$article_seed[[1L]] != scenario$article_seed[[1L]]) {
    app_rnnc_stop("RNNC scenario seeds differ from the stronger-window authority.")
  }
  derived <- app_joint_sw_derived_dgp_registry(base_contract, source_registry)
  row <- derived[derived$scenario_id == scenario_id, , drop = FALSE]
  if (nrow(row) != 1L) app_rnnc_stop("RNNC DGP row is missing.")
  master_seed <- as.integer(scenario$selector_seed_base[[1L]] +
    contract$selector_seed_offset)
  row$seed <- master_seed
  row$seed_role <- paste0("rnnc_fixed_seed_", scenario_id)
  full <- app_joint_qdesn_fixture_from_registry_row(row)
  full$registry_row <- row
  selector <- app_joint_aoa_selector_fixture(full, base_contract)
  if (length(selector$y) != contract$context_rows + contract$selection_fit_rows +
      contract$selection_calibration_rows || selector$protected_rows_persisted != 0L) {
    app_rnnc_stop("RNNC selector fixture violates its protected-data boundary.")
  }
  fixture_path <- file.path(runtime_root, "selection_fixture.rds")
  app_rnnc_save_rds(selector, fixture_path)
  forecast_map <- app_joint_aoa_forecast_map(selector, base_contract,
    seq_len(contract$selection_origins))
  oracle_path <- file.path(runtime_root, "selection_oracle.rds")
  oracle_receipt <- app_rnnc_all_make_oracle(full, forecast_map, contract,
    master_seed + contract$oracle_seed_offset, oracle_path)
  fixture_receipt <- data.frame(scenario_id = scenario_id,
    source_id = "fixed_seed", master_seed = master_seed,
    seed_role = row$seed_role[[1L]], path = normalizePath(fixture_path),
    size_bytes = file.info(fixture_path)$size,
    sha256 = app_rnnc_sha256(fixture_path), protected_rows_persisted = 0L,
    stringsAsFactors = FALSE)
  app_rnnc_write_csv(fixture_receipt,
    file.path(runtime_root, "selection_fixture_receipt.csv"))
  app_rnnc_write_csv(oracle_receipt,
    file.path(runtime_root, "selection_oracle_receipt.csv"))
  list(fixture = fixture_receipt, oracle = oracle_receipt,
    master_seed = master_seed)
}

app_rnnc_all_prepare <- function(control_root, module_root, runtime_root,
                                 scenario_id) {
  contract <- app_rnnc_all_contract(control_root)
  scenario <- app_rnnc_all_scenario(control_root, scenario_id)
  if (!isTRUE(scenario$enabled[[1L]]) || scenario_id == contract$completed_scenario) {
    app_rnnc_stop("Scenario is not authorized for new RNNC selection: ", scenario_id)
  }
  if (file.exists(runtime_root)) app_rnnc_stop("Runtime already exists: ", runtime_root)
  module_root <- normalizePath(module_root, mustWork = TRUE)
  external <- app_rnnc_all_verify_external_source(module_root, control_root)
  dir.create(runtime_root, recursive = TRUE, showWarnings = FALSE)
  sources <- app_rnnc_all_selection_sources(control_root, scenario_id,
    runtime_root, contract)
  broad <- app_rnnc_all_architecture_grid(control_root, scenario_id)
  optional <- app_rnnc_all_architecture_grid(control_root, scenario_id, optional = TRUE)
  app_rnnc_freeze_plan(runtime_root, "broad_registry", broad)
  app_rnnc_freeze_plan(runtime_root, "optional_registry", optional)
  plan <- app_rnnc_all_plan(broad, "broad", contract, sources$master_seed,
    contract$broad_reservoir_members, contract$broad_paths_per_member,
    contract$broad_lambda_draws, contract$broad_lambda_warmup)
  app_rnnc_freeze_plan(runtime_root, "broad_plan", plan)
  metadata <- list(control_root = normalizePath(control_root),
    module_root = module_root, runtime_root = normalizePath(runtime_root),
    scenario_id = scenario_id, master_seed = sources$master_seed,
    fixture_path = sources$fixture$path[[1L]], oracle_path = sources$oracle$path[[1L]],
    protected_source_recorded = FALSE, protected_rows_loaded = 0L,
    contract_sha256 = app_rnnc_sha256(contract$path),
    registry_sha256 = app_rnnc_sha256(app_rnnc_all_registry_path(control_root)))
  app_rnnc_save_rds(metadata, file.path(runtime_root, "runtime_metadata.rds"))
  app_rnnc_write_csv(external,
    file.path(runtime_root, "rnnc_external_source_receipt.csv"))
  frozen <- c(contract$path, app_rnnc_all_registry_path(control_root),
    file.path(control_root, "application/R/joint_qdesn_rnnc_all_scenario_fixed_seed_v1.R"),
    file.path(control_root, "application/scripts/run_joint_qdesn_rnnc_all_scenario_fixed_seed_v1.R"))
  app_rnnc_write_csv(data.frame(relative_path = sub(paste0("^", control_root, "/"),
    "", frozen), sha256 = vapply(frozen, app_rnnc_sha256, character(1L)),
    stringsAsFactors = FALSE), file.path(runtime_root, "frozen_contract_receipt.csv"))
  app_rnnc_all_state(runtime_root, "BROAD_READY", 0L,
    "One fixed selector seed is frozen; protected rows are unavailable to selection.")
  data.frame(scenario_id = scenario_id, stage = "broad", workers = nrow(plan),
    seed_replicates = 1L, master_seed = sources$master_seed,
    protected_rows_loaded = 0L, stringsAsFactors = FALSE)
}

app_rnnc_all_worker_directory <- function(runtime_root, stage, worker_id) {
  file.path(runtime_root, paste0(stage, "_workers"),
    sprintf("worker_%05d", as.integer(worker_id)))
}

app_rnnc_all_run_worker <- function(runtime_root, stage, worker_id, control_root) {
  if (!stage %in% c("broad", "expansion", "architecture", "calibration",
                    "qualification")) app_rnnc_stop("Invalid RNNC stage.")
  contract <- app_rnnc_all_contract(control_root)
  plan <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root, paste0(stage, "_plan")))
  row <- plan[plan$worker_id == as.integer(worker_id), , drop = FALSE]
  if (nrow(row) != 1L) app_rnnc_stop("Unknown RNNC worker.")
  directory <- app_rnnc_all_worker_directory(runtime_root, stage, worker_id)
  if (file.exists(file.path(directory, "DONE"))) {
    app_rnnc_verify_artifact_manifest(directory)
    return(invisible(app_rnnc_read_csv(file.path(directory, "score_summary.csv"))))
  }
  if (file.exists(directory)) app_rnnc_stop("Partial worker output exists: ", directory)
  metadata <- readRDS(file.path(runtime_root, "runtime_metadata.rds"))
  if (!identical(metadata$protected_rows_loaded, 0L) ||
      isTRUE(metadata$protected_source_recorded)) {
    app_rnnc_stop("Selection worker encountered protected-data metadata.")
  }
  app_rnnc_all_load_external_source(metadata$module_root, control_root)
  if (app_rnnc_sha256(metadata$fixture_path) !=
      app_rnnc_read_csv(file.path(runtime_root,
        "selection_fixture_receipt.csv"))$sha256[[1L]] ||
      app_rnnc_sha256(metadata$oracle_path) !=
      app_rnnc_read_csv(file.path(runtime_root,
        "selection_oracle_receipt.csv"))$sha256[[1L]]) {
    app_rnnc_stop("Selection fixture or oracle changed after freeze.")
  }
  fixture <- readRDS(metadata$fixture_path)
  oracle <- readRDS(metadata$oracle_path)
  total <- contract$context_rows + contract$selection_fit_rows +
    contract$selection_calibration_rows
  if (fixture$scenario_id != metadata$scenario_id || length(fixture$y) != total ||
      fixture$protected_rows_persisted != 0L ||
      nrow(oracle$true_q) != contract$selection_calibration_rows ||
      oracle$n_paths != contract$oracle_shards * contract$oracle_paths_per_shard) {
    app_rnnc_stop("RNNC selection source violates the frozen contract.")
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
  metadata_rows <- data.frame(action = names(actions),
    operator = ifelse(grepl("integrated", names(actions)), "posterior_integrated",
      "parameter_mean_plugin"),
    quantile_type = ifelse(grepl("type8", names(actions)), 8L, 1L),
    stringsAsFactors = FALSE)
  fit_primary <- app_rnnc_fit_metrics(fit_q1,
    fixture$true_q[fit_rows, , drop = FALSE])
  scores <- do.call(rbind, lapply(seq_along(actions), function(index) {
    cbind(metadata_rows[index, , drop = FALSE],
      app_rnnc_score_action(oracle, actions[[index]], contract))
  }))
  scores$worker_id <- as.integer(worker_id)
  scores$stage <- stage
  scores$configuration_id <- row$configuration_id
  scores$architecture_id <- row$architecture_id
  scores$source_id <- "fixed_seed"
  scores$master_seed <- metadata$master_seed
  scores$fit_mae <- fit_primary$fit_mae
  scores$fit_rmse <- fit_primary$fit_rmse
  scores$on_search_boundary <- as.logical(row$on_search_boundary)
  scores$protected_rows_loaded <- 0L
  scores$elapsed_seconds <- proc.time()[["elapsed"]] - started
  fit_metrics <- rbind(cbind(quantile_type = 1L, fit_primary),
    cbind(quantile_type = 8L, app_rnnc_fit_metrics(fit_q8,
      fixture$true_q[fit_rows, , drop = FALSE])))
  diagnostics <- do.call(rbind, lapply(seq_along(fits), function(member) {
    cbind(member = member, summarize_copula_chain(fits[[member]]$readout))
  }))
  temporary <- paste0(directory, ".tmp.", Sys.getpid())
  dir.create(temporary, recursive = TRUE)
  app_rnnc_write_csv(scores, file.path(temporary, "score_summary.csv"))
  app_rnnc_write_csv(fit_metrics, file.path(temporary, "fit_summary.csv"))
  app_rnnc_write_csv(diagnostics, file.path(temporary, "lambda_diagnostics.csv"))
  app_rnnc_save_rds(list(actions = actions, fit_type1 = fit_q1,
    fit_type8 = fit_q8, forecast_map = oracle$forecast_map,
    source_id = "fixed_seed", configuration_id = row$configuration_id,
    protected_rows_loaded = 0L), file.path(temporary, "quantile_actions.rds"))
  manifest <- app_rnnc_artifact_manifest(temporary, c("score_summary.csv",
    "fit_summary.csv", "lambda_diagnostics.csv", "quantile_actions.rds"))
  app_rnnc_write_csv(manifest, file.path(temporary, "artifact_manifest.csv"))
  file.create(file.path(temporary, "DONE"))
  if (!file.rename(temporary, directory)) app_rnnc_stop("Could not publish worker output.")
  invisible(scores)
}

app_rnnc_all_collect <- function(runtime_root, stage) {
  plan <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root, paste0(stage, "_plan")))
  rows <- lapply(plan$worker_id, function(worker_id) {
    directory <- app_rnnc_all_worker_directory(runtime_root, stage, worker_id)
    if (!file.exists(file.path(directory, "DONE"))) {
      app_rnnc_stop("Missing ", stage, " worker ", worker_id, ".")
    }
    app_rnnc_verify_artifact_manifest(directory)
    table <- app_rnnc_read_csv(file.path(directory, "score_summary.csv"))
    primary <- table$operator == "parameter_mean_plugin" & table$quantile_type == 1L
    if (sum(primary) != 1L || table$protected_rows_loaded[primary] != 0L) {
      app_rnnc_stop("RNNC primary selection action is malformed.")
    }
    table[primary, , drop = FALSE]
  })
  do.call(rbind, rows)
}

app_rnnc_all_aggregate <- function(scores, contract) {
  if (anyDuplicated(scores$configuration_id)) {
    app_rnnc_stop("Seed replication is forbidden in RNNC selection.")
  }
  out <- data.frame(configuration_id = scores$configuration_id,
    architecture_id = scores$architecture_id, seed_replicates = 1L,
    dgp_integrated_acrps = scores$dgp_integrated_acrps,
    realized_acrps = scores$realized_acrps,
    oracle_quantile_rmse = scores$oracle_quantile_rmse,
    fit_rmse = scores$fit_rmse,
    raw_crossing_pairs = scores$raw_crossing_pairs,
    elapsed_seconds = scores$elapsed_seconds,
    on_search_boundary = as.logical(scores$on_search_boundary),
    eligible = is.finite(scores$dgp_integrated_acrps) &
      is.finite(scores$realized_acrps) & is.finite(scores$oracle_quantile_rmse) &
      is.finite(scores$fit_rmse) & scores$raw_crossing_pairs == 0L,
    stringsAsFactors = FALSE)
  if (!any(out$eligible)) {
    app_rnnc_stop("No RNNC candidate passed the finite-score and coherence gates.")
  }
  best_fit <- min(out$fit_rmse[out$eligible], na.rm = TRUE)
  limit <- best_fit + max(contract$fit_absolute_margin,
    contract$fit_relative_margin * best_fit)
  out$fit_limit <- limit
  out$fit_capable <- out$eligible & out$fit_rmse <= limit
  out[order(!out$eligible, !out$fit_capable, out$dgp_integrated_acrps,
    out$fit_rmse, out$configuration_id), , drop = FALSE]
}

app_rnnc_all_registry_rows <- function(runtime_root, ids) {
  broad <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root, "broad_registry"))
  optional <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root, "optional_registry"))
  registry <- rbind(broad, optional)
  rows <- registry[match(ids, registry$configuration_id), , drop = FALSE]
  if (anyNA(rows$configuration_id)) app_rnnc_stop("Unknown RNNC architecture selection.")
  rows
}

app_rnnc_all_freeze_architecture_plan <- function(runtime_root, aggregate,
                                                  control_root, source_stage) {
  contract <- app_rnnc_all_contract(control_root)
  fit_capable <- aggregate[aggregate$fit_capable, , drop = FALSE]
  eligible <- aggregate[aggregate$eligible, , drop = FALSE]
  if (nrow(fit_capable) < 4L || nrow(eligible) < contract$architecture_advance) {
    app_rnnc_stop("Too few broad RNNC candidates passed the fit and numerical gates.")
  }
  baseline <- "rnnc_paper_anchor"
  leaders <- unique(c(baseline, fit_capable$configuration_id,
    eligible$configuration_id))[seq_len(8L)]
  all_registry <- rbind(
    app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root, "broad_registry")),
    app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root, "optional_registry")))
  diverse <- app_rnnc_v2_diverse_ids(all_registry, leaders, 4L)
  ids <- c(leaders, diverse)
  if (length(ids) != contract$architecture_advance || anyDuplicated(ids)) {
    app_rnnc_stop("RNNC architecture advancement is incomplete.")
  }
  configurations <- app_rnnc_all_registry_rows(runtime_root, ids)
  metadata <- readRDS(file.path(runtime_root, "runtime_metadata.rds"))
  plan <- app_rnnc_all_plan(configurations, "architecture", contract,
    metadata$master_seed, contract$architecture_reservoir_members,
    contract$architecture_paths_per_member, contract$architecture_lambda_draws,
    contract$architecture_lambda_warmup)
  app_rnnc_freeze_plan(runtime_root, "architecture_plan", plan)
  app_rnnc_write_csv(data.frame(configuration_id = ids,
    advancement_role = c(rep("score_or_reference", 8L), rep("diversity", 4L)),
    source_stage = source_stage, stringsAsFactors = FALSE),
    file.path(runtime_root, "broad_advancement.csv"))
  app_rnnc_all_state(runtime_root, "ARCHITECTURE_READY", 0L,
    "Twelve architectures advanced under the same frozen seed.")
  data.frame(status = "ARCHITECTURE_READY", workers = nrow(plan),
    seed_replicates = 1L, stringsAsFactors = FALSE)
}

app_rnnc_all_finalize_broad <- function(runtime_root, control_root) {
  contract <- app_rnnc_all_contract(control_root)
  scores <- app_rnnc_all_collect(runtime_root, "broad")
  aggregate <- app_rnnc_all_aggregate(scores, contract)
  app_rnnc_write_csv(scores, file.path(runtime_root, "broad_scores.csv"))
  app_rnnc_write_csv(aggregate, file.path(runtime_root, "broad_aggregate.csv"))
  top <- aggregate[aggregate$eligible, , drop = FALSE]
  top <- utils::head(top, 16L)
  boundary_fraction <- if (nrow(top)) mean(top$on_search_boundary) else 1
  trigger <- sum(aggregate$fit_capable) < contract$architecture_advance ||
    boundary_fraction >= contract$boundary_fraction_trigger
  audit <- data.frame(fit_capable = sum(aggregate$fit_capable),
    eligible = sum(aggregate$eligible), top_count = nrow(top),
    top_boundary_fraction = boundary_fraction,
    trigger_threshold = contract$boundary_fraction_trigger,
    optional_expansion_required = trigger, seed_replication_authorized = FALSE,
    stringsAsFactors = FALSE)
  app_rnnc_write_csv(audit, file.path(runtime_root, "broad_boundary_audit.csv"))
  if (trigger) {
    optional <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root,
      "optional_registry"))
    metadata <- readRDS(file.path(runtime_root, "runtime_metadata.rds"))
    plan <- app_rnnc_all_plan(optional, "expansion", contract,
      metadata$master_seed, contract$broad_reservoir_members,
      contract$broad_paths_per_member, contract$broad_lambda_draws,
      contract$broad_lambda_warmup)
    app_rnnc_freeze_plan(runtime_root, "expansion_plan", plan)
    app_rnnc_all_state(runtime_root, "EXPANSION_READY", 0L,
      "One predeclared parameter-space expansion opened; no seed replication.")
    return(data.frame(status = "EXPANSION_READY", workers = nrow(plan),
      seed_replicates = 1L, stringsAsFactors = FALSE))
  }
  app_rnnc_all_freeze_architecture_plan(runtime_root, aggregate, control_root,
    "broad")
}

app_rnnc_all_finalize_expansion <- function(runtime_root, control_root) {
  contract <- app_rnnc_all_contract(control_root)
  broad <- app_rnnc_all_collect(runtime_root, "broad")
  expansion <- app_rnnc_all_collect(runtime_root, "expansion")
  scores <- rbind(broad, expansion)
  aggregate <- app_rnnc_all_aggregate(scores, contract)
  app_rnnc_write_csv(expansion, file.path(runtime_root, "expansion_scores.csv"))
  app_rnnc_write_csv(aggregate,
    file.path(runtime_root, "broad_expansion_aggregate.csv"))
  app_rnnc_all_freeze_architecture_plan(runtime_root, aggregate, control_root,
    "broad_plus_optional_expansion")
}

app_rnnc_all_finalize_architecture <- function(runtime_root, control_root) {
  contract <- app_rnnc_all_contract(control_root)
  scores <- app_rnnc_all_collect(runtime_root, "architecture")
  aggregate <- app_rnnc_all_aggregate(scores, contract)
  app_rnnc_write_csv(scores, file.path(runtime_root, "architecture_scores.csv"))
  app_rnnc_write_csv(aggregate,
    file.path(runtime_root, "architecture_aggregate.csv"))
  fit_capable <- aggregate[aggregate$fit_capable, , drop = FALSE]
  if (nrow(fit_capable) < contract$calibration_architectures) {
    app_rnnc_stop("Too few refined architectures are fit-capable.")
  }
  ids <- fit_capable$configuration_id[seq_len(contract$calibration_architectures)]
  architectures <- app_rnnc_all_registry_rows(runtime_root, ids)
  settings <- app_rnnc_all_calibration_settings()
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
  plan <- app_rnnc_all_plan(configurations, "calibration", contract,
    metadata$master_seed, contract$calibration_reservoir_members,
    contract$calibration_paths_per_member, contract$calibration_lambda_draws,
    contract$calibration_lambda_warmup)
  app_rnnc_freeze_plan(runtime_root, "calibration_plan", plan)
  app_rnnc_write_csv(data.frame(architecture_id = ids,
    selection_rank = seq_along(ids), stringsAsFactors = FALSE),
    file.path(runtime_root, "architecture_advancement.csv"))
  app_rnnc_all_state(runtime_root, "CALIBRATION_READY", 0L,
    "Four fixed-seed architectures entered twelve-setting KDE/prior calibration.")
  data.frame(status = "CALIBRATION_READY", workers = nrow(plan),
    seed_replicates = 1L, stringsAsFactors = FALSE)
}

app_rnnc_all_finalize_calibration <- function(runtime_root, control_root) {
  contract <- app_rnnc_all_contract(control_root)
  scores <- app_rnnc_all_collect(runtime_root, "calibration")
  aggregate <- app_rnnc_all_aggregate(scores, contract)
  app_rnnc_write_csv(scores, file.path(runtime_root, "calibration_scores.csv"))
  app_rnnc_write_csv(aggregate,
    file.path(runtime_root, "calibration_aggregate.csv"))
  fit_capable <- aggregate[aggregate$fit_capable, , drop = FALSE]
  if (nrow(fit_capable) < 5L) app_rnnc_stop("Too few calibrated RNNC cells are fit-capable.")
  registry <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root,
    "calibration_registry"))
  selected_ids <- fit_capable$configuration_id[seq_len(5L)]
  configurations <- registry[match(selected_ids, registry$configuration_id), , drop = FALSE]
  broad <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root, "broad_registry"))
  baseline <- broad[broad$configuration_id == "rnnc_paper_anchor", , drop = FALSE]
  baseline$configuration_id <- "rnnc_paper_anchor__cal_01"
  baseline$bandwidth_multiplier <- 1
  baseline$prior_shape <- .5
  baseline$prior_scale <- 2.5
  if (!baseline$configuration_id %in% configurations$configuration_id) {
    configurations <- rbind(configurations, baseline)
  } else {
    replacement <- fit_capable$configuration_id[
      !fit_capable$configuration_id %in% configurations$configuration_id][1L]
    if (is.na(replacement)) app_rnnc_stop("Cannot complete RNNC qualification set.")
    configurations <- rbind(configurations,
      registry[registry$configuration_id == replacement, , drop = FALSE])
  }
  configurations <- configurations[seq_len(contract$qualification_candidates), , drop = FALSE]
  app_rnnc_freeze_plan(runtime_root, "qualification_registry", configurations)
  metadata <- readRDS(file.path(runtime_root, "runtime_metadata.rds"))
  plan <- app_rnnc_all_plan(configurations, "qualification", contract,
    metadata$master_seed, contract$qualification_reservoir_members,
    contract$qualification_paths_per_member, contract$qualification_lambda_draws,
    contract$qualification_lambda_warmup)
  app_rnnc_freeze_plan(runtime_root, "qualification_plan", plan)
  app_rnnc_write_csv(data.frame(configuration_id = configurations$configuration_id,
    qualification_role = ifelse(configurations$configuration_id ==
      "rnnc_paper_anchor__cal_01", "native_reference", "fit_capable_score_leader"),
    stringsAsFactors = FALSE), file.path(runtime_root,
      "calibration_advancement.csv"))
  app_rnnc_all_state(runtime_root, "QUALIFICATION_READY", 0L,
    "Six configurations entered one fixed-seed high-fidelity qualification.")
  data.frame(status = "QUALIFICATION_READY", workers = nrow(plan),
    seed_replicates = 1L, stringsAsFactors = FALSE)
}

app_rnnc_all_finalize_qualification <- function(runtime_root, control_root) {
  contract <- app_rnnc_all_contract(control_root)
  scores <- app_rnnc_all_collect(runtime_root, "qualification")
  aggregate <- app_rnnc_all_aggregate(scores, contract)
  app_rnnc_write_csv(scores, file.path(runtime_root, "qualification_scores.csv"))
  app_rnnc_write_csv(aggregate,
    file.path(runtime_root, "qualification_aggregate.csv"))
  fit_capable <- aggregate[aggregate$fit_capable, , drop = FALSE]
  if (!nrow(fit_capable)) app_rnnc_stop("No qualified RNNC configuration is fit-capable.")
  selected <- fit_capable[which.min(fit_capable$dgp_integrated_acrps), , drop = FALSE]
  registry <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root,
    "qualification_registry"))
  controls <- registry[registry$configuration_id == selected$configuration_id, , drop = FALSE]
  metadata <- readRDS(file.path(runtime_root, "runtime_metadata.rds"))
  freeze <- cbind(data.frame(scenario_id = metadata$scenario_id,
    candidate_id = selected$configuration_id,
    configuration_id = selected$configuration_id,
    architecture_id = selected$architecture_id,
    selection_score = selected$dgp_integrated_acrps,
    selection_fit_rmse = selected$fit_rmse,
    seed_replicates = 1L, master_seed = metadata$master_seed,
    selection_uses_protected_rows = FALSE,
    final_test_opened_during_selection = FALSE,
    protected_confirmation_required = TRUE,
    article_promotion_authorized = FALSE,
    evidence_label = "fixed_seed_conditional_selection",
    stringsAsFactors = FALSE), controls[, setdiff(names(controls),
      c("configuration_id", "architecture_id")), drop = FALSE])
  app_rnnc_freeze_plan(runtime_root, "selection_freeze", freeze)
  output_files <- c("selection_freeze.csv", "selection_freeze_receipt.csv",
    "broad_aggregate.csv", "architecture_aggregate.csv",
    "calibration_aggregate.csv", "qualification_aggregate.csv",
    "selection_fixture_receipt.csv", "selection_oracle_receipt.csv",
    "rnnc_external_source_receipt.csv", "frozen_contract_receipt.csv")
  output_files <- output_files[file.exists(file.path(runtime_root, output_files))]
  manifest <- app_rnnc_artifact_manifest(runtime_root, output_files)
  app_rnnc_write_csv(manifest, file.path(runtime_root, "selection_manifest.csv"))
  app_rnnc_all_state(runtime_root, "SELECTION_FROZEN", 0L,
    paste("Selected", selected$configuration_id,
      "conditionally on one frozen reservoir stream; protected evaluation may now open."))
  freeze
}

app_rnnc_all_verify_selection_freeze <- function(runtime_root) {
  freeze <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root, "selection_freeze"))
  if (nrow(freeze) != 1L || freeze$seed_replicates[[1L]] != 1L ||
      isTRUE(freeze$selection_uses_protected_rows[[1L]]) ||
      isTRUE(freeze$final_test_opened_during_selection[[1L]]) ||
      isTRUE(freeze$article_promotion_authorized[[1L]])) {
    app_rnnc_stop("RNNC selection freeze violates the fixed-seed protected contract.")
  }
  freeze
}

app_rnnc_all_prepare_final <- function(runtime_root, control_root) {
  contract <- app_rnnc_all_contract(control_root)
  freeze <- app_rnnc_all_verify_selection_freeze(runtime_root)
  state <- app_rnnc_read_csv(file.path(runtime_root, "workflow_state.csv"))
  if (state$status[[1L]] != "SELECTION_FROZEN" ||
      state$protected_rows_loaded[[1L]] != 0L) {
    app_rnnc_stop("Protected RNNC preparation requires a clean selection freeze.")
  }
  metadata <- readRDS(file.path(runtime_root, "runtime_metadata.rds"))
  scenario <- app_rnnc_all_scenario(control_root, metadata$scenario_id)
  base_contract <- app_joint_sw_read_contract()
  source_registry <- app_joint_sw_read_registry()
  derived <- app_joint_sw_derived_dgp_registry(base_contract, source_registry)
  row <- derived[derived$scenario_id == metadata$scenario_id, , drop = FALSE]
  if (nrow(row) != 1L || scenario$article_seed[[1L]] !=
      source_registry$article_seed[source_registry$scenario_id == metadata$scenario_id]) {
    app_rnnc_stop("Protected RNNC DGP identity differs from the MQ authority.")
  }
  row$seed <- scenario$article_seed[[1L]]
  row$seed_role <- paste0("rnnc_protected_article_seed_", metadata$scenario_id)
  full <- app_joint_qdesn_fixture_from_registry_row(row)
  full$registry_row <- row
  roles <- full$detailed_split$role
  retained <- which(roles %in% c("desn_washout", "fit", "validation"))
  retained_roles <- roles[retained]
  fit_local <- which(retained_roles == "fit")
  validation_local <- which(retained_roles == "validation")
  score_local <- utils::head(validation_local, contract$final_evaluation_rows)
  validation_full <- full$detailed_split$full_time_index[retained[score_local]]
  if (sum(retained_roles == "desn_washout") != contract$context_rows ||
      length(fit_local) != contract$final_fit_rows ||
      length(score_local) != contract$final_evaluation_rows) {
    app_rnnc_stop("Protected RNNC design has incompatible chronology.")
  }
  forecast_map <- data.frame(
    origin_index = rep(seq_len(contract$final_origins),
      each = contract$forecast_horizon),
    horizon = rep(seq_len(contract$forecast_horizon), contract$final_origins),
    full_time_index = validation_full, stringsAsFactors = FALSE)
  design <- list(scenario_id = metadata$scenario_id,
    y = full$y[retained], true_q = full$true_q[retained, , drop = FALSE],
    tau = contract$tau, fit_local = fit_local, score_local = score_local,
    retained_full_time_index = full$detailed_split$full_time_index[retained],
    forecast_map = forecast_map, dgp_seed = scenario$article_seed[[1L]],
    seed_role = row$seed_role[[1L]], selection_freeze_sha256 =
      app_rnnc_sha256(file.path(runtime_root, "selection_freeze.csv")))
  design_path <- file.path(runtime_root, "protected_design.rds")
  app_rnnc_save_rds(design, design_path)
  oracle_path <- file.path(runtime_root, "protected_oracle.rds")
  oracle_receipt <- app_rnnc_all_make_oracle(full, forecast_map, contract,
    scenario$article_seed[[1L]] + contract$oracle_seed_offset, oracle_path)
  source_receipt <- data.frame(source_id = c("final_design", "final_oracle"),
    path = c(normalizePath(design_path), normalizePath(oracle_path)),
    size_bytes = file.info(c(design_path, oracle_path))$size,
    sha256 = vapply(c(design_path, oracle_path), app_rnnc_sha256, character(1L)),
    protected_rows = c(contract$final_evaluation_rows,
      contract$final_evaluation_rows), stringsAsFactors = FALSE)
  app_rnnc_write_csv(source_receipt,
    file.path(runtime_root, "final_source_receipt.csv"))
  app_rnnc_write_csv(oracle_receipt,
    file.path(runtime_root, "protected_oracle_receipt.csv"))
  members_per_shard <- contract$final_reservoir_members %/% contract$final_shards
  plan <- data.frame(worker_id = seq_len(contract$final_shards),
    candidate_id = freeze$candidate_id[[1L]],
    first_member = seq.int(1L, contract$final_reservoir_members,
      by = members_per_shard), stringsAsFactors = FALSE)
  plan$last_member <- plan$first_member + members_per_shard - 1L
  plan$master_seed <- metadata$master_seed
  plan$innovation_seed <- as.integer(scenario$article_seed[[1L]] + 60000000L +
    plan$worker_id * 100003L)
  app_rnnc_freeze_plan(runtime_root, "final_plan", plan)
  metadata$final_source <- source_receipt
  metadata$protected_source_recorded <- TRUE
  metadata$protected_rows_loaded <- 0L
  app_rnnc_save_rds(metadata, file.path(runtime_root, "runtime_metadata.rds"))
  app_rnnc_all_state(runtime_root, "FINAL_READY", 0L,
    "Selection is immutable; protected source is recorded for one final refit.")
  data.frame(status = "FINAL_READY", scenario_id = metadata$scenario_id,
    selected_candidate = freeze$candidate_id[[1L]], workers = nrow(plan),
    reservoir_members = contract$final_reservoir_members,
    seed_replicates = 1L, stringsAsFactors = FALSE)
}

app_rnnc_all_final_worker_directory <- function(runtime_root, worker_id) {
  file.path(runtime_root, "final_workers",
    sprintf("worker_%05d", as.integer(worker_id)))
}

app_rnnc_all_run_final_worker <- function(runtime_root, worker_id, control_root) {
  contract <- app_rnnc_all_contract(control_root)
  freeze <- app_rnnc_all_verify_selection_freeze(runtime_root)
  plan <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root, "final_plan"))
  row <- plan[plan$worker_id == as.integer(worker_id), , drop = FALSE]
  if (nrow(row) != 1L || row$candidate_id != freeze$candidate_id[[1L]]) {
    app_rnnc_stop("Unknown or incompatible RNNC final worker.")
  }
  directory <- app_rnnc_all_final_worker_directory(runtime_root, worker_id)
  if (file.exists(file.path(directory, "DONE"))) {
    app_rnnc_verify_artifact_manifest(directory); return(invisible(TRUE))
  }
  if (file.exists(directory)) app_rnnc_stop("Partial final worker output exists.")
  metadata <- readRDS(file.path(runtime_root, "runtime_metadata.rds"))
  app_rnnc_all_load_external_source(metadata$module_root, control_root)
  for (index in seq_len(nrow(metadata$final_source))) {
    if (app_rnnc_sha256(metadata$final_source$path[[index]]) !=
        metadata$final_source$sha256[[index]]) {
      app_rnnc_stop("Protected RNNC source changed after freeze.")
    }
  }
  design <- readRDS(metadata$final_source$path[
    metadata$final_source$source_id == "final_design"])
  candidate <- freeze
  members <- seq.int(row$first_member, row$last_member)
  fits <- lapply(members, function(member) {
    app_rnnc_v2_fit_member(design$y[seq_len(contract$context_rows)],
      design$y[design$fit_local], candidate, contract$final_lambda_draws,
      contract$final_lambda_warmup, as.integer(row$master_seed) + member * 1009L)
  })
  fit_paths <- app_rnnc_ensemble_fit_paths(fits, contract$final_paths_per_member,
    as.integer(row$innovation_seed) + 30000000L)
  observed <- matrix(design$y[design$score_local],
    nrow = contract$final_origins, byrow = TRUE)
  recursive <- app_rnnc_ensemble_recursive(fits, observed,
    contract$forecast_horizon, contract$final_paths_per_member, contract$tau,
    as.integer(row$innovation_seed))
  payload <- list(worker_id = as.integer(worker_id),
    candidate_id = freeze$candidate_id[[1L]], member_ids = members,
    plugin_forecast_paths = do.call(cbind, recursive$plugin_paths),
    integrated_forecast_paths = do.call(cbind, recursive$integrated_paths),
    plugin_fit_paths = fit_paths, score_local = design$score_local,
    fit_local = design$fit_local,
    protected_rows_loaded = contract$final_evaluation_rows,
    parameter_scope = list(plugin = "posterior means fixed for whole path",
      integrated = "one paired beta-lambda draw fixed for whole path"))
  diagnostics <- do.call(rbind, lapply(seq_along(fits), function(index) {
    cbind(member_id = members[[index]],
      summarize_copula_chain(fits[[index]]$readout))
  }))
  temporary <- paste0(directory, ".tmp.", Sys.getpid())
  dir.create(temporary, recursive = TRUE)
  app_rnnc_save_rds(payload, file.path(temporary, "predictive_paths.rds"))
  app_rnnc_save_rds(list(member_ids = members, fits = fits),
    file.path(temporary, "posterior_fits.rds"))
  app_rnnc_write_csv(diagnostics, file.path(temporary, "lambda_diagnostics.csv"))
  app_rnnc_write_csv(data.frame(worker_id = as.integer(worker_id),
    candidate_id = freeze$candidate_id[[1L]], first_member = min(members),
    last_member = max(members), forecast_paths = nrow(payload$plugin_forecast_paths),
    forecast_rows = ncol(payload$plugin_forecast_paths),
    fit_rows = ncol(payload$plugin_fit_paths),
    protected_rows_loaded = contract$final_evaluation_rows,
    stringsAsFactors = FALSE), file.path(temporary, "summary.csv"))
  manifest <- app_rnnc_artifact_manifest(temporary, c("predictive_paths.rds",
    "posterior_fits.rds", "lambda_diagnostics.csv", "summary.csv"))
  app_rnnc_write_csv(manifest, file.path(temporary, "artifact_manifest.csv"))
  file.create(file.path(temporary, "DONE"))
  if (!file.rename(temporary, directory)) app_rnnc_stop("Could not publish final worker.")
  invisible(TRUE)
}

app_rnnc_all_collect_final <- function(runtime_root, contract) {
  plan <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root, "final_plan"))
  payloads <- lapply(plan$worker_id, function(worker_id) {
    directory <- app_rnnc_all_final_worker_directory(runtime_root, worker_id)
    if (!file.exists(file.path(directory, "DONE"))) {
      app_rnnc_stop("Missing RNNC final worker ", worker_id, ".")
    }
    app_rnnc_verify_artifact_manifest(directory)
    readRDS(file.path(directory, "predictive_paths.rds"))
  })
  ids <- unlist(lapply(payloads, `[[`, "member_ids"), use.names = FALSE)
  if (!identical(sort(ids), seq_len(contract$final_reservoir_members)) ||
      anyDuplicated(ids)) app_rnnc_stop("RNNC final member allocation is incomplete.")
  payloads
}

app_rnnc_all_finalize_final <- function(runtime_root, control_root) {
  contract <- app_rnnc_all_contract(control_root)
  freeze <- app_rnnc_all_verify_selection_freeze(runtime_root)
  payloads <- app_rnnc_all_collect_final(runtime_root, contract)
  metadata <- readRDS(file.path(runtime_root, "runtime_metadata.rds"))
  design <- readRDS(metadata$final_source$path[
    metadata$final_source$source_id == "final_design"])
  oracle <- readRDS(metadata$final_source$path[
    metadata$final_source$source_id == "final_oracle"])
  plugin <- do.call(rbind, lapply(payloads, `[[`, "plugin_forecast_paths"))
  integrated <- do.call(rbind, lapply(payloads, `[[`, "integrated_forecast_paths"))
  fit_paths <- do.call(rbind, lapply(payloads, `[[`, "plugin_fit_paths"))
  expected_paths <- contract$final_reservoir_members * contract$final_paths_per_member
  if (nrow(plugin) != expected_paths || nrow(integrated) != expected_paths ||
      ncol(plugin) != contract$final_evaluation_rows ||
      ncol(integrated) != contract$final_evaluation_rows ||
      oracle$n_paths != contract$oracle_shards * contract$oracle_paths_per_shard) {
    app_rnnc_stop("RNNC final pooled paths or oracle have incompatible dimensions.")
  }
  result <- app_rnnc_final_score_rows(plugin, integrated, oracle, contract)
  result$scores$candidate_id <- freeze$candidate_id[[1L]]
  result$scores$scenario_id <- metadata$scenario_id
  result$scores$reservoir_members <- contract$final_reservoir_members
  result$scores$paths_per_origin <- expected_paths
  result$scores$seed_replicates <- 1L
  result$scores$article_promotion_authorized <- FALSE
  fit_type1 <- app_rnnc_quantiles(fit_paths, contract$tau, 1L)
  fit_type8 <- app_rnnc_quantiles(fit_paths, contract$tau, 8L)
  fit_summary <- rbind(cbind(action = "plugin_type1", quantile_type = 1L,
    app_rnnc_fit_metrics(fit_type1, design$true_q[design$fit_local, , drop = FALSE])),
    cbind(action = "plugin_type8", quantile_type = 8L,
      app_rnnc_fit_metrics(fit_type8,
        design$true_q[design$fit_local, , drop = FALSE])))
  app_rnnc_write_csv(result$scores,
    file.path(runtime_root, "final_score_summary.csv"))
  app_rnnc_write_csv(fit_summary,
    file.path(runtime_root, "final_fit_summary.csv"))
  app_rnnc_save_rds(list(forecast_actions = result$actions,
    fit_actions = list(plugin_type1 = fit_type1, plugin_type8 = fit_type8),
    forecast_map = oracle$forecast_map, tau = contract$tau,
    selected_candidate = freeze$candidate_id[[1L]],
    interpretation = paste("RNNC is conditional on one frozen reservoir stream and",
      "is an independent reconstruction, not a verified MATLAB port.")),
    file.path(runtime_root, "final_quantile_actions.rds"))
  metadata$protected_rows_loaded <- contract$final_evaluation_rows
  app_rnnc_save_rds(metadata, file.path(runtime_root, "runtime_metadata.rds"))
  app_rnnc_all_state(runtime_root, "FINAL_COMPLETE_UQ_READY",
    contract$final_evaluation_rows,
    "One protected final fit is complete; posterior-action UQ may reuse it without refitting.")
  result$scores
}

app_rnnc_all_collect_fits <- function(runtime_root, contract) {
  plan <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root, "final_plan"))
  payloads <- lapply(plan$worker_id, function(worker_id) {
    directory <- app_rnnc_all_final_worker_directory(runtime_root, worker_id)
    app_rnnc_verify_artifact_manifest(directory)
    readRDS(file.path(directory, "posterior_fits.rds"))
  })
  ids <- unlist(lapply(payloads, `[[`, "member_ids"), use.names = FALSE)
  fits <- unlist(lapply(payloads, `[[`, "fits"), recursive = FALSE)
  order <- order(ids)
  if (!identical(ids[order], seq_len(contract$final_reservoir_members))) {
    app_rnnc_stop("RNNC posterior-fit ensemble is incomplete.")
  }
  fits[order]
}

app_rnnc_all_uq_contract <- function(contract, metadata) {
  list(fit_rows = contract$final_fit_rows,
    members = contract$final_reservoir_members,
    inner_paths_per_member = contract$inner_paths_per_member,
    tau = contract$tau, weights = contract$weights,
    action_quantile_type = contract$primary_quantile_type,
    innovation_seed = as.integer(metadata$master_seed + 88000000L),
    evaluation_rows = contract$final_evaluation_rows,
    origins = contract$final_origins, horizon = contract$forecast_horizon,
    posterior_draws = contract$posterior_draws)
}

app_rnnc_all_prepare_uq <- function(runtime_root, control_root) {
  contract <- app_rnnc_all_contract(control_root)
  state <- app_rnnc_read_csv(file.path(runtime_root, "workflow_state.csv"))
  if (state$status[[1L]] != "FINAL_COMPLETE_UQ_READY" ||
      state$protected_rows_loaded[[1L]] != contract$final_evaluation_rows) {
    app_rnnc_stop("RNNC UQ requires a complete single protected fit.")
  }
  metadata <- readRDS(file.path(runtime_root, "runtime_metadata.rds"))
  fits <- app_rnnc_all_collect_fits(runtime_root, contract)
  available <- vapply(fits, function(fit) nrow(fit$readout$beta_draws), integer(1L))
  if (any(available < contract$posterior_draws)) {
    app_rnnc_stop("Final RNNC fit retained too few posterior draws.")
  }
  old_seed <- if (exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)) {
    get(".Random.seed", envir = .GlobalEnv)
  } else NULL
  on.exit({
    if (is.null(old_seed)) {
      if (exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)) {
        rm(".Random.seed", envir = .GlobalEnv)
      }
    } else assign(".Random.seed", old_seed, envir = .GlobalEnv)
  }, add = TRUE)
  set.seed(as.integer(metadata$master_seed + 77000000L))
  draw_index <- do.call(rbind, lapply(seq_len(contract$final_reservoir_members),
    function(member) data.frame(posterior_draw = seq_len(contract$posterior_draws),
      member_id = member,
      draw_index = sample.int(available[[member]], contract$posterior_draws,
        replace = TRUE), stringsAsFactors = FALSE)))
  draw_index <- draw_index[order(draw_index$posterior_draw, draw_index$member_id), ]
  app_rnnc_freeze_plan(runtime_root, "posterior_draw_index", draw_index)
  draws_per_worker <- contract$posterior_draws %/% contract$uq_workers
  plan <- data.frame(worker_id = seq_len(contract$uq_workers),
    first_draw = seq.int(1L, contract$posterior_draws, by = draws_per_worker),
    stringsAsFactors = FALSE)
  plan$last_draw <- plan$first_draw + draws_per_worker - 1L
  app_rnnc_freeze_plan(runtime_root, "uq_plan", plan)
  app_rnnc_all_state(runtime_root, "UQ_READY", contract$final_evaluation_rows,
    "Posterior-action UQ will reuse the single frozen final fit; no refit is authorized.")
  data.frame(status = "UQ_READY", workers = nrow(plan),
    posterior_draws = contract$posterior_draws, posterior_refits = 0L,
    stringsAsFactors = FALSE)
}

app_rnnc_all_uq_worker_directory <- function(runtime_root, worker_id) {
  file.path(runtime_root, "uq_workers",
    sprintf("worker_%05d", as.integer(worker_id)))
}

app_rnnc_all_run_uq_worker <- function(runtime_root, worker_id, control_root) {
  contract <- app_rnnc_all_contract(control_root)
  metadata <- readRDS(file.path(runtime_root, "runtime_metadata.rds"))
  plan <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root, "uq_plan"))
  row <- plan[plan$worker_id == as.integer(worker_id), , drop = FALSE]
  if (nrow(row) != 1L) app_rnnc_stop("Unknown RNNC UQ worker.")
  directory <- app_rnnc_all_uq_worker_directory(runtime_root, worker_id)
  if (file.exists(file.path(directory, "DONE"))) {
    app_rnnc_verify_artifact_manifest(directory); return(invisible(TRUE))
  }
  if (file.exists(directory)) app_rnnc_stop("Partial RNNC UQ worker output exists.")
  app_rnnc_all_load_external_source(metadata$module_root, control_root)
  fits <- app_rnnc_all_collect_fits(runtime_root, contract)
  design <- readRDS(metadata$final_source$path[
    metadata$final_source$source_id == "final_design"])
  observed <- matrix(design$y[design$score_local],
    nrow = contract$final_origins, byrow = TRUE)
  indices <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root,
    "posterior_draw_index"))
  draws <- seq.int(row$first_draw, row$last_draw)
  uq_contract <- app_rnnc_all_uq_contract(contract, metadata)
  fit_q <- array(NA_real_, c(contract$final_fit_rows, length(contract$tau),
    length(draws)))
  forecast_q <- array(NA_real_, c(contract$final_evaluation_rows,
    length(contract$tau), length(draws)))
  elapsed <- numeric(length(draws))
  for (at in seq_along(draws)) {
    started <- proc.time()[["elapsed"]]
    selected <- indices[indices$posterior_draw == draws[[at]], , drop = FALSE]
    selected <- selected[order(selected$member_id), , drop = FALSE]
    if (!identical(selected$member_id, seq_len(contract$final_reservoir_members))) {
      app_rnnc_stop("RNNC product-posterior draw is incomplete.")
    }
    fit_q[, , at] <- app_rnnc_uq_fit_action(fits, selected$draw_index,
      uq_contract)
    forecast_q[, , at] <- app_rnnc_uq_forecast_action(fits,
      selected$draw_index, observed, uq_contract)
    elapsed[[at]] <- proc.time()[["elapsed"]] - started
  }
  temporary <- paste0(directory, ".tmp.", Sys.getpid())
  dir.create(temporary, recursive = TRUE)
  app_rnnc_save_rds(list(posterior_draws = draws, fit_q = fit_q,
    forecast_q = forecast_q), file.path(temporary, "posterior_actions.rds"))
  app_rnnc_write_csv(data.frame(posterior_draw = draws,
    elapsed_seconds = elapsed,
    fit_crossing_pairs = vapply(seq_along(draws), function(at) {
      app_rnnc_crossings(fit_q[, , at])
    }, integer(1L)),
    forecast_crossing_pairs = vapply(seq_along(draws), function(at) {
      app_rnnc_crossings(forecast_q[, , at])
    }, integer(1L)), stringsAsFactors = FALSE),
    file.path(temporary, "worker_diagnostics.csv"))
  manifest <- app_rnnc_artifact_manifest(temporary,
    c("posterior_actions.rds", "worker_diagnostics.csv"))
  app_rnnc_write_csv(manifest, file.path(temporary, "artifact_manifest.csv"))
  file.create(file.path(temporary, "DONE"))
  if (!file.rename(temporary, directory)) app_rnnc_stop("Could not publish UQ worker.")
  invisible(TRUE)
}

app_rnnc_all_collect_uq <- function(runtime_root, contract) {
  plan <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root, "uq_plan"))
  payloads <- lapply(plan$worker_id, function(worker_id) {
    directory <- app_rnnc_all_uq_worker_directory(runtime_root, worker_id)
    if (!file.exists(file.path(directory, "DONE"))) {
      app_rnnc_stop("Missing RNNC UQ worker ", worker_id, ".")
    }
    app_rnnc_verify_artifact_manifest(directory)
    readRDS(file.path(directory, "posterior_actions.rds"))
  })
  draws <- unlist(lapply(payloads, `[[`, "posterior_draws"), use.names = FALSE)
  fit <- array(NA_real_, c(contract$final_fit_rows, length(contract$tau),
    contract$posterior_draws))
  forecast <- array(NA_real_, c(contract$final_evaluation_rows,
    length(contract$tau), contract$posterior_draws))
  at <- 0L
  for (payload in payloads) {
    count <- length(payload$posterior_draws)
    target <- seq.int(at + 1L, at + count)
    fit[, , target] <- payload$fit_q
    forecast[, , target] <- payload$forecast_q
    at <- at + count
  }
  order <- order(draws)
  if (!identical(draws[order], seq_len(contract$posterior_draws))) {
    app_rnnc_stop("RNNC posterior-action draws are incomplete.")
  }
  list(fit = fit[, , order, drop = FALSE],
    forecast = forecast[, , order, drop = FALSE])
}

app_rnnc_all_finalize_uq <- function(runtime_root, control_root) {
  contract <- app_rnnc_all_contract(control_root)
  metadata <- readRDS(file.path(runtime_root, "runtime_metadata.rds"))
  actions <- app_rnnc_all_collect_uq(runtime_root, contract)
  design <- readRDS(metadata$final_source$path[
    metadata$final_source$source_id == "final_design"])
  oracle <- readRDS(metadata$final_source$path[
    metadata$final_source$source_id == "final_oracle"])
  canonical <- readRDS(file.path(runtime_root, "final_quantile_actions.rds"))
  forecast_draws <- app_rnnc_uq_score_draws(actions$forecast, oracle,
    contract$tau, contract$weights)
  fit_truth <- design$true_q[design$fit_local, , drop = FALSE]
  fit_y <- design$y[design$fit_local]
  fit_draws <- app_rnnc_uq_fit_score_draws(actions$fit, fit_y, fit_truth,
    contract$tau, contract$weights)
  canonical_forecast <- canonical$forecast_actions$plugin_type1
  canonical_fit <- canonical$fit_actions$plugin_type1
  canonical_forecast_score <- app_joint_recursive_oracle_point_score(oracle,
    canonical_forecast, contract$tau, contract$weights)
  canonical_fit_check <- vapply(seq_along(contract$tau), function(k) {
    mean(app_joint_qdesn_postscore_check_loss(fit_y, canonical_fit[, k],
      contract$tau[[k]]))
  }, numeric(1L))
  score_summary <- do.call(rbind, list(
    cbind(scope = "forecast", metric = "dgp_integrated_acrps",
      canonical_action = canonical_forecast_score$origin_marginal_dgp_integrated_acrps,
      app_rnnc_uq_summary(forecast_draws$dgp_integrated_acrps)),
    cbind(scope = "forecast", metric = "realized_acrps",
      canonical_action = canonical_forecast_score$realized_acrps,
      app_rnnc_uq_summary(forecast_draws$realized_acrps)),
    cbind(scope = "forecast", metric = "oracle_quantile_rmse",
      canonical_action = sqrt(mean((canonical_forecast - oracle$true_q)^2)),
      app_rnnc_uq_summary(forecast_draws$oracle_quantile_rmse)),
    cbind(scope = "fit", metric = "realized_acrps",
      canonical_action = sum(2 * contract$weights * canonical_fit_check),
      app_rnnc_uq_summary(fit_draws$realized_acrps)),
    cbind(scope = "fit", metric = "oracle_quantile_rmse",
      canonical_action = sqrt(mean((canonical_fit - fit_truth)^2)),
      app_rnnc_uq_summary(fit_draws$oracle_quantile_rmse))))
  expected_check <- attr(forecast_draws, "expected_check")
  forecast_realized <- attr(forecast_draws, "realized_check")
  fit_realized <- attr(fit_draws, "realized_check")
  check_summary <- do.call(rbind, lapply(seq_along(contract$tau), function(k) {
    rbind(
      cbind(scope = "forecast", basis = "dgp_expected", tau = contract$tau[[k]],
        app_rnnc_uq_summary(expected_check[, k])),
      cbind(scope = "forecast", basis = "realized", tau = contract$tau[[k]],
        app_rnnc_uq_summary(forecast_realized[, k])),
      cbind(scope = "fit", basis = "realized", tau = contract$tau[[k]],
        app_rnnc_uq_summary(fit_realized[, k])))
  }))
  path_summary <- rbind(
    app_rnnc_uq_path_summary(actions$fit, contract$tau, "fit"),
    app_rnnc_uq_path_summary(actions$forecast, contract$tau, "forecast"))
  app_rnnc_write_csv(forecast_draws,
    file.path(runtime_root, "posterior_forecast_score_draws.csv"))
  app_rnnc_write_csv(fit_draws,
    file.path(runtime_root, "posterior_fit_score_draws.csv"))
  app_rnnc_write_csv(score_summary,
    file.path(runtime_root, "posterior_score_summary.csv"))
  app_rnnc_write_csv(check_summary,
    file.path(runtime_root, "posterior_check_loss_summary.csv"))
  app_rnnc_write_csv(path_summary,
    file.path(runtime_root, "posterior_quantile_path_summary.csv"))
  app_rnnc_save_rds(list(fit_q = actions$fit, forecast_q = actions$forecast,
    path_summary = path_summary, canonical_fit = canonical_fit,
    canonical_forecast = canonical_forecast, tau = contract$tau,
    interpretation = paste("Posterior UQ is conditional on one frozen reservoir",
      "ensemble and one final fit; reservoir-seed sensitivity is excluded.")),
    file.path(runtime_root, "posterior_quantile_actions.rds"))
  files <- c("selection_freeze.csv", "final_score_summary.csv",
    "final_fit_summary.csv", "final_quantile_actions.rds",
    "posterior_draw_index.csv", "posterior_draw_index_receipt.csv",
    "uq_plan.csv", "uq_plan_receipt.csv", "posterior_forecast_score_draws.csv",
    "posterior_fit_score_draws.csv", "posterior_score_summary.csv",
    "posterior_check_loss_summary.csv", "posterior_quantile_path_summary.csv",
    "posterior_quantile_actions.rds", "final_source_receipt.csv")
  app_rnnc_write_csv(app_rnnc_artifact_manifest(runtime_root, files),
    file.path(runtime_root, "final_manifest.csv"))
  app_rnnc_all_state(runtime_root, "COMPLETE_REVIEW_ONLY",
    contract$final_evaluation_rows,
    "RNNC comparison complete under one frozen seed; no automatic promotion authorized.")
  score_summary
}

app_rnnc_all_status <- function(runtime_root, control_root) {
  app_rnnc_all_contract(control_root)
  stages <- c("broad", "expansion", "architecture", "calibration",
    "qualification", "final", "uq")
  rows <- lapply(stages, function(stage) {
    plan_name <- paste0(stage, "_plan.csv")
    path <- file.path(runtime_root, plan_name)
    if (!file.exists(path)) return(data.frame(stage = stage, expected = 0L,
      completed = 0L, failed = 0L, remaining = 0L))
    plan <- app_rnnc_read_csv(path)
    directories <- if (stage == "final") {
      file.path(runtime_root, "final_workers", sprintf("worker_%05d", plan$worker_id))
    } else if (stage == "uq") {
      file.path(runtime_root, "uq_workers", sprintf("worker_%05d", plan$worker_id))
    } else file.path(runtime_root, paste0(stage, "_workers"),
      sprintf("worker_%05d", plan$worker_id))
    completed <- sum(file.exists(file.path(directories, "DONE")))
    failed <- sum(file.exists(file.path(directories, "FAILED")))
    data.frame(stage = stage, expected = nrow(plan), completed = completed,
      failed = failed, remaining = nrow(plan) - completed)
  })
  out <- do.call(rbind, rows)
  state <- file.path(runtime_root, "workflow_state.csv")
  out$workflow_status <- if (file.exists(state)) {
    app_rnnc_read_csv(state)$status[[1L]]
  } else "NOT_PREPARED"
  out$seed_replicates <- 1L
  out$article_promotion_authorized <- FALSE
  out
}

app_rnnc_all_finalize_campaign <- function(campaign_root, control_root) {
  registry <- app_rnnc_all_registry(control_root, enabled_only = TRUE)
  rows <- lapply(registry$scenario_id, function(scenario_id) {
    runtime <- file.path(campaign_root, scenario_id)
    state <- app_rnnc_read_csv(file.path(runtime, "workflow_state.csv"))
    if (state$status[[1L]] != "COMPLETE_REVIEW_ONLY") {
      app_rnnc_stop("RNNC scenario is not complete: ", scenario_id)
    }
    summary <- app_rnnc_read_csv(file.path(runtime, "posterior_score_summary.csv"))
    target <- summary$scope == "forecast" & summary$metric == "dgp_integrated_acrps"
    score <- app_rnnc_read_csv(file.path(runtime, "final_score_summary.csv"))
    primary <- score$operator == "parameter_mean_plugin" & score$quantile_type == 1L
    data.frame(scenario_id = scenario_id, model_id = "rnnc",
      canonical_dgp_integrated_acrps = score$dgp_integrated_acrps[primary],
      posterior_mean = summary$mean[target], posterior_median = summary$median[target],
      lower_95 = summary$lower_95[target], upper_95 = summary$upper_95[target],
      seed_replicates = 1L,
      rnnc_status = "independent_reconstruction_not_verified_matlab_port",
      article_promotion_authorized = FALSE, stringsAsFactors = FALSE)
  })
  combined <- do.call(rbind, rows)
  app_rnnc_write_csv(combined,
    file.path(campaign_root, "remaining_scenario_rnnc_score_packet.csv"))
  app_rnnc_write_csv(data.frame(
    status = "SEVEN_REMAINING_RNNC_SCENARIOS_COMPLETE_REVIEW_ONLY",
    completed_scenarios = nrow(combined), expected_scenarios = 7L,
    regime_reference_requires_combined_projection = TRUE,
    article_promotion_authorized = FALSE, stringsAsFactors = FALSE),
    file.path(campaign_root, "campaign_state.csv"))
  combined
}
