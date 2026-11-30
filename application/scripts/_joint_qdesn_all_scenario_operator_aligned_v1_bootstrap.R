#!/usr/bin/env Rscript

root <- if (dir.exists(file.path(getwd(), "application", "scripts"))) {
  normalizePath(getwd())
} else if (exists("repo_root", inherits = TRUE) &&
    dir.exists(file.path(get("repo_root", inherits = TRUE), "application", "scripts"))) {
  normalizePath(get("repo_root", inherits = TRUE))
} else {
  stop("Run the all-scenario operator-aligned bootstrap from the repository root.", call. = FALSE)
}
source(file.path(root, "application", "scripts",
  "_joint_qdesn_persistent_tail_fitfirst_v4_bootstrap.R"))
source(file.path(root, "application", "R", "joint_qdesn_recursive_predictive_mixture.R"))
source(file.path(root, "application", "R",
  "joint_qdesn_all_scenario_operator_aligned_campaign.R"))
