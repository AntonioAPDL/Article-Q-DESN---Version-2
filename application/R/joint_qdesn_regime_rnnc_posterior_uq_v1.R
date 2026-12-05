app_rnnc_uq_contract <- function() {
  list(
    version = "joint_qdesn_regime_rnnc_posterior_uq_v1",
    source_branch =
      "work/joint-qdesn-regime-rnnc-winner-final-comparison-v1-20261204",
    source_head = "50d9f2eae0304b28780102061e4db780e47f93c5",
    source_manifest_sha256 =
      "e179c257f27242b91146d1f54a2cb0f7334355da078cca80a64d440257728ed8",
    source_score_sha256 =
      "2838008be875c39036da9b58fb66b0241a128add4e57b984a80bef8e4cb51659",
    source_spec_sha256 =
      "c008c8ffb50e0ae0d6b8d0e2c6edde3a95d124d8f9b262afd8fc23626d95979a",
    source_actions_sha256 =
      "a317fd303055b4c6aee15e9f7df9c5bd3a38afe7b8719ef27b79d550de971192",
    selected_id = "rnnc_sf_13__cal_07",
    members = 100L,
    fit_workers = 10L,
    posterior_draws = 100L,
    uq_workers = 20L,
    inner_paths_per_member = 2L,
    lambda_draws = 1000L,
    lambda_warmup = 1000L,
    tau = c(.05, .10, .25, .50, .75, .90, .95),
    weights = c(.025, .100, .200, .250, .200, .100, .025),
    context_rows = 500L,
    fit_rows = 1300L,
    evaluation_rows = 990L,
    origins = 33L,
    horizon = 30L,
    posterior_interval = c(.025, .975),
    action_quantile_type = 1L,
    draw_index_seed = 202612650L,
    innovation_seed = 202612750L
  )
}

app_rnnc_uq_source_files <- function(source_runtime) {
  c(
    final_manifest = file.path(source_runtime, "final_manifest.csv"),
    final_score = file.path(source_runtime, "final_score_summary.csv"),
    selected_spec = file.path(source_runtime, "selected_rnnc_spec.csv"),
    final_actions = file.path(source_runtime, "final_quantile_actions.rds")
  )
}

app_rnnc_uq_with_seed <- function(seed, code) {
  old_exists <- exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
  if (old_exists) old <- get(".Random.seed", envir = .GlobalEnv)
  on.exit({
    if (old_exists) {
      assign(".Random.seed", old, envir = .GlobalEnv)
    } else if (exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)) {
      rm(".Random.seed", envir = .GlobalEnv)
    }
  }, add = TRUE)
  set.seed(as.integer(seed))
  force(code)
}

app_rnnc_uq_verify_source <- function(source_root, source_runtime) {
  contract <- app_rnnc_uq_contract()
  root <- app_rnnc_verify_git_source(source_root, contract$source_branch,
    contract$source_head, "Frozen RNNC winner comparison source")
  source_runtime <- normalizePath(source_runtime, mustWork = TRUE)
  files <- app_rnnc_uq_source_files(source_runtime)
  expected <- c(contract$source_manifest_sha256, contract$source_score_sha256,
    contract$source_spec_sha256, contract$source_actions_sha256)
  observed <- vapply(files, app_rnnc_sha256, character(1L))
  app_rnnc_fc_require(identical(unname(observed), unname(expected)),
    "Frozen RNNC winner artifacts changed.")
  manifest <- app_rnnc_read_csv(files[["final_manifest"]])
  paths <- file.path(source_runtime, manifest$relative_path)
  app_rnnc_fc_require(all(file.exists(paths)) &&
    all(file.info(paths)$size == manifest$size_bytes) &&
    all(vapply(paths, app_rnnc_sha256, character(1L)) == manifest$sha256),
    "Frozen RNNC winner manifest failed.")
  plan <- app_rnnc_read_csv(app_rnnc_verify_plan(source_runtime, "final_plan"))
  app_rnnc_fc_require(nrow(plan) == contract$fit_workers,
    "Frozen RNNC winner plan has the wrong worker count.")
  for (worker_id in plan$worker_id) {
    directory <- app_rnnc_fc_worker_directory(source_runtime, worker_id)
    app_rnnc_fc_require(file.exists(file.path(directory, "DONE")),
      paste("Frozen RNNC winner worker is incomplete:", worker_id))
    app_rnnc_verify_artifact_manifest(directory)
  }
  state <- app_rnnc_read_csv(file.path(source_runtime, "workflow_state.csv"))
  spec <- app_rnnc_read_csv(files[["selected_spec"]])
  app_rnnc_fc_require(state$status[[1L]] == "COMPLETE_REVIEW_ONLY" &&
    nrow(spec) == 1L && spec$configuration_id[[1L]] == contract$selected_id,
    "Frozen RNNC winner state/specification is incompatible.")
  list(root = root, runtime = source_runtime, files = files, spec = spec,
    metadata = readRDS(file.path(source_runtime, "runtime_metadata.rds")))
}

