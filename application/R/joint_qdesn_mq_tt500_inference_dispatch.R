app_tt500_dispatch_vb_evidence <- function(vb_dir, vb, expected_plan, p) {
  d <- vb$design
  f <- vb$vb$fit_only
  tr <- d$train_local
  tau <- p$science$tau
  components <- app_joint_review_read(file.path(vb_dir, "vb_components.csv"))
  model <- c("gaussian_rhs_initializer", rep("independent_qdesn_rhs", 7L),
    rep("independent_exqdesn_rhs", 7L), "joint_qdesn_rhs", "joint_exqdesn_rhs")
  stopifnot(identical(vb$plan, expected_plan), identical(components$model_id, model),
    identical(components$component_id, 0:16), all(components$finite_output),
    all(!components$score_computed), all(components$evaluation_rows_used_for_selection == 0L),
    identical(d$row_meta$full_time_index[tr], p$base$fit),
    isTRUE(all.equal(unname(d$Z[tr, , drop = FALSE]), unname(f$Z), tolerance = 0)),
    identical(as.numeric(d$y[tr]), as.numeric(f$y)),
    all(is.finite(d$Z[tr, , drop = FALSE])), all(is.finite(d$true_q[tr, ])),
    !length(d$score_local), !length(d$forecast_map), !length(f$score_local),
    d$diagnostic$protected_rows_loaded == 0L, f$protected_rows_written == 0L)
  out <- lapply(p$science$final_models, function(id) {
    init <- app_joint_swcf_packet_init(vb$vb$packet, id)
    app_joint_posterior_assert_initialization_only(init)
    K <- length(tau)
    k <- ncol(d$Z)
    stopifnot(length(init$alpha_mean) == K, length(init$beta_mean) == K * k,
      length(init$sigma_mean) == K, all(is.finite(init$sigma_mean)),
      all(init$sigma_mean > 0))
    metrics <- app_joint_normal_final_fit_draw_metrics(d,
      matrix(init$beta_mean, nrow = 1L), matrix(init$alpha_mean, nrow = 1L), tau)
    stopifnot(all(is.finite(as.matrix(metrics))), metrics$fit_contract_crossing_pairs == 0L)
    cell <- components[components$model_id == id, , drop = FALSE]
    cbind(data.frame(model_id = id, status = if (all(cell$converged)) "pass" else "review",
      components = nrow(cell), converged = sum(cell$converged)), metrics)
  })
  do.call(rbind, out)
}

app_tt500_dispatch_benchmarks <- function(root, bench_heads, plan) {
  files <- c("identity.rds", "draws.rds", "target.csv", "kernel.csv", "start.csv",
    "functionals.csv", "numerical.csv")
  out <- lapply(c(42L, 84L), function(width) {
    base <- file.path(root, paste0("width_", width))
    bench_head <- bench_heads[[as.character(width)]]
    stopifnot(identical(readLines(file.path(base, "COMPLETE"), warn = FALSE), bench_head))
    packet <- app_tt500_packet(file.path(base, "qualification"), "receipt.rds")
    r <- readRDS(file.path(base, "qualification", "receipt.rds"))
    stopifnot(identical(r$source, bench_head), identical(r$width, width),
      isTRUE(r$generated_only), identical(r$chains, 4L),
      identical(r$vb, app_tt500_packet(file.path(base, "vb"),
        c("spec.rds", "design.rds", "vb_packet.rds", "chain_plan.rds",
          "binding.rds", "vb_components.csv"))))
    do.call(rbind, lapply(seq_len(r$chains), function(i) {
      path <- file.path(base, "mcmc", sprintf("chain_%02d", i))
      sha <- app_tt500_packet(path, files)
      id <- readRDS(file.path(path, "identity.rds"))
      time <- app_joint_review_read(file.path(path, "numerical.csv"))
      full <- unique(plan[plan$model_id == id$row$model_id, c("model_id", "n_iter")])
      stopifnot(nrow(full) == 1L, id$row$n_iter == 8L, identical(id$vb_manifest, r$vb),
        nrow(time) == 1L, time$seconds > 0, time$peak_rss_kib > 0, time$protected_rows == 0L)
      data.frame(width = width, model_id = full$model_id, packet_sha256 = packet,
        chain_sha256 = sha, observed_seconds = time$seconds,
        observed_peak_rss_kib = time$peak_rss_kib,
        planning_hours_per_chain = 2 * time$seconds / id$row$n_iter * full$n_iter / 3600)
    }))
  })
  all <- do.call(rbind, out)
  stopifnot(!anyDuplicated(all[, c("width", "model_id")]),
    setequal(all$model_id, plan$model_id))
  all
}

