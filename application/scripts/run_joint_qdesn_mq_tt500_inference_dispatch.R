#!/usr/bin/env Rscript
source("application/scripts/_joint_qdesn_mq_tt500_final_packets_bootstrap.R")
source("application/R/joint_qdesn_mq_tt500_inference_dispatch.R")

main <- function() {
  args <- commandArgs(trailingOnly = TRUE)
  stopifnot(getRversion() == "4.6.0", length(args) == 7L)
  stage <- match.arg(args[[1L]], c("preflight", "run", "finalize"))
  qualifier <- normalizePath(args[[2L]], mustWork = TRUE)
  archive <- normalizePath(args[[3L]], mustWork = TRUE)
  upstream <- normalizePath(args[[4L]], mustWork = TRUE)
  benches <- normalizePath(args[[5L]], mustWork = TRUE)
  root <- normalizePath(args[[6L]], mustWork = TRUE)
  id <- args[[7L]]
  origin_sha <- "77eefc6995b12536524695ee7a2a41d38a16f5f45af358125d29febd88a871f1"
  bench_head <- "4a6e7276da98640324422f622011c1a5ece1917c"
  vb_head <- "4ab425df8b9e62d7d5b5985af9bfa0a4e4faf766"
  qualifier_head <- "f0f2d2952c31589d8a116f1c72b5e8b22d84af7e"
  head <- system2("git", c("rev-parse", "HEAD"), stdout = TRUE)
  stopifnot(startsWith(root, paste0(getwd(), "/local_trackers/")),
    root != upstream, !startsWith(root, paste0(upstream, "/")),
    system2("git", c("check-ignore", "-q", shQuote(root))) == 0L,
    !length(system2("git", c("status", "--porcelain"), stdout = TRUE)),
    Sys.info()[["nodename"]] %in% c("muscat", "muscat.be.ucsc.edu"),
    system2("git", c("diff", "--quiet", bench_head, head, "--", "application/config",
      "application/R", shQuote(":(exclude)application/R/joint_qdesn_mq_tt500_inference_dispatch.R"),
      "application/scripts/_joint_qdesn_mq_tt500_final_packets_bootstrap.R",
      "application/scripts/benchmark_joint_qdesn_mq_tt500_final_packets.R")) == 0L)
  p <- app_tt500_policy(FALSE)
  if (stage == "finalize") {
    message("TT500_MQ_CAMPAIGN_VERIFIED ",
      app_tt500_dispatch_close_campaign(root, archive, origin_sha, p, head))
    return(invisible(NULL))
  }
  all <- app_joint_sw_read_registry()
  info <- if (stage == "run") all[all$scenario_id == id, , drop = FALSE] else all[1L, ]
  stopifnot(nrow(info) == 1L)
  bench_heads <- c("42" = bench_head, "84" = vb_head)
  bench <- app_tt500_dispatch_benchmarks(benches, bench_heads,
    app_tt500_chain_plan(info, p, FALSE))
  if (stage == "preflight") {
    app_joint_review_manifest(archive, "output_manifest.csv", origin_sha,
      c("source_inventory.csv", "source_registry.csv"))
    message("TT500_ARCHIVE_AND_BENCHMARKS_VERIFIED")
    return(invisible(NULL))
  }
  cpus <- parallel::mcaffinity() - 1L
  stopifnot(length(cpus) %in% 1:2)
  spec <- app_tt500_confirmed_spec(qualifier, id, "production", qualifier_head)
  vb_dir <- file.path(upstream, id, "vb")
  vb <- app_tt500_seal_vb(vb_dir, info, spec, p, archive, vb_head, reuse_only = TRUE)
  stopifnot(ncol(vb$design$Z) == spec$spec$retained_state_budget,
    ncol(vb$design$Z) <= 84L)
  binding <- list(source = head, benchmark_sources = bench_heads, vb_source = vb_head,
    qualification_source = qualifier_head, archive = origin_sha, scenario = id,
    selected = spec$manifest, vb = vb$sha, width = ncol(vb$design$Z), source_rows = 500L,
    posterior_draws = p$science$posterior_draws, paths_per_draw = p$science$paths_per_draw)
  forecast <- function() app_tt500_score_context(archive, id, vb$design, spec$spec, p)
  manifest <- app_tt500_dispatch_inference(file.path(root, id), info, spec, p,
    vb_dir, vb, binding, bench, forecast, cpus)
  message("TT500_SCENARIO_SCORE_COHORT_VERIFIED ", id, ": ", manifest)
}
main()
