if (!exists("control_root", inherits = TRUE)) {
  stop("control_root must be defined before sourcing the K73 forecast-UQ bootstrap.",
    call. = FALSE)
}
control_root <- normalizePath(get("control_root", inherits = TRUE), mustWork = TRUE)
sys.source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_regime_dense73_vb_al_v1_bootstrap.R"), envir = environment())
sys.source(file.path(control_root, "application", "R",
  "joint_qdesn_regime_dense73_forecast_uq_replay_v1.R"), envir = environment())
