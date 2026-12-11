#!/usr/bin/env Rscript
# Arguments: frozen Article RNNC adapter worktree, pinned external RNNC source.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 2L, getRversion() == "4.6.0")
control_root <- normalizePath(args[[1L]], mustWork = TRUE)
module_root <- normalizePath(args[[2L]], mustWork = TRUE)
check_head <- function(directory, expected) {
  git <- function(args) system2("git", c("-C", shQuote(directory), args),
    stdout = TRUE)
  stopifnot(identical(git(c("rev-parse", "HEAD")), expected),
    !length(git(c("status", "--porcelain", "--untracked-files=no"))))
}
check_head(control_root, "ca8b7d3d8aedc296f5839f74eda9989a25b76203")
source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_rnnc_all_scenario_fixed_seed_v1_bootstrap.R"))
app_rnnc_all_load_external_source(module_root, control_root)
source("application/scripts/_joint_qdesn_functional_coverage_v1_bootstrap.R")
source("application/R/joint_qdesn_mq1300_review.R")
source("application/R/joint_qdesn_mq_tt500_preflight.R")

window <- app_joint_mq_window()
rows <- app_joint_sw_derived_dgp_registry()
original <- rows[rows$scenario_id == "persistent_heavy_tail", , drop = FALSE]
row <- app_joint_mq_tt500_dgp_row(original)
row$seed <- original$seed + 7949L
row$seed_role <- "generated_rnnc_sentinel_only"
fixture <- app_joint_qdesn_fixture_from_registry_row(row)
fixture$registry_row <- row
selector <- app_joint_mq_tt500_selector(fixture, original$seed)
response <- function(indices) selector$y[match(indices,
  selector$detailed_split$full_time_index)]
cal <- matrix(response(window$validation), nrow = 3L, byrow = TRUE)
context <- response(window$washout)
inner <- response(window$inner)
config <- data.frame(n_units = 4L, lags = "1;2;5", leak = 0.4,
  spectral_radius = 0.8, connection_probability = 0.8,
  input_probability = 1, input_scale = 0.2, bias_scale = 0.1,
  bandwidth_multiplier = 1, prior_shape = 2, prior_scale = 1)
started <- proc.time()[[3L]]
fit <- app_rnnc_v2_fit_ensemble(context, inner, config, 1L, 24L, 12L, 4987L)
stopifnot(identical(fit[[1L]]$training$y, inner),
  length(fit[[1L]]$provenance$marginal_rows) == 410L,
  fit[[1L]]$provenance$context_rows_excluded_from_margin == 500L,
  ncol(fit[[1L]]$training$features) == 8L)
pred <- app_rnnc_v2_recursive(fit, cal, 30L, 32L, fixture$tau, 4979L)
changed <- app_rnnc_v2_recursive(fit, cal + 3, 30L, 32L, fixture$tau, 4979L)
q <- pred$plugin_type1
stopifnot(identical(dim(q), c(90L, 7L)), all(is.finite(q)),
  all(q[, -1L] >= q[, -ncol(q)]),
  identical(q[1:30, ], changed$plugin_type1[1:30, ]),
  any(q[31:60, ] != changed$plugin_type1[31:60, ]))
final <- app_rnnc_v2_fit_ensemble(context, response(window$fit),
  config, 1L, 24L, 12L, 4987L)
stopifnot(length(final[[1L]]$provenance$marginal_rows) == 500L)
cat(sprintf(paste0("Pinned native RNNC TT500, train-only margin, recursion and ",
  "all-500 refit: PASS; elapsed %.2fs; process peak %.2f MiB\n"),
  proc.time()[[3L]] - started, app_joint_sw_vm_hwm_kib() / 1024))
