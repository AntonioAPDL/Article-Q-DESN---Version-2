# JOINT Nonlinear reservoir-friendly local-expansion plan

## Decision and diagnosis

The `nonlinear_reservoir_friendly` R1A and R1B normal-ridge architecture screen is
complete and failure-free. It contains 24,576 candidate-fixture evaluations
for 8,192 unique architectures over the same three internal selector fixtures.
The protected 990-row final-evaluation window was not loaded or scored.

The combined screen contains 2,603 fit-capable candidates, of which 1,522 improve
the matched historical baseline. All of the top 32 eligible candidates are
stable across the three fixtures, but 28 of 32 touch at least one declared
search boundary. The observed boundary fraction is 0.875, well above the
predeclared 0.25 trigger. Boundary contacts are concentrated at the leakage
endpoints (16 layer-level contacts among the top candidates), response-lag
minimum (10), depth endpoints (8), minimum promotable state budget (6),
input-scale endpoints (3), and radius ceiling (1); candidates can touch more
than one endpoint. Fifteen top candidates also use maximum recurrent density,
which is not itself part of the frozen boundary trigger but is retained as a
frontier diagnostic.

The best broad-screen candidate is
`nonlinear_reservoir_friendly__aoa_v1_1623`. Its mean origin-marginal
DGP-integrated finite-grid score is 0.457027611 versus 0.476614567 for the
matched baseline, an improvement of 0.019586956, or 4.109%. It has six layers,
widths `3;3;4;4;5;5`, 24 retained states, 24 response lags, increasing leakage
ending at the original 0.9995 endpoint, increasing subcritical radii, recurrent
probability 0.0025, input probability 0.02, and input scale 0.10. Relative to
the baseline, horizon-one MAE improves by 46.98% and recursive MAE by 13.84%,
while training-location MAE is 2.47% worse and calibration aCRPS is effectively
unchanged. The local expansion is therefore needed to resolve a promising but
boundary-limited forecast frontier, not to rescue a failed screen.

Exactly one local expansion is authorized. A second local expansion, global
rescreen, protected evaluation, R2 execution, quantile VB/MCMC fitting, dense
grid, article projection, or Overleaf publication is not authorized here.

## Frozen authority

- Scenario: `nonlinear_reservoir_friendly` only.
- Frozen scientific branch:
  `work/joint-qdesn-nonlinear-r1a-v1-20261207`.
- Frozen scientific commit:
  `1694af33d5da5179d3108a919927550a96be7a91`.
- Frozen R1B control parent:
  `339cbb8cfcebba26eadafc172dc70a3b6aa0a744`.
- Control branch:
  `work/joint-qdesn-nonlinear-local-expansion-v1-20261208`.
- Data split: 500 washout, 1,000 internal-fit, 300 internal-calibration, and
  990 protected final-evaluation rows.
- Selector origins: internal origins 1, 5, and 10, with teacher forcing between
  origins and recursive 30-step forecasting within each origin.
- Forecast operator: Gaussian posterior-predictive mixture with one shared
  generated response history across quantile levels within each recursive
  path.
- Readout: intercept plus all reservoir layers, identity layer-to-readout
  mappings, no state reduction, and no raw-input bypass.
- Primary selector: matched-fixture mean
  `origin_marginal_dgp_integrated_acrps` under the frozen K7 functional.
- Supporting gates: training and horizon-one recovery, recursive recovery,
  functional validity, warnings, runtime, and fixture-rank stability.

The execution contract pins the R1B plan, final manifest, decisions, combined
scores, and combined aggregate by SHA-256. Local workers execute only from the
frozen scientific worktree. The control branch contains additive controls and
tests but cannot replace the scientific scorer.

## Local design

The experiment takes the 32 highest-ranked fit-capable, joint-backend-eligible,
fixture-stable candidates. It creates 32 deterministic and previously unseen
perturbations per anchor, giving exactly 1,024 candidates and 3,072
candidate-fixture workers.

Depth and reservoir seed remain anchored. Deterministic Halton perturbations
vary only frontier-relevant dimensions:

- nearby joint-eligible retained-state budgets from 8 through 84;
- response lags from 1 through 24, with resolution near short memory;
- input scales from 0.0005 through 3, enforced in generation and audit;
- a two-sided leakage refinement from 0.0005 through 0.9999 while preserving
  the strict `0 < alpha < 1` support;
- radii from positive subcritical values through explicit 1.20 controls; and
- recurrent and input sparsity over positive support through one.

Every anchor receives at least one leakage-0.0005 and one leakage-0.9999
proposal, reflecting the observed contacts at both original endpoints. Candidate
generation rejects signatures already present in the 8,192-candidate broad
registry and rejects duplicates within the local registry. Every retained
candidate stays inside the joint-backend state ceiling. The radius is not
expanded above 1.20 because only one top candidate touches that endpoint.

## Gates and stopping rule

Preparation must verify all frozen hashes and manifests, reproduce the R1B
decision, create exactly 1,024 unique candidates and 3,072 balanced workers,
and prove that no fixture path contains final, evaluation, or Arm-B data.

Worker reuse requires an exact scientific commit and local-plan hash.
Contract-disqualified numerical outcomes remain in the denominator.
Infrastructure, identity, schema, or provenance failures stop the lane.

After all workers complete, the finalizer combines 8,192 broad candidates with
1,024 local candidates and reapplies the original fit-first rules. It freezes
an unlaunched R2 frontier containing the historical authority plus at most
1,023 ranked eligible candidates. A second local expansion is forbidden even
if an endpoint remains selected.

## Runtime policy

Execution is Muscat-only under pinned R 4.6.0. The launcher accepts 1-12
distinct physical cores, uses one numerical thread per worker at nice level
10, and preserves at least eight physical cores after accounting for other
active work. It requires at least 80 GiB free on `/data` and 128 GiB available
memory. RNNC is independent and cannot be stopped or modified for this lane.

## Verification and launch sequence

1. Parse every new R entry point and run shell syntax checks.
2. Run the focused contract test against the frozen production runtime.
3. Run the exact additive source guard and mutation checks.
4. Re-run nonlinear R1A/R1B focused tests and source guards in their own frozen
   worktrees where required by their exact-surface contracts.
5. Run `git diff --check`, cardinality/support audits, protected-path checks,
   and the production preflight.
6. Commit and push the dedicated control branch, then require clean `0/0`
   synchronization.
7. Prepare the immutable local registry and worker plan from the scientific
   worktree, rerun preflight, and launch detached only after the capacity gate.
8. Monitor process affinity, first outputs, manifests, finite scores, protected
   row counts, and absence of failure markers.

## Completion boundary

This lane is complete only when 3,072 workers are terminal, the combined
manifest verifies, R2 is frozen but unlaunched, protected rows remain zero,
and both control and scientific identities match the contract. It does not
authorize R2, RHS, quantile VB, MCMC, article changes, integration, or
publication.
