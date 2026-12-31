# Run separately on the authorized data host, with a shared run directory.
publish_observation <- function(dir, key, id, block, provider) {
  stopifnot(block %in% 1:32)
  origin <- 9000L + 30L*(block-1L)
  path <- file.path(dir, sprintf("block%02d.rds", block))
  seal <- paste0(path, ".sha")
  receipt <- sha(path)
  stopifnot(identical(readLines(seal), receipt))
  result <- readRDS(path)
  stopifnot(result$binding$id == id, result$binding$origin == origin,
            result$binding$block == block, length(result$action) == 30L,
            all(is.finite(result$action)), is.finite(result$gap), result$gap <= .05)
  out <- file.path(dir, paste0("observed_",origin,".rds"))
  if (file.exists(out)) {
    validate_observation(readRDS(out), key, receipt, origin)
  } else {
    time <- origin+1:30
    obs <- list(key=key, receipt=receipt, time=time, units="shifted_original",
                y=provider(time))
    validate_observation(obs, key, receipt, origin)
    tmp <- tempfile(tmpdir=dir)
    on.exit(unlink(tmp))
    saveRDS(obs, tmp)
    stopifnot(!file.exists(out), file.rename(tmp,out))
  }
}

observer <- function(args) {
  options(warn=2)
  source("vb_worker.R")
  stopifnot(length(args)==4L)
  run <- args[1]
  digest <- args[2]
  training <- args[3]
  oracle <- args[4]
  release <- file.path(run,"release.csv")
  stopifnot(sha(release)==digest,
            sha(training)=="7ae70fe90fb9e1903e5ae365782f082d0424c0934fe10b58e070a046319e764d",
            sha(oracle)=="106b1d7d4e312a2ac33bfe2c516e28ac5812b9686eb4d8028c0086246e549b0d")
  db <- readRDS(training)
  lanes <- read.csv(release)
  stopifnot(nrow(lanes)>0, !anyDuplicated(lanes$id), all(lanes$id %in% 1:84),
            all(lanes$scope=="VB_ISSUE_ONLY"), all(lanes$last==33),
            all(lanes$key==db$rows$key[lanes$id]), all(lanes$observer==Sys.info()[["nodename"]]))
  lock <- file.path(run,"observer.lock")
  stopifnot(dir.create(lock))
  on.exit(unlink(lock, recursive=TRUE))
  providers <- new.env()
  next_block <- rep(1L,84)
  guard <- function() {
    age <- as.numeric(Sys.time()) - as.numeric(file.info(file.path(run,"heartbeat"))$mtime)
    stopifnot(sha(release)==digest, !file.exists(file.path(run,"DRAIN")),
              all(lanes$expires>as.numeric(Sys.time())), is.finite(age), age>=0, age<300)
  }
  # Replay is confined to the observer. Only completed blocks leave the process.
  values <- function(i, time) {
    guard()
    key <- as.character(i)
    if (!exists(key,providers,inherits=FALSE)) {
      r <- db$rows[i,]
      p <- as.numeric(r$level)
      n <- as.integer(r$train)
      source(oracle,local=TRUE)
      raw <- sq1300_replay(r$family,ct,gen,dgp)
      y <- (raw$mu+raw$raw)[1:9960]-shift(r$family,p)
      stopifnot(all(is.finite(y)), max(abs(y[(9001-n):9000]-
                  db$ys[[paste(r$family,p,n)]]))<1e-9)
      providers[[key]] <- y
    }
    guard()
    providers[[key]][time]
  }
  repeat {
    guard()
    waiting <- FALSE
    for (i in lanes$id) {
      dir <- file.path(run,as.character(i))
      block <- next_block[i]
      if (block>32 || file.exists(file.path(dir,"REVIEW"))) next
      waiting <- TRUE
      if (!file.exists(file.path(dir,sprintf("block%02d.rds.sha",block)))) next
      publish_observation(dir, db$rows$key[i], i, block, function(time) values(i,time))
      next_block[i] <- block+1L
    }
    if (!waiting) break
    Sys.sleep(2)
  }
}
if (sys.nframe()==0L) observer(commandArgs(TRUE))
