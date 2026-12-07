if (!exists("control_root", inherits = TRUE)) {
  stop("control_root must be defined before sourcing the Gaussian-mixture final score bootstrap.",
    call. = FALSE)
}
control_root <- normalizePath(get("control_root", inherits = TRUE), mustWork = TRUE)
sys.source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_regime_exal_diagnostic_mcmc_v1_bootstrap.R"),
  envir = environment())
# These helpers are scenario-neutral despite their historical namespace.
app_joint_gaussian_mixture_final_git_state <- app_joint_regime_diag_git_state
app_joint_gaussian_mixture_final_fit_functionals <-
  app_joint_regime_diag_fit_functionals
app_joint_gaussian_mixture_final_functional_rows <-
  app_joint_regime_diag_functional_rows
app_joint_gaussian_mixture_final_seal_worker <- app_joint_regime_diag_seal_worker
sys.source(file.path(control_root, "application", "R",
  "joint_qdesn_recursive_dgp_oracle.R"), envir = environment())
sys.source(file.path(control_root, "application", "R",
  "joint_qdesn_stronger_window_score.R"), envir = environment())
sys.source(file.path(control_root, "application", "R",
  "joint_qdesn_recursive_predictive_mixture_protected_v1.R"),
  envir = environment())
sys.source(file.path(control_root, "application", "R",
  "joint_qdesn_gaussian_mixture_final_mcmc_score_v1.R"), envir = environment())