app_rnnc_uq_prepare <- function(source_root, source_runtime, runtime_root,
                                control_root) {
  contract <- app_rnnc_uq_contract()
  app_rnnc_fc_require(!file.exists(runtime_root),
    paste("Runtime already exists:", runtime_root))
  source <- app_rnnc_uq_verify_source(source_root, source_runtime)
  source_metadata <- source$metadata
  app_rnnc_verify_external_source(source_metadata$module_root, control_root)
  final_source <- source_metadata$final_source
  app_rnnc_fc_require(all(file.exists(final_source$path)) &&
    all(vapply(final_source$path, app_rnnc_sha256, character(1L)) ==
      final_source$sha256), "Frozen final inputs changed.")
  dir.create(runtime_root, recursive = TRUE, showWarnings = FALSE)
  source_receipt <- data.frame(
    source_id = names(source$files), path = unname(source$files),
    sha256 = vapply(source$files, app_rnnc_sha256, character(1L)),
    stringsAsFactors = FALSE)
  app_rnnc_write_csv(source_receipt,
    file.path(runtime_root, "source_winner_receipt.csv"))
  app_rnnc_write_csv(final_source,
    file.path(runtime_root, "final_source_receipt.csv"))
  app_rnnc_write_csv(source$spec,
    file.path(runtime_root, "selected_rnnc_spec.csv"))

  members_per_worker <- contract$members %/% contract$fit_workers
  fit_plan <- data.frame(
    worker_id = seq_len(contract$fit_workers),
    first_member = seq.int(1L, contract$members, by = members_per_worker),
    stringsAsFactors = FALSE)
  fit_plan$last_member <- fit_plan$first_member + members_per_worker - 1L
  app_rnnc_freeze_plan(runtime_root, "fit_plan", fit_plan)

  draw_index <- do.call(rbind, lapply(seq_len(contract$members), function(member) {
    indices <- app_rnnc_uq_with_seed(
      contract$draw_index_seed + member * 1009L,
      sample.int(contract$lambda_draws, contract$posterior_draws,
        replace = FALSE))
    data.frame(posterior_draw = seq_len(contract$posterior_draws),
      member_id = member, draw_index = indices, stringsAsFactors = FALSE)
  }))
  draw_index <- draw_index[order(draw_index$posterior_draw,
    draw_index$member_id), , drop = FALSE]
  app_rnnc_freeze_plan(runtime_root, "posterior_draw_index", draw_index)

  draws_per_worker <- contract$posterior_draws %/% contract$uq_workers
  uq_plan <- data.frame(
    worker_id = seq_len(contract$uq_workers),
    first_draw = seq.int(1L, contract$posterior_draws, by = draws_per_worker),
    stringsAsFactors = FALSE)
  uq_plan$last_draw <- uq_plan$first_draw + draws_per_worker - 1L
  app_rnnc_freeze_plan(runtime_root, "uq_plan", uq_plan)
  metadata <- list(
    contract = contract,
    control_root = normalizePath(control_root),
    source_root = source$root,
    source_runtime = source$runtime,
    module_root = normalizePath(source_metadata$module_root),
    final_root = normalizePath(source_metadata$final_root),
    final_source = final_source,
    candidate = source$spec,
    interpretation = paste(
      "Conditional posterior UQ over paired readout lambda/beta draws;",
      "the KDE margin, selected architecture, and 100-member equal-weight",
      "reservoir ensemble are fixed. Two antithetic innovation paths per",
      "member numerically integrate each recursive quantile action."),
    article_promotion_authorized = FALSE)
  app_rnnc_save_rds(metadata, file.path(runtime_root, "runtime_metadata.rds"))
  app_rnnc_write_csv(data.frame(
    status = "PREPARED_NOT_LAUNCHED",
    fit_workers = contract$fit_workers,
    uq_workers = contract$uq_workers,
    posterior_draws = contract$posterior_draws,
    inner_paths_per_member = contract$inner_paths_per_member,
    protected_rows_used_for_selection = 0L,
    article_promotion_authorized = FALSE,
    stringsAsFactors = FALSE), file.path(runtime_root, "workflow_state.csv"))
  data.frame(status = "PREPARED_NOT_LAUNCHED",
    fit_workers = contract$fit_workers, uq_workers = contract$uq_workers,
    posterior_draws = contract$posterior_draws, stringsAsFactors = FALSE)
}

app_rnnc_uq_verify_runtime <- function(runtime_root, control_root) {
  metadata <- readRDS(file.path(runtime_root, "runtime_metadata.rds"))
  contract <- app_rnnc_uq_contract()
  app_rnnc_fc_require(identical(metadata$contract$version, contract$version) &&
    !isTRUE(metadata$article_promotion_authorized),
    "RNNC UQ runtime contract changed.")
  source <- app_rnnc_uq_verify_source(metadata$source_root,
    metadata$source_runtime)
  receipt <- app_rnnc_read_csv(file.path(runtime_root,
    "source_winner_receipt.csv"))
  app_rnnc_fc_require(all(file.exists(receipt$path)) &&
    all(vapply(receipt$path, app_rnnc_sha256, character(1L)) == receipt$sha256),
    "RNNC UQ source receipt failed.")
  app_rnnc_verify_external_source(metadata$module_root, control_root)
  app_rnnc_verify_plan(runtime_root, "fit_plan")
  app_rnnc_verify_plan(runtime_root, "posterior_draw_index")
  app_rnnc_verify_plan(runtime_root, "uq_plan")
  invisible(metadata)
}

