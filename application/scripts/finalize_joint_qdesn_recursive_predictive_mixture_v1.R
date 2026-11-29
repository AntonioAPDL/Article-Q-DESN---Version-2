#!/usr/bin/env Rscript

source("application/scripts/_joint_qdesn_recursive_predictive_mixture_bootstrap.R")
args <- app_parse_args(list(root = ""))
root <- app_resolve_path(args$root, must_work = TRUE)
contract <- app_joint_qmix_read_contract(file.path(root, "frozen_contract.csv"))
plan <- app_read_csv(file.path(root, "worker_plan.csv"))
dirs <- vapply(plan$worker_id, function(id) app_joint_qmix_worker_dir(root, id), character(1L))
if (!all(file.exists(file.path(dirs, "DONE"))) || any(file.exists(file.path(dirs, "FAILED")))) {
  stop("Predictive-mixture workers are not complete and failure-free.", call. = FALSE)
}
for (directory in dirs) {
  verified <- app_joint_shared_verify_manifest(directory,
    file.path(directory, "artifact_manifest.csv"))
  if (!nrow(verified) || any(!verified$verified)) {
    stop("A predictive-mixture worker manifest failed verification.", call. = FALSE)
  }
}
read_all <- function(name) app_bind_rows_fill(lapply(dirs, function(directory) {
  app_read_csv(file.path(directory, name))
}))
summary <- read_all("policy_summary.csv")
horizon <- read_all("horizon_metrics.csv")
convergence <- read_all("particle_convergence.csv")
diagnostics <- read_all("operator_diagnostics.csv")
h1 <- read_all("horizon_one_audit.csv")
teacher <- read_all("teacher_forced_design_audit.csv")
paths <- app_bind_rows_fill(lapply(dirs, function(directory) {
  app_read_csv(file.path(directory, "canonical_paths.csv.gz"))
}))
posterior <- app_bind_rows_fill(lapply(dirs, function(directory) {
  app_read_csv(file.path(directory, "posterior_score_draws.csv.gz"))
}))
if (any(h1$status != "pass") || any(teacher$status != "pass") ||
    any(!diagnostics$finite) ||
    any(summary$contract_crossing_pairs != 0L)) {
  stop("Predictive-mixture hard scientific gates failed.", call. = FALSE)
}

posterior_summary <- app_bind_rows_fill(lapply(split(posterior,
  interaction(posterior$context_id, posterior$likelihood_family,
    posterior$tail_rule, drop = TRUE)), function(x) {
  score <- x$origin_marginal_dgp_integrated_acrps
  data.frame(
    context_id = x$context_id[[1L]], replicate_id = x$replicate_id[[1L]],
    likelihood_family = x$likelihood_family[[1L]], arm_id = x$arm_id[[1L]],
    policy = x$policy[[1L]], tail_rule = x$tail_rule[[1L]],
    posterior_score_mean = mean(score), posterior_score_median = median(score),
    posterior_score_q025 = quantile(score, 0.025, names = FALSE, type = 8),
    posterior_score_q975 = quantile(score, 0.975, names = FALSE, type = 8),
    posterior_score_interval_width = diff(quantile(score,
      c(0.025, 0.975), names = FALSE, type = 8)),
    posterior_draws = nrow(x), stringsAsFactors = FALSE)
}))

current <- summary[summary$policy == "current_mean_state", c(
  "context_id", "replicate_id", "likelihood_family",
  "origin_marginal_dgp_integrated_acrps"), drop = FALSE]
names(current)[[4L]] <- "current_score"
candidate <- summary[summary$policy == "posterior_predictive_mixture", , drop = FALSE]
candidate <- merge(candidate, current,
  by = c("context_id", "replicate_id", "likelihood_family"), all.x = TRUE)
candidate$score_difference <- candidate$origin_marginal_dgp_integrated_acrps -
  candidate$current_score
candidate$relative_improvement <- -candidate$score_difference /
  pmax(abs(candidate$current_score), 1e-12)
candidate$favors_candidate <- candidate$score_difference < 0

