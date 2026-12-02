# Regime-Shift exAL Diagnostic and Exact-M0 Sentinel

Date: 2026-12-02

## Purpose

This lane diagnoses why the final regime-shift structured-VB exAL fits recover
the 0.05 and 0.95 conditional quantiles less accurately than the corresponding
AL fits. It does not assume that the result is an MCMC mixing defect: no final
regime-shift MCMC chain had run when the discrepancy was observed.

The lane preserves the completed final-VB packet and asks two ordered
questions:

1. Is the structured-VB result sensitive to an optimization basin or a
   discarded beta warm-up?
2. Under the unchanged posterior target, does exact-M0 MCMC recover stable
   gamma, scale, quantile-path, and fit-score functionals from dispersed
   initial states?

Only after those questions are answered may a kernel-efficiency experiment or
target-level prior sensitivity be proposed. Neither is launched here.

## Frozen source

- Scientific branch:
  `work/joint-qdesn-all-scenario-operator-aligned-base-v1-20261129`
- Scientific HEAD:
  `aee8181eab15dcd7c87b8733a5af43550cebeb01`
- Final-VB control parent:
  `5860db0c4d64de87e8a484cb31b223774485ad73`
- Scenario: `regime_shift`
- Selected reservoir: `m1_rank01_scale06`
- Quantile grid: `0.05, 0.10, 0.25, 0.50, 0.75, 0.90, 0.95`
- Fit rows: 1,300
- Protected evaluation rows: 990
- RHS controls: `tau0 = 200000`, fixed `zeta2 = 64`
- exAL MCMC method: `M0_v_collapsed_support_logit`
- Scale support: `(0, Inf)`

The contract pins the hashes of the final manifest, compact VB packet, design,
selected specification, fit summary, and frozen twelve-chain plan. Preparation
fails closed if any identity changes. Workers receive a fit-only design with no
protected rows and no score indices.

## Diagnosis before intervention

The final-VB fit errors are:

| Model | Fit MAE | Fit RMSE | Raw crossings |
|---|---:|---:|---:|
| Independent AL | 0.086362 | 0.119074 | 6 |
| Joint AL | 0.079417 | 0.107800 | 2 |
| Independent exAL | 0.135514 | 0.171826 | 0 |
| Joint exAL | 0.135033 | 0.171321 | 0 |

The similar independent and joint exAL error profiles weaken the hypothesis
that the joint innovation prior alone is responsible. The exAL gamma means are
interior and moved away from their starts, so the current evidence also does
not support a simple frozen-gamma implementation failure.

exAL is more flexible than AL, but flexibility does not guarantee a better
finite-sample reported quantile action. The symmetric Student-t innovation DGP
does not require exAL skewness, while AL is directly aligned with quantile
check loss. A valid conclusion may therefore be that AL is better for this
scenario.

## Why retained beta freezing is excluded

If beta is fixed at `beta_star`, repeated gamma and scale draws target

`p(gamma, sigma, latent, rhs | beta_star, y)`,

not the full posterior. Retaining those draws would suppress coefficient
uncertainty and invalidate posterior score intervals. A final beta update does
not repair this because one transition does not produce an equilibrium draw
from the joint target.

The implementation permits beta freezing only inside the discarded
structured-VB optimization warm-up. D2 exact-M0 MCMC updates beta and every
other posterior block on every outer sweep. The worker records this contract;
the focused test also guards the full-sweep call path.

## D1: same-target structured-VB basin audit

The independent exAL audit fits the 0.05, 0.50, and 0.95 levels under all 18
combinations of:

- gamma start: zero, half default, or default;
- beta warm-up freeze: 0 or 50 iterations;
- at least 100 complete beta updates after warm-up.

The data, reservoir, likelihood, prior, quadrature schedule, and convergence
tolerance remain fixed. The AL fit is the common coefficient initializer, so
the intended gamma-start contrast is not overwritten by an exAL initializer.

Restart disagreement is material when either:

- maximum pairwise path RMSE exceeds 1% of the training outcome standard
  deviation; or
- the relative spread in training check loss exceeds 0.5%.

If the independent audit crosses either threshold, six full-grid joint exAL
fits repeat the gamma-start and warm-up crossing. D2 remains blocked when that
joint follow-up still shows material basin sensitivity. The thresholds are
declared in the tracked contract rather than inferred after viewing results.

## D2: exact-M0 sentinel

