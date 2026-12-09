app_joint_exal_diag_require <- function(value, message) {
  if (!isTRUE(value)) stop(message, call. = FALSE)
  invisible(TRUE)
}

app_joint_exal_diag_bool <- function(x) {
  tolower(trimws(as.character(x))) %in% c("true", "t", "1", "yes")
}

app_joint_exal_diag_sha256 <- function(path) {
  app_joint_exal_diag_require(file.exists(path), sprintf("Missing file: %s", path))
  unname(tools::sha256sum(path))
}

app_joint_exal_diag_read_contract <- function(path) {
  x <- utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE)
  app_joint_exal_diag_require(all(c("field", "value", "type") %in% names(x)),
    "Functional-audit contract is malformed.")
  values <- setNames(vector("list", nrow(x)), x$field)
  for (i in seq_len(nrow(x))) {
    values[[x$field[[i]]]] <- switch(x$type[[i]],
      integer = as.integer(x$value[[i]]),
      numeric = as.numeric(x$value[[i]]),
      logical = app_joint_exal_diag_bool(x$value[[i]]),
      as.character(x$value[[i]]))
  }
  values
}

app_joint_exal_diag_read_registry <- function(path, runtime_parent = NULL) {
  registry <- utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE,
    na.strings = character())
  required <- c("packet_id", "scenario_id", "evidence_class",
    "selected_for_scientific_use", "runtime_locator", "runtime_relative",
    "score_summary_relative", "mcmc_plan_relative", "score_plan_relative",
    "score_worker_relative", "worker_width", "score_draw_filename",
    "fit_draw_filename", "path_filename", "posterior_quantile_filename",
    "source_branch", "source_head", "candidate_id", "architecture_sha256",
    "expected_score_sha256", "expected_mcmc_plan_sha256",
    "expected_score_plan_sha256")
  app_joint_exal_diag_require(!length(setdiff(required, names(registry))),
    "Completed-packet registry is missing required columns.")
  runtime_parent <- runtime_parent %||% Sys.getenv("JOINT_QDESN_RUNTIME_PARENT", unset = "")
  if (!nzchar(runtime_parent)) runtime_parent <- dirname(app_path())
  runtime_parent <- normalizePath(runtime_parent, mustWork = TRUE)
  registry$selected_for_scientific_use <- app_joint_exal_diag_bool(
    registry$selected_for_scientific_use)
  registry$worker_width <- as.integer(registry$worker_width)
  registry$runtime_root <- vapply(seq_len(nrow(registry)), function(i) {
    normalizePath(file.path(runtime_parent, registry$runtime_locator[[i]],
      registry$runtime_relative[[i]]), mustWork = TRUE)
  }, character(1L))
  registry
}

app_joint_exal_diag_verify_registry <- function(registry, contract) {
  selected <- registry[registry$selected_for_scientific_use, , drop = FALSE]
  app_joint_exal_diag_require(nrow(selected) == contract$required_completed_scenarios,
    "Registry does not select the required number of completed scenarios.")
  app_joint_exal_diag_require(all(selected$evidence_class == "completed_final"),
    "Scientific selection includes non-final or superseded evidence.")
  app_joint_exal_diag_require(!anyDuplicated(selected$scenario_id),
    "Scientific selection contains duplicate scenarios.")
  app_joint_exal_diag_require(any(registry$evidence_class == "superseded_review_only"),
    "Registry must retain an explicit superseded-review provenance row.")
  rows <- lapply(seq_len(nrow(registry)), function(i) {
    row <- registry[i, , drop = FALSE]
    paths <- c(
      score = file.path(row$runtime_root, row$score_summary_relative),
      mcmc_plan = file.path(row$runtime_root, row$mcmc_plan_relative),
      score_plan = file.path(row$runtime_root, row$score_plan_relative)
    )
    expected <- c(row$expected_score_sha256, row$expected_mcmc_plan_sha256,
      row$expected_score_plan_sha256)
    observed <- vapply(paths, app_joint_exal_diag_sha256, character(1L))
    verified <- tolower(observed) == tolower(expected)
    data.frame(packet_id = row$packet_id, scenario_id = row$scenario_id,
      evidence_class = row$evidence_class,
      selected_for_scientific_use = row$selected_for_scientific_use,
      artifact = names(paths), path = unname(paths), expected_sha256 = expected,
      observed_sha256 = observed, verified = verified, stringsAsFactors = FALSE)
  })
  verification <- app_joint_shared_quantile_bind_diagnostic_rows(rows)
  app_joint_exal_diag_require(nrow(verification) == 3L * nrow(registry) &&
    all(verification$verified), "Frozen completed-packet hashes do not verify.")
  list(registry = selected, verification = verification)
}

