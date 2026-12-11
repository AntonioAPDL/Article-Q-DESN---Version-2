#!/usr/bin/env Rscript

source(file.path(dirname(sub("^--file=", "", grep("^--file=",
  commandArgs(FALSE), value = TRUE)[1L])),
  "_joint_qdesn_functional_coverage_v1_bootstrap.R"))

args <- commandArgs(trailingOnly = TRUE)
complete_eight <- length(args) == 4L && identical(args[[3L]], "--complete-eight")
if (length(args) > 2L && !complete_eight) {
  stop("Usage: [output_dir [runtime_parent [--complete-eight frozen_coverage]]]")
}
output_dir <- if (length(args)) normalizePath(args[[1L]], mustWork = FALSE) else
  file.path(repo_root, "local_trackers",
    "joint_qdesn_functional_coverage_v1_20261210")
runtime_parent <- if (length(args) >= 2L) args[[2L]] else
  "/data/jaguir26/local/src"
existing_replay_root <- Sys.getenv("JOINT_FC_EXISTING_REPLAY_ROOT",
  file.path(runtime_parent,
    "Article-Q-DESN---Version-2__wt__joint_exal_diagnostic_remediation_v1_20261208",
    "local_trackers", "joint_qdesn_exal_diagnostic_remediation_v1_20261208",
    "posterior_quantile_replays"))

if (complete_eight && (file.exists(output_dir) || dir.exists(output_dir))) {
  stop("The eight-case output directory must not already exist.")
}
app_ensure_dir(output_dir)
contract_path <- file.path(repo_root, "application", "config",
  "joint_qdesn_functional_coverage_v1.csv")
registry_path <- file.path(repo_root, "application", "config",
  "joint_qdesn_functional_coverage_registry_v1.csv")
contract <- app_joint_fc_read_contract(contract_path)
registry <- app_joint_fc_read_registry(registry_path, runtime_parent)
reused <- NULL
if (complete_eight) {
  source(file.path(repo_root, "application", "R", "joint_qdesn_mq1300_review.R"))
  registry <- app_joint_review_registry(registry, runtime_parent)
  normal <- registry[registry$scenario_id == "normal_bridge", , drop = FALSE]
  normal_sources <- app_joint_review_normal_manifests(normal$mq_root)
  rnnc_sources <- app_joint_review_manifest(normal$rnnc_root, "final_manifest.csv",
    "b6435e4b569e600de683bc4b7d2ff7c34d492da94903806783a435bcde400979",
    only = "posterior_quantile_actions.rds")
  reused <- app_joint_review_reuse_coverage(normalizePath(args[[4L]]), output_dir)
}

write_cell <- function(result, scenario, cell, source_family) {
  cell_key <- paste(scenario$scenario_id, source_family, cell$model_id,
    cell$inference_method, sep = "__")
  cell_dir <- file.path(output_dir, "cells", cell_key)
  app_ensure_dir(cell_dir)
  paths <- c(aggregate = file.path(cell_dir, "coverage_summary.csv"),
    rolling = file.path(cell_dir, "rolling_coverage.csv.gz"),
    horizon = file.path(cell_dir, "forecast_horizon_coverage.csv"),
    origin = file.path(cell_dir, "forecast_origin_coverage.csv"),
    fit_points = file.path(cell_dir, "fit_pointwise_coverage.csv.gz"),
    forecast_points = file.path(cell_dir, "forecast_pointwise_coverage.csv.gz"))
  app_write_csv(result$aggregate, paths[["aggregate"]])
  app_joint_fc_write_gzip_csv(result$rolling, paths[["rolling"]])
  app_write_csv(result$horizon, paths[["horizon"]])
  app_write_csv(result$origin, paths[["origin"]])
  app_joint_fc_write_gzip_csv(result$fit_points, paths[["fit_points"]])
  app_joint_fc_write_gzip_csv(result$forecast_points,
    paths[["forecast_points"]])
  receipt <- data.frame(cell_key = cell_key,
    scenario_id = scenario$scenario_id, source_family = source_family,
    model_id = cell$model_id, inference_method = cell$inference_method,
    posterior_draws = dim(cell$fit_draws)[[3L]], fit_rows =
      dim(cell$fit_draws)[[1L]], forecast_rows = dim(cell$forecast_draws)[[1L]],
    quantile_levels = dim(cell$fit_draws)[[2L]], nominal_coverage =
      contract$nominal, simultaneous_band_claim = FALSE,
    selection_or_promotion_use = FALSE, model_refit = FALSE,
    stringsAsFactors = FALSE)
  app_write_csv(receipt, file.path(cell_dir, "receipt.csv"))
  manifest <- data.frame(file_role = names(paths), relative_path = basename(paths),
    size_bytes = file.info(paths)$size,
    sha256 = vapply(paths, app_joint_fc_sha256, character(1L)),
    stringsAsFactors = FALSE)
  app_write_csv(manifest, file.path(cell_dir, "artifact_manifest.csv"))
  writeLines("complete", file.path(cell_dir, "DONE"))
  invisible(paths)
}

