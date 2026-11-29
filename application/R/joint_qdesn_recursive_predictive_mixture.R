# Recursive predictive mixtures for finite-grid generalized-Bayes quantiles.

app_joint_qmix_open_uniform <- function(u, epsilon = 1e-10) {
  u <- as.numeric(u)
  if (any(!is.finite(u)) || any(u < 0 | u > 1)) {
    stop("Quantile-transition uniforms must lie in [0,1].", call. = FALSE)
  }
  pmin(pmax(u, epsilon), 1 - epsilon)
}

app_joint_qmix_contract_rows <- function(q, tau) {
  q <- as.matrix(q)
  if (ncol(q) != length(tau) || any(!is.finite(q))) {
    stop("Quantile-transition rows are malformed.", call. = FALSE)
  }
  bad <- which(rowSums(q[, -1L, drop = FALSE] <
    q[, -ncol(q), drop = FALSE] - 1e-12) > 0L)
  if (length(bad)) {
    q[bad, ] <- t(vapply(bad, function(i) {
      app_joint_recursive_contract_vector(q[i, ], tau)
    }, numeric(length(tau))))
  }
  q
}

app_joint_qmix_tail_slopes <- function(
  q, tau, response_scale = 1, cap_multiplier = 10
) {
  q <- as.matrix(q)
  response_scale <- as.numeric(response_scale)[[1L]]
  cap_multiplier <- as.numeric(cap_multiplier)[[1L]]
  if (!is.finite(response_scale) || response_scale <= 0 ||
      !is.finite(cap_multiplier) || cap_multiplier <= 0) {
    stop("Quantile-transition tail safeguards are invalid.", call. = FALSE)
  }
  left_raw <- pmax((q[, 2L] - q[, 1L]) /
    log(tau[[2L]] / tau[[1L]]), 0)
  K <- ncol(q)
  right_raw <- pmax((q[, K] - q[, K - 1L]) /
    log((1 - tau[[K - 1L]]) / (1 - tau[[K]])), 0)
  cap <- response_scale * cap_multiplier
  list(
    left = pmin(left_raw, cap), right = pmin(right_raw, cap),
    left_raw = left_raw, right_raw = right_raw, cap = cap,
    left_capped = left_raw > cap, right_capped = right_raw > cap
  )
}

app_joint_qmix_inverse_rows <- function(
  q, tau, u, tail_rule = "endpoint_clamp", response_scale = 1,
  cap_multiplier = 10
) {
  q <- app_joint_qmix_contract_rows(q, tau)
  n <- nrow(q)
  u <- app_joint_qmix_open_uniform(u)
  if (length(u) == 1L) u <- rep(u, n)
  if (length(u) != n) stop("Inverse-CDF uniforms do not align with rows.", call. = FALSE)
  K <- length(tau)
  out <- numeric(n)
  left <- u <= tau[[1L]]
  right <- u >= tau[[K]]
  interior <- !(left | right)

  if (tail_rule == "endpoint_clamp") {
    out[left] <- q[left, 1L]
    out[right] <- q[right, K]
  } else if (tail_rule == "exponential_tail") {
    slopes <- app_joint_qmix_tail_slopes(q, tau, response_scale, cap_multiplier)
    out[left] <- q[left, 1L] + slopes$left[left] *
      log(u[left] / tau[[1L]])
    out[right] <- q[right, K] - slopes$right[right] *
      log((1 - u[right]) / (1 - tau[[K]]))
  } else {
    stop(sprintf("Unsupported quantile-transition tail rule '%s'.", tail_rule),
      call. = FALSE)
  }

  if (any(interior)) {
    rows <- which(interior)
    interval <- findInterval(u[rows], tau, rightmost.closed = TRUE)
    interval <- pmin(pmax(interval, 1L), K - 1L)
    lo <- q[cbind(rows, interval)]
    hi <- q[cbind(rows, interval + 1L)]
    weight <- (u[rows] - tau[interval]) /
      (tau[interval + 1L] - tau[interval])
    out[rows] <- lo + weight * (hi - lo)
  }
  if (any(!is.finite(out))) stop("Quantile-transition inverse CDF is nonfinite.", call. = FALSE)
  out
}

