if (!exists("control_root", inherits = TRUE)) {
  stop("control_root must be defined before sourcing the Laplace Bridge final VB bootstrap.",
    call. = FALSE)
}
control_root <- normalizePath(get("control_root", inherits = TRUE), mustWork = TRUE)
sys.source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_laplace_s1_v1_bootstrap.R"), envir = environment())
sys.source(file.path(control_root, "application", "R",
  "joint_qdesn_laplace_final_vb_v1.R"), envir = environment())
