#!/usr/bin/env Rscript

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 3L) {
  stop("Usage: build ... RNNC_UQ_RUNTIME MQ_RUNTIME OUTPUT_DIR", call. = FALSE)
}
rnnc_root <- normalizePath(args[[1L]], mustWork = TRUE)
mq_root <- normalizePath(args[[2L]], mustWork = TRUE)
output_dir <- args[[3L]]
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

suppressPackageStartupMessages({
  library(ggplot2)
  library(gridExtra)
  library(matrixStats)
})
script_arg <- commandArgs(FALSE)[grep("^--file=", commandArgs(FALSE))]
script_path <- normalizePath(sub("^--file=", "", script_arg[[1L]]),
  mustWork = TRUE)
control_root <- normalizePath(file.path(dirname(script_path), "..", ".."),
  mustWork = TRUE)
sys.source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_regime_rnnc_calibration_v2_bootstrap.R"),
  envir = environment())
sys.source(file.path(control_root, "application", "R",
  "joint_qdesn_regime_rnnc_winner_final_comparison_v1.R"),
  envir = environment())
sys.source(file.path(control_root, "application", "R",
  "joint_qdesn_regime_rnnc_posterior_uq_v1.R"),
  envir = environment())

read_csv <- function(path) utils::read.csv(path, stringsAsFactors = FALSE,
  check.names = FALSE)
sha256 <- function(path) tolower(unname(tools::sha256sum(path)))
summarize_array <- function(x, tau, scope) {
  do.call(rbind, lapply(seq_along(tau), function(k) {
    values <- x[, k, , drop = FALSE]
    dim(values) <- c(dim(x)[1L], dim(x)[3L])
    intervals <- matrixStats::rowQuantiles(values,
      probs = c(.025, .5, .975))
    data.frame(scope = scope, row = seq_len(nrow(values)), tau = tau[[k]],
      mean = rowMeans(values), lower_95 = intervals[, 1L],
      median = intervals[, 2L], upper_95 = intervals[, 3L],
      stringsAsFactors = FALSE)
  }))
}

rnnc_actions_path <- file.path(rnnc_root, "posterior_quantile_actions.rds")
rnnc_score_path <- file.path(rnnc_root, "posterior_score_summary.csv")
rnnc_check_path <- file.path(rnnc_root, "posterior_check_loss_summary.csv")
rnnc_mq_audit_path <- file.path(rnnc_root, "mq_score_mean_interval_audit.csv")
stopifnot(file.exists(rnnc_actions_path), file.exists(rnnc_score_path),
  file.exists(rnnc_check_path), file.exists(rnnc_mq_audit_path))
rnnc <- readRDS(rnnc_actions_path)
rnnc_score <- read_csv(rnnc_score_path)
rnnc_check <- read_csv(rnnc_check_path)
mq_score_audit <- read_csv(rnnc_mq_audit_path)

design <- readRDS(file.path(mq_root, "design.rds"))
oracle <- readRDS(file.path(mq_root, "oracle_bank.rds"))
score_summary <- read_csv(file.path(mq_root, "final_score_summary.csv"))
score_plan <- read_csv(file.path(mq_root, "score_plan.csv"))
mcmc_plan <- read_csv(file.path(mq_root, "mcmc_plan.csv"))
tau <- as.numeric(design$tau)
weights <- as.numeric(oracle$weights)

mcmc <- score_summary[score_summary$inference_method == "mcmc", , drop = FALSE]
best <- mcmc[which.min(mcmc$canonical_origin_marginal_dgp_integrated_acrps),
  , drop = FALSE]
score_row <- score_plan[score_plan$inference_method == "mcmc" &
  score_plan$model_id == best$model_id &
  score_plan$likelihood_family == best$likelihood_family, , drop = FALSE]
stopifnot(nrow(best) == 1L, nrow(score_row) == 1L)
score_worker <- file.path(mq_root, "score_workers",
  sprintf("worker_%04d", score_row$worker_id))
mq_forecast_draws <- readRDS(file.path(score_worker,
  "posterior_quantile_action.rds"))
mq_forecast <- summarize_array(mq_forecast_draws, tau, "forecast")
mq_forecast_scores <- app_rnnc_uq_score_draws(mq_forecast_draws, oracle,
  tau, weights)

cell <- mcmc_plan[mcmc_plan$model_id == best$model_id &
  mcmc_plan$likelihood_family == best$likelihood_family, , drop = FALSE]
