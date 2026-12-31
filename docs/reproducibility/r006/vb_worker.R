# One configuration, sequential forecast blocks. No outcome scoring.
sha <- function(path) unname(tools::sha256sum(path))

store_block <- function(path, obj) {
  tmp <- tempfile(tmpdir = dirname(path))
  on.exit(unlink(tmp))
  saveRDS(obj, tmp, compress = FALSE)
  stopifnot(file.size(tmp) < 2^24, !file.exists(path), file.rename(tmp, path))
  # An unsealed block after interruption requires manual reconciliation.
  seal <- paste0(path, ".sha")
  writeLines(sha(path), tmp)
  stopifnot(!file.exists(seal), file.rename(tmp, seal))
}

run_blocks <- function(dir, history, id, contract, compute, reveal, last, check) {
  n <- length(history)
  plan <- clock(n)
  stopifnot(last %in% seq_len(33), all(is.finite(history)))
  previous <- "initial"
  paths <- file.path(dir, sprintf("block%02d.rds", 1:33))
  present <- file.exists(paths)
  stopifnot(identical(present, file.exists(paste0(paths, ".sha"))),
            identical(which(present), seq_len(sum(present))), sum(present) <= last)
  for (i in seq_len(last)) {
    check()
    path <- paths[i]
    binding <- list(contract = contract, id = id, block = i, origin = plan$origin[i],
                    previous = previous, history = digest::digest(history, algo = "sha256"),
                    seed = 157000000L + 1000L * id + 10L * i)
    if (present[i]) {
      stopifnot(identical(readLines(paste0(path, ".sha")), sha(path)))
      result <- readRDS(path)
    } else {
      # The whole prefix is reconstructed from sealed previous observations.
      result <- compute(history, binding)
      result$binding <- binding
    }
    stopifnot(identical(result$binding, binding), length(result$action) == 30L,
              all(is.finite(result$action)), length(result$gap) == 1L,
              is.finite(result$gap), result$gap >= 0, result$gap <= .05)
    if (!present[i]) {
      check()
      store_block(path, result)
    }
    previous <- sha(path)
    stopifnot(identical(previous, readLines(paste0(path, ".sha"))))
    if (i < last) {
      check()
      obs <- reveal(binding$origin, previous)
      stopifnot(is.numeric(obs), is.null(dim(obs)), length(obs) == 30L, all(is.finite(obs)))
      history <- c(history, obs)
    }
  }
  invisible(previous)
}

fit_prefix <- function(y, model, p, al, budget, seed) {
  stopifnot(budget$tol == .03, budget$max_iter == 300,
            budget$sigmagam$structured_grid_size == 151)
  ctl <- exdqlm::exal_make_vb_control(max_iter = 300, tol = .03, verbose = FALSE,
                                    sigmagam = budget$sigmagam)
  set.seed(seed)
  fit <- exdqlm::exdqlmLDVB(y = y, model = model, df = c(.995,.99), dim.df = c(2L,4L),
    p0 = p, dqlm.ind = al, verbose = FALSE, fix.sigma = FALSE,
    n.samp = 2000L, tol = .03, vb_control = ctl)
  stopifnot(isTRUE(fit$diagnostics$convergence$converged),
            identical(as.numeric(y), as.numeric(fit$y)))
  if (!al) stopifnot(fit$gammasig.out$factorization == "structured_qgamma_qsigma_given_gamma")
  init <- if (al) list(theta.out = list(sm = fit$theta.out$sm),
                       vts.out = list(E.uts = fit$vts.out$E.uts),
                       sig.out = list(E.sigma = fit$sig.out$E.sigma))
  list(terminal = unclass(fit$samp.theta)[,length(y),], sigma = as.numeric(fit$samp.sigma),
       gamma = if (!al) as.numeric(fit$samp.gamma), init = init,
       convergence = fit$diagnostics$convergence)
}

