#!/usr/bin/env Rscript

source("application/scripts/_joint_qdesn_persistent_tail_operator_aligned_selection_v1_bootstrap.R")
args <- app_parse_args(list(root = app_joint_ptoa_default_root()))
root <- app_resolve_path(args$root, must_work = TRUE)
print(app_joint_ptoa_prepare(root))
