#!/usr/bin/env Rscript

source(file.path(dirname(sub("^--file=", "", grep("^--file=",
  commandArgs(FALSE), value = TRUE)[1L])), "..", "scripts",
  "_joint_qdesn_functional_coverage_v1_bootstrap.R"))
source(file.path(repo_root, "application", "R", "joint_qdesn_mq1300_review.R"))

local({
  tmp <- tempfile("joint_mq1300_review_")
  dir.create(tmp)
  on.exit(unlink(tmp, recursive = TRUE), add = TRUE)
  reject <- function(expr, message) {
    err <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(err, "error"),
      grepl(message, conditionMessage(err), fixed = TRUE))
  }
  p <- file.path(tmp, "artifact")
  writeLines("original", p)
  manifest <- data.frame(relative_path = "artifact", size_bytes = file.info(p)$size,
    sha256 = app_joint_fc_sha256(p))
  m <- file.path(tmp, "manifest.csv")
  app_write_csv(manifest, m)
  pin <- app_joint_fc_sha256(m)
  app_joint_review_manifest(tmp, "manifest.csv", pin, only = "artifact")
  reject(app_joint_review_manifest(tmp, "manifest.csv", pin, only = "missing"),
    "Missing manifest entries")
  writeLines("modified", p)
  reject(app_joint_review_manifest(tmp, "manifest.csv", pin), "SHA-256 verification")
  manifest$relative_path <- "../artifact"
  app_write_csv(manifest, m)
  reject(app_joint_review_manifest(tmp, "manifest.csv", pin), "Wrong manifest")
  reject(app_joint_review_manifest(tmp, "manifest.csv"), "Invalid manifest")

  tau <- c(.25, .75)
  weights <- c(.5, .5)
  map <- data.frame(origin_index = c(1L, 1L, 2L), horizon = c(1L, 2L, 1L),
    full_time_index = c(10L, 11L, 11L))
  truth <- matrix(c(-1, 0, 1, 1, 2, 3), 3L)
  action <- truth + .15
  sorted <- t(cbind(truth[, 1], rowMeans(truth), rowMeans(truth), truth[, 2]))
  prefix <- apply(sorted, 2L, cumsum)
  oracle <- list(forecast_map = map, true_q = truth, observed_y = c(0, 1, 2),
    sorted_response = sorted, prefix_response = prefix)
  row <- list(policy = "mixture", model_id = "test_model", inference_method = "mcmc")
  long <- data.frame(rbind(map, map), tau = rep(tau, each = 3L),
    policy = row$policy, model_id = row$model_id, inference_method = row$inference_method,
    qhat = as.vector(action), qtrue = as.vector(truth),
    observed_y = rep(oracle$observed_y, 2L))
  stopifnot(identical(app_joint_review_align(long[c(2, 5, 1, 3, 4, 6), ],
    oracle, tau, row), action))
  reject(app_joint_review_align(long[c(1, 1, 3:6), ], oracle, tau, row),
    "key lattice differ")
  bad <- long
  bad$observed_y[[1L]] <- 99
  reject(app_joint_review_align(bad, oracle, tau, row), "truths or observations differ")
  bad <- long
  bad$model_id[[2L]] <- "wrong"
  reject(app_joint_review_align(bad, oracle, tau, row), "identities")
  score <- app_joint_review_score(oracle, action, tau, weights)
  old <- app_joint_recursive_oracle_point_score(oracle, action, tau, weights)
  stopifnot(isTRUE(all.equal(score$acrps, old$origin_marginal_dgp_integrated_acrps)),
    isTRUE(all.equal(score$realized_acrps, old$realized_acrps)), score$crossings == 0L)
  bd <- app_joint_review_score(oracle, truth, tau, weights)
  skill <- app_joint_review_skill(score, score, bd, map$horizon, tau, weights)
  stopifnot(nrow(skill) == 9L, all(skill$relative_skill == 0),
    identical(skill$n_targets[skill$metric == "acrps"], c(3L, 2L, 1L)))
  no_gain <- app_joint_review_skill(bd, bd, bd, map$horizon, tau, weights)
  stopifnot(all(is.na(no_gain$oracle_gap_closed)))
  cat("JOINT_MQ1300_REVIEW_TEST_PASS manifest_and_key_mutations=7\n")
})
