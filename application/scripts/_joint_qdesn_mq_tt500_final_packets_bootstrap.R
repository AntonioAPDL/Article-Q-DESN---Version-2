source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
source("application/scripts/_joint_qdesn_functional_coverage_v1_bootstrap.R")
for (module in c("joint_qdesn_mq1300_review", "joint_qdesn_mq_tt500_preflight",
    "joint_qdesn_mq_tt500_screen", "joint_qdesn_stronger_window_quantile",
    "joint_qdesn_normal_m1_v1", "joint_qdesn_normal_final_vb_v1",
    "joint_qdesn_regime_exal_diagnostic_mcmc_v1", "joint_qdesn_normal_final_mcmc_score_v1",
    "joint_qdesn_stronger_window_score", "joint_qdesn_recursive_predictive_mixture_protected_v1",
    "joint_qdesn_mq_tt500_final_fit", "joint_qdesn_mq_tt500_final_packets")) {
  source(file.path("application/R", paste0(module, ".R")))
}
