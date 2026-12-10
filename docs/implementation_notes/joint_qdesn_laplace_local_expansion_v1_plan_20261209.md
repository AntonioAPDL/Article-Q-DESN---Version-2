# JOINT Laplace Bridge local-expansion plan

## Decision

The Laplace Bridge R1A and R1B normal-ridge architecture screen is complete and
failure-free: 24,576 candidate-fixture evaluations cover 8,192 unique
architectures on the same three internal selector fixtures. No protected final
evaluation row was opened.

The combined screen contains 219 fit-capable candidates, 70 of which improve the
matched internal baseline. All top 64 candidates are stable across the three
fixtures. Among the top 32, 22 touch at least one declared search boundary, a
fraction of 0.6875 versus the predeclared 0.25 trigger. Boundary contacts are
concentrated at upper leakage (13 candidates), minimum response lag (10),
minimum input scale (4), maximum radius (3), minimum retained-state budget (2),
and isolated depth or lower-leakage endpoints. Counts overlap.

The best combined candidate reduces training location MAE by 59.62%, one-step
location MAE by 60.07%, recursive location MAE by 1.60%, and internal
DGP-integrated aCRPS by 0.78% relative to the named-control baseline. This is a
promising fit-capable frontier, but the predictive gain is too small to skip the
planned stability sequence.

Exactly one deterministic local expansion is authorized. It resolves the
measured Laplace boundary pressure before R2. It does not authorize a second
expansion, protected evaluation, R2 execution, RHS selection, quantile fitting,
article changes, integration, or publication.

## Frozen authority

- Scenario: `laplace_bridge` only.
- Frozen scientific branch: `work/joint-qdesn-laplace-r1a-v1-20261209`.
- Frozen scientific commit: `613b0c0bccbc60878a2f15863ca6e34ae240bb85`.
- Frozen R1B closeout parent: `3fd9f3b26374f6e8052e1f6fbadf994f2ba6b84f`.
- Control branch:
  `work/joint-qdesn-laplace-local-expansion-v1-20261209`.
- Data split: 500 washout, 1,000 internal fit, 300 internal calibration, and
  990 protected final-evaluation rows.
- Selector origins: internal origins 1, 5, and 10, with teacher forcing between
  origins and recursive 30-step forecasting within each origin.
- Forecast operator: Gaussian posterior-predictive mixture with one shared
  generated response history across quantile levels within each recursive path.
- Readout: intercept plus all reservoir layers, identity inter-layer mappings,
  no state reduction, and no raw-input bypass.
- Primary selector: matched-fixture mean
  `origin_marginal_dgp_integrated_acrps` under the frozen K7 functional.

The execution contract pins the R1B worker plan, final manifest, decisions,
combined scores, and aggregate by SHA-256. Local workers execute only from the
frozen scientific worktree. The additive control branch cannot replace or
modify the scorer.

## Local design

The experiment takes the 32 highest-ranked fit-capable,
joint-backend-eligible, fixture-stable candidates. It creates 32 deterministic
previously unseen perturbations per anchor, yielding 1,024 candidates and 3,072
candidate-fixture workers.

Depth and reservoir seed remain anchored. Deterministic Halton perturbations
vary only frontier-relevant dimensions:

- nearby joint-eligible retained-state budgets from 8 through 84;
- response lags from 1 through 24 with dense short-memory resolution;
- input scales from 0.0005 through 3, including refinement below the former
  0.003 endpoint;
- two-sided leakage support from 0.0005 through the strict-subunit endpoint
  0.9999, with dense resolution near the observed upper boundary;
- radii from the frozen positive lower support 0.01 through explicit 1.20
  controls, without expanding beyond the user-approved maximum; and
- recurrent and input sparsity over positive support through one.

Each anchor receives at least one leakage-0.0005 and one leakage-0.9999
proposal. This guarantees resolution at both observed leakage endpoints while
allocating most proposals through deterministic local perturbations. Generation
rejects every signature already present in the 8,192-candidate broad registry
and every within-expansion duplicate. All retained candidates obey the joint
backend state ceiling.

The expansion does not increase `rho` above 1.20. Three top candidates touching
that ceiling are useful diagnostics, but the scientific support was deliberately
capped and should not be changed opportunistically.

## Gates and stopping rule

Preparation must:

1. verify every frozen R1B hash and manifest;
2. reproduce the R1B decision that one expansion is required;
3. create exactly 1,024 unique candidates and 3,072 balanced workers;
4. verify all local candidates are unseen, joint eligible, and inside support;
5. prove no fixture path references final, evaluation, or Arm-B data; and
6. freeze the local plan before any worker runs.

Worker reuse requires the exact scientific commit and local-plan hash.
Contract-disqualified numerical outcomes remain in the denominator.
Infrastructure, identity, schema, or provenance failures stop the lane.

After all 3,072 workers complete, the finalizer combines the 8,192 broad
candidates with 1,024 local candidates and reapplies the original fit-first
rules. It then freezes, but does not launch, an R2 frontier containing the
historical authority plus at most 1,023 ranked eligible candidates. A second
local architecture expansion is prohibited even if the selected frontier still
contains endpoint candidates.

## Runtime policy

Execution is Muscat-only under pinned R 4.6.0. The launcher accepts 1-12
distinct physical cores, runs one numerical thread per worker at nice level 10,
and preserves at least eight physical cores after accounting for other active
work. It requires at least 80 GiB free on `/data` and 128 GiB available memory.
RNNC, K-grid, article, Overleaf, and other scenario lanes are independent and
cannot be stopped or modified by this lane.

## Verification and launch sequence

1. Parse all new R entry points and run shell syntax checks.
2. Run the focused contract test against the frozen production runtime.
3. Run the exact additive source guard and its mutation tests.
4. Re-run Laplace R1A and R1B focused tests and source guards in their own
   frozen worktrees where exact-surface rules require it.
5. Run `git diff --check`, support/cardinality audits, protected-path checks,
   and production preflight.
6. Commit and push the control branch and require clean `0/0` synchronization.
7. Prepare the immutable local registry and plan from the scientific worktree,
   rerun preflight, and launch detached only after the capacity gate passes.
8. Monitor physical affinity, initial and continuing completions, manifests,
   finite scores, protected-row counts, failure markers, memory, and disk.

## Completion boundary

This lane is complete only when all 3,072 workers are terminal, every manifest
verifies, protected rows remain zero, the combined decision is written, and R2
is frozen but unlaunched. The next decision is then based on the R2 frozen
frontier, not on a hand-selected local winner.