app_joint_exal_diag_worker_dir <- function(row, stage, worker_id) {
  relative <- if (identical(stage, "score")) row$score_worker_relative else "mcmc_workers"
  file.path(row$runtime_root, relative,
    sprintf(paste0("worker_%0", as.integer(row$worker_width), "d"),
      as.integer(worker_id)))
}

app_joint_exal_diag_read_csv <- function(path) {
  app_joint_exal_diag_require(file.exists(path), sprintf("Missing CSV input: %s", path))
  if (requireNamespace("data.table", quietly = TRUE)) {
    if (grepl("[.]gz$", path)) {
      return(data.table::fread(cmd = sprintf("gzip -cd %s", shQuote(path)),
        data.table = FALSE, showProgress = FALSE, check.names = FALSE))
    }
    return(data.table::fread(path, data.table = FALSE, showProgress = FALSE,
      check.names = FALSE))
  }
  utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE)
}

app_joint_exal_diag_select_block <- function(draws, prefix) {
  columns <- grep(paste0("^", prefix, "_[0-9]{4}$"), names(draws), value = TRUE)
  columns <- columns[order(as.integer(sub(paste0("^", prefix, "_"), "", columns)))]
  as.matrix(draws[, columns, drop = FALSE])
}

app_joint_exal_diag_score_row <- function(row, model_id) {
  plan <- app_joint_exal_diag_read_csv(file.path(row$runtime_root,
    row$score_plan_relative))
  out <- plan[plan$model_id == model_id & plan$inference_method == "mcmc", , drop = FALSE]
  app_joint_exal_diag_require(nrow(out) == 1L,
    sprintf("Score plan does not uniquely identify %s / %s.", row$scenario_id, model_id))
  out
}

app_joint_exal_diag_read_cell_files <- function(row, model_id, replay_root = NULL) {
  score_row <- app_joint_exal_diag_score_row(row, model_id)
  worker <- app_joint_exal_diag_worker_dir(row, "score", score_row$worker_id[[1L]])
  score <- app_joint_exal_diag_read_csv(file.path(worker, row$score_draw_filename))
  fit <- app_joint_exal_diag_read_csv(file.path(worker, row$fit_draw_filename))
  paths <- app_joint_exal_diag_read_csv(file.path(worker, row$path_filename))
  q_path <- if (nzchar(row$posterior_quantile_filename)) {
    file.path(worker, row$posterior_quantile_filename)
  } else {
    app_joint_exal_diag_require(!is.null(replay_root),
      "A posterior-quantile replay root is required for this packet.")
    file.path(replay_root, paste0(row$scenario_id, "__", model_id,
      "__posterior_quantile_action.rds"))
  }
  app_joint_exal_diag_require(file.exists(q_path),
    sprintf("Missing posterior-quantile action: %s", q_path))
  q <- readRDS(q_path)
  app_joint_exal_diag_require(length(dim(q)) == 3L && dim(q)[[3L]] == nrow(score) &&
    nrow(fit) == nrow(score), "Posterior action and score draw counts disagree.")
  app_joint_exal_diag_require(all(c("chain_id", "source_draw_index") %in% names(score)),
    "Score draws do not retain chain/source identities.")
  list(score_row = score_row, worker = worker, score = score, fit = fit,
    paths = paths, q = q, q_path = q_path)
}

app_joint_exal_diag_path_context <- function(paths, q) {
  tau <- sort(unique(as.numeric(paths$tau)))
  app_joint_exal_diag_require(length(tau) == dim(q)[[2L]],
    "Forecast path tau grid does not match posterior actions.")
  key_columns <- intersect(c("origin_index", "horizon", "full_time_index"), names(paths))
  app_joint_exal_diag_require(length(key_columns) >= 2L,
    "Forecast paths lack stable row identity columns.")
  key <- function(x) do.call(paste, c(x[key_columns], sep = "|"))
  first <- paths[paths$tau == tau[[1L]], , drop = FALSE]
  base_key <- key(first)
  app_joint_exal_diag_require(length(base_key) == dim(q)[[1L]] && !anyDuplicated(base_key),
    "Forecast path rows do not match posterior action rows.")
  truth <- observed <- matrix(NA_real_, nrow = length(base_key), ncol = length(tau))
  for (k in seq_along(tau)) {
    block <- paths[paths$tau == tau[[k]], , drop = FALSE]
    index <- match(base_key, key(block))
    app_joint_exal_diag_require(!anyNA(index), "Forecast tau blocks are not row-aligned.")
    truth[, k] <- block$qtrue[index]
    observed[, k] <- block$observed_y[index]
  }
  list(tau = tau, row_meta = first[, key_columns, drop = FALSE], truth = truth,
    observed = observed[, 1L])
}

