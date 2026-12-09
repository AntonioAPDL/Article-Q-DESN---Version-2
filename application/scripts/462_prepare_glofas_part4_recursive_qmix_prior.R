#!/usr/bin/env Rscript

script_arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)
script_path <- if (length(script_arg)) sub("^--file=", "", script_arg[[1L]]) else ""
repo_root <- if (nzchar(script_path)) normalizePath(file.path(dirname(script_path), "..", ".."), mustWork = TRUE) else getwd()
source(file.path(repo_root, "application/R/00_packages.R")); app_set_repo_root(repo_root)
for (path in c(
  "latent_path_vb_al.R", "glofas_part4_normal_driver_prior.R",
  "glofas_recursive_quantile_mixture.R"
)) source(app_path("application/R", path))

args <- app_parse_args(list(
  part3_runtime_root = "",
  source_part4_runtime_root = "",
  source_repo_root = "",
  runtime_root = "",
  run_label = "glofas_part4_recursive_qmix_prior_alt_20261208"
))
part3_root <- normalizePath(args$part3_runtime_root, mustWork = TRUE)
source_root <- normalizePath(args$source_part4_runtime_root, mustWork = TRUE)
source_repo <- normalizePath(args$source_repo_root, mustWork = TRUE)
runtime_root <- app_resolve_path(args$runtime_root, must_work = FALSE)
run_label <- as.character(args$run_label)[[1L]]
if (!nzchar(run_label) || dir.exists(runtime_root)) {
  stop("Part 4 qmix runtime label is empty or destination already exists.", call. = FALSE)
}
invisible(lapply(file.path(runtime_root, c(
  "configs", "objects", "predictions", "scores", "traces", "coefficients",
  "logs", "status", "manifests", "reports"
)), dir.create, recursive = TRUE, showWarnings = FALSE))

families <- c("independent_al", "independent_exal", "joint_al", "joint_exal")
part3_paths <- file.path(
  part3_root, "objects",
  sprintf("part3_%s_qmix_s125_r4_qmix.rds", families)
)
part3_markers <- file.path(
  part3_root, "status",
  sprintf("part3_%s_qmix_s125_r4.completed", families)
)
if (any(!file.exists(c(part3_paths, part3_markers)))) {
  stop("All four 500-path Part 3 qmix alternatives must be complete.", call. = FALSE)
}
joint_path <- part3_paths[families == "joint_al"]
joint <- readRDS(joint_path)
accepted_prior_path <- file.path(source_root, "objects", "part4_normal_driver_prior.rds")
accepted_prior <- readRDS(accepted_prior_path)
accepted_dates <- as.Date(accepted_prior$contract$future_dates)
if (!identical(as.character(accepted_prior$contract$source), "part3_normal_rhs_recursive_driver_bank")) {
  stop("Source Part 4 runtime does not contain the accepted Normal-RHS prior.", call. = FALSE)
}
prior <- app_glofas_qmix_part4_driver_prior(
  joint, joint_path, expected_dates = accepted_dates, expected_paths = 500L
)
app_validate_glofas_part4_normal_driver_prior(
  prior, expected_dates = accepted_dates, expected_scale = "log1p", expected_paths = 500L
)
prior_path <- file.path(runtime_root, "objects", "part4_normal_driver_prior.rds")
saveRDS(prior, prior_path, version = 3)

source_manifest_path <- file.path(source_root, "configs", "part4_model_manifest.csv")
source_manifest <- app_read_csv(source_manifest_path)
quantile_family <- source_manifest$part4_family %in% c(
  "independent_al_rhs_vb", "independent_exal_rhs_vb", "joint_al_rhs_vb", "joint_exal_rhs_vb"
)
manifest <- source_manifest[quantile_family, , drop = FALSE]
source_ids <- as.character(source_manifest$run_id)
normal_rhs_id <- source_ids[source_manifest$part4_family == "normal_rhs_vb_diagnostic"]
if (length(normal_rhs_id) != 1L || nrow(manifest) != 16L) {
  stop("Source Part 4 manifest does not contain the expected 16 quantile jobs.", call. = FALSE)
}
id_map <- setNames(
  sub("^glofas_part4_search3_dependency_closure_20260930_r4", run_label, manifest$run_id),
  manifest$run_id
)
map_dependency <- function(value) {
  dependencies <- strsplit(as.character(value), "\\|", fixed = FALSE)[[1L]]
  dependencies <- dependencies[nzchar(dependencies)]
  if (!length(dependencies)) return("")
  paste(vapply(dependencies, function(id) {
    if (id %in% names(id_map)) unname(id_map[[id]]) else id
  }, character(1L)), collapse = "|")
}
manifest$run_id <- unname(id_map[manifest$run_id])
manifest$dependencies <- vapply(manifest$dependencies, map_dependency, character(1L))
manifest$run_label <- run_label
manifest$status <- "pending_dependency"
for (column in c("config_path", "model_grid_path", "quantile_grid_path")) {
  manifest[[column]] <- vapply(manifest[[column]], function(path) {
    normalizePath(file.path(source_repo, path), mustWork = TRUE)
  }, character(1L))
}
manifest$launch_command <- sprintf(
  "Rscript application/scripts/386_run_glofas_part4_latent_family_job.R --runtime_root '%s' --job_id '%s'",
  runtime_root, manifest$run_id
)
manifest_path <- file.path(runtime_root, "configs", "part4_model_manifest.csv")
app_write_csv(manifest, manifest_path)

