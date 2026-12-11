#!/usr/bin/env Rscript

source(file.path(dirname(sub("^--file=", "", grep("^--file=",
  commandArgs(FALSE), value = TRUE)[1L])),
  "_joint_qdesn_functional_coverage_v1_bootstrap.R"))
for (module in c("joint_qdesn_mq1300_review.R", "joint_qdesn_mq_tt500_preflight.R")) {
  source(file.path(repo_root, "application", "R", module))
}

args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 2L, getRversion() == "4.6.0")
sealed <- normalizePath(args[[1L]], mustWork = TRUE)
output <- normalizePath(args[[2L]], mustWork = FALSE)
stopifnot(!file.exists(output), file.exists(file.path(sealed, "DONE")))
source_sha <- "77eefc6995b12536524695ee7a2a41d38a16f5f45af358125d29febd88a871f1"
inputs <- c("source_registry.csv", "source_inventory.csv", "mq_score_summary.csv",
  "rnnc_score_summary.csv", "supplementary_forecast_skill.csv")
app_joint_review_manifest(sealed, "output_manifest.csv", source_sha, inputs)
read_sealed <- function(name) app_joint_review_read(file.path(sealed, paste0(name, ".csv")))
registry <- read_sealed("source_registry")
inventory <- read_sealed("source_inventory")
mq <- read_sealed("mq_score_summary")
rnnc <- read_sealed("rnnc_score_summary")
skill <- read_sealed("supplementary_forecast_skill")
cfg <- file.path(repo_root, "application", "config")
pins <- app_joint_review_read(file.path(cfg, "joint_qdesn_mq1300_review_manifest_pins.csv"))
contract <- app_joint_fc_read_contract(file.path(cfg, "joint_qdesn_functional_coverage_v1.csv"))
tau <- contract$tau
weights <- contract$weights
stopifnot(nrow(registry) == 8L, nrow(mq) == 64L, nrow(rnnc) == 8L,
  identical(pins$scenario_id, registry$scenario_id), length(tau) == 7L,
  !anyDuplicated(registry$scenario_id), !anyDuplicated(mq[c("scenario_id",
    "model_id", "inference_method")]), !anyDuplicated(rnnc$scenario_id))
app_ensure_dir(output)
used <- list()
verify_source <- function(path, id, family) {
  path <- normalizePath(path, mustWork = TRUE)
  row <- unique(inventory[inventory$source_path == path &
    inventory$scenario_id == id & inventory$source_family == family, , drop = FALSE])
  stopifnot(nrow(row) == 1L)
  app_joint_review_verify(path, row$size_bytes, row$sha256)
  used[[length(used) + 1L]] <<- row
  path
}
read_fixture <- function(root, id, i) {
  paths <- app_joint_review_manifest(root, "preparation_manifest.csv",
    pins$mq_design[[i]], "article_fixture.rds")
  used[[length(used) + 1L]] <<- app_joint_fc_source_inventory(paths, id, "mq")
  readRDS(paths[[2L]])
}
window <- app_joint_mq_window()
old_window <- app_joint_mq_window("T1300")
protected <- app_joint_mq_window_map(window$protected)
protected_keys <- app_joint_review_map(protected)
cal <- geometry <- anchors <- list()

