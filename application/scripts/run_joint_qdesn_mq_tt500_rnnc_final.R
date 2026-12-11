#!/usr/bin/env Rscript
source("application/scripts/_joint_qdesn_mq_tt500_final_packets_bootstrap.R")
source("application/R/joint_qdesn_mq_tt500_inference_dispatch.R")
source("application/R/joint_qdesn_mq_tt500_rnnc_final.R")

main <- function() {
  args <- commandArgs(trailingOnly = TRUE)
  stopifnot(length(args) == 7L, getRversion() == "4.6.0")
  mode <- match.arg(args[[1L]], c("smoke", "production", "preflight", "finalize"))
  smoke <- mode == "smoke"
  selected <- normalizePath(args[[2L]], mustWork = TRUE)
  archive <- normalizePath(args[[3L]], mustWork = TRUE)
  control_root <- normalizePath(args[[4L]], mustWork = TRUE)
  module_root <- normalizePath(args[[5L]], mustWork = TRUE)
  output <- normalizePath(args[[6L]], mustWork = TRUE)
  scenario <- args[[7L]]
  git <- function(...) system2("git", c(...), stdout = TRUE)
  head <- git("rev-parse", "HEAD")
  upstream <- "4a6e7276da98640324422f622011c1a5ece1917c"
  native <- "ca8b7d3d8aedc296f5839f74eda9989a25b76203"
  module <- "49bef91ab4a3edf58e37e17de02f9f964b5bfa0a"
  sha <- "77eefc6995b12536524695ee7a2a41d38a16f5f45af358125d29febd88a871f1"
  stopifnot(identical(git("-C", shQuote(control_root), "rev-parse", "HEAD"), native),
    identical(git("-C", shQuote(module_root), "rev-parse", "HEAD"), module),
    !length(git("-C", shQuote(control_root), "status", "--porcelain")),
    startsWith(output, paste0(getwd(), "/local_trackers/")),
    system2("git", c("check-ignore", "-q", shQuote(output))) == 0L,
    smoke || !length(git("status", "--porcelain")),
    smoke || Sys.info()[["nodename"]] == "muscat.be.ucsc.edu")
  # Native KDE closures must serialize with a stable namespace, not capture
  # the private driver frame that later holds the protected scoring fixture.
  assign("control_root", control_root, envir = .GlobalEnv)
  source(file.path(control_root, "application/scripts",
    "_joint_qdesn_rnnc_all_scenario_fixed_seed_v1_bootstrap.R"), local = .GlobalEnv)
  app_rnnc_all_load_external_source(module_root, control_root)
  ctl <- app_rnnc_all_contract(control_root)
  p <- app_tt500_policy(smoke)
  stopifnot(identical(ctl$tau, p$science$tau), app_joint_review_equal(ctl$weights, p$science$weights, 1e-13))
  if (!smoke) {
    campaign <- file.path(selected, "campaign")
    app_tt500_packet(campaign, "identity.rds")
    stopifnot(identical(readRDS(file.path(campaign, "identity.rds")),
      list(source = upstream, control_root = control_root, module_root = module_root,
        scope = "production")))
  }
  if (mode == "preflight") {
    app_joint_review_manifest(archive, "output_manifest.csv", sha,
      c("source_inventory.csv", "source_registry.csv"))
    message("TT500_RNNC_NATIVE_AND_ARCHIVE_PREFLIGHT_VERIFIED")
    return(invisible(NULL))
  }
  if (mode == "finalize") {
    message("TT500_RNNC_CAMPAIGN_VERIFIED ", app_tt500_rnnc_close_campaign(output, archive, sha, head))
    return(invisible(NULL))
  }
  cpus <- parallel::mcaffinity() - 1L
  stopifnot(length(cpus) %in% 1:2)
  info <- subset(app_joint_sw_read_registry(), scenario_id == scenario)
  stopifnot(nrow(info) == 1L)
  sel <- file.path(selected, scenario, "selected")
  dev <- file.path(selected, scenario, "development")
  selected_sha <- app_tt500_packet(sel, c("spec.csv", "scores.csv", "receipt.rds"))
  dev_sha <- app_tt500_packet(dev, "context.rds")
  r <- readRDS(file.path(sel, "receipt.rds"))
  spec <- app_joint_review_read(file.path(sel, "spec.csv"))
  scored <- app_joint_review_read(file.path(sel, "scores.csv"))
  expected_seed <- info$selector_seed_base + p$seed_offset + 81L + 71000000L
  stopifnot(identical(r$data, dev_sha), identical(as.integer(r$seed), expected_seed),
    identical(r$mode, if (smoke) "generated_only" else "development_only"),
    smoke || identical(r$source, upstream),
    nrow(spec) == 1L, isTRUE(scored$fit_capable[[1L]]),
    identical(spec$configuration_id, scored$configuration_id[[1L]]))
  row <- app_joint_mq_tt500_dgp_row(app_joint_sw_derived_dgp_registry(registry = info))
  row$seed <- if (smoke) info$selector_seed_base + 884401L else info$article_seed
  row$seed_role <- if (smoke) "rnnc_tt500_generated_only" else "rnnc_tt500_fit_projection"
  view <- app_tt500_rnnc_fit_view(app_joint_qdesn_fixture_from_registry_row(row), p$base)
  if (!smoke) {
    old <- app_tt500_archive_source(archive, scenario)
    matched <- app_joint_review_design_fit(if (old$old) old$read("context.rds")$design else
      old$read("design.rds"))
    at <- match(p$base$fit, matched$time)
    stopifnot(!anyNA(at), identical(as.numeric(matched$y[at]), view$y_fit),
      app_joint_review_equal(matched$truth[at, ], view$truth, 1e-12))
    rm(matched)
  }
  seed <- info$article_seed + 64000000L
  if (smoke) seed <- expected_seed
  ct <- list(members = if (smoke) 2L else ctl$final_reservoir_members,
    shards = if (smoke) 2L else ctl$final_shards,
    lambda_draws = if (smoke) 16L else ctl$final_lambda_draws,
    warmup = if (smoke) 8L else ctl$final_lambda_warmup,
    paths_per_member = if (smoke) 16L else ctl$final_paths_per_member,
    uq_shards = if (smoke) 2L else ctl$uq_workers)
  ctl$final_fit_rows <- 500L
  ctl$final_reservoir_members <- ct$members
  ctl$posterior_draws <- if (smoke) 4L else ctl$posterior_draws
  ct$uq <- app_rnnc_all_uq_contract(ctl, list(master_seed = seed))
  binding <- list(source = head, control = native, module = module, scenario = scenario,
    archive = if (smoke) "generated_only" else sha,
    selection = selected_sha, seed = seed, budgets = ct)
  out <- file.path(output, scenario)
  final <- app_tt500_rnnc_final_fits(out, view, spec, ct, binding, cpus)
  fixture <- app_joint_qdesn_fixture_from_registry_row(row)
  fixture$registry_row <- row
  map <- app_joint_mq_window_map(p$base$protected)
  if (smoke) {
    sim <- app_joint_recursive_dgp_shard(fixture, map, 32L, 3401L)$response
    sorted <- apply(sim, 2L, sort)
    oracle <- list(scenario_id = scenario, forecast_map = map, tau = p$science$tau,
      weights = p$science$weights, observed_y = fixture$y[map$full_time_index],
      sorted_response = sorted, prefix_response = apply(sorted, 2L, cumsum),
      true_q = t(apply(sim, 2L, stats::quantile, probs = p$science$tau, names = FALSE)))
  } else {
    oracle <- if (old$old) old$read("context.rds")$oracle else old$read("oracle_bank.rds")
    stopifnot(all(oracle$diagnostics$status == "pass"))
  }
  stopifnot(identical(oracle$scenario_id, scenario),
    identical(app_joint_review_map(oracle$forecast_map), app_joint_review_map(map)),
    identical(as.numeric(oracle$observed_y), fixture$y[map$full_time_index]))
  ans <- app_tt500_rnnc_final_score(out, view, final, oracle, ct, binding, cpus)
  message(if (smoke) "TT500_RNNC_GENERATED_FINAL_UQ_VERIFIED " else
    "TT500_RNNC_MATCHED_FINAL_UQ_VERIFIED ", scenario, ": ", ans)
}
main()
