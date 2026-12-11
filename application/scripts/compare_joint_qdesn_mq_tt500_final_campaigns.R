#!/usr/bin/env Rscript
source("application/scripts/_joint_qdesn_mq_tt500_final_packets_bootstrap.R")
source("application/R/joint_qdesn_mq_tt500_inference_dispatch.R")

main <- function() {
  args <- commandArgs(trailingOnly = TRUE)
  stopifnot(getRversion() == "4.6.0", length(args) == 3L)
  mq <- normalizePath(args[[1L]], mustWork = TRUE)
  rn <- normalizePath(args[[2L]], mustWork = TRUE)
  dest <- file.path(normalizePath(dirname(args[[3L]]), mustWork = TRUE), basename(args[[3L]]))
  stopifnot(startsWith(dest, paste0(getwd(), "/local_trackers/")),
    system2("git", c("check-ignore", "-q", shQuote(dest))) == 0L,
    !length(system2("git", c("status", "--porcelain"), stdout = TRUE)))
  files <- c("binding.rds", "summary.csv", "matched_forecast_skill.csv")
  sx <- app_tt500_packet(mq, c(files, "functional_coverage.csv"))
  sy <- app_tt500_packet(rn, files)
  x <- readRDS(file.path(mq, "binding.rds"))
  y <- readRDS(file.path(rn, "binding.rds"))
  stopifnot(identical(x$archive, y$archive),
    identical(names(x$cohorts), names(y$cohorts)), length(x$cohorts) == 8L,
    !anyDuplicated(names(x$cohorts)))
  pin <- list(source = system2("git", c("rev-parse", "HEAD"), stdout = TRUE),
    mq = sx, rnnc = sy, archive = x$archive)
  if (!dir.exists(dest)) app_tt500_publish(dest, function(tmp) {
    select <- function(root) {
      a <- app_joint_review_read(file.path(root, "matched_forecast_skill.csv"))
      z <- a[a$metric == "acrps" & a$horizon == 0L, , drop = FALSE]
      stopifnot(all(z$n_targets_500 == 990L), all(z$baseline == "common_last_500_type8"),
        all(is.finite(z$oracle_expected_loss_500)))
      z
    }
    q <- select(mq)
    r <- select(rn)
    stopifnot(nrow(q) == 64L, nrow(r) == 8L, setequal(r$scenario_id, names(x$cohorts)),
      !anyDuplicated(r$scenario_id),
      !anyDuplicated(q[, c("scenario_id", "model_id", "inference_method")]))
    by_id <- match(q$scenario_id, r$scenario_id)
    align <- function(k) app_joint_review_equal(q[[k]], r[[k]][by_id], 1e-10)
    stopifnot(!anyNA(by_id), align("simulated_oracle_expected_loss_500"),
      align("training_empirical_expected_loss"), align("training_empirical_realized_loss"))
    q$rnnc_500_expected_acrps <- r$oracle_expected_loss_500[by_id]
    q$rnnc_500_realized_acrps <- r$realized_loss_500[by_id]
    q$mq_minus_rnnc_expected_acrps <- q$oracle_expected_loss_500 - q$rnnc_500_expected_acrps
    q$mq_minus_rnnc_realized_acrps <- q$realized_loss_500 - q$rnnc_500_realized_acrps
    q$interpretation <- "descriptive_same_targets_distinct_forecast_operators"
    saveRDS(pin, file.path(tmp, "binding.rds"))
    app_write_csv(q, file.path(tmp, "mq_vs_rnnc.csv"))
  })
  stopifnot(identical(readRDS(file.path(dest, "binding.rds")), pin))
  message("TT500_COMPARISON_READY_FOR_SCIENTIFIC_REVIEW ",
    app_tt500_packet(dest, c("binding.rds", "mq_vs_rnnc.csv")))
}
main()