app_rnnc_uq_mark_state <- function(runtime_root, status, note = "") {
  metadata <- readRDS(file.path(runtime_root, "runtime_metadata.rds"))
  app_rnnc_write_csv(data.frame(
    recorded_at_utc = format(Sys.time(), tz = "UTC", usetz = TRUE),
    status = as.character(status),
    posterior_draws = metadata$contract$posterior_draws,
    inner_paths_per_member = metadata$contract$inner_paths_per_member,
    article_promotion_authorized = FALSE,
    note = as.character(note),
    stringsAsFactors = FALSE), file.path(runtime_root, "workflow_state.csv"))
  invisible(status)
}

app_rnnc_uq_fit_directory <- function(runtime_root, worker_id) {
  file.path(runtime_root, "fit_workers",
    sprintf("worker_%05d", as.integer(worker_id)))
}

app_rnnc_uq_run_fit_worker <- function(runtime_root, worker_id, control_root) {
  metadata <- app_rnnc_uq_verify_runtime(runtime_root, control_root)
  contract <- metadata$contract
  plan <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root, "fit_plan"))
  row <- plan[plan$worker_id == as.integer(worker_id), , drop = FALSE]
  app_rnnc_fc_require(nrow(row) == 1L, "Unknown RNNC UQ fit worker.")
  directory <- app_rnnc_uq_fit_directory(runtime_root, worker_id)
  if (file.exists(file.path(directory, "DONE"))) {
    app_rnnc_verify_artifact_manifest(directory)
    return(invisible(TRUE))
  }
  app_rnnc_fc_require(!file.exists(directory),
    paste("Partial RNNC UQ fit output exists:", directory))
  app_rnnc_load_external_source(metadata$module_root, control_root)
  design_path <- metadata$final_source$path[
    metadata$final_source$source_id == "final_design"]
  design <- readRDS(design_path)
  app_rnnc_fc_require(length(design$fit_local) == contract$fit_rows,
    "RNNC UQ fit design is incompatible.")
  members <- seq.int(row$first_member, row$last_member)
  candidate <- metadata$candidate
  fits <- lapply(members, function(member) {
    app_rnnc_v2_fit_member(design$y[seq_len(contract$context_rows)],
      design$y[design$fit_local], candidate, contract$lambda_draws,
      contract$lambda_warmup, 202612550L + member * 1009L)
  })
  diagnostics <- do.call(rbind, lapply(seq_along(fits), function(index) {
    cbind(member_id = members[[index]],
      summarize_copula_chain(fits[[index]]$readout))
  }))
  source_worker <- file.path(metadata$source_runtime, "final_workers",
    sprintf("worker_%05d", as.integer(worker_id)))
  source_diagnostics <- app_rnnc_read_csv(file.path(source_worker,
    "lambda_diagnostics.csv"))
  keys <- c("member_id", "parameter")
  merged <- merge(diagnostics, source_diagnostics, by = keys,
    suffixes = c("_refit", "_source"), sort = TRUE)
  numeric_names <- intersect(names(diagnostics)[vapply(diagnostics, is.numeric,
    logical(1L))], names(source_diagnostics))
  numeric_names <- setdiff(numeric_names, "member_id")
  differences <- vapply(numeric_names, function(name) {
    max(abs(merged[[paste0(name, "_refit")]] -
      merged[[paste0(name, "_source")]]), na.rm = TRUE)
  }, numeric(1L))
  reproduction <- data.frame(
    worker_id = as.integer(worker_id),
    rows_compared = nrow(merged),
    maximum_numeric_difference = max(differences, na.rm = TRUE),
    exact_reproduction = max(differences, na.rm = TRUE) <= 1e-12,
    stringsAsFactors = FALSE)
  app_rnnc_fc_require(nrow(merged) == 2L * length(members) &&
    reproduction$exact_reproduction,
    "RNNC posterior refit did not reproduce frozen diagnostics.")
  temporary <- paste0(directory, ".tmp.", Sys.getpid())
  dir.create(temporary, recursive = TRUE)
  app_rnnc_save_rds(list(member_ids = members, fits = fits),
    file.path(temporary, "posterior_fits.rds"))
  app_rnnc_write_csv(diagnostics,
    file.path(temporary, "lambda_diagnostics.csv"))
  app_rnnc_write_csv(reproduction,
    file.path(temporary, "reproduction_audit.csv"))
  manifest <- app_rnnc_artifact_manifest(temporary,
    c("posterior_fits.rds", "lambda_diagnostics.csv",
      "reproduction_audit.csv"))
  app_rnnc_write_csv(manifest,
    file.path(temporary, "artifact_manifest.csv"))
  file.create(file.path(temporary, "DONE"))
  app_rnnc_fc_require(file.rename(temporary, directory),
    "Could not atomically publish RNNC UQ fit worker.")
  invisible(TRUE)
}

