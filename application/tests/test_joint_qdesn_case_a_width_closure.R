#!/usr/bin/env Rscript

if (!exists("app_path", mode = "function")) {
  source("application/R/00_packages.R")
  app_set_repo_root(getwd())
}
source(app_path("application/R/joint_qdesn_case_a_width_closure.R"))

ct <- app_joint_case_a_width_contract()
scores <- app_read_csv(app_path(ct$score_summary_relative_path))
recursive <- app_read_csv(app_path(ct$recursive_policy_relative_path))
fit <- app_read_csv(app_path(ct$fit_diagnostics_relative_path))
backbone <- app_joint_case_a_width_backbone_audit(
  app_read_csv(app_path(ct$selected_backbones_relative_path)), ct
)
case_a <- scores[scores$scenario_id == ct$scenario_id & scores$inference_method == "mcmc", ]
mean_design <- data.frame(
  scenario_id = ct$scenario_id,
  worker_id = case_a$worker_id,
  half_score_relative_difference = rep(0.001, 4L),
  chain_score_max_relative_deviation = rep(0.003, 4L),
  score_stability_status = "pass",
  stringsAsFactors = FALSE
)
current <- app_joint_case_a_width_current_audit(scores, recursive, fit, mean_design, ct)
pairs <- app_joint_case_a_width_pair_summary(current)
stopifnot(
  nrow(current) == 4L,
  nrow(backbone) == 1L,
  nrow(pairs) == 2L,
  all(!current$predictive_pathology),
  all(pairs$independent_to_joint_width_ratio > 1),
  all(!pairs$independent_predictive_pathology)
)

fresh <- do.call(rbind, lapply(c("AL", "exAL"), function(likelihood) {
  do.call(rbind, lapply(1:2, function(replicate_id) {
    data.frame(
      scenario_id = ct$scenario_id,
      replicate_id = replicate_id,
      likelihood = likelihood,
      structure = c("joint", "independent"),
      arm_id = ct$baseline_joint_arm_id,
      posterior_score_mean = c(0.40, 0.38),
      posterior_score_interval_width = c(0.10, 0.025),
      functional_status = "pass",
      contract_crossing_pairs = 0L,
      stringsAsFactors = FALSE
    )
  }))
}))
fresh_audit <- app_joint_case_a_width_fresh_seed_audit(fresh, pairs, ct)
stopifnot(
  nrow(fresh_audit) == 2L,
  all(fresh_audit$replicates == 2L),
  all(fresh_audit$independent_to_joint_width_ratio == 0.25),
  all(fresh_audit$width_order_reverses_article_fixture)
)

