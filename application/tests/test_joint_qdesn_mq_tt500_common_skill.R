source("application/scripts/_joint_qdesn_mq_tt500_final_packets_bootstrap.R")
source("application/R/joint_qdesn_mq_tt500_inference_dispatch.R")
stopifnot(getRversion() == "4.6.0")
new <- data.frame(scenario_id = "case", model_id = "model", inference_method = "mcmc",
  horizon = 0L, tau = c(.5, NA_real_), metric = c("check_loss", "acrps"), n_targets = 990L,
  oracle_expected_loss = c(.6, .8), realized_loss = c(.5, .7),
  simulated_oracle_expected_loss = c(.5, .7), training_empirical_expected_loss = c(1, .7),
  training_empirical_realized_loss = c(1, 0), baseline = "common_last_500_type8")
old <- new[2:1, ]
old$oracle_expected_loss[2L] <- .7
old$training_empirical_expected_loss <- 2
x <- app_tt500_dispatch_compare_skill(new, old)
i <- match("check_loss", x$metric)
j <- match("acrps", x$metric)
stopifnot(isTRUE(all.equal(x$expected_skill_500[[i]], .4)),
  isTRUE(all.equal(x$expected_skill_1300[[i]], .3)),
  isTRUE(all.equal(x$expected_delta_500_minus_1300[[i]], -.1)),
  is.na(x$oracle_gap_closed_500[[j]]), is.na(x$realized_skill_500[[j]]))
old$simulated_oracle_expected_loss[1L] <- .8
stopifnot(inherits(try(app_tt500_dispatch_compare_skill(new, old), silent = TRUE), "try-error"))
cat("TT500 common skill anchor, key ordering, and changed oracle rejection: PASS\n")
