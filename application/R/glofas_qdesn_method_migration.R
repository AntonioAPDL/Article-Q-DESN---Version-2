# Read-only qualification of corrected Q-DESN methods for the GloFAS authority.

app_glofas_qdesn_migration_contract <- function() {
  list(
    schema_version = "glofas_qdesn_method_migration_v1",
    handoff_sha256 = "800a4555469d29af9bf7885e8e5e57cbbfd3829df0cf517fa7c799bbaefa1bd6",
    article_authority_commit = "ce54c280153723f97a2ad46dce33cedefbd8a505",
    search3_source_commit = "e2a3be97853b1af9c8cb269a3e065336ca5590f3",
    part4_source_commit = "60daab261d52eec0ae24060babe186d618303e2b",
    final_acceptance_commit = "499e5ff3652246df5ef11f157ac299c2970f9e87",
    rejected_november_commit = "fa6a4e33c6d352d65cf99dd3e59b66a1b4c498a6",
    accepted_authority_tag = "glofas_hybrid_part123_search3_part4_october_20261107",
    accepted_inference = "structured_cavi_vb",
    production_refit_authorized = FALSE,
    promotion_authorized = FALSE
  )
}

app_glofas_qdesn_canonical_hash <- function(x) {
  app_require_namespace("digest")
  app_require_namespace("jsonlite")
  payload <- jsonlite::toJSON(x, auto_unbox = TRUE, null = "null", digits = 17,
    dataframe = "rows", POSIXt = "ISO8601")
  digest::digest(payload, algo = "sha256", serialize = FALSE)
}

app_glofas_qdesn_target_contract <- function(
    component,
    likelihood,
    tau,
    prior_hyperparameters,
    design_hash,
    path_prior_hash = NA_character_,
    ensemble_weight_policy = "not_applicable",
    future_y_policy = "not_applicable",
    reporting_action = "conditional_quantile_readout") {
  tau <- as.numeric(tau)
  if (!length(component) || !nzchar(component[[1L]]) ||
      !length(likelihood) || !nzchar(likelihood[[1L]]) ||
      !length(tau) || any(!is.finite(tau)) || any(tau <= 0 | tau >= 1) ||
      !is.list(prior_hyperparameters) || !length(prior_hyperparameters) ||
      !grepl("^[0-9a-f]{64}$", as.character(design_hash)[[1L]])) {
    stop("Invalid GloFAS Q-DESN target contract.", call. = FALSE)
  }
  list(
    schema_version = "glofas_qdesn_target_v1",
    component = as.character(component)[[1L]],
    likelihood = tolower(as.character(likelihood)[[1L]]),
    tau = tau,
    prior_hyperparameters = prior_hyperparameters,
    design_hash = tolower(as.character(design_hash)[[1L]]),
    path_prior_hash = tolower(as.character(path_prior_hash)[[1L]]),
    ensemble_weight_policy = as.character(ensemble_weight_policy)[[1L]],
    future_y_policy = as.character(future_y_policy)[[1L]],
    reporting_action = as.character(reporting_action)[[1L]]
  )
}

app_glofas_qdesn_target_fingerprint <- function(
    target_contract, initializer = NULL, execution_state = NULL) {
  if (!is.list(target_contract) ||
      !identical(target_contract$schema_version, "glofas_qdesn_target_v1")) {
    stop("A versioned GloFAS target contract is required.", call. = FALSE)
  }
  # These arguments make their exclusion from the posterior target explicit.
  invisible(initializer)
  invisible(execution_state)
  app_glofas_qdesn_canonical_hash(target_contract)
}

app_glofas_qdesn_seed <- function(base_seed, namespace) {
  base_seed <- as.integer(base_seed)[[1L]]
  namespace <- as.character(namespace)[[1L]]
  if (!is.finite(base_seed) || base_seed <= 0L || !nzchar(namespace)) {
    stop("A positive base seed and non-empty namespace are required.", call. = FALSE)
  }
  digest <- app_glofas_qdesn_canonical_hash(list(base_seed = base_seed, namespace = namespace))
  as.integer(strtoi(substr(digest, 1L, 7L), base = 16L)) + 1L
}