stopifnot(nrow(cell) == 3L)
draw_tables <- lapply(cell$worker_id, function(worker_id) {
  one <- read_csv(gzfile(file.path(mq_root, "mcmc_workers",
    sprintf("worker_%04d", worker_id), "posterior_draws.csv.gz")))
  one[unique(round(seq(1, nrow(one), length.out = 42L))), , drop = FALSE]
})
draws <- do.call(rbind, draw_tables)
beta <- as.matrix(draws[, grep("^beta_", names(draws)), drop = FALSE])
alpha <- as.matrix(draws[, grep("^alpha_", names(draws)), drop = FALSE])
zfit <- design$Z[design$fit_local, , drop = FALSE]
p <- ncol(zfit)
mq_fit_draws <- array(NA_real_, c(nrow(zfit), length(tau), nrow(draws)))
for (k in seq_along(tau)) {
  columns <- seq.int((k - 1L) * p + 1L, k * p)
  values <- zfit %*% t(beta[, columns, drop = FALSE])
  mq_fit_draws[, k, ] <- sweep(values, 2L, alpha[, k], "+")
}
mq_fit <- summarize_array(mq_fit_draws, tau, "fit")
fit_truth <- design$true_q[design$fit_local, , drop = FALSE]
fit_y <- design$y[design$fit_local]
mq_fit_scores <- app_rnnc_uq_fit_score_draws(mq_fit_draws, fit_y, fit_truth,
  tau, weights)

rnnc_fit <- rnnc$fit_summary
rnnc_forecast <- rnnc$forecast_summary
rnnc_forecast_row <- rnnc_score[rnnc_score$scope == "forecast" &
  rnnc_score$metric == "dgp_integrated_acrps", , drop = FALSE]
stopifnot(nrow(rnnc_forecast_row) == 1L)

score_plot <- mq_score_audit
score_plot$model <- paste(ifelse(score_plot$fit_structure == "joint", "Joint",
  "Independent"), score_plot$likelihood_family, "MQ-DESN")
score_plot <- score_plot[, c("model", "canonical_action_score", "mean", "median",
  "lower_95", "upper_95", "mean_inside_95")]
score_plot <- rbind(score_plot, data.frame(model = "Tuned RNNC",
  canonical_action_score = rnnc_forecast_row$canonical_action,
  mean = rnnc_forecast_row$mean, median = rnnc_forecast_row$median,
  lower_95 = rnnc_forecast_row$lower_95,
  upper_95 = rnnc_forecast_row$upper_95,
  mean_inside_95 = rnnc_forecast_row$mean_inside_95))
score_plot$model <- factor(score_plot$model, levels = rev(c(
  "Independent AL MQ-DESN", "Joint AL MQ-DESN",
  "Independent exAL MQ-DESN", "Joint exAL MQ-DESN", "Tuned RNNC")))
write.csv(score_plot, file.path(output_dir, "score_mean_interval_audit.csv"),
  row.names = FALSE)

mq_expected <- attr(mq_forecast_scores, "expected_check")
mq_realized <- attr(mq_forecast_scores, "realized_check")
mq_fit_realized <- attr(mq_fit_scores, "realized_check")
mq_check <- do.call(rbind, lapply(seq_along(tau), function(k) {
  rbind(
    cbind(model = "Best MQ-DESN", scope = "forecast", basis = "dgp_expected",
      tau = tau[[k]], canonical_action = NA_real_,
      app_rnnc_uq_summary(mq_expected[, k])),
    cbind(model = "Best MQ-DESN", scope = "forecast", basis = "realized",
      tau = tau[[k]], canonical_action = NA_real_,
      app_rnnc_uq_summary(mq_realized[, k])),
    cbind(model = "Best MQ-DESN", scope = "fit", basis = "realized",
      tau = tau[[k]], canonical_action = NA_real_,
      app_rnnc_uq_summary(mq_fit_realized[, k])))
}))
rnnc_check$model <- "Tuned RNNC"
check_plot <- rbind(rnnc_check[, names(mq_check)], mq_check)
write.csv(check_plot, file.path(output_dir, "check_loss_intervals.csv"),
  row.names = FALSE)