app_tt500_dispatch_map <- function(ids, fn, cpus) {
  apply_one <- function(j) {
    if (length(cpus)) {
      cpu <- as.integer(cpus[[1L + (j - 1L) %% length(cpus)]] + 1L)
      parallel::mcaffinity(cpu)
      stopifnot(identical(as.integer(parallel::mcaffinity()), cpu))
    }
    fn(j)
  }
  # Prescheduling keeps one fixed affinity per fork; all study seeds are explicit.
  out <- if (length(cpus) > 1L) {
    parallel::mclapply(ids, apply_one, mc.cores = length(cpus), mc.set.seed = FALSE)
  } else if (length(cpus)) {
    stopifnot(identical(as.integer(parallel::mcaffinity()), as.integer(cpus + 1L)))
    lapply(ids, fn)
  } else lapply(ids, fn)
  stopifnot(all(vapply(out, function(a) !is.null(a) && !inherits(a, "try-error"), logical(1L))))
  out
}

app_tt500_dispatch_inference <- function(out, info, selected, p, vb_dir, vb, binding,
    bench, make_context, cpus = integer(), smoke = FALSE) {
  id <- info$scenario_id
  rows <- app_tt500_chain_plan(info, p, smoke)
  evidence <- app_tt500_dispatch_vb_evidence(vb_dir, vb, rows, p)
  gate <- file.path(out, "release")
  if (!dir.exists(gate)) app_tt500_publish(gate, function(tmp) {
    saveRDS(binding, file.path(tmp, "binding.rds"))
    app_write_csv(evidence, file.path(tmp, "vb_fit_evidence.csv"))
    app_write_csv(rows, file.path(tmp, "chain_plan.csv"))
    app_write_csv(bench, file.path(tmp, "benchmark.csv"))
  })
  release <- app_tt500_packet(gate, c("binding.rds", "vb_fit_evidence.csv",
    "chain_plan.csv", "benchmark.csv"))
  stopifnot(identical(readRDS(file.path(gate, "binding.rds")), binding))
  # The controller supplies no protected outcomes to the inference workers.
  closeout <- file.path(out, "closeout")
  chain <- function(i) {
    path <- file.path(out, "mcmc", sprintf("chain_%02d", i))
    ans <- app_tt500_run_chain(path, vb$vb, rows[i, ], vb$sha,
      reuse_only = dir.exists(closeout))
    message(id, " chain ", i, "/", nrow(rows), " verified")
    ans
  }
  all <- app_tt500_dispatch_map(rows$worker, chain, cpus)
  groups <- split(all, rows$model_id)
  diagnostics <- lapply(names(groups), function(model) {
    group <- groups[[model]]
    app_tt500_check_chain_group(group, model, if (smoke) 1L else p$science$chains_per_cell)
    if (smoke) return(NULL)
    fitted <- app_joint_regime_diag_functional_rows(lapply(group, function(x)
      app_joint_review_read(file.path(x$path, "functionals.csv"))), model)
    stopifnot(nrow(fitted) > 0L)
    fitted
  })

  plan <- expand.grid(model = p$science$final_models, inference = c("vb", "mcmc"),
    stringsAsFactors = FALSE)
  score_dirs <- file.path(out, "scores", sprintf("cell_%02d", seq_len(nrow(plan))))
  chain_shas <- vapply(all, `[[`, character(1L), "manifest")
  # Open the matched oracle only for computation, never for a completed rerun.
  need_score <- !dir.exists(closeout) && any(!dir.exists(score_dirs))
  ctx <- if (need_score) make_context() else list(sha = binding$archive)
  stopifnot(identical(ctx$sha, binding$archive))
  ctx$fit_diagnostics <- do.call(rbind, diagnostics)
  score <- function(i) {
    model <- plan$model[[i]]
    method <- plan$inference[[i]]
    n <- if (smoke) 2L else p$science$posterior_draws
    seed <- info$selector_seed_base
    # draw is only evaluated by the scoring routine for a new packet.
    draw <- function() if (method == "vb") app_joint_swscore_vb_draws(vb$vb$packet,
      model, n, seed + 51000000L + i) else app_tt500_chain_draws(groups[[model]], model, n,
        ncol(vb$design$Z), seed + 52000000L + i)
    score_binding <- list(model = model, inference = method, source = binding$source,
      release = release, vb = vb$sha, chain_manifests = chain_shas, archive = ctx$sha,
      selected = selected$manifest, forecast_seed = seed + 53000000L + i)
    stopifnot(!dir.exists(closeout) || dir.exists(score_dirs[[i]]))
    sha <- app_tt500_score_cell(score_dirs[[i]], ctx, selected$spec, p, draw(),
      score_binding, score_binding$forecast_seed, smoke = smoke)
    message(id, " score ", i, "/", nrow(plan), " verified")
    sha
  }
  score_shas <- unlist(app_tt500_dispatch_map(seq_len(nrow(plan)), score, cpus))
  close_binding <- list(release = release, chains = chain_shas, scores = score_shas)
  if (!dir.exists(closeout)) app_tt500_publish(closeout, function(tmp) {
    read <- function(path, k) app_joint_review_read(file.path(path, paste0(k, ".csv")))
    summary <- do.call(rbind, lapply(score_dirs, read, k = "summary"))
    stopifnot(identical(summary$model_id, plan$model),
      identical(summary$inference_method, plan$inference), all(summary$scenario_id == id),
      all(is.finite(summary$canonical_acrps)), all(summary$contract_forecast_crossings == 0L))
    skill <- lapply(seq_along(score_dirs), function(i) {
      x <- read(score_dirs[[i]], "skill")
      stopifnot(all(x$baseline == "common_last_500_type8"),
        sum(x$metric == "acrps" & x$horizon == 0L & x$n_targets == 990L) == 1L)
      labels <- summary[rep(i, nrow(x)), c("scenario_id", "model_id", "inference_method")]
      rownames(labels) <- NULL
      cbind(labels, x)
    })
    coverage <- lapply(score_dirs, function(path) readRDS(file.path(path, "coverage.rds"))$aggregate)
    saveRDS(close_binding, file.path(tmp, "binding.rds"))
    app_write_csv(summary, file.path(tmp, "summary.csv"))
    app_write_csv(do.call(rbind, skill), file.path(tmp, "skill.csv"))
    app_write_csv(do.call(rbind, coverage), file.path(tmp, "functional_coverage.csv"))
  })
  sha <- app_tt500_packet(closeout, c("binding.rds", "summary.csv", "skill.csv",
    "functional_coverage.csv"))
  stopifnot(identical(readRDS(file.path(closeout, "binding.rds")), close_binding))
  sha
}

