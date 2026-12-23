#!/usr/bin/env Rscript

file_arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[1L]
root <- normalizePath(file.path(dirname(sub("^--file=", "", file_arg)), "..", ".."), mustWork = TRUE)
source(file.path(root, "application/R/00_packages.R"))
app_set_repo_root(root)
source(app_path("application/R/glofas_qdesn_method_migration.R"))

args <- app_parse_args(list(
  runtime_root = "local_trackers/runtime_configs/glofas_qdesn_method_migration_qualification_20261223",
  handoff = "/data/jaguir26/local/src/Article-Q-DESN/local_trackers/QDESN_APPLICATION_HANDOFF.md",
  test_results = ""
))
runtime_root <- app_resolve_path(args$runtime_root, must_work = FALSE)
output_dir <- file.path(runtime_root, "qualification")
test_results <- if (nzchar(as.character(args$test_results))) {
  app_read_csv(app_resolve_path(args$test_results, must_work = TRUE))
} else NULL
result <- app_glofas_qdesn_write_qualification(root,
  app_resolve_path(args$handoff, must_work = TRUE), output_dir, test_results)
cat(sprintf("decision=%s\n", result$decision))
cat(sprintf("qualification_dir=%s\n", output_dir))