read_cell <- function(scenario, cell, source_family, cell_key =
    paste(scenario$scenario_id, source_family, cell$model_id,
      cell$inference_method, sep = "__")) {
  cell_dir <- file.path(output_dir, "cells", cell_key)
  list(aggregate = app_joint_fc_read_csv(file.path(cell_dir,
      "coverage_summary.csv")),
    rolling = app_joint_fc_read_csv(file.path(cell_dir,
      "rolling_coverage.csv.gz")),
    horizon = app_joint_fc_read_csv(file.path(cell_dir,
      "forecast_horizon_coverage.csv")),
    origin = app_joint_fc_read_csv(file.path(cell_dir,
      "forecast_origin_coverage.csv")))
}

all_aggregate <- all_rolling <- all_horizon <- all_origin <- list()
inventories <- if (complete_eight) list(reused$source_inventory,
  app_joint_fc_source_inventory(normal_sources, "normal_bridge", "mq"),
  app_joint_fc_source_inventory(rnnc_sources, "normal_bridge", "rnnc")) else list()
cell_count <- 0L
completion <- registry[c("scenario_id", "scenario_label", "scenario_order",
  "mq_status", "rnnc_status")]
completion$mq_cells <- 0L; completion$rnnc_cells <- 0L

for (i in seq_len(nrow(registry))) {
  scenario <- registry[i, , drop = FALSE]
  message(sprintf("[%d/8] %s", i, scenario$scenario_label))
  if (complete_eight && scenario$scenario_id != "normal_bridge") {
    keys <- reused$keys[startsWith(reused$keys, paste0(scenario$scenario_id, "__"))]
    app_joint_review_require(length(keys) == 9L &&
      sum(grepl("__mq__", keys)) == 8L, "Reused scenario cells do not match.")
    for (key in keys) {
      compact <- read_cell(cell_key = key)
      cell_count <- cell_count + 1L
      all_aggregate[[cell_count]] <- compact$aggregate
      all_rolling[[cell_count]] <- compact$rolling
      all_horizon[[cell_count]] <- compact$horizon
      all_origin[[cell_count]] <- compact$origin
    }
    completion$mq_cells[[i]] <- 8L
    completion$rnnc_cells[[i]] <- 1L
    next
  }
  mq <- NULL
  if (scenario$mq_status == "complete") {
    mq <- if (scenario$mq_packet_kind == "persistent_replay") {
      app_joint_fc_persistent_cells(scenario$mq_root, scenario, contract,
        file.path(output_dir, "posterior_quantile_replays"),
        existing_mcmc_replay_root = existing_replay_root)
    } else app_joint_fc_standard_cells(scenario$mq_root, scenario, contract)
    inventories[[length(inventories) + 1L]] <-
      app_joint_fc_source_inventory(mq$source_paths, scenario$scenario_id, "mq")
    for (cell in mq$cells) {
      cell_count <- cell_count + 1L
      metadata <- app_joint_fc_cell_metadata(scenario, cell$model_id,
        cell$fit_structure, cell$likelihood_family, cell$inference_method)
      result <- app_joint_fc_evaluate_cell(cell$fit_draws,
        cell$forecast_draws, mq$fit_truth, mq$forecast_truth, contract$tau,
        contract$weights, mq$fit_meta, mq$forecast_meta, metadata, contract)
      write_cell(result, scenario, cell, "mq")
      compact <- read_cell(scenario, cell, "mq")
      all_aggregate[[cell_count]] <- compact$aggregate
      all_rolling[[cell_count]] <- compact$rolling
      all_horizon[[cell_count]] <- compact$horizon
      all_origin[[cell_count]] <- compact$origin
      rm(result); gc(verbose = FALSE)
    }
    completion$mq_cells[[i]] <- length(mq$cells)
  }

  rnnc <- app_joint_fc_rnnc_cell(scenario$rnnc_root, scenario, contract,
    matched_forecast_truth = if (!is.null(mq)) mq$forecast_truth else NULL,
    matched_forecast_meta = if (!is.null(mq)) mq$forecast_meta else NULL)
  inventories[[length(inventories) + 1L]] <- app_joint_fc_source_inventory(
    rnnc$source_paths, scenario$scenario_id, "rnnc")
  cell <- rnnc$cell
  metadata <- app_joint_fc_cell_metadata(scenario, cell$model_id,
    cell$fit_structure, cell$likelihood_family, cell$inference_method)
  result <- app_joint_fc_evaluate_cell(cell$fit_draws, cell$forecast_draws,
    rnnc$fit_truth, rnnc$forecast_truth, contract$tau, contract$weights,
    rnnc$fit_meta, rnnc$forecast_meta, metadata, contract)
  write_cell(result, scenario, cell, "rnnc")
  compact <- read_cell(scenario, cell, "rnnc")
  cell_count <- cell_count + 1L
  all_aggregate[[cell_count]] <- compact$aggregate
  all_rolling[[cell_count]] <- compact$rolling
  all_horizon[[cell_count]] <- compact$horizon
  all_origin[[cell_count]] <- compact$origin
  completion$rnnc_cells[[i]] <- 1L
  rm(result, rnnc, mq); gc(verbose = FALSE)
}

