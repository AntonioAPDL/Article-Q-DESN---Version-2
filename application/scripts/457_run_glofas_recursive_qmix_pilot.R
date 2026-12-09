#!/usr/bin/env Rscript

script_arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)
script_path <- if (length(script_arg)) sub("^--file=", "", script_arg[[1L]]) else ""
repo_root <- if (nzchar(script_path)) {
  normalizePath(file.path(dirname(normalizePath(script_path, mustWork = TRUE)), "..", ".."), mustWork = TRUE)
} else normalizePath(getwd(), mustWork = TRUE)

source(file.path(repo_root, "application/R/00_packages.R"))
app_set_repo_root(repo_root)
source(app_path("application/R/input_contract.R"))
source(app_path("application/R/model_contract.R"))
source(app_path("application/R/feature_contract.R"))
source(app_path("application/R/covariate_design.R"))
source(app_path("application/R/build_application_panel.R"))
source(app_path("application/R/latent_path_design.R"))
source(app_path("application/R/discrepancy_design.R"))
source(app_path("application/R/latent_path_vb_al.R"))
source(app_path("application/R/joint_qvp_qdesn.R"))
source(app_path("application/R/glofas_normal_desn_part1_screening.R"))
source(app_path("application/R/glofas_normal_oracle_forecast.R"))
source(app_path("application/R/glofas_part1_quantile_oracle_forecast.R"))
source(app_path("application/R/glofas_external_driver_forecast.R"))
source(app_path("application/R/glofas_recursive_quantile_mixture.R"))

args <- app_parse_args(list(
  source_root = "",
  runtime_root = "local_trackers/runtime_configs/glofas_recursive_qmix_pilot_20261208",
  job_id = "",
  part = "1",
  model_family = "joint_al",
  posterior_draws = "126",
  inner_paths = "4",
  report_uniforms = "32",
  tail_rule = "exponential_tail",
  tail_cap_multiplier = "10",
  seed = "20261208",
  backend = "cpp"
))

source_root <- normalizePath(as.character(args$source_root), mustWork = TRUE)
runtime_root <- app_resolve_path(args$runtime_root, must_work = FALSE)
part <- as.integer(args$part)
model_family <- match.arg(
  as.character(args$model_family),
  c("independent_al", "independent_exal", "joint_al", "joint_exal")
)
if (!part %in% c(1L, 2L)) stop("qmix pilot currently supports Part 1 and Part 2.", call. = FALSE)
posterior_draws <- as.integer(args$posterior_draws)
inner_paths <- as.integer(args$inner_paths)
report_count <- as.integer(args$report_uniforms)
if (posterior_draws < 2L || inner_paths < 2L || report_count < 2L) {
  stop("qmix draw/path/report counts must each be at least two.", call. = FALSE)
}
job_id <- as.character(args$job_id)
if (!nzchar(job_id)) {
  job_id <- sprintf("part%d_%s_qmix_s%d_r%d", part, model_family, posterior_draws, inner_paths)
}

