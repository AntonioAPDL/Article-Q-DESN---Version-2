if (!exists("control_root", inherits = TRUE)) {
  stop("control_root must be defined before sourcing the dense-37 bootstrap.",
    call. = FALSE)
}
control_root <- normalizePath(get("control_root", inherits = TRUE), mustWork = TRUE)
sys.source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_regime_final_mcmc_score_v1_bootstrap.R"), envir = environment())
sys.source(file.path(control_root, "application", "R",
  "joint_qdesn_regime_dense19_vb_al_v1.R"), envir = environment())
sys.source(file.path(control_root, "application", "R",
  "joint_qdesn_regime_dense37_vb_al_v1.R"), envir = environment())
