#!/usr/bin/env Rscript

script <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1L])
repo <- normalizePath(file.path(dirname(script), "..", ".."), mustWork = TRUE)
source(file.path(repo, "application/R/00_packages.R"))
app_set_repo_root(repo)
args <- app_parse_args(list(job = "", output = "", mode = "fit"))
row <- app_read_csv(normalizePath(args$job, mustWork = TRUE))
out <- normalizePath(args$output, mustWork = TRUE)
stopifnot(nrow(row) == 1L)

if (identical(args$mode, "fit")) {
  for (file in c("input_contract.R", "model_contract.R", "feature_contract.R",
    "covariate_design.R", "build_application_panel.R", "latent_path_design.R",
    "discrepancy_design.R", "latent_path_vb_al.R", "reservoir_screening.R",
    "glofas_normal_desn_part1_screening.R", "glofas_normal_oracle_forecast.R",
    "glofas_search_phase2.R", "glofas_search3_rainy_season.R", "glofas_seasonal_ablation.R",
    "glofas_seasonal_readout.R")) {
    source(app_path("application/R", file))
  }
  stopifnot(identical(app_sha256_file(row$model_packet_path), row$model_packet_sha256))
  packet <- readRDS(row$model_packet_path)
  result <- switch(row$variant,
    direct_annual = app_glofas_seasonal_direct_fit(packet, row),
    hydro = , hydro_annual = app_glofas_seasonal_hydrology_fit(packet, row),
    app_glofas_seasonal_fit(packet, row)
  )
  stopifnot(all(is.finite(result$path$pred_mean)),
    all(is.finite(result$path$pred_sd) & result$path$pred_sd > 0))
  app_write_csv(result$summary, file.path(out, "fit.csv"))
  app_write_csv(result$path, file.path(out, "forecast.csv"))
  app_write_csv(result$trace, file.path(out, "trace.csv"))
} else if (identical(args$mode, "score")) {
  source(app_path("application/R/glofas_normal_desn_part1_screening.R"))
  source(app_path("application/R/glofas_search_phase2.R"))
  receipt <- row
  stopifnot(identical(app_sha256_file(receipt$scoring_packet_path), receipt$scoring_packet_sha256))
  path <- app_read_csv(file.path(out, "forecast.csv"))
  scoring <- app_read_csv(receipt$scoring_packet_path)
  stopifnot(nrow(path) == 30L, nrow(scoring) == 30L,
    identical(as.character(path$date), as.character(scoring$date)),
    identical(as.integer(path$horizon), seq_len(30L)),
    identical(as.logical(scoring$primary_28), seq_len(30L) <= 28L),
    all(as.Date(path$date) <= app_glofas_search2_final_origin()),
    all(is.finite(scoring$observed)))
  result <- app_glofas_search2_score_forecast(path, scoring)
  app_write_csv(result$detail, file.path(out, "score.csv"))
} else stop("Expected fit or score mode.", call. = FALSE)
