if (!exists("control_root", inherits = TRUE)) {
  stop("control_root must be defined before sourcing the Nonlinear S1 bootstrap.",
    call. = FALSE)
}
control_root <- normalizePath(get("control_root", inherits = TRUE), mustWork = TRUE)
source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
for (file in c("joint_qdesn_nonlinear_r1b_v1.R",
    "joint_qdesn_nonlinear_local_expansion_v1.R", "joint_qdesn_nonlinear_r2_v1.R",
    "joint_qdesn_nonlinear_r3_v1.R", "joint_qdesn_nonlinear_rhs_frontier_v1.R",
    "joint_qdesn_nonlinear_m1_v1.R", "joint_qdesn_nonlinear_t1_v1.R",
    "joint_qdesn_nonlinear_s1_v1.R")) {
  source(file.path(control_root, "application", "R", file))
}
