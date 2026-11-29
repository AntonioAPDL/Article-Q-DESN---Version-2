#!/usr/bin/env Rscript

source("application/scripts/_joint_qdesn_recursive_predictive_mixture_bootstrap.R")
args <- app_parse_args(list(source_root = "", output_root = ""))
source_root <- app_resolve_path(args$source_root, must_work = TRUE)
output_root <- app_resolve_path(args$output_root, must_work = FALSE)
if (dir.exists(output_root) && length(list.files(output_root, all.files = TRUE, no.. = TRUE))) {
  stop("Predictive-mixture output root already exists and is nonempty.", call. = FALSE)
}
app_ensure_dir(output_root); app_ensure_dir(file.path(output_root, "workers"))
contract <- app_joint_qmix_read_contract()

inventory_path <- file.path(source_root, "transfer_inventory.csv")
if (!file.exists(inventory_path) ||
    app_sha256_file(inventory_path) != contract$source_transfer_inventory_sha256) {
  stop("Frozen V12 source inventory does not match the contract.", call. = FALSE)
}
required <- c("frozen_contract.csv", "mcmc_score_plan.csv",
  "frozen_qualification_selection.csv", "v8_mcmc_score_summary.csv",
  "mcmc_score_finalization_manifest.csv", "transfer_inventory.csv")
paths <- file.path(source_root, required)
if (any(!file.exists(paths))) stop("Frozen V12 source files are incomplete.", call. = FALSE)

source_contract <- app_joint_pht8_read_contract(file.path(source_root, "frozen_contract.csv"))
plan <- app_read_csv(file.path(source_root, "mcmc_score_plan.csv"))
selection <- app_read_csv(file.path(source_root, "frozen_qualification_selection.csv"))
selected <- setNames(selection$selected_arm_id, selection$likelihood_family)
plan <- plan[plan$context_id %in% contract$context_ids &
  plan$arm_id == selected[plan$likelihood_family], , drop = FALSE]
plan <- plan[order(plan$context_id, match(plan$likelihood_family,
  contract$likelihood_families)), , drop = FALSE]
if (nrow(plan) != 6L ||
    !identical(sort(unique(plan$context_id)), contract$context_ids) ||
    !identical(unique(plan$arm_id[plan$likelihood_family == "AL"]),
      contract$selected_al_arm) ||
    !identical(unique(plan$arm_id[plan$likelihood_family == "exAL"]),
      contract$selected_exal_arm)) {
  stop("Frozen selected V12 worker plan differs from the experiment contract.", call. = FALSE)
}
plan$worker_id <- seq_len(nrow(plan))
plan$fixed_uniform_seed <- contract$seed_base + plan$worker_id * 1009L
plan$posterior_uniform_seed <- contract$seed_base + plan$worker_id * 2018L
plan$source_root <- normalizePath(source_root, mustWork = TRUE)

source_inventory <- data.frame(
  relative_path = required,
  size_bytes = as.numeric(file.info(paths)$size),
  sha256 = unname(tools::sha256sum(paths)),
  stringsAsFactors = FALSE)
git_state <- data.frame(
  branch = system("git branch --show-current", intern = TRUE),
  head = system("git rev-parse HEAD", intern = TRUE),
  source_branch = contract$source_branch,
  source_head = contract$source_head,
  stringsAsFactors = FALSE)
files <- c(
  frozen_contract = app_write_csv(contract$table,
    file.path(output_root, "frozen_contract.csv")),
  source_inventory = app_write_csv(source_inventory,
    file.path(output_root, "source_inventory.csv")),
  worker_plan = app_write_csv(plan, file.path(output_root, "worker_plan.csv")),
  git_state = app_write_csv(git_state, file.path(output_root, "git_state.csv")))
readiness <- data.frame(
  status = "READY_FOR_NO_REFIT_OPERATOR_EXPERIMENT",
  workers = nrow(plan), contexts = length(contract$context_ids),
  likelihood_families = length(contract$likelihood_families),
  model_refits = 0L, protected_article_rows_used_for_selection = 0L,
  stringsAsFactors = FALSE)
files <- c(files, readiness = app_write_csv(readiness,
  file.path(output_root, "launch_readiness.csv")))
app_joint_shared_write_manifest(output_root, files,
  filename = "preparation_manifest.csv")
if (!all(app_joint_shared_verify_manifest(output_root,
    file.path(output_root, "preparation_manifest.csv"))$verified)) {
  stop("Predictive-mixture preparation manifest failed.", call. = FALSE)
}
cat(sprintf("Prepared %d no-refit predictive-mixture workers at %s\n",
  nrow(plan), normalizePath(output_root, mustWork = TRUE)))