app_tt500_dispatch_compare_skill <- function(new, old, tol = 1e-10) {
  ids <- c("scenario_id", "model_id", "inference_method", "horizon", "tau", "metric")
  keep <- c(ids, "n_targets", "oracle_expected_loss", "realized_loss",
    "simulated_oracle_expected_loss")
  stopifnot(nrow(new) == nrow(old), !anyDuplicated(new[ids]), !anyDuplicated(old[ids]),
    all(new$baseline == "common_last_500_type8"))
  x <- merge(new, old[keep], by = ids, sort = FALSE, suffixes = c("_500", "_1300"))
  stopifnot(nrow(x) == nrow(new), all(x$n_targets_500 == x$n_targets_1300),
    app_joint_review_equal(x$simulated_oracle_expected_loss_500,
      x$simulated_oracle_expected_loss_1300, tol))
  expected <- x$training_empirical_expected_loss
  observed <- x$training_empirical_realized_loss
  positive <- function(x) ifelse(x > tol, x, NA_real_)
  x$expected_delta_500_minus_1300 <- x$oracle_expected_loss_500 - x$oracle_expected_loss_1300
  x$realized_delta_500_minus_1300 <- x$realized_loss_500 - x$realized_loss_1300
  x$expected_skill_500 <- 1 - x$oracle_expected_loss_500 / positive(expected)
  x$expected_skill_1300 <- 1 - x$oracle_expected_loss_1300 / positive(expected)
  x$realized_skill_500 <- 1 - x$realized_loss_500 / positive(observed)
  x$realized_skill_1300 <- 1 - x$realized_loss_1300 / positive(observed)
  floor <- x$simulated_oracle_expected_loss_500
  gap <- positive(expected - floor)
  x$oracle_gap_closed_500 <- 1 - (x$oracle_expected_loss_500 - floor) / gap
  x$oracle_gap_closed_1300 <- 1 - (x$oracle_expected_loss_1300 - floor) / gap
  x$comparison <- "matched_forecasts_separately_selected_procedures"
  x
}

