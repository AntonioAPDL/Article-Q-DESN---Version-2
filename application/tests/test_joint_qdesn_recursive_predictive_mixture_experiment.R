#!/usr/bin/env Rscript

source("application/scripts/_joint_qdesn_recursive_predictive_mixture_bootstrap.R")
ct <- app_joint_qmix_read_contract()
worker_body <- paste(deparse(body(function() {
  source("application/scripts/run_joint_qdesn_recursive_predictive_mixture_v1_worker.R")
})), collapse = "\n")
worker_text <- paste(readLines(
  "application/scripts/run_joint_qdesn_recursive_predictive_mixture_v1_worker.R",
  warn = FALSE), collapse = "\n")
stopifnot(
  ct$model_refit_forbidden,
  ct$article_fixture_selection_forbidden,
  ct$dense_grid_forbidden,
  grepl("app_joint_qmix_particle_forecast", worker_text, fixed = TRUE),
  grepl("app_joint_recursive_teacher_forced_audit", worker_text, fixed = TRUE),
  grepl("maximum_absolute_quantile_difference", worker_text, fixed = TRUE),
  grepl("current_mean_state", worker_text, fixed = TRUE),
  grepl("oracle_input_diagnostic", worker_text, fixed = TRUE),
  !grepl("app_joint_pht8_fit_mcmc", worker_text, fixed = TRUE),
  !grepl("app_joint_pht8_fit_vb", worker_text, fixed = TRUE),
  file.exists("application/scripts/finalize_joint_qdesn_recursive_predictive_mixture_v1.R")
)
for (path in c(
  "application/scripts/prepare_joint_qdesn_recursive_predictive_mixture_v1.R",
  "application/scripts/run_joint_qdesn_recursive_predictive_mixture_v1_worker.R",
  "application/scripts/check_joint_qdesn_recursive_predictive_mixture_v1.R",
  "application/scripts/finalize_joint_qdesn_recursive_predictive_mixture_v1.R")) {
  parse(file = path)
}
cat("test_joint_qdesn_recursive_predictive_mixture_experiment: PASS\n")
