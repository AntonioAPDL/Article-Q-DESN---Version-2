# Fit workers receive a fit-only packet. Only the score reader opens a final
# oracle, after all final inference outputs have sealed.
app_tt500_confirmed_spec <- function(root, id, scope, head) {
  dest <- file.path(root, id, "qualified")
  sha <- app_tt500_packet(dest, c("median.csv", "tails.csv", "k7.csv",
    "selected_spec.csv", "receipt.rds"))
  r <- readRDS(file.path(dest, "receipt.rds"))
  spec <- app_joint_review_read(file.path(dest, "selected_spec.csv"))
  stopifnot(identical(r$scope, "development_only"), isFALSE(r$final_refit_complete),
    identical(r$identity$scenario, id), identical(r$identity$scope, scope),
    identical(r$identity$source_head, head), nrow(spec) == 1L,
    spec$scenario_id == id, spec$retained_state_budget <= 84L,
    isTRUE(all.equal(spec$quantile_rhs_tau0, spec$normal_rhs_tau0 * spec$multiplier,
      tolerance = 1e-13)))
  spec$n_tilde[spec$D == 1L] <- ""
  list(spec = spec, manifest = sha)
}

app_tt500_archive_source <- function(archive, id) {
  sha <- "77eefc6995b12536524695ee7a2a41d38a16f5f45af358125d29febd88a871f1"
  app_joint_review_manifest(archive, "output_manifest.csv", sha,
    c("source_inventory.csv", "source_registry.csv"))
  registry <- app_joint_review_read(file.path(archive, "source_registry.csv"))
  r <- registry[registry$scenario_id == id, , drop = FALSE]
  inventory <- app_joint_review_read(file.path(archive, "source_inventory.csv"))
  stopifnot(nrow(r) == 1L)
  get <- function(name) {
    path <- normalizePath(file.path(r$mq_root, name), mustWork = TRUE)
    row <- unique(inventory[inventory$source_path == path &
      inventory$scenario_id == id & inventory$source_family == "mq", , drop = FALSE])
    stopifnot(nrow(row) == 1L)
    app_joint_review_verify(path, row$size_bytes, row$sha256)
    readRDS(path)
  }
  list(old = r$mq_packet_kind == "persistent_replay", read = get, sha = sha)
}

app_tt500_assert_matched_fit <- function(design, archive, id, p) {
  v <- app_tt500_archive_source(archive, id)
  old <- if (v$old) v$read("context.rds")$design else v$read("design.rds")
  original <- app_joint_review_design_fit(old)
  at <- match(p$base$fit, original$time)
  tr <- design$train_local
  stopifnot(!anyNA(at), identical(as.integer(original$time[at]), p$base$fit),
    identical(as.numeric(original$y[at]), as.numeric(design$y[tr])),
    app_joint_review_equal(original$truth[at, ], design$true_q[tr, ], 1e-12))
  v$sha
}

app_tt500_chain_plan <- function(info, p, smoke) {
  rows <- expand.grid(model_id = p$science$final_models,
    chain_id = if (smoke) 1L else seq_len(p$science$chains_per_cell),
    stringsAsFactors = FALSE)
  rows$scenario_id <- info$scenario_id
  rows$fit_structure <- ifelse(startsWith(rows$model_id, "joint_"), "joint", "independent")
  exal <- grepl("exqdesn", rows$model_id)
  rows$likelihood_family <- ifelse(exal, "exAL", "AL")
  rows$n_iter <- if (smoke) 8L else ifelse(exal, p$science$exal_n_iter, p$science$al_n_iter)
  rows$burn <- if (smoke) 2L else ifelse(exal, p$science$exal_burn, p$science$al_burn)
  rows$thin <- if (smoke) 1L else p$science$thin
  rows$worker <- seq_len(nrow(rows))
  rows$chain_seed <- as.integer(info$selector_seed_base + 35000000L + 104729L * rows$worker)
  rows$chain_start_seed <- rows$chain_seed + 27000000L
  rows$start_policy <- "deterministic_overdispersed_vb_start"
  rows
}

