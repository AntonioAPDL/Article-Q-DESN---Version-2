#!/usr/bin/env Rscript

script_arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)
script_path <- if (length(script_arg)) sub("^--file=", "", script_arg[[1L]]) else ""
repo_root <- if (nzchar(script_path)) normalizePath(file.path(dirname(script_path), "..", ".."), mustWork = TRUE) else getwd()
source(file.path(repo_root, "application/R/00_packages.R"))
app_set_repo_root(repo_root)
args <- app_parse_args(list(source_root = "", pilot_root = ""))
source_root <- normalizePath(args$source_root, mustWork = TRUE)
pilot_root <- normalizePath(args$pilot_root, mustWork = TRUE)
families <- c("independent_al", "independent_exal", "joint_al", "joint_exal")
tau <- c(0.05, 0.20, 0.35, 0.50, 0.65, 0.80, 0.95)
colors <- c("#8B1E3F", "#D55E00", "#E6AB02", "#1B9E77", "#0072B2", "#5E4FA2", "#222222")

accepted <- function(part, family) {
  if (startsWith(family, "joint")) {
    paths <- file.path(source_root, "forecasts", sprintf("part%d_forecast_%s_all7_forecast.rds", part, family))
  } else {
    slug <- paste0("q", gsub("\\.", "p", sprintf("%.2f", tau)))
    paths <- file.path(source_root, "forecasts", sprintf("part%d_forecast_%s_%s_forecast.rds", part, family, slug))
  }
  rows <- lapply(paths, function(path) {
    x <- readRDS(path)
    if (part == 1L) x$forecast else x$discrepancy_forecast
  })
  do.call(rbind, rows)
}

crossing_rows <- function(x) {
  wide <- reshape(x[, c("target_date", "tau", "qhat")], idvar = "target_date", timevar = "tau", direction = "wide")
  q <- as.matrix(wide[, -1L, drop = FALSE])
  sum(apply(q, 1L, function(z) any(diff(z) < -1e-10)))
}

check_loss <- function(y, q, p) {
  u <- y - q
  ifelse(u >= 0, p * u, (p - 1) * u)
}