app_rnnc_uq_collect_fits <- function(runtime_root) {
  plan <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root, "fit_plan"))
  payloads <- lapply(plan$worker_id, function(worker_id) {
    directory <- app_rnnc_uq_fit_directory(runtime_root, worker_id)
    app_rnnc_fc_require(file.exists(file.path(directory, "DONE")),
      paste("Missing RNNC UQ fit worker", worker_id))
    app_rnnc_verify_artifact_manifest(directory)
    readRDS(file.path(directory, "posterior_fits.rds"))
  })
  ids <- unlist(lapply(payloads, `[[`, "member_ids"), use.names = FALSE)
  fits <- unlist(lapply(payloads, `[[`, "fits"), recursive = FALSE)
  order <- order(ids)
  ids <- ids[order]
  fits <- fits[order]
  app_rnnc_fc_require(identical(ids, seq_len(app_rnnc_uq_contract()$members)) &&
    length(fits) == length(ids), "RNNC UQ fit ensemble is incomplete.")
  fits
}

app_rnnc_uq_antithetic <- function(rows, paths, seed) {
  app_rnnc_fc_require(paths %% 2L == 0L && rows > 0L,
    "Antithetic integration requires a positive row count and even paths.")
  half <- paths %/% 2L
  base <- app_rnnc_uq_with_seed(seed,
    matrix(stats::rnorm(rows * half), nrow = rows, ncol = half))
  cbind(base, -base)
}

app_rnnc_uq_quantiles <- function(particles, tau, type = 1L) {
  app_rnnc_fc_require(is.matrix(particles) && all(is.finite(particles)),
    "RNNC UQ particles are malformed.")
  t(apply(particles, 1L, stats::quantile, probs = tau, names = FALSE,
    type = as.integer(type)))
}

app_rnnc_uq_fit_action <- function(fits, draw_indices, contract) {
  particles <- matrix(NA_real_, contract$fit_rows,
    contract$members * contract$inner_paths_per_member)
  for (member in seq_len(contract$members)) {
    fit <- fits[[member]]
    index <- draw_indices[[member]]
    lambda <- fit$readout$lambda_draws[[index]]
    beta <- fit$readout$beta_draws[index, ]
    features <- fit$training$features
    scale <- 1 / sqrt(1 + lambda * rowSums(features * features))
    mean_z <- scale * drop(features %*% beta)
    innovations <- app_rnnc_uq_antithetic(contract$fit_rows,
      contract$inner_paths_per_member,
      contract$innovation_seed + member * 1009L)
    z <- sweep(innovations, 1L, scale, `*`)
    z <- sweep(z, 1L, mean_z, `+`)
    at <- seq.int((member - 1L) * contract$inner_paths_per_member + 1L,
      member * contract$inner_paths_per_member)
    particles[, at] <- matrix(margin_from_z(fit$margin, as.vector(z)),
      nrow = contract$fit_rows, ncol = contract$inner_paths_per_member)
  }
  app_rnnc_uq_quantiles(particles, contract$tau,
    contract$action_quantile_type)
}

app_rnnc_uq_member_paths <- function(fit, state, lambda, beta, horizon,
                                     paths, seed) {
  state <- .cp_state(fit, state)
  innovations <- t(app_rnnc_uq_antithetic(horizon, paths, seed))
  H <- matrix(state$h, paths, length(state$h), byrow = TRUE)
  history <- matrix(state$z_history, paths, length(state$z_history),
    byrow = TRUE)
  Z <- matrix(NA_real_, paths, horizon)
  reservoir <- fit$reservoir
  for (step in seq_len(horizon)) {
    input <- cbind(1, history[, reservoir$lags, drop = FALSE])
    H <- (1 - reservoir$leak) * H + reservoir$leak *
      tanh(H %*% t(reservoir$W) + input %*% t(reservoir$U))
    features <- cbind(H, H * H)
    scale <- 1 / sqrt(1 + lambda * rowSums(features * features))
    Z[, step] <- scale * (drop(features %*% beta) + innovations[, step])
    history <- cbind(Z[, step], if (ncol(history) > 1L) {
      history[, -ncol(history), drop = FALSE]
    } else matrix(numeric(), paths, 0L))
  }
  matrix(margin_from_z(fit$margin, as.vector(Z)), paths, horizon)
}