for (i in seq_len(nrow(registry))) {
  id <- registry$scenario_id[[i]]
  root <- registry$mq_root[[i]]
  message(sprintf("[%d/8] %s: verifying sources", i, id))
  old <- registry$mq_packet_kind[[i]] == "persistent_replay"
  if (old) {
    context <- readRDS(verify_source(file.path(root, "context.rds"), id, "mq"))
    oracle <- context$oracle
    design <- context$design
    fixture <- context$fixture
    rm(context)
  } else {
    oracle <- readRDS(verify_source(file.path(root, "oracle_bank.rds"), id, "mq"))
    design <- readRDS(verify_source(file.path(root, "design.rds"), id, "mq"))
    fixture <- read_fixture(root, id, i)
  }
  fit <- app_joint_review_design_fit(design)
  stopifnot(identical(as.integer(fit$time), old_window$fit),
    app_joint_review_equal(fit$y, fixture$y[old_window$fit], 1e-12),
    app_joint_review_equal(fit$truth, fixture$true_q[old_window$fit, ], 1e-12),
    identical(oracle$scenario_id, id), all(oracle$diagnostics$status == "pass"),
    identical(as.numeric(oracle$tau), tau),
    app_joint_review_equal(oracle$weights, weights, 1e-13),
    identical(app_joint_review_map(design$forecast_map), protected_keys),
    identical(app_joint_review_map(oracle$forecast_map), protected_keys),
    identical(as.numeric(oracle$observed_y), fixture$y[window$protected]))

  row500 <- app_joint_mq_tt500_dgp_row(fixture$registry_row)
  fixture500 <- app_joint_qdesn_fixture_from_registry_row(row500)
  fixture500$registry_row <- row500
  for (name in c("y", "mu", "sigma", "true_q", "tau")) {
    stopifnot(identical(fixture[[name]], fixture500[[name]]))
  }
  stopifnot(identical(as.numeric(fixture500$tau), tau),
    identical(fixture500$detailed_split$full_time_index[
      fixture500$detailed_split$role == "desn_washout"], window$washout),
    identical(fixture500$detailed_split$full_time_index[
      fixture500$detailed_split$role == "fit"], window$fit))
  plan <- app_joint_qdesn_forecast_origin_plan_rows(fixture500)
  stopifnot(identical(as.integer(plan$origin_full_time_index),
    as.integer(protected$full_time_index[protected$horizon == 1L] - 1L)))
  # Same RNG and initial conditions: a small replay checks invariance to roles,
  # not accuracy of the sealed 32,768-path oracle.
  a <- app_joint_recursive_dgp_shard(fixture, protected, 16L, 104729L)$response
  b <- app_joint_recursive_dgp_shard(fixture500, protected, 16L, 104729L)$response
  stopifnot(identical(a, b))
  geometry[[i]] <- data.frame(scenario_id = id, cutoff = max(window$fit),
    washout_start = min(window$washout), washout_end = max(window$washout),
    inner_start = min(window$inner), inner_end = max(window$inner),
    validation_start = min(window$validation), validation_end = max(window$validation),
    final_fit_count = length(window$fit), validation_origins = 3L,
    protected_start = min(window$protected), protected_end = max(window$protected),
    protected_origins = nrow(plan), protected_targets = nrow(protected),
    matching_full_dgp = TRUE, matching_oracle_replay = TRUE,
    reuse_for_matched_final_scoring_only = TRUE)
  anchors[[i]] <- data.frame(scenario_id = id, tau = tau, training_count = window$fit_rows,
    empirical_last_500_type8 = unname(stats::quantile(fixture500$y[window$fit], tau,
      type = 8)))

  message(sprintf("[%d/8] %s: calibrating saved actions", i, id))
  collect <- function(action, model, inference, expected, realized, policy) {
    score <- app_joint_review_score(oracle, action, tau, weights)
    stopifnot(app_joint_review_equal(score$acrps, expected, 1e-10),
      app_joint_review_equal(score$realized_acrps, realized, 1e-10))
    ref <- skill[skill$scenario_id == id & skill$model_id == model &
      skill$inference_method == inference & skill$horizon == 0L &
      skill$metric == "acrps", , drop = FALSE]
    stopifnot(nrow(ref) == 1L, app_joint_review_equal(ref$oracle_expected_loss,
      score$acrps, 1e-10), app_joint_review_equal(ref$realized_loss,
      score$realized_acrps, 1e-10))
    result <- app_joint_mq_hit_calibration(protected, oracle$observed_y,
      oracle$sorted_response, action, tau, weights)
    cbind(scenario_id = id, model_id = model, inference_method = inference,
      forecast_policy = policy, result)
  }
  models <- mq[mq$scenario_id == id, , drop = FALSE]
  stopifnot(nrow(models) == 8L, !anyDuplicated(models$worker_id))
  cal[[i]] <- lapply(seq_len(nrow(models)), function(j) {
    row <- models[j, , drop = FALSE]
    dir <- file.path(root, "score_workers",
      sprintf(if (old) "worker_%05d" else "worker_%04d", row$worker_id))
    file <- if (old) "canonical_paths.csv.gz" else "forecast_paths.csv.gz"
    paths <- app_joint_review_read(verify_source(file.path(dir, file), id, "mq"))
    action <- app_joint_review_align(paths, oracle, tau, row)
    collect(action, row$model_id, row$inference_method,
      row$common_oracle_acrps, row$canonical_realized_acrps, row$policy)
  })
  rpath <- unique(inventory$source_path[inventory$scenario_id == id &
    inventory$source_family == "rnnc" &
    basename(inventory$source_path) == "final_quantile_actions.rds"])
  stopifnot(length(rpath) == 1L)
  ract <- readRDS(verify_source(rpath, id, "rnnc"))
  rr <- rnnc[rnnc$scenario_id == id, , drop = FALSE]
  stopifnot(identical(as.numeric(ract$tau), tau),
    identical(app_joint_review_map(ract$forecast_map), protected_keys),
    nrow(rr) == 1L, rr$canonical_operator == "plugin_type1")
  cal[[i]][[9L]] <- collect(ract$forecast_actions$plugin_type1, "rnnc", "rnnc_point",
    rr$common_oracle_acrps, rr$realized_acrps, rr$canonical_operator)
  rm(oracle, design, fixture, fixture500)
  invisible(gc())
}

