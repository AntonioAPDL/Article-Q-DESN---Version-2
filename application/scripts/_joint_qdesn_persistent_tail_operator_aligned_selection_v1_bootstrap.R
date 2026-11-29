#!/usr/bin/env Rscript

repo_root <- if (dir.exists(file.path(getwd(), "application", "R"))) {
  normalizePath(getwd())
} else {
  file_arg <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1L])
  normalizePath(file.path(dirname(file_arg), "..", ".."))
}
Sys.setenv(
  OMP_NUM_THREADS = "1", OPENBLAS_NUM_THREADS = "1", MKL_NUM_THREADS = "1",
  VECLIB_MAXIMUM_THREADS = "1", NUMEXPR_NUM_THREADS = "1"
)
source(file.path(repo_root, "application", "scripts",
  "_joint_qdesn_recursive_predictive_mixture_protected_v1_bootstrap.R"))
source(file.path(repo_root, "application", "R",
  "joint_qdesn_persistent_tail_operator_aligned_selection.R"))
source(file.path(repo_root, "application", "R",
  "joint_qdesn_persistent_tail_operator_aligned_final.R"))