app_glofas_qdesn_rng_registry <- function(base_seed = 20261223L) {
  tau <- c(.05, .20, .35, .50, .65, .80, .95)
  fixed <- data.frame(
    purpose = c("reference_reservoir", "discrepancy_reservoir",
      "normal_rhs_fit", "normal_driver_bank", "joint_al_fit", "joint_exal_fit"),
    namespace = c("reservoir/reference", "reservoir/discrepancy",
      "fit/normal_rhs", "forecast/normal_driver_bank/500",
      "fit/joint_al", "fit/joint_exal"),
    shared_driver_bank_id = c(NA, NA, NA, "normal_rhs_500_aligned_paths", NA, NA),
    stringsAsFactors = FALSE
  )
  independent <- do.call(rbind, lapply(c("al", "exal"), function(family) {
    data.frame(
      purpose = sprintf("independent_%s_q%02d_fit", family, round(100 * tau)),
      namespace = sprintf("fit/independent_%s/q%02d", family, round(100 * tau)),
      shared_driver_bank_id = NA_character_, stringsAsFactors = FALSE)
  }))
  future <- data.frame(
    purpose = sprintf("future_mcmc_chain_%02d", 1:4),
    namespace = sprintf("future_mcmc/chain/%02d", 1:4),
    shared_driver_bank_id = NA_character_, stringsAsFactors = FALSE)
  out <- rbind(fixed, independent, future)
  out$base_seed <- as.integer(base_seed)
  out$seed <- vapply(out$namespace, function(x) app_glofas_qdesn_seed(base_seed, x), integer(1L))
  if (anyDuplicated(out$namespace) || anyDuplicated(out$seed)) {
    stop("GloFAS RNG namespaces produced a collision.", call. = FALSE)
  }
  out
}

app_glofas_qdesn_git_blob <- function(repo_root, commit, path) {
  spec <- paste0(as.character(commit)[[1L]], ":", as.character(path)[[1L]])
  output <- suppressWarnings(system2("git", c("-C", shQuote(repo_root), "show", shQuote(spec)),
    stdout = TRUE, stderr = TRUE))
  status <- attr(output, "status") %||% 0L
  if (status != 0L) stop(sprintf("Cannot read Git blob %s.", spec), call. = FALSE)
  paste(output, collapse = "\n")
}

app_glofas_qdesn_git_object_exists <- function(repo_root, commit) {
  status <- suppressWarnings(system2("git", c("-C", shQuote(repo_root), "cat-file", "-e",
    shQuote(paste0(commit, "^{commit}"))), stdout = FALSE, stderr = FALSE))
  identical(as.integer(status), 0L)
}

