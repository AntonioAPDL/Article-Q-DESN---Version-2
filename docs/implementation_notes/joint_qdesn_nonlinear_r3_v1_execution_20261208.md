# JOINT Nonlinear R3 reservoir-seed confirmation

## Decision and scope

R2 must be complete, failure-free, and frozen before R3 can launch. It evaluates
1,024 architectures on all ten internal rolling origins and three unprotected
selector fixtures. The R2 finalizer alone determines the incumbent and freezes
the 64-model R3 frontier; this execution branch must not infer that result from
partial R2 output.

R3 therefore answers one narrow remaining question: does that small score
advantage persist across reservoir realizations? It evaluates the already
frozen 64-model R2 frontier on the same three fixtures and reservoir-seed
offsets 0, 101, and 202. The resulting 576 workers are confirmation evidence,
not another search and not protected evaluation.

R3 must stop after selecting or retaining a seed-robust architecture. It does
not launch RHS calibration, quantile VB, MCMC, protected confirmation,
dense-grid fitting, article generation, integration, or Overleaf publication.

## Frozen scientific contract

| Item | Frozen value |
| --- | --- |
| Scenario | `nonlinear_reservoir_friendly` |
| Scientific branch | `work/joint-qdesn-nonlinear-r1a-v1-20261207` |
| Scientific HEAD | `1694af33d5da5179d3108a919927550a96be7a91` |
| R2 control parent | `85a855af4da33de7226c1a84156eed36ee64141c` |
| R2 final manifest | `133db8fce1b85528bbb997a662cb5f0f2cf789375df46bc53b9fd7aa3f8a92dd` |
| R2 decision | `677a560a697d77035e558d0dfcd8c49221d98adfdd15122d4c360b76fbd79060` |
| Ten-origin oracle manifest | `78d488ae91dab301d581cb7990a260d79a7029b1cd12474a5d7c892da3f3df94` |
| R3 worker plan | `6def47ae4b229d141bb1bd5a8d899bae79d792155c3b0240427de5146f8dbccf` |
| R2 incumbent | `nonlinear_reservoir_friendly__aoa_v1_5699` |
| Candidates | 64 |
| Fixtures | 3 unprotected selector fixtures |
| Reservoir-seed offsets | `0;101;202` |
| Internal origins | 1 through 10 |
| Workers | 576 |

The primary score remains origin-marginal DGP-integrated finite-grid aCRPS.
The forecast operator remains the Gaussian posterior-predictive mixture.
Origins are teacher forced, and forecasting within each origin is recursive.
The final evaluation realization, article fixture, and all protected rows stay
closed. Reservoir seeds are repeated design realizations and may never be
selected as hyperparameters.

Three frozen references remain visible:

- the incumbent named by the completed R2 decision, which alone anchors
  promotion;
- the preceding three-origin winner `aoa_v1_1623`; and
- the historical named control `aoa_v1_0001`.

The latter two are reporting references only. They cannot alter the promotion
target or silently restore an older architecture.

## Eligibility and decision rule

An architecture is eligible only when all nine fixture-seed contexts complete
with finite score and quantile functionals, the joint backend remains
eligible, and the inherited training and horizon-one safeguards pass.
Eligible models are ranked by:

1. mean DGP-integrated aCRPS over all nine contexts;
2. worst-context aCRPS;
3. range of the three seed-level mean scores;
4. worst recursive location MAE;
5. mean training location MAE; and
6. retained state budget and candidate identifier.

The R2 incumbent is replaced only when a challenger has a strictly lower mean
score, at least two of three seed-level means favor it, at least five of nine
matched contexts favor it, and training and horizon-one fit do not materially
deteriorate under the already frozen margins. No minimum effect size is added.
A numerical minimum driven by one seed is descriptive and cannot replace the
incumbent. If the incumbent itself becomes ineligible, the best eligible
seed-robust architecture is selected and that exceptional reason is recorded.

## Execution and verification

The Muscat-only launcher requires pinned R 4.6.0, exact frozen hashes, clean
synchronized scientific and control branches, distinct physical CPU affinity,
one numerical thread per worker, at least 80 GiB free under `/data`, at least
128 GiB available memory, and at least eight unassigned physical cores. It may
use no more than 12 physical workers. Restart reuse additionally requires the
exact scientific HEAD, plan hash, control HEAD, control branch, and module hash.

Before launch:

1. parse every R entry point and shell-check the launcher;
2. pass focused synthetic and frozen-production tests;
3. pass R1B, local-expansion, and R2 regression tests;
4. pass the exact additive source guard and `git diff --check`;
5. commit, push, and verify both branches clean and synchronized; and
6. choose only currently free physical cores while preserving the reserve.

The production binding was derived only from the terminal R2 decision and
verified manifests. R2 completed all 3,072 workers with zero failures and zero
contract disqualifications; its final and oracle manifest verification tables
contain only passing rows. No protected evaluation row was opened while
binding this continuation.

The finalizer requires all 576 terminal workers, zero execution failures,
complete source and artifact identities, finite eligible functionals, and no
protected rows. It writes worker scores, seed summaries, contrasts to all
three references, promotion diagnostics, an eight-model shortlist, selected
architecture, decision, provenance, and a verified final manifest. It then
stops at `R3_COMPLETE_ARCHITECTURE_SELECTED_DOWNSTREAM_NOT_LAUNCHED`.

## Interpretation and next phase

R3 closes only case-specific ridge architecture selection. A later,
separately frozen phase may calibrate normal-RHS shrinkage on unprotected
training/validation evidence and propagate the selected architecture through
nested AL/exAL quantile VB and compatible MCMC, using exact M0 for exAL. R3
must never be described as protected evidence, and Nonlinear must not
be integrated separately from the eventual eight-scenario closeout.

## Production qualification receipt

The R3 continuation was bound and qualified on 2026-12-08 under pinned R
4.6.0. The frozen R2 parent is
`85a855af4da33de7226c1a84156eed36ee64141c`; its branch is clean,
synchronized with its upstream, and records 3,072 completed R2 workers, zero
failures, zero contract disqualifications, and no protected evaluation access.

The production-input preflight returned `R3_PREFLIGHT_PASS` for all 576
workers, 64 candidates, three fixtures, three reservoir seeds, and ten internal
origins. The R3 focused regression passed 13 checks. Its exact-additive source
guard passed 37 checks and rejected all three manifest mutations. R1B,
local-expansion, and R2 regressions and their source guards passed in their
respective frozen control lanes. All new R files parse, the launcher passes
`bash -n`, and `git diff --check` reports no whitespace errors.

The local-expansion regression is intentionally branch-bound. Running it from
the R3 worktree correctly rejects the R3 branch before scientific execution;
running it from its frozen local-expansion lane passes all 14 checks and all 33
source-guard checks. This preserves the predecessor protection rather than
weakening it for downstream convenience.
