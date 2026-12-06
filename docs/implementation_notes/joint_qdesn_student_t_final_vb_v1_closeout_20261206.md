# Student-t Final Seven-Level VB Closeout

## Terminal state

The selected Student-t model completed its final seven-level VB refit. All four
independent/joint and AL/exAL cells are finite, the twelve-chain MCMC plan is
frozen, and the runtime state is
`FINAL_VB_COMPLETE_MCMC_FROZEN_NOT_LAUNCHED`.

This lane did not compute a protected forecast score, launch MCMC, reopen
screening, edit article assets, merge `main`, or publish Overleaf.

## Frozen identities

| Item | Value |
|---|---|
| Scientific worktree | `/data/jaguir26/local/src/Article-Q-DESN---Version-2__wt__joint_student_t_location_scale_v1_20261204` |
| Scientific branch | `work/joint-qdesn-student-t-location-scale-v1-20261204` |
| Scientific HEAD | `31460efca76482ca596112e6d12a0e20d21b158f` |
| Control worktree | `/data/jaguir26/local/src/Article-Q-DESN---Version-2__wt__joint_student_t_final_vb_v1_20261206` |
| Control branch | `work/joint-qdesn-student-t-final-vb-v1-20261206` |
| Production control commit | `2f97bc75821fd2948616c2c0c139d2e6d1e9f8fc` |
| Runtime scenario | `application/cache/joint_qdesn_student_t_rhs_frontier_v2_20261205/scenarios/student_t_location_scale` in the scientific worktree |
| Runtime policy | R 4.6.0, one pinned physical core, one BLAS thread |

The preflight pinned the S1 decision and selected row, T1 manifest, S1
challenger architecture registry, source campaign contracts, and canonical
article seed. The five S1 challenger fixture rows collapsed to one unique
architecture before design construction.

## Preserved contract

The packet uses architecture
`student_t_location_scale__aoa_local1_v1_0741`: four layers with widths
`22;14;14;22`, all 72 states retained, one response lag, no exogenous lags,
and reservoir seed `202609250`. The readout contains only an intercept and all
states from every layer. It excludes raw inputs and performs no state
reduction.

The Gaussian and quantile RHS scales are both `100`; the slab is fixed at
`zeta2=0.01`. Joint anchor and adjacent-difference blocks use the declared
`selected_fixed_slab_anchor_innovation_v1` translation. The canonical fixture
uses seed `202607204`, 1,300 fitting rows, and 990 later evaluation rows.

## Execution health

| Gate | Expected | Observed | Failed | Status |
|---|---:|---:|---:|---|
| Gaussian RHS initializer | 1 | 1 | 0 | pass |
| Independent AL components | 7 | 7 | 0 | pass |
| Independent structured-exAL components | 7 | 7 | 0 | pass |
| Joint AL components | 1 | 1 | 0 | pass |
| Joint structured-exAL components | 1 | 1 | 0 | pass |
| Total VB components | 17 | 17 | 0 | pass |
| Final model cells | 4 | 4 | 0 | pass |
| Warnings | 0 | 0 | 0 | pass |
| Protected score rows consumed | 0 | 0 | 0 | pass |
| Frozen MCMC workers | 12 | 12 planned | 0 | not launched |

All 17 components converged under the frozen 500-iteration, `1e-3` rule. The
longest component was independent exAL at `tau=0.95`, with 51 iterations. The
complete serial fit took 285.7 seconds on physical core 24.

## Training-fit audit

| Model | Structure | Family | Fit MAE | Fit RMSE | Raw crossings | Contract crossings |
|---|---|---|---:|---:|---:|---:|
| Independent QDESN | independent | AL | 0.0382176 | 0.0505875 | 0 | 0 |
| Independent exQDESN | independent | exAL | 0.1331332 | 0.1602592 | 0 | 0 |
| Joint MQ-QDESN | joint | AL | 0.0502659 | 0.0637931 | 0 | 0 |
| Joint exMQ-QDESN | joint | exAL | 0.1344877 | 0.1619750 | 0 | 0 |

These are development-window oracle quantile-path diagnostics, not final
forecast scores. AL has the stronger fit. The exAL cells are weaker but finite,
coherent, warning-free, and nonpathological, so they correctly advance to
exact-M0 MCMC for the protected forecast comparison.

## Frozen MCMC continuation

The plan contains three chains for each of four model cells. AL uses 2,000
iterations, 500 burn-in iterations, thinning by two, and the corrected positive
unbounded scale update. exAL uses 4,000 iterations, 1,000 burn-in iterations,
thinning by two, and exact M0 (`M0_v_collapsed_support_logit`). The fixed
`zeta2=0.01` contract is preserved for independent and joint targets.

## Hash receipts

| Artifact | SHA-256 |
|---|---|
| Final-VB module | `e0ebc04a91b183dc6babbef980cd20d81466169cbd05be38db403d7020d057c3` |
| Source manifest | `275a76e8b04612655b35cc6400212294131be7738a2cd730d2312d67fbc5aa00` |
| Selected specification | `eb66f6653db22425f0a67aeeeccacbd9c27c9884fc10b27fed0eb7508c6551d5` |
| Canonical fixture | `13cb679d68fed76b4bf62883c169050e3ee43b75f41231af3125010c16a98f31` |
| Pure-DESN design | `8a9efc8dea27918de2c0ec07cc650cb14490daea1795442bd8330656a14bef48` |
| Joint-prior translation | `c1fdaac50b8b9b080024a72466cff951407f330058fc28e527d831aa42475a59` |
| VB packet | `201d112dcbc311ee36b893b3f8d85eab725db328773ebb40dbd251591b044cf3` |
| Component summary | `be13966fada4585929ebf89be55d9e2d5654b7b7898ebe9f6ec45a1554c2e52a` |
| Fit summary | `366954af2a038be17c8bd4826a53937dbfb95d11e06e651b87719a24337084b7` |
| MCMC plan | `000c934ffb263582236dac672826a8b0417b29c4d4d9d0ca1d2c6adc443fe431` |
| VB decision | `8b8b0b7b0db592c910268f07f07ad3bd5a3601b81f088c8f919afdef0e6d912d` |
| Final manifest | `5414b912e1c1da9f79712603e08964080ba82d3207f6e8452acd9505dd8f9d00` |

The retained ignored runtime is approximately 6.5 MiB across the final packet
and atomic worker directory. All final-manifest entries verify by size and
SHA-256.

## Next action

Create one separate continuation for the twelve fresh chains, eight DGP-oracle
shards, and eight VB/MCMC score cells. Preserve the selected architecture,
fixed-slab prior, posterior-predictive-mixture forecast operator, independent
product-posterior coupling, and seven-level score quadrature. Do not reopen
selection or integrate this intermediate result. Integration remains deferred
until every scenario is closed and the combined packet is reviewed.
