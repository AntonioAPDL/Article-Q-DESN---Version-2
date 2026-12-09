// [[Rcpp::plugins(cpp14)]]
// [[Rcpp::depends(RcppArmadillo)]]

#include <RcppArmadillo.h>
#include <algorithm>
#include <cmath>
#include <vector>

namespace {

arma::vec pava(const arma::vec& x) {
  const arma::uword n = x.n_elem;
  std::vector<double> value(n), weight(n, 1.0);
  std::vector<arma::uword> start(n), finish(n);
  arma::uword blocks = 0;
  for (arma::uword i = 0; i < n; ++i) {
    value[blocks] = x[i]; start[blocks] = i; finish[blocks] = i;
    weight[blocks] = 1.0; ++blocks;
    while (blocks > 1 && value[blocks - 2] > value[blocks - 1]) {
      const double total = weight[blocks - 2] + weight[blocks - 1];
      value[blocks - 2] = (weight[blocks - 2] * value[blocks - 2] +
        weight[blocks - 1] * value[blocks - 1]) / total;
      weight[blocks - 2] = total;
      finish[blocks - 2] = finish[blocks - 1];
      --blocks;
    }
  }
  arma::vec out(n);
  for (arma::uword b = 0; b < blocks; ++b) {
    for (arma::uword i = start[b]; i <= finish[b]; ++i) out[i] = value[b];
  }
  return out;
}

double inverse_one(
    const arma::rowvec& q, const arma::vec& tau, double u,
    const std::string& tail_rule, double response_scale,
    double cap_multiplier, int& tail_cap_count) {
  const arma::uword K = tau.n_elem;
  const double eps = 1e-10;
  u = std::min(std::max(u, eps), 1.0 - eps);
  if (u <= tau[0]) {
    if (tail_rule == "endpoint_clamp") return q[0];
    double slope = std::max((q[1] - q[0]) / std::log(tau[1] / tau[0]), 0.0);
    const double cap = response_scale * cap_multiplier;
    if (slope > cap) { slope = cap; ++tail_cap_count; }
    return q[0] + slope * std::log(u / tau[0]);
  }
  if (u >= tau[K - 1]) {
    if (tail_rule == "endpoint_clamp") return q[K - 1];
    double slope = std::max((q[K - 1] - q[K - 2]) /
      std::log((1.0 - tau[K - 2]) / (1.0 - tau[K - 1])), 0.0);
    const double cap = response_scale * cap_multiplier;
    if (slope > cap) { slope = cap; ++tail_cap_count; }
    return q[K - 1] - slope * std::log((1.0 - u) / (1.0 - tau[K - 1]));
  }
  arma::uword lo = 0;
  while (lo + 1 < K && u > tau[lo + 1]) ++lo;
  const double w = (u - tau[lo]) / (tau[lo + 1] - tau[lo]);
  return q[lo] + w * (q[lo + 1] - q[lo]);
}

arma::mat activate(const arma::mat& x, const std::string& activation) {
  if (activation == "tanh") return arma::tanh(x);
  if (activation == "identity") return x;
  Rcpp::stop("unsupported qmix reservoir activation");
  return x;
}

}  // namespace