app_joint_qmix_cdf_rows <- function(
  q, tau, y, tail_rule = "endpoint_clamp", response_scale = 1,
  cap_multiplier = 10
) {
  q <- app_joint_qmix_contract_rows(q, tau)
  n <- nrow(q); K <- length(tau)
  y <- as.numeric(y)
  if (length(y) == 1L) y <- rep(y, n)
  if (length(y) != n || any(!is.finite(y))) {
    stop("Quantile-transition CDF values do not align.", call. = FALSE)
  }
  out <- numeric(n)
  left <- y < q[, 1L]
  right <- y >= q[, K]
  interior <- !(left | right)
  if (tail_rule == "endpoint_clamp") {
    out[left] <- 0
    out[right] <- 1
  } else if (tail_rule == "exponential_tail") {
    slopes <- app_joint_qmix_tail_slopes(q, tau, response_scale, cap_multiplier)
    positive_left <- left & slopes$left > 0
    out[left & !positive_left] <- 0
    out[positive_left] <- tau[[1L]] * exp(
      (y[positive_left] - q[positive_left, 1L]) / slopes$left[positive_left])
    positive_right <- right & slopes$right > 0
    out[right & !positive_right] <- 1
    out[positive_right] <- 1 - (1 - tau[[K]]) * exp(
      -(y[positive_right] - q[positive_right, K]) / slopes$right[positive_right])
  } else {
    stop(sprintf("Unsupported quantile-transition tail rule '%s'.", tail_rule),
      call. = FALSE)
  }
  if (any(interior)) {
    for (i in which(interior)) {
      j <- max(which(q[i, ] <= y[[i]]))
      if (j >= K) {
        out[[i]] <- 1
      } else {
        width <- q[i, j + 1L] - q[i, j]
        out[[i]] <- if (width <= 0) tau[[j]] else tau[[j]] +
          (tau[[j + 1L]] - tau[[j]]) * (y[[i]] - q[i, j]) / width
      }
    }
  }
  pmin(pmax(out, 0), 1)
}

app_joint_qmix_stratified_quantiles <- function(
  q, tau, target_tau = tau, tail_rule = "endpoint_clamp",
  response_scale = 1, cap_multiplier = 10,
  report_uniforms = (seq_len(32L) - 0.5) / 32
) {
  q <- app_joint_qmix_contract_rows(q, tau)
  if (nrow(q) == 1L || max(abs(sweep(q, 2L, q[1L, ], "-"))) <= 1e-12) {
    return(as.numeric(stats::approx(tau, q[1L, ], xout = target_tau,
      method = "linear", ties = "ordered", rule = 2)$y))
  }
  report_uniforms <- app_joint_qmix_open_uniform(report_uniforms)
  samples <- unlist(lapply(report_uniforms, function(u) {
    app_joint_qmix_inverse_rows(q, tau, u, tail_rule,
      response_scale, cap_multiplier)
  }), use.names = FALSE)
  as.numeric(stats::quantile(samples, target_tau, names = FALSE, type = 8))
}

app_joint_qmix_pure_feature_matrix <- function(tt, lag_buffer, design) {
  lag_buffer <- as.matrix(lag_buffer)
  m <- as.integer(design$response_lags)
  if (ncol(lag_buffer) != m) stop("Particle lag buffer has the wrong width.", call. = FALSE)
  sc <- design$dgp_row
  simulated_length <- as.integer(sc$simulated_length[[1L]])
  period <- as.integer(sc$period[[1L]])
  angle <- 2 * pi * (as.integer(tt) - 1L) / period
  trend <- if (simulated_length > 1L) {
    -1 + 2 * (as.integer(tt) - 1L) / (simulated_length - 1L)
  } else 0
  out <- lag_buffer
  colnames(out) <- paste0("lag_y_", seq_len(m))
  out <- cbind(out, trend = trend, sin_season = sin(angle), cos_season = cos(angle))
  if (identical(as.character(sc$dynamics_class[[1L]]), "regime_shift_location_scale")) {
    start <- max(1L, min(simulated_length,
      floor(as.numeric(sc$regime_start_fraction[[1L]]) * simulated_length)))
    out <- cbind(out,
      regime = as.numeric(tt > start),
      post_regime_trend = if (tt > start) {
        (tt - start) / max(1L, simulated_length - start)
      } else 0)
  }
  expected <- names(design$scale_params$center)
  if (!identical(colnames(out), expected)) {
    stop("Particle feature columns differ from the fitted design.", call. = FALSE)
  }
  out
}

