#!/usr/bin/env Rscript
source("application/scripts/_joint_qdesn_mq_tt500_final_packets_bootstrap.R")
args <- commandArgs(trailingOnly = TRUE)
stopifnot(getRversion() == "4.6.0", length(args) == 5L)
mode <- match.arg(args[[1L]], c("smoke", "production"))
control_root <- normalizePath(args[[2L]], mustWork = TRUE)
module_root <- normalizePath(args[[3L]], mustWork = TRUE)
runtime_dir <- normalizePath(args[[4L]], mustWork = FALSE)
cpus <- as.integer(strsplit(args[[5L]], ",", fixed = TRUE)[[1L]])
stopifnot(startsWith(runtime_dir, paste0(getwd(), "/local_trackers/")),
  system2("git", c("check-ignore", "-q", shQuote(runtime_dir))) == 0L,
  length(cpus) > 0L, !anyNA(cpus), !anyDuplicated(cpus),
  all((cpus + 1L) %in% parallel::mcaffinity()))
git <- function(...) system2("git", c(...), stdout = TRUE)
source_head <- git("rev-parse", "HEAD")
stopifnot(identical(git("-C", shQuote(control_root), "rev-parse", "HEAD"),
  "ca8b7d3d8aedc296f5839f74eda9989a25b76203"),
  !length(git("-C", shQuote(control_root), "status", "--porcelain")))
source(file.path(control_root, "application/scripts",
  "_joint_qdesn_rnnc_all_scenario_fixed_seed_v1_bootstrap.R"))
app_rnnc_all_load_external_source(module_root, control_root)
source("application/R/joint_qdesn_mq_tt500_rnnc.R")
source("application/R/joint_qdesn_mq_tt500_rnnc_screen.R")
p <- app_tt500_policy(mode == "smoke")
if (!p$smoke) {
  stopifnot(!length(git("status", "--porcelain")),
    Sys.info()[["nodename"]] %in% c("muscat", "muscat.be.ucsc.edu"),
    length(cpus) <= 2L)
  # Do not compete with the already admitted MQ controllers or claim
  # unreserved local cores based on the existence of an output directory.
  core_table <- read.csv(text = system2("lscpu", "-p=CPU,CORE,SOCKET,ONLINE",
    stdout = TRUE), header = FALSE, comment.char = "#")
  online <- core_table[core_table[[4L]] == "Y", ]
  keys <- setNames(paste(online[[2L]], online[[3L]], sep = ":"), online[[1L]])
  slots <- unname(keys[as.character(cpus)])
  reserved <- unname(keys[as.character(c(4,8,12,17,20,21,23,24,25,27,28,29,7,9,31))])
  stopifnot(!anyNA(slots), !anyDuplicated(slots), !any(slots %in% reserved))
  admit <- function() {
    busy <- read.table(text = system2("ps", c("-eLo", "psr=,pcpu="), stdout = TRUE))
    busy <- keys[as.character(busy[[1L]][busy[[2L]] >= 25])]
    ram <- scan(text = grep("^MemAvailable:", readLines("/proc/meminfo"), value = TRUE),
      what = character(), quiet = TRUE)
    disk <- system2("df", c("-Pk", shQuote(dirname(runtime_dir))), stdout = TRUE)
    disk <- strsplit(trimws(tail(disk, 1L)), "[[:space:]]+")[[1L]]
    !any(slots %in% busy) &&
      length(setdiff(unique(unname(keys)), c(slots, busy, reserved))) >= 8L &&
      as.numeric(ram[[2L]]) >= 128 * 1024^2 && as.numeric(disk[[4L]]) >= 80 * 1024^2
  }
} else admit <- function() TRUE
registry <- app_joint_sw_read_registry()
if (p$smoke) registry <- registry[registry$scenario_id == "persistent_heavy_tail", ]
app_ensure_dir(runtime_dir)
campaign <- file.path(runtime_dir, "campaign")
identity <- list(source = source_head, control_root = control_root,
  module_root = module_root, scope = mode)
if (!dir.exists(campaign)) app_tt500_publish(campaign, function(tmp)
  saveRDS(identity, file.path(tmp, "identity.rds")))
app_tt500_packet(campaign, "identity.rds")
stopifnot(identical(readRDS(file.path(campaign, "identity.rds")), identity))
for (i in seq_len(nrow(registry))) {
  while (!admit()) {
    message("RNNC is waiting for spare physical cores and reserve; no model active")
    Sys.sleep(120)
  }
  app_tt500_rnnc_screen(runtime_dir, registry[i, ], p, control_root, cpus, source_head)
  invisible(gc())
}
message(if (p$smoke) "TT500_RNNC_SCREEN_GENERATED_PASS" else "TT500_RNNC_SELECTION_COMPLETE")