app_joint_exal_diag_design <- function(row) {
  design_path <- file.path(row$runtime_root, "design.rds")
  if (file.exists(design_path)) return(readRDS(design_path))
  context_path <- file.path(row$runtime_root, "context.rds")
  app_joint_exal_diag_require(file.exists(context_path),
    sprintf("No final design/context found for %s.", row$scenario_id))
  readRDS(context_path)$design
}

app_joint_exal_diag_selected_parameters <- function(row, model_id, score, score_row) {
  plan <- app_joint_exal_diag_read_csv(file.path(row$runtime_root,
    row$mcmc_plan_relative))
  jobs <- plan[plan$model_id == model_id, , drop = FALSE]
  jobs <- jobs[order(jobs$chain_id), , drop = FALSE]
  chains <- sort(unique(as.integer(score$chain_id)))
  app_joint_exal_diag_require(nrow(jobs) == length(chains) &&
    identical(as.integer(jobs$chain_id), chains),
    "MCMC plan and score-draw chains disagree.")
  blocks <- vector("list", nrow(jobs))
  raw_scalars <- vector("list", nrow(jobs))
  for (i in seq_len(nrow(jobs))) {
    worker <- app_joint_exal_diag_worker_dir(row, "mcmc", jobs$worker_id[[i]])
    draws <- app_joint_exal_diag_read_csv(file.path(worker, "posterior_draws.csv.gz"))
    score_block <- score[score$chain_id == jobs$chain_id[[i]], , drop = FALSE]
    selected <- as.integer(score_block$source_draw_index)
    app_joint_exal_diag_require(all(selected >= 1L & selected <= nrow(draws)),
      "Score source-draw indices exceed retained MCMC draws.")
    beta_all <- app_joint_exal_diag_select_block(draws, "beta")
    alpha_all <- app_joint_exal_diag_select_block(draws, "alpha")
    sigma_all <- app_joint_exal_diag_select_block(draws, "sigma")
    gamma_all <- app_joint_exal_diag_select_block(draws, "gamma")
    app_joint_exal_diag_require(ncol(alpha_all) > 0L &&
      ncol(sigma_all) == ncol(alpha_all) &&
      (ncol(gamma_all) == 0L || ncol(gamma_all) == ncol(alpha_all)),
      "MCMC coefficient/scale blocks are malformed.")
    beta <- beta_all[selected, , drop = FALSE]
    alpha <- alpha_all[selected, , drop = FALSE]
    sigma <- sigma_all[selected, , drop = FALSE]
    gamma <- if (ncol(gamma_all)) gamma_all[selected, , drop = FALSE] else
      matrix(NA_real_, nrow = length(selected), ncol = ncol(alpha))
    K <- ncol(alpha)
    p <- ncol(beta) / K
    app_joint_exal_diag_require(p == as.integer(p), "MCMC beta block is not K by p.")
    if (startsWith(model_id, "independent_")) {
      product_seed <- as.integer(score_row$product_seed[[1L]] + 1009L * i)
      for (k in seq_len(K)) {
        set.seed(as.integer((product_seed + 7919L * k) %% .Machine$integer.max))
        index <- sample.int(nrow(beta))
        columns <- ((k - 1L) * p + 1L):(k * p)
        beta[, columns] <- beta[index, columns, drop = FALSE]
        alpha[, k] <- alpha[index, k]
        sigma[, k] <- sigma[index, k]
        if (ncol(gamma_all)) gamma[, k] <- gamma[index, k]
      }
    }
    beta_norm <- vapply(seq_len(K), function(k) {
      columns <- ((k - 1L) * p + 1L):(k * p)
      sqrt(rowSums(beta[, columns, drop = FALSE]^2))
    }, numeric(nrow(beta)))
    blocks[[i]] <- list(beta = beta, alpha = alpha, sigma = sigma, gamma = gamma,
      beta_norm = beta_norm, chain_id = rep(jobs$chain_id[[i]], nrow(beta)),
      source_draw_index = selected)
    raw_scalars[[i]] <- list(gamma = gamma_all, sigma = sigma_all,
      chain_id = jobs$chain_id[[i]])
  }
  out <- list(
    beta = do.call(rbind, lapply(blocks, `[[`, "beta")),
    alpha = do.call(rbind, lapply(blocks, `[[`, "alpha")),
    sigma = do.call(rbind, lapply(blocks, `[[`, "sigma")),
    gamma = do.call(rbind, lapply(blocks, `[[`, "gamma")),
    beta_norm = do.call(rbind, lapply(blocks, `[[`, "beta_norm")),
    chain_id = unlist(lapply(blocks, `[[`, "chain_id"), use.names = FALSE),
    source_draw_index = unlist(lapply(blocks, `[[`, "source_draw_index"),
      use.names = FALSE), raw_scalars = raw_scalars)
  app_joint_exal_diag_require(identical(as.integer(out$chain_id), as.integer(score$chain_id)) &&
    identical(as.integer(out$source_draw_index), as.integer(score$source_draw_index)),
    "Reconstructed MCMC parameters do not align with score draws.")
  out
}

