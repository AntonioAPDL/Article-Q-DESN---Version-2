# Shared-grid recursive predictive mixtures for GloFAS quantile DESNs.

.app_glofas_qmix_env <- new.env(parent = emptyenv())

app_glofas_qmix_grid <- function() {
  c(0.05, 0.20, 0.35, 0.50, 0.65, 0.80, 0.95)
}

app_glofas_qmix_validate_tau <- function(tau) {
  tau <- as.numeric(tau)
  if (length(tau) < 3L || any(!is.finite(tau)) || any(tau <= 0 | tau >= 1) ||
      any(diff(tau) <= 0)) {
    stop("qmix tau must be a strictly increasing probability grid in (0, 1).", call. = FALSE)
  }
  tau
}

app_glofas_qmix_open_uniform <- function(u, epsilon = 1e-10) {
  u <- as.numeric(u)
  if (any(!is.finite(u)) || any(u < 0 | u > 1)) {
    stop("qmix uniforms must lie in [0, 1].", call. = FALSE)
  }
  pmin(pmax(u, epsilon), 1 - epsilon)
}

app_glofas_qmix_contract_rows <- function(q, tau) {
  q <- as.matrix(q)
  tau <- app_glofas_qmix_validate_tau(tau)
  if (ncol(q) != length(tau) || any(!is.finite(q))) {
    stop("qmix quantile rows are malformed.", call. = FALSE)
  }
  crossed <- which(rowSums(q[, -1L, drop = FALSE] <
    q[, -ncol(q), drop = FALSE] - 1e-12) > 0L)
  if (length(crossed)) {
    q[crossed, ] <- t(vapply(crossed, function(i) {
      stats::isoreg(tau, q[i, ])$yf
    }, numeric(length(tau))))
  }
  q
}

app_glofas_qmix_tail_slopes <- function(q, tau, response_scale, cap_multiplier = 10) {
  q <- app_glofas_qmix_contract_rows(q, tau)
  response_scale <- as.numeric(response_scale)[[1L]]
  cap_multiplier <- as.numeric(cap_multiplier)[[1L]]
  if (!is.finite(response_scale) || response_scale <= 0 ||
      !is.finite(cap_multiplier) || cap_multiplier <= 0) {
    stop("qmix tail safeguards must be finite and positive.", call. = FALSE)
  }
  K <- ncol(q)
  left_raw <- pmax((q[, 2L] - q[, 1L]) / log(tau[[2L]] / tau[[1L]]), 0)
  right_raw <- pmax((q[, K] - q[, K - 1L]) /
    log((1 - tau[[K - 1L]]) / (1 - tau[[K]])), 0)
  cap <- response_scale * cap_multiplier
  list(
    left = pmin(left_raw, cap), right = pmin(right_raw, cap),
    left_raw = left_raw, right_raw = right_raw, cap = cap,
    left_capped = left_raw > cap, right_capped = right_raw > cap
  )
}

app_glofas_qmix_inverse_rows <- function(
  q,
  tau,
  u,
  tail_rule = c("exponential_tail", "endpoint_clamp"),
  response_scale = 1,
  cap_multiplier = 10
) {
  tail_rule <- match.arg(tail_rule)
  q <- app_glofas_qmix_contract_rows(q, tau)
  tau <- app_glofas_qmix_validate_tau(tau)
  n <- nrow(q)
  u <- app_glofas_qmix_open_uniform(u)
  if (length(u) == 1L) u <- rep(u, n)
  if (length(u) != n) stop("qmix uniforms do not align with quantile rows.", call. = FALSE)
  K <- length(tau)
  out <- numeric(n)
  left <- u <= tau[[1L]]
  right <- u >= tau[[K]]
  interior <- !(left | right)
  if (identical(tail_rule, "endpoint_clamp")) {
    out[left] <- q[left, 1L]
    out[right] <- q[right, K]
  } else {
    slopes <- app_glofas_qmix_tail_slopes(q, tau, response_scale, cap_multiplier)
    out[left] <- q[left, 1L] + slopes$left[left] * log(u[left] / tau[[1L]])
    out[right] <- q[right, K] - slopes$right[right] *
      log((1 - u[right]) / (1 - tau[[K]]))
  }
  if (any(interior)) {
    rows <- which(interior)
    interval <- findInterval(u[rows], tau, rightmost.closed = TRUE)
    interval <- pmin(pmax(interval, 1L), K - 1L)
    lo <- q[cbind(rows, interval)]
    hi <- q[cbind(rows, interval + 1L)]
    weight <- (u[rows] - tau[interval]) / (tau[interval + 1L] - tau[interval])
    out[rows] <- lo + weight * (hi - lo)
  }
  if (any(!is.finite(out))) stop("qmix inverse CDF produced nonfinite values.", call. = FALSE)
  out
}