cal <- do.call(rbind, unlist(cal, recursive = FALSE))
geometry <- do.call(rbind, geometry)
anchors <- do.call(rbind, anchors)
overall <- cal[cal$scope == "overall", , drop = FALSE]
stopifnot(nrow(cal) == 72L * (1L + 30L + 33L + 31L) * 8L,
  nrow(overall) == 72L * 8L, nrow(geometry) == 8L)
digest <- function(x) paste(x, collapse = ";")
windows <- do.call(rbind, lapply(list(window, old_window), function(x)
  data.frame(size = x$size, role = c("washout", "candidate_fit", "internal_validation",
    "final_fit", "protected_score"), start = vapply(x[c("washout", "inner",
      "validation", "fit", "protected")], min, integer(1L)),
    end = vapply(x[c("washout", "inner", "validation", "fit", "protected")],
      max, integer(1L)), row.names = NULL)))
files <- list(matched_geometry = geometry, window_roles = windows,
  protected_keys = protected, tt500_empirical_skill_anchor = anchors,
  archived_forecast_skill = skill, forecast_hit_calibration = cal,
  forecast_hit_calibration_overall = overall, source_inventory = unique(do.call(rbind, used)),
  FINAL_STATUS = data.frame(status = "MQ_WINDOW_T0_AND_ARCHIVE_F0_COMPLETE",
    matched_scenarios = 8L, mq_calibration_cells = 64L, rnnc_calibration_cells = 8L,
    sealed_manifest_sha256 = source_sha, tau = digest(tau), weights = digest(weights),
    source_head = system2("git", c("-C", shQuote(repo_root), "rev-parse", "HEAD"),
      stdout = TRUE), model_refits = 0L, model_forecast_replays = 0L,
    selection_or_promotion_use = FALSE, production_launch_authorized = FALSE))
for (name in names(files)) app_write_csv(files[[name]],
  file.path(output, paste0(name, ".csv")))

grDevices::pdf(file.path(output, "archived_forecast_calibration.pdf"), 9, 5.8)
for (id in registry$scenario_id) {
  for (method in c("vb", "mcmc")) {
    x <- overall[overall$scenario_id == id & overall$metric == "hit_rate" &
      overall$inference_method %in% c(method, "rnnc_point"), , drop = FALSE]
    ids <- c("independent_qdesn_rhs", "joint_qdesn_rhs",
      "independent_exqdesn_rhs", "joint_exqdesn_rhs", "rnnc")
    labels <- app_joint_fc_model_order()
    colors <- unname(app_joint_fc_model_colors()[labels])
    graphics::par(mfrow = c(1, 2), mar = c(4.2, 4, 2.5, 0.8),
      oma = c(3.4, 0.2, 2.6, 0.4))
    for (kind in c("expected", "realized")) {
      graphics::plot(NA, xlim = range(tau), ylim = c(0, 1),
        xlab = "Nominal quantile level", ylab = "Hit rate",
        main = if (kind == "expected") "DGP-expected" else "Realized")
      graphics::abline(0, 1, col = "grey65", lty = 2)
      for (k in seq_along(ids)) {
        y <- x[x$model_id == ids[[k]], , drop = FALSE]
        stopifnot(identical(y$tau, tau))
        graphics::lines(y$tau, y[[kind]], col = colors[[k]], lwd = 1.5,
          type = "b", pch = k, cex = 0.65)
      }
    }
    graphics::mtext(paste(registry$scenario_label[registry$scenario_id == id],
      toupper(method), sep = " | "), 3, outer = TRUE, line = 0.6, font = 2)
    graphics::par(fig = c(0, 1, 0, 0.085), mar = rep(0, 4), new = TRUE)
    graphics::plot.new()
    graphics::legend("center", legend = labels, col = colors, lty = 1, lwd = 1.5,
      pch = seq_along(labels), ncol = 5, bty = "n", cex = 0.78)
  }
}
invisible(grDevices::dev.off())
app_write_csv(app_joint_fc_output_manifest(output), file.path(output, "output_manifest.csv"))
app_joint_review_manifest(output, "output_manifest.csv")
writeLines("MQ_WINDOW_T0_AND_ARCHIVE_F0_COMPLETE", file.path(output, "DONE"))
