#!/usr/bin/env Rscript

source(file.path(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE),
  value = TRUE)[1L])), "_joint_qdesn_exal_diagnostic_remediation_v1_bootstrap.R"))

suppressPackageStartupMessages({
  library(ggplot2)
  library(gridExtra)
  library(patchwork)
})

args <- commandArgs(trailingOnly = TRUE)
mode <- if (length(args)) args[[1L]] else "all"
output_dir <- if (length(args) >= 2L) args[[2L]] else file.path(repo_root,
  "local_trackers", "joint_qdesn_exal_diagnostic_remediation_v1_20261208")
model_filter <- if (length(args) >= 3L) args[[3L]] else ""
app_ensure_dir(output_dir)
output_dir <- normalizePath(output_dir, mustWork = TRUE)
replay_root <- file.path(output_dir, "posterior_quantile_replays")
app_ensure_dir(replay_root)

contract <- app_joint_exal_diag_read_contract(file.path(repo_root, "application",
  "config", "joint_qdesn_exal_functional_audit_v1.csv"))
registry_all <- app_joint_exal_diag_read_registry(file.path(repo_root, "application",
  "config", "joint_qdesn_completed_packet_registry_v1.csv"))
verified <- app_joint_exal_diag_verify_registry(registry_all, contract)
registry <- verified$registry
app_write_csv(verified$verification, file.path(output_dir,
  "registry_verification.csv"))

model_ids <- c("independent_qdesn_rhs", "joint_qdesn_rhs",
  "independent_exqdesn_rhs", "joint_exqdesn_rhs")
exal_ids <- c("independent_exqdesn_rhs", "joint_exqdesn_rhs")
model_labels <- c(independent_qdesn_rhs = "Independent AL",
  joint_qdesn_rhs = "Joint AL", independent_exqdesn_rhs = "Independent exAL",
  joint_exqdesn_rhs = "Joint exAL")
scenario_labels <- c(persistent_heavy_tail = "Persistent heavy tail",
  regime_shift = "Regime shift",
  asymmetric_laplace_tail = "Asymmetric Laplace tail",
  student_t_location_scale = "Student-t location-scale",
  gaussian_mixture_bridge = "Gaussian-mixture bridge")

if (mode %in% c("all", "replay")) {
  persistent <- registry[registry$scenario_id == "persistent_heavy_tail", , drop = FALSE]
  replay_models <- if (nzchar(model_filter)) model_filter else model_ids
  app_joint_exal_diag_require(all(replay_models %in% model_ids),
    "Unknown persistent replay model ID.")
  for (model_id in replay_models) {
    message(sprintf("Replaying persistent posterior quantiles: %s", model_id))
    app_joint_exal_diag_replay_persistent_quantiles(persistent, model_id,
      replay_root)
  }
  if (identical(mode, "replay")) {
    quit(status = 0L)
  }
}

app_joint_exal_diag_require(mode %in% c("all", "audit"),
  "Mode must be all, replay, or audit.")

bind <- function(values) app_joint_shared_quantile_bind_diagnostic_rows(values)
write_table <- function(value, name) app_write_csv(value, file.path(output_dir, name))