app_tt500_seal_vb <- function(dest, info, selected, p, archive, source, smoke = FALSE,
    reuse_only = FALSE) {
  files <- c("spec.rds", "design.rds", "vb_packet.rds", "chain_plan.rds",
    "binding.rds", "vb_components.csv")
  binding <- list(spec_manifest = selected$manifest, source = source, id = info$scenario_id,
    scope = if (smoke) "generated_only" else "fit_only",
    archive_sha = if (smoke) NA_character_ else
      "77eefc6995b12536524695ee7a2a41d38a16f5f45af358125d29febd88a871f1")
  if (reuse_only) stopifnot(dir.exists(dest))
  if (!dir.exists(dest)) app_tt500_publish(dest, function(tmp) {
    design <- app_tt500_final_design(info, selected$spec, p, generated = smoke)
    if (!smoke) stopifnot(identical(app_tt500_assert_matched_fit(
      design, archive, info$scenario_id, p), binding$archive_sha))
    vb <- app_tt500_final_vb(design, selected$spec, p, smoke)
    fit <- list(packet = vb$packet, fit_only = vb$fit_only, vb_contract = vb$vb_contract)
    for (name in c("design", "spec", "vb_packet", "chain_plan", "binding")) {
      value <- switch(name, design = design, spec = selected$spec, vb_packet = fit,
        chain_plan = app_tt500_chain_plan(info, p, smoke), binding = binding)
      saveRDS(value, file.path(tmp, paste0(name, ".rds")), compress = FALSE)
    }
    app_write_csv(app_joint_normal_fvb_component_summary(vb, vb$vb_contract),
      file.path(tmp, "vb_components.csv"))
  })
  sha <- app_tt500_packet(dest, files)
  read <- function(name) readRDS(file.path(dest, paste0(name, ".rds")))
  stopifnot(identical(read("binding"), binding), identical(read("spec"), selected$spec))
  list(sha = sha, vb = read("vb_packet"), plan = read("chain_plan"), design = read("design"))
}

app_tt500_run_chain <- function(out, vb, row, sha, reuse_only = FALSE) {
  ct <- app_tt500_final_mcmc_contract(vb)
  d <- vb$fit_only
  stopifnot(length(d$y) == 500L, d$protected_rows_written == 0L, !length(d$score_local),
    row$scenario_id == d$scenario_id)
  target <- app_joint_normal_final_target(row, d, vb$packet, ct)
  kernel <- app_joint_normal_final_sampler(row, ct)
  init <- app_joint_normal_final_init(vb$packet, row, d$tau)
  init_id <- app_joint_normal_final_initialization_contract(init, row, ct)
  expected <- as.integer((row$n_iter - row$burn) / row$thin)
  identity <- list(vb_manifest = sha, row = row, target = target$hash,
    kernel = kernel$hash, initialization = init_id$hash, retained = expected)
  files <- c("identity.rds", "draws.rds", "target.csv", "kernel.csv", "start.csv",
    "functionals.csv", "numerical.csv")
  if (reuse_only) stopifnot(dir.exists(out))
  if (!dir.exists(out)) app_tt500_publish(out, function(tmp) {
    started <- proc.time()[[3L]]
    captured <- app_joint_sw_capture_warnings(function()
      app_joint_normal_final_fit(row, d, vb$packet, init, target, ct))
    fit <- captured$value
    if (row$likelihood_family == "exAL") {
      stopifnot(identical(fit$inference_method_id, ct$exal_method))
    } else if (row$fit_structure == "joint") {
      stopifnot(identical(fit$sigma_update_id, "direct_inverse_gamma_unbounded_v1"))
    }
    draws <- app_joint_article_draw_frame(fit)
    stopifnot(nrow(draws) == expected, all(is.finite(as.matrix(draws[, -1L]))))
    saveRDS(draws, file.path(tmp, "draws.rds"), compress = FALSE)
    saveRDS(identity, file.path(tmp, "identity.rds"))
    app_write_csv(target$fields, file.path(tmp, "target.csv"))
    app_write_csv(kernel$fields, file.path(tmp, "kernel.csv"))
    app_write_csv(init_id$fields, file.path(tmp, "start.csv"))
    fn <- app_joint_regime_diag_fit_functionals(fit, d)
    app_write_csv(fn$draws, file.path(tmp, "functionals.csv"))
    app_write_csv(data.frame(worker = row$worker,
      seconds = proc.time()[[3L]] - started, peak_rss_kib = app_joint_sw_vm_hwm_kib(),
      warnings = paste(unique(captured$warnings), collapse = " | "),
      precision_repair_count = fit$precision_repair_count %||% 0L,
      protected_rows = 0L), file.path(tmp, "numerical.csv"))
  })
  manifest <- app_tt500_packet(out, files)
  stopifnot(identical(readRDS(file.path(out, "identity.rds")), identity))
  list(path = out, identity = identity, manifest = manifest)
}