tail_decision <- app_bind_rows_fill(lapply(split(candidate, candidate$tail_rule), function(x) {
  by_family <- aggregate(favors_candidate ~ likelihood_family, x, sum)
  data.frame(
    tail_rule = x$tail_rule[[1L]],
    mean_current_score = mean(x$current_score),
    mean_candidate_score = mean(x$origin_marginal_dgp_integrated_acrps),
    mean_score_difference = mean(x$score_difference),
    mean_relative_improvement = mean(x$relative_improvement),
    favorable_cells = sum(x$favors_candidate),
    favorable_al_contexts = by_family$favors_candidate[by_family$likelihood_family == "AL"],
    favorable_exal_contexts = by_family$favors_candidate[by_family$likelihood_family == "exAL"],
    stringsAsFactors = FALSE)
}))
tail_decision <- tail_decision[order(tail_decision$mean_candidate_score), , drop = FALSE]
selected_tail <- tail_decision$tail_rule[[1L]]

conv <- convergence[convergence$policy == "fixed_predictive_mixture", , drop = FALSE]
conv_wide <- reshape(conv[, c("context_id", "likelihood_family", "tail_rule",
  "particles", "origin_marginal_dgp_integrated_acrps")],
  idvar = c("context_id", "likelihood_family", "tail_rule"),
  timevar = "particles", direction = "wide")
score_1024 <- conv_wide[["origin_marginal_dgp_integrated_acrps.1024"]]
score_2048 <- conv_wide[["origin_marginal_dgp_integrated_acrps.2048"]]
conv_wide$relative_1024_to_2048 <- abs(score_1024 - score_2048) /
  pmax(abs(score_2048), 1e-12)
conv_wide$tolerance <- contract$particle_score_tolerance
conv_wide$status <- ifelse(conv_wide$relative_1024_to_2048 <=
  contract$particle_score_tolerance, "pass", "review")
selected_conv <- conv_wide[conv_wide$tail_rule == selected_tail, , drop = FALSE]

winner <- tail_decision[tail_decision$tail_rule == selected_tail, , drop = FALSE]
promotion <- winner$mean_score_difference < 0 &&
  winner$favorable_al_contexts >= contract$minimum_favorable_contexts &&
  winner$favorable_exal_contexts >= contract$minimum_favorable_contexts &&
  all(selected_conv$status == "pass")
decision <- cbind(winner, data.frame(
  selected_policy = "posterior_predictive_mixture",
  particle_convergence_status = if (all(selected_conv$status == "pass")) "pass" else "review",
  hard_gates_status = "pass",
  decision = if (promotion) {
    "QUALIFIED_FOR_SEPARATELY_FROZEN_PROTECTED_CONFIRMATION"
  } else "RETAIN_CURRENT_OPERATOR_REVIEW_REQUIRED",
  article_authority_changed = FALSE, model_refit_performed = FALSE,
  stringsAsFactors = FALSE))

out <- file.path(root, "closeout"); app_ensure_dir(out)
files <- c(
  policy_summary = app_write_csv(summary, file.path(out, "policy_summary.csv")),
  horizon_metrics = app_write_csv(horizon, file.path(out, "horizon_metrics.csv")),
  posterior_score_summary = app_write_csv(posterior_summary,
    file.path(out, "posterior_score_summary.csv")),
  matched_candidate_contrasts = app_write_csv(candidate,
    file.path(out, "matched_candidate_contrasts.csv")),
  tail_decision = app_write_csv(tail_decision, file.path(out, "tail_decision.csv")),
  particle_convergence = app_write_csv(conv_wide,
    file.path(out, "particle_convergence_audit.csv")),
  operator_diagnostics = app_write_csv(diagnostics,
    file.path(out, "operator_diagnostics.csv")),
  horizon_one_audit = app_write_csv(h1, file.path(out, "horizon_one_audit.csv")),
  teacher_forced_design_audit = app_write_csv(teacher,
    file.path(out, "teacher_forced_design_audit.csv")),
  decision = app_write_csv(decision, file.path(out, "decision.csv")))

