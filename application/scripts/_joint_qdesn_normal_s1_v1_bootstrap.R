if (!exists("control_root", inherits = TRUE)) {
  stop("control_root must be defined before sourcing the Normal Bridge S1 bootstrap.",
    call. = FALSE)
}
control_root <- normalizePath(get("control_root", inherits = TRUE), mustWork = TRUE)
source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
for (file in c("joint_qdesn_normal_r1b_v1.R",
    "joint_qdesn_normal_local_expansion_v1.R", "joint_qdesn_normal_r2_v1.R",
    "joint_qdesn_normal_r3_v1.R", "joint_qdesn_normal_rhs_frontier_v1.R",
    "joint_qdesn_normal_m1_v1.R", "joint_qdesn_normal_t1_v1.R",
    "joint_qdesn_normal_s1_v1.R")) {
  source(file.path(control_root, "application", "R", file))
}
