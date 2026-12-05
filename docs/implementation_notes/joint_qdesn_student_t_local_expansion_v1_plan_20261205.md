# JOINT student-t local-expansion plan

## Decision and diagnosis

The `student_t_location_scale` R1A and R1B broad screen is complete and
failure-free. It contains 24,576 worker-context evaluations for 8,192
architectures over the same three unprotected selector fixtures. Of these,
221 candidates satisfy the frozen fit and functional gates and 51 improve the
matched baseline score.

The top-32 eligible frontier contains 26 boundary candidates, or 0.8125,
against the predeclared 0.25 expansion trigger. The boundary concentration is
not diffuse: 19 candidates touch the broad-screen leakage ceiling, seven use
the minimum response lag, four use depth one, two use the minimum input scale,
one uses the minimum state budget, and one touches the radius ceiling. Several
candidates touch more than one boundary.

The best broad-screen candidate is
`student_t_location_scale__aoa_v1_2952`. Its mean origin-marginal
DGP-integrated finite-grid score is 0.3967298 versus 0.3990286 for the matched
baseline, an improvement of 0.0022988, or 0.576%. Its training location MAE is
0.0399136. The architecture has two 10-state layers, four response lags,
layer leakages 0.469061571 and 0.9995, radii 0.133600699 and 0.408956192,
recurrent probabilities 0.0025, input probabilities 0.10, and input scale
0.10. The winning architecture is compact, but the wider frontier spans one
through seven layers and 12 through 84 retained states. The evidence therefore
supports a local search around the stable frontier, not a global rescreen and
not an assumption that larger networks are intrinsically better.

This result authorizes exactly one local expansion. It does not authorize
protected evaluation, R2 execution, quantile VB/MCMC fitting, a dense grid, or
article replacement. Completed R1A/R1B evidence is immutable input.

## Frozen authority

- Scenario: `student_t_location_scale` only.
- Frozen scientific branch:
  `work/joint-qdesn-student-t-location-scale-v1-20261204`.
- Frozen scientific commit:
  `31460efca76482ca596112e6d12a0e20d21b158f`.
- Control parent:
  `f09919f2ceb71e5fd3dda2883a85f003f4478854`.
- Control branch:
  `work/joint-qdesn-student-t-local-expansion-v1-20261205`.
- Split: 500 washout, 1,000 internal fit, 300 internal calibration, and 990
  protected final-evaluation rows.
- Selector origins: internal origins 1, 5, and 10, with teacher forcing
  between origins and recursive 30-step forecasting within each origin.
- Forecast operator: Gaussian posterior-predictive mixture with one shared
  generated response history across quantile levels per recursive path.
- Action: K7 at `.05,.10,.25,.50,.75,.90,.95`, scored with the frozen
  trapezoidal finite-grid functional.
- Readout: intercept plus all reservoir layers, identity layer-to-readout
  mappings, and no raw-input bypass.
- Primary selector: mean matched-fixture
  `origin_marginal_dgp_integrated_acrps`.
- Supporting evidence: training and horizon-one recovery, recursive recovery,
  realized aCRPS, functional validity, warnings, runtime, and fixture-rank
  stability.
- The 990 protected rows are physically absent from selector fixtures.

The control contract pins the R1B worker plan, final manifest, decision,
post-screen decision, combined scores, and combined aggregate by SHA-256. The
local workers execute only from the frozen scientific worktree; this branch
contains control code and tests.

## Local design

The experiment takes the 32 highest-ranked candidates that are fit-capable,
joint-backend eligible, and stable across all three fixtures. It creates 32
previously unseen deterministic perturbations per anchor, giving 1,024
candidates and 3,072 candidate-fixture workers.

Depth and reservoir seed remain anchored. Deterministic Halton perturbations
vary only the dimensions implicated by the frontier:

- nearby joint-eligible state budgets from 8 through 84;
- response lags from 1 through 24, emphasizing short-memory neighborhoods;
- input scales from 0.0005 through 3, with added resolution below 0.01;
- leakage through the strict-subunit endpoint 0.9999, with both shared and
  layer-specific anchor-relative moves;
- radii from positive subcritical values through explicit 1.20 controls; and
- recurrent and input sparsity over positive support through one.

At least one leakage-0.9999 proposal is guaranteed for every anchor. The
implementation never proposes leakage equal to one because the frozen
reservoir contract requires `0 < alpha < 1`. Candidate generation rejects
duplicates against all 8,192 broad-screen signatures and within the new
registry. All candidates remain inside the joint-backend state ceiling.

## Gates and stopping rule

Preparation must verify every frozen hash and manifest, reproduce the R1B
decision, create exactly 1,024 unique candidates and 3,072 balanced workers,
and prove that no fixture path contains final, evaluation, or Arm-B data.

Worker reuse requires a matching artifact manifest, scientific commit, and
local worker-plan hash. Contract-disqualified numerical outcomes stay in the
denominator. Infrastructure, identity, or provenance failures stop the lane.

After all workers complete, the finalizer combines 8,192 broad candidates with
1,024 local candidates, reapplies the original fit-first rules, and freezes an
unlaunched R2 plan over all ten internal calibration origins. R2 contains the
historical authority plus at most 1,023 ranked eligible candidates. A second
local expansion is forbidden, even if an endpoint remains selected.

## Runtime policy

Execution is Muscat-only under pinned R 4.6.0. The launcher accepts 1-12
distinct physical cores, forces one numerical thread per worker, runs at nice
level 10, and preserves at least eight physical cores after accounting for
other active work. It requires at least 80 GiB free on `/data`, 128 GiB
available memory, clean synchronized control and scientific branches, and a
second core-occupancy check immediately before admission.

K73 and the fixed-seed RNNC campaign are independent experiments. Their
processes, cores, runtime, logs, and branches are not mutable resources for this
lane. If the capacity gate is temporarily blocked, this lane waits rather than
interrupting or oversubscribing them.

## Verification

1. Parse the module and all control scripts under R 4.6.0.
2. Run the focused unit test against the real frozen runtime.
3. Run the exact additive source guard and its mutation checks.
4. Re-run student-t R1A and R1B focused tests and source guards.
5. Run `bash -n`, `git diff --check`, cardinality/support audits, protected-path
   checks, and the production preflight.
6. Commit and push only the dedicated control branch.
7. Prepare and launch detached only after the capacity gate passes.
8. Monitor the first worker wave for finite scores, valid manifests, zero
   protected rows, and exact source/plan identities.

## Exclusions

This lane cannot alter R1A/R1B outputs, K-grid or RNNC work, run R2, fit VB or
MCMC quantile models, inspect protected scores, update article assets, merge
main, or publish Overleaf. Its only scientific product is a verified local
screen packet and a frozen, unlaunched R2 continuation.
