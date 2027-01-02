# V156: one nested 500 + 30 development prefix, never the held-out series.
options(warn = 2, exdqlm.cpp_threads = 1L)
library(exdqlm)
source("dynamic.R")
args <- commandArgs(TRUE)
stopifnot(length(args) == 3L, args[3] %in% c("dqlm", "exdqlm"),
  getRversion() == "4.6.0",
  tools::sha256sum(args[1]) == "7ae70fe90fb9e1903e5ae365782f082d0424c0934fe10b58e070a046319e764d",
  tools::sha256sum(args[2]) == "c2fc86092be5495a8a606bf6f5cfa69aec32f8257eceadb6cd9f608cdda75e89",
  tools::sha256sum(system.file("libs/exdqlm.so", package="exdqlm")) ==
    "407ae6088750c13fa7f8fd93355b4fd557c73955d4d42376ec29fa6851d09200")
source(args[2])
db <- readRDS(args[1])
al <- args[3] == "dqlm"
b <- db$vb
p <- .5
history <- db$ys[["normal 0.5 1300"]]
stopifnot(length(history) == 1300L, b$tol == .03, b$max_iter == 300,
          b$sigmagam$structured_grid_size == 151)
# Use the actual earlier initial state, not the later 500-window prior.
model <- db$models[["1300"]]
base <- model
base$GG <- model$GG[,,1:500,drop=FALSE]
base$FF <- model$FF[,1:500,drop=FALSE]
fit_vb <- function(y, extended) {
  stopifnot(identical(y, history[1:530]), extended$source_index_start == 9701,
            all(extended$GG == model$GG[,,1:530]), all(extended$FF == model$FF[,1:530]))
  ctl <- exal_make_vb_control(max_iter=b$max_iter, tol=b$tol, verbose=FALSE, sigmagam=b$sigmagam)
  exdqlmLDVB(y=y, model=extended, df=c(.995,.99), dim.df=c(2L,4L), p0=p,
             dqlm.ind=al, verbose=FALSE, fix.sigma=FALSE, n.samp=2000L,
             tol=b$tol, vb_control=ctl)
}
set.seed(156000L + as.integer(al))
elapsed <- system.time(fit <- refit_at(c(history[1:530], NA_real_), 500L, 2L, base,
                                      fit_vb, development_start=9701L))[3]
stopifnot(isTRUE(fit$diagnostics$convergence$converged))
if (!al) stopifnot(fit$gammasig.out$factorization=="structured_qgamma_qsigma_given_gamma")
state <- unclass(fit$samp.theta)[,530,]
sigma <- as.numeric(fit$samp.sigma)
gamma <- if (al) NULL else as.numeric(fit$samp.gamma)
stopifnot(length(sigma)==2000)
ref <- issue(fit, history[1:530], 30L, 156010L)
run <- function(seed) predict_terminal(state, sigma, gamma, p, fit$model, seed)$action
action <- run(156010L)
gap <- max(abs(action-ref$action))
stopifnot(gap < 1e-9)
repeat_gap <- max(abs(action-run(156011L)))/sd(history[1:530])
cat(args[3], "seconds", elapsed, "parity", gap, "repeat_gap_sd", repeat_gap, "\n")