app_rnnc_uq_forecast_action <- function(fits, draw_indices, observed_blocks,
                                        contract) {
  states <- lapply(fits, `[[`, "state")
  output <- matrix(NA_real_, contract$evaluation_rows, length(contract$tau))
  lambda <- beta <- vector("list", contract$members)
  for (member in seq_len(contract$members)) {
    index <- draw_indices[[member]]
    lambda[[member]] <- fits[[member]]$readout$lambda_draws[[index]]
    beta[[member]] <- fits[[member]]$readout$beta_draws[index, ]
  }
  for (origin in seq_len(contract$origins)) {
    particles <- matrix(NA_real_,
      contract$members * contract$inner_paths_per_member, contract$horizon)
    for (member in seq_len(contract$members)) {
      at <- seq.int((member - 1L) * contract$inner_paths_per_member + 1L,
        member * contract$inner_paths_per_member)
      particles[at, ] <- app_rnnc_uq_member_paths(fits[[member]],
        states[[member]], lambda[[member]], beta[[member]], contract$horizon,
        contract$inner_paths_per_member,
        contract$innovation_seed + origin * 100003L + member * 1009L)
    }
    rows <- seq.int((origin - 1L) * contract$horizon + 1L,
      origin * contract$horizon)
    output[rows, ] <- app_rnnc_uq_quantiles(t(particles), contract$tau,
      contract$action_quantile_type)
    for (member in seq_len(contract$members)) {
      states[[member]] <- app_rnnc_advance_state(fits[[member]],
        states[[member]], observed_blocks[origin, ])
    }
  }
  output
}

app_rnnc_uq_worker_directory <- function(runtime_root, worker_id) {
  file.path(runtime_root, "uq_workers",
    sprintf("worker_%05d", as.integer(worker_id)))
}

app_rnnc_uq_run_worker <- function(runtime_root, worker_id, control_root) {
  metadata <- app_rnnc_uq_verify_runtime(runtime_root, control_root)
  contract <- metadata$contract
  plan <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root, "uq_plan"))
  row <- plan[plan$worker_id == as.integer(worker_id), , drop = FALSE]
  app_rnnc_fc_require(nrow(row) == 1L, "Unknown RNNC UQ worker.")
  directory <- app_rnnc_uq_worker_directory(runtime_root, worker_id)
  if (file.exists(file.path(directory, "DONE"))) {
    app_rnnc_verify_artifact_manifest(directory)
    return(invisible(TRUE))
  }
  app_rnnc_fc_require(!file.exists(directory),
    paste("Partial RNNC UQ worker output exists:", directory))
  app_rnnc_load_external_source(metadata$module_root, control_root)
  fits <- app_rnnc_uq_collect_fits(runtime_root)
  design <- readRDS(metadata$final_source$path[
    metadata$final_source$source_id == "final_design"])
  observed_blocks <- matrix(design$y[design$score_local],
    nrow = contract$origins, byrow = TRUE)
  draw_plan <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root,
    "posterior_draw_index"))
  draws <- seq.int(row$first_draw, row$last_draw)
  fit_q <- array(NA_real_,
    dim = c(contract$fit_rows, length(contract$tau), length(draws)))
  forecast_q <- array(NA_real_,
    dim = c(contract$evaluation_rows, length(contract$tau), length(draws)))
  elapsed <- numeric(length(draws))
  for (at in seq_along(draws)) {
    started <- proc.time()[[3L]]
    selected <- draw_plan[draw_plan$posterior_draw == draws[[at]], , drop = FALSE]
    selected <- selected[order(selected$member_id), , drop = FALSE]
    app_rnnc_fc_require(identical(selected$member_id,
      seq_len(contract$members)), "Posterior product draw is incomplete.")
    fit_q[, , at] <- app_rnnc_uq_fit_action(fits, selected$draw_index,
      contract)
    forecast_q[, , at] <- app_rnnc_uq_forecast_action(fits,
      selected$draw_index, observed_blocks, contract)
    elapsed[[at]] <- proc.time()[[3L]] - started
  }
  temporary <- paste0(directory, ".tmp.", Sys.getpid())
  dir.create(temporary, recursive = TRUE)
  app_rnnc_save_rds(list(posterior_draws = draws, fit_q = fit_q,
    forecast_q = forecast_q), file.path(temporary, "posterior_actions.rds"))
  app_rnnc_write_csv(data.frame(posterior_draw = draws,
    elapsed_seconds = elapsed,
    fit_crossing_pairs = vapply(seq_along(draws), function(at) {
      app_rnnc_crossings(fit_q[, , at])
    }, integer(1L)),
    forecast_crossing_pairs = vapply(seq_along(draws), function(at) {
      app_rnnc_crossings(forecast_q[, , at])
    }, integer(1L)), stringsAsFactors = FALSE),
    file.path(temporary, "worker_diagnostics.csv"))
  manifest <- app_rnnc_artifact_manifest(temporary,
    c("posterior_actions.rds", "worker_diagnostics.csv"))
  app_rnnc_write_csv(manifest,
    file.path(temporary, "artifact_manifest.csv"))
  file.create(file.path(temporary, "DONE"))
  app_rnnc_fc_require(file.rename(temporary, directory),
    "Could not atomically publish RNNC UQ worker.")
  invisible(TRUE)
}

