# Persistent-heavy-tail V12 adaptive Gaussian exact-M0 closeout

## Frozen scientific source

- Lane: JOINT persistent-heavy-tail V8 prior calibration, V12 numerical
  correction.
- Branch: `work/joint-qdesn-persistent-tail-v12-adaptive-gaussian-m0-20261128`.
- Scientific source commit: `9e8c5082904da2ccd6b3f0cff6a3daba3186fb04`.
- Main base at closeout: `ce54c280153723f97a2ad46dce33cedefbd8a505`.
- Jerez worktree:
  `/data/jaguir26/local/src/Article-Q-DESN---Version-2__wt__joint_persistent_tail_v12_adaptive_gaussian_m0_20261128`.
- Runtime tag: `joint_qdesn_persistent_tail_v8_joint_prior_calibration_20261126_r9`.

The correction changes only exact bounded-Gaussian proposal mechanics. It does
not change the posterior target, likelihoods, priors, architecture, seeds,
budgets, score definitions, or protected-data boundary.

## Reproduced gates

| Stage | Expected | Complete | Failed | Disqualified |
|---|---:|---:|---:|---:|
| Sentinel context | 1 | 1 | 0 | 0 |
| Sentinel | 20 | 20 | 0 | 0 |
| Screen context | 3 | 3 | 0 | 0 |
| Screen | 315 | 261 | 0 | 54 |
| Qualification context | 5 | 5 | 0 | 0 |
| Qualification | 90 | 90 | 0 | 0 |
| MCMC | 36 | 36 | 0 | 0 |
| MCMC score | 12 | 12 | 0 | 0 |

The 54 screen disqualifications are predeclared contract outcomes, not worker
failures. V10 `r8` is retained as immutable negative evidence with 32 complete
and four failed MCMC workers (`22`, `24`, `34`, and `36`). All four completed
under V12.

## Frozen decisions and results

Qualification reproduced byte-for-byte:

- AL selected `v8_prior_098` against baseline `v8_prior_045`.
- exAL selected `v8_prior_105` against baseline `v8_prior_045`.

| Family | Role | Mean posterior score | Mean interval width | Mean worst-band fit MAE | Mean score R-hat | Mean functional max R-hat | Raw crossings | Contract crossings |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| AL | Baseline | 0.536043 | 0.026741 | 0.342133 | 1.2303 | 1.5190 | 1,938 | 0 |
| AL | Selected | 0.519653 | 0.005498 | 0.057845 | 1.0018 | 1.0575 | 426 | 0 |
| exAL | Baseline | 3.072121 | 0.020091 | 186.509497 | 1.0598 | 1.1177 | 1,496 | 0 |
| exAL | Selected | 0.521927 | 0.006666 | 0.135613 | 1.0117 | 1.0283 | 5,135 | 0 |

Relative to baseline, the selected AL prior improves mean score by 3.06%, mean
worst-band fit MAE by 83.09%, and mean score-interval width by 79.44%. The
selected exAL prior improves those quantities by 83.01%, 99.93%, and 66.82%,
respectively. Selected scores are lower in all three contexts for both
likelihoods. AL score intervals are nonoverlapping in one of three contexts;
exAL intervals are nonoverlapping in all three.

All 36 chains contain finite draws, use sigma support `(0,Inf)`, and have
identical target and effective-sampler hashes within each three-chain cell.
Selected-arm functional pathology is false. One exact latent-tail fallback was
used by a baseline exAL chain and completed successfully. Precision repairs are
recorded in `mcmc_summary.csv`; none occurred in the selected exAL arm.

The selected exAL prior increases raw pre-contract crossings even though all
contract crossings and canonical-action raw crossings are zero. That remains a
review item for protected confirmation and prevents an immediate article claim.
The pathological baseline exAL context also makes its aggregate mean unusually
large; cell-level results remain the authoritative evidence.

## Verification evidence

Local pinned-R regression log SHA-256:
`fc8caf0d063d5bcc8268a2992a20e13febc5542a7f991992ab7dd6e647d232bc`.

Jerez pinned-R regression log SHA-256:
`ac9b8997d7a4a279d83332215ddfae249d46a1da93bef63ac9f12fcbf4e5d245`.

Both runs passed the same eleven focused and inherited test files, including
35 support-redraw expectations, 66 V8 expectations, 49 V7 expectations, 20
source-guard checks, and five source-guard mutation rejections. Shell syntax,
Git diff checks, clean-worktree checks, AL kernel regression, exact-M0 dispatch,
recursive-design, oracle, and fixed-backbone provenance checks passed.

Key runtime hashes:

| Artifact | SHA-256 |
|---|---|
| Frozen qualification arms | `3183d48d6abce43b896ec829ac5beffb851d1dcc681221c3a18e8d63949353ec` |
| Frozen qualification selection | `08cb12d65e622bb576a8162ff5ca997c37eeb8ae596a7c87f5393742741ab2e0` |
| MCMC plan | `ef5ed9e5228cab7d63d0aba046f556c37de33d90b06dfe185fa0c07f16d692f4` |
| MCMC score plan | `1804da5a27c94a409ef85a13f5c86898c769efc1cbe0a490533d49b1bd23a342` |
| MCMC summary | `ede8db28f90e8503311319a3f7712cfd3ed18c773f712054745a9a25fee6ebdb` |
| Score summary | `d4999e8f93349d34a206c77274336443be3998d12cf5857d684b1b4dcb4a59b0` |
| Prior verdict | `a1ba5b52af66fdde7a77e0d0b713b3d90bb5eecc0d559b14a53e60c772a958aa` |
| Final decision | `24c518890a8d46b06598fa8a3792e2356d8e2346d4df23107858f755cc98ad2b` |
| Transfer inventory | `c51ff870bba94fdb84f7329bcbde6c9eb0b801a2b4be5f5c828bd873a383e5ec` |

The transfer inventory independently verifies 2,886 files and 574,215,373
bytes. The ignored runtime occupies approximately 558 MiB on Jerez. No
scientific R process or V12 tmux session remains active after closeout.

## Repository and publication boundary

The V12 commit changes exactly nine paths: two R modules, one contract, one
launcher, two focused tests, this plan's source-manifest lineage, the source
guard, and the V12 plan. Runtime output remains excluded under
`application/cache/`. No article, table, figure, bibliography, main, Overleaf,
or unrelated lane file changed. There are no article-safe files to publish from
this lane yet.

## Required next action

Both selected priors qualify for a separately frozen, model-specific protected
confirmation. That confirmation must use fresh protected seeds and its own
predeclared contract. It must evaluate score stability, fit, interval width,
raw and contract crossings, and the selected exAL crossing increase. No article
promotion or integration is authorized before that confirmation closes.

`NOT_READY_FOR_ARTICLE_INTEGRATION`