app_joint_exal_diag_fit_functionals <- function(design, parameters, tau) {
  train <- design$train_local %||% design$fit_local
  Z <- design$Z[train, , drop = FALSE]
  truth <- design$true_q[train, match(tau, design$tau), drop = FALSE]
  K <- length(tau)
  p <- ncol(Z)
  n <- nrow(parameters$beta)
  rmse <- mae <- matrix(NA_real_, nrow = n, ncol = K)
  mean_q <- matrix(NA_real_, nrow = n, ncol = K)
  window_size <- min(40L, nrow(Z))
  starts <- unique(pmax(1L, pmin(nrow(Z) - window_size + 1L,
    c(1L, floor((nrow(Z) - window_size) / 2L) + 1L,
      nrow(Z) - window_size + 1L))))
  selected_rows <- unique(unlist(lapply(starts,
    function(start) seq.int(start, min(nrow(Z), start + window_size - 1L)))))
  window_label <- rep(c("Early fit", "Middle fit", "Late fit")[seq_along(starts)],
    each = window_size)[seq_along(selected_rows)]
  path <- array(NA_real_, dim = c(length(selected_rows), K, n))
  raw <- array(NA_real_, dim = c(nrow(Z), K, n))
  for (k in seq_len(K)) {
    columns <- ((k - 1L) * p + 1L):(k * p)
    raw[, k, ] <- Z %*% t(parameters$beta[, columns, drop = FALSE]) +
      matrix(parameters$alpha[, k], nrow = nrow(Z), ncol = n, byrow = TRUE)
  }
  for (s in seq_len(n)) {
    q <- raw[, , s]
    crossing <- rowSums(q[, -1L, drop = FALSE] < q[, -K, drop = FALSE]) > 0L
    if (any(crossing)) {
      q[crossing, ] <- t(apply(q[crossing, , drop = FALSE], 1L,
        function(value) app_isotonic_quantiles(tau, value)))
    }
    error <- q - truth
    rmse[s, ] <- sqrt(colMeans(error^2))
    mae[s, ] <- colMeans(abs(error))
    mean_q[s, ] <- colMeans(q)
    path[, , s] <- q[selected_rows, , drop = FALSE]
  }
  list(rmse = rmse, mae = mae, mean_q = mean_q, path = path,
    path_rows = selected_rows, path_window = window_label,
    truth = truth[selected_rows, , drop = FALSE])
}

app_joint_exal_diag_forecast_functionals <- function(q, context) {
  K <- length(context$tau)
  n <- dim(q)[[3L]]
  rmse <- check <- mean_q <- matrix(NA_real_, nrow = n, ncol = K)
  for (s in seq_len(n)) {
    error <- q[, , s] - context$truth
    rmse[s, ] <- sqrt(colMeans(error^2))
    mean_q[s, ] <- colMeans(q[, , s])
    for (k in seq_len(K)) {
      residual <- context$observed - q[, k, s]
      check[s, k] <- mean(residual * (context$tau[[k]] - (residual < 0)))
    }
  }
  list(rmse = rmse, check = check, mean_q = mean_q)
}

app_joint_exal_diag_interval_width <- function(q, index) {
  if (length(index) < 3L) return(NA_real_)
  values <- apply(q[, , index, drop = FALSE], c(1L, 2L), stats::quantile,
    probs = c(.025, .975), names = FALSE, type = 8)
  mean(values[2L, , ] - values[1L, , ])
}

app_joint_exal_diag_chain_summary <- function(cell, fit_fun, forecast_fun) {
  chains <- sort(unique(cell$score$chain_id))
  rows <- lapply(chains, function(chain) {
    index <- which(cell$score$chain_id == chain)
    score_value <- cell$score$origin_marginal_dgp_integrated_acrps[index]
    data.frame(chain_id = chain, draws = length(index),
      score_mean = mean(score_value),
      score_lower = stats::quantile(score_value, .025, names = FALSE, type = 8),
      score_upper = stats::quantile(score_value, .975, names = FALSE, type = 8),
      fit_rmse_mean = mean(fit_fun$rmse[index, , drop = FALSE]),
      forecast_rmse_mean = mean(forecast_fun$rmse[index, , drop = FALSE]),
      realized_check_loss_mean = mean(forecast_fun$check[index, , drop = FALSE]),
      forecast_interval_width = app_joint_exal_diag_interval_width(cell$q, index),
      stringsAsFactors = FALSE)
  })
  app_joint_shared_quantile_bind_diagnostic_rows(rows)
}

