# JOINT Gaussian-mixture R3 reservoir-seed confirmation

## Decision and scope

R2 is complete, failure-free, and frozen. It evaluated 1,024 architectures on
all ten internal rolling origins and three unprotected selector fixtures. Its
numerical winner, `gaussian_mixture_bridge__aoa_local1_v1_0800`, improves mean
DGP-integrated aCRPS over the preceding three-origin winner by only about
0.062 percent, while its training and horizon-one location errors are larger.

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
| Scenario | `gaussian_mixture_bridge` |
| Scientific branch | `work/joint-qdesn-gaussian-mixture-r1a-v1-20261206` |
| Scientific HEAD | `dac5ac0bf680847d8f548e857fafdd4e8a4d84c6` |
| R2 control parent | `daaa244acc8dd3e518ce3e41be77576a822201e5` |
| R2 final manifest | `3f8ececb92a8a6ad9c7a8ec42d0e5153a9b803ea50a832136afc73cdb370d43e` |
| R2 decision | `ad593f3a98fe8b0d64c4ec57f2a9140e680d923e19d4d3b177b1fc1bc7f12efb` |
| Ten-origin oracle manifest | `1618abbeef014cf381847a9304f96c58211a151f8f84480cc3e66fa9ff2d0d30` |
| R3 worker plan | `cf4b0c43744b351b5f80a771c28ca16094ce321f44f0110d7837251d60b1b803` |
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

- the R2 incumbent `aoa_local1_v1_0800`, which alone anchors promotion;
- the preceding three-origin winner `aoa_v1_0523`; and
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
must never be described as protected evidence, and Gaussian-mixture must not
be integrated separately from the eventual eight-scenario closeout.
