#!/usr/bin/env Rscript

source("application/scripts/_joint_qdesn_persistent_tail_operator_aligned_selection_v1_bootstrap.R")
args <- app_parse_args(list(root = app_joint_ptoa_default_root()))
root <- app_resolve_path(args$root, must_work = TRUE)
contract <- app_joint_ptoa_read_contract(file.path(root, "frozen_contract.csv"))
preparation <- app_joint_shared_verify_manifest(root, file.path(root, "preparation_manifest.csv"))
if (any(!preparation$verified)) stop("Preparation manifest failed.", call. = FALSE)
status <- app_joint_ptoa_check(root)
print(status$health)
if (file.exists(file.path(root, "selection_decision.csv"))) {
  print(app_read_csv(file.path(root, "selection_decision.csv")))
}
if (file.exists(file.path(app_joint_ptoa_final_root(root), "final_decision.csv"))) {
  print(app_read_csv(file.path(app_joint_ptoa_final_root(root), "final_decision.csv")))
}
cat(sprintf("contract=%s source_head=%s\n", contract$version, contract$qmix_head))