app_glofas_qdesn_source_audit <- function(repo_root, handoff_path) {
  contract <- app_glofas_qdesn_migration_contract()
  authority_path <- file.path(repo_root, "tables", "glofas_hybrid_current_authority.json")
  if (!file.exists(authority_path) || !file.exists(handoff_path)) {
    stop("Migration qualification is missing its authority or handoff input.", call. = FALSE)
  }
  authority <- jsonlite::fromJSON(authority_path, simplifyVector = FALSE)
  search3_normal <- app_glofas_qdesn_git_blob(repo_root, contract$search3_source_commit,
    "application/R/glofas_normal_desn_part1_screening.R")
  search3_partitioned <- app_glofas_qdesn_git_blob(repo_root, contract$search3_source_commit,
    "application/R/glofas_part3_partitioned_rhs.R")
  search3_joint <- app_glofas_qdesn_git_blob(repo_root, contract$search3_source_commit,
    "application/R/joint_qvp_qdesn.R")
  part4_latent <- app_glofas_qdesn_git_blob(repo_root, contract$part4_source_commit,
    "application/R/latent_path_vb_al.R")
  part4_exal <- app_glofas_qdesn_git_blob(repo_root, contract$part4_source_commit,
    "application/R/latent_path_vb_exal.R")
  part4_worker <- app_glofas_qdesn_git_blob(repo_root, contract$part4_source_commit,
    "application/scripts/386_run_glofas_part4_latent_family_job.R")
  current_joint <- paste(readLines(file.path(repo_root, "application/R/joint_qvp_qdesn.R"),
    warn = FALSE), collapse = "\n")
  rows <- list()
  add <- function(check, passed, evidence, consequence) {
    rows[[length(rows) + 1L]] <<- data.frame(check = check, passed = isTRUE(passed),
      evidence = as.character(evidence), consequence = consequence, stringsAsFactors = FALSE)
  }
  add("handoff_sha256", identical(tolower(app_sha256_file(handoff_path)), contract$handoff_sha256),
    app_sha256_file(handoff_path), "unresolved_if_failed")
  for (commit in c(contract$article_authority_commit, contract$search3_source_commit,
      contract$part4_source_commit, contract$final_acceptance_commit,
      contract$rejected_november_commit)) {
    add(paste0("git_object_", substr(commit, 1L, 12L)),
      app_glofas_qdesn_git_object_exists(repo_root, commit), commit, "unresolved_if_failed")
  }
  add("authority_status", identical(authority$status, "FINAL_SCIENTIFIC_ACCEPTANCE_PASS"),
    authority$status %||% "missing", "unresolved_if_failed")
  add("authority_tag", identical(authority$authority_tag, contract$accepted_authority_tag),
    authority$authority_tag %||% "missing", "unresolved_if_failed")
  add("search3_source_identity", identical(authority$search3_part123_source_commit,
    contract$search3_source_commit), authority$search3_part123_source_commit %||% "missing",
    "unresolved_if_failed")
  add("part4_source_identity", identical(authority$part4_source_commit,
    contract$part4_source_commit), authority$part4_source_commit %||% "missing",
    "unresolved_if_failed")
  add("november_remains_rejected", identical(authority$rejected_november_source_commit,
    contract$rejected_november_commit), authority$rejected_november_source_commit %||% "missing",
    "unresolved_if_failed")
  corrected_shape <- "tau_shape <- (length(idx) + 1) / 2"
  add("search3_normal_rhs_shape", grepl(corrected_shape, search3_normal, fixed = TRUE),
    "(d+1)/2", "selective_refit_if_failed")
  add("search3_partitioned_rhs_shape", grepl(corrected_shape, search3_partitioned, fixed = TRUE),
    "(d+1)/2", "selective_refit_if_failed")
  add("search3_joint_rhs_shape", grepl("(block_size + 1) / 2", search3_joint, fixed = TRUE),
    "(d+1)/2", "selective_refit_if_failed")
  add("part4_latent_rhs_shape", grepl(corrected_shape, part4_latent, fixed = TRUE),
    "(d+1)/2", "selective_refit_if_failed")
  add("part4_structured_exal_vb", grepl("app_joint_exqdesn_structured_scale_shape_update",
    part4_exal, fixed = TRUE), "source-partitioned structured exAL VB",
    "selective_refit_if_failed")
  add("accepted_part4_worker_is_vb", grepl("vb", part4_worker, ignore.case = TRUE) &&
    !grepl("mcmc", part4_worker, ignore.case = TRUE), "accepted worker contains VB and no MCMC route",
    "unresolved_if_failed")
  add("future_exal_mcmc_fresh_sigma", grepl("sigma_new <- app_joint_qvp_rgig", current_joint,
    fixed = TRUE), "fresh GIG scale draw after collapsed gamma update", "future_route_only")
  add("future_al_mcmc_unbounded_scale", grepl("app_joint_qvp_al_sigma_support", current_joint,
    fixed = TRUE) && grepl("c(0, Inf)", current_joint, fixed = TRUE),
    "positive-unbounded AL scale support", "future_route_only")
  do.call(rbind, rows)
}