link_one <- function(source, destination) {
  source <- normalizePath(source, mustWork = TRUE)
  if (!file.symlink(source, destination)) stop(sprintf("Could not link %s.", destination), call. = FALSE)
}
link_one(
  file.path(source_root, "objects", "part4_shared_design_truth_free.rds"),
  file.path(runtime_root, "objects", "part4_shared_design_truth_free.rds")
)
link_one(
  file.path(source_root, "objects", "part4_scoring_panel_sidecar.rds"),
  file.path(runtime_root, "objects", "part4_scoring_panel_sidecar.rds")
)
link_one(
  file.path(source_root, "objects", paste0(normal_rhs_id, "_fit_side.rds")),
  file.path(runtime_root, "objects", paste0(normal_rhs_id, "_fit_side.rds"))
)
link_one(
  file.path(source_root, "status", paste0(normal_rhs_id, ".completed")),
  file.path(runtime_root, "status", paste0(normal_rhs_id, ".completed"))
)
audit_source <- file.path(source_root, "manifests", "part4_fixed_window_audit.csv")
if (file.exists(audit_source)) {
  link_one(audit_source, file.path(runtime_root, "manifests", "part4_fixed_window_audit.csv"))
}

provenance_paths <- c(
  part3_paths, source_manifest_path, accepted_prior_path, prior_path,
  file.path(source_root, "objects", "part4_shared_design_truth_free.rds"),
  file.path(source_root, "objects", "part4_scoring_panel_sidecar.rds"),
  file.path(source_root, "objects", paste0(normal_rhs_id, "_fit_side.rds")),
  app_path("application/R/glofas_recursive_quantile_mixture.R"),
  app_path("application/scripts/462_prepare_glofas_part4_recursive_qmix_prior.R"),
  app_path("application/scripts/386_run_glofas_part4_latent_family_job.R")
)
provenance <- app_glofas_qmix_provenance(provenance_paths)
provenance$role <- c(
  paste0("part3_qmix_", families), "accepted_part4_manifest", "accepted_normal_driver_prior_contract", "qmix_moment_matched_prior",
  "accepted_truth_free_design", "accepted_scoring_sidecar", "accepted_normal_rhs_initializer",
  "qmix_implementation", "alternative_preparer", "unchanged_part4_worker"
)
app_write_csv(provenance, file.path(runtime_root, "manifests", "source_provenance.csv"))

readiness <- list(
  schema_version = "glofas_part4_recursive_qmix_prior_alternative_v1",
  generated_at = format(Sys.time(), tz = "UTC", usetz = TRUE),
  run_label = run_label,
  runtime_root = normalizePath(runtime_root, mustWork = TRUE),
  source_part4_runtime_root = source_root,
  part3_runtime_root = part3_root,
  prior_source = prior$contract$source,
  prior_contract_hash = prior$contract_hash,
  prior_sha256 = app_sha256_file(prior_path),
  prior_paths = prior$contract$n_paths,
  prior_horizon = prior$contract$horizon,
  quantile_jobs = nrow(manifest),
  normal_models_rerun = FALSE,
  future_truth_used_to_build_prior = FALSE,
  selection_eligible = FALSE,
  article_authority_eligible = FALSE,
  ready = TRUE
)
app_write_json(readiness, file.path(runtime_root, "configs", "readiness.json"))
cat(sprintf("PART4_QMIX_ALTERNATIVE_READY runtime_root=%s jobs=%d\n", runtime_root, nrow(manifest)))
