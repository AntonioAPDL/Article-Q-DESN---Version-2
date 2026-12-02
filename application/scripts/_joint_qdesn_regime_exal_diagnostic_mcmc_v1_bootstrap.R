if (!exists("control_root", inherits = TRUE)) {
  stop("control_root must be defined before sourcing the regime exAL diagnostic bootstrap.",
    call. = FALSE)
}
control_root <- normalizePath(get("control_root", inherits = TRUE), mustWork = TRUE)
sys.source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_regime_final_vb_v1_bootstrap.R"), envir = environment())
sys.source(file.path(control_root, "application", "R",
  "joint_qdesn_regime_exal_diagnostic_mcmc_v1.R"), envir = environment())