selected_paths <- paths[paths$policy %in% c("current_mean_state",
  "oracle_input_diagnostic", "posterior_predictive_mixture") &
  (paths$tail_rule %in% c("endpoint_clamp", selected_tail) |
    paths$policy == "oracle_input_diagnostic"), , drop = FALSE]
selected_paths <- selected_paths[!(selected_paths$policy ==
  "posterior_predictive_mixture" & selected_paths$tail_rule != selected_tail), , drop = FALSE]
path_file <- file.path(out, "selected_operator_paths.csv.gz")
con <- gzfile(path_file, "wt", compression = 9)
utils::write.csv(selected_paths, con, row.names = FALSE, na = ""); close(con)
files <- c(files, selected_paths = path_file)

pdf_path <- file.path(out, "predictive_mixture_diagnostic_atlas.pdf")
grDevices::pdf(pdf_path, width = 15.5, height = 10.2, useDingbats = FALSE,
  family = "Helvetica", onefile = TRUE)
graphics::par(mar = c(1, 1, 1, 1)); graphics::plot.new()
graphics::text(0.05, 0.90, "JOINT quantile-transition forecast operator",
  adj = c(0, 0.5), cex = 1.9, font = 2, col = "#17202A")
graphics::text(0.05, 0.81,
  "No-refit comparison of mean-state and posterior predictive-mixture forecasts",
  adj = c(0, 0.5), cex = 1.08, col = "#34495E")
graphics::text(0.05, 0.68, sprintf(
  "Selected completion: %s | decision: %s", selected_tail, decision$decision),
  adj = c(0, 0.5), cex = 1.0, font = 2, col = "#8A3B12")
graphics::text(0.05, 0.58, sprintf(
  "Mean score change: %.4f (%.2f%%); favorable cells: %d/6",
  decision$mean_score_difference, 100 * decision$mean_relative_improvement,
  decision$favorable_cells), adj = c(0, 0.5), cex = 0.98)
graphics::text(0.05, 0.47,
  paste("State trajectories are integrated inside each posterior draw; score intervals",
    "therefore represent posterior coefficient uncertainty rather than path Monte Carlo noise."),
  adj = c(0, 0.5), cex = 0.94, col = "#2C3E50")
graphics::text(0.05, 0.12,
  "Development evidence only. No model, article fixture, table, or authority changed.",
  adj = c(0, 0.5), cex = 0.90, font = 3, col = "#666666")

plot_score <- candidate[candidate$tail_rule == selected_tail, , drop = FALSE]
graphics::par(mfrow = c(1, 2), oma = c(3.5, 4.5, 4.8, 1),
  mar = c(4, 4, 2.2, 0.8))
for (family in c("AL", "exAL")) {
  x <- plot_score[plot_score$likelihood_family == family, , drop = FALSE]
  ylim <- range(c(x$current_score, x$origin_marginal_dgp_integrated_acrps))
  pad <- max(diff(ylim) * 0.15, 1e-4); ylim <- ylim + c(-pad, pad)
  graphics::plot(x$replicate_id, x$current_score, type = "b", pch = 16,
    col = "#6C757D", lwd = 1.6, ylim = ylim, xlab = "Development replicate",
    ylab = "DGP-integrated aCRPS", main = family, xaxt = "n")
  graphics::axis(1, at = x$replicate_id)
  graphics::lines(x$replicate_id, x$origin_marginal_dgp_integrated_acrps,
    type = "b", pch = 16, col = "#006D77", lwd = 1.8)
  graphics::legend("topright", c("Current mean state", "Predictive mixture"),
    col = c("#6C757D", "#006D77"), lwd = 1.6, pch = 16, bty = "n", cex = 0.8)
}
graphics::mtext("Matched forecast-score comparison", side = 3, outer = TRUE,
  line = 3.0, cex = 1.35, font = 2)

tau_colors <- c("#0057A6", "#00A6D6", "#4DBBD5", "#009E73",
  "#E69F00", "#D55E00", "#A2142F")
