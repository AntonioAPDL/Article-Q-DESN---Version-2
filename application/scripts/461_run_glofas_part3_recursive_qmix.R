#!/usr/bin/env Rscript

script_arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)
script_path <- if (length(script_arg)) sub("^--file=", "", script_arg[[1L]]) else ""
repo_root <- if (nzchar(script_path)) normalizePath(file.path(dirname(script_path), "..", ".."), mustWork = TRUE) else getwd()
source(file.path(repo_root, "application/R/00_packages.R")); app_set_repo_root(repo_root)
for (path in c(
  "input_contract.R", "model_contract.R", "feature_contract.R", "covariate_design.R",
  "build_application_panel.R", "latent_path_design.R", "discrepancy_design.R",
  "latent_path_vb_al.R", "joint_qvp_qdesn.R", "glofas_normal_desn_part1_screening.R",
  "glofas_normal_oracle_forecast.R", "glofas_part1_quantile_oracle_forecast.R",
  "glofas_part3_historical_forecast.R", "glofas_external_driver_forecast.R",
  "glofas_recursive_quantile_mixture.R"
)) source(app_path("application/R", path))
args <- app_parse_args(list(
  source_root = "", runtime_root = "", model_family = "joint_al",
  posterior_draws = "125", inner_paths = "4", seed = "20261208"
))
source_root <- normalizePath(args$source_root, mustWork = TRUE)
runtime_root <- app_resolve_path(args$runtime_root, must_work = FALSE)
family <- match.arg(args$model_family, c("independent_al", "independent_exal", "joint_al", "joint_exal"))
job <- sprintf("part3_%s_qmix_s%s_r%s", family, args$posterior_draws, args$inner_paths)
invisible(lapply(file.path(runtime_root, c("objects", "forecasts", "tables", "status", "logs")),
  dir.create, recursive = TRUE, showWarnings = FALSE))
running <- file.path(runtime_root, "status", paste0(job, ".running"))
completed <- file.path(runtime_root, "status", paste0(job, ".completed"))
failed <- file.path(runtime_root, "status", paste0(job, ".failed"))
writeLines(format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z"), running)
tryCatch({
  cache_path <- file.path(source_root, "configs/part3_final_dec25_design_cache.rds")
  fit_paths <- app_glofas_qmix_fit_paths(source_root, 3L, family)
  cache <- readRDS(cache_path)
  fits <- lapply(fit_paths, readRDS)
  started <- Sys.time()
  result <- app_glofas_qmix_part3_forecast(
    cache$design, fits, family, posterior_draws = as.integer(args$posterior_draws),
    inner_paths_per_draw = as.integer(args$inner_paths), seed = as.integer(args$seed)
  )
  runtime <- as.numeric(difftime(Sys.time(), started, units = "secs"))
  object_path <- file.path(runtime_root, "objects", paste0(job, "_qmix.rds"))
  saveRDS(result, object_path, version = 3)
  rows <- do.call(rbind, lapply(seq_along(app_glofas_qmix_grid()), function(k) {
    rbind(
      data.frame(target_date = result$future_dates, tau = app_glofas_qmix_grid()[k], component = "usgs", qhat = result$reference$canonical_quantiles[, k]),
      data.frame(target_date = result$future_dates, tau = app_glofas_qmix_grid()[k], component = "discrepancy", qhat = result$discrepancy$canonical_quantiles[, k]),
      data.frame(target_date = result$future_dates, tau = app_glofas_qmix_grid()[k], component = "glofas", qhat = result$glofas_quantiles[, k])
    )
  }))
  forecast_path <- file.path(runtime_root, "forecasts", paste0(job, "_forecast.csv"))
  app_write_csv(rows, forecast_path)
  implementation <- c(
    app_path("application/R/glofas_recursive_quantile_mixture.R"),
    app_path("application/src/glofas_recursive_quantile_mixture.cpp"),
    app_path("application/scripts/461_run_glofas_part3_recursive_qmix.R")
  )
  provenance <- app_glofas_qmix_provenance(c(cache_path, fit_paths, implementation))
  provenance$role <- c("frozen_part3_design", rep("frozen_part3_quantile_fit", length(fit_paths)),
    "qmix_r_implementation", "qmix_cpp_implementation", "part3_entrypoint")
  provenance_path <- file.path(runtime_root, "tables", paste0(job, "_provenance.csv"))
  app_write_csv(provenance, provenance_path)
  contract <- data.frame(
    schema_version = "glofas_part3_recursive_qmix_v1", job_id = job,
    model_family = family, cutoff_date = "2022-12-25",
    forecast_start = "2022-12-26", forecast_end = "2023-01-24",
    posterior_draws = result$posterior_draws, inner_paths = result$inner_paths_per_draw,
    particles = result$particles, copula_family = result$copula_contract$family,
    copula_rho = result$copula_contract$rho, copula_source = result$copula_contract$source,
    future_truth_used_for_transition = FALSE, selection_eligible = FALSE,
    article_authority_eligible = FALSE, runtime_seconds = runtime,
    object_path = object_path, object_sha256 = app_sha256_file(object_path),
    forecast_path = forecast_path, forecast_sha256 = app_sha256_file(forecast_path),
    provenance_sha256 = app_sha256_file(provenance_path), stringsAsFactors = FALSE
  )
  app_write_csv(contract, file.path(runtime_root, "tables", paste0(job, "_contract.csv")))
  unlink(running); writeLines(format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z"), completed)
  message(sprintf("PART3_QMIX_COMPLETE job=%s runtime_seconds=%.3f", job, runtime))
}, error = function(e) {
  unlink(running); writeLines(conditionMessage(e), failed); stop(e)
})
