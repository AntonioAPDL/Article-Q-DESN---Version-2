#!/usr/bin/env Rscript
source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
source("application/scripts/_joint_qdesn_functional_coverage_v1_bootstrap.R")
for (module in c("joint_qdesn_mq1300_review", "joint_qdesn_mq_tt500_preflight",
    "joint_qdesn_mq_tt500_screen", "joint_qdesn_stronger_window_quantile",
    "joint_qdesn_normal_m1_v1", "joint_qdesn_normal_t1_v1",
    "joint_qdesn_mq_tt500_qualification")) {
  source(file.path("application/R", paste0(module, ".R")))
}

main <- function() {
  args <- commandArgs(trailingOnly = TRUE)
  stopifnot(length(args) == 4L, getRversion() == "4.6.0")
  mode <- match.arg(args[[1L]], c("smoke", "watch"))
  upstream <- normalizePath(args[[2L]], mustWork = TRUE)
  root <- normalizePath(args[[3L]], mustWork = FALSE)
  cpus <- as.integer(strsplit(args[[4L]], ",", fixed = TRUE)[[1L]])
  git <- function(...) system2("git", c(...), stdout = TRUE)
  head <- git("rev-parse", "HEAD")
  predecessor <- if (mode == "smoke") "716d3a8be234c15178aa59650c2858ed2765ccf2" else
    "1fc20d3372a58ac86ee88fb881b57c10a6074068"
  stopifnot(startsWith(root, paste0(getwd(), "/local_trackers/")),
    system2("git", c("check-ignore", "-q", shQuote(root))) == 0L,
    !length(git("status", "--porcelain")), !anyNA(cpus), !anyDuplicated(cpus),
    all((cpus + 1L) %in% parallel::mcaffinity()))
  p <- app_tt500_policy(mode == "smoke")
  id <- app_joint_sw_read_registry()$scenario_id
  if (p$smoke) id <- "persistent_heavy_tail"
  left <- id
  repeat {
    ready <- left[file.exists(file.path(upstream, left, "rhs_shortlist", "DONE"))]
    if (length(ready)) {
      for (scenario in ready) {
        app_tt500q_run(root, upstream, scenario, p, cpus, head, predecessor)
        invisible(gc())
      }
      left <- setdiff(left, ready)
    }
    if (!length(left)) break
    if (p$smoke) stop("Missing generated predecessor")
    active <- system2("systemctl", c("--user", "is-active", "mq-tt500-screen-20261211"),
      stdout = TRUE, stderr = TRUE)
    if (!identical(unname(active), "active")) stop(
      "Upstream controller is not active and no sealed shortlist remains ready: ",
      paste(left, collapse = ", "))
    message(format(Sys.time(), tz = "UTC", usetz = TRUE), " waiting for ",
      length(left), " RHS shortlist(s); no model workers active")
    Sys.sleep(120)
  }
  message(if (p$smoke) "TT500_QUALIFICATION_GENERATED_PASS" else
    "TT500_DEVELOPMENT_QUALIFICATION_COMPLETE")
}
main()