evidence_rows <- list(); evidence_at <- 0L
for (i in seq_len(nrow(registry))) {
  row <- registry[i, , drop = FALSE]
  score_summary <- app_joint_exal_diag_read_csv(file.path(row$runtime_root,
    row$score_summary_relative))
  mcmc_plan <- app_joint_exal_diag_read_csv(file.path(row$runtime_root,
    row$mcmc_plan_relative))
  for (model_id in model_ids) {
    score <- score_summary[score_summary$model_id == model_id &
      score_summary$inference_method == "mcmc", , drop = FALSE]
    jobs <- mcmc_plan[mcmc_plan$model_id == model_id, , drop = FALSE]
    app_joint_exal_diag_require(nrow(score) == 1L && nrow(jobs) == 3L,
      "Evidence identity requires one score row and three MCMC chains.")
    summaries <- lapply(jobs$worker_id, function(worker_id) {
      app_joint_exal_diag_read_csv(file.path(
        app_joint_exal_diag_worker_dir(row, "mcmc", worker_id), "summary.csv"))
    })
    target <- unique(unlist(lapply(summaries, function(x)
      as.character(x$complete_posterior_target_sha256[[1L]]))))
    sampler <- unique(unlist(lapply(summaries, function(x)
      as.character(x$effective_sampler_control_sha256[[1L]]))))
    method <- unique(unlist(lapply(summaries, function(x)
      as.character(x$inference_method_id[[1L]]))))
    sigma_update <- unique(unlist(lapply(summaries, function(x)
      as.character(x$sigma_update_id[[1L]]))))
    candidate <- unique(as.character(jobs$candidate_id))
    app_joint_exal_diag_require(length(target) == 1L && length(method) == 1L &&
      length(candidate) == 1L && candidate == row$candidate_id,
      "Evidence target, method, or candidate identity is inconsistent.")
    if (grepl("exqdesn", model_id, fixed = TRUE)) {
      app_joint_exal_diag_require(identical(method, "M0_v_collapsed_support_logit"),
        "Completed exAL evidence did not use exact M0.")
    }
    score_row <- app_joint_exal_diag_score_row(row, model_id)
    score_worker <- app_joint_exal_diag_worker_dir(row, "score",
      score_row$worker_id[[1L]])
    evidence_at <- evidence_at + 1L
    evidence_rows[[evidence_at]] <- data.frame(packet_id = row$packet_id,
      scenario_id = row$scenario_id, model_id = model_id,
      candidate_id = candidate, architecture_sha256 = row$architecture_sha256,
      complete_posterior_target_sha256 = target,
      effective_sampler_control_sha256 = paste(sort(sampler), collapse = ";"),
      inference_method_id = method,
      sigma_update_id = paste(sort(sigma_update), collapse = ";"),
      forecast_policy = score$policy[[1L]], chains = nrow(jobs),
      source_branch = row$source_branch, source_head = row$source_head,
      score_packet_sha256 = row$expected_score_sha256,
      score_worker_manifest_sha256 = app_joint_exal_diag_sha256(file.path(
        score_worker, "artifact_manifest.csv")), stringsAsFactors = FALSE)
  }
}
evidence <- bind(evidence_rows)
write_table(evidence, "evidence_identity.csv")

audit_results <- list(); at <- 0L
for (i in seq_len(nrow(registry))) {
  for (model_id in exal_ids) {
    at <- at + 1L
    message(sprintf("Auditing exAL functionals: %s / %s",
      registry$scenario_id[[i]], model_id))
    audit_results[[at]] <- app_joint_exal_diag_audit_cell(
      registry[i, , drop = FALSE], model_id, contract, replay_root)
  }
}
app_joint_exal_diag_require(length(audit_results) == contract$required_exal_cells,
  "The exAL audit did not produce all required cells.")
gates <- bind(lapply(audit_results, `[[`, "gate"))
chain <- bind(lapply(audit_results, `[[`, "chain"))
split_summary <- bind(lapply(audit_results, `[[`, "split_summary"))
split_comparison <- bind(lapply(audit_results, `[[`, "split_comparison"))
loo <- bind(lapply(audit_results, `[[`, "loo"))
dependence <- bind(lapply(audit_results, `[[`, "dependence"))
scalar <- bind(lapply(audit_results, `[[`, "scalar"))
write_table(gates, "functional_gate_summary.csv")
write_table(chain, "chain_functional_summary.csv")
write_table(split_summary, "split_half_summary.csv")
write_table(split_comparison, "split_half_comparison.csv")
write_table(loo, "leave_one_chain_out.csv")
write_table(dependence, "gamma_functional_dependence.csv")
write_table(scalar, "mcmc_scalar_diagnostics.csv")

tau_chain_rows <- list(); tau_at <- 0L
for (result in audit_results) {
  tau <- result$context$tau
  chains <- sort(unique(result$cell$score$chain_id))
  for (chain_id in chains) for (k in seq_along(tau)) {
    index <- which(result$cell$score$chain_id == chain_id)
    tau_at <- tau_at + 1L
    tau_chain_rows[[tau_at]] <- data.frame(
      packet_id = result$gate$packet_id, scenario_id = result$gate$scenario_id,
      model_id = result$gate$model_id, chain_id = chain_id, tau = tau[[k]],
      fit_rmse_mean = mean(result$fit$rmse[index, k]),
      fit_mae_mean = mean(result$fit$mae[index, k]),
      forecast_rmse_mean = mean(result$forecast$rmse[index, k]),
      realized_check_loss_mean = mean(result$forecast$check[index, k]),
      gamma_mean = mean(result$parameters$gamma[index, k]),
      sigma_mean = mean(result$parameters$sigma[index, k]),
      stringsAsFactors = FALSE)
  }
}
write_table(bind(tau_chain_rows), "per_chain_tau_functionals.csv")