worker <- function(args) {
  options(warn = 2, exdqlm.cpp_threads = 1L)
  source("dynamic.R")
  stopifnot(length(args) == 4L, getRversion() == "4.6.0",
            sha(system.file("libs/exdqlm.so", package="exdqlm")) ==
              "407ae6088750c13fa7f8fd93355b4fd557c73955d4d42376ec29fa6851d09200")
  root <- args[1]
  dir <- args[2]
  id <- as.integer(args[3])
  contract <- args[4]
  release <- file.path(dirname(dir), "release.csv")
  routes <- read.csv("data/training_match.csv")
  spec <- routes[id, ]
  check <- function() {
    stopifnot(identical(sha(release), contract), !file.exists(file.path(dirname(dir), "DRAIN")),
              file.exists(file.path(dir, "claim")))
    approved <- read.csv(release)
    permit <- approved[approved$id == id, ]
    stopifnot(nrow(permit) == 1, permit$host == Sys.info()[["nodename"]],
              permit$expires > as.numeric(Sys.time()))
    lease <- file.path(dirname(dir), "heartbeat")
    age <- as.numeric(Sys.time()) - as.numeric(file.info(lease)$mtime)
    stopifnot(is.finite(age), age >= 0, age < 300)
  }
  check()
  approvals <- read.csv(release)
  lane <- approvals[approvals$id == id, ]
  stopifnot(nrow(lane) == 1, lane$key == spec$key, lane$scope == "VB_ISSUE_ONLY",
            lane$last %in% c(1L,33L), spec$job == paste0(id, "_0.rds"))
  packet <- file.path(root,"training.rds")
  parent <- file.path(root,"out",spec$job)
  stopifnot(sha(packet) == "7ae70fe90fb9e1903e5ae365782f082d0424c0934fe10b58e070a046319e764d",
            sha(parent) == spec$sha256)
  db <- readRDS(packet)
  r <- db$rows[id, ]
  n <- as.integer(r$train)
  p <- as.numeric(r$level)
  al <- r$model == "dqlm"
  base <- db$models[[as.character(n)]]
  y <- db$ys[[paste(r$family,p,n)]]
  stopifnot(length(y) == n, r$key == spec$key, r$model %in% c("dqlm","exdqlm"))
  compute <- function(history, b) {
    model <- extend_model(base, n, length(history))
    if (b$block == 1) {
      first <- readRDS(parent)
      stopifnot(first$row$key == r$key, first$chain == 0, isTRUE(first$ok))
      state <- first[c("terminal", "sigma", "gamma", "init")]
      state$parent <- spec$sha256
    } else {
      state <- fit_prefix(history, model, p, al, db$vb, b$seed)
    }
    stopifnot(length(state$sigma) == 2000, is.null(state$gamma) == al,
              !al || !is.null(state$init))
    action <- function(seed) predict_terminal(state$terminal, state$sigma, state$gamma,
                                             p, model, seed)$action
    a <- action(b$seed + 1L)
    gap <- max(abs(a - action(b$seed + 2L))) / sd(history)
    list(action = a, gap = gap, state = state)
  }
  # Only the separate, authorized observer may supply a previously issued block.
  reveal <- function(origin, receipt) {
    path <- file.path(dir, paste0("observed_", origin, ".rds"))
    for (attempt in seq_len(300)) {
      check()
      if (file.exists(path)) break
      Sys.sleep(2)
    }
    validate_observation(readRDS(path), spec$key, receipt, origin)
  }
  identity <- digest::digest(list(spec$key, spec$sha256, sha(packet),
    sha("dynamic.R"), sha("vb_worker.R")), algo = "sha256")
  run_blocks(dir, y, id, identity, compute, reveal, lane$last, check)
}
validate_observation <- function(obs, key, receipt, origin) {
  stopifnot(identical(obs$key, key), identical(obs$receipt, receipt),
            identical(obs$time, origin + 1:30), identical(obs$units, "shifted_original"),
            is.numeric(obs$y), is.null(dim(obs$y)), length(obs$y) == 30L, all(is.finite(obs$y)))
  obs$y
}

if (sys.nframe() == 0L) worker(commandArgs(TRUE))