acrps_intervals <- rbind(
  cbind(model = "Tuned RNNC", window = "Forecast: DGP-integrated",
    rnnc_score[rnnc_score$scope == "forecast" &
      rnnc_score$metric == "dgp_integrated_acrps",
      c("mean", "median", "lower_95", "upper_95")]),
  cbind(model = "Tuned RNNC", window = "Forecast: realized",
    rnnc_score[rnnc_score$scope == "forecast" &
      rnnc_score$metric == "realized_acrps",
      c("mean", "median", "lower_95", "upper_95")]),
  cbind(model = "Tuned RNNC", window = "Fit: realized",
    rnnc_score[rnnc_score$scope == "fit" &
      rnnc_score$metric == "realized_acrps",
      c("mean", "median", "lower_95", "upper_95")]),
  cbind(model = "Best MQ-DESN", window = "Forecast: DGP-integrated",
    app_rnnc_uq_summary(mq_forecast_scores$dgp_integrated_acrps)[,
      c("mean", "median", "lower_95", "upper_95")]),
  cbind(model = "Best MQ-DESN", window = "Forecast: realized",
    app_rnnc_uq_summary(mq_forecast_scores$realized_acrps)[,
      c("mean", "median", "lower_95", "upper_95")]),
  cbind(model = "Best MQ-DESN", window = "Fit: realized",
    app_rnnc_uq_summary(mq_fit_scores$realized_acrps)[,
      c("mean", "median", "lower_95", "upper_95")]))
write.csv(acrps_intervals, file.path(output_dir, "acrps_intervals.csv"),
  row.names = FALSE)

metric_draws <- function(q, truth, model, scope) {
  do.call(rbind, lapply(seq_along(tau), function(k) {
    values <- vapply(seq_len(dim(q)[3L]), function(draw) {
      sqrt(mean((q[, k, draw] - truth[, k])^2))
    }, numeric(1L))
    cbind(model = model, scope = scope, tau = tau[[k]],
      app_rnnc_uq_summary(values))
  }))
}
metric_intervals <- rbind(
  metric_draws(rnnc$fit_q, fit_truth, "Tuned RNNC", "fit"),
  metric_draws(rnnc$forecast_q, oracle$true_q, "Tuned RNNC", "forecast"),
  metric_draws(mq_fit_draws, fit_truth, "Best MQ-DESN", "fit"),
  metric_draws(mq_forecast_draws, oracle$true_q, "Best MQ-DESN", "forecast"))
write.csv(metric_intervals, file.path(output_dir,
  "per_quantile_rmse_intervals.csv"), row.names = FALSE)

theme_report <- theme_minimal(base_size = 10) +
  theme(panel.grid.minor = element_blank(),
    plot.title = element_text(face = "bold", size = 13),
    plot.subtitle = element_text(color = "#444444"),
    strip.text = element_text(face = "bold"), legend.position = "bottom")
colors <- c(`Tuned RNNC` = "#C44E52", `Best MQ-DESN` = "#1B6CA8")

p_score <- ggplot(score_plot, aes(x = mean, y = model)) +
  geom_errorbar(aes(xmin = lower_95, xmax = upper_95), orientation = "y",
    width = .16, color = "#4B6A88", linewidth = .7) +
  geom_point(aes(color = grepl("RNNC", model)), size = 3) +
  geom_point(aes(x = canonical_action_score), shape = 23, size = 3,
    fill = "white", color = "#111111") +
  scale_color_manual(values = c(`FALSE` = "#1B6CA8", `TRUE` = "#C44E52"),
    guide = "none") +
  labs(title = "Posterior score means, 95% credible intervals, and canonical actions",
    subtitle = paste("Circles and bars summarize draw-wise scores. Open diamonds",
      "are scores of canonical posterior-mean quantile actions."),
    x = "DGP-integrated finite-grid aCRPS (lower is better)", y = NULL) +
  theme_report

score_table <- score_plot
score_table$model <- as.character(score_table$model)
score_table <- score_table[order(score_table$mean), , drop = FALSE]
score_table$canonical_action_score <- sprintf("%.6f", score_table$canonical_action_score)
score_table$mean <- sprintf("%.6f", score_table$mean)
score_table$median <- sprintf("%.6f", score_table$median)
score_table$interval <- sprintf("[%.6f, %.6f]", score_table$lower_95,
  score_table$upper_95)
score_table$mean_inside_95 <- ifelse(score_table$mean_inside_95, "yes", "no")
score_table <- score_table[, c("model", "canonical_action_score", "mean",
  "median", "interval", "mean_inside_95")]
