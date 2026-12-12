# Single-Quantile T1300 Release Plan

## Scope and current status

S0 is a read-only contract, source, and numerical preflight. It is on an
isolated Article branch from `ce54c280153723f97a2ad46dce33cedefbd8a505`;
it does not depend on, write to, or replace MQ-TT500, RNNC, or K73.
The primary study includes Normal, Laplace, and Gaussian-mixture
observations, seven **separately fitted** probabilities, four model families
(AL/exAL QDESN and DQLM/exDQLM), and VB and MCMC: 168 reporting cells.
The 72 cells on the three historical probabilities form the explicitly
labeled legacy subset. Neither RNNC nor joint MQ is fitted here. Do not
shrink the target grid after seeing performance.

| Role | Source rows | Rule |
| --- | --- | --- |
| Context | 7201-7700 | Filter/reservoir state initialization; no likelihood, scaling, margin, prior calibration or hyperparameter selection from these rows alone |
| Internal fit | 7701-8700 | Candidate fitting and training-only preprocessing, on fresh development series |
| Internal recursive validation | 8701-9000 | 10 origins x 30 leads; actual observations enter only when the origin moves |
| Final fit | 7701-9000 | Freeze architecture/priors, then refit on all 1,300 eligible observations |
| Protected evaluation | 9001-9990 | 33 origins x 30 leads; no parameter refitting; base origin 9000; only the analysis process accesses evaluation outcomes |
| Historical prefixes | First 300 and 500 of 990 | The 500-prefix ends at lead 20; never select a cutoff after evaluation |
| Unused | 9991-10000 | Not scored in the new study |

The matched historical realization is **previously evaluated**, but excluded
from new selection. The new study and historical TT500 differ in procedure,
not just sample size. Historical 300/500 reporting is retrospective and
criterion-specific; it is not a modern T500 control. A controlled sample-size
claim requires a separately approved modern matched T500 run.

## Audit findings

- The historical archive's nine series and source inventory were verified
  against pinned hashes and the article's v14 source ledger. The pinned
  DGP helper, 2,000-step latent warmup, deterministic initial state, known
  state law, and raw observation RNG streams reproduce all nine series
  to CSV precision. The other four probabilities are deterministic shifts
  of the same trajectories, not more scientific seeds or jointly fitted
  quantiles. The runtime stores offsets and parity summaries only, no
  protected outcomes or oracle draws. For a family and probability,
  `y_tau(t) = F' theta(t) + e(t) - H^{-1}(tau)`.
- The exact validation checkout and 1.1.1 tarball are both available.
  The local 1.1.1 reference library's compiled code and R database are
  pinned and its exported signatures agree with the tarball. It passes
  analytical AL CDF checks and centered AL/exAL quantile/inverse/sampling
  checks. The default installed 1.1.2 cannot substitute: it does not
  export the historical QDESN forecast lattice. A modern execution
  runtime still needs an explicit source/build pin and full native tests.
- Static exQDESN has a dedicated M0 mode. Historical dynamic exDQLM
  instead exposes native `collapsed_slice` for its scale/skew update.
  This is not proof it implements the same M0 target or transition. Keep
  the exact-M0 requirement for exAL; qualify the dynamic kernel for its
  latent-state target or seek an explicit scientific exception for the
  native baseline under a distinct label. No silent substitution.
- The historical oracle gives state-conditional location recovery and
  innovation-only score values. Neither is the primary history-conditional
  forecast truth. For the new known-DGP Gaussian reference, propagate the
  prior through the unobserved pre-context period, then filter the common
  observed history beginning at 7201, through each origin only. Do not
  use earlier outcomes, later outcomes, or realized states in the oracle.
  The analytical Gaussian implementation is checked against direct
  multivariate conditioning and a future-outcome mutation. No protected
  Gaussian scores are calculated during S0.

## Remaining work and release criteria

1. **Finish execution preflight.** Pin the exact modern engine, target,
   proposal controls, paired posterior identities and build. Demonstrate
   the pure DESN readout (intercept and all layers, no reduction/raw
   predictors). Known timing/calendar features, if used, must be fixed
   before selection. Confirm dynamic DQLM/exDQLM context is used only for
   forward initialization, with the same allowable history as QDESN.
   Validate corrected AL scale support and exact static/dynamic exAL
   kernels. Warm starts initialize, never change the prior or support.
