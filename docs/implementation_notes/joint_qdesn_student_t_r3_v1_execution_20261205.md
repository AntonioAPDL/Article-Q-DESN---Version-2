# JOINT student-t R3 reservoir-seed confirmation

## Decision and scope

The repaired R2 closeout is complete, failure-free, and frozen. It evaluated
472 architectures on all ten internal rolling origins and three unprotected
selector fixtures: 1,416 workers, with 427 fit-capable candidates, 365
baseline-improving candidates, zero failed or contract-disqualified workers,
and zero worker reruns. The R2 numerical winner,
`student_t_location_scale__aoa_local1_v1_0437`, has mean origin-marginal
DGP-integrated aCRPS `0.393898075112515`, approximately 0.4863 percent below
the historical authority's `0.395823025477191`. The top alternatives are close,
so reservoir-realization robustness is the remaining architecture question.

R3 evaluates the already frozen 64-model score-diversity frontier on the same
three selector fixtures and reservoir-seed offsets 0, 101, and 202. The 576
workers are confirmation evidence, not another architecture search. R3 must
stop after selecting or retaining a seed-robust architecture. It does not
launch RHS calibration, quantile VB, MCMC, protected confirmation, dense-grid
fitting, article generation, integration, or Overleaf publication.

## Corrected provenance

The original R2 workers were scientifically valid but their launcher stopped
during aggregation because the finalizer called a predecessor case's generic
screen-rule symbol instead of the already tracked Student-t-specific symbol.
The additive repair at `215c86b07aaf53114300e594ca2e8464f1eaecff`
dispatched to `app_joint_stt_r1b_apply_screen_rules`, reused all 1,416 immutable
worker artifacts, changed no scores, and rebuilt the verified R2 manifest with
an explicit repair receipt. R3 pins that receipt and cannot accept a closeout
that reran workers, opened protected rows, or changed score or worker files.

## Frozen scientific contract

| Item | Frozen value |
| --- | --- |
| Scenario | `student_t_location_scale` |
| Scientific branch | `work/joint-qdesn-student-t-location-scale-v1-20261204` |
| Scientific HEAD | `31460efca76482ca596112e6d12a0e20d21b158f` |
| R2 repair parent | `215c86b07aaf53114300e594ca2e8464f1eaecff` |
| R2 final manifest | `0426c6fa2b22bf066c8d909337b73ff0facf462cedcae6cbf683645eb122d4ad` |
| R2 decision | `8a1cabc209d30c386d820002862453ebf8acb2e000b289d5b28318020ef530bc` |
| Ten-origin oracle manifest | `1051288c692420051c0a2d396e43e09f61f9e1512f3e578932594ff3ee566114` |
| Closeout-repair receipt | `33014a0a4115011d9ae804f4f20cc0966c5c167ae3f07cdf103e9e2279e33f26` |
| R3 worker plan | `0a190eb498d358eeacad6240f1108cb512f9b8833f624d3e4b6ed5bcf600a21b` |
| Candidates | 64 |
| Fixtures | 3 unprotected selector fixtures |
| Reservoir-seed offsets | `0;101;202` |
| Internal origins | 1 through 10 |
| Workers | 576 |

The primary score remains origin-marginal DGP-integrated finite-grid aCRPS.
The unchanged forecast operator is the Gaussian posterior-predictive mixture.
Origins are teacher forced; forecasting within each origin is recursive. The
evaluation realization, article fixture, and every protected row remain
closed. Reservoir seeds are repeated design realizations and can never be
selected as hyperparameters.

## Eligibility and ranking

An architecture is eligible only when all nine fixture-seed contexts complete
with finite score and quantile functionals, the joint backend remains eligible,
and the inherited training and horizon-one safeguards pass. Eligible models
are ranked by mean score, worst-context score, seed-mean range, worst recursive
location MAE, mean training location MAE, retained state budget, and candidate
identifier, in that order.

The incumbent is replaced only when a challenger has a strictly lower mean
score, at least two of three seed-level means favor it, at least five of nine
matched contexts favor it, and training and horizon-one fit do not materially
deteriorate under the existing margins. No minimum effect size is imposed. A
minimum driven by one reservoir seed remains descriptive and cannot replace
the incumbent. If the incumbent fails robust fit eligibility, the best
eligible seed-robust architecture is selected and that reason is recorded.

## Execution and verification

The Muscat-only launcher requires pinned R 4.6.0, exact frozen hashes, clean
synchronized scientific and control branches, distinct physical CPU affinity,
one numerical thread per worker, at least 80 GiB free under `/data`, at least
128 GiB available memory, and at least three unassigned physical cores. Restart
reuse additionally requires the exact scientific HEAD, plan hash, control HEAD,
control branch, and module hash. Capacity receipts append rather than overwrite.

Before launch, every R entry point must parse, the launcher must shell-check,
the focused synthetic and real frozen-input tests must pass, predecessor
regressions must pass in their authorized worktrees, the exact additive source
guard must pass, and the branch must be committed, pushed, clean, and
synchronized. The finalizer requires all 576 terminal workers, complete
identities and manifests, finite eligible functionals, and no protected rows.
It writes worker scores, seed summaries, reference contrasts, promotion
diagnostics, an eight-model shortlist, the selected architecture, decision,
provenance, and verified final manifest. It then stops at
`R3_COMPLETE_ARCHITECTURE_SELECTED_DOWNSTREAM_NOT_LAUNCHED`.

## Next phase boundary

R3 closes only case-specific ridge architecture selection. A later separately
frozen phase may calibrate normal-RHS shrinkage on unprotected
training/validation evidence and propagate the selected architecture through
nested AL/exAL quantile VB and MCMC, using exact M0 for exAL. No later phase may
reinterpret R3 as protected evaluation evidence.