app_glofas_qdesn_component_decisions <- function() {
  data.frame(
    component = c("Normal Ridge/RHS", "Parts 1-3 independent AL VB",
      "Parts 1-3 independent exAL VB", "Parts 1-3 joint AL/exAL VB",
      "Part 4 independent AL/exAL VB", "Part 4 joint AL/exAL VB",
      "GloFAS quantile MCMC", "Rejected November transition",
      "Bias calibration", "Formal estimator UQ"),
    executed_by_authority = c(TRUE, rep(TRUE, 5L), FALSE, FALSE, FALSE, FALSE),
    classification = c(rep("unaffected_reuse", 6L), "future_route_corrected",
      "rejected_do_not_reuse", "deferred_missing_multi_origin_labels",
      "deferred_separate_estimator"),
    refit_required = rep(FALSE, 10L),
    rationale = c(
      "Quantile-kernel corrections do not alter Normal fits.",
      "Executed global RHS shape is corrected; accepted route is VB.",
      "Executed structured exAL VB is not the affected MCMC transition.",
      "Executed global RHS shape is corrected and terminal fits were certified.",
      "Coupled two-source structured VB target is application-specific and qualified.",
      "Coupled joint VB target is application-specific and qualified.",
      "No accepted GloFAS MCMC result; corrected kernel is required before future use.",
      "Adverse evidence only and explicitly excluded from current authority.",
      "A single protected issue cannot estimate prospective calibration.",
      "Response quantiles are not credible intervals; UQ needs a separate estimator."),
    stringsAsFactors = FALSE
  )
}

app_glofas_qdesn_markdown_table <- function(x) {
  values <- lapply(x, function(column) gsub("\\|", "\\\\|", as.character(column)))
  x <- as.data.frame(values, stringsAsFactors = FALSE)
  header <- paste0("| ", paste(names(x), collapse = " | "), " |")
  divider <- paste0("|", paste(rep("---", ncol(x)), collapse = "|"), "|")
  rows <- apply(x, 1L, function(row) paste0("| ", paste(row, collapse = " | "), " |"))
  paste(c(header, divider, rows), collapse = "\n")
}

