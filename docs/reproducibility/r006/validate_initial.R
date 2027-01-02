# Run from the frozen training directory. Receipts arrive on stdin.
options(warn = 2)
sha <- function(f) unname(tools::sha256sum(f))
stopifnot(sha("training.rds") == "7ae70fe90fb9e1903e5ae365782f082d0424c0934fe10b58e070a046319e764d")
db <- readRDS("training.rds")
receipts <- read.csv(file("stdin"), colClasses = "character")
stopifnot(nrow(receipts) == 168, !anyDuplicated(receipts$key),
          all(receipts$permission == "NO_TEST"), nrow(db$rows) == 84)
audit <- function(i, chain) {
  row <- db$rows[i, ]
  n <- as.integer(row$train)
  p <- as.numeric(row$level)
  al <- row$model == "dqlm"
  model <- db$models[[as.character(n)]]
  y <- db$ys[[paste(row$family, p, n)]]
  common <- list(y = y, model = model, df = c(.995, .99), dim.df = c(2L, 4L),
                 dqlm.ind = al, p0 = p, fix.sigma = FALSE, verbose = FALSE)
  target <- digest::digest(common, algo = "sha256", serializeVersion = 3)
  key <- if (chain) sub("/vb$", "/mcmc", row$key) else row$key
  hashes <- strsplit(receipts$initial_receipt[match(key, receipts$key)], ";")[[1]]
  path <- sprintf("out/%d_%d.rds", i, chain)
  stopifnot(length(hashes) == if (chain) 3 else 1,
            sha(path) == hashes[max(1, chain)])
  x <- readRDS(path)
  m <- length(x$sigma)
  stopifnot(identical(x$row$key, row$key), x$chain == chain, isTRUE(x$ok),
            identical(x$target, target), x$seed == 60000000 + 10*i + chain,
            m == if (chain) 20000 else 2000,
            identical(dim(x$terminal), c(6L, m)), all(is.finite(x$terminal)),
            all(is.finite(x$sigma)), all(x$sigma > 0),
            if (al) is.null(x$gamma) else length(x$gamma) == m && all(is.finite(x$gamma)),
            nrow(x$trace) == m, length(x$index) == 2000,
            identical(dim(x$fitted), c(n, 2000L)), model$source_index_start == 11001-n,
            all(model$FF == model$FF[, 1]), all(model$GG == as.numeric(model$GG[, , 1])))
  last <- colSums(model$FF[, n] * x$terminal)
  stopifnot(max(abs(last - x$trace[, "last"])) < 1e-9,
            max(abs(last[x$index] - x$fitted[n, ])) < 1e-9,
            min(eigen(cov(t(x$terminal)), symmetric = TRUE, only.values = TRUE)$values) > 0)
  data.frame(N = n, model = row$model, method = if (chain) "mcmc" else "vb",
             seconds = as.numeric(x$seconds))
}
results <- do.call(rbind, lapply(1:84, function(i) {
  chains <- if (db$rows$model[i] == "dqlm") 0:3 else 0L
  do.call(rbind, lapply(chains, function(k) audit(i, k)))
}))
stopifnot(nrow(results) == 210, all(is.finite(results$seconds)))
print(aggregate(seconds ~ N + model + method, results,
                function(x) c(files = length(x), median = median(x), hours = sum(x)/3600)))