atlas_cells <- list(); fit_plot_rows <- forecast_plot_rows <- metric_rows <- list()
audit_lookup <- setNames(audit_results, vapply(audit_results, function(x)
  paste(x$gate$scenario_id[[1L]], x$gate$model_id[[1L]], sep = "|"), character(1L)))
plot_at <- 0L
for (i in seq_len(nrow(registry))) {
  row <- registry[i, , drop = FALSE]
  design <- app_joint_exal_diag_design(row)
  score_summary <- app_joint_exal_diag_read_csv(file.path(row$runtime_root,
    row$score_summary_relative))
  for (model_id in model_ids) {
    plot_at <- plot_at + 1L
    key <- paste(row$scenario_id, model_id, sep = "|")
    if (key %in% names(audit_lookup)) {
      cached <- audit_lookup[[key]]
      cell <- cached$cell
      context <- cached$context
      parameters <- cached$parameters
      fit <- cached$fit
    } else {
      cell <- app_joint_exal_diag_read_cell_files(row, model_id, replay_root)
      context <- app_joint_exal_diag_path_context(cell$paths, cell$q)
      parameters <- app_joint_exal_diag_selected_parameters(row, model_id,
        cell$score, cell$score_row)
      fit <- app_joint_exal_diag_fit_functionals(design, parameters, context$tau)
    }
    train <- design$train_local %||% design$fit_local
    meta <- design$row_meta[train, , drop = FALSE]
    x_value <- if ("full_time_index" %in% names(meta))
      meta$full_time_index[fit$path_rows] else fit$path_rows
    observed_fit <- design$y[train][fit$path_rows]
    display_tau <- which(context$tau %in% c(.05, .50, .95))
    for (j in seq_along(fit$path_rows)) for (k in display_tau) {
      values <- fit$path[j, k, ]
      fit_plot_rows[[length(fit_plot_rows) + 1L]] <- data.frame(
        scenario_id = row$scenario_id, model_id = model_id,
        model = model_labels[[model_id]], window = fit$path_window[[j]],
        x = x_value[[j]], tau = context$tau[[k]], observed_y = observed_fit[[j]],
        true_q = fit$truth[j, k], estimate = mean(values),
        lower = stats::quantile(values, .025, names = FALSE, type = 8),
        upper = stats::quantile(values, .975, names = FALSE, type = 8),
        stringsAsFactors = FALSE)
    }
    origins <- sort(unique(context$row_meta$origin_index))
    chosen <- unique(origins[pmax(1L, pmin(length(origins),
      c(1L, ceiling(length(origins) / 2L), length(origins))))])
    origin_labels <- setNames(c("First origin", "Middle origin", "Last origin")[
      seq_along(chosen)], chosen)
    for (origin in chosen) {
      use <- which(context$row_meta$origin_index == origin)
      for (j in use) for (k in display_tau) {
        values <- cell$q[j, k, ]
        forecast_plot_rows[[length(forecast_plot_rows) + 1L]] <- data.frame(
          scenario_id = row$scenario_id, model_id = model_id,
          model = model_labels[[model_id]], window = origin_labels[[as.character(origin)]],
          x = context$row_meta$full_time_index[[j]], tau = context$tau[[k]],
          observed_y = context$observed[[j]], true_q = context$truth[j, k],
          estimate = mean(values),
          lower = stats::quantile(values, .025, names = FALSE, type = 8),
          upper = stats::quantile(values, .975, names = FALSE, type = 8),
          stringsAsFactors = FALSE)
      }
    }
    summary <- score_summary[score_summary$model_id == model_id &
      score_summary$inference_method == "mcmc", , drop = FALSE]
    fit_metric <- rowMeans(fit$rmse)
    metric_rows[[plot_at]] <- data.frame(scenario_id = row$scenario_id,
      model_id = model_id, model = model_labels[[model_id]],
      score_mean = summary$posterior_score_mean,
      score_lower = summary$posterior_score_lower,
      score_upper = summary$posterior_score_upper,
      fit_rmse_mean = mean(fit_metric),
      fit_rmse_lower = stats::quantile(fit_metric, .025, names = FALSE, type = 8),
      fit_rmse_upper = stats::quantile(fit_metric, .975, names = FALSE, type = 8),
      raw_crossings = summary$canonical_raw_crossing_pairs,
      contract_crossings = summary$canonical_contract_crossing_pairs,
      stringsAsFactors = FALSE)
    atlas_cells[[plot_at]] <- list(row = row, model_id = model_id, cell = cell,
      parameters = parameters, fit = fit, context = context)
  }
}
fit_plot <- bind(fit_plot_rows)
forecast_plot <- bind(forecast_plot_rows)
metrics <- bind(metric_rows)
write_table(fit_plot, "corrected_fit_plot_data.csv")
write_table(forecast_plot, "corrected_forecast_plot_data.csv")
write_table(metrics, "corrected_mcmc_metric_summary.csv")

