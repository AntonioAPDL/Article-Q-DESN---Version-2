#!/usr/bin/env Rscript

script_arg <- commandArgs(FALSE)[grep("^--file=", commandArgs(FALSE))]
root <- if (length(script_arg)) {
  normalizePath(file.path(dirname(sub("^--file=", "", script_arg[[1L]])), "..", ".."))
} else normalizePath(getwd())
control_root <- root
sys.source(file.path(root, "application", "scripts",
  "_joint_qdesn_rnnc_all_scenario_fixed_seed_v1_bootstrap.R"),
  envir = environment())
sys.source(file.path(root, "application", "R",
  "joint_qdesn_rnnc_all_scenario_fit_frontier_continuation_v1.R"),
  envir = environment())

policy <- app_rnnc_frontier_contract(root)
contract <- app_rnnc_all_contract(root)
stopifnot(policy$coarse_fit_capable_minimum == 3L,
  policy$downstream_fit_capable_minimum == contract$calibration_architectures,
  !policy$fit_threshold_changed, !policy$additional_expansion_authorized,
  !policy$source_worker_rerun_authorized,
  policy$protected_rows_allowed_during_selection == 0L)

registry <- rbind(app_rnnc_all_architecture_grid(root, "persistent_heavy_tail"),
  app_rnnc_all_architecture_grid(root, "persistent_heavy_tail", optional = TRUE))
ids <- unique(c("rnnc_paper_anchor", registry$configuration_id))
ids <- ids[seq_len(20L)]
aggregate <- data.frame(configuration_id = ids, architecture_id = ids,
  seed_replicates = 1L, dgp_integrated_acrps = seq(.50, .69, length.out = 20L),
  realized_acrps = seq(.51, .70, length.out = 20L),
  oracle_quantile_rmse = seq(.30, .49, length.out = 20L),
  fit_rmse = seq(.20, .39, length.out = 20L), raw_crossing_pairs = 0L,
  elapsed_seconds = 1, on_search_boundary = FALSE, eligible = TRUE,
  fit_limit = .22, fit_capable = seq_len(20L) <= 3L,
  stringsAsFactors = FALSE)
selection <- app_rnnc_frontier_select_architectures(aggregate, registry,
  contract, policy)
stopifnot(nrow(selection) == contract$architecture_advance,
  !anyDuplicated(selection$configuration_id),
  all(aggregate$configuration_id[aggregate$fit_capable] %in%
    selection$configuration_id),
  sum(selection$coarse_fit_capable) == 3L,
  selection$configuration_id[[1L]] == "rnnc_paper_anchor")

bad <- aggregate
bad$fit_capable <- seq_len(nrow(bad)) <= 2L
stopifnot(inherits(try(app_rnnc_frontier_select_architectures(bad, registry,
  contract, policy), silent = TRUE), "try-error"))

threshold_scores <- data.frame(configuration_id = paste0("x", 1:4),
  architecture_id = paste0("a", 1:4), dgp_integrated_acrps = c(.5, .51, .52, .53),
  realized_acrps = c(.5, .51, .52, .53), oracle_quantile_rmse = c(.2, .21, .22, .23),
  fit_rmse = c(.10, .11, .12, .30), raw_crossing_pairs = 0L,
  elapsed_seconds = 1, on_search_boundary = FALSE, stringsAsFactors = FALSE)
threshold <- app_rnnc_all_aggregate(threshold_scores, contract)
expected_limit <- .10 + max(contract$fit_absolute_margin,
  contract$fit_relative_margin * .10)
stopifnot(identical(unique(threshold$fit_limit), expected_limit))

downstream_body <- paste(deparse(body(app_rnnc_all_finalize_architecture)),
  collapse = "\n")
stopifnot(grepl("nrow(fit_capable) < contract$calibration_architectures",
  downstream_body, fixed = TRUE))

launcher <- readLines(file.path(root, "application", "scripts",
  "launch_joint_qdesn_rnnc_all_scenario_fit_frontier_continuation_v1.sh"),
  warn = FALSE)
stopifnot(any(trimws(launcher) == 'DRIVER="$BASE_DRIVER"'))

source_campaign <- Sys.getenv("RNNC_FRONTIER_SOURCE_CAMPAIGN", unset = "")
if (nzchar(source_campaign)) {
  verified <- app_rnnc_frontier_verify_source(root, source_campaign,
    verify_manifests = TRUE)
  actual_registry <- rbind(
    app_rnnc_read_csv(app_rnnc_verify_plan(verified$paths$runtime, "broad_registry")),
    app_rnnc_read_csv(app_rnnc_verify_plan(verified$paths$runtime, "optional_registry")))
  actual <- app_rnnc_frontier_select_architectures(verified$aggregate,
    actual_registry, contract, policy)
  stopifnot(nrow(actual) == 12L, sum(actual$coarse_fit_capable) == 3L,
    verified$receipt$protected_rows_loaded[[1L]] == 0L,
    verified$receipt$fourth_fit_gap[[1L]] > 0)
}

cat("RNNC fit-frontier continuation focused test: PASS\n")