app_joint_exal_diag_split_half <- function(cell, fit_fun, forecast_fun) {
  chains <- sort(unique(cell$score$chain_id))
  summaries <- comparisons <- list()
  at <- 0L
  for (chain in chains) {
    index <- which(cell$score$chain_id == chain)
    index <- index[order(cell$score$source_draw_index[index])]
    half <- floor(length(index) / 2L)
    groups <- list(early = index[seq_len(half)],
      late = index[seq.int(length(index) - half + 1L, length(index))])
    values <- lapply(names(groups), function(name) {
      use <- groups[[name]]
      data.frame(chain_id = chain, half = name, draws = length(use),
        score_mean = mean(cell$score$origin_marginal_dgp_integrated_acrps[use]),
        fit_rmse_mean = mean(fit_fun$rmse[use, , drop = FALSE]),
        forecast_rmse_mean = mean(forecast_fun$rmse[use, , drop = FALSE]),
        realized_check_loss_mean = mean(forecast_fun$check[use, , drop = FALSE]),
        posterior_q_mean = mean(cell$q[, , use, drop = FALSE]),
        stringsAsFactors = FALSE)
    })
    at <- at + 1L
    summaries[[at]] <- do.call(rbind, values)
    early <- groups$early; late <- groups$late
    q_early <- apply(cell$q[, , early, drop = FALSE], c(1L, 2L), mean)
    q_late <- apply(cell$q[, , late, drop = FALSE], c(1L, 2L), mean)
    scale <- stats::sd(as.numeric(apply(cell$q, c(1L, 2L), mean)))
    comparisons[[at]] <- data.frame(chain_id = chain,
      score_relative_shift = abs(values[[2L]]$score_mean - values[[1L]]$score_mean) /
        max(abs(mean(c(values[[1L]]$score_mean, values[[2L]]$score_mean))), 1e-12),
      fit_relative_shift = abs(values[[2L]]$fit_rmse_mean - values[[1L]]$fit_rmse_mean) /
        max(abs(mean(c(values[[1L]]$fit_rmse_mean, values[[2L]]$fit_rmse_mean))), 1e-12),
      forecast_relative_shift = abs(values[[2L]]$forecast_rmse_mean -
        values[[1L]]$forecast_rmse_mean) /
        max(abs(mean(c(values[[1L]]$forecast_rmse_mean,
          values[[2L]]$forecast_rmse_mean))), 1e-12),
      path_scaled_rmse = sqrt(mean((q_late - q_early)^2)) / max(scale, 1e-12),
      stringsAsFactors = FALSE)
  }
  list(summary = app_joint_shared_quantile_bind_diagnostic_rows(summaries),
    comparison = app_joint_shared_quantile_bind_diagnostic_rows(comparisons))
}

app_joint_exal_diag_leave_one_chain_out <- function(cell, fit_fun, forecast_fun) {
  chains <- sort(unique(cell$score$chain_id))
  all_score <- mean(cell$score$origin_marginal_dgp_integrated_acrps)
  all_fit <- mean(fit_fun$rmse)
  all_forecast <- mean(forecast_fun$rmse)
  all_q <- apply(cell$q, c(1L, 2L), mean)
  scale <- stats::sd(as.numeric(all_q))
  rows <- lapply(chains, function(chain) {
    keep <- which(cell$score$chain_id != chain)
    q_loo <- apply(cell$q[, , keep, drop = FALSE], c(1L, 2L), mean)
    loo_score <- mean(cell$score$origin_marginal_dgp_integrated_acrps[keep])
    loo_fit <- mean(fit_fun$rmse[keep, , drop = FALSE])
    loo_forecast <- mean(forecast_fun$rmse[keep, , drop = FALSE])
    data.frame(omitted_chain_id = chain,
      score_all = all_score, score_loo = loo_score,
      score_relative_shift = abs(loo_score - all_score) / max(abs(all_score), 1e-12),
      fit_all = all_fit, fit_loo = loo_fit,
      fit_relative_shift = abs(loo_fit - all_fit) / max(abs(all_fit), 1e-12),
      forecast_all = all_forecast, forecast_loo = loo_forecast,
      forecast_relative_shift = abs(loo_forecast - all_forecast) /
        max(abs(all_forecast), 1e-12),
      path_rmse = sqrt(mean((q_loo - all_q)^2)),
      path_scaled_rmse = sqrt(mean((q_loo - all_q)^2)) / max(scale, 1e-12),
      stringsAsFactors = FALSE)
  })
  app_joint_shared_quantile_bind_diagnostic_rows(rows)
}

app_joint_exal_diag_safe_cor <- function(x, y) {
  if (length(x) != length(y) || length(x) < 3L || stats::sd(x) == 0 ||
      stats::sd(y) == 0) return(NA_real_)
  suppressWarnings(stats::cor(x, y, use = "complete.obs"))
}