app_rnnc_uq_collect_actions <- function(runtime_root) {
  contract <- app_rnnc_uq_contract()
  plan <- app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root, "uq_plan"))
  payloads <- lapply(plan$worker_id, function(worker_id) {
    directory <- app_rnnc_uq_worker_directory(runtime_root, worker_id)
    app_rnnc_fc_require(file.exists(file.path(directory, "DONE")),
      paste("Missing RNNC UQ worker", worker_id))
    app_rnnc_verify_artifact_manifest(directory)
    readRDS(file.path(directory, "posterior_actions.rds"))
  })
  draws <- unlist(lapply(payloads, `[[`, "posterior_draws"), use.names = FALSE)
  fit <- array(NA_real_, c(contract$fit_rows, length(contract$tau),
    contract$posterior_draws))
  forecast <- array(NA_real_, c(contract$evaluation_rows, length(contract$tau),
    contract$posterior_draws))
  at <- 0L
  for (payload in payloads) {
    n <- length(payload$posterior_draws)
    indices <- seq.int(at + 1L, at + n)
    fit[, , indices] <- payload$fit_q
    forecast[, , indices] <- payload$forecast_q
    at <- at + n
  }
  order <- order(draws)
  app_rnnc_fc_require(identical(draws[order],
    seq_len(contract$posterior_draws)), "RNNC UQ action draws are incomplete.")
  list(fit = fit[, , order, drop = FALSE],
    forecast = forecast[, , order, drop = FALSE])
}

app_rnnc_uq_score_draws <- function(q, oracle, tau, weights) {
  dimensions <- dim(q)
  draws <- dimensions[[3L]]
  expected <- realized <- matrix(0, draws, length(tau))
  for (k in seq_along(tau)) {
    for (row in seq_len(dimensions[[1L]])) {
      values <- q[row, k, ]
      expected[, k] <- expected[, k] +
        app_joint_recursive_empirical_expected_check(values, tau[[k]],
          oracle$sorted_response[, row], oracle$prefix_response[, row])
      realized[, k] <- realized[, k] +
        app_joint_qdesn_postscore_check_loss(oracle$observed_y[[row]],
          values, tau[[k]])
    }
  }
  expected <- expected / dimensions[[1L]]
  realized <- realized / dimensions[[1L]]
  error <- sweep(q, c(1L, 2L), oracle$true_q, `-`)
  data.frame(
    posterior_draw = seq_len(draws),
    dgp_integrated_acrps = rowSums(sweep(2 * expected, 2L, weights, `*`)),
    realized_acrps = rowSums(sweep(2 * realized, 2L, weights, `*`)),
    oracle_quantile_mae = vapply(seq_len(draws), function(index) {
      mean(abs(error[, , index]))
    }, numeric(1L)),
    oracle_quantile_rmse = vapply(seq_len(draws), function(index) {
      sqrt(mean(error[, , index]^2))
    }, numeric(1L)),
    raw_crossing_pairs = vapply(seq_len(draws), function(index) {
      app_rnnc_crossings(q[, , index])
    }, integer(1L)),
    stringsAsFactors = FALSE,
    check.names = FALSE) |>
    structure(expected_check = expected, realized_check = realized)
}

app_rnnc_uq_fit_score_draws <- function(q, y, truth, tau, weights) {
  draws <- dim(q)[[3L]]
  realized <- matrix(0, draws, length(tau))
  for (k in seq_along(tau)) {
    for (row in seq_len(dim(q)[[1L]])) {
      realized[, k] <- realized[, k] +
        app_joint_qdesn_postscore_check_loss(y[[row]], q[row, k, ], tau[[k]])
    }
  }
  realized <- realized / dim(q)[[1L]]
  error <- sweep(q, c(1L, 2L), truth, `-`)
  data.frame(
    posterior_draw = seq_len(draws),
    realized_acrps = rowSums(sweep(2 * realized, 2L, weights, `*`)),
    oracle_quantile_mae = vapply(seq_len(draws), function(index) {
      mean(abs(error[, , index]))
    }, numeric(1L)),
    oracle_quantile_rmse = vapply(seq_len(draws), function(index) {
      sqrt(mean(error[, , index]^2))
    }, numeric(1L)),
    raw_crossing_pairs = vapply(seq_len(draws), function(index) {
      app_rnnc_crossings(q[, , index])
    }, integer(1L)), stringsAsFactors = FALSE) |>
    structure(realized_check = realized)
}

app_rnnc_uq_summary <- function(values) {
  interval <- stats::quantile(values, c(.025, .975), names = FALSE, type = 7)
  data.frame(mean = mean(values), median = stats::median(values),
    lower_95 = interval[[1L]], upper_95 = interval[[2L]],
    mean_inside_95 = mean(values) >= interval[[1L]] &&
      mean(values) <= interval[[2L]], stringsAsFactors = FALSE)
}

app_rnnc_uq_path_summary <- function(q, tau, scope) {
  rows <- lapply(seq_along(tau), function(k) {
    values <- q[, k, , drop = FALSE]
    dim(values) <- c(dim(q)[[1L]], dim(q)[[3L]])
    intervals <- t(apply(values, 1L, stats::quantile,
      probs = c(.025, .5, .975), names = FALSE, type = 7))
    data.frame(scope = scope, row = seq_len(nrow(values)), tau = tau[[k]],
      mean = rowMeans(values), lower_95 = intervals[, 1L],
      median = intervals[, 2L], upper_95 = intervals[, 3L],
      stringsAsFactors = FALSE)
  })
  do.call(rbind, rows)
}

