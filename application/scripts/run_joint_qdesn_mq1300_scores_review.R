#!/usr/bin/env Rscript

source(file.path(dirname(sub("^--file=", "", grep("^--file=",
  commandArgs(FALSE), value = TRUE)[1L])),
  "_joint_qdesn_functional_coverage_v1_bootstrap.R"))
source(file.path(repo_root, "application", "R", "joint_qdesn_mq1300_review.R"))

args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 2L)
output <- normalizePath(args[[1L]], mustWork = FALSE)
runtime_parent <- normalizePath(args[[2L]], mustWork = TRUE)
stopifnot(!file.exists(output), !dir.exists(output))
app_ensure_dir(output)
cfg <- file.path(repo_root, "application", "config")
contract <- app_joint_fc_read_contract(file.path(cfg, "joint_qdesn_functional_coverage_v1.csv"))
registry <- app_joint_review_registry(app_joint_fc_read_registry(
  file.path(cfg, "joint_qdesn_functional_coverage_registry_v1.csv"),
  runtime_parent), runtime_parent)
pins <- app_joint_review_read(file.path(cfg, "joint_qdesn_mq1300_review_manifest_pins.csv"))
stopifnot(identical(pins$scenario_id, registry$scenario_id))
tau <- contract$tau
weights <- contract$weights
all_mq <- all_rnnc <- all_skill <- all_sources <- list()

