source("application/R/single_qdesn_1300_preflight_v1.R")
ct <- sq1300_contract("application/config/single_qdesn_1300_preflight_v1.json")
w <- sq1300_windows(ct)
stopifnot(identical(w$context, 7201:7700), identical(w$internal_fit, 7701:8700),
  identical(w$validation$target_index, 8701:9000), identical(w$final_fit, 7701:9000),
  identical(w$evaluation$target_index, 9001:9990), identical(w$unused, 9991:10000),
  max(w$evaluation$origin_id) == 33L, w$evaluation$lead[500L] == 20L,
  !any(w$context %in% w$final_fit), !any(w$final_fit %in% w$evaluation$target_index))

# Scalar random walk, checked against the joint Gaussian conditioning formula.
state <- list(GG = matrix(1), FF = 1, W = matrix(.5), m0 = 0, C0 = matrix(0))
y <- c(2, -1, 3, .5)
map <- sq1300_map(2L, 4L, 2L)
fit <- sq1300_kalman(y, map, state, 1)
for (i in seq_len(nrow(map))) {
  o <- map$origin_index[[i]]
  t <- map$target_index[[i]]
  h <- seq_len(o)
  V <- outer(h, h, pmin) * .5 + diag(o)
  cross <- h * .5
  stopifnot(isTRUE(all.equal(unname(fit[i, ]), c(
    sum(cross * solve(V, y[h])), sqrt(t * .5 + 1 - sum(cross * solve(V, cross)))),
    tolerance = 1e-12)))
}
y2 <- y; y2[3:4] <- c(9, 10)
new <- sq1300_kalman(y2, map, state, 1)
stopifnot(identical(new[1:2, ], fit[1:2, ]), any(new[3:4, ] != fit[3:4, ]))
auto <- sq1300_kalman(y, map, state, 1, prior_steps = 12L)
stopifnot(!identical(auto, fit))

q <- qnorm(.25, fit[, "mean"], fit[, "sd"])
draws <- cbind(q - 1, q, q + 1)
s <- sq1300_forecast_metrics(q, c(8, -8, 8, -8), y, .25, map, draws, fit)
overall <- subset(s$summary, scope == "overall")
stopifnot(overall$pointwise_truth_coverage == 1, overall$hit_rate == .5,
  abs(overall$oracle_regret) < 1e-12, overall$quantile_rmse == 0,
  sum(s$summary$scope == "lead") == 2L)
none <- sq1300_forecast_metrics(q, rep(0, 4L), y, .25, map, draws)
stopifnot(is.na(none$summary$pointwise_truth_coverage[[1L]]),
  is.na(none$summary$oracle_gap_closed[[1L]]))
stopifnot(sq1300_fit_metrics(q, draws, q, 1:4)$pointwise_coverage == 1)
scores <- sq1300_score_draws(y, cbind(y, y + 1, y - 1), .25)
stopifnot(identical(unname(scores$draws), c(0, .75, .25)), scores$summary$score_median == .25,
  scores$summary$mean_inside_95)
check <- function(a, b, sd, tau) {
  set.seed(11)
  abs(mean(sq1300_check(rnorm(100000L, b, sd), a, tau)) -
    sq1300_normal_risk(a, b, sd, tau)) < .01
}
stopifnot(check(2, .25, 1.5, .1), check(0, .25, 1.5, .95))
bad <- map; bad$target_index[1L] <- 2L
reject <- function(x) inherits(try(force(x), silent = TRUE), "try-error")
stopifnot(reject(sq1300_kalman(y, bad, state, 1)),
  reject(sq1300_forecast_metrics(q, y, y, .25, bad)),
  reject(sq1300_bands(draws[-1L, ], q)), reject(sq1300_fit_metrics(q, draws, q, c(1L, 1L, 3:4))))
p <- tempfile(fileext = ".json")
x <- ct; x$launch_authorized <- TRUE
jsonlite::write_json(x, p, auto_unbox = TRUE)
stopifnot(reject(sq1300_contract(p)))
cat("Single QDESN T1300 geometry, Gaussian conditioning, metrics and fail-closed gates: PASS\n")