app_rnnc_uq_mq_score_audit <- function(metadata) {
  root <- dirname(metadata$final_source$path[
    metadata$final_source$source_id == "final_mq_scores"])
  summary <- app_rnnc_read_csv(file.path(root, "final_score_summary.csv"))
  plan <- app_rnnc_read_csv(file.path(root, "score_plan.csv"))
  rows <- summary[summary$inference_method == "mcmc", , drop = FALSE]
  do.call(rbind, lapply(seq_len(nrow(rows)), function(index) {
    worker <- plan$worker_id[plan$inference_method == "mcmc" &
      plan$model_id == rows$model_id[[index]] &
      plan$likelihood_family == rows$likelihood_family[[index]]]
    app_rnnc_fc_require(length(worker) == 1L,
      "Could not match an MQ score worker.")
    draws <- utils::read.csv(gzfile(file.path(root, "score_workers",
      sprintf("worker_%04d", worker), "posterior_score_draws.csv.gz")),
      stringsAsFactors = FALSE, check.names = FALSE)
    one <- app_rnnc_uq_summary(
      draws$origin_marginal_dgp_integrated_acrps)
    cbind(model_id = rows$model_id[[index]],
      fit_structure = rows$fit_structure[[index]],
      likelihood_family = rows$likelihood_family[[index]],
      canonical_action_score =
        rows$canonical_origin_marginal_dgp_integrated_acrps[[index]], one,
      stringsAsFactors = FALSE)
  }))
}

