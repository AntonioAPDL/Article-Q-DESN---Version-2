#!/usr/bin/env Rscript

script_arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)
script_path <- if (length(script_arg)) sub("^--file=", "", script_arg[[1L]]) else ""
repo_root <- if (nzchar(script_path)) normalizePath(file.path(dirname(script_path), "..", ".."), mustWork = TRUE) else getwd()
source(file.path(repo_root, "application/R/00_packages.R"))
app_set_repo_root(repo_root)
args <- app_parse_args(list(
  runtime_root = "local_trackers/runtime_configs/glofas_recursive_qmix_pilot_20261208",
  expected_jobs = ""
))
root <- app_resolve_path(args$runtime_root, must_work = TRUE)
status_dir <- file.path(root, "status")
count <- function(suffix) length(list.files(status_dir, paste0("\\.", suffix, "$"), full.names = TRUE))
completed <- count("completed")
running <- count("running")
failed <- count("failed")
contracts <- list.files(file.path(root, "tables"), "_contract\\.csv$", full.names = TRUE)
rows <- if (length(contracts)) do.call(rbind, lapply(contracts, read.csv, stringsAsFactors = FALSE)) else data.frame()
expected <- suppressWarnings(as.integer(args$expected_jobs))
pending <- if (is.finite(expected)) max(expected - completed - running - failed, 0L) else NA_integer_
health <- data.frame(
  expected = if (is.finite(expected)) expected else NA_integer_,
  completed = completed, running = running, failed = failed, pending = pending,
  contracts = nrow(rows), stringsAsFactors = FALSE
)
print(health, row.names = FALSE)
if (nrow(rows)) {
  print(rows[, c("job_id", "part", "model_family", "particles", "runtime_seconds",
    "selection_eligible", "article_authority_eligible")], row.names = FALSE)
  stopifnot(all(!rows$selection_eligible), all(!rows$article_authority_eligible))
}
if (failed > 0L) quit(status = 2L)
if (is.finite(expected) && completed == expected && nrow(rows) == expected) {
  cat("GLOFAS_QMIX_MECHANISM_PILOT_COMPLETE\n")
} else cat("GLOFAS_QMIX_MECHANISM_PILOT_INCOMPLETE\n")