app_glofas_qmix_stratified_quantiles <- function(
  q,
  tau,
  target_tau = tau,
  tail_rule = "exponential_tail",
  response_scale = 1,
  cap_multiplier = 10,
  report_uniforms = (seq_len(32L) - 0.5) / 32
) {
  q <- app_glofas_qmix_contract_rows(q, tau)
  report_uniforms <- app_glofas_qmix_open_uniform(report_uniforms)
  samples <- unlist(lapply(report_uniforms, function(u) {
    app_glofas_qmix_inverse_rows(
      q, tau, u, tail_rule = tail_rule, response_scale = response_scale,
      cap_multiplier = cap_multiplier
    )
  }), use.names = FALSE)
  as.numeric(stats::quantile(samples, target_tau, names = FALSE, type = 8))
}

app_glofas_qmix_load_cpp <- function(required = TRUE) {
  if (isTRUE(.app_glofas_qmix_env$loaded %||% FALSE) &&
      exists("glofas_d1_recursive_qmix_cpp", mode = "function")) return(TRUE)
  path <- app_path("application/src/glofas_recursive_quantile_mixture.cpp")
  if (!file.exists(path) || !requireNamespace("Rcpp", quietly = TRUE)) {
    if (isTRUE(required)) stop("GloFAS qmix C++ backend is unavailable.", call. = FALSE)
    return(FALSE)
  }
  ok <- tryCatch({
    Rcpp::sourceCpp(path, rebuild = FALSE, showOutput = FALSE, verbose = FALSE)
    TRUE
  }, error = function(e) {
    if (isTRUE(required)) stop(e)
    FALSE
  })
  .app_glofas_qmix_env$loaded <- ok
  ok
}

app_glofas_qmix_fit_paths <- function(source_root, part, model_family) {
  source_root <- normalizePath(source_root, mustWork = TRUE)
  part <- as.integer(part)
  model_family <- match.arg(
    model_family, c("independent_al", "independent_exal", "joint_al", "joint_exal")
  )
  prefix <- file.path(source_root, "objects", paste0("part", part, "_fit_"))
  if (startsWith(model_family, "joint")) {
    path <- paste0(prefix, model_family, "_all7_fit.rds")
    if (!file.exists(path)) stop(sprintf("Missing qmix fit: %s", path), call. = FALSE)
    return(path)
  }
  paths <- file.path(
    dirname(prefix),
    paste0(basename(prefix), model_family, "_", app_glofas_part1_quantile_slug(app_glofas_qmix_grid()), "_fit.rds")
  )
  if (any(!file.exists(paths))) {
    stop(sprintf("Missing qmix independent fits: %s", paste(paths[!file.exists(paths)], collapse = "; ")), call. = FALSE)
  }
  paths
}

