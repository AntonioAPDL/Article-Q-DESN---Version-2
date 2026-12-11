#!/usr/bin/env Rscript
source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
source("application/scripts/_joint_qdesn_functional_coverage_v1_bootstrap.R")
for (file in c("joint_qdesn_mq1300_review.R", "joint_qdesn_mq_tt500_preflight.R",
    "joint_qdesn_normal_rhs_frontier_v1.R", "joint_qdesn_mq_tt500_screen.R")) {
  source(file.path("application/R", file))
}
main <- function() {
  args <- commandArgs(trailingOnly = TRUE)
  stopifnot(getRversion() == "4.6.0", length(args) == 3L)
  mode <- match.arg(args[[1L]], c("smoke", "production"))
  root <- normalizePath(args[[2L]], mustWork = FALSE)
  cpus <- as.integer(strsplit(args[[3L]], ",", fixed = TRUE)[[1L]])
  stopifnot(length(cpus) > 0L, !anyNA(cpus), !anyDuplicated(cpus),
    all((cpus + 1L) %in% parallel::mcaffinity()))
  head <- system2("git", c("rev-parse", "HEAD"), stdout = TRUE)
  stopifnot(length(head) == 1L, !length(system2("git",
    c("status", "--porcelain", "--untracked-files=normal"), stdout = TRUE)))
  ign <- system2("git", c("check-ignore", "-q", shQuote(root)))
  stopifnot(identical(ign, 0L), startsWith(root, paste0(normalizePath(getwd()), "/local_trackers/")))
  p <- app_tt500_policy(mode == "smoke")
  expected <- data.frame(scope = mode, source_head = head, role = "development_only")
  pin <- file.path(root, "campaign")
  if (!dir.exists(pin)) app_tt500_publish(pin, function(tmp)
    app_write_csv(expected, file.path(tmp, "identity.csv")))
  app_tt500_packet(pin, "identity.csv")
  stopifnot(identical(app_joint_review_read(file.path(pin, "identity.csv")), expected))
  cases <- app_joint_aoa_read_scenarios()
  ids <- c("persistent_heavy_tail", setdiff(cases$scenario_id, "persistent_heavy_tail"))
  if (p$smoke) ids <- ids[[1L]]
  message("scope=", mode, " source=", head, " requested_cpus=", paste(cpus, collapse = ","))
  if (!p$smoke) {
    # Verify the first real ridge receipt before staging the other cases.
    for (id in ids) {
      ctx <- app_tt500_context(root, id, p)
      app_tt500_screen(root, id, ctx, p, cpus, head, initial_batch = TRUE)
      rm(ctx)
      invisible(gc())
    }
  }
  failures <- character()
  for (id in ids) {
    # One scenario at a time saturates the same local pool while keeping a
    # single three-bank cache; no global MCMC or score barriers.
    ctx <- app_tt500_context(root, id, p)
    complete <- tryCatch({
      app_tt500_screen(root, id, ctx, p, cpus, head)
      TRUE
    }, error = function(e) {
      reason <- conditionMessage(e)
      if (!startsWith(reason, "No fit-capable RHS profile;")) stop(e)
      message(reason)
      FALSE
    })
    if (!complete) failures <- c(failures, id)
    rm(ctx)
    invisible(gc())
  }
  if (length(failures)) stop("Scenarios needing development review: ", paste(failures, collapse = ", "))
  message(if (p$smoke) "TT500_GENERATED_WIRING_PASS" else "TT500_DEVELOPMENT_RHS_SHORTLISTS_COMPLETE")
}
main()
