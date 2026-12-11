app_joint_review_require <- app_joint_fc_require
app_joint_review_read <- app_joint_fc_read_csv

app_joint_review_relative <- function(x) {
  is.character(x) && length(x) > 0L && !anyNA(x) &&
    all(grepl("^[A-Za-z0-9_.-]+(/[A-Za-z0-9_.-]+)*$", x)) &&
    !any(grepl("(^|/)\\.\\.?(/|$)", x))
}

app_joint_review_verify <- function(paths, sizes, hashes) {
  app_joint_review_require(length(paths) == length(sizes) &&
    length(paths) == length(hashes) && length(paths) > 0L &&
    !anyNA(hashes) && all(grepl("^[a-f0-9]{64}$", hashes)) &&
    all(file.exists(paths)) &&
    identical(as.numeric(file.info(paths)$size), as.numeric(sizes)) &&
    identical(unname(tools::sha256sum(paths)), as.character(hashes)),
    "Source/artifact size or SHA-256 verification failed.")
  invisible(paths)
}

app_joint_review_manifest <- function(root, filename, sha = NULL, only = NULL) {
  path <- file.path(root, filename)
  if (!is.null(sha)) app_joint_review_require(
    identical(app_joint_fc_sha256(path), sha), paste("Wrong manifest:", path))
  tab <- app_joint_review_read(path)
  app_joint_review_require(app_joint_review_relative(tab$relative_path) &&
    !anyDuplicated(tab$relative_path), paste("Invalid manifest:", path))
  if (!is.null(only)) {
    idx <- match(only, tab$relative_path)
    app_joint_review_require(!anyNA(idx), paste("Missing manifest entries:", path))
    tab <- tab[idx, , drop = FALSE]
  }
  paths <- file.path(root, tab$relative_path)
  app_joint_review_verify(paths, tab$size_bytes, tab$sha256)
  invisible(c(path, paths))
}

app_joint_review_registry <- function(registry, runtime_parent) {
  i <- match("normal_bridge", registry$scenario_id)
  app_joint_review_require(!is.na(i) && registry$mq_status[[i]] ==
    "pending_final_packet", "Historical registry must have only Normal pending.")
  locator <- "Article-Q-DESN---Version-2__wt__joint_normal_final_mcmc_score_v1_20261211"
  relative <- "application/cache/joint_qdesn_normal_final_mcmc_score_v1_20261211"
  registry[i, c("mq_status", "mq_runtime_locator", "mq_runtime_relative",
    "mq_source_branch", "mq_source_head", "mq_root")] <- list("complete",
    locator, relative, "work/joint-qdesn-normal-final-mcmc-score-v1-20261211",
    "52063e062f64a5fa80cacee29c46d23057fc3abf",
    normalizePath(file.path(runtime_parent, locator, relative), mustWork = TRUE))
  for (family in c("mq", "rnnc")) {
    dirs <- file.path(runtime_parent, registry[[paste0(family, "_runtime_locator")]])
    heads <- vapply(dirs, function(path) {
      system2("git", c("-C", shQuote(path), "rev-parse", "HEAD"), stdout = TRUE)
    }, character(1L), USE.NAMES = FALSE)
    app_joint_review_require(identical(heads,
      registry[[paste0(family, "_source_head")]]),
      paste("Frozen source checkout HEAD differs:", family))
  }
  registry
}

app_joint_review_normal_manifests <- function(root) {
  pins <- c(preparation_manifest.csv =
      "63ef109e99371df134b397a4d4b66f472a754905487de0cf1bedecd400ddd7f4",
    score_final_manifest.csv =
      "d9882246d88bdbe30837ac79b70f5252ab9bab3218659c17eaa52941e89c4813",
    mcmc_final_manifest.csv =
      "adb2858ca9afec03b77773023aeb05274982fbf3eb2882e7709fad30eab50f46",
    oracle_final_manifest.csv =
      "bf17f468ce5f0857a0f11c0fc36182eb67a864a704f4724044fbbf0330791d72")
  stages <- unlist(lapply(names(pins), function(name)
    app_joint_review_manifest(root, name, pins[[name]])), use.names = FALSE)
  counts <- c(mcmc = 12L, score = 8L, oracle = 8L)
  workers <- unlist(lapply(names(counts), function(stage) {
    dirs <- file.path(root, paste0(stage, "_workers"),
      sprintf("worker_%04d", seq_len(counts[[stage]])))
    app_joint_review_require(all(file.exists(file.path(dirs, "DONE"))),
      paste("Missing Normal completion marker:", stage))
    lapply(dirs, app_joint_review_manifest, filename = "artifact_manifest.csv")
  }), recursive = FALSE, use.names = FALSE)
  unique(c(stages, unlist(workers, use.names = FALSE)))
}

