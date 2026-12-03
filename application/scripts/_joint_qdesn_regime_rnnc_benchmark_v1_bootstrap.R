if (!exists("control_root", inherits = TRUE)) {
  stop("control_root must be defined before sourcing the RNNC bootstrap.",
    call. = FALSE)
}
control_root <- normalizePath(get("control_root", inherits = TRUE), mustWork = TRUE)
sys.source(file.path(control_root, "application", "R",
  "joint_qdesn_dgp_integrated_acrps.R"), envir = environment())
sys.source(file.path(control_root, "application", "R",
  "joint_qdesn_recursive_dgp_oracle.R"), envir = environment())
sys.source(file.path(control_root, "application", "R",
  "joint_qdesn_regime_rnnc_benchmark_v1.R"), envir = environment())
