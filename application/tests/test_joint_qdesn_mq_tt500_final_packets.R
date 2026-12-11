#!/usr/bin/env Rscript
source("application/scripts/_joint_qdesn_mq_tt500_final_packets_bootstrap.R")
stopifnot(getRversion() == "4.6.0")
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 1L)
p <- app_tt500_policy(TRUE)
info <- subset(app_joint_sw_read_registry(), scenario_id == "persistent_heavy_tail")
selected <- app_tt500_confirmed_spec(args[[1L]], info$scenario_id, "smoke",
  "7b6fea0b4b11985031cd0edecd03cacd69d7c21c")
out <- tempfile("tt500_packet_smoke_")
dir.create(out)
vb_path <- file.path(out, "vb")
source_head <- "generated_packet_verification"
vb <- app_tt500_seal_vb(vb_path, info, selected, p, NULL, source_head, smoke = TRUE)
ref <- vb$sha
stopifnot(identical(app_tt500_seal_vb(vb_path, info, selected, p, NULL, source_head,
  smoke = TRUE)$sha, ref), nrow(vb$plan) == 4L)
chains <- lapply(seq_len(nrow(vb$plan)), function(i) {
  dest <- file.path(out, paste0("chain_", i))
  x <- app_tt500_run_chain(dest, vb$vb, vb$plan[i, ], ref)
  stopifnot(identical(app_tt500_run_chain(dest, vb$vb, vb$plan[i, ], ref)$manifest,
    x$manifest))
  message(vb$plan$model_id[[i]], " sealed")
  x
})
first <- chains[[1L]]
model <- first$identity$row$model_id
second <- first
second$identity$row$chain_id <- 2L
second$identity$row$chain_seed <- 100L
second$identity$row$chain_start_seed <- 110L
second$identity$initialization <- "test mutation of initialization"
app_tt500_check_chain_group(list(first, second), model, 2L)
second$identity$target <- "incompatible target"
stopifnot(inherits(try(app_tt500_check_chain_group(list(first, second), model, 2L),
  silent = TRUE), "try-error"))
draws <- app_tt500_chain_draws(list(first), model, 2L, ncol(vb$design$Z), 601L)
row <- vb$design$dgp_row
fixture <- app_joint_qdesn_fixture_from_registry_row(row)
fixture$registry_row <- row
map <- app_joint_mq_window_map(p$base$protected)
sim <- app_joint_recursive_dgp_shard(fixture, map, 32L, 3401L)$response
sorted <- apply(sim, 2L, sort)
oracle <- list(scenario_id = fixture$scenario_id, forecast_map = map,
  tau = p$science$tau, weights = p$science$weights,
  observed_y = fixture$y[map$full_time_index], sorted_response = sorted,
  prefix_response = apply(sorted, 2L, cumsum),
  true_q = t(apply(sim, 2L, stats::quantile, probs = p$science$tau, names = FALSE)))
d <- app_tt500_final_bind_score(fixture, selected$spec, p, vb$design, oracle)
ctx <- list(design = d, fixture = fixture, oracle = oracle)
binding <- list(model = model, inference = "mcmc", input = first$manifest)
score_path <- file.path(out, "score")
sha <- app_tt500_score_cell(score_path, ctx, selected$spec, p, draws, binding, 536L,
  smoke = TRUE)
stopifnot(identical(app_tt500_score_cell(score_path, ctx, selected$spec, p, draws,
  binding, 536L, smoke = TRUE), sha))
report <- app_joint_review_read(file.path(score_path, "summary.csv"))
coverage <- readRDS(file.path(score_path, "coverage.rds"))
stopifnot(nrow(report) == 1L, is.finite(report$canonical_acrps),
  nrow(coverage$fit_points) == 3500L, nrow(coverage$forecast_points) == 6930L,
  all(c("fit", "forecast") %in% coverage$aggregate$scope))
cat("TT500 sealed four-cell VB/chains, incompatible-target rejection and score/UQ packet: PASS\n")