app_joint_review_reuse_coverage <- function(base, dest) {
  app_joint_review_manifest(base, "output_manifest.csv",
    "b34b22ba9de8a4e0118e0607ed368bc93a94173fe5cd160cb8a06c02a11d5c20")
  sources <- app_joint_review_read(file.path(base, "source_inventory.csv"))
  app_joint_review_verify(sources$source_path, sources$size_bytes, sources$sha256)
  mt <- app_joint_review_read(file.path(base, "output_manifest.csv"))
  reuse <- grepl("^cells/", mt$relative_path) &
    !grepl("^cells/normal_bridge__", mt$relative_path)
  tab <- mt[reuse, , drop = FALSE]
  keys <- unique(sub("^cells/([^/]+).*$", "\\1", tab$relative_path))
  app_joint_review_require(length(keys) == 63L &&
    sum(grepl("__mq__", keys)) == 56L &&
    sum(grepl("__rnnc__", keys)) == 7L &&
    sum(basename(tab$relative_path) == "DONE") == 63L,
    "Historical coverage must contain 63 reusable non-Normal cells.")
  # The historical outer manifest binds every copied byte, including receipts.
  targets <- file.path(dest, tab$relative_path)
  for (path in unique(dirname(targets))) app_ensure_dir(path)
  app_joint_review_require(all(file.copy(file.path(base, tab$relative_path),
    targets, overwrite = FALSE)), "Could not copy sealed coverage cells.")
  app_joint_review_verify(targets, tab$size_bytes, tab$sha256)
  list(keys = keys, source_inventory = sources[sources$scenario_id !=
    "normal_bridge", , drop = FALSE])
}

app_joint_review_verify_coverage <- function(root) {
  app_joint_review_manifest(root, "output_manifest.csv")
  summary <- app_joint_review_read(file.path(root, "functional_coverage_summary.csv"))
  rolling <- app_joint_review_read(file.path(root, "rolling_functional_coverage.csv.gz"))
  final <- app_joint_review_read(file.path(root, "FINAL_STATUS.csv"))
  cases <- app_joint_review_read(file.path(root, "coverage_completion.csv"))
  sources <- app_joint_review_read(file.path(root, "source_inventory.csv"))
  app_joint_review_verify(sources$source_path, sources$size_bytes, sources$sha256)
  counts <- table(summary$scenario_id, summary$inference_method)
  app_joint_review_require(nrow(cases) == 8L && !anyDuplicated(cases$scenario_id) &&
    all(cases$mq_cells == 8L & cases$rnnc_cells == 1L) &&
    all(cases$mq_status == "complete" & cases$rnnc_status == "complete") &&
    setequal(rownames(counts), cases$scenario_id) &&
    setequal(colnames(counts), c("vb", "mcmc", "rnnc_posterior")) &&
    all(counts[, c("vb", "mcmc")] == 72L) &&
    all(counts[, "rnnc_posterior"] == 18L) && nrow(summary) == 1296L &&
    sum(summary$level_type == "tau") == 72L * 14L &&
    all(table(summary$level_type)[c("pooled_equal_tau",
      "pooled_acrps_weighted")] == 144L) &&
    all(is.finite(summary$coverage_95) & summary$coverage_95 >= 0 &
      summary$coverage_95 <= 1 & summary$nominal_coverage == .95) &&
    all(rolling$coverage_interval_type == "none_descriptive_rate") &&
    nrow(final) == 1L && final$status ==
      "CANDIDATE_FUNCTIONAL_COVERAGE_COMPLETE_8_OF_8" &&
    final$model_refits == 0L && final$forecast_only_replays == 0L &&
    !any(app_as_bool_vec(unlist(final[c("simultaneous_band_claim",
      "rolling_coverage_credible_band", "selection_or_promotion_use",
      "article_assets_modified")]))), "Completed coverage contract failed.")
  invisible(summary)
}

