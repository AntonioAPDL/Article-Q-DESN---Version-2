options(warn = 2)
source("dynamic.R")
source("vb_worker.R")
source("vb_observer.R")
reject <- function(expr) stopifnot(inherits(try(force(expr), silent=TRUE), "try-error"))
fresh <- function() {
  path <- tempfile()
  stopifnot(dir.create(path))
  path
}
for (n in c(500L,1300L)) {
  root <- fresh()
  id <- 7L
  calls <- integer()
  seen <- integer()
  check <- function() TRUE
  compute <- function(history, b) {
    stopifnot(identical(history, seq_len(n + 30L*(b$block-1))),
              b$origin == 9000L + 30L*(b$block-1))
    calls <<- c(calls,b$block)
    list(action=rep(mean(history),30),gap=.001)
  }
  reveal <- function(origin, receipt) {
    i <- (origin-9000L)%/%30L+1L
    f <- file.path(root,sprintf("block%02d.rds",i))
    stopifnot(sha(f)==receipt, readLines(paste0(f,".sha"))==receipt,
              readRDS(f)$binding$origin==origin)
    seen <<- c(seen,i)
    publish_observation(root, "fixture", id, i, function(time) n+time-9000L)
    packet <- readRDS(file.path(root, paste0("observed_",origin,".rds")))
    reject(validate_observation(packet, "fixture", "invalid", origin))
    reject(validate_observation(packet, "other", receipt, origin))
    reject(validate_observation(packet, "fixture", receipt, origin+30L))
    validate_observation(packet, "fixture", receipt, origin)
  }
  run <- function(last, fn=compute, obs=reveal, identity="same")
    run_blocks(root,seq_len(n),id,identity,fn,obs,last,check)
  run(1)
  stopifnot(identical(calls,1L), !length(seen))
  reject(publish_observation(root,"fixture",id,2L,function(...) stop("too early")))
  reject(run(2,identity="changed"))
  reject(run(2,obs=function(...) rep(NA_real_,30)))
  reject(run(2,fn=function(...) list(action=rep(0,30),gap=.051)))
  reject(run(2,fn=function(...) list(action=rep(0,29),gap=0)))
  seen <- integer()
  last <- run(33)
  stopifnot(identical(calls,1:33),identical(seen,1:32))
  stopifnot(identical(last,run(33,fn=function(...) stop("unexpected recompute"))))
  reject(run(33,obs=function(...) rep(0,30)))
  f <- file.path(root,"block01.rds")
  writeLines("bad",f)
  reject(run(33))
  unlink(paste0(f,".sha"))
  reject(run(33))
  unlink(f)
  reject(run(33))
}
cat("Two 33-block schedules, restart, approval extension, changed history, precision, malformed and missing receipts passed\n")
