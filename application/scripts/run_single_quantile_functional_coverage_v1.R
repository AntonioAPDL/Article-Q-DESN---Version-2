#!/usr/bin/env Rscript

source(file.path(dirname(sub("^--file=", "", grep("^--file=",
  commandArgs(FALSE), value = TRUE)[1L])),
  "_joint_qdesn_functional_coverage_v1_bootstrap.R"))
args <- commandArgs(trailingOnly = TRUE)
source(app_path("application", "R", "single_quantile_functional_coverage_v1.R"))

output_root <- if (length(args)) normalizePath(args[[1L]], mustWork = FALSE) else
  app_path("local_trackers", "single_quantile_functional_coverage_v1_20261210")
app_ensure_dir(output_root)
contract <- app_ind_fc_read_contract(app_path("application", "config",
  "single_quantile_functional_coverage_v1.csv"))
authority <- app_ind_fc_read_csv(contract$authority_summary)
plan <- app_ind_fc_authority_plan(authority)

source_cache <- new.env(parent = emptyenv())
points <- list(); source_paths <- c(contract$contract_path,
  contract$authority_summary, contract$imi_job_audit)
for (i in seq_len(nrow(plan))) {
  row <- plan[i, , drop = FALSE]
  key <- row$replay_id[[1L]]
  if (!exists(key, envir = source_cache, inherits = FALSE)) {
    assign(key, app_ind_fc_source_paths(key, contract), envir = source_cache)
  }
  paths <- get(key, envir = source_cache, inherits = FALSE)
  path_col <- if (row$scope[[1L]] == "fit") "fit_path" else "forecast_path"
  for (j in seq_len(nrow(paths))) {
    metadata <- data.frame(inference = row$inference,
      model_variant = row$model_variant, model_label = row$model_label,
      family = row$family, tau = row$tau,
      authority_role = row$authority_role, replay_id = row$replay_id,
      stringsAsFactors = FALSE)
    points[[length(points) + 1L]] <- app_ind_fc_standardize_path(
      paths[[path_col]][[j]], row$scope[[1L]], paths$chain_id[[j]], metadata)
  }
  source_paths <- c(source_paths, paths$fit_path, paths$forecast_path,
    paths$config_path[!is.na(paths$config_path)])
  if (i %% 20L == 0L || i == nrow(plan)) {
    message(sprintf("TT500 coverage: %d/%d authority rows", i, nrow(plan)))
  }
}
points <- do.call(rbind, points); rownames(points) <- NULL
summary <- app_ind_fc_summarize_points(points, contract)
rolling <- app_ind_fc_rolling(points, contract)

app_joint_fc_write_gzip_csv(points, file.path(output_root,
  "single_quantile_functional_coverage_pointwise_chain.csv.gz"))
app_write_csv(summary$chain, file.path(output_root,
  "single_quantile_functional_coverage_by_chain.csv"))
app_write_csv(summary$cell, file.path(output_root,
  "single_quantile_functional_coverage_summary.csv"))
app_joint_fc_write_gzip_csv(rolling, file.path(output_root,
  "single_quantile_functional_coverage_rolling.csv.gz"))
app_write_csv(plan, file.path(output_root,
  "single_quantile_functional_coverage_authority_plan.csv"))

inventory <- data.frame(path = sort(unique(normalizePath(source_paths,
    mustWork = TRUE))), stringsAsFactors = FALSE)
inventory$size_bytes <- file.info(inventory$path)$size
inventory$sha256 <- vapply(inventory$path, app_ind_fc_sha256, character(1L))
app_write_csv(inventory, file.path(output_root,
  "single_quantile_functional_coverage_source_inventory.csv"))
atlas <- app_ind_fc_render_atlas(output_root, summary$cell, rolling, contract)

status <- data.frame(version = contract$version,
  status = "CANDIDATE_SUPPLEMENTARY_FUNCTIONAL_COVERAGE_COMPLETE",
  authority_rows = nrow(plan), source_replays = length(ls(source_cache)),
  pointwise_chain_rows = nrow(points), summary_rows = nrow(summary$cell),
  rolling_rows = nrow(rolling), nominal_coverage = contract$nominal,
  refit_performed = FALSE, article_write_performed = FALSE,
  selection_or_promotion_performed = FALSE,
  mcmc_contract = contract$mcmc_aggregation_contract,
  atlas_path = atlas, stringsAsFactors = FALSE)
app_write_csv(status, file.path(output_root,
  "single_quantile_functional_coverage_status.csv"))
manifest_name <- "single_quantile_functional_coverage_manifest.csv"
manifest <- app_joint_fc_output_manifest(output_root, manifest_name)
app_write_csv(manifest, file.path(output_root, manifest_name))
message("Single-quantile functional coverage packet complete: ", output_root)