The sentinel is the smallest packet that separates VB bias from posterior
mixing without opening protected forecasts:

| Cell | Chains |
|---|---:|
| Independent exAL | 3 |
| Joint exAL | 3 |
| Independent AL control | 1 |
| Joint AL control | 1 |

The chain budgets are the frozen final budgets: 4,000 iterations and 1,000
burn-in for exAL; 2,000 and 500 for AL; thinning 2.

The exAL starts are deliberately separated while the target and transition
kernel remain identical:

1. exact structured-VB gamma and scale;
2. gamma zero and scale at 0.75 times the VB value;
3. gamma halfway from zero to VB and scale at 1.5 times the VB value.

Target, sampler-control, and initialization hashes are separate. Different
initialization hashes are required across the three exAL chains; target and
sampler hashes must agree within each model cell. This prevents starting values
from being mistaken for prior or support changes.

The D2 target explicitly fixes the RHS slab at `zeta2 = 64`. It does not use a
generic runner whose default would set `slab_fixed = FALSE`. AL uses the
corrected positive, unbounded inverse-gamma scale update. Every exAL chain uses
exact M0 with one collapsed gamma/scale update per complete sweep.

## Diagnostics and decision policy

D2 reports:

- rank and folded R-hat, bulk ESS, and tail ESS for gamma and sigma;
- early-versus-late standardized drift;
- the same diagnostics for training check loss, oracle fit MAE, and raw
  crossings;
- posterior-mean quantile-path distances between chains;
- target, sampler, initialization, support, method, warning, precision-repair,
  runtime, and manifest identities;
- posterior-mean raw and contract crossing counts.

Scalar gamma or sigma review is not by itself fatal. The declared review
thresholds are R-hat above 1.10 or bulk ESS below 100. Functional instability
is the important gate: rank or folded R-hat above 1.25, tail ESS below 50, or a
between-chain posterior-mean path discrepancy above 5% of the outcome standard
deviation blocks production continuation. Contract crossings must be zero. An
identical constant functional across every retained draw and chain is recorded
explicitly and is not treated as unstable merely because R-hat and ESS are
undefined for a zero-variance sequence.

Possible outcomes are:

- `D2_PASS_FULL_PLAN_READY`;
- `D2_FUNCTIONAL_PASS_SCALAR_REVIEW_FULL_PLAN_READY`;
- `D2_CHAIN_PATH_REVIEW_REQUIRED_NO_PRODUCTION`;
- `D2_FUNCTIONAL_INSTABILITY_D3_QUALIFICATION_REQUIRED`.

Even a pass does not launch the remaining four AL chains. It only establishes
that the eight sentinel artifacts are compatible with a later completion of
the frozen twelve-chain plan.

## Conditional work deliberately not launched

Repeated exact-M0 gamma/scale substeps are considered only if D2 demonstrates
that poor gamma/scale exploration propagates to quantile or score functionals.
Such a change requires a partially-collapsed ordering derivation, invariance
tests, unchanged target hashes, distinct sampler hashes, and an ESS-per-hour
comparison. It cannot be selected because it gives a favorable score.

A gamma prior centered toward the nested AL state, or an exAL-specific narrow
`tau0` sensitivity, is considered only if exact M0 mixes stably while inward
tail bias remains. That would be a new target and a new estimand, not a mixing
repair. It requires a separately frozen internal-validation rule.

## Runtime and integration boundaries

- Run only on Muscat with pinned R 4.6.0.
- Use no more than eight distinct physical cores and retain at least eight
  unallocated physical cores.
- Do not disturb PriceFM or any other active lane.
- Write artifacts only to the new ignored diagnostic cache root.
- Do not alter the frozen source runtime.
- Do not compute protected scores, complete production MCMC automatically,
  change priors, edit article assets, merge main, or publish Overleaf.
- Commit and push only the dedicated continuation branch.

The launch script runs the focused test, source/hash preflight, D1 in bounded
batches, the conditional joint follow-up when required, and D2 only after D1
authorization. It always stops before production continuation.

## Known repository-level verification boundary

`test_integrated_forecast_transition_source_guard.R` fails unchanged on the
frozen parent commit because its historical persistent-tail guard authorizes
an earlier exact nine-file delta while this continuation already contains
later additive JOINT work. This diagnostic lane does not weaken or rewrite
that historical authorization. The focused inference tests and frozen-source
checks pass; the inherited transition-guard reconciliation remains an
integration-stage task for the eventual final JOINT lane.
