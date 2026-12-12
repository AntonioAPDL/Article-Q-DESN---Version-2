#!/usr/bin/env Rscript
source("application/R/single_qdesn_1300_preflight_v1.R")

main <- function() {
  args <- commandArgs(trailingOnly = TRUE)
  stopifnot(getRversion() == "4.6.0", length(args) == 5L)
  bundle <- normalizePath(args[[1L]], mustWork = TRUE)
  validation <- normalizePath(args[[2L]], mustWork = TRUE)
  tarball <- normalizePath(args[[3L]], mustWork = TRUE)
  library <- normalizePath(args[[4L]], mustWork = TRUE)
  output <- file.path(normalizePath(dirname(args[[5L]]), mustWork = TRUE), basename(args[[5L]]))
  stopifnot(startsWith(output, paste0(getwd(), "/local_trackers/")),
    system2("git", c("check-ignore", "-q", shQuote(output))) == 0L,
    !length(system2("git", c("status", "--porcelain"), stdout = TRUE)))
  ct_path <- "application/config/single_qdesn_1300_preflight_v1.json"
  ct <- sq1300_contract(ct_path)
  head <- system2("git", c("rev-parse", "HEAD"), stdout = TRUE)
  write <- function(x, d, k) write.csv(x, file.path(d, paste0(k, ".csv")), row.names = FALSE)
  safe_names <- c("source_replay.csv", "centering.csv", "interfaces.csv", "execution_gates.csv",
    "internal_validation_map.csv", "protected_key_map.csv", "role_map.csv",
    "model_cell_plan.csv", "provenance.csv", "response_law.csv")
  check <- function(d) {
    stopifnot(identical(readLines(file.path(d, "DONE")), "preflight_verified_not_launch_ready"))
    x <- read.csv(file.path(d, "manifest.csv"), stringsAsFactors = FALSE)
    stopifnot(setequal(x$relative_path, safe_names), !anyDuplicated(x$relative_path))
    f <- file.path(d, x$relative_path)
    stopifnot(all(file.info(f)$size == x$size_bytes),
      identical(unname(tools::sha256sum(f)), x$sha256))
    y <- read.csv(file.path(d, "provenance.csv"))
    stopifnot(identical(y$driver_head, head), identical(y$bundle, bundle),
      identical(y$validation, validation), identical(y$tarball, tarball),
      identical(y$historical_library, library))
    unname(tools::sha256sum(file.path(d, "manifest.csv")))
  }
  tmp <- tempfile("sq1300_preflight_", tmpdir = dirname(output))
  dir.create(tmp)
  on.exit(unlink(tmp, recursive = TRUE), add = TRUE)
  interfaces <- sq1300_interfaces(validation, tarball, ct, tmp)
  audited <- sq1300_source_audit(bundle, validation,
    "tables/qdesn_validation_500obs_dgp_oracle_reference_v1.csv", ct)
  w <- sq1300_windows(ct)
  plan <- expand.grid(family = ct$families, tau = ct$tau, model = ct$models,
    inference = ct$inference, stringsAsFactors = FALSE)
  plan$historical_target_level <- plan$tau %in% ct$historical_tau
  plan$release <- "not_authorized"
  stopifnot(nrow(plan) == 168L, sum(plan$historical_target_level) == 72L)
  role <- function(name, i) data.frame(role = name, first = min(i), last = max(i), rows = length(i))
  geometry <- rbind(role("reservoir_context", w$context), role("internal_fit", w$internal_fit),
    role("internal_validation", w$validation$target_index), role("final_fit", w$final_fit),
    role("protected_evaluation", w$evaluation$target_index), role("not_scored", w$unused))
  gate <- data.frame(
    name = c("source_replay", "historical_interfaces", "geometry_and_score_contract",
      "historical_native_response_law", "execution_package_pin", "dynamic_exal_m0", "native_forecast_sentinels",
      "non_gaussian_observed_history_oracle", "development_qualification_seeds",
      "screening_registry_and_resource_budget", "production_release"),
    status = c("verified", "verified_static_only", "implemented", "verified",
      rep("pending", 6L), "not_authorized"),
    action = c("nine archived series reproduce; report K7 offsets",
      "exact validation commit and historical tarball; no dynamic fit called",
      "post-cutoff isolation and analytical Gaussian oracle covered by generated tests",
      "AL/exAL known quantiles and draws from the pinned installed 1.1.1 reference",
      "select and hash the modern runtime, compare installed namespace and build",
      "qualify a target-preserving dynamic implementation; no static or native substitute called M0",
      "AL/exAL native lag recursion and DQLM/exDQLM forward-only filtering",
      "validate known-DGP filter and independent banks on development only",
      "deduplicate against historical sources before freeze",
      "freeze support rules and measure method-specific RAM and time",
      "no fits, forecast replay, scoring of protected data, or manuscript edits"))
  # Inspect the host default without loading its namespace into this process.
  installed <- tryCatch(as.character(utils::packageVersion("exdqlm")), error = function(e) "unavailable")
  law <- sq1300_native_sentinel(library, ct, interfaces)
  prov <- data.frame(driver_head = head, contract_sha256 = unname(tools::sha256sum(ct_path)),
    r = as.character(getRversion()), bundle = bundle, validation = validation, tarball = tarball,
    validation_head = ct$historical_validation_head, tarball_sha256 = ct$historical_tarball_sha256,
    historical_library = library,
    default_library_package = installed, default_library_used_for_fitting = FALSE,
    protected_score_computed = FALSE, model_fits_launched = 0L)
  unlink(file.path(tmp, "exdqlm"), recursive = TRUE)
  write(audited$audit, tmp, "source_replay")
  write(audited$shifts, tmp, "centering")
  write(interfaces, tmp, "interfaces")
  write(gate, tmp, "execution_gates")
  write(w$validation, tmp, "internal_validation_map")
  write(w$evaluation, tmp, "protected_key_map")
  write(geometry, tmp, "role_map")
  write(plan, tmp, "model_cell_plan")
  write(prov, tmp, "provenance")
  write(law, tmp, "response_law")
  f <- file.path(tmp, safe_names)
  write(data.frame(relative_path = safe_names, size_bytes = file.info(f)$size,
    sha256 = unname(tools::sha256sum(f))), tmp, "manifest")
  writeLines("preflight_verified_not_launch_ready", file.path(tmp, "DONE"))
  sha <- check(tmp)
  if (!dir.exists(output)) {
    stopifnot(file.rename(tmp, output))
  } else stopifnot(identical(check(output), sha))
  message("SINGLE_QDESN_T1300_PREFLIGHT_VERIFIED_NOT_LAUNCH_READY ", sha)
}
main()