app_tt500_check_chain_group <- function(chains, model, expected) {
  ids <- lapply(chains, `[[`, "identity")
  field <- function(k) vapply(ids, `[[`, character(1), k)
  rows <- do.call(rbind, lapply(ids, `[[`, "row"))
  stopifnot(nrow(rows) == expected, all(rows$model_id == model),
    identical(sort(rows$chain_id), seq_len(expected)),
    !anyDuplicated(rows$chain_seed), !anyDuplicated(rows$chain_start_seed),
    length(unique(field("initialization"))) == expected,
    all(vapply(c("target", "kernel", "vb_manifest"),
      function(k) length(unique(field(k))) == 1L, logical(1))))
  invisible(rows)
}

app_tt500_chain_draws <- function(chains, model, n, p, seed) {
  rows <- app_tt500_check_chain_group(chains, model, length(chains))
  stopifnot(n %% nrow(rows) == 0L)
  each <- n %/% nrow(rows)
  values <- lapply(order(rows$chain_id), function(j) {
    z <- readRDS(file.path(chains[[j]]$path, "draws.rds"))
    index <- app_joint_qdesn_postscore_even_indices(nrow(z), each)
    beta <- app_joint_recursive_select_block(z, "beta")[index, , drop = FALSE]
    alpha <- app_joint_recursive_select_block(z, "alpha")[index, , drop = FALSE]
    if (startsWith(model, "independent_")) {
      joint <- app_joint_recursive_couple_independent(beta, alpha, p,
        seed + 1009L * rows$chain_id[[j]])
      beta <- joint$beta; alpha <- joint$alpha
    }
    list(beta = beta, alpha = alpha, chain_id = rep(rows$chain_id[[j]], each),
      source_draw_index = index)
  })
  list(beta = do.call(rbind, lapply(values, `[[`, "beta")),
    alpha = do.call(rbind, lapply(values, `[[`, "alpha")),
    chain_id = unlist(lapply(values, `[[`, "chain_id"), use.names = FALSE),
    source_draw_index = unlist(lapply(values, `[[`, "source_draw_index"), use.names = FALSE))
}

app_tt500_score_context <- function(archive, id, design, spec, p) {
  v <- app_tt500_archive_source(archive, id)
  oracle <- if (v$old) v$read("context.rds")$oracle else v$read("oracle_bank.rds")
  reg <- design$dgp_row
  full <- app_joint_qdesn_fixture_from_registry_row(reg)
  full$registry_row <- reg
  stopifnot(all(oracle$diagnostics$status == "pass"))
  list(fixture = full, oracle = oracle,
    design = app_tt500_final_bind_score(full, spec, p, design, oracle), sha = v$sha)
}

