#!/usr/bin/env Rscript
source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
source("application/scripts/_joint_qdesn_functional_coverage_v1_bootstrap.R")
for (m in c("joint_qdesn_mq1300_review", "joint_qdesn_mq_tt500_preflight",
    "joint_qdesn_mq_tt500_screen", "joint_qdesn_stronger_window_quantile",
    "joint_qdesn_normal_m1_v1", "joint_qdesn_normal_final_vb_v1",
    "joint_qdesn_normal_final_mcmc_score_v1", "joint_qdesn_mq_tt500_final_fit")) {
  source(file.path("application/R", paste0(m, ".R")))
}
stopifnot(getRversion() == "4.6.0")
p <- app_tt500_policy(TRUE)
r <- app_joint_sw_read_registry()
info <- r[r$scenario_id == "persistent_heavy_tail", ]
spec <- app_tt500_registry(info$scenario_id, p)
spec$rhs_zeta2_fixed <- .1
spec$normal_rhs_tau0 <- .01
spec$quantile_rhs_tau0 <- .01
spec$multiplier <- 1
design <- app_tt500_final_design(info, spec, p, generated = TRUE)
row_dgp <- design$dgp_row
full <- app_joint_qdesn_fixture_from_registry_row(row_dgp)
full$registry_row <- row_dgp
map <- app_joint_mq_window_map(p$base$protected)
oracle <- list(scenario_id = full$scenario_id, forecast_map = map,
  observed_y = full$y[map$full_time_index], tau = p$science$tau,
  weights = p$science$weights)
scoring <- app_tt500_final_bind_score(full, spec, p, design, oracle)
stopifnot(nrow(scoring$forecast_map) == 990L)
oracle$observed_y[[1L]] <- oracle$observed_y[[1L]] + 1
stopifnot(inherits(try(app_tt500_final_bind_score(full, spec, p, design,
  oracle), silent = TRUE), "try-error"))
bad <- design; bad$score_local <- 1001L
stopifnot(inherits(try(app_tt500_final_vb(bad, spec, p, smoke = TRUE), silent = TRUE), "try-error"))
vb <- app_tt500_final_vb(design, spec, p, smoke = TRUE)
ct <- app_tt500_final_mcmc_contract(vb)
stopifnot(length(vb$fit_only$y) == 500L, nrow(vb$fit_only$Z) == 500L,
  !length(vb$fit_only$score_local), vb$fit_only$protected_rows_written == 0L)
for (model in p$science$final_models) {
  row <- data.frame(model_id = model, fit_structure = if (startsWith(model, "joint"))
    "joint" else "independent", likelihood_family = if (grepl("exqdesn", model))
    "exAL" else "AL", n_iter = 8L, burn = 2L, thin = 1L, chain_id = 1L,
    chain_seed = 86021L, chain_start_seed = 86123L)
  target <- app_joint_normal_final_target(row, vb$fit_only, vb$packet, ct)
  kernel <- app_joint_normal_final_sampler(row, ct)
  stopifnot(nchar(target$hash) == 64L, nchar(kernel$hash) == 64L,
    !identical(target$hash, kernel$hash))
  init <- app_joint_normal_final_init(vb$packet, row, vb$fit_only$tau)
  fit <- app_joint_normal_final_fit(row, vb$fit_only, vb$packet, init, target, ct)
  draws <- app_joint_article_draw_frame(fit)
  stopifnot(nrow(draws) == row$n_iter - row$burn,
    all(is.finite(as.matrix(draws[, -1L, drop = FALSE]))))
  if (row$likelihood_family == "exAL") {
    stopifnot(identical(fit$inference_method_id, ct$exal_method))
  }
  cat(sprintf("%s: finite generated fit-only draws\n", model))
}
cat("TT500 generated all-500 four-cell VB and fit-only AL/M0 chain contracts: PASS\n")