app_glofas_qmix_draw_readouts <- function(
  fits,
  p,
  tau = app_glofas_qmix_grid(),
  posterior_draws = 126L,
  seed = 20261208L,
  readout_scaler = NULL
) {
  tau <- app_glofas_qmix_validate_tau(tau)
  posterior_draws <- as.integer(posterior_draws)
  if (posterior_draws < 2L) stop("qmix requires at least two posterior draws.", call. = FALSE)
  if (!is.list(fits)) fits <- list(fits)
  independent <- length(fits) == length(tau)
  if (!independent && length(fits) != 1L) {
    stop("qmix fit set must be one joint fit or one fit per tau.", call. = FALSE)
  }
  out <- array(NA_real_, dim = c(posterior_draws, p + 1L, length(tau)))
  for (kk in seq_along(tau)) {
    fit <- if (independent) fits[[kk]] else fits[[1L]]
    fit_tau <- as.numeric(fit$tau)
    fit_index <- if (independent) 1L else match(tau[[kk]], fit_tau)
    if (is.na(fit_index) || abs(fit_tau[[fit_index]] - tau[[kk]]) > 1e-12) {
      stop(sprintf("Fit set does not contain tau %.2f.", tau[[kk]]), call. = FALSE)
    }
    draws <- app_glofas_quantile_beta_draws(
      fit, fit_index, fit_tau, p, n_draws = posterior_draws,
      seed = as.integer(seed) + kk - 1L
    )
    out[, , kk] <- app_glofas_normal_readout_beta_draws_to_raw(draws, readout_scaler)
  }
  if (any(!is.finite(out))) stop("qmix readout draws are nonfinite.", call. = FALSE)
  attr(out, "coupling") <- "frozen_variational_product_across_tau"
  out
}

app_glofas_qmix_context_from_cache <- function(cache, part, future_dates) {
  part <- as.integer(part)
  future_dates <- as.Date(future_dates)
  if (identical(part, 1L)) {
    fitted <- list(design = cache$design)
  } else if (identical(part, 2L)) {
    fitted <- list(design = cache$forecast_design)
  } else {
    stop("Single-component qmix context supports only Part 1 or Part 2.", call. = FALSE)
  }
  context <- app_glofas_part1_external_driver_context(fitted, future_dates)
  if (identical(part, 1L)) {
    context$history_response <- as.numeric(cache$design$y)
  } else {
    context$component <- "discrepancy"
    context$history_response <- as.numeric(cache$forecast_design$y)
  }
  context
}

app_glofas_qmix_forecast_r_core <- function(
  context,
  beta_draws,
  propagation_uniforms,
  tau,
  inner_paths_per_draw,
  tail_rule,
  response_scale,
  cap_multiplier
) {
  S <- dim(beta_draws)[[1L]]
  K <- dim(beta_draws)[[3L]]
  R <- as.integer(inner_paths_per_draw)
  M <- S * R
  H <- nrow(context$compiled$static_values)
  states <- lapply(seq_len(M), function(i) as.numeric(context$state0))
  generated <- matrix(NA_real_, H, M)
  conditional <- array(NA_real_, c(H, M, K))
  input_sum <- matrix(0, H, ncol(context$compiled$static_values))
  raw_crossing_rows <- adjusted_values <- tail_cap_count <- 0L
  for (hh in seq_len(H)) {
    for (ii in seq_len(M)) {
      row <- context$compiled$static_values[hh, ]
      index <- context$compiled$future_index[hh, ]
      use <- which(index > 0L)
      if (length(use)) row[use] <- generated[index[use], ii]
      input_sum[hh, ] <- input_sum[hh, ] + row
      states[[ii]] <- app_glofas_external_driver_advance_r(context, states[[ii]], row)
      ss <- (ii - 1L) %/% R + 1L
      q_raw <- vapply(seq_len(K), function(kk) {
        sum(beta_draws[ss, , kk] * c(1, states[[ii]]))
      }, numeric(1L))
      q <- app_glofas_qmix_contract_rows(matrix(q_raw, nrow = 1L), tau)[1L, ]
      crossed <- any(diff(q_raw) < -1e-12)
      raw_crossing_rows <- raw_crossing_rows + as.integer(crossed)
      adjusted_values <- adjusted_values + sum(abs(q - q_raw) > 1e-12)
      slopes <- app_glofas_qmix_tail_slopes(matrix(q, nrow = 1L), tau, response_scale, cap_multiplier)
      u <- propagation_uniforms[ii, hh]
      tail_cap_count <- tail_cap_count +
        as.integer(u <= tau[[1L]] && slopes$left_capped) +
        as.integer(u >= tau[[K]] && slopes$right_capped)
      generated[hh, ii] <- app_glofas_qmix_inverse_rows(
        matrix(q, nrow = 1L), tau, u, tail_rule, response_scale, cap_multiplier
      )
      conditional[hh, ii, ] <- q
    }
  }
  list(
    generated_paths = generated,
    conditional_quantiles = conditional,
    input_mean = input_sum / M,
    diagnostics = data.frame(
      posterior_draws = S, inner_paths_per_draw = R, particles = M,
      raw_crossing_rows = raw_crossing_rows,
      adjusted_quantile_values = adjusted_values,
      tail_cap_count = tail_cap_count,
      state_saturation_fraction = NA_real_, state_max_abs = NA_real_, finite = TRUE
    ),
    backend = "r_d1_recursive_quantile_mixture_reference"
  )
}