app_joint_exal_diag_dependence <- function(cell, parameters, fit_fun, forecast_fun,
    tau) {
  score <- cell$score$origin_marginal_dgp_integrated_acrps
  rows <- lapply(seq_along(tau), function(k) {
    path_cor <- apply(cell$q[, k, , drop = FALSE][, 1L, ], 1L,
      function(value) app_joint_exal_diag_safe_cor(parameters$gamma[, k], value))
    data.frame(tau = tau[[k]],
      gamma_sigma_correlation = app_joint_exal_diag_safe_cor(
        parameters$gamma[, k], parameters$sigma[, k]),
      gamma_beta_norm_correlation = app_joint_exal_diag_safe_cor(
        parameters$gamma[, k], parameters$beta_norm[, k]),
      gamma_fit_quantile_mean_correlation = app_joint_exal_diag_safe_cor(
        parameters$gamma[, k], fit_fun$mean_q[, k]),
      gamma_forecast_quantile_mean_correlation = app_joint_exal_diag_safe_cor(
        parameters$gamma[, k], forecast_fun$mean_q[, k]),
      gamma_score_correlation = app_joint_exal_diag_safe_cor(
        parameters$gamma[, k], score),
      gamma_fit_rmse_correlation = app_joint_exal_diag_safe_cor(
        parameters$gamma[, k], fit_fun$rmse[, k]),
      gamma_forecast_path_median_abs_correlation = stats::median(abs(path_cor),
        na.rm = TRUE),
      gamma_forecast_path_max_abs_correlation = max(abs(path_cor), na.rm = TRUE),
      stringsAsFactors = FALSE)
  })
  app_joint_shared_quantile_bind_diagnostic_rows(rows)
}

app_joint_exal_diag_fast_ess <- function(draw_matrix) {
  draw_matrix <- as.matrix(draw_matrix)
  n <- nrow(draw_matrix); m <- ncol(draw_matrix)
  if (n < 4L || m < 2L || any(!is.finite(draw_matrix))) return(NA_real_)
  chain_var <- apply(draw_matrix, 2L, stats::var)
  W <- mean(chain_var)
  B <- n * stats::var(colMeans(draw_matrix))
  var_plus <- (n - 1) / n * W + B / n
  if (!is.finite(var_plus) || var_plus <= 0) return(NA_real_)
  autocov <- vapply(seq_len(m), function(chain) {
    as.numeric(stats::acf(draw_matrix[, chain], lag.max = n - 1L,
      type = "covariance", plot = FALSE, demean = TRUE)$acf)
  }, numeric(n))
  rho <- 1 - (W - rowMeans(autocov)) / var_plus
  rho[[1L]] <- 1
  pairs <- rho[seq.int(1L, n - 1L, by = 2L)] +
    rho[seq.int(2L, n, by = 2L)]
  nonpositive <- which(!is.finite(pairs) | pairs <= 0)
  if (length(nonpositive)) pairs <- pairs[seq_len(nonpositive[[1L]] - 1L)]
  if (!length(pairs)) return(min(n * m, max(1, n * m / 2)))
  pairs <- cummin(pairs)
  tau_hat <- -1 + 2 * sum(pairs)
  if (!is.finite(tau_hat) || tau_hat <= 0) return(as.numeric(n * m))
  min(as.numeric(n * m), max(1, n * m / tau_hat))
}

app_joint_exal_diag_fast_modern_diagnostics <- function(draw_matrix) {
  raw <- as.matrix(draw_matrix)
  split <- app_joint_exqdesn_split_chains(raw)
  if (!length(split)) return(app_joint_exqdesn_modern_diagnostics(raw))
  ranked <- app_joint_exqdesn_rank_normalize(split)
  folded <- app_joint_exqdesn_rank_normalize(abs(split - stats::median(split)))
  q <- stats::quantile(split, c(.05, .95), names = FALSE, type = 8)
  bulk <- app_joint_exal_diag_fast_ess(ranked)
  tail <- min(app_joint_exal_diag_fast_ess(1 * (split <= q[[1L]])),
    app_joint_exal_diag_fast_ess(1 * (split <= q[[2L]])), na.rm = TRUE)
  if (!is.finite(tail)) tail <- NA_real_
  data.frame(rank_rhat = app_joint_exqdesn_classic_rhat(ranked),
    folded_rhat = app_joint_exqdesn_classic_rhat(folded), bulk_ess = bulk,
    tail_ess = tail, mcse_mean = if (is.finite(bulk) && bulk > 0)
      stats::sd(as.numeric(raw)) / sqrt(bulk) else NA_real_,
    n_chains = ncol(raw), n_draws_per_chain = nrow(raw), stringsAsFactors = FALSE)
}