app_tt500_dispatch_close_campaign <- function(root, archive, sha, p, source) {
  ids <- app_joint_sw_read_registry()$scenario_id
  stopifnot(length(ids) == 8L, !anyDuplicated(ids))
  app_joint_review_manifest(archive, "output_manifest.csv", sha,
    "supplementary_forecast_skill.csv")
  paths <- file.path(root, ids, "closeout")
  seals <- vapply(paths, app_tt500_packet, character(1L),
    files = c("binding.rds", "summary.csv", "skill.csv", "functional_coverage.csv"))
  read <- function(k) do.call(rbind, lapply(paths, function(dir)
    app_joint_review_read(file.path(dir, paste0(k, ".csv")))))
  summary <- read("summary")
  stopifnot(nrow(summary) == 64L, setequal(summary$scenario_id, ids),
    !anyDuplicated(summary[, c("scenario_id", "model_id", "inference_method")]),
    setequal(summary$model_id, p$science$final_models),
    setequal(summary$inference_method, c("vb", "mcmc")))
  old <- app_joint_review_read(file.path(archive, "supplementary_forecast_skill.csv"))
  old <- old[old$model_id %in% p$science$final_models, , drop = FALSE]
  compare <- app_tt500_dispatch_compare_skill(read("skill"), old)
  dest <- file.path(root, "mq_campaign")
  binding <- list(source = source, archive = sha, cohorts = setNames(seals, ids))
  if (!dir.exists(dest)) app_tt500_publish(dest, function(tmp) {
    saveRDS(binding, file.path(tmp, "binding.rds"))
    app_write_csv(summary, file.path(tmp, "summary.csv"))
    app_write_csv(read("functional_coverage"), file.path(tmp, "functional_coverage.csv"))
    app_write_csv(compare, file.path(tmp, "matched_forecast_skill.csv"))
  })
  stopifnot(identical(readRDS(file.path(dest, "binding.rds")), binding))
  app_tt500_packet(dest, c("binding.rds", "summary.csv", "functional_coverage.csv",
    "matched_forecast_skill.csv"))
}