app_rnnc_uq_finalize <- function(runtime_root, control_root) {
  metadata <- app_rnnc_uq_verify_runtime(runtime_root, control_root)
  contract <- metadata$contract
  actions <- app_rnnc_uq_collect_actions(runtime_root)
  design <- readRDS(metadata$final_source$path[
    metadata$final_source$source_id == "final_design"])
  oracle <- readRDS(metadata$final_source$path[
    metadata$final_source$source_id == "final_oracle"])
  source_actions <- readRDS(file.path(metadata$source_runtime,
    "final_quantile_actions.rds"))
  source_scores <- app_rnnc_read_csv(file.path(metadata$source_runtime,
    "final_score_summary.csv"))
  canonical_forecast <- source_actions$forecast_actions$plugin_type1
  canonical_fit <- source_actions$fit_actions$plugin_type1

  forecast_draws <- app_rnnc_uq_score_draws(actions$forecast, oracle,
    contract$tau, contract$weights)
  fit_truth <- design$true_q[design$fit_local, , drop = FALSE]
  fit_y <- design$y[design$fit_local]
  fit_draws <- app_rnnc_uq_fit_score_draws(actions$fit, fit_y, fit_truth,
    contract$tau, contract$weights)
  expected_check <- attr(forecast_draws, "expected_check")
  forecast_realized_check <- attr(forecast_draws, "realized_check")
  fit_realized_check <- attr(fit_draws, "realized_check")

  canonical_forecast_score <- app_joint_recursive_oracle_point_score(oracle,
    canonical_forecast, contract$tau, contract$weights)
  canonical_fit_check <- vapply(seq_along(contract$tau), function(k) {
    mean(app_joint_qdesn_postscore_check_loss(fit_y, canonical_fit[, k],
      contract$tau[[k]]))
  }, numeric(1L))
  canonical_fit_score <- sum(2 * contract$weights * canonical_fit_check)

  score_summary <- do.call(rbind, list(
    cbind(scope = "forecast", metric = "dgp_integrated_acrps",
      canonical_action = canonical_forecast_score$
        origin_marginal_dgp_integrated_acrps,
      app_rnnc_uq_summary(forecast_draws$dgp_integrated_acrps)),
    cbind(scope = "forecast", metric = "realized_acrps",
      canonical_action = canonical_forecast_score$realized_acrps,
      app_rnnc_uq_summary(forecast_draws$realized_acrps)),
    cbind(scope = "forecast", metric = "oracle_quantile_rmse",
      canonical_action = sqrt(mean((canonical_forecast - oracle$true_q)^2)),
      app_rnnc_uq_summary(forecast_draws$oracle_quantile_rmse)),
    cbind(scope = "fit", metric = "realized_acrps",
      canonical_action = canonical_fit_score,
      app_rnnc_uq_summary(fit_draws$realized_acrps)),
    cbind(scope = "fit", metric = "oracle_quantile_rmse",
      canonical_action = sqrt(mean((canonical_fit - fit_truth)^2)),
      app_rnnc_uq_summary(fit_draws$oracle_quantile_rmse))))

  check_summary <- do.call(rbind, lapply(seq_along(contract$tau), function(k) {
    rbind(
      cbind(scope = "forecast", basis = "dgp_expected", tau = contract$tau[[k]],
        canonical_action = canonical_forecast_score$
          expected_check_loss_by_tau[[k]],
        app_rnnc_uq_summary(expected_check[, k])),
      cbind(scope = "forecast", basis = "realized", tau = contract$tau[[k]],
        canonical_action = canonical_forecast_score$
          realized_check_loss_by_tau[[k]],
        app_rnnc_uq_summary(forecast_realized_check[, k])),
      cbind(scope = "fit", basis = "realized", tau = contract$tau[[k]],
        canonical_action = canonical_fit_check[[k]],
        app_rnnc_uq_summary(fit_realized_check[, k])))
  }))
  path_summary <- rbind(
    app_rnnc_uq_path_summary(actions$fit, contract$tau, "fit"),
    app_rnnc_uq_path_summary(actions$forecast, contract$tau, "forecast"))
  mq_audit <- app_rnnc_uq_mq_score_audit(metadata)

  app_rnnc_write_csv(forecast_draws,
    file.path(runtime_root, "posterior_forecast_score_draws.csv"))
  app_rnnc_write_csv(fit_draws,
    file.path(runtime_root, "posterior_fit_score_draws.csv"))
  app_rnnc_write_csv(score_summary,
    file.path(runtime_root, "posterior_score_summary.csv"))
  app_rnnc_write_csv(check_summary,
    file.path(runtime_root, "posterior_check_loss_summary.csv"))
  app_rnnc_write_csv(path_summary,
    file.path(runtime_root, "posterior_quantile_path_summary.csv"))
  app_rnnc_write_csv(mq_audit,
    file.path(runtime_root, "mq_score_mean_interval_audit.csv"))
  app_rnnc_save_rds(list(
    fit_q = actions$fit,
    forecast_q = actions$forecast,
    fit_summary = path_summary[path_summary$scope == "fit", , drop = FALSE],
    forecast_summary = path_summary[path_summary$scope == "forecast", , drop = FALSE],
    canonical_fit = canonical_fit,
    canonical_forecast = canonical_forecast,
    tau = contract$tau,
    interpretation = metadata$interpretation),
    file.path(runtime_root, "posterior_quantile_actions.rds"))
  files <- c("source_winner_receipt.csv", "final_source_receipt.csv",
    "selected_rnnc_spec.csv", "fit_plan.csv", "fit_plan_receipt.csv",
    "posterior_draw_index.csv", "posterior_draw_index_receipt.csv",
    "uq_plan.csv", "uq_plan_receipt.csv",
    "posterior_forecast_score_draws.csv", "posterior_fit_score_draws.csv",
    "posterior_score_summary.csv", "posterior_check_loss_summary.csv",
    "posterior_quantile_path_summary.csv", "mq_score_mean_interval_audit.csv",
    "posterior_quantile_actions.rds")
  app_rnnc_write_csv(app_rnnc_artifact_manifest(runtime_root, files),
    file.path(runtime_root, "final_manifest.csv"))
  app_rnnc_write_csv(data.frame(
    status = "COMPLETE_REVIEW_ONLY",
    posterior_draws = contract$posterior_draws,
    inner_paths_per_member = contract$inner_paths_per_member,
    rnnc_score_mean_inside_95 = score_summary$mean_inside_95[
      score_summary$scope == "forecast" &
        score_summary$metric == "dgp_integrated_acrps"],
    all_mq_score_means_inside_95 = all(mq_audit$mean_inside_95),
    article_promotion_authorized = FALSE,
    stringsAsFactors = FALSE), file.path(runtime_root, "workflow_state.csv"))
  score_summary
}

app_rnnc_uq_status <- function(runtime_root) {
  fit_plan <- app_rnnc_read_csv(file.path(runtime_root, "fit_plan.csv"))
  uq_plan <- app_rnnc_read_csv(file.path(runtime_root, "uq_plan.csv"))
  count <- function(plan, directory_function) {
    directories <- vapply(plan$worker_id, function(worker_id) {
      directory_function(runtime_root, worker_id)
    }, character(1L))
    c(completed = sum(file.exists(file.path(directories, "DONE"))),
      failed = sum(file.exists(file.path(directories, "FAILED"))))
  }
  fit <- count(fit_plan, app_rnnc_uq_fit_directory)
  uq <- count(uq_plan, app_rnnc_uq_worker_directory)
  state <- app_rnnc_read_csv(file.path(runtime_root, "workflow_state.csv"))
  rbind(
    data.frame(stage = "posterior_refit", expected = nrow(fit_plan),
      completed = fit[["completed"]], failed = fit[["failed"]],
      remaining = nrow(fit_plan) - fit[["completed"]],
      workflow_status = state$status[[1L]], stringsAsFactors = FALSE),
    data.frame(stage = "posterior_uq", expected = nrow(uq_plan),
      completed = uq[["completed"]], failed = uq[["failed"]],
      remaining = nrow(uq_plan) - uq[["completed"]],
      workflow_status = state$status[[1L]], stringsAsFactors = FALSE))
}