app_glofas_qmix_forecast <- function(
  context,
  beta_draws,
  tau = app_glofas_qmix_grid(),
  inner_paths_per_draw = 4L,
  seed = 20261208L,
  tail_rule = c("exponential_tail", "endpoint_clamp"),
  cap_multiplier = 10,
  report_uniforms = (seq_len(32L) - 0.5) / 32,
  propagation_uniforms = NULL,
  backend = c("cpp", "r")
) {
  backend <- match.arg(backend)
  tail_rule <- match.arg(tail_rule)
  tau <- app_glofas_qmix_validate_tau(tau)
  beta_draws <- array(beta_draws, dim = dim(beta_draws))
  S <- dim(beta_draws)[[1L]]
  p1 <- dim(beta_draws)[[2L]]
  K <- dim(beta_draws)[[3L]]
  R <- as.integer(inner_paths_per_draw)
  H <- nrow(context$compiled$static_values)
  if (length(dim(beta_draws)) != 3L || K != length(tau) ||
      p1 != length(context$state0) + 1L || S < 2L || R < 2L) {
    stop("qmix coefficient, state, or particle dimensions are inconsistent.", call. = FALSE)
  }
  M <- S * R
  if (is.null(propagation_uniforms)) {
    set.seed(as.integer(seed))
    propagation_uniforms <- matrix(stats::runif(M * H), nrow = M, ncol = H)
  } else {
    propagation_uniforms <- as.matrix(propagation_uniforms)
    if (!identical(dim(propagation_uniforms), c(M, H)) ||
        any(!is.finite(propagation_uniforms)) ||
        any(propagation_uniforms < 0 | propagation_uniforms > 1)) {
      stop("qmix supplied propagation uniforms are malformed.", call. = FALSE)
    }
  }
  reservoir <- context$reservoir
  meta <- context$meta
  compiled <- context$compiled
  response_scale <- stats::sd(as.numeric(context$history_response %||% numeric()), na.rm = TRUE)
  if (!is.finite(response_scale) || response_scale <= 0) response_scale <- 1
  result <- if (identical(backend, "r")) {
    app_glofas_qmix_forecast_r_core(
      context, beta_draws, propagation_uniforms, tau, R, tail_rule,
      response_scale, cap_multiplier
    )
  } else {
    app_glofas_qmix_load_cpp(required = TRUE)
    glofas_d1_recursive_qmix_cpp(
      W = as.matrix(reservoir$W[[1L]]),
      Win = as.matrix(reservoir$Win[[1L]]),
      state0 = as.numeric(context$state0),
      static_values = as.matrix(compiled$static_values),
      future_index = matrix(as.integer(compiled$future_index), nrow = H),
      beta_draws = beta_draws,
      propagation_uniforms = propagation_uniforms,
      tau = tau,
      inner_paths_per_draw = R,
      lag_center = as.numeric(meta$lag_center),
      lag_scale = as.numeric(meta$lag_scale),
      standardize_inputs = isTRUE(meta$standardize_inputs %||% FALSE),
      input_bound = as.character(meta$input_bound %||% "none"),
      win_scale_global = as.numeric(meta$win_scale_global %||% 1),
      win_scale_bias = as.numeric(meta$win_scale_bias %||% 1),
      alpha = as.numeric(reservoir$alpha[[1L]]),
      activation = as.character(reservoir$act_f %||% "tanh"),
      tail_rule = tail_rule,
      response_scale = response_scale,
      cap_multiplier = as.numeric(cap_multiplier)
    )
  }
  q_array <- result$conditional_quantiles
  canonical <- empirical <- matrix(NA_real_, H, K)
  for (hh in seq_len(H)) {
    q <- matrix(q_array[hh, , ], nrow = M, ncol = K)
    canonical[hh, ] <- app_glofas_qmix_stratified_quantiles(
      q, tau, tau, tail_rule, response_scale, cap_multiplier, report_uniforms
    )
    empirical[hh, ] <- as.numeric(stats::quantile(
      result$generated_paths[hh, ], tau, names = FALSE, type = 8
    ))
  }
  colnames(canonical) <- colnames(empirical) <- app_glofas_part1_quantile_slug(tau)
  list(
    canonical_quantiles = canonical,
    empirical_response_quantiles = empirical,
    generated_paths = as.matrix(result$generated_paths),
    conditional_quantiles = q_array,
    input_mean = as.matrix(result$input_mean),
    diagnostics = as.data.frame(result$diagnostics, stringsAsFactors = FALSE),
    tau = tau,
    posterior_draws = S,
    inner_paths_per_draw = R,
    particles = M,
    report_uniforms = as.numeric(report_uniforms),
    propagation_seed = as.integer(seed),
    tail_rule = tail_rule,
    response_scale = response_scale,
    cap_multiplier = as.numeric(cap_multiplier),
    backend = as.character(result$backend)
  )
}

