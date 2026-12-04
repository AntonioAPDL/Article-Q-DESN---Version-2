# JOINT asymmetric-tail R3 reservoir-seed confirmation

## Decision and scope

R2 is complete, failure-free, and frozen. It evaluated 536 architectures on
all ten internal rolling origins and three unprotected selector fixtures. Its
numerical winner, `asymmetric_laplace_tail__aoa_v1_1154`, improves mean
DGP-integrated aCRPS over the historical authority by about 1.06 percent, but
the three fixture-specific winners differ and several alternatives trade less
than 0.09 percent score for appreciably better recursive location recovery.

R3 therefore answers the remaining architecture question: does the ordering
persist when the random reservoir realization changes? It evaluates the
already frozen 64-model R2 frontier on the same three fixtures and reservoir-
seed offsets 0, 101, and 202. The resulting 576 workers are confirmation
evidence, not another architecture search.

R3 must stop after selecting or retaining a seed-robust architecture. It does
not launch RHS calibration, quantile VB, MCMC, protected confirmation, dense-
grid fitting, article generation, integration, or Overleaf publication.

## Frozen scientific contract

| Item | Frozen value |
| --- | --- |
| Scenario | `asymmetric_laplace_tail` |
| Scientific branch | `work/joint-qdesn-asymmetric-tail-r1a-v1-20261203` |
| Scientific HEAD | `4fae1006d8b67622c61853e05d085e8fb32e0165` |
| R2 control parent | `41df603cf3c43c4a9f241833e6d7583e177e4ab0` |
| R2 final manifest | `6bf3c1e805ea623aa40d6cdf2c3f7ce2846f222b5438108a97c8e93fec0d44e4` |
| R2 decision | `56ebcd6dc8da4702414a3fe44a10d8002ffa0caa6dace10ace6ad0105ee7f8d9` |
| Ten-origin oracle manifest | `5e2e9c28881939b4bfc5fb8f24e2fe108932d1d7af0635cb30f5afd409999904` |
| R3 worker plan | `3696bf3970c018881716425456cbbabc80bbca9dd40112aa646e40af90ab52e3` |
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
with finite score and quantile functionals, the joint backend remains
eligible, and the inherited training and horizon-one safeguards pass.
Eligible models are ranked by:

1. mean DGP-integrated aCRPS over all nine contexts;
2. worst-context aCRPS;
3. range of the three seed-level mean scores;
4. worst recursive location MAE;
5. mean training location MAE;
6. retained state budget and candidate identifier.

The incumbent is replaced only when a challenger has a strictly lower mean
score, at least two of three seed-level means favor it, at least five of nine
matched contexts favor it, and training and horizon-one fit do not materially
deteriorate under the pre-existing margins. No minimum effect size is imposed,
so a small but supported mean improvement may be promoted. A numerical minimum
driven by one reservoir seed remains descriptive and cannot replace the
incumbent. If the incumbent itself fails robust fit eligibility, the best
eligible seed-robust architecture is selected and that reason is recorded.

## Execution and verification

The Muscat-only launcher requires pinned R 4.6.0, exact frozen hashes, clean
synchronized scientific and control branches, distinct physical CPU affinity,
one numerical thread per worker, at least 80 GiB free under `/data`, at least
128 GiB available memory, and at least three unassigned physical cores.
Restart reuse additionally requires exact scientific HEAD, plan hash, control
HEAD, control branch, and module hash.

Before launch:

1. parse every R entry point and shell-check the launcher;
2. pass the focused synthetic and frozen-production tests;
3. pass R1B, local-expansion, and R2 regression tests;
4. pass the exact additive source guard and `git diff --check`;
5. commit, push, and verify both branches clean and synchronized;
6. choose only currently free physical cores while preserving the reserve.

The finalizer requires all 576 terminal workers, zero execution failures,
complete identities and manifests, finite eligible functionals, and no
protected rows. It writes worker scores, seed summaries, reference contrasts,
promotion diagnostics, an eight-model shortlist, the selected architecture,
decision, provenance, and verified final manifest. It then stops at
`R3_COMPLETE_ARCHITECTURE_SELECTED_DOWNSTREAM_NOT_LAUNCHED`.

## Interpretation and next phase

R3 closes only case-specific ridge architecture selection. Its selected model,
the R2 incumbent, and the historical authority remain visible with explicit
roles. A later separately frozen phase may calibrate normal-RHS shrinkage on
unprotected training/validation evidence and propagate the selected
architecture through nested AL/exAL quantile VB and MCMC, using exact M0 for
exAL. No later phase may reinterpret R3 as protected evaluation evidence.
