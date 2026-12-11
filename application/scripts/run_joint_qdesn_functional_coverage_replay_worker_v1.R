#!/usr/bin/env Rscript

source(file.path(dirname(sub("^--file=", "", grep("^--file=",
  commandArgs(FALSE), value = TRUE)[1L])),
  "_joint_qdesn_functional_coverage_v1_bootstrap.R"))

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2L) {
  stop("Usage: replay_worker OUTPUT_DIR MODEL_ID", call. = FALSE)
}
output_dir <- normalizePath(args[[1L]], mustWork = FALSE)
model_id <- args[[2L]]
valid_models <- c("independent_qdesn_rhs", "joint_qdesn_rhs",
  "independent_exqdesn_rhs", "joint_exqdesn_rhs")
app_joint_fc_require(model_id %in% valid_models,
  "Persistent VB replay model ID is invalid.")
contract <- app_joint_fc_read_contract(file.path(repo_root, "application",
  "config", "joint_qdesn_functional_coverage_v1.csv"))
registry <- app_joint_fc_read_registry(file.path(repo_root, "application",
  "config", "joint_qdesn_functional_coverage_registry_v1.csv"))
scenario <- registry[registry$scenario_id == "persistent_heavy_tail", , drop = FALSE]
plan <- app_joint_fc_read_csv(file.path(scenario$mq_root, "score_plan.csv"))
row <- plan[plan$model_id == model_id & plan$inference_method == "vb", ,
  drop = FALSE]
app_joint_fc_require(nrow(row) == 1L, "Persistent VB replay row is not unique.")
path <- app_joint_fc_persistent_replay(scenario$mq_root, row, contract,
  file.path(output_dir, "posterior_quantile_replays"), NULL)
action <- readRDS(path)
app_joint_fc_require(identical(dim(action), c(990L, 7L, 126L)),
  "Persistent VB replay output dimensions are invalid.")
cat(sprintf("PERSISTENT_VB_REPLAY_COMPLETE model=%s sha256=%s\n",
  model_id, app_joint_fc_sha256(path)))
