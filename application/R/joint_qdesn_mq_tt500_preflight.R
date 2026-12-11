# Matched window roles are separate from the DGP's full simulated trajectory.
app_joint_mq_window <- function(size = c("T500", "T1300")) {
  size <- match.arg(size)
  fit <- if (size == "T500") 500L else 1300L
  inner <- if (size == "T500") 410L else 1000L
  cutoff <- 11000L
  first <- cutoff - fit + 1L
  list(size = size, desn_washout_rows = 500L, fit_rows = fit,
    inner_training_rows = inner, calibration_max_lead = 30L,
    calibration_origin_stride = 30L, protected_validation_rows = 1000L,
    washout = seq.int(first - 500L, first - 1L),
    fit = seq.int(first, cutoff), inner = seq.int(first, length.out = inner),
    validation = seq.int(first + inner, cutoff),
    protected = seq.int(cutoff + 1L, length.out = 990L))
}

app_joint_mq_window_map <- function(rows) {
  stopifnot(length(rows) > 0L, length(rows) %% 30L == 0L,
    all(diff(rows) == 1L))
  data.frame(origin_index = rep(seq_len(length(rows) %/% 30L), each = 30L),
    horizon = rep(seq_len(30L), length.out = length(rows)),
    full_time_index = rows)
}

app_joint_mq_tt500_dgp_row <- function(row) {
  window <- app_joint_mq_window("T500")
  stopifnot(nrow(row) == 1L, row$simulated_length ==
    tail(window$fit, 1L) + window$protected_validation_rows)
  row$analysis_window_length <- length(window$washout) + window$fit_rows +
    window$protected_validation_rows
  row$washout_length <- tail(window$washout, 1L)
  row$desn_washout_length <- window$desn_washout_rows
  row$train_length <- row$fit_length <- window$fit_rows
  row$test_length <- row$validation_length <- window$protected_validation_rows
  row$forecast_origin_stride <- window$calibration_origin_stride
  row$max_lead <- window$calibration_max_lead
  app_joint_qdesn_validate_simulation_registry(row)
  row
}

app_joint_mq_tt500_selector <- function(fixture, protected_seed) {
  window <- app_joint_mq_window("T500")
  stopifnot(length(protected_seed) == 1L, is.finite(protected_seed),
    fixture$seed != protected_seed,
    identical(fixture$detailed_split$full_time_index[
      fixture$detailed_split$role == "fit"], window$fit))
  selector <- app_joint_aoa_selector_fixture(fixture, window)
  stopifnot(identical(selector$detailed_split$full_time_index,
    c(window$washout, window$fit)),
    length(selector$y_history) == tail(window$fit, 1L),
    selector$protected_rows_persisted == 0L,
    identical(app_joint_review_map(app_joint_aoa_forecast_map(selector, window, 1:3)),
      app_joint_review_map(app_joint_mq_window_map(window$validation))))
  selector
}

app_joint_mq_tt500_score_design <- function(fixture, candidate, base, map) {
  window <- app_joint_mq_window("T500")
  keys <- app_joint_review_map(map)
  stopifnot(nrow(map) > 0L, nrow(map) %% window$calibration_max_lead == 0L,
    identical(keys, head(app_joint_review_map(
    app_joint_mq_window_map(window$protected)), nrow(map))))
  keep <- fixture$detailed_split$full_time_index %in%
    c(window$washout, window$fit, map$full_time_index)
  score_fixture <- list(scenario_id = fixture$scenario_id, tau = fixture$tau,
    registry_row = fixture$registry_row, detailed_split = fixture$detailed_split[keep, ],
    y = fixture$y[keep], y_history = fixture$y, true_q = fixture$true_q[keep, , drop = FALSE])
  design <- app_joint_pure_build_design(score_fixture, candidate,
    modifyList(base, window), selector = FALSE)
  stopifnot(identical(design$row_meta$full_time_index[design$train_local], window$fit))
  design$forecast_map <- map
  design
}

app_joint_mq_hit_calibration <- function(map, observed, sorted_y, action, tau, weights) {
  stopifnot(is.matrix(action), is.matrix(sorted_y),
    nrow(action) == nrow(map), ncol(action) == length(tau),
    ncol(sorted_y) == nrow(map), nrow(sorted_y) > 0L,
    length(observed) == nrow(map), length(weights) == length(tau),
    all(weights > 0), all(tau > 0 & tau < 1), all(diff(tau) > 0),
    all(is.finite(action)), all(is.finite(observed)),
    identical(app_joint_review_map(map),
      app_joint_review_map(app_joint_mq_window_map(map$full_time_index))))
  cdf <- function(strict) {
    t(vapply(seq_len(nrow(map)), function(i) {
      # The sealed oracle supplies sorted columns. Do not rescan each column
      # for each action; strict and inclusive rates document ties explicitly.
      findInterval(action[i, ], sorted_y[, i], left.open = strict,
        checkSorted = FALSE, checkNA = FALSE) / nrow(sorted_y)
    }, numeric(length(tau))))
  }
  realized <- action >= observed
  realized_strict <- action > observed
  expected <- cdf(FALSE)
  expected_strict <- cdf(TRUE)
  origins <- unique(map$origin_index)
  horizons <- unique(map$horizon)
  if (length(origins) < 3L) stop("Three complete origins are needed.", call. = FALSE)
  summarize <- function(rows, scope, index) {
    e <- colMeans(expected[rows, , drop = FALSE])
    r <- colMeans(realized[rows, , drop = FALSE])
    data.frame(scope = scope, index = index, tau = c(tau, NA_real_),
      metric = c(rep("hit_rate", length(tau)), "weighted_absolute_hit_gap"),
      n_targets = length(rows),
      realized = c(r, weighted.mean(abs(r - tau), weights)),
      expected = c(e, weighted.mean(abs(e - tau), weights)),
      realized_strict = c(colMeans(realized_strict[rows, , drop = FALSE]), NA_real_),
      expected_strict = c(colMeans(expected_strict[rows, , drop = FALSE]), NA_real_),
      realized_gap = c(r - tau, NA_real_), expected_gap = c(e - tau, NA_real_))
  }
  do.call(rbind, c(list(summarize(seq_len(nrow(map)), "overall", 0L)),
    lapply(horizons, function(h) summarize(which(map$horizon == h), "lead", h)),
    lapply(origins, function(o) summarize(which(map$origin_index == o), "origin", o)),
    lapply(origins[-c(1L, 2L)], function(o) summarize(
      which(map$origin_index %in% seq.int(o - 2L, o)), "rolling_3_origins", o))))
}
