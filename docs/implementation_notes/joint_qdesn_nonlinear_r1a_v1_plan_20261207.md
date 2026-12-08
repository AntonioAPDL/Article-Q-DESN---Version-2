# Nonlinear Reservoir-Friendly R1A and Remaining-Scenario Plan

Date: 2026-12-07

## Decision

The five completed MQ-QDESN scenarios remain frozen and unintegrated. The
next justified scientific action is the case-specific R1A architecture screen
for `nonlinear_reservoir_friendly`. The K73 study is terminal supplementary
evidence. The independent RNNC comparator may continue on its own disjoint
cores, but it does not select, initialize, or block the MQ campaign.

This lane implements and launches only nonlinear R1A. It deliberately does
not preselect an architecture, copy the Gaussian-mixture winner, use protected
evaluation rows, launch a downstream stage, update an article asset, or merge
any scenario separately. R1B, local expansion, full-origin confirmation,
reservoir-seed confirmation, RHS calibration, quantile fitting, MCMC, oracle
scoring, and the next scenario all require evidence that does not exist until
the preceding gate closes.

## Audited State

| Stream | State | Action |
|---|---|---|
| MQ-QDESN | Five of eight scenarios complete | Begin nonlinear R1A |
| RNNC | Independent fixed-seed benchmark active | Leave untouched |
| K73 | Fit and forecast-UQ replay complete | Retain; no more compute |
| Article and Overleaf | Existing authority unchanged | No modification |

The remaining MQ sequence is:

1. `nonlinear_reservoir_friendly`;
2. `laplace_bridge`;
3. `normal_bridge`;
4. one combined eight-scenario audit and integration handoff.

## Frozen Lineage

| Item | Required identity |
|---|---|
| Parent branch | `work/joint-qdesn-gaussian-mixture-final-mcmc-score-v1-20261207` |
| Parent HEAD | `fe35727f89394054878b3cedba77a8b42daf6361` |
| Parent terminal state | `GAUSSIAN_MIXTURE_FINAL_SCORE_COMPLETE_NOT_INTEGRATED` |
| Parent MCMC/oracle/score units | 12/8/8 complete, zero failed |
| Generic campaign branch | `work/joint-qdesn-all-scenario-operator-aligned-base-v1-20261129` |
| Generic campaign HEAD | `aee8181eab15dcd7c87b8733a5af43550cebeb01` |
| Successor branch | `work/joint-qdesn-nonlinear-r1a-v1-20261207` |

The successor contract pins the Gaussian final decision, three final
manifests, score summary, status file, tracked closeout, generic runtime, and
inherited numerical entry points by SHA-256. Preparation re-verifies every
manifest artifact before writing a nonlinear runtime.

## Scientific Contract

- scenario: `nonlinear_reservoir_friendly`;
- DGP/article seed: `202607209`;
- selector seed base: `202631400`;
- canonical reservoir seed: `202609250`;
- 500 washout observations;
- 1,300 development observations, split into 1,000 fit and 300 internal
  recursive-calibration observations;
- 990 protected evaluation rows excluded from all selection decisions;
- seven quantiles at 0.05, 0.10, 0.25, 0.50, 0.75, 0.90, and 0.95;
- trapezoidal finite-grid aCRPS weights summing to 0.9;
- teacher forcing between rolling origins and recursive propagation within
  each 30-step origin;
- posterior-predictive-mixture feedback;
- intercept plus every reservoir layer in the readout, with no raw input;
- identity layer-to-readout mappings and no state reduction;
- 8,192 deterministic architecture candidates, split 4,096/4,096 between
  frozen tranches A and B;
- three deterministic, development-only selector fixtures;
- exact M0 for every later exAL MCMC fit;
- direct positive-unbounded AL scale updates in later MCMC;
- scalar mixing retained as review evidence unless score or quantile
  functionals become unstable or forecasts are pathological.