names(score_table) <- c("Model", "Canonical", "Posterior mean", "Median",
  "95% interval", "Mean inside")
table_grob <- tableGrob(score_table, rows = NULL,
  theme = ttheme_minimal(base_size = 8,
    core = list(fg_params = list(hjust = 0, x = .03)),
    colhead = list(fg_params = list(fontface = "bold"))))

check_plot$panel <- ifelse(check_plot$scope == "fit", "Fit: realized",
  ifelse(check_plot$basis == "dgp_expected", "Forecast: DGP-expected",
    "Forecast: realized"))
p_check <- ggplot(check_plot, aes(tau, mean, color = model,
  group = model)) +
  geom_ribbon(aes(ymin = lower_95, ymax = upper_95, fill = model),
    alpha = .15, color = NA) +
  geom_line(linewidth = .8) + geom_point(size = 2) +
  facet_wrap(~panel, ncol = 1, scales = "free_y") +
  scale_color_manual(values = colors) + scale_fill_manual(values = colors) +
  scale_x_continuous(breaks = tau) +
  labs(title = "Fit and forecast check loss by quantile",
    subtitle = "Lines are posterior means; ribbons are equal-tail 95% credible intervals.",
    x = "Quantile level", y = "Check loss", color = NULL,
    fill = NULL) + theme_report

p_acrps <- ggplot(acrps_intervals, aes(mean, model, color = model)) +
  geom_errorbar(aes(xmin = lower_95, xmax = upper_95), orientation = "y",
    width = .18, linewidth = .7) +
  geom_point(size = 2.6) +
  facet_wrap(~window, scales = "free_x", ncol = 1) +
  scale_color_manual(values = colors, guide = "none") +
  labs(title = "Finite-grid aCRPS posterior summaries",
    subtitle = "Dots are posterior means; bars are equal-tail 95% credible intervals.",
    x = "aCRPS (lower is better)", y = NULL) + theme_report

p_rmse <- ggplot(metric_intervals, aes(tau, mean, color = model,
  group = model)) +
  geom_ribbon(aes(ymin = lower_95, ymax = upper_95, fill = model),
    alpha = .15, color = NA) +
  geom_line(linewidth = .8) + geom_point(size = 2) +
  facet_wrap(~scope, scales = "free_y") +
  scale_color_manual(values = colors) + scale_fill_manual(values = colors) +
  scale_x_continuous(breaks = tau) +
  labs(title = "Per-quantile oracle RMSE",
    subtitle = paste("Fit truth is one-step conditional; forecast truth is",
      "the recursive horizon-specific DGP oracle."),
    x = "Quantile level", y = "RMSE", color = NULL, fill = NULL) +
  theme_report

path_page <- function(scope, label, indices) {
  rn <- if (scope == "fit") rnnc_fit else rnnc_forecast
  mq <- if (scope == "fit") mq_fit else mq_forecast
  truth <- if (scope == "fit") fit_truth else oracle$true_q
  observed <- if (scope == "fit") fit_y else oracle$observed_y
  rows <- do.call(rbind, lapply(seq_along(tau), function(k) {
    r <- rn[rn$tau == tau[[k]] & rn$row %in% indices, , drop = FALSE]
    m <- mq[mq$tau == tau[[k]] & mq$row %in% indices, , drop = FALSE]
    r <- r[match(indices, r$row), , drop = FALSE]
    m <- m[match(indices, m$row), , drop = FALSE]
    data.frame(x = seq_along(indices),
      tau = sprintf("tau = %.2f", tau[[k]]), observed = observed[indices],
      truth = truth[indices, k], rnnc_mean = r$mean,
      rnnc_lower = r$lower_95, rnnc_upper = r$upper_95,
      mq_mean = m$mean, mq_lower = m$lower_95, mq_upper = m$upper_95)
  }))
  ggplot(rows, aes(x)) +
    geom_point(aes(y = observed), color = "#AAAAAA", alpha = .4, size = .6) +
    geom_ribbon(aes(ymin = mq_lower, ymax = mq_upper),
      fill = colors[["Best MQ-DESN"]], alpha = .16) +
    geom_ribbon(aes(ymin = rnnc_lower, ymax = rnnc_upper),
      fill = colors[["Tuned RNNC"]], alpha = .13) +
    geom_line(aes(y = truth), color = "#111111", linewidth = .75) +
    geom_line(aes(y = mq_mean, color = "Best MQ-DESN"), linewidth = .6) +
    geom_line(aes(y = rnnc_mean, color = "Tuned RNNC"), linewidth = .6) +
    facet_wrap(~tau, ncol = 2, scales = "free_y") +
    scale_color_manual(values = colors) +
    labs(title = paste(ifelse(scope == "fit", "Fit", "Forecast"), "-", label),
      subtitle = paste("Black is DGP truth. Colored lines are posterior means;",
        "shaded regions are 95% credible bands for quantile actions."),
      x = "Position in displayed section", y = "Response", color = NULL) +
    theme_report
}

