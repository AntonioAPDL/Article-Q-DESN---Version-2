#!/usr/bin/env Rscript

local({
  root <- if (dir.exists(file.path(getwd(), "application", "R"))) normalizePath(getwd()) else {
    arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]
    normalizePath(file.path(dirname(sub("^--file=", "", arg)), "..", ".."))
  }
  old <- getwd(); on.exit(setwd(old), add = TRUE); setwd(root)
  control_root <- root
  source("application/scripts/_joint_qdesn_regime_exal_diagnostic_mcmc_v1_bootstrap.R",
    local = environment())
  checks <- 0L
  check <- function(value, label) {
    stopifnot(isTRUE(value)); checks <<- checks + 1L
  }
  reject <- function(expr, label) {
    error <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(error, "error")); checks <<- checks + 1L
  }

  contract <- app_joint_regime_diag_read_contract(root)
  check(contract$source_head == "aee8181eab15dcd7c87b8733a5af43550cebeb01" &&
    contract$control_parent == "5860db0c4d64de87e8a484cb31b223774485ad73" &&
    contract$vb_manifest_sha256 ==
      "e72775277df46fc708f2ebdbeef8339dba5761226f81d97b6bcf7a6d48981f68" &&
    contract$mcmc_plan_sha256 ==
      "b8f80165224bbd97a269027b1e33a6258203a7fed49d61e00998a9a16cf0588a",
    "frozen source identities")
  check(identical(contract$tau, c(.05, .10, .25, .50, .75, .90, .95)) &&
    identical(contract$d1_tau, c(.05, .50, .95)) && contract$fit_rows == 1300L &&
    contract$protected_rows == 990L, "sample and quantile boundaries")
  check(contract$tau0 == 2e5 && contract$zeta2 == 64 &&
    contract$a_sigma == 2 && contract$b_sigma == 1 &&
    contract$exal_mcmc_method == "M0_v_collapsed_support_logit" &&
    contract$sigma_support == "(0,Inf)", "unchanged target controls")
  check(contract$d1_min_beta_updates >= 100L &&
    contract$d1_min_iter >= max(contract$d1_freeze) + contract$d1_min_beta_updates,
    "discarded warm-up leaves at least one hundred full beta updates")
  check(contract$protected_scoring_forbidden && contract$automatic_full_mcmc_forbidden &&
    contract$automatic_target_change_forbidden, "automatic scientific boundaries")

  default <- app_joint_qvp_default_gamma(contract$tau)
  check(all(app_joint_regime_diag_gamma_init(contract$tau, "zero") == 0) &&
    isTRUE(all.equal(app_joint_regime_diag_gamma_init(contract$tau, "half_default"),
      0.5 * default)) &&
    is.null(app_joint_regime_diag_gamma_init(contract$tau, "default")),
    "D1 gamma-start policies")

  original_design <- list(scenario_id = "regime_shift", candidate_id = "candidate",
    tau = contract$tau, y = seq_len(10), Z = matrix(seq_len(30), 10, 3),
    true_q = matrix(seq_len(70), 10, 7), train_local = 1:6, score_local = 7:10,
    posterior_data_design_fingerprint = "fit_fingerprint",
    design_fingerprint = "full_fingerprint")
  fit_design <- app_joint_regime_diag_fit_only_design(original_design)
  check(length(fit_design$y) == 6L && nrow(fit_design$Z) == 6L &&
    nrow(fit_design$true_q) == 6L && !length(fit_design$score_local) &&
    fit_design$protected_rows_written == 0L, "fit-only worker design")

  p <- 2L; K <- length(contract$tau)
  one <- function(k) list(beta_mean = c(k, -k), alpha_mean = k / 10,
    sigma_mean = 1 + k / 10, gamma_mean = default[[k]])
  independent <- lapply(seq_len(K), one)
  packet <- list(independent_exqdesn_rhs = independent,
    independent_qdesn_rhs = lapply(independent, function(x) {x$gamma_mean <- NULL; x}),
    joint_exqdesn_rhs = list(beta_mean = unlist(lapply(independent, `[[`, "beta_mean")),
      alpha_mean = vapply(independent, `[[`, numeric(1L), "alpha_mean"),
      sigma_mean = vapply(independent, `[[`, numeric(1L), "sigma_mean"),
      gamma_mean = default),
    joint_qdesn_rhs = list(beta_mean = unlist(lapply(independent, `[[`, "beta_mean")),
      alpha_mean = vapply(independent, `[[`, numeric(1L), "alpha_mean"),
      sigma_mean = vapply(independent, `[[`, numeric(1L), "sigma_mean")),
    normal = list(initializer = list(alpha_mean = seq(-1, 1, length.out = K),
      alpha_prior_sd = 4, zeta2 = 64)))
  row <- data.frame(model_id = "independent_exqdesn_rhs", fit_structure = "independent",
    likelihood_family = "exAL", start_policy = "vb_exact", chain_start_seed = 1L,
    n_iter = 20L, burn = 10L, thin = 1L, stringsAsFactors = FALSE)
  start1 <- app_joint_regime_diag_d2_init(packet, row, contract$tau)
  row$start_policy <- "gamma_zero_sigma_0p75"
  start2 <- app_joint_regime_diag_d2_init(packet, row, contract$tau)
  row$start_policy <- "gamma_half_sigma_1p50"
  start3 <- app_joint_regime_diag_d2_init(packet, row, contract$tau)
  check(isTRUE(all.equal(start1$gamma_mean, default)) && all(start2$gamma_mean == 0) &&
    isTRUE(all.equal(start2$sigma_mean, 0.75 * start1$sigma_mean)) &&
    isTRUE(all.equal(start3$gamma_mean, 0.5 * default)) &&
    isTRUE(all.equal(start3$sigma_mean, 1.5 * start1$sigma_mean)),
    "D2 initialization-only dispersion")

  design <- list(tau = contract$tau, y = rep(0, 5), Z = matrix(0, 5, p),
    true_q = matrix(0, 5, K), train_local = 1:5, score_local = integer(),
    posterior_data_design_fingerprint = "fit_fingerprint", protected_rows_written = 0L)
  row$start_policy <- "vb_exact"
  target1 <- app_joint_regime_diag_d2_target(row, design, packet, contract)
  sampler1 <- app_joint_regime_diag_d2_sampler(row)
  init_hash1 <- app_joint_regime_diag_initialization_contract(start1, row)$hash
  row$start_policy <- "gamma_zero_sigma_0p75"
  target2 <- app_joint_regime_diag_d2_target(row, design, packet, contract)
  sampler2 <- app_joint_regime_diag_d2_sampler(row)
  init_hash2 <- app_joint_regime_diag_initialization_contract(start2, row)$hash
  check(target1$hash == target2$hash && sampler1$hash == sampler2$hash &&
    init_hash1 != init_hash2 && target1$slab_fixed &&
    identical(target1$sigma_bounds, c(0, Inf)),
    "starts cannot change posterior target or sampler kernel")

  row$likelihood_family <- "AL"; row$model_id <- "independent_qdesn_rhs"
  al_sampler <- app_joint_regime_diag_d2_sampler(row)
  check(any(al_sampler$fields$value == "direct_inverse_gamma_unbounded_v1") &&
    any(al_sampler$fields$value == "(0,Inf)"), "corrected AL control kernel")

  fake_fit <- list(beta_draws = matrix(0, 4, K * p),
    alpha_draws = matrix(rep(seq_len(K), each = 4), 4, K),
    sigma_draws = matrix(1, 4, K), gamma_draws = matrix(0, 4, K))
  functionals <- app_joint_regime_diag_fit_functionals(fake_fit, design)
  check(nrow(functionals$draws) == 4L && all(is.finite(functionals$draws$fit_oracle_mae)) &&
    all(dim(functionals$qhat_mean) == c(5L, K)), "training-only fit functionals")
  constant_functionals <- app_joint_regime_diag_functional_rows(
    replicate(3L, functionals$draws, simplify = FALSE), "constant_test")
  crossing_row <- constant_functionals$functional == "raw_crossing_pairs"
  check(constant_functionals$constant_across_all_draws[crossing_row] &&
    is.na(constant_functionals$rank_rhat[crossing_row]),
    "constant functionals are explicitly stable despite undefined R-hat")
  check(isTRUE(all.equal(app_joint_regime_diag_first_serialized_numeric(
      c(-2.5, 0, 3.25)), c(-2.5, 0, 3.25))) &&
    isTRUE(all.equal(app_joint_regime_diag_first_serialized_numeric(
      c("-2.5;1", "0;2", "3.25;3")), c(-2.5, 0, 3.25))),
    "single-level summaries tolerate numeric CSV type inference")

  run_d1_body <- paste(deparse(app_joint_regime_diag_run_d1), collapse = "\n")
  run_d2_body <- paste(deparse(app_joint_regime_diag_run_d2), collapse = "\n")
  fit_body <- paste(deparse(app_joint_regime_diag_d2_fit), collapse = "\n")
  finalize_body <- paste(deparse(app_joint_regime_diag_finalize_d2), collapse = "\n")
  check(grepl("protected_rows_loaded = 0L", run_d1_body, fixed = TRUE) &&
    grepl("protected_rows_loaded = 0L", run_d2_body, fixed = TRUE) &&
    !grepl("forecast", run_d1_body, ignore.case = TRUE) &&
    !grepl("score_local", fit_body, fixed = TRUE), "protected evaluation exclusion")
  check(grepl("M0_v_collapsed_support_logit", paste(contract$table$value, collapse = "\n"),
      fixed = TRUE) && grepl("slab_fixed = TRUE", fit_body, fixed = TRUE) &&
    grepl("app_joint_exqdesn_fit_mcmc_dispatch", fit_body, fixed = TRUE),
    "exact-M0 and fixed-slab execution path")
  check(grepl("full_mcmc_auto_launched = FALSE", finalize_body, fixed = TRUE) &&
    grepl("target_change_auto_launched = FALSE", finalize_body, fixed = TRUE),
    "D2 closes before production or target changes")

  launcher <- paste(readLines(
    "application/scripts/launch_joint_qdesn_regime_exal_diagnostic_mcmc_v1.sh",
    warn = FALSE), collapse = "\n")
  check(grepl("taskset -c", launcher, fixed = TRUE) &&
    grepl("minimum_reserved_physical_cores", launcher, fixed = TRUE) &&
    grepl('printf \'%s\\n\' "${SELECTED_CORES[@]}"', launcher, fixed = TRUE) &&
    grepl("OPENBLAS_NUM_THREADS=1", launcher, fixed = TRUE) &&
    grepl("D1 found material optimization-basin instability", launcher, fixed = TRUE),
    "capacity-gated staged launcher")

  temp_control <- tempfile("regime_diag_contract_")
  dir.create(file.path(temp_control, "application", "config"), recursive = TRUE)
  bad <- contract$table
  bad$value[bad$name == "fit_rows"] <- "1299"
  app_write_csv(bad, file.path(temp_control, "application", "config",
    "joint_qdesn_regime_exal_diagnostic_mcmc_v1.csv"))
  reject(app_joint_regime_diag_read_contract(temp_control), "contract mutation fails closed")
  unlink(temp_control, recursive = TRUE, force = TRUE)

  temp_runtime <- tempfile("regime_diag_runtime_")
  dir.create(temp_runtime)
  decision_path <- app_write_csv(data.frame(d2_authorized = TRUE),
    file.path(temp_runtime, "d1_independent_decision.csv"))
  summary_path <- app_write_csv(data.frame(worker_id = 1L),
    file.path(temp_runtime, "d1_independent_worker_summary.csv"))
  basin_path <- app_write_csv(data.frame(material = FALSE),
    file.path(temp_runtime, "d1_independent_basin_summary.csv"))
  app_joint_shared_write_manifest(temp_runtime, c(summary = summary_path,
    basin = basin_path, decision = decision_path),
    filename = "d1_independent_final_manifest.csv")
  check(app_joint_regime_diag_d1_authorized(temp_runtime),
    "verified D1 decision authorizes D2")
  app_write_csv(data.frame(d2_authorized = FALSE), decision_path)
  reject(app_joint_regime_diag_d1_authorized(temp_runtime),
    "modified D1 decision cannot authorize D2")
  unlink(temp_runtime, recursive = TRUE, force = TRUE)

  production_source <- Sys.getenv("JOINT_REGIME_DIAG_SOURCE_SCENARIO_ROOT", unset = "")
  if (nzchar(production_source)) {
    verified <- app_joint_regime_diag_verify_source(production_source, root)
    check(verified$source_git$head == contract$source_head &&
      nrow(verified$verification) == 9L && all(verified$verification$verified),
      "production source and manifests")
    production_temp <- tempfile("regime_diag_production_prepare_")
    app_joint_regime_diag_prepare(production_source, production_temp, root)
    decision_path <- app_write_csv(data.frame(d2_authorized = TRUE),
      file.path(production_temp, "d1_independent_decision.csv"))
    summary_path <- app_write_csv(data.frame(worker_id = 1L),
      file.path(production_temp, "d1_independent_worker_summary.csv"))
    basin_path <- app_write_csv(data.frame(material = FALSE),
      file.path(production_temp, "d1_independent_basin_summary.csv"))
    app_joint_shared_write_manifest(production_temp, c(summary = summary_path,
      basin = basin_path, decision = decision_path),
      filename = "d1_independent_final_manifest.csv")
    app_joint_regime_diag_prepare_d2(production_temp, root)
    d2_plan <- app_read_csv(file.path(production_temp, "d2_sentinel_plan.csv"))
    d2_verified <- app_joint_shared_verify_manifest(production_temp,
      file.path(production_temp, "d2_preparation_manifest.csv"))
    start_counts <- table(
      d2_plan$start_policy[d2_plan$likelihood_family == "exAL"])
    check(nrow(d2_plan) == 8L && sum(d2_plan$likelihood_family == "exAL") == 6L &&
      all(d2_plan$rhs_tau0 == contract$tau0) &&
      all(d2_plan$rhs_zeta2 == contract$zeta2) &&
      all(start_counts == 2L) && setequal(names(start_counts),
        c("gamma_half_sigma_1p50", "gamma_zero_sigma_0p75", "vb_exact")) &&
      nrow(d2_verified) == 3L && all(d2_verified$verified),
      "production D2 plan is the frozen six-exAL/two-AL sentinel")
    unlink(production_temp, recursive = TRUE, force = TRUE)
  }

  cat(sprintf("JOINT_REGIME_EXAL_DIAGNOSTIC_MCMC_V1_TEST_PASS checks=%d production_runs=0\n",
    checks))
})