app_joint_exal_diag_scalar_diagnostics <- function(parameters, tau) {
  chains <- parameters$raw_scalars
  rows <- list(); at <- 0L
  for (parameter in c("gamma", "sigma")) {
    for (k in seq_along(tau)) {
      matrix <- do.call(cbind, lapply(chains, function(x) x[[parameter]][, k]))
      diagnostic <- app_joint_exal_diag_fast_modern_diagnostics(matrix)
      acf1 <- vapply(seq_len(ncol(matrix)), function(chain) {
        value <- stats::acf(matrix[, chain], lag.max = 1L, plot = FALSE)$acf
        if (length(value) >= 2L) as.numeric(value[[2L]]) else NA_real_
      }, numeric(1L))
      at <- at + 1L
      rows[[at]] <- cbind(data.frame(parameter = parameter, tau = tau[[k]],
        max_lag1_autocorrelation = max(acf1, na.rm = TRUE), stringsAsFactors = FALSE),
        diagnostic)
    }
  }
  app_joint_shared_quantile_bind_diagnostic_rows(rows)
}

app_joint_exal_diag_cell_gate <- function(summary_row, loo, split, scalar, contract) {
  max_loo_score <- max(loo$score_relative_shift)
  max_loo_fit <- max(loo$fit_relative_shift)
  max_loo_path <- max(loo$path_scaled_rmse)
  max_split <- max(c(split$score_relative_shift, split$fit_relative_shift,
    split$forecast_relative_shift, split$path_scaled_rmse), na.rm = TRUE)
  functional_rhat <- max(c(as.numeric(summary_row$score_rank_rhat),
    as.numeric(summary_row$quantile_functional_max_rhat)), na.rm = TRUE)
  scalar_rhat <- max(c(scalar$rank_rhat, scalar$folded_rhat), na.rm = TRUE)
  scalar_ess <- min(c(scalar$bulk_ess, scalar$tail_ess), na.rm = TRUE)
  fail <- c(
    score = max_loo_score > contract$score_fail_relative_shift,
    fit = max_loo_fit > contract$fit_fail_relative_shift,
    path = max_loo_path > contract$path_fail_scaled_rmse,
    rhat = functional_rhat > contract$functional_rhat_fail,
    crossings = as.numeric(summary_row$canonical_contract_crossing_pairs) != 0)
  review <- c(
    score = max_loo_score > contract$score_review_relative_shift,
    fit = max_loo_fit > contract$fit_review_relative_shift,
    path = max_loo_path > contract$path_review_scaled_rmse,
    split = max_split > contract$split_review_relative_shift,
    rhat = functional_rhat > contract$functional_rhat_review,
    scalar = scalar_rhat > contract$scalar_rhat_review ||
      scalar_ess < contract$scalar_ess_review)
  status <- if (any(fail)) "fail" else if (any(review)) "review" else "pass"
  functional_review <- any(review[names(review) != "scalar"])
  scalar_review <- isTRUE(review[["scalar"]])
  data.frame(status = status,
    functional_failure = any(fail), functional_review = functional_review,
    scalar_review = scalar_review, any_review = any(review),
    failure_reasons = paste(names(fail)[fail], collapse = ";"),
    review_reasons = paste(names(review)[review], collapse = ";"),
    max_loo_score_relative_shift = max_loo_score,
    max_loo_fit_relative_shift = max_loo_fit,
    max_loo_path_scaled_rmse = max_loo_path,
    max_split_functional_shift = max_split,
    max_functional_rhat = functional_rhat,
    max_scalar_rhat = scalar_rhat,
    min_scalar_ess = scalar_ess,
    contract_crossing_pairs = as.numeric(summary_row$canonical_contract_crossing_pairs),
    continuation_authorized = any(fail), stringsAsFactors = FALSE)
}