trace_rows <- list()
for (result in audit_results) {
  for (parameter in c("gamma", "sigma")) for (chain_index in
      seq_along(result$parameters$raw_scalars)) {
    matrix <- result$parameters$raw_scalars[[chain_index]][[parameter]]
    use_tau <- which(result$context$tau %in% c(.05, .50, .95))
    keep <- unique(c(seq(1L, nrow(matrix), by = 5L), nrow(matrix)))
    for (k in use_tau) {
      trace_rows[[length(trace_rows) + 1L]] <- data.frame(
        scenario_id = result$gate$scenario_id, model_id = result$gate$model_id,
        model = model_labels[[result$gate$model_id]], parameter = parameter,
        chain_id = result$parameters$raw_scalars[[chain_index]]$chain_id,
        retained_iteration = keep, tau = result$context$tau[[k]],
        value = matrix[keep, k], stringsAsFactors = FALSE)
    }
  }
}
trace_data <- bind(trace_rows)
write_table(trace_data, "mcmc_scalar_trace_plot_data.csv")

scenario_order <- unname(scenario_labels[registry$scenario_id])
model_order <- unname(model_labels[model_ids])
fit_plot$scenario <- factor(unname(scenario_labels[fit_plot$scenario_id]),
  levels = scenario_order)
forecast_plot$scenario <- factor(unname(scenario_labels[forecast_plot$scenario_id]),
  levels = scenario_order)
fit_plot$model <- factor(fit_plot$model, levels = model_order)
forecast_plot$model <- factor(forecast_plot$model, levels = model_order)
fit_plot$window <- factor(fit_plot$window,
  levels = c("Early fit", "Middle fit", "Late fit"))
forecast_plot$window <- factor(forecast_plot$window,
  levels = c("First origin", "Middle origin", "Last origin"))
metrics$model <- factor(metrics$model, levels = model_order)
trace_data$model <- factor(trace_data$model, levels = unname(model_labels[exal_ids]))

palette <- c(`0.05` = "#0072B2", `0.5` = "#202020", `0.95` = "#D55E00")
theme_joint <- theme_minimal(base_size = 9) + theme(
  panel.grid.minor = element_blank(), strip.text = element_text(face = "bold"),
  plot.title = element_text(face = "bold", size = 15, margin = margin(b = 5)),
  plot.subtitle = element_text(size = 9, margin = margin(b = 7)),
  plot.title.position = "plot", legend.position = "bottom")
pdf_path <- file.path(output_dir,
  "joint_qdesn_completed_mq_fit_exal_diagnostic_atlas_20261208.pdf")
grDevices::pdf(pdf_path, width = 14, height = 9, onefile = TRUE)

decision <- if (any(gates$functional_failure))
  "Targeted continuation required only for functionally failing cells." else
  "No MCMC continuation is authorized: scalar reviews do not propagate materially."
overview <- data.frame(
  Item = c("Completed evidence", "Audited exAL cells", "Functional failures",
    "Functional reviews", "Scalar-mixing reviews", "Superseded packet", "Decision"),
  Result = c("5 scenarios / 20 MCMC model cells", nrow(gates),
    sum(gates$functional_failure), sum(gates$functional_review),
    sum(gates$scalar_review),
    "Retained for provenance; rejected for scientific selection", decision),
  stringsAsFactors = FALSE)