// Shared-grid recursive response particles for one D=1 GloFAS component.
// beta_draws has dimensions posterior_draws x (states + 1) x quantiles.
// [[Rcpp::export]]
Rcpp::List glofas_d1_recursive_qmix_cpp(
    const arma::mat& W,
    const arma::mat& Win,
    const arma::vec& state0,
    const arma::mat& static_values,
    const arma::imat& future_index,
    const arma::cube& beta_draws,
    const arma::mat& propagation_uniforms,
    const arma::vec& tau,
    const int inner_paths_per_draw,
    const arma::vec& lag_center,
    const arma::vec& lag_scale,
    const bool standardize_inputs,
    const std::string input_bound,
    const double win_scale_global,
    const double win_scale_bias,
    const double alpha,
    const std::string activation,
    const std::string tail_rule,
    const double response_scale,
    const double cap_multiplier) {
  const arma::uword H = static_values.n_rows;
  const arma::uword m = static_values.n_cols;
  const arma::uword n = state0.n_elem;
  const arma::uword S = beta_draws.n_rows;
  const arma::uword K = beta_draws.n_slices;
  const arma::uword R = static_cast<arma::uword>(inner_paths_per_draw);
  const arma::uword M = S * R;
  if (!H || !n || S < 2 || R < 2 || K != tau.n_elem || K < 3) {
    Rcpp::stop("qmix horizon, state, draw, path, or quantile dimensions are invalid");
  }
  if (W.n_rows != n || W.n_cols != n || Win.n_rows != n || Win.n_cols != m + 1 ||
      beta_draws.n_cols != n + 1 || future_index.n_rows != H || future_index.n_cols != m ||
      propagation_uniforms.n_rows != M || propagation_uniforms.n_cols != H ||
      lag_center.n_elem != m || lag_scale.n_elem != m) {
    Rcpp::stop("qmix array dimensions do not align");
  }
  if (!(tail_rule == "endpoint_clamp" || tail_rule == "exponential_tail")) {
    Rcpp::stop("unsupported qmix tail rule");
  }
  if (!std::isfinite(alpha) || alpha <= 0.0 || alpha > 1.0 ||
      !std::isfinite(response_scale) || response_scale <= 0.0 ||
      !std::isfinite(cap_multiplier) || cap_multiplier <= 0.0) {
    Rcpp::stop("qmix scalar controls are invalid");
  }
  for (arma::uword k = 1; k < K; ++k) {
    if (!(tau[k] > tau[k - 1] && tau[k] < 1.0)) Rcpp::stop("qmix tau is not increasing");
  }

  arma::sp_mat W_sparse(W);
  arma::sp_mat Win_sparse(Win);
  arma::mat states = arma::repmat(state0, 1, M);
  arma::mat generated(H, M, arma::fill::zeros);
  arma::cube conditional(H, M, K, arma::fill::zeros);
  arma::mat input_sum(H, m, arma::fill::zeros);
  long long raw_crossing_rows = 0;
  long long adjusted_values = 0;
  long long tail_cap_count = 0;
  long long state_count = 0;
  long long saturation_count = 0;
  double state_max_abs = 0.0;

  for (arma::uword h = 0; h < H; ++h) {
    arma::mat rows = arma::repmat(static_values.row(h).t(), 1, M);
    for (arma::uword j = 0; j < m; ++j) {
      const int idx = future_index(h, j);
      if (idx > 0) {
        if (idx > static_cast<int>(h)) Rcpp::stop("qmix future index is non-causal");
        rows.row(j) = generated.row(static_cast<arma::uword>(idx - 1));
      }
    }
    input_sum.row(h) = arma::mean(rows, 1).t();
    if (standardize_inputs) {
      for (arma::uword j = 0; j < m; ++j) {
        if (!std::isfinite(lag_scale[j]) || lag_scale[j] <= 0.0) {
          Rcpp::stop("qmix input scale must be finite and positive");
        }
        rows.row(j) = (rows.row(j) - lag_center[j]) / lag_scale[j];
      }
    }
    if (input_bound == "tanh") rows = arma::tanh(rows);
    else if (!(input_bound.empty() || input_bound == "none")) {
      Rcpp::stop("unsupported qmix input bound");
    }
    arma::mat input(m + 1, M, arma::fill::ones);
    input.row(0).fill(win_scale_bias);
    if (m) input.rows(1, m) = win_scale_global * rows;
    states = (1.0 - alpha) * states + alpha * activate(
      W_sparse * states + Win_sparse * input, activation
    );
    state_count += static_cast<long long>(states.n_elem);
    saturation_count += static_cast<long long>(arma::accu(arma::abs(states) > 0.99));
    state_max_abs = std::max(state_max_abs, arma::abs(states).max());

    arma::mat q(M, K, arma::fill::zeros);
    for (arma::uword i = 0; i < M; ++i) {
      const arma::uword s = i / R;
      for (arma::uword k = 0; k < K; ++k) {
        double value = beta_draws(s, 0, k);
        for (arma::uword j = 0; j < n; ++j) value += states(j, i) * beta_draws(s, j + 1, k);
        q(i, k) = value;
      }
      bool crossed = false;
      for (arma::uword k = 1; k < K; ++k) if (q(i, k) < q(i, k - 1) - 1e-12) crossed = true;
      if (crossed) {
        ++raw_crossing_rows;
        const arma::rowvec before = q.row(i);
        q.row(i) = pava(q.row(i).t()).t();
        adjusted_values += static_cast<long long>(arma::accu(arma::abs(q.row(i) - before) > 1e-12));
      }
      int particle_caps = 0;
      generated(h, i) = inverse_one(
        q.row(i), tau, propagation_uniforms(i, h), tail_rule,
        response_scale, cap_multiplier, particle_caps
      );
      tail_cap_count += particle_caps;
    }
    for (arma::uword k = 0; k < K; ++k) conditional.slice(k).row(h) = q.col(k).t();
  }
  return Rcpp::List::create(
    Rcpp::_ ["generated_paths"] = generated,
    Rcpp::_ ["conditional_quantiles"] = conditional,
    Rcpp::_ ["input_mean"] = input_sum,
    Rcpp::_ ["diagnostics"] = Rcpp::DataFrame::create(
      Rcpp::_ ["posterior_draws"] = static_cast<int>(S),
      Rcpp::_ ["inner_paths_per_draw"] = static_cast<int>(R),
      Rcpp::_ ["particles"] = static_cast<int>(M),
      Rcpp::_ ["raw_crossing_rows"] = static_cast<double>(raw_crossing_rows),
      Rcpp::_ ["adjusted_quantile_values"] = static_cast<double>(adjusted_values),
      Rcpp::_ ["tail_cap_count"] = static_cast<double>(tail_cap_count),
      Rcpp::_ ["state_saturation_fraction"] = static_cast<double>(saturation_count) /
        std::max(static_cast<double>(state_count), 1.0),
      Rcpp::_ ["state_max_abs"] = state_max_abs,
      Rcpp::_ ["finite"] = true
    ),
    Rcpp::_ ["backend"] = "cpp_d1_recursive_quantile_mixture_sparse"
  );
}
