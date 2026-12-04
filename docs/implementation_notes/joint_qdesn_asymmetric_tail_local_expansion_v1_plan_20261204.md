# JOINT asymmetric-tail local-expansion plan

## Decision

The complete asymmetric_laplace_tail R1A+R1B screen is healthy and closed:
24,576 worker-context evaluations cover 8,192 candidates on the same three
unprotected selector fixtures, with zero worker failures. Of those candidates,
270 satisfy the fit and functional gates and 65 improve the matched historical
baseline. The top-32 eligible frontier contains 28 candidates on at least one
searched boundary, a fraction of 0.875 versus the frozen 0.25 trigger.

That result authorizes exactly one local expansion. It does not authorize a
new global screen, a protected-window comparison, VB or MCMC fitting, dense
quantile grids, or article replacement. The completed R1A and R1B outputs are
inputs, not results to rewrite.

The current best internal candidate has mean origin-marginal DGP-integrated
finite-grid score 0.373065377 versus 0.374815015 for the matched baseline, an
improvement of 0.001749637 (0.467%). Its architecture is shallow and compact
(D=1, n=32, eight response lags), with leakage 0.9893938117, radius
0.910843634, recurrent probability 0.02, input probability 0.10, and input
scale 0.003. The broader top frontier is structurally diverse. Therefore the
proper next experiment is a balanced local search around the stable frontier,
not an assumption that greater depth or width alone is beneficial.

## Frozen authority

- Scenario: asymmetric_laplace_tail only.
- Scientific scorer branch:
  work/joint-qdesn-asymmetric-tail-r1a-v1-20261203.
- Scientific scorer commit:
  4fae1006d8b67622c61853e05d085e8fb32e0165.
- Control parent: asymmetric-tail R1B commit
  807d956ad9f93e0b6d439b2aa3bfa5647e68f3ad.
- Data split: 500 washout, 1,000 fit, 300 internal calibration, and 990
  protected final-evaluation rows.
- Screening origins: internal origins 1, 5, and 10, with teacher forcing
  between origins and recursive 30-step forecasting within each origin.
- Forecast operator: Gaussian posterior-predictive mixture with one shared
  generated response history across quantile levels per recursive path.
- Action: K7 at .05,.10,.25,.50,.75,.90,.95, using the frozen trapezoidal
  finite-grid score.
- Readout: intercept plus all reservoir layers, with no raw input bypass.
- Primary selector: mean matched-fixture
  origin_marginal_dgp_integrated_acrps.
- Supporting evidence: fit and horizon-one recovery, recursive recovery,
  realized aCRPS, warnings, runtime, and fixture stability.
- The 990 protected rows remain physically absent from every selector fixture.

All R1B plans, manifests, decisions, score rows, and aggregate rows are pinned
by SHA-256 in the local-expansion execution contract. The scorer remains on
the frozen R1A commit; the new branch contains control code only.

## Local design

The expansion uses the 32 highest-ranked candidates that are fit-capable,
joint-backend eligible, and stable across all three selector fixtures. It
retains 32 previously unseen signatures per anchor, giving exactly 1,024
candidates and 3,072 candidate-fixture workers.

Depth and reservoir seed remain anchored so that this experiment resolves the
observed boundary ambiguity rather than reopening every source of variation.
The deterministic Halton perturbations vary:

- nearby joint-eligible state budgets up to 84;
- short response lags from 1 through 24;
- input scales from 0.0005 through 3, with extra resolution below 0.01;
- leakage on a high-resolution grid through the expanded strict-subunit
  endpoint alpha=0.9999, plus anchor-relative layer-specific perturbations;
- subcritical radii and explicit supercritical controls through 1.20; and
- recurrent and input sparsity over the positive support through 1.

At least one alpha=0.9999 proposal is guaranteed per source anchor. This is
important because the broad screen stopped at 0.9995. A prelaunch sentinel at
alpha=1 was correctly rejected by the frozen reservoir implementation, whose
support is strictly 0 < alpha < 1. The correction therefore extends resolution
inside the existing model instead of changing its support. Candidate generation
rejects duplicates against both the 8,192 prior signatures and the new registry.

## Gates and stopping rule

Preparation must verify every frozen R1B hash and manifest, reproduce the
boundary decision, generate exactly 1,024 unique candidates, create exactly
3,072 balanced workers, and prove that no fixture path refers to final,
evaluation, or Arm-B data.

Workers are reusable only when their artifact manifest, frozen scientific
commit, and local worker-plan hash all match. Numerical contract failures stay
in the denominator and are not silently replaced. Infrastructure or provenance
failure stops the lane.

After all workers terminate without infrastructure failure, the finalizer
combines the 8,192 broad candidates with the 1,024 local candidates, reapplies
the original fit-first eligibility rules, and freezes an R2 plan containing the
historical authority plus at most 1,023 ranked eligible candidates over all ten
internal calibration origins. It does not launch R2. A second local expansion
is forbidden even if the endpoint remains selected.

## Runtime policy

Execution is Muscat-only under pinned R 4.6.0. The launcher requires an
explicit list of 1-12 logical CPU IDs representing distinct physical cores,
uses one numerical thread per worker at nice level 10, and preserves at least
eight free physical cores. It also requires at least 80 GiB free on /data,
128 GiB available memory, clean synchronized control and scientific branches,
and a second capacity check immediately before worker admission.

K73 and RNNC V2 are separate active experiments. Their processes, cores,
runtime, logs, and branches are neither inputs nor mutable resources for this
lane. The production launch may use only cores shown free at its final
preflight.

## Verification

1. Parse the module and every control script under R 4.6.0.
2. Run the focused unit test with the real frozen production paths.
3. Run the new exact additive source guard.
4. Re-run the asymmetric-tail R1A and R1B focused tests and source guards.
5. Run bash -n, git diff --check, candidate cardinality and support audits,
   protected-path mutation tests, and production preflight.
6. Commit and push only the dedicated control branch.
7. Launch detached only after the capacity gate passes, then monitor the first
   completed wave for finite scores, manifest validity, zero protected rows,
   and expected source and plan identities.

## Exclusions

This lane cannot alter completed R1A/R1B evidence, K-grid or RNNC work, fit VB
or MCMC quantile models, inspect protected scores, update article assets, merge
main, or publish Overleaf. Its only authorized scientific product is a verified
local-screen packet and a frozen, unlaunched R2 continuation.
