#!/usr/bin/env Rscript

source("application/scripts/_joint_qdesn_recursive_predictive_mixture_protected_v1_bootstrap.R")
args <- app_parse_args(list(source_root = "", root = ""))
source_root <- app_resolve_path(args$source_root, must_work = TRUE)
root <- app_resolve_path(args$root, must_work = FALSE)
print(app_joint_qmixpc_prepare(source_root, root), row.names = FALSE)