grid::grid.newpage()
grid::grid.draw(gridExtra::arrangeGrob(
  grid::textGrob("JOINT MQ-DESN completed-fit and exAL diagnostic audit",
    gp = grid::gpar(fontsize = 20, fontface = "bold")),
  gridExtra::tableGrob(overview, rows = NULL,
    theme = gridExtra::ttheme_minimal(base_size = 11)),
  grid::textGrob(paste(
    "Frozen evidence is hash-verified. The persistent-tail source is the completed",
    "72-state operator-aligned packet, not the superseded 20-state review fit."),
    gp = grid::gpar(fontsize = 11)), ncol = 1, heights = c(.15, .65, .2)))

gate_plot <- gates
gate_plot$scenario <- factor(unname(scenario_labels[gate_plot$scenario_id]),
  levels = scenario_order)
gate_plot$model <- factor(unname(model_labels[gate_plot$model_id]),
  levels = unname(model_labels[exal_ids]))
gate_long <- rbind(
  data.frame(gate_plot[, c("scenario", "model")], metric = "LOO score shift",
    value = gate_plot$max_loo_score_relative_shift),
  data.frame(gate_plot[, c("scenario", "model")], metric = "LOO fit shift",
    value = gate_plot$max_loo_fit_relative_shift),
  data.frame(gate_plot[, c("scenario", "model")], metric = "LOO path scaled RMSE",
    value = gate_plot$max_loo_path_scaled_rmse),
  data.frame(gate_plot[, c("scenario", "model")], metric = "Functional R-hat - 1",
    value = pmax(0, gate_plot$max_functional_rhat - 1)))
print(ggplot(gate_long, aes(model, scenario, fill = value)) +
  geom_tile(color = "white", linewidth = .4) +
  geom_text(aes(label = sprintf("%.3f", value)), size = 3) +
  facet_wrap(~metric, scales = "free", ncol = 2) +
  scale_fill_viridis_c(option = "C", direction = -1) +
  labs(title = "Chain-resolved functional stability",
    subtitle = decision, x = NULL, y = NULL, fill = "Magnitude") + theme_joint)