app_glofas_qmix_forecast_table <- function(result, future_dates, component) {
  future_dates <- as.Date(future_dates)
  q <- result$canonical_quantiles
  if (nrow(q) != length(future_dates)) stop("qmix dates do not align with output.", call. = FALSE)
  do.call(rbind, lapply(seq_along(result$tau), function(kk) {
    data.frame(
      target_date = future_dates,
      horizon = seq_along(future_dates),
      tau = result$tau[[kk]],
      component = as.character(component),
      qhat = q[, kk],
      empirical_qhat = result$empirical_response_quantiles[, kk],
      forecast_backend = result$backend,
      driver_model = "recursive_quantile_mixture",
      stringsAsFactors = FALSE
    )
  }))
}

app_glofas_qmix_provenance <- function(paths) {
  paths <- normalizePath(paths, mustWork = TRUE)
  data.frame(
    path = paths,
    sha256 = vapply(paths, app_sha256_file, character(1L)),
    bytes = as.numeric(file.info(paths)$size),
    stringsAsFactors = FALSE
  )
}

app_glofas_qmix_part3_draw_readouts <- function(
  fits,
  component,
  tau = app_glofas_qmix_grid(),
  posterior_draws = 125L,
  seed = 20261208L,
  readout_scaler = NULL
) {
  component <- match.arg(component, c("reference", "discrepancy"))
  tau <- app_glofas_qmix_validate_tau(tau)
  if (!is.list(fits)) fits <- list(fits)
  independent <- length(fits) == length(tau)
  if (!independent && length(fits) != 1L) {
    stop("Part 3 qmix needs one joint fit or one fit per tau.", call. = FALSE)
  }
  mean_name <- paste0("beta_", component, "_mean")
  first <- if (independent) fits[[1L]] else fits[[1L]]
  p <- nrow(as.matrix(first[[mean_name]]))
  out <- array(NA_real_, c(as.integer(posterior_draws), p, length(tau)))
  for (kk in seq_along(tau)) {
    fit <- if (independent) fits[[kk]] else fits[[1L]]
    fit_index <- if (independent) 1L else match(tau[[kk]], as.numeric(fit$tau))
    if (is.na(fit_index)) stop(sprintf("Part 3 fit lacks tau %.2f.", tau[[kk]]), call. = FALSE)
    draws <- app_glofas_part3_component_beta_draws(
      fit, component, fit_index, posterior_draws, as.integer(seed) + kk - 1L
    )
    out[, , kk] <- app_glofas_normal_readout_beta_draws_to_raw(draws, readout_scaler)
  }
  attr(out, "coupling") <- "frozen_variational_product_across_tau_and_components"
  out
}