for (i in seq_len(nrow(registry))) {
  scenario <- registry[i, , drop = FALSE]
  id <- scenario$scenario_id
  message(sprintf("[%d/8] %s", i, id))
  root <- scenario$mq_root
  rroot <- scenario$rnnc_root
  old <- scenario$mq_packet_kind == "persistent_replay"
  prep_name <- if (old) "final_preparation_manifest.csv" else "preparation_manifest.csv"
  mq_files <- app_joint_review_manifest(root, if (old)
    "score_finalization_manifest.csv" else "score_final_manifest.csv",
    pins$mq_score[[i]], "final_score_summary.csv")
  mq_files <- c(mq_files, app_joint_review_manifest(root, prep_name,
    pins$mq_design[[i]], if (old) "context.rds" else "design.rds"))
  if (old) {
    context <- readRDS(file.path(root, "context.rds"))
    oracle <- context$oracle
    design <- context$design
    rm(context)
  } else {
    mq_files <- c(mq_files, app_joint_review_manifest(root,
      "oracle_final_manifest.csv", pins$mq_truth[[i]], "oracle_bank.rds"))
    oracle <- readRDS(file.path(root, "oracle_bank.rds"))
    design <- readRDS(file.path(root, "design.rds"))
  }
  stopifnot(identical(oracle$scenario_id, id), identical(as.numeric(oracle$tau), tau),
    app_joint_review_equal(oracle$weights, weights, 1e-13),
    identical(app_joint_review_map(oracle$forecast_map),
      app_joint_review_map(design$forecast_map)),
    nrow(oracle$forecast_map) == 990L, !anyDuplicated(app_joint_review_map(oracle$forecast_map)))
  fit <- app_joint_review_design_fit(design)
  stopifnot(length(fit$y) == 1300L, all(is.finite(fit$y)),
    max(fit$time) < min(oracle$forecast_map$full_time_index))
  reference <- matrix(rep(stats::quantile(fit$y, tau, type = 8), each = 990L), 990L)
  baseline <- app_joint_review_score(oracle, reference, tau, weights)
  lower <- app_joint_review_score(oracle, oracle$true_q, tau, weights)
  models <- app_joint_review_read(file.path(root, "final_score_summary.csv"))
  model_ids <- c("joint_qdesn_rhs", "independent_qdesn_rhs",
    "joint_exqdesn_rhs", "independent_exqdesn_rhs")
  stopifnot(nrow(models) == 8L, identical(unique(models$scenario_id), id),
    setequal(models$model_id, model_ids),
    setequal(models$inference_method, c("vb", "mcmc")),
    !anyDuplicated(models[c("model_id", "inference_method")]),
    !anyDuplicated(models$worker_id),
    all(models$canonical_contract_crossing_pairs == 0L),
    all(models$fit_contract_crossing_pairs_max == 0L))
  skill <- function(score, model, inference) {
    result <- app_joint_review_skill(score, baseline, lower,
      oracle$forecast_map$horizon, tau, weights)
    cbind(scenario_id = id, model_id = model, inference_method = inference, result)
  }
  all_mq[[i]] <- app_bind_rows_fill(lapply(seq_len(nrow(models)), function(j) {
    row <- models[j, , drop = FALSE]
    dir <- file.path(root, "score_workers",
      sprintf(if (old) "worker_%05d" else "worker_%04d", row$worker_id))
    file <- if (old) "canonical_paths.csv.gz" else "forecast_paths.csv.gz"
    stopifnot(file.exists(file.path(dir, "DONE")))
    mq_files <<- c(mq_files, app_joint_review_manifest(dir,
      "artifact_manifest.csv", only = file))
    action <- app_joint_review_align(app_joint_review_read(file.path(dir, file)),
      oracle, tau, row)
    score <- app_joint_review_score(oracle, action, tau, weights)
    stopifnot(app_joint_review_equal(score$acrps,
      row$canonical_origin_marginal_dgp_integrated_acrps, 1e-10),
      app_joint_review_equal(score$realized_acrps, row$canonical_realized_acrps, 1e-10),
      app_joint_review_equal(score$rmse,
        row$canonical_origin_marginal_oracle_quantile_rmse, 1e-10),
      score$crossings == 0L)
    if (old) {
      row$posterior_fit_mae_lower <- row$posterior_fit_mae_q025
      row$posterior_fit_mae_upper <- row$posterior_fit_mae_q975
    }
    row$common_oracle_acrps <- score$acrps
    row$reconstructed_canonical_crossing_pairs <- score$crossings
    row$raw_readout_forecast_crossings_available <- FALSE
    all_skill[[length(all_skill) + 1L]] <<- skill(score, row$model_id, row$inference_method)
    row
  }))
  rfiles <- app_joint_review_manifest(rroot, "final_manifest.csv",
    pins$rnnc_final[[i]], "posterior_score_summary.csv")
  canonical_root <- rroot
  canonical_manifest_hash <- pins$rnnc_final[[i]]
  if (id == "regime_shift") {
    canonical_root <- file.path(runtime_parent,
      "Article-Q-DESN---Version-2__wt__joint_regime_rnnc_winner_final_comparison_v1_20261204",
      "application/cache/joint_qdesn_regime_rnnc_winner_final_comparison_v1_20261204")
    canonical_manifest_hash <- "e179c257f27242b91146d1f54a2cb0f7334355da078cca80a64d440257728ed8"
    stopifnot(identical(system2("git", c("-C", shQuote(canonical_root),
      "rev-parse", "HEAD"), stdout = TRUE), "50d9f2eae0304b28780102061e4db780e47f93c5"))
  }
  rfiles <- c(rfiles, app_joint_review_manifest(canonical_root, "final_manifest.csv",
    canonical_manifest_hash, c("final_quantile_actions.rds", "final_score_summary.csv",
      "final_fit_summary.csv", "final_source_receipt.csv")))
  rsource <- app_joint_fc_rnnc_sources(rroot)
  rd <- readRDS(rsource$design_path)
  rs <- app_joint_review_read(file.path(canonical_root, "final_source_receipt.csv"))
  rs <- rs[rs$source_id == "final_design", , drop = FALSE]
  stopifnot(nrow(rs) == 1L, identical(app_joint_fc_sha256(rsource$design_path), rs$sha256))
  rf <- app_joint_review_design_fit(rd, rd$fit_local)
  stopifnot(identical(as.integer(rf$time), as.integer(fit$time)),
    app_joint_review_equal(rf$y, fit$y, 1e-12),
    app_joint_review_equal(rf$truth, fit$truth, 1e-12))
  ract <- readRDS(file.path(canonical_root, "final_quantile_actions.rds"))
  stopifnot(identical(as.numeric(ract$tau), tau),
    identical(app_joint_review_map(ract$forecast_map),
      app_joint_review_map(oracle$forecast_map)),
    identical(app_joint_review_map(rd$forecast_map),
      app_joint_review_map(oracle$forecast_map)))
  rscore <- app_joint_review_score(oracle, ract$forecast_actions$plugin_type1, tau, weights)
  native <- app_joint_review_read(file.path(canonical_root, "final_score_summary.csv"))
  native <- native[native$action == "plugin_type1", , drop = FALSE]
  archive <- app_joint_review_read(file.path(rroot, "posterior_score_summary.csv"))
  archive <- archive[archive$scope == "forecast" &
    archive$metric == "dgp_integrated_acrps", , drop = FALSE]
  fit_native <- app_joint_review_read(file.path(canonical_root, "final_fit_summary.csv"))
  fit_native <- fit_native[fit_native$action == "plugin_type1", , drop = FALSE]
  stopifnot(nrow(native) == 1L, nrow(archive) == 1L, nrow(fit_native) == 1L,
    native$scenario_id == id, app_joint_review_equal(native$dgp_integrated_acrps,
      archive$canonical_action, 1e-10), app_joint_review_equal(
      sqrt(mean((ract$fit_actions$plugin_type1 - rf$truth)^2)), fit_native$fit_rmse, 1e-10),
    app_joint_review_equal(rscore$realized_acrps, native$realized_acrps, 1e-10))
  all_rnnc[[i]] <- data.frame(scenario_id = id, canonical_operator = "plugin_type1",
    native_oracle_acrps = native$dgp_integrated_acrps,
    common_oracle_acrps = rscore$acrps, realized_acrps = rscore$realized_acrps,
    common_oracle_rmse = rscore$rmse, canonical_fit_rmse = fit_native$fit_rmse,
    native_posterior_score_mean = archive$mean, native_posterior_score_median =
      archive$median, native_posterior_score_lower = archive$lower_95,
    native_posterior_score_upper = archive$upper_95,
    saved_crossing_pairs = rscore$crossings, stringsAsFactors = FALSE)
  all_skill[[length(all_skill) + 1L]] <- skill(rscore, "rnnc", "rnnc_point")
  all_sources[[i]] <- rbind(app_joint_fc_source_inventory(mq_files, id, "mq"),
    app_joint_fc_source_inventory(c(rfiles, rsource$design_path), id, "rnnc"))
  rm(oracle, design, rd, ract, fit, rf, rscore, baseline, lower)
  gc(verbose = FALSE)
}

