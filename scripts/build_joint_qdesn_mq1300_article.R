#!/usr/bin/env Rscript
# Render only compact, frozen evidence. No fitting or forecast functions.

args <- commandArgs(TRUE)
stopifnot(length(args) == 2L, getRversion() == numeric_version("4.6.0"))
root <- normalizePath(args[[1L]], mustWork = TRUE)
out <- args[[2L]]
prefix <- "joint_qdesn_mq1300_"
dir.create(file.path(out, "tables"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(out, "figures", "joint_qdesn_simulation"),
  recursive = TRUE, showWarnings = FALSE)
read <- function(name) utils::read.csv(file.path(root, "tables",
  paste0(prefix, name, ".csv")), stringsAsFactors = FALSE)
write_tex <- function(name, text) writeLines(text, file.path(out, "tables",
  paste0(prefix, name, ".tex")), useBytes = TRUE)
mq <- read("mq_score_summary")
rn <- read("rnnc_score_summary")
cov <- read("functional_coverage_summary")
scenarios <- c(normal_bridge = "Gaussian", laplace_bridge = "Laplace",
  gaussian_mixture_bridge = "Gaussian mixture", asymmetric_laplace_tail = "Asymmetric tails",
  student_t_location_scale = "Student-$t$", persistent_heavy_tail = "Persistent heavy tails",
  regime_shift = "Regime shift", nonlinear_reservoir_friendly = "Nonlinear reservoir")
models <- c(independent_qdesn_rhs = "Q--DESN AL", joint_qdesn_rhs = "MQ--DESN AL",
  independent_exqdesn_rhs = "Q--DESN exAL", joint_exqdesn_rhs = "MQ--DESN exAL")
model_names <- names(models)
scenario_names <- names(scenarios)
stopifnot(nrow(mq) == 64L, nrow(rn) == 8L, nrow(cov) == 1296L)
mcmc <- subset(mq, inference_method == "mcmc")
ordered <- mcmc[match(
  as.vector(outer(model_names, scenario_names, paste, sep = "|")),
  paste(mcmc$model_id, mcmc$scenario_id, sep = "|")), ]
stopifnot(!anyNA(ordered$posterior_score_mean))
rn <- rn[match(scenario_names, rn$scenario_id), ]
pdf_name <- paste0("figures/joint_qdesn_simulation/", prefix, "forecast.pdf")
grDevices::pdf(file.path(out, pdf_name), width = 8.1, height = 5.1,
  timestamp = FALSE, producer = FALSE, useDingbats = FALSE,
  title = "Multiquantile simulation forecast scores")
graphics::par(mfrow = c(2, 4), mar = c(2.75, 4.03, 1.85, .55),
  oma = c(.15, 0, .05, 0), mgp = c(1.2, .38, 0), tcl = -.2, family = "Helvetica")
col <- c("#21646C", "#21646C", "#9A492F", "#9A492F")
for (s in scenario_names) {
  cell <- ordered[ordered$scenario_id == s, ]
  ref <- rn$common_oracle_acrps[rn$scenario_id == s]
  axis_range <- range(cell$posterior_score_lower, cell$posterior_score_mean,
    cell$posterior_score_upper, cell$common_oracle_acrps, ref)
  y <- 4:1
  graphics::plot(NA, xlim = axis_range, ylim = c(.6, 4.4), axes = FALSE,
    xlab = "Oracle aCRPS", ylab = "", main = sub("\\$t\\$", "t", scenarios[[s]]),
    cex.main = .89, cex.lab = .72)
  graphics::axis(1L, cex.axis = .65, col.axis = "#36424A", col = "#8B9296")
  graphics::axis(2L, at = y, labels = sub("--", "-", models, fixed = TRUE),
    las = 1, tick = FALSE, cex.axis = .60, col.axis = "#26323A")
  graphics::abline(h = y, col = "#E6EAEC", lwd = .55)
  graphics::abline(v = ref, col = "#525F66", lty = 3, lwd = 1.15)
  graphics::segments(cell$posterior_score_lower, y + .08, cell$posterior_score_upper,
    y + .08, col = col, lwd = 1.55)
  graphics::points(cell$posterior_score_mean, y + .08, col = col, pch = 19, cex = .68)
  graphics::points(cell$common_oracle_acrps, y - .10, col = col, pch = 5, cex = .68, lwd = 1.15)
}
invisible(grDevices::dev.off())
write_tex("forecast_figure", c(
  "\\begin{figure}[!htbp]", "\\centering",
  paste0("\\includegraphics[width=\\linewidth]{", pdf_name, "}"),
  paste0("\\caption{Forecast performance on eight simulated mechanisms. Filled circles ",
    "and horizontal lines show posterior mean oracle aCRPS and equal-tailed 95\\% ",
    "intervals across MCMC draws. Open diamonds show the score of the canonical ",
    "predictive-mixture action. The dotted line is the RNNC reference action ",
    "on the same DGP oracle. Lower is better; panel scales differ.}"),
  "\\label{fig:joint-qdesn-mixture-forecast}", "\\end{figure}"))
fmt <- function(x, digits = 4L) formatC(x, format = "f", digits = digits)
line <- function(x) paste0(paste(x, collapse = " & "), " \\\\")
tab <- function(name, header, rows, caption, label, columns) {
  write_tex(name, c("\\begin{table}[!htbp]", "\\centering", "\\scriptsize",
    "\\setlength{\\tabcolsep}{1.5pt}",
    paste0("\\begin{tabular}{@{}", columns, "@{}}"), "\\toprule",
    line(header), "\\midrule", rows, "\\bottomrule", "\\end{tabular}",
    paste0("\\caption{", caption, "}"), paste0("\\label{", label, "}"), "\\end{table}"))
}
score_rows <- character()
for (s in scenario_names) {
  for (method in c("mcmc", "vb")) {
    cell <- mq[mq$scenario_id == s & mq$inference_method == method, ]
    cell <- cell[match(model_names, cell$model_id), ]
    intervals <- paste0(fmt(cell$posterior_score_mean), " [", fmt(cell$posterior_score_lower),
      ", ", fmt(cell$posterior_score_upper), "]")
    score_rows <- c(score_rows, line(c(
      if (method == "mcmc") scenarios[[s]] else "", toupper(method), intervals)),
      line(c("", "Action", fmt(cell$common_oracle_acrps))))
  }
}
tab("compact_scores", c("Mechanism", "Summary", unname(models)), score_rows,
  paste0("Oracle aCRPS over the 990 forecast targets. VB and MCMC rows show ",
    "draw-wise means and central 95\\% intervals. Each Action row scores the ",
    "canonical predictive-mixture forecast from the inference method immediately above it."),
  "tab:joint-qdesn-mixture-scores", "llrrrr")

pooled <- subset(cov, level_type == "pooled_acrps_weighted")
diag_rows <- character()
for (s in scenario_names) {
  cell <- ordered[ordered$scenario_id == s, ]
  d <- pooled[pooled$scenario_id == s & pooled$inference_method == "mcmc", ]
  fit <- d[d$scope == "fit", ]; forecast <- d[d$scope == "forecast", ]
  fit <- fit[match(model_names, fit$model_id), ]
  forecast <- forecast[match(model_names, forecast$model_id), ]
  diag_rows <- c(diag_rows, line(c(scenarios[[s]], "Fit RMSE", fmt(cell$posterior_fit_rmse_mean, 3L))),
    line(c("", "Coverage (fit / fcst)",
      paste0(fmt(100 * fit$coverage_95, 1L), " / ", fmt(100 * forecast$coverage_95, 1L)))),
    line(c("", "Fit crossings", fmt(cell$fit_raw_crossing_pairs_mean, 1L))))
}
tab("compact_diagnostics", c("Mechanism", "Diagnostic", unname(models)), diag_rows,
  paste0("MCMC quantile diagnostics. Fit RMSE averages draw-wise errors against the ",
    "one-step conditional quantiles. Coverage reports the percentage of true quantiles ",
    "within marginal 95\\% bands, pooled with the aCRPS weights for fitted and forecast ",
    "targets. Fit crossings count adjacent reversals before ordering, averaged over draws. ",
    "Saved canonical forecast grids are ordered; raw readout forecast crossings are unavailable."),
  "tab:joint-qdesn-mixture-diagnostics", "llrrrr")
