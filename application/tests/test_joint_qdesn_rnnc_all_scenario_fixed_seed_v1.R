script_arg <- commandArgs(FALSE)[grep("^--file=", commandArgs(FALSE))]
script_path <- sub("^--file=", "", script_arg[[1L]])
control_root <- normalizePath(file.path(dirname(script_path), "..", ".."),
  mustWork = TRUE)
sys.source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_rnnc_all_scenario_fixed_seed_v1_bootstrap.R"),
  envir = environment())

contract <- app_rnnc_all_contract(control_root)
registry <- app_rnnc_all_registry(control_root)
enabled <- app_rnnc_all_registry(control_root, enabled_only = TRUE)
stopifnot(contract$seed_replicates == 1L,
  contract$broad_candidates == 96L,
  contract$architecture_advance == 12L,
  contract$calibration_architectures * contract$calibration_settings == 48L,
  contract$qualification_candidates == 6L,
  contract$final_shards == 10L,
  contract$uq_workers == 20L,
  contract$posterior_draws == 100L,
  !contract$automatic_article_promotion,
  contract$test_rows_forbidden_until_selection_freeze,
  nrow(registry) == 8L, nrow(enabled) == 7L,
  identical(registry$scenario_id[!registry$enabled], "regime_shift"))

for (scenario_id in enabled$scenario_id) {
  broad <- app_rnnc_all_architecture_grid(control_root, scenario_id)
  optional <- app_rnnc_all_architecture_grid(control_root, scenario_id,
    optional = TRUE)
  stopifnot(nrow(broad) == 96L, nrow(optional) == 32L,
    !anyDuplicated(broad$configuration_id),
    !anyDuplicated(optional$configuration_id),
    min(broad$n_units) >= 16L, max(broad$n_units) <= 512L,
    min(broad$leak) >= .02, max(broad$leak) <= 1,
    min(broad$spectral_radius) >= .05,
    max(broad$spectral_radius) <= .99,
    max(optional$spectral_radius) <= .99,
    all(broad$spectral_radius < 1),
    all(optional$spectral_radius < 1),
    any(broad$candidate_role == "scenario_mq_projection"),
    any(grepl("60", broad$lags, fixed = TRUE)))
  plan <- app_rnnc_all_plan(broad, "broad", contract,
    enabled$selector_seed_base[enabled$scenario_id == scenario_id] +
      contract$selector_seed_offset,
    contract$broad_reservoir_members, contract$broad_paths_per_member,
    contract$broad_lambda_draws, contract$broad_lambda_warmup)
  stopifnot(nrow(plan) == 96L, length(unique(plan$seed)) == 1L,
    identical(unique(plan$source_id), "fixed_seed"),
    all(plan$reservoir_members == contract$broad_reservoir_members))
}

settings <- app_rnnc_all_calibration_settings()
stopifnot(nrow(settings) == 12L,
  any(settings$bandwidth_multiplier < 1),
  any(settings$bandwidth_multiplier > 1),
  length(unique(settings$prior_shape)) >= 4L,
  length(unique(settings$prior_scale)) >= 5L)

scores <- data.frame(configuration_id = paste0("candidate_", 1:4),
  architecture_id = paste0("architecture_", 1:4),
  dgp_integrated_acrps = c(.5, .45, .44, .40),
  realized_acrps = c(.51, .46, .45, .41),
  oracle_quantile_rmse = c(.4, .3, .25, .2),
  fit_rmse = c(.10, .11, .30, .09), raw_crossing_pairs = c(0L, 0L, 0L, 1L),
  elapsed_seconds = 1:4, on_search_boundary = FALSE,
  stringsAsFactors = FALSE)
aggregate <- app_rnnc_all_aggregate(scores, contract)
stopifnot(sum(aggregate$eligible) == 3L,
  sum(aggregate$fit_capable) == 2L,
  aggregate$configuration_id[[1L]] == "candidate_2")
bad <- scores
bad$raw_crossing_pairs <- 1L
stopifnot(inherits(try(app_rnnc_all_aggregate(bad, contract), silent = TRUE),
  "try-error"))

module_root <- Sys.getenv("RNNC_TEST_MODULE_ROOT", unset = "")
if (nzchar(module_root)) {
  receipt <- app_rnnc_all_verify_external_source(module_root, control_root)
  stopifnot(nrow(receipt) > 0L, all(nchar(receipt$sha256) == 64L))
}

uq_prepare_body <- paste(deparse(body(app_rnnc_all_prepare_uq)), collapse = "\n")
uq_worker_body <- paste(deparse(body(app_rnnc_all_run_uq_worker)), collapse = "\n")
stopifnot(!grepl("fit_member", uq_prepare_body, fixed = TRUE),
  grepl("app_rnnc_all_collect_fits", uq_prepare_body, fixed = TRUE),
  grepl("app_rnnc_all_collect_fits", uq_worker_body, fixed = TRUE))

temporary <- tempfile("rnnc_all_status_")
dir.create(temporary)
app_rnnc_write_csv(data.frame(worker_id = 1:96),
  file.path(temporary, "broad_plan.csv"))
app_rnnc_write_csv(data.frame(status = "BROAD_READY"),
  file.path(temporary, "workflow_state.csv"))
status <- app_rnnc_all_status(temporary, control_root)
stopifnot(status$expected[status$stage == "broad"] == 96L,
  status$remaining[status$stage == "broad"] == 96L,
  all(status$seed_replicates == 1L),
  !any(status$article_promotion_authorized))
unlink(temporary, recursive = TRUE)

cat("RNNC all-scenario fixed-seed focused test: PASS\n")