mq <- app_bind_rows_fill(all_mq)
rnnc <- app_bind_rows_fill(all_rnnc)
skills <- app_bind_rows_fill(all_skill)
contrasts <- app_bind_rows_fill(lapply(split(mq, list(mq$scenario_id,
  mq$inference_method, mq$likelihood_family), drop = TRUE), function(x) {
  jj <- x[x$fit_structure == "joint", ]
  ii <- x[x$fit_structure == "independent", ]
  stopifnot(nrow(jj) == 1L, nrow(ii) == 1L)
  data.frame(jj[c("scenario_id", "inference_method", "likelihood_family")],
    joint_minus_independent_mean = jj$posterior_score_mean - ii$posterior_score_mean,
    joint_minus_independent_canonical = jj$common_oracle_acrps - ii$common_oracle_acrps,
    width_ratio = jj$posterior_score_interval_width / ii$posterior_score_interval_width,
    marginal_intervals_overlap = jj$posterior_score_lower <= ii$posterior_score_upper &
      ii$posterior_score_lower <= jj$posterior_score_upper,
    equivalence_test = FALSE, paired_posterior_interval = FALSE)
}))
mcmc <- mq[mq$inference_method == "mcmc", ]
mcmc <- mcmc[order(mcmc$common_oracle_acrps, mcmc$model_id), ]
best <- mcmc[match(registry$scenario_id, mcmc$scenario_id),
  c("scenario_id", "model_id", "common_oracle_acrps")]
comparison <- data.frame(best, rnnc_common_oracle_acrps = rnnc$common_oracle_acrps,
  mq_minus_rnnc = best$common_oracle_acrps - rnnc$common_oracle_acrps,
  descriptive_only = TRUE)
stopifnot(nrow(mq) == 64L, nrow(mcmc) == 32L, nrow(rnnc) == 8L,
  nrow(contrasts) == 32L, nrow(skills) == 72L * 31L * 8L,
  all(is.finite(skills$oracle_expected_loss)), identical(best$scenario_id,
    rnnc$scenario_id))
files <- list(mq_score_summary = mq, mq_mcmc_article_candidate = mcmc,
  rnnc_score_summary = rnnc, common_oracle_comparison = comparison,
  joint_independent_contrasts = contrasts, supplementary_forecast_skill = skills,
  source_registry = registry, source_inventory = app_bind_rows_fill(all_sources))
for (name in names(files)) app_write_csv(files[[name]],
  file.path(output, paste0(name, ".csv")))
app_write_csv(data.frame(status = "MQ1300_SCORES_COMPLETE_REVIEW_ONLY",
  mq_cells = 64L, rnnc_cells = 8L, matched_scenarios = 8L, model_refits = 0L,
  forecast_replays = 0L, selection_or_promotion_use = FALSE),
  file.path(output, "FINAL_STATUS.csv"))
app_write_csv(app_joint_fc_output_manifest(output),
  file.path(output, "output_manifest.csv"))
app_joint_review_manifest(output, "output_manifest.csv")
writeLines("MQ1300_SCORES_COMPLETE_REVIEW_ONLY", file.path(output, "DONE"))
