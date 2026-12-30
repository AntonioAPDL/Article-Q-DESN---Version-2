# From this directory: Rscript --vanilla test_dynamic.R TRAINING_RDS V50_DYNAMIC_R
options(warn = 2)
source("dynamic.R")
args <- commandArgs(TRUE)
stopifnot(length(args) == 2L, getRversion() == "4.6.0",
  tools::sha256sum(args[1]) == "7ae70fe90fb9e1903e5ae365782f082d0424c0934fe10b58e070a046319e764d",
  tools::sha256sum(args[2]) == "c2fc86092be5495a8a606bf6f5cfa69aec32f8257eceadb6cd9f608cdda75e89",
  tools::sha256sum(system.file("libs/exdqlm.so", package = "exdqlm")) ==
    "407ae6088750c13fa7f8fd93355b4fd557c73955d4d42376ec29fa6851d09200")
source(args[2])
for (p in c(.05,.1,.25,.5,.75,.9,.95)) {
  location <- c(-50,-1,0,.25,30)
  scale <- c(.01,.5,1,2,3)
  expected <- vapply(seq_along(scale), function(j)
    exdqlm::pexal(0,p,location[j],scale[j],0), numeric(1))
  stopifnot(max(abs(al_cdf(0,p,location,scale)-expected)) < 1e-12)
}
models <- readRDS(args[1])$models
reject <- function(expr) stopifnot(inherits(try(force(expr), silent = TRUE), "try-error"))

for (n in c(500L, 1300L)) {
  model <- models[[as.character(n)]]
  plan <- clock(n)
  stopifnot(identical(unlist(lapply(plan$origin, function(o) o + 1:30)), 9001:9990))
  history <- seq_len(n + 990L)
  inspect <- function(y, model) {
    stopifnot(length(y) == ncol(model$FF), length(y) == dim(model$GG)[3],
              identical(model$m0, models[[as.character(n)]]$m0))
    tail(y, 1)
  }
  for (i in 1:33) {
    k <- n + 30L*(i-1L)
    changed <- history
    changed[(k+1L):length(history)] <- NA_integer_
    stopifnot(refit_at(changed, n, i, model, inspect) == k)
    reject(refit_at(history[1:(k-1L)], n, i, model, inspect))
  }
  wrong <- model
  wrong$source_index_start <- wrong$source_index_start + 1
  reject(refit_at(history, n, 1, wrong, inspect))
  wrong <- model
  wrong$FF[1,n] <- wrong$FF[1,n] + 1
  reject(refit_at(history, n, 1, wrong, inspect))

  # Synthetic full-state fixture and its compact terminal representation.
  set.seed(n)
  m <- 36L
  theta <- array(rnorm(6*n*m), c(6L,n,m))
  y <- rnorm(n)
  s <- runif(m, .5, 1)
  for (p in c(.05, .95)) for (al in c(TRUE, FALSE)) {
    g <- if (al) NULL else rep(if (p < .5) .2 else -.2, m)
    fit <- list(y = y, samp.theta = theta, samp.sigma = s, samp.gamma = g,
                p0 = p, dqlm.ind = al, df = c(.995,.99), dim.df = c(2,4), model = model)
    ref <- issue(fit, y, 30L, 155L)
    got <- predict_terminal(theta[,n,], s, g, p, model, 155L)
    stopifnot(max(abs(ref$action - got$action)) < 1e-9,
              max(abs(ref$last_cov - got$last_cov)) < 1e-9)
  }
}
cat("66 prefix boundaries and 240 synthetic lead comparisons passed\n")