groups <- list(early = 1:3, middle = 4:6, late = 8:10)
for (replicate_id in 1:3) for (group_name in names(groups)) {
  origins <- groups[[group_name]]
  page <- selected_paths[selected_paths$replicate_id == replicate_id &
    selected_paths$origin_index %in% origins &
    selected_paths$policy %in% c("current_mean_state",
      "posterior_predictive_mixture"), , drop = FALSE]
  yr <- range(c(page$qhat, page$qtrue, page$observed_y), finite = TRUE)
  pad <- max(diff(yr) * 0.06, 1e-8); yr <- yr + c(-pad, pad)
  graphics::par(mfrow = c(2, 2), oma = c(3.5, 4.2, 5.2, 1),
    mar = c(1.3, 3.5, 2.5, 0.7))
  for (family in c("AL", "exAL")) for (policy in c(
      "current_mean_state", "posterior_predictive_mixture")) {
    one <- page[page$likelihood_family == family & page$policy == policy, , drop = FALSE]
    one$x <- (match(one$origin_index, origins) - 1L) * 30L + one$horizon
    graphics::plot(NA, xlim = c(0.5, 90.5), ylim = yr, xaxt = "n",
      xlab = "", ylab = "", bty = "l")
    graphics::abline(v = c(30.5, 60.5), col = "#111111", lwd = 0.6)
    obs <- unique(one[c("x", "observed_y")])
    graphics::points(obs$x, obs$observed_y, pch = 16, cex = 0.30,
      col = grDevices::adjustcolor("#222222", alpha.f = 0.35))
    for (k in seq_along(contract$tau)) {
      z <- one[one$tau == contract$tau[[k]], , drop = FALSE]
      graphics::lines(z$x, z$qtrue, col = tau_colors[[k]], lty = 3, lwd = 0.8)
      graphics::lines(z$x, z$qhat, col = tau_colors[[k]], lwd = 1.2)
    }
    graphics::axis(1, at = c(15.5, 45.5, 75.5), labels = paste("Origin", origins),
      cex.axis = 0.68)
    graphics::title(main = if (policy == "current_mean_state")
      "Current mean state" else sprintf("Predictive mixture (%s)", selected_tail),
      cex.main = 0.82, font.main = 2)
    if (policy == "current_mean_state") graphics::mtext(family, side = 2,
      line = 2.5, font = 2, cex = 0.82)
  }
  graphics::mtext(sprintf("Replicate %d | %s origins", replicate_id, group_name),
    side = 3, outer = TRUE, line = 3.4, cex = 1.3, font = 2)
  graphics::mtext("Three rolling origins; 30 recursive horizons per origin",
    side = 1, outer = TRUE, line = 1.9, cex = 0.86)
  graphics::mtext("Outcome / quantile", side = 2, outer = TRUE,
    line = 2.5, cex = 0.86)
}
grDevices::dev.off()
files <- c(files, diagnostic_atlas = pdf_path)

app_joint_shared_write_manifest(out, files, filename = "closeout_manifest.csv")
if (!all(app_joint_shared_verify_manifest(out,
    file.path(out, "closeout_manifest.csv"))$verified)) {
  stop("Predictive-mixture closeout manifest failed.", call. = FALSE)
}
writeLines(decision$decision, file.path(out, "CLOSEOUT_STATUS.txt"))
runtime_files <- list.files(root, recursive = TRUE, full.names = FALSE,
  all.files = TRUE, include.dirs = FALSE)
runtime_files <- runtime_files[
  runtime_files != "transfer_inventory.csv" &
    !grepl("(^|/)[.]tmp_|worker_[0-9]{4}[.]tmp_", runtime_files)]
runtime_paths <- file.path(root, runtime_files)
transfer_inventory <- data.frame(
  relative_path = runtime_files,
  size_bytes = as.numeric(file.info(runtime_paths)$size),
  sha256 = unname(tools::sha256sum(runtime_paths)),
  stringsAsFactors = FALSE)
app_write_csv(transfer_inventory, file.path(root, "transfer_inventory.csv"))
cat(sprintf("%s\nSelected policy: posterior_predictive_mixture / %s\n",
  decision$decision, selected_tail))