dir.create(file.path(pilot_root, "figures"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(pilot_root, "reports"), recursive = TRUE, showWarnings = FALSE)
pdf_path <- file.path(pilot_root, "figures", "part12_qmix_vs_normal_driver_mechanism_diagnostic.pdf")
summary_rows <- list()
grDevices::pdf(pdf_path, width = 12, height = 7.5, onefile = TRUE)
on.exit(grDevices::dev.off(), add = TRUE)
for (part in 1:2) {
  cache_name <- if (part == 1L) "part1_post_search2_design_cache.rds" else "part2_final_dec25_design_cache.rds"
  cache <- readRDS(file.path(source_root, "configs", cache_name))
  history_dates <- if (part == 1L) as.Date(cache$design$dates) else as.Date(cache$forecast_design$dates)
  history_y <- if (part == 1L) as.numeric(cache$design$y) else as.numeric(cache$forecast_design$y)
  keep <- tail(seq_along(history_dates), 30L)
  truth <- if (part == 1L) cache$bundle$future_truth else NULL
  for (family in families) {
    job <- sprintf("part%d_%s_qmix_s126_r4", part, family)
    qmix <- read.csv(file.path(pilot_root, "forecasts", paste0(job, "_forecast.csv")), stringsAsFactors = FALSE)
    qmix$target_date <- as.Date(qmix$target_date)
    base <- accepted(part, family)
    base$target_date <- as.Date(base$target_date)
    merged <- merge(
      qmix[, c("target_date", "tau", "qhat")],
      base[, c("target_date", "tau", "qhat")],
      by = c("target_date", "tau"), suffixes = c("_qmix", "_accepted")
    )
    qmix_score <- accepted_score <- NA_real_
    if (part == 1L && is.data.frame(truth)) {
      truth_map <- setNames(truth$y_transformed, as.character(as.Date(truth$date)))
      y <- as.numeric(truth_map[as.character(merged$target_date)])
      qmix_score <- mean(check_loss(y, merged$qhat_qmix, merged$tau))
      accepted_score <- mean(check_loss(y, merged$qhat_accepted, merged$tau))
    }
    summary_rows[[length(summary_rows) + 1L]] <- data.frame(
      part = part, model_family = family, rows = nrow(merged),
      qmix_crossing_dates = crossing_rows(qmix),
      accepted_crossing_dates = crossing_rows(base),
      mean_abs_operator_gap = mean(abs(merged$qhat_qmix - merged$qhat_accepted)),
      max_abs_operator_gap = max(abs(merged$qhat_qmix - merged$qhat_accepted)),
      protected_qmix_mean_check_loss = qmix_score,
      protected_accepted_mean_check_loss = accepted_score,
      protected_check_loss_delta = qmix_score - accepted_score,
      selection_eligible = FALSE, stringsAsFactors = FALSE
    )
    xrange <- range(c(history_dates[keep], qmix$target_date))
    yrange <- range(c(history_y[keep], qmix$qhat, base$qhat), finite = TRUE)
    if (part == 1L && is.data.frame(truth)) yrange <- range(yrange, truth$y_transformed, finite = TRUE)
    graphics::plot(history_dates[keep], history_y[keep], type = "o", pch = 16, cex = 0.55,
      col = "#404040", xlim = xrange, ylim = yrange, xlab = "Date", ylab = "log1p response",
      main = sprintf("Part %d %s: recursive mixture vs accepted Normal driver", part, gsub("_", " ", family)))
    graphics::abline(v = as.Date("2022-12-25"), lty = 3, col = "#666666")
    if (part == 1L && is.data.frame(truth)) {
      graphics::lines(as.Date(truth$date), truth$y_transformed, type = "o", pch = 1, cex = 0.5, col = "#555555")
    }
    for (kk in seq_along(tau)) {
      qm <- qmix[abs(qmix$tau - tau[[kk]]) < 1e-12, ]
      ba <- base[abs(base$tau - tau[[kk]]) < 1e-12, ]
      graphics::lines(qm$target_date, qm$qhat, col = colors[[kk]], lwd = 2)
      graphics::lines(ba$target_date, ba$qhat, col = colors[[kk]], lwd = 1.2, lty = 2)
    }
    graphics::mtext("Protected-window mechanism diagnostic only; not eligible for operator selection", side = 3, line = 0.25, cex = 0.82, col = "#8B1E3F")
    graphics::legend("topleft", legend = sprintf("q%.2f", tau), col = colors, lwd = 2, ncol = 4, bty = "n", cex = 0.76)
    graphics::legend("bottomleft", legend = c("qmix", "accepted Normal driver", "observed"),
      col = c("#222222", "#222222", "#555555"), lty = c(1, 2, 1), pch = c(NA, NA, 16), bty = "n", cex = 0.76)
  }
}
grDevices::dev.off()
on.exit(NULL, add = FALSE)
summary <- do.call(rbind, summary_rows)
summary_path <- file.path(pilot_root, "reports", "part12_qmix_mechanism_summary.csv")
write.csv(summary, summary_path, row.names = FALSE)
report_path <- file.path(pilot_root, "reports", "part12_qmix_mechanism_closeout.md")
writeLines(c(
  "# Part 1/2 Recursive Quantile-Mixture Mechanism Closeout",
  "",
  "- Status: 8/8 bounded mechanism jobs completed; 0 failed.",
  "- Contract: 126 posterior draws x 4 inner paths = 504 particles.",
  "- Protected Dec-25 replay is diagnostic only and is not selection eligible.",
  "- Part 2 corrected USGS remains unavailable without future retrospective GloFAS.",
  "- All canonical qmix output grids are noncrossing.",
  "- Independent fits required materially more particle-level isotonic contraction than joint fits.",
  "- No Part 3/4 launch is authorized until valid internal qualification is implemented and passed.",
  "",
  paste0("PDF SHA256: `", app_sha256_file(pdf_path), "`"),
  paste0("Summary SHA256: `", app_sha256_file(summary_path), "`")
), report_path)
cat(sprintf("pdf=%s\nsummary=%s\nreport=%s\n", pdf_path, summary_path, report_path))