app_joint_qmix_scale_matrix <- function(raw, scale_params) {
  raw <- as.matrix(raw)
  if (!isTRUE(scale_params$standardize)) return(raw)
  out <- sweep(raw, 2L, as.numeric(scale_params$center), "-")
  sweep(out, 2L, as.numeric(scale_params$scale), "/")
}

app_joint_qmix_state_step <- function(states, raw, design, reservoir_meta) {
  reservoir <- design$reservoir
  D <- as.integer(reservoir$D)
  M <- nrow(raw)
  scaled <- app_joint_qmix_scale_matrix(raw, design$scale_params)
  processed <- scaled
  if (isTRUE(reservoir_meta$standardize_inputs)) {
    processed <- sweep(processed, 2L, reservoir_meta$lag_center, "-")
    processed <- sweep(processed, 2L, reservoir_meta$lag_scale, "/")
  }
  if (!is.null(reservoir_meta$win_scale_lags)) {
    processed <- sweep(processed, 2L, reservoir_meta$win_scale_lags, "*")
  }
  if (identical(as.character(reservoir_meta$input_bound %||% "none"), "tanh")) {
    processed <- tanh(processed)
  }
  u <- rbind(
    rep(as.numeric(reservoir_meta$win_scale_bias %||% 1), M),
    t(processed) * as.numeric(reservoir_meta$win_scale_global %||% 1)
  )
  alpha <- as.numeric(reservoir$alpha)
  f_act <- app_qdesn_activation(reservoir$act_f %||% "tanh")
  next_states <- states
  omega <- f_act(reservoir$W[[1L]] %*% states[[1L]] + reservoir$Win[[1L]] %*% u)
  next_states[[1L]] <- (1 - alpha[[1L]]) * states[[1L]] + alpha[[1L]] * omega
  if (D >= 2L) {
    for (d in 2:D) {
      lower <- if (isTRUE(reservoir$Q_is_identity[[d - 1L]])) {
        next_states[[d - 1L]]
      } else reservoir$Q[[d - 1L]] %*% next_states[[d - 1L]]
      omega <- f_act(reservoir$W[[d]] %*% states[[d]] + reservoir$Win[[d]] %*% lower)
      next_states[[d]] <- (1 - alpha[[d]]) * states[[d]] + alpha[[d]] * omega
    }
  }
  k_act <- app_qdesn_activation(reservoir$act_k %||% "identity")
  state_raw <- if (D == 1L) {
    t(next_states[[1L]])
  } else {
    lower <- lapply(seq_len(D - 1L), function(d) {
      value <- if (isTRUE(reservoir$Q_is_identity[[d]])) {
        next_states[[d]]
      } else reservoir$Q[[d]] %*% next_states[[d]]
      t(k_act(value))
    })
    do.call(cbind, c(list(t(next_states[[D]])), lower))
  }
  z <- sweep(state_raw, 2L, design$state_center, "-")
  z <- sweep(z, 2L, design$state_scale, "/")
  if (nrow(z) != M || ncol(z) != ncol(design$Z) || any(!is.finite(z))) {
    stop("Particle reservoir readout is malformed.", call. = FALSE)
  }
  list(states = next_states, z = z)
}

app_joint_qmix_teacher_forced_audit <- function(
  design, fixture, selected, score_local = design$calibration_local,
  tolerance = 1e-10
) {
  score_local <- as.integer(score_local)
  if (length(score_local) != nrow(design$forecast_map) ||
      anyNA(score_local) || any(score_local < 1L | score_local > nrow(design$Z)) ||
      !identical(as.integer(design$row_meta$full_time_index[score_local]),
        as.integer(design$forecast_map$full_time_index))) {
    stop("Teacher-forced audit rows do not align with the forecast map.", call. = FALSE)
  }
  audit_design <- design
  audit_design$score_local <- score_local
  app_joint_recursive_teacher_forced_audit(
    audit_design, fixture, selected, tolerance = tolerance)
}

