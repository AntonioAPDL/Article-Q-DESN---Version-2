#!/usr/bin/env Rscript

source(file.path(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE),
  value = TRUE)[1L])), "_joint_qdesn_exal_diagnostic_remediation_v1_bootstrap.R"))

args <- commandArgs(trailingOnly = TRUE)
output_dir <- if (length(args)) args[[1L]] else file.path(repo_root,
  "local_trackers", "joint_qdesn_exal_diagnostic_remediation_v1_20261208")
output_dir <- normalizePath(output_dir, mustWork = TRUE)
required <- c("registry_verification.csv", "evidence_identity.csv",
  "functional_gate_summary.csv", "chain_functional_summary.csv",
  "split_half_comparison.csv", "leave_one_chain_out.csv",
  "gamma_functional_dependence.csv", "mcmc_scalar_diagnostics.csv",
  "corrected_mcmc_metric_summary.csv",
  "joint_qdesn_completed_mq_fit_exal_diagnostic_atlas_20261208.pdf",
  "CLOSEOUT.md", "health_summary.csv", "output_manifest.csv")
paths <- file.path(output_dir, required)
app_joint_exal_diag_require(all(file.exists(paths)), sprintf(
  "Remediation output is incomplete: %s", paste(required[!file.exists(paths)],
    collapse = ", ")))
manifest <- app_joint_exal_diag_read_csv(file.path(output_dir, "output_manifest.csv"))
manifest_paths <- file.path(output_dir, manifest$relative_path)
app_joint_exal_diag_require(all(file.exists(manifest_paths)),
  "Output manifest references missing files.")
observed_size <- as.numeric(file.info(manifest_paths)$size)
observed_sha <- unname(tools::sha256sum(manifest_paths))
app_joint_exal_diag_require(all(observed_size == manifest$size_bytes) &&
  all(tolower(observed_sha) == tolower(manifest$sha256)),
  "Output manifest hash or size verification failed.")
verification <- app_joint_exal_diag_read_csv(file.path(output_dir,
  "registry_verification.csv"))
evidence <- app_joint_exal_diag_read_csv(file.path(output_dir,
  "evidence_identity.csv"))
gates <- app_joint_exal_diag_read_csv(file.path(output_dir,
  "functional_gate_summary.csv"))
receipts <- list.files(file.path(output_dir, "posterior_quantile_replays"),
  pattern = "_receipt[.]csv$", full.names = TRUE)
app_joint_exal_diag_require(nrow(verification) == 18L && all(verification$verified) &&
  nrow(evidence) == 20L && nrow(gates) == 10L && length(receipts) == 4L,
  "Output cardinality or frozen-evidence verification failed.")
cat(sprintf(paste0("JOINT_EXAL_DIAGNOSTIC_REMEDIATION_CHECK_PASS files=%d ",
  "failures=%d functional_reviews=%d scalar_reviews=%d\n"),
  nrow(manifest), sum(gates$functional_failure), sum(gates$functional_review),
  sum(gates$scalar_review)))
