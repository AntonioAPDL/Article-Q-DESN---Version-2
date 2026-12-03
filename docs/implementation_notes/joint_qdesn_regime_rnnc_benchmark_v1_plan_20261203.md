# Regime-Shift RNNC Benchmark V1

## Decision

Implement one isolated benchmark of the recurrent neural network copula (RNNC)
against the frozen seven-level regime-shift MQ-DESN task. The benchmark is a
scientific comparator, not a replacement campaign and not an article update.

The primary RNNC implementation is the native one-layer recurrent architecture
described by Klein, Smith and Nott and reconstructed independently in the pinned
`AntonioAPDL/esn` source. A matched-feature readout is allowed only as a
one-step diagnostic. It cannot choose the native RNNC or support a recursive
forecast claim without a separately verified state-continuation adapter.

## Why this is the optimal next experiment

The current MQ-DESN work asks whether a joint finite-quantile action remains
competitive under recursive multi-horizon forecasting. RNNC is a useful
competitor because it supplies a coherent predictive distribution through a
Gaussian copula transformation rather than fitting each reported quantile
directly. It is therefore scientifically relevant, but its architecture,
margin, prior and forecast distribution differ from MQ-DESN. The experiment
must preserve the common data chronology and score while reporting those model
differences explicitly.

The supplied `run_rnnc_readout.R` is not sufficient for this task. It consumes
static supplied features and evaluates one-step predictions. The regime task
requires a training-only marginal, causal state replay, recursive 30-step paths,
teacher forcing only between origins, reservoir-ensemble pooling, and a final
test gate. Those components are implemented in the dedicated benchmark module.

## Frozen evidence

### MQ-DESN regime authority

- Branch: `work/joint-qdesn-regime-final-mcmc-score-v1-20261202`
- Commit: `a5f8d76c96e88a449a689531c2e8213bcc0ebd78`
- Scenario: `regime_shift`
- Grid: `0.05, 0.10, 0.25, 0.50, 0.75, 0.90, 0.95`
- Score weights: `0.025, 0.100, 0.200, 0.250, 0.200, 0.100, 0.025`
- Context: 500 rows
- Development: 1,300 rows
- Final evaluation: 990 rows, 33 origins by 30 recursive horizons

### Unprotected selector evidence

- Branch: `work/joint-qdesn-all-scenario-operator-aligned-base-v1-20261129`
- Commit: `aee8181eab15dcd7c87b8733a5af43550cebeb01`
- Five S1 fixtures, each containing only 500 context rows, 1,000 internal-fit
  rows and 300 internal-calibration rows
- Five matched 32,768-path DGP oracle banks
- No protected final-evaluation row is persisted in any S1 fixture

### RNNC source

- Repository: `AntonioAPDL/esn`
- Branch: `feature/copula-mqdesn-comparison-20261130`
- Commit: `49bef91ab4a3edf58e37e17de02f9f964b5bfa0a`
- Status: independent R reconstruction, not a verified port of the final
  authors' MATLAB release

Every required external file, selector fixture, oracle, final design and final
reference packet is guarded by SHA-256 in tracked manifests.

## Model contract

For training responses only, estimate an unbounded Gaussian KDE margin
`F0`. Transform responses to `z_t = Phi^-1(F0(y_t))`. A one-layer reservoir
uses lagged normal scores and evolves as

```
h_t = (1-alpha) h_(t-1) + alpha tanh(W h_(t-1) + U [1, z_(t-lags)]).
```

The readout excludes an intercept and uses `b_t = (h_t, h_t^2)`. With prior
variance `lambda`,

```
beta | lambda ~ N(0, lambda I)
s_t = (1 + lambda b_t' b_t)^(-1/2)
z_t | beta, lambda, h_t ~ N(s_t b_t' beta, s_t^2).
```

The default `lambda` prior is Weibull with shape 0.5 and scale 2.5. Beta is
collapsed while sampling log lambda by one-dimensional slice sampling, then
beta draws are recovered from their exact Gaussian conditional.

The first 500 observations initialize reservoir state only. They are excluded
from both `F0` and the readout likelihood. Selection fits `F0` and the readout
to the next 1,000 observations. Final evaluation refits them to all 1,300
development observations after selection is frozen.

## Forecast policies

