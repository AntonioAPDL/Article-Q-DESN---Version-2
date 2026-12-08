#!/usr/bin/env Rscript

root <- if (dir.exists(file.path(getwd(), "application", "scripts"))) {
  normalizePath(getwd())
} else if (exists("repo_root", inherits = TRUE) &&
    dir.exists(file.path(get("repo_root", inherits = TRUE), "application", "scripts"))) {
  normalizePath(get("repo_root", inherits = TRUE))
} else {
  stop("Run the Nonlinear reservoir-friendly R1A bootstrap from the repository root.",
    call. = FALSE)
}
source(file.path(root, "application", "scripts",
  "_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R"))
source(file.path(root, "application", "R",
  "joint_qdesn_nonlinear_r1a_v1.R"))