app_joint_qmix_align_oracle <- function(oracle, fixture, forecast_map) {
  if (!is.list(oracle) || !identical(oracle$forecast_map, forecast_map) ||
      nrow(oracle$true_q) != nrow(forecast_map)) {
    stop("DGP oracle does not align with the forecast map.", call. = FALSE)
  }
  realized <- as.numeric(fixture$y[forecast_map$full_time_index])
  if (length(realized) != nrow(forecast_map) || any(!is.finite(realized))) {
    stop("Frozen realized responses do not align with the forecast map.", call. = FALSE)
  }
  if (length(oracle$observed_y) &&
      (length(oracle$observed_y) != length(realized) ||
        max(abs(as.numeric(oracle$observed_y) - realized)) > 1e-12)) {
    stop("Stored and fixture-derived realized responses differ.", call. = FALSE)
  }
  oracle$observed_y <- realized
  oracle
}

app_joint_qmix_predict_rows <- function(z, beta, alpha, tau) {
  z <- as.matrix(z); beta <- as.matrix(beta); alpha <- as.matrix(alpha)
  M <- nrow(z); p <- ncol(z); K <- length(tau)
  if (nrow(beta) != M || nrow(alpha) != M || ncol(beta) != p * K ||
      ncol(alpha) != K) stop("Particle readout draws do not align.", call. = FALSE)
  out <- matrix(NA_real_, M, K)
  for (k in seq_len(K)) {
    cols <- ((k - 1L) * p + 1L):(k * p)
    out[, k] <- alpha[, k] + rowSums(z * beta[, cols, drop = FALSE])
  }
  app_joint_qmix_contract_rows(out, tau)
}

app_joint_qmix_particle_forecast <- function(
  design, fixture, selected, beta, alpha, propagation_uniforms,
  inner_paths_per_draw, tail_rule = "endpoint_clamp",
  report_uniforms = (seq_len(32L) - 0.5) / 32,
  cap_multiplier = 10, particle_subsets = integer()
) {
  if (!identical(design$feature_contract %||% "", "pure_recursive_v1") ||
      !identical(design$design_class, "reservoir")) {
    stop("Predictive-mixture v1 is restricted to pure reservoir designs.", call. = FALSE)
  }
  beta <- as.matrix(beta); alpha <- as.matrix(alpha)
  S <- nrow(beta); R <- as.integer(inner_paths_per_draw); M <- S * R
  tau <- as.numeric(design$tau); K <- length(tau); n_score <- nrow(design$forecast_map)
  if (S < 1L || R < 2L || nrow(alpha) != S || ncol(alpha) != K ||
      ncol(beta) != ncol(design$Z) * K) {
    stop("Predictive-mixture posterior inputs are malformed.", call. = FALSE)
  }
  propagation_uniforms <- as.matrix(propagation_uniforms)
  if (!identical(dim(propagation_uniforms), c(M, n_score))) {
    stop("Predictive-mixture propagation uniforms do not align.", call. = FALSE)
  }
  theta_index <- rep(seq_len(S), each = R)
  beta_particle <- beta[theta_index, , drop = FALSE]
  alpha_particle <- alpha[theta_index, , drop = FALSE]
  particle_subsets <- sort(unique(as.integer(particle_subsets)))
  particle_subsets <- particle_subsets[particle_subsets >= 2L & particle_subsets <= M]
  snapshots <- app_joint_recursive_origin_snapshots(design, fixture, selected)
  response_scale <- stats::sd(design$y[design$train_local])
  if (!is.finite(response_scale) || response_scale <= 0) response_scale <- 1

  canonical <- mean_conditional <- empirical <- matrix(NA_real_, n_score, K)
  posterior <- array(NA_real_, dim = c(n_score, K, S))
  subset_actions <- lapply(particle_subsets, function(x) matrix(NA_real_, n_score, K))
  names(subset_actions) <- as.character(particle_subsets)
  saturation_count <- state_count <- tail_cap_count <- 0
  state_max_abs <- 0

  for (origin_pos in seq_along(snapshots$origin_index)) {
    map_rows <- which(design$forecast_map$origin_index == snapshots$origin_index[[origin_pos]])
    origin_full <- snapshots$origin_full_time_index[[origin_pos]]
    states <- lapply(snapshots$states[[origin_pos]], function(x) {
      matrix(rep(as.numeric(x), M), nrow = length(x), ncol = M)
    })
    initial_lags <- fixture$y[
      origin_full - (seq_len(design$response_lags) - 1L)]
    lag_buffer <- matrix(rep(initial_lags, M), nrow = M, byrow = TRUE)
    for (row_index in map_rows) {
      tt <- design$forecast_map$full_time_index[[row_index]]
      raw <- app_joint_qmix_pure_feature_matrix(tt, lag_buffer, design)
      step <- app_joint_qmix_state_step(states, raw, design, snapshots$reservoir_meta)
      states <- step$states
      state_count <- state_count + sum(vapply(states, length, integer(1L)))
      saturation_count <- saturation_count + sum(vapply(states, function(x) {
        sum(abs(x) > 0.99)
      }, numeric(1L)))
      state_max_abs <- max(state_max_abs, max(abs(unlist(states, use.names = FALSE))))
      q <- app_joint_qmix_predict_rows(step$z, beta_particle, alpha_particle, tau)
      slopes <- app_joint_qmix_tail_slopes(q, tau, response_scale, cap_multiplier)
      tail_cap_count <- tail_cap_count + sum(slopes$left_capped, slopes$right_capped)
      mean_conditional[row_index, ] <- colMeans(q)
      for (s in seq_len(S)) {
        posterior[row_index, , s] <- app_joint_qmix_stratified_quantiles(
          q[theta_index == s, , drop = FALSE], tau, tau, tail_rule,
          response_scale, cap_multiplier, report_uniforms)
      }
      canonical[row_index, ] <- app_joint_qmix_stratified_quantiles(
        q, tau, tau, tail_rule, response_scale, cap_multiplier, report_uniforms)
      for (subset_name in names(subset_actions)) {
        count <- as.integer(subset_name)
        subset_actions[[subset_name]][row_index, ] <-
          app_joint_qmix_stratified_quantiles(
            q[seq_len(count), , drop = FALSE], tau, tau, tail_rule,
            response_scale, cap_multiplier, report_uniforms)
      }
      generated <- app_joint_qmix_inverse_rows(
        q, tau, propagation_uniforms[, row_index], tail_rule,
        response_scale, cap_multiplier)
      empirical[row_index, ] <- as.numeric(stats::quantile(
        generated, tau, names = FALSE, type = 8))
      if (ncol(lag_buffer) > 1L) {
        lag_buffer[, -1L] <- lag_buffer[, -ncol(lag_buffer), drop = FALSE]
      }
      lag_buffer[, 1L] <- generated
    }
  }
  if (any(!is.finite(c(canonical, mean_conditional, empirical, posterior)))) {
    stop("Predictive-mixture forecast produced nonfinite output.", call. = FALSE)
  }
  list(
    canonical_q = canonical,
    posterior_q = posterior,
    mean_conditional_q = mean_conditional,
    empirical_response_q = empirical,
    subset_q = subset_actions,
    diagnostics = data.frame(
      posterior_draws = S, inner_paths_per_draw = R,
      particles = M, report_uniforms = length(report_uniforms),
      tail_rule = tail_rule, response_scale = response_scale,
      tail_slope_cap = response_scale * cap_multiplier,
      tail_cap_count = tail_cap_count,
      state_count = state_count,
      state_saturation_fraction = saturation_count / max(state_count, 1),
      state_max_abs = state_max_abs,
      finite = TRUE, stringsAsFactors = FALSE)
  )
}