The primary policy is the paper-aligned parameter-mean plug-in simulator:

- freeze the posterior means of lambda and beta for the whole recursive path;
- draw a new latent innovation at each horizon;
- feed the resulting simulated latent score back into the next reservoir input;
- pool equal numbers of paths from all reservoir members;
- extract quantiles from the pooled empirical mixture.

The secondary policy draws one paired `(lambda, beta)` value per path and keeps
that pair fixed for every horizon. It measures posterior-parameter sensitivity
without changing the primary decision.

Type-1 empirical quantiles are primary because they are the generalized inverse
of the finite empirical mixture. Type-8 interpolation is reported as a numerical
sensitivity. Reservoir quantiles are never averaged; paths are pooled first.

At each origin, all 30 horizons are recursive and cannot use future observed
responses. Once that block closes, its 30 observed outcomes update each member's
state before the next origin. Coefficients, margin and reservoir weights remain
fixed across origins.

## Selection and final-test separation

### Stage A: native anchors

Evaluate four native RNNC anchors on each of the five S1 replicates. Each worker
fits 10 reservoir members and uses 20 paths per member and origin. The anchors
cover the paper-style width, matched readout-feature budget, matched state
budget and a native single-layer scale transfer from the MQ winner.

Primary selection criterion: mean S1 DGP-integrated finite-grid aCRPS for the
parameter-mean/type-1 action. Candidate actions must be finite and monotone.
Fit RMSE, realized aCRPS, oracle-quantile RMSE, lambda diagnostics and type-8 and
integrated sensitivities remain visible.

### Stage B: bounded expansion

Expansion is not automatic tuning. It runs exactly once only when every native
anchor is more than 25 percent worse than the frozen unprotected MQ validation
reference score `0.437355917717022`. The 12 expansion configurations are frozen
before any RNNC score is computed. There is no second expansion.

### Stage C: final evaluation

Only a verified selection receipt can record the final source paths. Refit the
selected RNNC with all 1,300 development observations using 100 reservoir
members. Ten workers fit ten members each. Each member contributes 20 paths per
origin, yielding 2,000 pooled paths for each of 990 evaluation cases.

The final packet reports both forecast policies and both quantile conventions,
one-step fit diagnostics, finite-grid DGP-integrated aCRPS, realized aCRPS,
oracle-quantile RMSE and raw crossings. The primary RNNC action is compared with
the four frozen MCMC MQ-DESN rows. It is review evidence only.

## Interpretation boundaries

- This is a fair task comparison, not a claim that RNNC and MQ-DESN have the
  same architecture or prior.
- The RNNC source is an independent reconstruction and cannot be called an
  exact reproduction of the published software.
- Intervals across five S1 replicates describe replicate variability; overlap
  does not establish formal predictive equivalence.
- Posterior-integrated paths are a sensitivity, not a replacement for the
  paper-aligned plug-in action.
- Final test performance cannot trigger another architecture search.
- No output in this lane automatically changes article authority.

## Reproducibility and failure policy

- Pinned R: 4.6.0
- Command-line Git only
- Dedicated branch and worktree
- Exact source commits and byte hashes
- Deterministic namespaces for fixtures, reservoirs, posterior samplers and
  predictive paths
- Immutable plans with SHA-256 receipts
- Per-worker artifact manifests and `DONE` markers written last
- Final manifest over all decision-bearing artifacts
- Distinct physical-core affinity and single-thread numerical libraries
- At least six physical cores, 100 GiB disk and 96 GiB RAM reserved; the
  six-core reserve records the user-authorized five-core launch on 2026-12-03
- Any source, split, plan, hash, dimensional or chronology mismatch fails closed

## Execution order

1. Run focused tests with the pinned RNNC source checkout.
2. Prepare the selection runtime without a final-source argument.
3. Run and finalize 20 anchor workers.
4. Run the single 60-worker expansion only if the frozen trigger fires.
5. Review and freeze the S1 selection receipt.
6. In a separate command, record and verify final inputs.
7. Run ten final ensemble shards and the finalizer.
8. Audit the review-only packet before deciding whether RNNC belongs in the
   article comparison.

Selection and final launchers refuse dirty, unpushed or unsynchronized control
branches and refuse occupied physical cores. If the capacity gate is closed,
the scientifically correct action is to wait; no active campaign is preempted.