comparison <- data.frame(
  scenario_id = ct$scenario_id,
  model_id = current$model_id,
  fit_structure = current$fit_structure,
  likelihood_family = current$likelihood_family,
  inference_method = "mcmc",
  posterior_score_mean = current$posterior_score_mean,
  posterior_score_interval_width = current$posterior_score_interval_width,
  posterior_score_mean_baseline = current$posterior_score_mean * 1.02,
  posterior_score_interval_width_baseline = current$posterior_score_interval_width * 1.1,
  mean_change_percent = -2,
  interval_width_ratio = 1 / 1.1,
  intervals_overlap_baseline = TRUE,
  stringsAsFactors = FALSE
)
architecture <- app_joint_case_a_width_architecture_sensitivity(comparison, ct)
stopifnot(nrow(architecture) == 4L)
local({
  # The unchanged closure implementation records the wording at its frozen
  # article authority. Test that historical receipt against that exact Git
  # tree, not against a later editorial vocabulary. Current interpretation is
  # independently checked below; no scientific implementation is changed.
  root <- normalizePath(getwd(), mustWork = TRUE)
  reference <- "b83a6086dadbb482edaa02427b290fda8e5215b5"
  stopifnot(identical(ct$authority_source_head, reference))
  for (tip in c("HEAD", "refs/remotes/origin/main")) {
    status <- system2("git", c("-C", shQuote(root), "merge-base", "--is-ancestor",
      reference, tip), stdout = FALSE, stderr = FALSE)
    stopifnot(identical(as.integer(status), 0L))
  }
  historical_root <- tempfile("case_a_historical_wording_")
  dir.create(historical_root)
  on.exit(unlink(historical_root, recursive = TRUE), add = TRUE)
  for (relative in c("main.tex", "qdesn-supplement.tex")) {
    text <- system2("git", c("-C", shQuote(root), "show",
      shQuote(paste0(reference, ":", relative))), stdout = TRUE, stderr = TRUE)
    stopifnot(is.null(attr(text, "status")))
    writeLines(text, file.path(historical_root, relative), useBytes = TRUE)
  }
  historical_wording <- app_joint_case_a_width_article_wording_audit(historical_root)
  stopifnot(all(historical_wording$pass))

  normalize <- function(text) gsub("[[:space:]]+", " ", paste(text, collapse = " "))
  main <- normalize(readLines(file.path(root, "main.tex"), warn = FALSE))
  supplement <- normalize(readLines(file.path(root, "qdesn-supplement.tex"), warn = FALSE))
  conditional <- paste("posterior distribution of that averaged score conditional on the averaged",
    "predictors, rather than variability among 990 independent datasets")
  replication <- "These origins are not independent simulation replications."
  heterogeneous <- paste("independent regressions have the lowest mean oracle score in six mechanisms,",
    "whereas MQ--DESN leads for Gaussian and asymmetric-tail dynamics.")
  descriptive <- "The descriptive MQ--DESN-minus-Q--DESN intervals"
  overlap <- "the other fourteen include zero."
  contrast_document <- "supplement"
  mq1300 <- file.exists(file.path(root, "tables/joint_qdesn_mq1300_article_asset_manifest.csv")) ||
    grepl("tables/joint_qdesn_mq1300_forecast_figure.tex", main, fixed = TRUE)
  if (mq1300) {
    # Authenticate the active forecast, while retaining the historical Case A
    # evidence and its original wording test above.
    output <- system2("/usr/bin/python3.11",
      c("-I", "-B", shQuote(file.path(root, "scripts/joint_qdesn_mq1300_article_authority.py")),
        "--root", shQuote(root)), stdout = TRUE, stderr = TRUE)
    if (!is.null(attr(output, "status")) ||
        !any(startsWith(output, "JOINT_MQ1300_ARTICLE_CHECK=PASS "))) {
      stop(paste(c("Current MQ-1300 authority failed:", output), collapse = "\n"), call. = FALSE)
    }
    conditional <- "Its 95\\% intervals describe draw-wise aggregate scores, not uncertainty across independent datasets."
    heterogeneous <- paste("MQ--DESN under AL has the lowest posterior mean score",
      "for Gaussian, Gaussian-mixture, asymmetric-tail, and regime-shift dynamics.")
    descriptive <- "Within a likelihood, MQ--DESN has a lower mean than Q--DESN in seven of 16 comparisons."
    overlap <- "All 16 pairs of marginal intervals overlap; this does not establish predictive equivalence."
    contrast_document <- "main"
  } else if (file.exists(file.path(root, "tables/joint_qdesn_corrected_v3_article_asset_manifest.csv"))) {
    # Historical Case A numerical/width evidence above stays unchanged.
    # Current wording follows the separately authenticated whole v3 packet,
    # not the superseded two-winner or paired-difference v2 interpretation.
    output <- system2(file.path(R.home("bin"), "Rscript"),
      c(shQuote(file.path(root, "scripts/check_joint_qdesn_corrected_article_projection_v3.R")),
        "--repo-root", shQuote(root)), stdout = TRUE, stderr = TRUE)
    stopifnot(is.null(attr(output, "status")),
      any(startsWith(output, "JOINT_CORRECTED_ARTICLE_PROJECTION_V3_CHECK=PASS")))
    heterogeneous <- paste("MQ--DESN under exAL has the lowest mean for asymmetric tails,",
      "while MQ--DESN under AL is lowest for Gaussian-mixture and nonlinear-reservoir dynamics.")
    descriptive <- "Within a likelihood, MQ--DESN has a lower mean score in six of the sixteen comparisons"
    overlap <- "all sixteen pairs of marginal intervals overlap."
  }
  current_wording <- function(main, supplement) {
    contrasts <- if (contrast_document == "main") main else supplement
    c(conditional_interval_scope = grepl(conditional, main, fixed = TRUE),
      no_general_superiority_claim = grepl(replication, main, fixed = TRUE) &&
        grepl(heterogeneous, main, fixed = TRUE),
      descriptive_joint_independent_contrasts =
        grepl(descriptive, contrasts, fixed = TRUE) &&
        grepl(overlap, contrasts, fixed = TRUE))
  }
  stopifnot(all(current_wording(main, supplement)))
  # Each substantive limitation must remain present. Removing one cannot be
  # masked by the other positive claims or by the historical wording receipt.
  for (phrase in c(conditional, replication, heterogeneous)) {
    changed <- sub(phrase, "OMITTED", main, fixed = TRUE)
    stopifnot(!identical(changed, main), !all(current_wording(changed, supplement)))
  }
  for (phrase in c(descriptive, overlap)) {
    original <- if (contrast_document == "main") main else supplement
    changed <- sub(phrase, "OMITTED", original, fixed = TRUE)
    stopifnot(!identical(changed, original))
    mutated <- if (contrast_document == "main") current_wording(changed, supplement) else
      current_wording(main, changed)
    stopifnot(!all(mutated))
  }
})

tmp <- tempfile("case_a_source_")
writeLines("frozen", tmp)
sha <- app_joint_case_a_width_sha256(tmp)
invisible(app_joint_case_a_width_assert_source(tmp, sha, "test"))
writeLines("changed", tmp)
failed <- tryCatch({
  app_joint_case_a_width_assert_source(tmp, sha, "test")
  FALSE
}, error = function(error) TRUE)
unlink(tmp)
stopifnot(failed)

cat(paste0("PASS: Case A current diagnostics, fresh-seed reversal, historical and current ",
  "wording, five wording ablations, and hash gates.\n"))
