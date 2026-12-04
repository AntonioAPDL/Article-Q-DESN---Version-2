if (!exists("control_root", inherits = TRUE)) {
  stop("control_root must be defined before sourcing the RNNC V2 bootstrap.",
    call. = FALSE)
}
control_root <- normalizePath(get("control_root", inherits = TRUE), mustWork = TRUE)
sys.source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_regime_rnnc_benchmark_v1_bootstrap.R"), envir = environment())
sys.source(file.path(control_root, "application", "R",
  "joint_qdesn_regime_rnnc_calibration_v2.R"), envir = environment())