The nonlinear diagnostic emphasizes lower-tail, median, and upper-tail
recovery together with recursive forecast behavior. It is diagnostic evidence,
not permission to inspect the final evaluation during selection.

## R1A Workload

R1A runs three serial stages, parallel within each stage:

1. three reusable DGP-oracle banks;
2. three matched historical-control evaluations;
3. 12,288 architecture-fixture evaluations: 4,096 tranche-A candidates by
   three selector fixtures.

Only compact metrics, warnings, timings, and manifests are retained. R1A does
not create heavy posterior objects. The historical authority is a normalized
control and cannot win merely because it already exists.

## Selection Logic

Primary selection uses the development-only recursive Gaussian screen. The
finalizer must retain fit competence, horizon-one recovery, recursive aCRPS,
median and extreme-tail recovery, numerical health, architecture diversity,
and boundary concentration.

Tranche B is permitted only when a frozen trigger fires, including inadequate
fit competence, unstable top ranks, insufficient architecture diversity, or
concentration on a searched boundary. At most one separately versioned local
expansion is allowed. Positive but small changes remain eligible for matched
confirmation; overlapping intervals neither prove equivalence nor block a
candidate.

## Downstream Gates

After R1A, continue one frozen gate at a time:

1. R1B or one local expansion, only if triggered;
2. full-origin R2 confirmation;
3. reservoir-seed R3 confirmation;
4. normal-RHS architecture and scale calibration;
5. independent AL median calibration;
6. symmetric tail qualification;
7. sealed multi-context selection;
8. four final VB cells: independent/joint by AL/exAL;
9. 12 fresh compatible MCMC chains, with corrected AL and exact-M0 exAL;
10. eight oracle shards and eight VB/MCMC score cells;
11. scenario closeout with retained runtime inventory and hashes.

The same sequence then applies to Laplace and normal. Their successor
contracts cannot be authored safely until the immediately preceding closeout
commit and artifact hashes exist.

## Capacity and Launch

Production is authorized only on Muscat with pinned R 4.6.0. The launcher:

- chooses at most 15 distinct physical cores;
- rejects a selected core when it or its sibling is already occupied;
- leaves at least eight physical cores free;
- pins every worker with `taskset`, niceness 10, and one numerical thread;
- requires at least 80 GiB free on `/data` and 128 GiB available memory;
- requires a clean, pushed, synchronized execution branch;
- refuses a partial or unverified runtime.

At the audited machine load, the reserve rule admits seven nonlinear workers.
This is preferable to forcing ten workers and reducing operational headroom
while RNNC and unrelated production remain active.

## Verification

Before launch, require:

1. focused scientific-contract tests;
2. production source and predecessor verification;
3. exact-additive source guard and mutation rejections;
4. inherited generic regression tests;
5. R parsing, Bash syntax, and `git diff --check`;
6. exact candidate cardinality, uniqueness, tranche balance, and seed mapping;
7. identity reductions and pure-DESN readout checks;
8. clean branch synchronization after push;
9. a capacity receipt written before the first worker starts.

Initial monitoring must observe the controller, selected CPU list, first
finite worker outputs, absence of failure markers, and a changing completion
count. Monitoring may report or stop on failure; it cannot alter frozen plans
or auto-promote a downstream stage.

## Final Integration Boundary

No scenario branch is merged separately. After all eight scenarios close,
build one combined packet containing the 32 MCMC model rows, companion VB
evidence, joint-independent contrasts, coherence diagnostics, historical
comparisons, and publication-ready figures. Only that audited packet may be
given to the integration coordinator. Main, article files, and Overleaf remain
unchanged until then.

## Stop Conditions

Stop before or during launch on source drift, predecessor mismatch, manifest
failure, protected-row leakage, candidate-count change, dirty Git state,
insufficient physical-core reserve, low disk or memory, non-finite worker
output, or any failed marker. Diagnose and create a versioned correction;
never edit a live frozen runtime in place.