aggregate <- app_bind_rows_fill(all_aggregate)
rolling <- app_bind_rows_fill(all_rolling)
horizon <- app_bind_rows_fill(all_horizon)
origin <- app_bind_rows_fill(all_origin)
aggregate$calibration_flag <- ifelse(aggregate$coverage_95 < .90,
  "undercoverage_review", ifelse(aggregate$coverage_95 > .99,
    "overcoverage_review", "within_descriptive_review_band"))

summary_paths <- c(
  aggregate = app_write_csv(aggregate,
    file.path(output_dir, "functional_coverage_summary.csv")),
  rolling = app_joint_fc_write_gzip_csv(rolling,
    file.path(output_dir, "rolling_functional_coverage.csv.gz")),
  horizon = app_write_csv(horizon,
    file.path(output_dir, "forecast_horizon_functional_coverage.csv")),
  origin = app_write_csv(origin,
    file.path(output_dir, "forecast_origin_functional_coverage.csv")),
  completion = app_write_csv(completion,
    file.path(output_dir, "coverage_completion.csv")),
  source_inventory = app_write_csv(unique(app_bind_rows_fill(inventories)),
    file.path(output_dir, "source_inventory.csv")))

figure_paths <- app_joint_fc_render_atlas(output_dir, aggregate, rolling,
  horizon, completion, contract)
final <- data.frame(
  status = if (sum(completion$mq_status == "complete") == 8L)
    "CANDIDATE_FUNCTIONAL_COVERAGE_COMPLETE_8_OF_8" else
      "CANDIDATE_FUNCTIONAL_COVERAGE_MQ_7_OF_8_RNNC_8_OF_8_NORMAL_MQ_PENDING",
  mq_scenarios_complete = sum(completion$mq_status == "complete"),
  mq_cells_complete = sum(completion$mq_cells),
  rnnc_scenarios_complete = sum(completion$rnnc_status == "complete"),
  rnnc_cells_complete = sum(completion$rnnc_cells),
  model_refits = 0L, forecast_only_replays =
    length(list.files(file.path(output_dir, "posterior_quantile_replays"),
      pattern = "_receipt[.]csv$")),
  simultaneous_band_claim = FALSE, rolling_coverage_credible_band = FALSE,
  selection_or_promotion_use = FALSE, article_assets_modified = FALSE,
  stringsAsFactors = FALSE)
final_path <- app_write_csv(final, file.path(output_dir, "FINAL_STATUS.csv"))
manifest <- app_joint_fc_output_manifest(output_dir)
app_write_csv(manifest, file.path(output_dir, "output_manifest.csv"))
if (complete_eight) app_joint_review_verify_coverage(output_dir)
writeLines(final$status, file.path(output_dir, "DONE"))
cat(final$status, "\n", sep = "")