app_joint_qmix_action_metrics <- function(qhat, oracle, tau, weights) {
  qhat <- app_joint_qmix_contract_rows(qhat, tau)
  score <- app_joint_recursive_oracle_point_score(oracle, qhat, tau, weights)
  error <- qhat - oracle$true_q
  crossing <- app_joint_qdesn_apply_monotone_contract(qhat, tau)
  data.frame(
    origin_marginal_dgp_integrated_acrps =
      score$origin_marginal_dgp_integrated_acrps,
    realized_acrps = score$realized_acrps,
    origin_marginal_oracle_quantile_mae = mean(abs(error)),
    origin_marginal_oracle_quantile_rmse = sqrt(mean(error^2)),
    raw_crossing_pairs = sum(crossing$raw_crossing$n_crossing_pairs),
    contract_crossing_pairs = sum(crossing$contract_crossing$n_crossing_pairs),
    stringsAsFactors = FALSE)
}

app_joint_qmix_posterior_score_draws <- function(posterior_q, oracle, tau, weights) {
  S <- dim(posterior_q)[[3L]]
  out <- lapply(seq_len(S), function(s) {
    cbind(posterior_draw_index = s,
      app_joint_qmix_action_metrics(posterior_q[, , s], oracle, tau, weights))
  })
  app_bind_rows_fill(out)
}
