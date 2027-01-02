# Development-only adapter. No protected-data reader, scheduler or release path.
clock <- function(n) {
  stopifnot(length(n) == 1L, n %in% c(500L, 1300L))
  origin <- seq.int(9000L, 9960L, 30L)
  data.frame(first = 9001L - n, latent_first = 11001L - n,
             origin, size = n + origin - 9000L, last_target = origin + 30L)
}

# Only constant F/G are supported by the frozen V60 models.
extend_model <- function(model, n, size, development_start = NULL) {
  start <- 11001L - n
  if (!is.null(development_start)) {
    stopifnot(n == 500L, size == 530L, identical(development_start, 9701L))
    start <- development_start
  }
  stopifnot(identical(as.integer(model$source_index_start), as.integer(start)),
            model$source_index_start == start,
            identical(dim(model$FF), c(6L, as.integer(n))),
            identical(dim(model$GG), c(6L, 6L, as.integer(n))),
            all(model$FF == model$FF[, 1]),
            all(model$GG == as.numeric(model$GG[, , 1])),
            size >= n, size == as.integer(size))
  model$FF <- matrix(model$FF[, 1], 6L, size)
  model$GG <- array(model$GG[, , 1], c(6L, 6L, size))
  model
}

# Refit from the original window start. Never pass a later smoothed state.
refit_at <- function(history, n, block, model, fit, development_start = NULL) {
  plan <- clock(n)
  stopifnot(length(block) == 1L, block %in% seq_len(nrow(plan)))
  size <- plan$size[block]
  stopifnot(is.numeric(history), is.null(dim(history)), length(history) >= size)
  prefix <- history[seq_len(size)]
  stopifnot(all(is.finite(prefix)))
  fit(prefix, extend_model(model, n, size, development_start))
}

# AL has a closed form. Split by sign so the unused tail cannot overflow.
al_cdf <- function(q, p, location, sigma) {
  z <- (q - location) / sigma
  left <- z < 0
  z[left] <- p * exp((1-p) * z[left])
  z[!left] <- 1 - (1-p) * exp(-p * z[!left])
  z
}

# One fitted ensemble. Never average per-chain quantiles.
predict_terminal <- function(terminal, sigma, gamma, p, model, seed) {
  m <- length(sigma)
  al <- is.null(gamma)
  if (al) gamma <- numeric(m)
  stopifnot(length(p) == 1L, p > 0, p < 1, m > 6L,
            identical(dim(terminal), c(6L, m)), all(is.finite(terminal)),
            all(is.finite(sigma)), all(sigma > 0),
            length(gamma) == m, all(is.finite(gamma)),
            all(model$GG == as.numeric(model$GG[, , 1])),
            all(model$FF == model$FF[, 1]))
  G <- model$GG[, , 1]
  F <- model$FF[, 1]
  C <- cov(t(terminal))
  D <- exdqlm:::make_df_mat(c(.995, .99), c(2L, 4L), 6)
  state <- terminal
  set.seed(seed)
  action <- numeric(30)
  for (h in seq_len(30)) {
    P <- G %*% C %*% t(G)
    W <- D * P
    C <- P + W
    state <- G %*% state + exdqlm:::.scale_root(W) %*% matrix(rnorm(6*m), 6)
    location <- drop(crossprod(F, state))
    residual <- function(q) {
      if (al) return(mean(al_cdf(q, p, location, sigma)) - p)
      mean(vapply(seq_len(m), function(j)
        exdqlm::pexal(q, p, location[j], sigma[j], gamma[j]), numeric(1))) - p
    }
    limits <- range(location)
    action[h] <- if (diff(limits) == 0) limits[1] else
      uniroot(residual, limits, tol = 1e-10, check.conv = TRUE)$root
    stopifnot(abs(residual(action[h])) < 1e-7)
  }
  list(action = action, last_cov = C)
}