app_glofas_qmix_gaussian_copula_uniforms <- function(
  particles,
  horizon,
  rho = -1 / sqrt(2),
  seed = 20261208L
) {
  particles <- as.integer(particles)
  horizon <- as.integer(horizon)
  rho <- as.numeric(rho)[[1L]]
  if (particles < 2L || horizon < 1L || !is.finite(rho) || abs(rho) >= 1) {
    stop("Part 3 qmix copula controls are invalid.", call. = FALSE)
  }
  set.seed(as.integer(seed))
  z1 <- matrix(stats::rnorm(particles * horizon), particles, horizon)
  z2 <- matrix(stats::rnorm(particles * horizon), particles, horizon)
  list(
    reference = stats::pnorm(z1),
    discrepancy = stats::pnorm(rho * z1 + sqrt(1 - rho^2) * z2),
    rho = rho,
    source = "accepted_part3_normal_rhs_implied_innovation_law"
  )
}

app_glofas_qmix_part3_forecast <- function(
  design,
  fits,
  model_family,
  origin_date = as.Date("2022-12-25"),
  horizon_days = 30L,
  posterior_draws = 125L,
  inner_paths_per_draw = 4L,
  seed = 20261208L,
  copula_rho = -1 / sqrt(2),
  tail_rule = "exponential_tail",
  cap_multiplier = 10,
  report_uniforms = (seq_len(32L) - 0.5) / 32
) {
  model_family <- match.arg(
    model_family, c("independent_al", "independent_exal", "joint_al", "joint_exal")
  )
  origin <- app_glofas_part3_forecast_origin(
    design, horizon_days = horizon_days, origin_date = origin_date,
    allow_missing_future_indices = TRUE
  )
  reference <- app_glofas_part3_component_context(design, "reference", origin)
  discrepancy <- app_glofas_part3_component_context(design, "discrepancy", origin)
  tau <- app_glofas_qmix_grid()
  beta_reference <- app_glofas_qmix_part3_draw_readouts(
    fits, "reference", tau, posterior_draws, seed,
    reference$readout_scaler
  )
  beta_discrepancy <- app_glofas_qmix_part3_draw_readouts(
    fits, "discrepancy", tau, posterior_draws, seed + 1000L,
    discrepancy$readout_scaler
  )
  particles <- as.integer(posterior_draws) * as.integer(inner_paths_per_draw)
  copula <- app_glofas_qmix_gaussian_copula_uniforms(
    particles, horizon_days, copula_rho, seed + 2000L
  )
  reference_result <- app_glofas_qmix_forecast(
    reference, beta_reference, tau, inner_paths_per_draw, seed,
    tail_rule, cap_multiplier, report_uniforms,
    propagation_uniforms = copula$reference, backend = "cpp"
  )
  discrepancy_result <- app_glofas_qmix_forecast(
    discrepancy, beta_discrepancy, tau, inner_paths_per_draw, seed + 1L,
    tail_rule, cap_multiplier, report_uniforms,
    propagation_uniforms = copula$discrepancy, backend = "cpp"
  )
  glofas_paths <- reference_result$generated_paths + discrepancy_result$generated_paths
  glofas_quantiles <- t(apply(glofas_paths, 1L, stats::quantile,
    probs = tau, names = FALSE, type = 8))
  colnames(glofas_quantiles) <- app_glofas_part1_quantile_slug(tau)
  list(
    reference = reference_result,
    discrepancy = discrepancy_result,
    glofas_generated_paths = glofas_paths,
    glofas_quantiles = glofas_quantiles,
    future_dates = origin$future_dates,
    model_family = model_family,
    copula_contract = list(
      family = "gaussian",
      rho = copula$rho,
      source = copula$source,
      reference_uniform_role = "future_usgs_transition",
      discrepancy_uniform_role = "future_discrepancy_transition",
      identity = "glofas_path_equals_usgs_path_plus_discrepancy_path"
    ),
    parameter_coupling = attr(beta_reference, "coupling"),
    particles = particles,
    posterior_draws = as.integer(posterior_draws),
    inner_paths_per_draw = as.integer(inner_paths_per_draw),
    seed = as.integer(seed),
    selection_eligible = FALSE,
    article_authority_eligible = FALSE
  )
}

