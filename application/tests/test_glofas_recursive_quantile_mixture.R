script_arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)
script_path <- if (length(script_arg)) sub("^--file=", "", script_arg[[1L]]) else "application/tests/test_glofas_recursive_quantile_mixture.R"
repo_root <- normalizePath(file.path(dirname(script_path), "..", ".."), mustWork = TRUE)
source(file.path(repo_root, "application/R/00_packages.R"))
app_set_repo_root(repo_root)
source(app_path("application/R/latent_path_vb_al.R"))
source(app_path("application/R/glofas_normal_desn_part1_screening.R"))
source(app_path("application/R/glofas_normal_oracle_forecast.R"))
source(app_path("application/R/joint_qvp_qdesn.R"))
source(app_path("application/R/glofas_part1_quantile_oracle_forecast.R"))
source(app_path("application/R/glofas_external_driver_forecast.R"))
source(app_path("application/R/glofas_recursive_quantile_mixture.R"))

tau <- app_glofas_qmix_grid()
raw <- rbind(c(0, 2, 1, 3, 4, 5, 6), seq(-2, 2, length.out = 7))
contracted <- app_glofas_qmix_contract_rows(raw, tau)
stopifnot(all(apply(contracted, 1L, function(x) all(diff(x) >= -1e-12))))
u <- c(0.01, 0.50)
y <- app_glofas_qmix_inverse_rows(contracted, tau, u, "exponential_tail", 1, 10)
stopifnot(length(y) == 2L, all(is.finite(y)), y[[1L]] <= contracted[1L, 1L])

n <- 3L; m <- 2L; H <- 4L; S <- 3L; R <- 2L; K <- length(tau)
context <- list(
  state0 = rep(0, n),
  reservoir = list(W = list(diag(n) * 0.1), Win = list(matrix(0, n, m + 1L)), alpha = 0.5, act_f = "tanh"),
  meta = list(lag_center = rep(0, m), lag_scale = rep(1, m), standardize_inputs = FALSE,
    input_bound = "none", win_scale_global = 1, win_scale_bias = 1),
  compiled = list(
    static_values = matrix(0, H, m),
    future_index = matrix(c(0, 0, 1, 0, 2, 1, 3, 2), H, m, byrow = TRUE)
  ),
  history_response = seq(-1, 1, length.out = 20)
)
beta <- array(0, c(S, n + 1L, K))
beta[, 1L, ] <- rep(seq(-1, 1, length.out = K), each = S)
uniforms <- matrix(seq(0.1, 0.9, length.out = S * R * H), S * R, H)
r_fit <- app_glofas_qmix_forecast(
  context, beta, tau, R, seed = 1L, propagation_uniforms = uniforms,
  backend = "r", report_uniforms = c(0.25, 0.75)
)
cpp_fit <- app_glofas_qmix_forecast(
  context, beta, tau, R, seed = 1L, propagation_uniforms = uniforms,
  backend = "cpp", report_uniforms = c(0.25, 0.75)
)
stopifnot(
  max(abs(r_fit$generated_paths - cpp_fit$generated_paths)) < 1e-10,
  max(abs(r_fit$conditional_quantiles - cpp_fit$conditional_quantiles)) < 1e-10,
  max(abs(r_fit$canonical_quantiles - cpp_fit$canonical_quantiles)) < 1e-10,
  identical(dim(cpp_fit$generated_paths), c(H, S * R)),
  cpp_fit$particles == S * R
)
cat("test_glofas_recursive_quantile_mixture: OK\n")
