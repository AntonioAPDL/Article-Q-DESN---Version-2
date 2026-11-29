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
  "_joint_qdesn_persistent_tail_v8_bootstrap.R"))
source(file.path(repo_root, "application", "R",
  "joint_qdesn_recursive_predictive_mixture.R"))

app_joint_qmix_contract_path <- function() app_path(
  "application/config/joint_qdesn_recursive_predictive_mixture_v1_contract.csv")

app_joint_qmix_read_contract <- function(path = app_joint_qmix_contract_path()) {
  tab <- app_read_csv(path)
  if (!identical(names(tab), c("name", "value")) || anyDuplicated(tab$name)) {
    stop("Predictive-mixture contract is malformed.", call. = FALSE)
  }
  value <- function(name) {
    row <- tab[tab$name == name, , drop = FALSE]
    if (nrow(row) != 1L) stop(sprintf("Contract lacks '%s'.", name), call. = FALSE)
    as.character(row$value[[1L]])
  }
  nums <- function(name) as.numeric(strsplit(value(name), ";", fixed = TRUE)[[1L]])
  out <- list(
    table = tab,
    version = value("contract_version"),
    source_branch = value("source_branch"), source_head = value("source_head"),
    source_runtime_tag = value("source_runtime_tag"),
    source_transfer_inventory_sha256 = value("source_transfer_inventory_sha256"),
    context_ids = as.integer(nums("development_context_ids")),
    likelihood_families = strsplit(value("likelihood_families"), ";", fixed = TRUE)[[1L]],
    selected_al_arm = value("selected_al_arm"),
    selected_exal_arm = value("selected_exal_arm"),
    tau = nums("quantile_grid"), weights = nums("trapezoidal_weights"),
    origins = as.integer(value("forecast_origins")),
    horizons = as.integer(value("forecast_horizons")),
    score_rows = as.integer(value("score_rows")),
    tail_rules = strsplit(value("tail_rules"), ";", fixed = TRUE)[[1L]],
    tail_cap_multiplier = as.numeric(value("tail_slope_cap_multiplier")),
    fixed_particle_counts = as.integer(nums("fixed_particle_counts")),
    fixed_particles = as.integer(value("fixed_particles")),
    posterior_draws = as.integer(value("posterior_draws")),
    inner_paths = as.integer(value("inner_paths_per_draw")),
    posterior_particles = as.integer(value("posterior_particles")),
    report_uniform_count = as.integer(value("report_uniform_count")),
    minimum_favorable_contexts = as.integer(value("minimum_favorable_contexts")),
    particle_score_tolerance = as.numeric(value("particle_relative_score_stability_tolerance")),
    horizon_one_tolerance = as.numeric(value("horizon_one_fixed_theta_tolerance")),
    teacher_tolerance = as.numeric(value("teacher_forced_design_tolerance")),
    seed_base = as.integer(value("uniform_seed_base")),
    max_workers = as.integer(value("maximum_workers")),
    blas_threads = as.integer(value("blas_threads")),
    article_fixture_selection_forbidden = app_as_bool_vec(value("article_fixture_selection_forbidden")),
    model_refit_forbidden = app_as_bool_vec(value("model_refit_forbidden")),
    dense_grid_forbidden = app_as_bool_vec(value("dense_grid_forbidden"))
  )
  if (!identical(out$version, "joint_qdesn_recursive_predictive_mixture_v1") ||
      !identical(out$context_ids, 5:7) ||
      !identical(out$likelihood_families, c("AL", "exAL")) ||
      !identical(out$tau, c(0.05, 0.10, 0.25, 0.50, 0.75, 0.90, 0.95)) ||
      !identical(out$weights, c(0.025, 0.100, 0.200, 0.250, 0.200, 0.100, 0.025)) ||
      out$origins != 10L || out$horizons != 30L || out$score_rows != 300L ||
      out$fixed_particles != max(out$fixed_particle_counts) ||
      out$posterior_draws * out$inner_paths != out$posterior_particles ||
      out$posterior_draws %% 3L != 0L || out$max_workers != 6L ||
      !all(c(out$article_fixture_selection_forbidden,
        out$model_refit_forbidden, out$dense_grid_forbidden))) {
    stop("Predictive-mixture scientific contract is invalid.", call. = FALSE)
  }
  out
}

app_joint_qmix_worker_dir <- function(root, worker_id) file.path(
  root, "workers", sprintf("worker_%04d", as.integer(worker_id)))
