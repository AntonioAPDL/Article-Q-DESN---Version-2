#!/usr/bin/env Rscript
source("application/scripts/_joint_qdesn_mq_tt500_final_packets_bootstrap.R")
args <- commandArgs(trailingOnly = TRUE)
stopifnot(getRversion() == "4.6.0", length(args) == 2L)
out <- normalizePath(args[[1L]], mustWork = FALSE)
stopifnot(startsWith(out, paste0(getwd(), "/local_trackers/")),
  system2("git", c("check-ignore", "-q", shQuote(out))) == 0L, !file.exists(out))
width <- match.arg(args[[2L]], c("42", "84"))
p <- app_tt500_policy(TRUE)
info <- subset(app_joint_sw_read_registry(), scenario_id == "persistent_heavy_tail")
spec <- app_tt500_registry(info$scenario_id, p)
spec$n <- paste(as.integer(width) %/% 2L, as.integer(width) %/% 2L, sep = ";")
spec$n_tilde <- as.character(as.integer(width) %/% 2L)
spec$retained_state_budget <- as.integer(width)
spec$architecture_signature <- paste0("generated_final_benchmark_D2_", width)
spec$normal_rhs_tau0 <- .01
spec$quantile_rhs_tau0 <- .01
spec$rhs_zeta2_fixed <- if (width == "42") .10 else NA_real_
spec$multiplier <- 1
source_head <- system2("git", c("rev-parse", "HEAD"), stdout = TRUE)
binding <- list(spec = spec, manifest = "generated_resource_benchmark")
started <- proc.time()[[3L]]
vb <- app_tt500_seal_vb(file.path(out, "vb"), info, binding, p, NULL,
  source_head, smoke = TRUE)
message("Generated VB width ", width, ": ", round(proc.time()[[3L]] - started, 2L),
  " seconds; ", round(app_joint_sw_vm_hwm_kib() / 1024, 1L), " MiB")
for (i in seq_len(nrow(vb$plan))) {
  row <- vb$plan[i, ]
  path <- file.path(out, "mcmc", sprintf("chain_%02d", i))
  app_tt500_run_chain(path, vb$vb, row, vb$sha)
  message(row$model_id, ": ", app_joint_review_read(file.path(path, "numerical.csv"))$seconds,
    " seconds (", row$n_iter, " generated sweeps)")
}
message("TT500_GENERATED_FINAL_DIMENSION_BENCHMARK_PASS")
app_tt500_publish(file.path(out, "qualification"), function(tmp) {
  saveRDS(list(source = source_head, width = as.integer(width), vb = vb$sha,
    generated_only = TRUE, chains = 4L), file.path(tmp, "receipt.rds"))
})
writeLines(source_head, file.path(out, "COMPLETE"))
