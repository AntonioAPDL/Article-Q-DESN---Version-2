#!/usr/bin/env Rscript
source("application/scripts/_joint_qdesn_mq_tt500_final_packets_bootstrap.R")
source("application/R/joint_qdesn_mq_tt500_inference_dispatch.R")
stopifnot(getRversion() == "4.6.0")
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 2L)
p <- app_tt500_policy(TRUE)
info <- subset(app_joint_sw_read_registry(), scenario_id == "persistent_heavy_tail")
selected <- app_tt500_confirmed_spec(args[[1L]], info$scenario_id, "smoke",
  "7b6fea0b4b11985031cd0edecd03cacd69d7c21c")
bench <- app_tt500_dispatch_benchmarks(args[[2L]],
  c("42" = "4a6e7276da98640324422f622011c1a5ece1917c",
    "84" = "4ab425df8b9e62d7d5b5985af9bfa0a4e4faf766"), app_tt500_chain_plan(info, p, FALSE))
stopifnot(nrow(bench) == 8L, all(bench$planning_hours_per_chain > 0))
out <- tempfile("tt500_dispatch_generated_")
dir.create(out)
vb_dir <- file.path(out, "vb")
vb <- app_tt500_seal_vb(vb_dir, info, selected, p, NULL, "generated", smoke = TRUE)
out <- file.path(out, "dispatch")
binding <- list(source = "generated", archive = "generated", vb = vb$sha)
context_calls <- 0L
context <- function() {
  context_calls <<- context_calls + 1L
  stopifnot(sum(file.exists(file.path(out, "mcmc", sprintf("chain_%02d", 1:4), "DONE"))) == 4L)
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
  list(design = d, fixture = fixture, oracle = oracle, sha = "generated")
}
run <- function(packet = vb, bind = binding) {
  app_tt500_dispatch_inference(out, info, selected, p, vb_dir, packet, bind,
    bench, context, cpus = head(parallel::mcaffinity() - 1L, 2L), smoke = TRUE)
}
rejects <- function(expr) inherits(try(force(expr), silent = TRUE), "try-error")
bad <- vb
bad$plan$chain_seed[1L] <- 1L
stopifnot(rejects(run(bad)), context_calls == 0L, !dir.exists(file.path(out, "release")))
sha <- run()
stopifnot(identical(sha, run()), context_calls == 1L,
  nrow(app_joint_review_read(file.path(out, "closeout", "summary.csv"))) == 8L)
other <- binding
other$source <- "different"
stopifnot(rejects(run(bind = other)), context_calls == 1L)
broken <- file.path(out, "scores", "cell_01")
stopifnot(file.rename(broken, paste0(broken, "_hidden")), rejects(run()),
  context_calls == 1L)
cat("TT500 generated eight-cell dispatch, fit-only gate, and restart/mutation checks: PASS\n")