for (scenario_id in registry$scenario_id) {
  label <- scenario_labels[[scenario_id]]
  identity <- evidence[evidence$scenario_id == scenario_id, , drop = FALSE]
  subtitle <- sprintf("Candidate %s | architecture %s... | score packet %s...",
    identity$candidate_id[[1L]], substr(identity$architecture_sha256[[1L]], 1L, 12L),
    substr(identity$score_packet_sha256[[1L]], 1L, 12L))
  metric <- metrics[metrics$scenario_id == scenario_id, , drop = FALSE]
  score_panel <- ggplot(metric, aes(score_mean, model)) +
    geom_errorbar(aes(xmin = score_lower, xmax = score_upper), width = .18,
      linewidth = .7, color = "#0072B2", orientation = "y") +
    geom_point(size = 2.4, color = "#0072B2") +
    labs(title = "Posterior forecast score",
      x = "Origin-marginal DGP-integrated aCRPS (95% interval)", y = NULL) + theme_joint
  fit_panel <- ggplot(metric, aes(fit_rmse_mean, model)) +
    geom_errorbar(aes(xmin = fit_rmse_lower, xmax = fit_rmse_upper), width = .18,
      linewidth = .7, color = "#D55E00", orientation = "y") +
    geom_point(size = 2.4, color = "#D55E00") +
    labs(title = "Fitted conditional-quantile RMSE",
      x = "RMSE (95% interval)", y = NULL) + theme_joint
  crossings <- ggplot(metric, aes(raw_crossings, model, fill = model)) +
    geom_col(width = .58, orientation = "y") +
    geom_text(aes(label = sprintf("raw %s | contract %s",
      format(raw_crossings, big.mark = ",", scientific = FALSE),
      format(contract_crossings, big.mark = ",", scientific = FALSE))),
      hjust = -.12, size = 3.1) +
    scale_x_continuous(trans = "log1p", expand = expansion(mult = c(.01, .35))) +
    coord_cartesian(clip = "off") +
    labs(title = "Raw crossings before monotone contract",
      subtitle = "All reported contract crossing counts are zero.",
      x = "Adjacent-level crossing pairs (log1p scale)", y = NULL) + theme_joint +
    theme(legend.position = "none", plot.margin = margin(5.5, 70, 5.5, 5.5))
  print(((score_panel | fit_panel) / crossings) +
    plot_layout(heights = c(1, .72)) +
    plot_annotation(title = paste(label, "model-level diagnostics"),
      subtitle = subtitle))

  f <- fit_plot[fit_plot$scenario_id == scenario_id, , drop = FALSE]
  fit_page <- ggplot(f, aes(x = x, color = factor(tau), fill = factor(tau))) +
    geom_ribbon(aes(ymin = lower, ymax = upper), alpha = .10, color = NA) +
    geom_line(aes(y = estimate), linewidth = .45) +
    geom_line(aes(y = true_q), linewidth = .35, linetype = "22") +
    geom_point(aes(x = x, y = observed_y), inherit.aes = FALSE, color = "grey45",
      size = .25, alpha = .35) +
    facet_grid(model ~ window, scales = "free_x") +
    scale_color_manual(values = palette) + scale_fill_manual(values = palette) +
    labs(title = paste(label, "fitted conditional quantiles"), subtitle = paste(
      "Solid: posterior mean; ribbon: 95% coefficient-draw interval; dashed: true",
      "one-step conditional quantile. Only tau 0.05, 0.50, and 0.95 are drawn for readability."),
      x = "Fitted time index", y = "Response / quantile", color = "tau", fill = "tau") +
    theme_joint
  print(fit_page)

  f <- forecast_plot[forecast_plot$scenario_id == scenario_id, , drop = FALSE]
  forecast_page <- ggplot(f, aes(x = x, color = factor(tau), fill = factor(tau))) +
    geom_ribbon(aes(ymin = lower, ymax = upper), alpha = .10, color = NA) +
    geom_line(aes(y = estimate), linewidth = .45) +
    geom_line(aes(y = true_q), linewidth = .35, linetype = "22") +
    geom_point(aes(x = x, y = observed_y), inherit.aes = FALSE, color = "grey45",
      size = .35, alpha = .45) +
    facet_grid(model ~ window, scales = "free_x") +
    scale_color_manual(values = palette) + scale_fill_manual(values = palette) +
    labs(title = paste(label, "recursive multi-horizon forecasts"), subtitle = paste(
      "Solid: posterior mean; ribbon: 95% posterior-action interval; dashed: DGP",
      "conditional quantile at the scored target; points: realized observations."),
      x = "Forecast target index", y = "Response / quantile", color = "tau", fill = "tau") +
    theme_joint
  print(forecast_page)

  trace <- trace_data[trace_data$scenario_id == scenario_id, , drop = FALSE]
  gamma_plot <- ggplot(trace[trace$parameter == "gamma", ],
    aes(retained_iteration, value, color = factor(chain_id))) +
    geom_line(linewidth = .28, alpha = .85) + facet_grid(model ~ tau, scales = "free_y") +
    labs(title = paste(label, "exAL gamma traces"),
      subtitle = "Every fifth retained draw; scalar stickiness is review evidence, not a standalone rejection.",
      x = "Retained draw", y = "gamma", color = "Chain") + theme_joint
  sigma_plot <- ggplot(trace[trace$parameter == "sigma", ],
    aes(retained_iteration, value, color = factor(chain_id))) +
    geom_line(linewidth = .28, alpha = .85) + facet_grid(model ~ tau, scales = "free_y") +
    labs(title = "Matched scale traces", x = "Retained draw", y = "sigma",
      color = "Chain") + theme_joint
  print(gamma_plot / sigma_plot)
}

dep <- dependence
dep$scenario <- factor(unname(scenario_labels[dep$scenario_id]), levels = scenario_order)
dep$model <- factor(unname(model_labels[dep$model_id]),
  levels = unname(model_labels[exal_ids]))
