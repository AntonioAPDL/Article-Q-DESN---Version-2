#!/usr/bin/env Rscript

file_arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)
root <- if (length(file_arg)) {
  normalizePath(file.path(dirname(sub("^--file=", "", file_arg[[1L]])), "..", ".."), mustWork = TRUE)
} else normalizePath(getwd(), mustWork = TRUE)
source(file.path(root, "application/R/00_packages.R"))
app_set_repo_root(root)
source(app_path("application/R/glofas_qdesn_method_migration.R"))

handoff <- "/data/jaguir26/local/src/Article-Q-DESN/local_trackers/QDESN_APPLICATION_HANDOFF.md"
stopifnot(file.exists(handoff))
contract <- app_glofas_qdesn_migration_contract()
stopifnot(identical(app_sha256_file(handoff), contract$handoff_sha256))

target <- app_glofas_qdesn_target_contract(
  component = "fixture", likelihood = "exal", tau = c(.05, .5, .95),
  prior_hyperparameters = list(scale = list(shape = 2, rate = 1), tau0 = 1e-4),
  design_hash = strrep("a", 64L), path_prior_hash = strrep("b", 64L),
  ensemble_weight_policy = "unit_member_likelihood_v1",
  future_y_policy = "proper_gaussian_path_prior")
hash_a <- app_glofas_qdesn_target_fingerprint(target,
  initializer = list(theta = rep(0, 3)), execution_state = list(iteration = 0L))
hash_b <- app_glofas_qdesn_target_fingerprint(target,
  initializer = list(theta = rep(9, 3)), execution_state = list(iteration = 999L))
stopifnot(identical(hash_a, hash_b))
changed <- target
changed$prior_hyperparameters$tau0 <- 1e-8
stopifnot(!identical(hash_a, app_glofas_qdesn_target_fingerprint(changed)))

rng <- app_glofas_qdesn_rng_registry()
stopifnot(!anyDuplicated(rng$namespace), !anyDuplicated(rng$seed),
  identical(rng$shared_driver_bank_id[rng$purpose == "normal_driver_bank"],
    "normal_rhs_500_aligned_paths"))

audit <- app_glofas_qdesn_source_audit(root, handoff)
stopifnot(nrow(audit) >= 15L, all(audit$passed))
decisions <- app_glofas_qdesn_component_decisions()
stopifnot(!any(decisions$refit_required),
  decisions$classification[decisions$component == "GloFAS quantile MCMC"] ==
    "future_route_corrected")

out <- tempfile("glofas_qdesn_migration_")
dir.create(out)
on.exit(unlink(out, recursive = TRUE), add = TRUE)
result <- app_glofas_qdesn_write_qualification(root, handoff, out)
stopifnot(
  identical(result$decision, "REUSE_ACCEPTED_GLOFAS_AUTHORITY_NO_PRODUCTION_REFIT"),
  isFALSE(result$production_refit_authorized), isFALSE(result$promotion_authorized),
  result$model_fits_run == 0L,
  all(file.exists(file.path(out, c("qualification_checks.csv", "component_decisions.csv",
    "rng_namespace_registry.csv", "target_contract.json", "qualification_decision.json",
    "QUALIFICATION_REPORT.md"))))
)
cat("GLOFAS_QDESN_METHOD_MIGRATION_TEST_PASS\n")