app_glofas_qdesn_write_qualification <- function(
    repo_root, handoff_path, output_dir, test_results = NULL) {
  app_ensure_dir(output_dir)
  checks <- app_glofas_qdesn_source_audit(repo_root, handoff_path)
  decisions <- app_glofas_qdesn_component_decisions()
  rng <- app_glofas_qdesn_rng_registry()
  target <- app_glofas_qdesn_target_contract(
    component = "part4_joint_exal", likelihood = "exal",
    tau = c(.05, .20, .35, .50, .65, .80, .95),
    prior_hyperparameters = list(scale = list(shape = 2, rate = 1),
      rhs_global_shape = "(d+1)/2", path_prior_role = "proper_prior"),
    design_hash = "55edbd490c622bdc55ebf373d792dbbb4f1be71fffc8df115e44f089548c4b33",
    path_prior_hash = "0202bc19e26d84d6cbb55c2256a2071695f9c386c9dc64933005bd4d5acbb357",
    ensemble_weight_policy = "unit_member_likelihood_v1",
    future_y_policy = "gaussian_path_prior_replaces_quantile_future_y_likelihood",
    reporting_action = "mean_reference_readout_over_500_shared_normal_driver_paths")
  hash_a <- app_glofas_qdesn_target_fingerprint(target,
    list(theta = 0, iteration = 0L), list(iteration = 0L))
  hash_b <- app_glofas_qdesn_target_fingerprint(target,
    list(theta = 100, iteration = 900L), list(iteration = 900L))
  changed <- target
  changed$prior_hyperparameters$scale$rate <- 2
  hash_changed <- app_glofas_qdesn_target_fingerprint(changed)
  checks <- rbind(checks,
    data.frame(check = "initializer_excluded_from_target", passed = identical(hash_a, hash_b),
      evidence = hash_a, consequence = "selective_refit_if_failed", stringsAsFactors = FALSE),
    data.frame(check = "prior_change_changes_target", passed = !identical(hash_a, hash_changed),
      evidence = hash_changed, consequence = "unresolved_if_failed", stringsAsFactors = FALSE),
    data.frame(check = "rng_namespaces_unique", passed = !anyDuplicated(rng$seed),
      evidence = sprintf("%d unique purpose seeds", nrow(rng)), consequence = "unresolved_if_failed",
      stringsAsFactors = FALSE),
    data.frame(check = "shared_driver_bank_preserved",
      passed = identical(rng$shared_driver_bank_id[rng$purpose == "normal_driver_bank"],
        "normal_rhs_500_aligned_paths"), evidence = "one shared 500-path bank",
      consequence = "unresolved_if_failed", stringsAsFactors = FALSE))
  if (!is.null(test_results)) {
    checks <- rbind(checks, data.frame(
      check = paste0("focused_test_", test_results$test_id),
      passed = test_results$status == "passed", evidence = test_results$log_sha256,
      consequence = "unresolved_if_failed", stringsAsFactors = FALSE))
  }
  all_pass <- nrow(checks) > 0L && all(checks$passed)
  decision <- if (all_pass) "REUSE_ACCEPTED_GLOFAS_AUTHORITY_NO_PRODUCTION_REFIT" else if (
    any(!checks$passed & checks$consequence == "selective_refit_if_failed")) {
    "SELECTIVE_REFIT_REQUIRED"
  } else "MIGRATION_UNRESOLVED"
  result <- list(
    schema_version = "glofas_qdesn_method_migration_qualification_v1",
    generated_at = format(Sys.time(), "%Y-%m-%dT%H:%M:%S%z"), decision = decision,
    all_required_checks_passed = all_pass, production_refit_authorized = FALSE,
    promotion_authorized = FALSE, protected_window_used = FALSE, model_fits_run = 0L,
    target_fingerprint = hash_a, handoff_sha256 = app_sha256_file(handoff_path),
    authority_sha256 = app_sha256_file(file.path(repo_root,
      "tables/glofas_hybrid_current_authority.json"))
  )
  app_write_csv(checks, file.path(output_dir, "qualification_checks.csv"))
  app_write_csv(decisions, file.path(output_dir, "component_decisions.csv"))
  app_write_csv(rng, file.path(output_dir, "rng_namespace_registry.csv"))
  app_write_json(target, file.path(output_dir, "target_contract.json"))
  app_write_json(result, file.path(output_dir, "qualification_decision.json"))
  report <- c("# GloFAS corrected-method migration qualification", "",
    sprintf("Decision: `%s`", decision), "",
    "This qualification did not fit models, inspect protected outcomes, recalibrate forecasts or promote article assets.",
    "", "## Component decisions", "", app_glofas_qdesn_markdown_table(decisions), "",
    "## Checks", "", app_glofas_qdesn_markdown_table(checks), "", "## Consequence", "",
    if (all_pass) paste("The accepted GloFAS authority is reusable. The executed VB routes already",
      "contain the directly applicable corrections. Future GloFAS MCMC must use the corrected",
      "transition. Bias calibration and estimator UQ remain separate developments.") else paste(
      "The accepted authority is not replaced automatically. Investigate failed checks and map",
      "any demonstrated defect to the smallest affected dependency closure."))
  writeLines(report, file.path(output_dir, "QUALIFICATION_REPORT.md"))
  result
}

