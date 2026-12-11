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
  if (!p$smoke) {
    stopifnot(Sys.info()[["nodename"]] %in% c("muscat", "muscat.be.ucsc.edu"),
      length(cpus) <= 3L)
    topology <- read.csv(text = system2("lscpu", "-p=CPU,CORE,SOCKET,ONLINE",
      stdout = TRUE), header = FALSE, comment.char = "#")
    online <- topology[topology[[4L]] == "Y", ]
    core <- setNames(paste(online[[2L]], online[[3L]], sep = ":"), online[[1L]])
    selected <- unname(core[as.character(cpus)])
    upstream_cores <- unname(core[as.character(c(4,8,12,17,20,21,23,24,25,27,28,29))])
    stopifnot(!anyNA(selected), !anyDuplicated(selected), !any(selected %in% upstream_cores))
    capacity <- function() {
      ps <- read.table(text = system2("ps", c("-eLo", "psr=,pcpu="), stdout = TRUE))
      busy <- unique(unname(core[as.character(ps[[1L]][ps[[2L]] >= 25])]))
      mem <- grep("^MemAvailable:", readLines("/proc/meminfo"), value = TRUE)
      mem <- as.numeric(strsplit(trimws(mem), "[[:space:]]+")[[1L]][[2L]])
      disk <- system2("df", c("-Pk", shQuote(dirname(root))), stdout = TRUE)
      free <- as.numeric(strsplit(trimws(tail(disk, 1L)), "[[:space:]]+")[[1L]][[4L]])
      !any(selected %in% busy) &&
        length(setdiff(unique(unname(core)), c(busy, selected, upstream_cores))) >= 8L &&
        mem >= 128 * 1024^2 && free >= 80 * 1024^2
    }
  } else capacity <- function() TRUE
  id <- app_joint_sw_read_registry()$scenario_id
  if (p$smoke) id <- "persistent_heavy_tail"
  left <- id
  app_ensure_dir(root)
  job <- file.path(root, "campaign")
  frozen <- list(head = head, upstream = upstream, predecessor = predecessor,
    mode = mode, scenarios = id)
  if (!dir.exists(job)) app_tt500_publish(job, function(tmp)
    saveRDS(frozen, file.path(tmp, "identity.rds")))
  app_tt500_packet(job, "identity.rds")
  stopifnot(identical(readRDS(file.path(job, "identity.rds")), frozen))
  message("TT500 qualification ", mode, " source=", head, " CPUs=", paste(cpus, collapse = ","))
  repeat {
    ready <- left[file.exists(file.path(upstream, left, "rhs_shortlist", "DONE"))]
    if (length(ready)) {
      if (!capacity()) {
        message("Ready shortlist(s), but core/memory/disk admission is blocked; waiting")
        Sys.sleep(120)
        next
      }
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
