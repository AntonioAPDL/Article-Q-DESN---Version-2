# JOINT asymmetric-Laplace-tail R1A plan

## Decision

The completed regime-shift baseline-normalization packet explicitly identifies
`asymmetric_laplace_tail` as the next scenario. The scientifically efficient
next action is therefore to reuse the frozen all-scenario funnel through R1A,
not to redesign the sampler, reopen regime-shift selection, start a dense-grid
fit, or inspect the protected asymmetric evaluation window.

This lane is additive. It preserves the generic campaign at commit
`aee8181eab15dcd7c87b8733a5af43550cebeb01` and the completed predecessor at
`d6c4088e6b5f8472ca82fb530049e158b285e07f` byte for byte.

## Frozen scientific contract

- Scenario: `asymmetric_laplace_tail` only.
- Data split: 500 washout, 1,000 internal fit, 300 internal calibration, and
  990 protected final-evaluation rows.
- Internal validation: ten teacher-forced origins overall; broad R1A uses
  origins 1, 5, and 10, with recursive 30-step forecasting within each origin.
- Forecast operator: posterior-predictive mixture with one shared generated
  response history across quantile levels per path.
- Action: K7 at `.05,.10,.25,.50,.75,.90,.95`, with the frozen trapezoidal
  finite-grid aCRPS weights.
- Readout: intercept plus all reservoir layers; no raw inputs.
- Search: the deterministic 8,192-candidate registry, split into balanced
  4,096-candidate tranches A and B.
- Primary internal criterion: origin-marginal DGP-integrated finite-grid score.
  Realized aCRPS and oracle path-recovery measures remain supporting evidence.
- The 990-row final evaluation is not loaded during R1A.

## Implemented stage

Preparation verifies the complete 234-file predecessor inventory, the source
campaign sentinel and manifests, both Git identities, and all inherited worker
bytes. It then freezes:

1. Three protected-row-free selector fixtures.
2. Three reusable DGP oracle workers.
3. Three matched historical-architecture internal controls.
4. 12,288 R1A workers (4,096 candidates times three fixtures).
5. The eight-cell Arm-B final plan as `FROZEN_NOT_LAUNCHED`.
6. A deferred independent-exAL diagnostic at tau `.70,.75,.80`.

The launcher runs oracle, matched baseline, and R1A in that order. The generic
R1A finalizer writes either the R1B or R2 plan under its predeclared trigger
rules and stops. No downstream stage is auto-launched.

## exAL risk policy

An older independent-exAL run had a localized pathology near tau `.75`. This
is not evidence that exAL should be removed. After architecture, normal-RHS,
and AL selection are frozen, the independent exAL path must receive a focused
`.70,.75,.80` functional and forecast diagnostic. Every later exAL MCMC chain
must use exact M0 (`M0_v_collapsed_support_logit`). Scalar gamma/sigma mixing
is review evidence unless score or quantile-grid functionals are unstable.

## Runtime and recovery

Execution is Muscat-only under R 4.6.0. The launcher dynamically selects at
most 15 free physical cores, never uses both siblings of one physical core,
leaves at least eight free physical cores, forces one numerical thread per
worker, and runs at nice level 10. It requires at least 80 GiB free under
`/data` and 128 GiB available memory.

Completed workers are reusable only when their artifact manifest, worker-plan
hash, and source commit all match. Infrastructure or provenance failures stop
the lane. Numerical contract disqualifications remain in the R1A denominator.

## Boundaries

This stage cannot modify active K-grid work, PriceFM, GloFAS, historical JOINT
runtime, article files, main, or Overleaf. It cannot claim a final asymmetric
winner. After R1A, inspect the frozen trigger result and implement exactly the
declared next stage in a separate reviewed continuation.
