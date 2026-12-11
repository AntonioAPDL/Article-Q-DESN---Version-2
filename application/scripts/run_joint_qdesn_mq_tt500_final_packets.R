#!/usr/bin/env Rscript
source("application/scripts/_joint_qdesn_mq_tt500_final_packets_bootstrap.R")

main <- function() {
  args <- commandArgs(trailingOnly = TRUE)
  stopifnot(getRversion() == "4.6.0", length(args) == 6L)
  stage <- match.arg(args[[1L]], c("vb", "mcmc", "score"))
  qualifier <- normalizePath(args[[2L]], mustWork = TRUE)
  archive <- normalizePath(args[[3L]], mustWork = TRUE)
  root <- normalizePath(args[[4L]], mustWork = FALSE)
  id <- args[[5L]]
  worker <- as.integer(args[[6L]])
  registry <- app_joint_sw_read_registry()
  info <- registry[registry$scenario_id == id, , drop = FALSE]
  stopifnot(nrow(info) == 1L, startsWith(root, paste0(getwd(), "/local_trackers/")),
    system2("git", c("check-ignore", "-q", shQuote(root))) == 0L,
    !length(system2("git", c("status", "--porcelain"), stdout = TRUE)),
    Sys.info()[["nodename"]] %in% c("muscat", "muscat.be.ucsc.edu"),
    length(parallel::mcaffinity()) == 1L)
  head <- system2("git", c("rev-parse", "HEAD"), stdout = TRUE)
  p <- app_tt500_policy(FALSE)
  spec <- app_tt500_confirmed_spec(qualifier, id, "production",
    "f0f2d2952c31589d8a116f1c72b5e8b22d84af7e")
  dir <- file.path(root, id)
  vb_dir <- file.path(dir, "vb")
  if (stage != "vb") stopifnot(file.exists(file.path(vb_dir, "DONE")))
  vb <- app_tt500_seal_vb(vb_dir, info, spec, p, archive, head, reuse_only = stage != "vb")
  if (stage == "vb") {
    stopifnot(worker == 0L)
    message("FIT_ONLY_VB_PACKET_VERIFIED ", id)
    return(invisible(NULL))
  }
  chain_dir <- function(i) file.path(dir, "mcmc", sprintf("chain_%02d", i))
  if (stage == "mcmc") {
    stopifnot(worker %in% vb$plan$worker)
    app_tt500_run_chain(chain_dir(worker), vb$vb, vb$plan[worker, ], vb$sha)
    message("FIT_ONLY_CHAIN_PACKET_VERIFIED ", id, "/", worker)
    return(invisible(NULL))
  }
  # Scores are released only on complete inference, not on a single chain
  # or the apparent quality of VB. A missing chain must not be run here.
  stopifnot(worker %in% 1:8,
    all(file.exists(vapply(vb$plan$worker, function(i) file.path(chain_dir(i), "DONE"),
      character(1)))))
  all <- lapply(vb$plan$worker, function(i) {
    stopifnot(file.exists(file.path(chain_dir(i), "DONE")))
    app_tt500_run_chain(chain_dir(i), vb$vb, vb$plan[i, ], vb$sha, reuse_only = TRUE)
  })
  groups <- split(all, vb$plan$model_id)
  diagnostics <- lapply(names(groups), function(model) {
    model_chains <- groups[[model]]
    app_tt500_check_chain_group(model_chains, model, p$science$chains_per_cell)
    fitted_diagnostics <- app_joint_regime_diag_functional_rows(
      lapply(model_chains, function(chain)
        app_joint_review_read(file.path(chain$path, "functionals.csv"))), model)
    stopifnot(nrow(fitted_diagnostics) > 0L)
    fitted_diagnostics
  })
  plan <- expand.grid(model = p$science$final_models, inference = c("vb", "mcmc"),
    stringsAsFactors = FALSE)
  model <- plan$model[[worker]]
  method <- plan$inference[[worker]]
  n <- p$science$posterior_draws
  draw <- if (method == "vb") app_joint_swscore_vb_draws(vb$vb$packet, model, n,
    info$selector_seed_base + 51000000L + worker) else
    app_tt500_chain_draws(groups[[model]], model, n, ncol(vb$design$Z),
      info$selector_seed_base + 52000000L + worker)
  ctx <- app_tt500_score_context(archive, id, vb$design, spec$spec, p)
  ctx$fit_diagnostics <- do.call(rbind, diagnostics)
  binding <- list(model = model, inference = method, source = head, vb = vb$sha,
    chain_manifests = vapply(all, `[[`, character(1), "manifest"), archive = ctx$sha,
    selected = spec$manifest, forecast_seed = info$selector_seed_base + 53000000L + worker)
  app_tt500_score_cell(file.path(dir, "scores", sprintf("cell_%02d", worker)),
    ctx, spec$spec, p, draw, binding, binding$forecast_seed)
  message("PROTECTED_SCORE_PACKET_VERIFIED ", id, "/", worker)
}
main()