fit_sections <- list(`early rows 1-120` = 1:120,
  `middle rows 591-710` = 591:710,
  `late rows 1181-1300` = 1181:1300)
forecast_sections <- list(`first 30-step origin` = 1:30,
  `middle 30-step origin (17)` = (16 * 30 + 1):(17 * 30),
  `last 30-step origin (33)` = (32 * 30 + 1):(33 * 30))

pdf_path <- file.path(output_dir,
  "tuned_rnnc_vs_best_mq_posterior_uq_comparison_atlas.pdf")
grDevices::cairo_pdf(pdf_path, width = 11, height = 8.5, onefile = TRUE)
grid.arrange(p_score, table_grob, ncol = 1, heights = c(2.2, 1.2),
  top = grid::textGrob("RNNC and MQ-DESN posterior uncertainty comparison",
    gp = grid::gpar(fontsize = 17, fontface = "bold")))
print(p_acrps)
print(p_check)
print(p_rmse)
for (name in names(fit_sections)) print(path_page("fit", name,
  fit_sections[[name]]))
for (name in names(forecast_sections)) print(path_page("forecast", name,
  forecast_sections[[name]]))
grid::grid.newpage()
notes <- c(
  paste("Both methods use the same 500-row context, 1,300-row fit window,",
    "and 990 evaluation cases (33 origins by 30 recursive horizons)."),
  paste("RNNC intervals condition on the selected architecture, KDE margin,",
    "and fixed 100-member equal-weight reservoir ensemble. Each outer draw",
    "uses paired lambda/beta draws held fixed over all recursive horizons."),
  paste("Two antithetic innovations per reservoir member integrate each RNNC",
    "quantile action. They are inner predictive integration, not additional",
    "posterior draws."),
  paste("A canonical-action score is S(E[q | data]); a posterior mean score is",
    "E[S(q) | data]. These are different estimands. The interval belongs to",
    "the latter, so the plot uses its mean as the circle and shows the former",
    "as a separate open diamond."),
  paste("Equal-tail intervals are not guaranteed to contain a mean for every",
    "skewed distribution. The accompanying audit records the check rather",
    "than imposing it as a mathematical identity."))
wrapped <- paste(vapply(notes, function(x) paste(strwrap(x, 96L),
  collapse = "\n"), character(1L)), collapse = "\n\n")
grid::grid.text("Interpretation and uncertainty boundaries", x = .07, y = .93,
  just = c("left", "top"),
  gp = grid::gpar(fontsize = 16, fontface = "bold"))
grid::grid.text(wrapped, x = .07, y = .86, just = c("left", "top"),
  gp = grid::gpar(fontsize = 11.5, lineheight = 1.35))
dev.off()

sources <- c(rnnc_actions_path, rnnc_score_path, rnnc_check_path,
  rnnc_mq_audit_path, file.path(mq_root, "design.rds"),
  file.path(mq_root, "oracle_bank.rds"),
  file.path(mq_root, "final_score_summary.csv"),
  file.path(score_worker, "posterior_quantile_action.rds"))
write.csv(data.frame(path = sources, size_bytes = file.info(sources)$size,
  sha256 = vapply(sources, sha256, character(1L))),
  file.path(output_dir, "source_manifest.csv"), row.names = FALSE)
outputs <- c(pdf_path, file.path(output_dir, "score_mean_interval_audit.csv"),
  file.path(output_dir, "check_loss_intervals.csv"),
  file.path(output_dir, "acrps_intervals.csv"),
  file.path(output_dir, "per_quantile_rmse_intervals.csv"))
write.csv(data.frame(path = outputs, size_bytes = file.info(outputs)$size,
  sha256 = vapply(outputs, sha256, character(1L))),
  file.path(output_dir, "output_manifest.csv"), row.names = FALSE)
cat(pdf_path, "\n")