app_tt500_score_cell <- function(path, ctx, spec, p, draw, binding, seed, smoke = FALSE) {
  files <- c("binding.rds", "summary.csv", "forecast_actions.rds", "forecast_score_draws.csv",
    "fit_score_draws.csv", "coverage.rds", "skill.csv", "hits.csv", "functionals.rds")
  if (!dir.exists(path)) app_tt500_publish(path, function(tmp) {
    d <- ctx$design; oracle <- ctx$oracle; tau <- p$science$tau; weights <- p$science$weights
    n <- nrow(draw$beta)
    inner <- if (smoke) 2L else p$science$paths_per_draw
    set.seed(seed)
    uniform <- matrix(runif(n * inner * nrow(d$forecast_map)), n * inner)
    reference <- app_joint_review_read(
      "application/config/joint_qdesn_normal_final_mcmc_score_v1.csv")
    report <- as.integer(app_joint_aoa_value(reference, "report_uniform_count"))
    stopifnot(report == 32L)
    nodes <- (seq_len(report) - .5) / report
    pred <- app_joint_qmix_particle_forecast(d, ctx$fixture, spec, draw$beta,
      draw$alpha, uniform, inner, p$science$tail_rule, nodes, p$science$tail_slope_cap_multiplier)
    score <- app_joint_review_score(oracle, pred$canonical_q, tau, weights)
    stopifnot(score$crossings == 0L)
    rows <- app_joint_qmix_posterior_score_draws(pred$posterior_q, oracle, tau, weights)
    rows$chain_id <- draw$chain_id
    rows$source_draw_index <- draw$source_draw_index
    fit <- app_joint_normal_final_fit_draw_metrics(d, draw$beta, draw$alpha, tau)
    fit$chain_id <- draw$chain_id
    fit$source_draw_index <- draw$source_draw_index
    reference <- matrix(rep(stats::quantile(d$y[d$train_local], tau, type = 8),
      each = nrow(d$forecast_map)), nrow(d$forecast_map))
    baseline <- app_joint_review_score(oracle, reference, tau, weights)
    lower <- app_joint_review_score(oracle, oracle$true_q, tau, weights)
    skills <- app_joint_review_skill(score, baseline, lower, d$forecast_map$horizon, tau, weights)
    skills$baseline <- "common_last_500_type8"
    hits <- app_joint_mq_hit_calibration(d$forecast_map, oracle$observed_y,
      oracle$sorted_response, pred$canonical_q, tau, weights)
    coverage_ct <- app_joint_fc_read_contract(
      "application/config/joint_qdesn_functional_coverage_v1.csv")
    tr <- d$train_local
    fitted <- app_joint_fc_fit_actions(d$Z[tr, , drop = FALSE], draw$beta, draw$alpha, tau)
    labels <- data.frame(model_id = binding$model, inference_method = binding$inference,
      scenario_id = d$scenario_id, model_class = if (startsWith(binding$model, "joint_"))
        "multi_quantile" else "single_quantile")
    coverage <- app_joint_fc_evaluate_cell(fitted, pred$posterior_q,
      d$true_q[tr, , drop = FALSE], oracle$true_q, tau, weights,
      d$row_meta[tr, , drop = FALSE], d$forecast_map, labels, coverage_ct)
    policy <- "posterior_predictive_mixture"
    diag <- if (!smoke && binding$inference == "mcmc") {
      list(q = app_joint_qmixpc_functional_diagnostics(pred$posterior_q, draw$chain_id,
        tau, policy), score = app_joint_exqdesn_modern_diagnostics(do.call(cbind,
        split(rows$origin_marginal_dgp_integrated_acrps, rows$chain_id))))
    } else NULL
    summary <- cbind(labels, canonical_acrps = score$acrps,
      canonical_realized_acrps = score$realized_acrps, quantile_rmse = score$rmse,
      raw_fit_crossings_mean = mean(fit$fit_raw_crossing_pairs),
      contract_fit_crossings_max = max(fit$fit_contract_crossing_pairs),
      contract_forecast_crossings = score$crossings,
      raw_forecast_crossings_available = FALSE,
      app_joint_qmixpc_score_summary(rows, policy), pred$diagnostics)
    actions <- list(canonical = pred$canonical_q, posterior = pred$posterior_q,
      map = d$forecast_map, tau = tau, truth = oracle$true_q)
    saveRDS(actions, file.path(tmp, "forecast_actions.rds"))
    saveRDS(coverage, file.path(tmp, "coverage.rds"))
    saveRDS(list(fit = ctx$fit_diagnostics, forecast = diag), file.path(tmp, "functionals.rds"))
    saveRDS(binding, file.path(tmp, "binding.rds"))
    for (k in c("summary", "forecast_score_draws", "fit_score_draws", "skill", "hits")) {
      value <- switch(k, summary = summary, forecast_score_draws = rows,
        fit_score_draws = fit, skill = skills, hits = hits)
      app_write_csv(value, file.path(tmp, paste0(k, ".csv")))
    }
  })
  fingerprint <- app_tt500_packet(path, files)
  stopifnot(identical(readRDS(file.path(path, "binding.rds")), binding))
  fingerprint
}