app_glofas_qmix_part4_driver_prior <- function(
  part3_result,
  source_path,
  expected_dates = part3_result$future_dates,
  expected_paths = 500L,
  relative_floor = 1.0e-8,
  absolute_floor = 1.0e-10
) {
  if (!is.list(part3_result) || !identical(part3_result$model_family, "joint_al")) {
    stop("Part 4 qmix prior requires the Part 3 joint-AL qmix result.", call. = FALSE)
  }
  all_paths <- as.matrix(part3_result$reference$generated_paths)
  all_dates <- as.Date(part3_result$future_dates)
  expected_dates <- as.Date(expected_dates)
  date_index <- match(expected_dates, all_dates)
  if (anyNA(date_index) || any(diff(date_index) != 1L)) {
    stop("Part 4 dates are not a contiguous subset of the Part 3 qmix horizon.", call. = FALSE)
  }
  paths <- all_paths[date_index, , drop = FALSE]
  dates <- expected_dates
  expected_paths <- as.integer(expected_paths)
  if (!identical(dim(paths), c(length(dates), expected_paths)) ||
      any(!is.finite(paths)) || !length(dates)) {
    stop("Part 3 qmix USGS path bank is malformed.", call. = FALSE)
  }
  if (isTRUE(part3_result$selection_eligible) || isTRUE(part3_result$article_authority_eligible)) {
    stop("Part 3 qmix alternative is incorrectly marked as promotable.", call. = FALSE)
  }
  source_path <- normalizePath(source_path, mustWork = TRUE)
  source_sha <- app_sha256_file(source_path)
  stabilized <- app_glofas_part4_stabilize_driver_covariance(
    stats::cov(t(paths)), relative_floor = relative_floor, absolute_floor = absolute_floor
  )
  contract <- list(
    schema_version = "glofas_part4_normal_driver_prior_v1",
    source = "part3_recursive_quantile_mixture_joint_al_moment_match",
    driver_contract_hash = app_latent_path_contract_hash(
      list(
        model_family = part3_result$model_family,
        future_dates = as.character(dates),
        particles = part3_result$particles,
        posterior_draws = part3_result$posterior_draws,
        inner_paths_per_draw = part3_result$inner_paths_per_draw,
        copula_contract = part3_result$copula_contract,
        source_sha256 = source_sha
      ),
      "glofas_part3_qmix_driver_"
    ),
    source_fit_sha256 = source_sha,
    cutoff_date = "2022-12-25",
    future_dates = as.character(dates),
    response_scale = "log1p",
    n_paths = ncol(paths),
    horizon = nrow(paths),
    component = "usgs",
    replace_future_y_working_likelihood = TRUE,
    ensemble_used_to_build_prior = FALSE,
    future_truth_used_to_build_prior = FALSE,
    seed = as.integer(part3_result$seed),
    covariance_regularization = stabilized$diagnostics,
    selection_eligible = FALSE,
    article_authority_eligible = FALSE
  )
  contract$contract_hash <- app_latent_path_contract_hash(
    contract, "glofas_part4_normal_driver_prior_"
  )
  structure(
    list(
      mean = rowMeans(paths),
      covariance = stabilized$covariance,
      precision = stabilized$precision,
      replace_future_y_working_likelihood = TRUE,
      source = contract$source,
      contract_hash = contract$contract_hash,
      contract = contract
    ),
    class = c("glofas_part4_normal_driver_prior", "list")
  )
}
