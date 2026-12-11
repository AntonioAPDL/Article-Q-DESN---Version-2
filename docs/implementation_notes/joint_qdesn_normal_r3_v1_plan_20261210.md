# JOINT Normal Bridge R3 reservoir-seed confirmation

## Decision and scope

R2 must be complete, failure-free, and frozen before R3 can launch. It evaluates
421 architectures on all ten internal rolling origins and three unprotected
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
| Scenario | `normal_bridge` |
| Scientific branch | `work/joint-qdesn-normal-r1a-v1-20261210` |
| Scientific HEAD | `e70124a1da864fa547e75fdcbf5efcdf5e15bfc3` |
| R2 control parent | `41a1622197cfcc40e6fe3a6f1b8e315bec50a76b` |
| R2 final manifest | `8bb679f52d5075b287667526cac80303b339a38cffca17c85d7936e825b93cfe` |
| R2 decision | `01f45d3f9bb624befc06b90763ae304de35939059f0dbd3204ea02233753a56a` |
| Ten-origin oracle manifest | `a894e13af00781578e8e0a722e117e8b8d77325a4791e6ab2afa925897e1c1dc` |
| R3 worker plan | `1782b6d6655a6102525d4c883678a8dddf9fb4f856cc5b10641fe37a36ea0454` |
| R2 incumbent | `normal_bridge__aoa_v1_1849` |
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
- the preceding three-origin winner `aoa_local1_v1_0256`; and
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
verified manifests. R2 completed all 1,263 workers with zero failures and zero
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
must never be described as protected evidence, and Normal Bridge must not
be integrated separately from the eventual eight-scenario closeout.

## Implementation qualification

The continuation is bound to the terminal R2 decision and verified manifests.
Its exact nine-path application source manifest has SHA-256
`9e86c6f3cb3457e59573b95af7a219dcf8e14ad67d2622492fb2d11eb1063cae`.
The focused test includes the real 576-worker production
preflight. The exact-additive source guard passes 37 checks and rejects all
three manifest mutations. Every new R file parses, the launcher passes
`bash -n`, and `git diff --check` reports no whitespace errors. R2,
local-expansion, and R1B focused/source-guard regressions also pass in their
respective frozen worktrees.

Before production, the complete branch must be committed and pushed and the
live host capacity gate must pass. The launch receipt and closeout must report
observed results rather than inheriting claims from another scenario.