app_joint_review_equal <- function(a, b, tol = 0) {
  isTRUE(all.equal(unname(a), unname(b), tolerance = tol, check.attributes = FALSE))
}

app_joint_review_map <- function(map) {
  fields <- c("origin_index", "horizon", "full_time_index")
  app_joint_review_require(all(fields %in% names(map)), "Forecast map lacks keys.")
  app_joint_review_require(all(is.finite(as.matrix(map[fields]))),
    "Forecast map contains nonfinite keys.")
  do.call(paste, c(map[fields], sep = ":"))
}

app_joint_review_align <- function(paths, oracle, tau, row) {
  keys <- app_joint_review_map(oracle$forecast_map)
  j <- match(paths$tau, tau)
  i <- match(app_joint_review_map(paths), keys)
  k <- i + (j - 1L) * length(keys)
  app_joint_review_require(!anyDuplicated(keys) && !anyNA(k) &&
    !anyDuplicated(k) && length(k) == length(keys) * length(tau) &&
    all(paths$policy == row$policy) && all(paths$model_id == row$model_id) &&
    all(paths$inference_method == row$inference_method),
    "Canonical forecast identities or key lattice differ.")
  order <- order(k)
  app_joint_review_require(all(is.finite(paths$qhat)) &&
    app_joint_review_equal(paths$qtrue[order], as.vector(oracle$true_q), 1e-11) &&
    app_joint_review_equal(paths$observed_y[order],
      rep(oracle$observed_y, length(tau)), 1e-11),
    "Canonical forecast truths or observations differ.")
  matrix(paths$qhat[order], length(keys))
}

app_joint_review_design_fit <- function(design, fit = design$train_local %||%
    design$fit_local) {
  time <- design$retained_full_time_index %||% design$row_meta$full_time_index
  list(time = time[fit], y = design$y[fit], truth =
    as.matrix(design$true_q[fit, , drop = FALSE]))
}

app_joint_review_score <- function(oracle, action, tau, weights) {
  risk <- app_joint_recursive_oracle_expected_matrix(oracle, action, tau)
  real <- vapply(seq_along(tau), function(k)
    app_joint_qdesn_postscore_check_loss(oracle$observed_y, action[, k], tau[[k]]),
    numeric(nrow(action)))
  list(risk = risk, real = real, acrps = sum(2 * weights * colMeans(risk)),
    realized_acrps = sum(2 * weights * colMeans(real)),
    crossings = sum(action[, -1L, drop = FALSE] <
      action[, -ncol(action), drop = FALSE] - 1e-10),
    rmse = sqrt(mean((action - oracle$true_q)^2)))
}

app_joint_review_skill <- function(score, baseline, lower, horizons, tau, weights) {
  out <- lapply(c(0L, sort(unique(horizons))), function(h) {
    idx <- if (h == 0L) seq_along(horizons) else which(horizons == h)
    risk <- colMeans(score$risk[idx, , drop = FALSE])
    real <- colMeans(score$real[idx, , drop = FALSE])
    reference <- colMeans(baseline$risk[idx, , drop = FALSE])
    reference_real <- colMeans(baseline$real[idx, , drop = FALSE])
    bound <- colMeans(lower$risk[idx, , drop = FALSE])
    data.frame(horizon = h, tau = c(tau, NA_real_), n_targets = length(idx),
      metric = c(rep("check_loss", length(tau)), "acrps"),
      oracle_expected_loss = c(risk, sum(2 * weights * risk)),
      realized_loss = c(real, sum(2 * weights * real)),
      training_empirical_expected_loss = c(reference, sum(2 * weights * reference)),
      training_empirical_realized_loss =
        c(reference_real, sum(2 * weights * reference_real)),
      simulated_oracle_expected_loss = c(bound, sum(2 * weights * bound)))
  })
  out <- do.call(rbind, out)
  after <- out$oracle_expected_loss - out$simulated_oracle_expected_loss
  before <- out$training_empirical_expected_loss - out$simulated_oracle_expected_loss
  out$simulated_oracle_regret <- after
  out$oracle_gap_closed <- NA_real_
  good <- before > 1e-10
  out$oracle_gap_closed[good] <- 1 - after[good] / before[good]
  out$relative_skill <- 1 - out$oracle_expected_loss /
    out$training_empirical_expected_loss
  out
}
