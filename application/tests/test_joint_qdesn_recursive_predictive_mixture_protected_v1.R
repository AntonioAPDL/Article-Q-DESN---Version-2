#!/usr/bin/env Rscript

source("application/scripts/_joint_qdesn_recursive_predictive_mixture_protected_v1_bootstrap.R")
ct <- app_joint_qmixpc_read_contract()
stopifnot(
  identical(ct$seed_offsets, 93000:93002),
  identical(ct$expected_dgp_seeds, 202724600:202724602),
  ct$replicates == 3L,
  ct$posterior_draws == 126L,
  ct$inner_paths == 16L,
  ct$posterior_particles == 2016L,
  ct$chains_per_cell == 3L,
  ct$selected_al_arm == "v8_prior_098",
  ct$selected_exal_arm == "v8_prior_105",
  ct$exal_method == "M0_v_collapsed_support_logit",
  ct$al_sigma_support == "(0,Inf)",
  ct$minimum_favorable == 2L,
  !ct$scalar_mixing_is_hard_gate,
  ct$article_fixture_forbidden,
  ct$retuning_forbidden,
  !ct$automatic_article_promotion
)
body_mcmc <- paste(deparse(app_joint_pht8_fit_mcmc), collapse = "\n")
body_score <- paste(deparse(app_joint_qmixpc_run_score), collapse = "\n")
stopifnot(
  grepl("sigma_bounds = c(0, Inf)", body_mcmc, fixed = TRUE),
  grepl("contract$exal_method", body_mcmc, fixed = TRUE),
  grepl("app_joint_qmix_particle_forecast", body_score, fixed = TRUE),
  grepl("app_joint_recursive_mean_design", body_score, fixed = TRUE),
  grepl("app_joint_qmixpc_functional_diagnostics", body_score, fixed = TRUE),
  grepl("particle_index", body_score, fixed = TRUE),
  grepl("uniforms", body_score, fixed = TRUE)
)
for (path in c(
  "application/scripts/prepare_joint_qdesn_recursive_predictive_mixture_protected_v1.R",
  "application/scripts/run_joint_qdesn_recursive_predictive_mixture_protected_v1_worker.R",
  "application/scripts/check_joint_qdesn_recursive_predictive_mixture_protected_v1.R",
  "application/scripts/finalize_joint_qdesn_recursive_predictive_mixture_protected_v1.R")) parse(file = path)
set.seed(20261129)
posterior_q <- array(rnorm(12L * 2L * 60L), dim = c(12L, 2L, 60L))
functional <- app_joint_qmixpc_functional_diagnostics(
  posterior_q, rep(1:3, each = 20L), c(.25, .75), "test_policy")
stopifnot(nrow(functional) == 18L, all(functional$policy == "test_policy"),
  all(is.finite(functional$rank_rhat)), all(is.finite(functional$folded_rhat)))
cat("test_joint_qdesn_recursive_predictive_mixture_protected_v1: PASS\n")
