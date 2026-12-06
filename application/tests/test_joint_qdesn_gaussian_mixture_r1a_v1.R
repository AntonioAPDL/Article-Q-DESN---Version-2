#!/usr/bin/env Rscript

local({
  root <- if (dir.exists(file.path(getwd(), "application", "R"))) {
    normalizePath(getwd())
  } else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  old <- getwd(); on.exit(setwd(old), add = TRUE); setwd(root)
  source("application/scripts/_joint_qdesn_gaussian_mixture_r1a_v1_bootstrap.R",
    local = environment())
  checks <- 0L
  check <- function(value) { stopifnot(isTRUE(value)); checks <<- checks + 1L }
  reject <- function(expr) {
    error <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(error, "error")); checks <<- checks + 1L
  }

  contract <- app_joint_gaussian_r1a_read_contract(root)
  check(contract$scenario_id == "gaussian_mixture_bridge" &&
    contract$predecessor_next == contract$scenario_id &&
    contract$protected_forbidden && !contract$article_promotion &&
    contract$dense_grid_forbidden)
  check(identical(contract$tau, c(.05, .10, .25, .50, .75, .90, .95)) &&
    identical(contract$weights, c(.025, .100, .200, .250, .200, .100, .025)) &&
    abs(sum(contract$weights) - .9) < 1e-12)
  check(contract$washout_rows == 500L && contract$development_rows == 1300L &&
    contract$internal_fit_rows == 1000L && contract$internal_calibration_rows == 300L &&
    contract$final_evaluation_rows == 990L &&
    identical(contract$broad_origins, c(1L, 5L, 10L)) &&
    contract$max_horizon == 30L)
  check(contract$origin_policy == "teacher_forced_between_origins" &&
    contract$forecast_policy == "posterior_predictive_mixture" &&
    contract$readout_contract == "intercept_plus_all_reservoir_layers_no_raw_inputs")
  check(contract$exal_method == "M0_v_collapsed_support_logit" &&
    contract$recovery_structure == "independent_and_joint" &&
    identical(contract$recovery_tau, c(.05, .50, .95)) &&
    contract$recovery_stage == "post_architecture_pre_final_likelihoods" &&
    !contract$scalar_mixing_hard_gate)
  check(contract$predecessor_head ==
      "88b84a4ac0543d4bf0742d94435ae88cfb2f49b9" &&
    contract$predecessor_status ==
      "STUDENT_T_FINAL_SCORE_COMPLETE_NOT_INTEGRATED")
  check(contract$maximum_workers == 15L && contract$minimum_reserved == 8L &&
    contract$minimum_disk == 80 && contract$minimum_memory == 128)

  scientific <- app_joint_aoa_read_contract()
  axes <- app_joint_aoa_read_axes()
  scenarios <- app_joint_aoa_read_scenarios()
  scenario <- scenarios[scenarios$scenario_id == contract$scenario_id, , drop = FALSE]
  check(nrow(scenario) == 1L && scenario$campaign_order[[1L]] == 4L &&
    scenario$selector_seed_base[[1L]] == 202631200L &&
    scenario$article_seed[[1L]] == 202607203L &&
    scenario$canonical_reservoir_seed[[1L]] == 202609250L)
  registry <- app_joint_aoa_candidate_registry(contract$scenario_id,
    scientific, axes, scenarios)
  audit <- app_joint_aoa_registry_audit(registry, scientific)
  check(nrow(registry) == 8192L && audit$balanced &&
    sum(registry$tranche == "A") == 4096L &&
    sum(registry$tranche == "B") == 4096L)
  authority <- registry[registry$source_candidate_role %in% "anchor_authoritative_v2",
    , drop = FALSE]
  backbone <- app_read_csv("tables/joint_qdesn_pure_desn_v2_selected_backbones.csv")
  backbone <- backbone[backbone$scenario_id == contract$scenario_id, , drop = FALSE]
  comparable <- c("D", "n", "retained_state_budget", "response_lags", "alpha",
    "rho", "pi_w", "pi_in", "input_scale", "reservoir_seed",
    "architecture_signature")
  check(nrow(authority) == 1L && nrow(backbone) == 1L &&
    all(vapply(comparable, function(field) identical(
      as.character(authority[[field]][[1L]]),
      as.character(backbone[[field]][[1L]])), logical(1L))) &&
    abs(as.numeric(authority$source_rhs_tau0[[1L]]) -
      as.numeric(backbone$rhs_tau0[[1L]])) < 1e-15)
  check(all(registry$joint_backend_eligible ==
    (!app_as_bool_vec(registry$diagnostic_only) & registry$retained_state_budget <= 84L)))
  check(all(vapply(seq_len(nrow(registry)), function(i) {
    n <- as.integer(app_joint_shared_parse_num_vec(registry$n[[i]]))
    n_tilde <- as.integer(app_joint_shared_parse_num_vec(registry$n_tilde[[i]]))
    length(n) == registry$D[[i]] &&
      (length(n) == 1L || identical(n_tilde, n[-length(n)]))
  }, logical(1L))))

  temp_contract <- tempfile("gaussian_mixture_r1a_contract_")
  dir.create(file.path(temp_contract, "application", "config"), recursive = TRUE)
  bad <- contract$table
  bad$value[bad$name == "final_evaluation_rows"] <- "989"
  app_write_csv(bad, file.path(temp_contract, "application", "config",
    "joint_qdesn_gaussian_mixture_r1a_v1.csv"))
  reject(app_joint_gaussian_r1a_read_contract(temp_contract))
  unlink(temp_contract, recursive = TRUE, force = TRUE)

  manifest_root <- tempfile("gaussian_mixture_final_manifests_")
  dir.create(manifest_root)
  files <- file.path(manifest_root, sprintf("artifact_%02d.txt", 1:12))
  invisible(vapply(seq_along(files), function(i) {
    writeLines(as.character(i), files[[i]]); TRUE
  }, logical(1L)))
  groups <- list(mcmc = files[1:4], oracle = files[5:7], score = files[8:12])
  manifests <- vapply(names(groups), function(label) {
    named <- groups[[label]]; names(named) <- basename(named)
    app_joint_shared_write_manifest(manifest_root, named,
      filename = paste0(label, "_final_manifest.csv"))
  }, character(1L))
  verified <- app_joint_gaussian_r1a_verify_final_manifests(manifest_root,
    manifests)
  check(nrow(verified) == 12L && all(verified$verified))
  writeLines("mutation", files[[1L]])
  reject(app_joint_gaussian_r1a_verify_final_manifests(manifest_root, manifests))
  unlink(manifest_root, recursive = TRUE, force = TRUE)

  launcher <- paste(readLines(
    "application/scripts/launch_joint_qdesn_gaussian_mixture_r1a_v1.sh",
    warn = FALSE), collapse = "\n")
  check(system2("bash", c("-n",
    "application/scripts/launch_joint_qdesn_gaussian_mixture_r1a_v1.sh")) == 0L)
  check(grepl("free_physical - 8", launcher, fixed = TRUE) &&
    grepl("reserved_after_launch >= 8", launcher, fixed = TRUE) &&
    grepl("<= 15", launcher, fixed = TRUE) &&
    grepl("taskset -c", launcher, fixed = TRUE))
  check(grepl("run_stage oracle", launcher, fixed = TRUE) &&
    grepl("run_stage r1a_baseline", launcher, fixed = TRUE) &&
    grepl("run_stage r1a", launcher, fixed = TRUE) &&
    !grepl("run_stage r1b", launcher, fixed = TRUE) &&
    !grepl("run_stage r2", launcher, fixed = TRUE))
  module <- paste(readLines(
    "application/R/joint_qdesn_gaussian_mixture_r1a_v1.R", warn = FALSE),
    collapse = "\n")
  check(grepl("protected_evaluation_allowed = FALSE", module, fixed = TRUE) &&
    grepl("final_evaluation_used = FALSE", module, fixed = TRUE) &&
    grepl("predecessor_git$root[[1L]]", module, fixed = TRUE) &&
    grepl("gaussian_mixture_quantile_recovery_and_forecast_diagnostic",
      module, fixed = TRUE) &&
    grepl("FROZEN_DEFERRED_UNTIL_ARCHITECTURE_RHS_AL_SELECTION_COMPLETE",
      module, fixed = TRUE))

  source_root <- Sys.getenv("JOINT_GAUSSIAN_R1A_SOURCE_ROOT", unset = "")
  predecessor_root <- Sys.getenv("JOINT_GAUSSIAN_R1A_PREDECESSOR_ROOT", unset = "")
  if (nzchar(source_root) && nzchar(predecessor_root)) {
    production <- app_joint_gaussian_r1a_verify_sources(source_root,
      predecessor_root, root)
    check(all(production$source_audit$verified) &&
      all(production$predecessor_audit$verified) &&
      nrow(production$predecessor_manifest_checks) == 12L &&
      all(production$predecessor_manifest_checks$verified))
  }
  cat(sprintf("JOINT_GAUSSIAN_MIXTURE_R1A_V1_TEST_PASS checks=%d production_runs=0\n",
    checks))
})
