#!/usr/bin/env Rscript

source("application/scripts/_joint_qdesn_recursive_predictive_mixture_bootstrap.R")
args <- app_parse_args(list(root = ""))
root <- app_resolve_path(args$root, must_work = TRUE)
plan <- app_read_csv(file.path(root, "worker_plan.csv"))
dirs <- vapply(plan$worker_id, function(id) app_joint_qmix_worker_dir(root, id), character(1L))
done <- file.exists(file.path(dirs, "DONE"))
failed <- file.exists(file.path(dirs, "FAILED"))
summary <- data.frame(
  expected = nrow(plan), completed = sum(done), failed = sum(failed),
  running = sum(dir.exists(dirs) & !done & !failed),
  remaining = sum(!dir.exists(dirs)),
  stringsAsFactors = FALSE)
app_write_csv(summary, file.path(root, "health_summary.csv"))
print(summary, row.names = FALSE)