2. **Qualify the forecast operators and oracle on generated fixtures.**
   For each QDESN fit, keep paired coefficient, scale and shape draws
   fixed along a path. Draw unknown lag responses from native AL/exAL,
   integrate the response mixture, then extract the target probability.
   Keep the canonical action distinct from conditional-quantile actions
   by posterior draw. For DQLM/exDQLM, use a forward filtered state with
   native parameter/state uncertainty, never a smoother or latent DGP
   state inside the fitted model. Check first-horizon parity, row keys,
   forecast immutability to later outcomes, and fixed-parameter behavior
   across origins. For Laplace and mixture truth, use an observed-history
   state filter with forward simulation, reproduce the Gaussian limit,
   and predeclare independent-bank precision and filtering checks on
   development. If a family fails oracle certification, report realized
   loss and hits; mark oracle-dependent metrics unavailable. Do not use
   future truth as a surrogate.
3. **Freeze independent development inputs and screen.** Check fresh
   development and qualification seed identities against the historical
   ledger; exclude the article realization. Use the MQ fit-first approach:
   broad Gaussian ridge, Normal RHS/tau0 and slab, median AL, both tails,
   then all seven levels on independent qualification contexts. Choose
   one architecture per DGP family and freeze aggregation/tie-breaking
   before running. Check each target level's response location and scaler
   when transferring warm starts; an intercept shift alone is valid only
   if the feature basis and scales match exactly. Tune the dynamic
   baselines' discount and prior parameters on their own development
   jobs with comparable geometry and scoring, without giving them DGP
   states. Benchmark width and compute for this one-quantile backend
   rather than inheriting the joint K-times-width limit.
4. **Use one cheap generated release check, not a second science pilot.**
   Verify a restart and protected-data isolation in production format,
   and record per-engine RAM/latency before fixing the production budget.
   Once approved, run family-level development in parallel where capacity
   permits; advance only completed families to fit-only VB and compatible
   MCMC. Scalar mixing is review evidence unless fit, forecast or target
   functionals are unreliable. No ad hoc draw trimming, prior changes,
   or silent reuse of old fitted models. Keep the shared host reserve.
5. **Close the score packet once.** Report realized check loss and skill
   against the fixed empirical training quantile, by probability and
   lead; expected risk, regret and gap closure only with a verified
   oracle and positive reference gap. Keep 95% pointwise fit recovery
   (latent-state reference) separate from forecast true-quantile coverage
   (history-conditional oracle). Save posterior check-loss draw summaries,
   tail misses, widths and rolling 1/3/5-origin summaries. Observed hits
   use `I(y <= q)` with ties recorded; this is not 95% band coverage.
   Keep point skill and posterior score intervals separate. Do not
   pool shifted responses into an aCRPS or claim simultaneous coverage.
   Reuse archived evidence for legacy comparison only where the keys and
   estimands match. Prospective recalibration with a separate calibration
   and evaluation set is supplementary, not part of this release.

## Reproduce the completed preflight

From a clean worktree with R 4.6.0 on one CPU:

```bash
mkdir -p local_trackers/single_qdesn_1300_preflight
Rscript --vanilla application/tests/test_single_qdesn_1300_preflight_v1.R
Rscript --vanilla application/scripts/run_single_qdesn_1300_preflight_v1.R \
  "$SOURCE_BUNDLE" "$VALIDATION_WORKTREE" "$HISTORICAL_TARBALL" \
  "$HISTORICAL_R_LIBRARY" "$PWD/local_trackers/single_qdesn_1300_preflight/verified"
```

The positional inputs are the frozen full DGP bundle, exact historical
validation checkout, pinned 1.1.1 tarball, and existing read-only library
directory containing its `exdqlm` subdirectory. The output manifest
verifies on repeat; a changed source, mismatched pin, modified file or
attempt to release through this driver fails closed. No native model
fit, protected forecast scoring, main integration, or Overleaf update is
part of the preflight.