dirs <- file.path(runtime_root, c("objects", "forecasts", "tables", "logs", "status"))
invisible(lapply(dirs, dir.create, recursive = TRUE, showWarnings = FALSE))
running <- file.path(runtime_root, "status", paste0(job_id, ".running"))
completed <- file.path(runtime_root, "status", paste0(job_id, ".completed"))
failed <- file.path(runtime_root, "status", paste0(job_id, ".failed"))
writeLines(format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z"), running)
if (file.exists(failed)) unlink(failed)

tryCatch({
  cache_name <- if (part == 1L) {
    "part1_post_search2_design_cache.rds"
  } else "part2_final_dec25_design_cache.rds"
  cache_path <- file.path(source_root, "configs", cache_name)
  if (!file.exists(cache_path)) stop(sprintf("Missing design cache: %s", cache_path), call. = FALSE)
  fit_paths <- app_glofas_qmix_fit_paths(source_root, part, model_family)
  cache <- readRDS(cache_path)
  fits <- lapply(fit_paths, readRDS)
  contract <- cache$contract %||% list()
  cutoff <- as.Date(contract$train_end %||% contract$origin_date)
  horizon <- as.integer(contract$horizon_days %||% 30L)
  future_dates <- seq.Date(cutoff + 1L, by = "day", length.out = horizon)
  if (!identical(cutoff, as.Date("2022-12-25")) || horizon != 30L ||
      !identical(future_dates, seq.Date(as.Date("2022-12-26"), by = "day", length.out = 30L))) {
    stop("qmix pilot source does not satisfy the frozen Dec-25/30-day contract.", call. = FALSE)
  }
  context <- app_glofas_qmix_context_from_cache(cache, part, future_dates)
  p <- length(context$state0)
  beta <- app_glofas_qmix_draw_readouts(
    fits, p, app_glofas_qmix_grid(), posterior_draws,
    seed = as.integer(args$seed), readout_scaler = context$readout_scaler
  )
  started <- Sys.time()
  result <- app_glofas_qmix_forecast(
    context = context,
    beta_draws = beta,
    inner_paths_per_draw = inner_paths,
    seed = as.integer(args$seed),
    tail_rule = as.character(args$tail_rule),
    cap_multiplier = as.numeric(args$tail_cap_multiplier),
    report_uniforms = (seq_len(report_count) - 0.5) / report_count,
    backend = as.character(args$backend)
  )
  elapsed <- as.numeric(difftime(Sys.time(), started, units = "secs"))
  component <- if (part == 1L) "usgs" else "discrepancy"
  forecast <- app_glofas_qmix_forecast_table(result, future_dates, component)
  object_path <- file.path(runtime_root, "objects", paste0(job_id, "_qmix.rds"))
  forecast_path <- file.path(runtime_root, "forecasts", paste0(job_id, "_forecast.csv"))
  diagnostics_path <- file.path(runtime_root, "tables", paste0(job_id, "_diagnostics.csv"))
  provenance_path <- file.path(runtime_root, "tables", paste0(job_id, "_provenance.csv"))
  contract_path <- file.path(runtime_root, "tables", paste0(job_id, "_contract.csv"))
  saveRDS(result, object_path, version = 3)
  app_write_csv(forecast, forecast_path)
  diagnostics <- result$diagnostics
  diagnostics$runtime_seconds <- elapsed
  diagnostics$part <- part
  diagnostics$model_family <- model_family
  diagnostics$job_id <- job_id
  app_write_csv(diagnostics, diagnostics_path)
  implementation_paths <- c(
    app_path("application/R/glofas_recursive_quantile_mixture.R"),
    app_path("application/src/glofas_recursive_quantile_mixture.cpp"),
    app_path("application/scripts/457_run_glofas_recursive_qmix_pilot.R")
  )
  provenance <- app_glofas_qmix_provenance(c(cache_path, fit_paths, implementation_paths))
  provenance$role <- c(
    "frozen_design_cache", rep("frozen_quantile_fit", length(fit_paths)),
    "qmix_r_implementation", "qmix_cpp_implementation", "qmix_runtime_entrypoint"
  )
  app_write_csv(provenance, provenance_path)
  run_contract <- data.frame(
    schema_version = "glofas_recursive_qmix_pilot_v1",
    job_id = job_id,
    part = part,
    model_family = model_family,
    cutoff_date = format(cutoff),
    forecast_start = format(min(future_dates)),
    forecast_end = format(max(future_dates)),
    horizon_days = horizon,
    posterior_draws = posterior_draws,
    inner_paths_per_draw = inner_paths,
    particles = posterior_draws * inner_paths,
    report_uniforms = report_count,
    tail_rule = result$tail_rule,
    tail_cap_multiplier = result$cap_multiplier,
    parameter_coupling = as.character(attr(beta, "coupling")),
    qualification_tier = "tier_a_mechanism_replay_only",
    selection_eligible = FALSE,
    article_authority_eligible = FALSE,
    future_truth_used_for_transition = FALSE,
    part2_corrected_usgs_status = if (part == 2L) "unavailable_without_future_glofas_reference" else "not_applicable",
    backend = result$backend,
    runtime_seconds = elapsed,
    object_path = object_path,
    object_sha256 = app_sha256_file(object_path),
    forecast_path = forecast_path,
    forecast_sha256 = app_sha256_file(forecast_path),
    provenance_path = provenance_path,
    provenance_sha256 = app_sha256_file(provenance_path),
    source_head = system2("git", c("-C", repo_root, "rev-parse", "HEAD"), stdout = TRUE),
    completed_at = format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z"),
    stringsAsFactors = FALSE
  )
  app_write_csv(run_contract, contract_path)
  writeLines(format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z"), completed)
  if (file.exists(running)) unlink(running)
  message(sprintf("QMIX_PILOT_COMPLETE job=%s runtime_seconds=%.3f", job_id, elapsed))
}, error = function(e) {
  writeLines(conditionMessage(e), failed)
  if (file.exists(running)) unlink(running)
  stop(e)
})
