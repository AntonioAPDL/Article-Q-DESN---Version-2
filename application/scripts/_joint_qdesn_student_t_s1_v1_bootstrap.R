if (!exists("control_root", inherits = TRUE)) {
  stop("control_root must be defined before sourcing the Student-t S1 bootstrap.",
    call. = FALSE)
}
control_root <- normalizePath(get("control_root", inherits = TRUE), mustWork = TRUE)
source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
for (file in c("joint_qdesn_student_t_r1b_v1.R",
    "joint_qdesn_student_t_local_expansion_v1.R", "joint_qdesn_student_t_r2_v1.R",
    "joint_qdesn_student_t_r3_v1.R", "joint_qdesn_student_t_rhs_v1.R",
    "joint_qdesn_student_t_m1_v1.R", "joint_qdesn_student_t_t1_v1.R",
    "joint_qdesn_student_t_s1_v1.R")) {
  source(file.path(control_root, "application", "R", file))
}