app_joint_exal_diag_audit_cell <- function(row, model_id, contract, replay_root) {
  cell <- app_joint_exal_diag_read_cell_files(row, model_id, replay_root)
  context <- app_joint_exal_diag_path_context(cell$paths, cell$q)
  parameters <- app_joint_exal_diag_selected_parameters(row, model_id, cell$score,
    cell$score_row)
  design <- app_joint_exal_diag_design(row)
  fit_fun <- app_joint_exal_diag_fit_functionals(design, parameters, context$tau)
  forecast_fun <- app_joint_exal_diag_forecast_functionals(cell$q, context)
  chain <- app_joint_exal_diag_chain_summary(cell, fit_fun, forecast_fun)
  split <- app_joint_exal_diag_split_half(cell, fit_fun, forecast_fun)
  loo <- app_joint_exal_diag_leave_one_chain_out(cell, fit_fun, forecast_fun)
  dependence <- app_joint_exal_diag_dependence(cell, parameters, fit_fun,
    forecast_fun, context$tau)
  scalar <- app_joint_exal_diag_scalar_diagnostics(parameters, context$tau)
  final_summary <- app_joint_exal_diag_read_csv(file.path(row$runtime_root,
    row$score_summary_relative))
  summary_row <- final_summary[final_summary$model_id == model_id &
    final_summary$inference_method == "mcmc", , drop = FALSE]
  app_joint_exal_diag_require(nrow(summary_row) == 1L,
    "Final score summary does not uniquely identify the audited cell.")
  gate <- app_joint_exal_diag_cell_gate(summary_row, loo, split$comparison,
    scalar, contract)
  add <- function(x) cbind(data.frame(packet_id = row$packet_id,
    scenario_id = row$scenario_id, model_id = model_id,
    fit_structure = if (startsWith(model_id, "independent_")) "independent" else
      "joint", stringsAsFactors = FALSE), x, stringsAsFactors = FALSE)
  list(gate = add(gate), chain = add(chain), split_summary = add(split$summary),
    split_comparison = add(split$comparison), loo = add(loo),
    dependence = add(dependence), scalar = add(scalar),
    context = context, parameters = parameters, fit = fit_fun,
    forecast = forecast_fun, cell = cell)
}

app_joint_exal_diag_replay_persistent_quantiles <- function(row, model_id,
    replay_root) {
  app_joint_exal_diag_require(identical(row$scenario_id[[1L]],
    "persistent_heavy_tail"), "Persistent replay called for the wrong scenario.")
  required_functions <- c("app_joint_ptoa_read_contract", "app_joint_ptoa_mcmc_draws",
    "app_joint_qmix_particle_forecast")
  app_joint_exal_diag_require(all(vapply(required_functions, exists, logical(1L),
    mode = "function")), "Persistent final-score functions are not loaded.")
  app_ensure_dir(replay_root)
  output <- file.path(replay_root, paste0(row$scenario_id, "__", model_id,
    "__posterior_quantile_action.rds"))
  receipt <- sub("[.]rds$", "_receipt.csv", output)
  if (file.exists(output) && file.exists(receipt)) return(output)
  root <- dirname(row$runtime_root)
  contract <- app_joint_ptoa_read_contract(file.path(root, "frozen_contract.csv"))
  score_row <- app_joint_exal_diag_score_row(row, model_id)
  context <- readRDS(file.path(row$runtime_root, "context.rds"))
  draws <- app_joint_ptoa_mcmc_draws(root, score_row, contract)
  set.seed(as.integer(score_row$uniform_seed[[1L]]))
  uniforms <- matrix(runif(contract$posterior_particles * contract$final_score_rows),
    nrow = contract$posterior_particles)
  report_uniforms <- (seq_len(contract$final_report_uniforms) - .5) /
    contract$final_report_uniforms
  forecast <- app_joint_qmix_particle_forecast(context$design, context$fixture,
    context$candidate, draws$beta, draws$alpha, uniforms, contract$inner_paths,
    contract$tail_rule, report_uniforms, contract$tail_cap_multiplier)
  app_joint_exal_diag_require(identical(dim(forecast$posterior_q),
    c(contract$final_score_rows, length(contract$tau), contract$posterior_draws)),
    "Persistent posterior-quantile replay produced the wrong dimensions.")
  saveRDS(forecast$posterior_q, output, version = 3L, compress = "xz")
  receipt_row <- data.frame(packet_id = row$packet_id, scenario_id = row$scenario_id,
    model_id = model_id, source_score_worker = score_row$worker_id,
    posterior_draws = dim(forecast$posterior_q)[[3L]],
    evaluation_rows = dim(forecast$posterior_q)[[1L]],
    quantile_levels = dim(forecast$posterior_q)[[2L]],
    uniform_seed = score_row$uniform_seed,
    posterior_quantile_sha256 = app_joint_exal_diag_sha256(output),
    source_score_plan_sha256 = app_joint_exal_diag_sha256(file.path(
      row$runtime_root, row$score_plan_relative)),
    source_mcmc_plan_sha256 = app_joint_exal_diag_sha256(file.path(
      row$runtime_root, row$mcmc_plan_relative)),
    scientific_outputs_modified = FALSE, stringsAsFactors = FALSE)
  app_write_csv(receipt_row, receipt)
  output
}

app_joint_exal_diag_manifest <- function(output_dir, exclude = "output_manifest.csv") {
  files <- list.files(output_dir, recursive = TRUE, full.names = TRUE)
  files <- files[file.info(files)$isdir %in% FALSE]
  files <- files[basename(files) != exclude]
  relative <- substring(files, nchar(normalizePath(output_dir, mustWork = TRUE)) + 2L)
  info <- file.info(files)
  data.frame(relative_path = relative, size_bytes = as.numeric(info$size),
    sha256 = unname(tools::sha256sum(files)), stringsAsFactors = FALSE)
}