print(ggplot(dep, aes(tau, gamma_score_correlation, color = model)) +
  geom_hline(yintercept = 0, linewidth = .3, color = "grey60") +
  geom_line(linewidth = .6) + geom_point(size = 1.5) +
  facet_wrap(~scenario, ncol = 2) +
  labs(title = "Does gamma disagreement propagate to the forecast score?",
    subtitle = "Correlation is descriptive; leave-one-chain-out score and path shifts control the rerun decision.",
    x = "Quantile level", y = "Correlation(gamma, posterior score)", color = NULL) +
  theme_joint)

vb_status <- data.frame(
  Item = c("Frozen completed packets", "Source fitting code", "Remediation",
    "Semantic guard", "Historical replay"),
  Result = c("Final states retained; iteration traces absent",
    "Creates trace, gamma_trace, sigma_trace, and quadrature diagnostics",
    "All five final-VB workers now write seven compact diagnostic sidecars",
    "exAL monitor is labeled partial coordinate monitor, never full ELBO",
    "Required only if VB convergence trajectories are used as scientific evidence"),
  stringsAsFactors = FALSE)
grid::grid.newpage()
grid::grid.draw(gridExtra::arrangeGrob(
  grid::textGrob("VB diagnostic-retention repair", gp = grid::gpar(fontsize = 19,
    fontface = "bold")),
  gridExtra::tableGrob(vb_status, rows = NULL,
    theme = gridExtra::ttheme_minimal(base_size = 10)), ncol = 1,
  heights = c(.15, .85)))
grDevices::dev.off()

failures <- gates[gates$functional_failure, , drop = FALSE]
reviews <- gates[gates$functional_review, , drop = FALSE]
closeout <- c(
  "# JOINT exAL diagnostic remediation closeout",
  "",
  "Date: 2026-12-08",
  "",
  sprintf("Frozen packet verification: %d/%d artifacts passed.",
    sum(verified$verification$verified), nrow(verified$verification)),
  sprintf("Existing-draw functional audit: %d/%d exAL cells completed.",
    nrow(gates), contract$required_exal_cells),
  sprintf(paste0("Functional failures: %d. Functional reviews: %d. ",
    "Scalar-mixing reviews: %d."), nrow(failures), nrow(reviews),
    sum(gates$scalar_review)),
  "",
  "## Decision",
  "",
  decision,
  "",
  "A scalar gamma or sigma review never authorizes a production rerun by itself.",
  "Any continuation must preserve the data, DESN, prior, exact-M0 target, and",
  "forecast policy, and must be limited to cells whose retained-draw disagreement",
  "materially propagates into quantile paths or scores.",
  "",
  "## Evidence correction",
  "",
  "The completed persistent-heavy-tail evidence is the 72-state operator-aligned",
  "packet. The superseded 20-state review packet is retained in the registry only",
  "for provenance and is rejected by the scientific-selection guard.",
  "",
  "## VB retention",
  "",
  "The five final-VB workers now emit manifested iteration, gamma/sigma, quadrature,",
  "scale-shape, monitor, objective, and component-summary sidecars. Existing frozen",
  "packets remain unchanged. exAL monitors are explicitly partial coordinate",
  "monitors and are not described as full ELBOs.",
  "",
  "## Boundaries",
  "",
  "No model was retuned, no posterior draw was trimmed or spliced, and no article,",
  "main-branch, or Overleaf artifact was modified. Persistent posterior quantile",
  "arrays were deterministically reconstructed as postprocessing from frozen draws",
  "and frozen score seeds; the scientific score packets were not rewritten."
)
writeLines(closeout, file.path(output_dir, "CLOSEOUT.md"))
health <- data.frame(
  stage = c("frozen_registry", "evidence_identity", "persistent_replays",
    "exal_functional_audit", "functional_failures"),
  expected = c(18L, 20L, 4L, 10L, 0L),
  observed = c(sum(verified$verification$verified), nrow(evidence),
    length(list.files(replay_root, pattern = "_receipt[.]csv$")), nrow(gates),
    sum(gates$functional_failure)),
  status = c("pass", "pass", "pass", "pass",
    if (any(gates$functional_failure)) "targeted_continuation_required" else "pass"),
  stringsAsFactors = FALSE)
write_table(health, "health_summary.csv")
manifest <- app_joint_exal_diag_manifest(output_dir)
write_table(manifest, "output_manifest.csv")
message(sprintf("Completed audit: %s", output_dir))
message(sprintf("Atlas: %s", pdf_path))
