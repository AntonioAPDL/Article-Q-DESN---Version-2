# JOINT Normal Bridge local-expansion execution plan

## Decision

The Normal Bridge R1A and R1B normal-ridge architecture screen is complete and
failure-free. It contains 24,576 candidate-fixture evaluations for 8,192 unique
architectures on the same three internal selector fixtures. No protected final
evaluation row was opened.

The combined screen contains 168 fit-capable candidates, 158 of which improve
the matched internal baseline. All top 64 candidates are stable across the
three fixtures. Among the top 32, 23 touch at least one declared boundary, a
fraction of 0.71875 versus the predeclared 0.25 trigger. Boundary contacts are:
upper leakage 13, response lag 1 nine, depth 1 five, input scale 0.003 five,
retained-state budget 12 two, and radius 1.20 one. Counts overlap; 23 distinct
candidates touch a boundary and nine touch more than one.

The best combined candidate is `normal_bridge__aoa_v1_2716`: depth 3, layer
widths 41/28/15, 84 retained states, response lag 1, and input scale 0.05. Its
mean selector score is 0.3399669 versus 0.3438626 for the named baseline, its
training location MAE is 0.04164623 versus 0.07358852, and its one-step
location MAE is 0.03751123 versus 0.04092674. The best R1B candidate is ranked
second overall at 0.3399767. The evidence therefore shows a reproducible but
modest recursive-score gain alongside a much larger fit gain and continued
boundary pressure.

Exactly one deterministic local expansion is justified. It resolves the
measured Normal frontier before R2. It does not authorize a second expansion,
protected evaluation, R2 execution, RHS selection, quantile fitting, article
changes, integration, or publication.

## Frozen authority

- Scenario: `normal_bridge` only.
- Frozen scientific branch: `work/joint-qdesn-normal-r1a-v1-20261210`.
- Frozen scientific commit: `e70124a1da864fa547e75fdcbf5efcdf5e15bfc3`.
- Frozen R1B closeout parent: `8a9c4a0a16eb4e8a0989932bc96590ff525699a1`.
- Control branch:
  `work/joint-qdesn-normal-local-expansion-v1-20261210`.
- Data split: 500 washout, 1,000 internal fit, 300 internal calibration, and
  990 protected final-evaluation rows.
- Selector origins: internal origins 1, 5, and 10, with teacher forcing between
  origins and recursive 30-step forecasting within each origin.
- Forecast operator: Gaussian posterior-predictive mixture with one shared
  generated response history across quantile levels in each recursive path.
- Readout: intercept plus every reservoir layer, identity inter-layer mappings,
  no state reduction, and no raw-input bypass.
- Primary selector: matched-fixture mean
  `origin_marginal_dgp_integrated_acrps` under the frozen K7 functional.

The execution contract pins the R1B worker plan, final manifest, decisions,
combined scores, and aggregate by SHA-256. Local workers execute only from the
frozen scientific worktree. The additive control branch cannot replace or
modify the scorer.

## Local design

The experiment takes the 32 highest-ranked fit-capable,
joint-backend-eligible, fixture-stable candidates. It creates 32 deterministic,
previously unseen perturbations per anchor, yielding 1,024 candidates and 3,072
candidate-fixture workers.

Depth and reservoir seed remain anchored. Deterministic Halton perturbations
vary only frontier-relevant dimensions:

- nearby joint-eligible retained-state budgets from 8 through 84;
- response lags from 1 through 24, explicitly resolving lag 1;
- input scales from 0.0005 through 3, explicitly refining below the former
  0.003 endpoint;
- leakage from 0.0005 through the strict-subunit endpoint 0.9999, with dense
  resolution and extra proposal mass near the observed upper boundary;
- radii from 0.01 through 1.20, including limited supercritical controls but no
  support beyond the user-approved maximum; and
- recurrent and input sparsity over positive support through one.

The lower leakage endpoint remains available to heterogeneous control
proposals, but it is not forced because the Normal top-32 evidence does not
show lower-bound pressure. The registry must contain at least 32 candidates at
leakage 0.9999, at least 32 with response lag 1, and at least 32 with input
scale 0.0005. A proposal multiplier of eight provides deterministic oversupply
before duplicate removal.

Generation rejects every signature already present in the 8,192-candidate
broad registry and every within-expansion duplicate. All retained candidates
obey the joint-backend state ceiling. The expansion never raises `rho` above
1.20.

## Gates and stopping rule

Preparation must:

1. verify every frozen R1B hash and manifest;
2. reproduce the decision that exactly one expansion is required;
3. create exactly 1,024 unique candidates and 3,072 balanced workers;
4. verify all candidates are unseen, joint eligible, and inside support;
5. prove no fixture path references final, evaluation, or Arm-B data; and
6. freeze the local plan before any worker runs.

Worker reuse requires the exact scientific commit and local-plan hash.
Contract-disqualified numerical outcomes remain in the denominator.
Infrastructure, identity, schema, or provenance failures stop the lane.

After all 3,072 workers complete, the finalizer combines 8,192 broad candidates
with 1,024 local candidates and reapplies the original fit-first rules. It then
freezes, but does not launch, an R2 frontier containing the historical authority
plus at most 1,023 ranked eligible candidates. A second local architecture
expansion is prohibited even if the selected frontier still touches an
endpoint.

## Runtime policy

Execution is Muscat-only under pinned R 4.6.0. The launcher accepts 1-15
distinct physical cores, runs one numerical thread per worker at nice level 10,
and preserves at least eight physical cores after accounting for active work.
It requires at least 80 GiB free on `/data` and 128 GiB available memory. RNNC,
K-grid, article, Overleaf, and other scenario lanes are independent and cannot
be stopped or modified by this lane.

## Verification and launch sequence

1. Parse every new R entry point and run shell syntax checks.
2. Run the focused contract test against the frozen production runtime.
3. Run the exact additive source guard and its three mutation tests.
4. Re-run Normal R1A and R1B focused tests and source guards in their own
   frozen worktrees.
5. Run `git diff --check`, support/cardinality audits, protected-path checks,
   and production preflight.
6. Commit and push the control branch and require clean `0/0` synchronization.
7. Prepare the immutable local registry and plan from the scientific worktree.
8. Launch detached only after the capacity gate passes, then monitor affinity,
   completions, manifests, finite scores, protected-row counts, failures,
   memory, and disk.

## Completion boundary

This lane is complete only when all 3,072 workers are terminal, every manifest
verifies, protected rows remain zero, the combined decision is written, and R2
is frozen but unlaunched. The next decision must use that frozen R2 frontier;
it cannot hand-pick a local winner.
