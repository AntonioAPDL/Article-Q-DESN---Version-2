# Laplace Bridge Final Seven-Level VB Closeout

## Terminal state

The selected `laplace_bridge` model completed its final seven-level VB refit
on 2026-12-10. All four independent/joint and AL/exAL cells are finite, the
twelve-chain MCMC plan is frozen, and the runtime state is
`FINAL_VB_COMPLETE_MCMC_FROZEN_NOT_LAUNCHED`.

This lane did not compute a protected forecast score, launch MCMC, reopen
selection, edit article assets, merge `main`, or publish Overleaf.

## Frozen identities

| Item | Value |
|---|---|
| Scientific worktree | `/data/jaguir26/local/src/Article-Q-DESN---Version-2__wt__joint_laplace_r1a_v1_20261209` |
| Scientific branch | `work/joint-qdesn-laplace-r1a-v1-20261209` |
| Scientific HEAD | `613b0c0bccbc60878a2f15863ca6e34ae240bb85` |
| Control worktree | `/data/jaguir26/local/src/Article-Q-DESN---Version-2__wt__joint_laplace_final_vb_v1_20261210` |
| Control branch | `work/joint-qdesn-laplace-final-vb-v1-20261210` |
| Production control commit | `15d84fbafd0017b3ea949c3d88baf658dd819b73` |
| Runtime scenario | `application/cache/joint_qdesn_laplace_rhs_frontier_v1_20261210/scenarios/laplace_bridge` in the scientific worktree |
| Runtime policy | R 4.6.0, physical CPU 16, one BLAS thread, 26 physical cores unclaimed at launch |

The production preflight pinned the S1 decision and selected row, T1
architecture manifest, S1 challenger registry, source campaign contracts, and
canonical article seed. Final VB used only the 1,300 development rows and
consumed zero protected evaluation rows.

## Preserved contract

The packet uses architecture `laplace_bridge__aoa_local1_v1_0577`: four layers
with widths `12;12;12;12`, all 48 states retained, three response lags, no
exogenous lags, and reservoir seed `202609250`. The readout contains only an
intercept and all states from every layer. It excludes raw inputs and performs
no state reduction.

The Gaussian and quantile RHS scales are both `0.01`, with fixed slab scale
`zeta2 = 0.1`. Joint anchor and adjacent-difference blocks use the declared
`selected_fixed_slab_anchor_innovation_v1` translation. This is an
identity-preserving translation of the selected S1 prior, not additional
tuning. The canonical fixture uses seed `202607202`, 1,300 fitting rows, and
990 later evaluation rows.

## Execution health

| Gate | Expected | Observed | Failed | Status |
|---|---:|---:|---:|---|
| Gaussian RHS initializer | 1 | 1 | 0 | pass |
| Independent AL components | 7 | 7 | 0 | pass |
| Independent structured-exAL components | 7 | 7 | 0 | pass |
| Joint AL components | 1 | 1 | 0 | pass |
| Joint structured-exAL components | 1 | 1 | 0 | pass |
| Total VB components | 17 | 17 | 0 | pass |
| Finite components | 17 | 17 | 0 | pass |
| Converged components | 17 | 17 | 0 | pass |
| Final model cells | 4 | 4 | 0 | pass |
| Warnings | 0 | 0 | 0 | pass |
| Protected score rows consumed | 0 | 0 | 0 | pass |
| Frozen MCMC workers | 12 | 12 planned | 0 | not launched |

All 17 components converged under the frozen 500-iteration, `1e-3` rule. The
longest component was independent structured exAL at `tau = 0.95`, with 98
iterations. The complete serial fit took 225.73 seconds. The launch had 453
GiB available memory and 166 GiB free on `/data`.

## Training-fit audit

| Model | Structure | Family | Fit MAE | Fit RMSE | Raw crossings | Contract crossings |
|---|---|---|---:|---:|---:|---:|
| Independent QDESN | independent | AL | 0.061222 | 0.081163 | 0 | 0 |
| Independent exQDESN | independent | exAL | 0.120816 | 0.158907 | 0 | 0 |
| Joint MQ-QDESN | joint | AL | 0.057309 | 0.073849 | 0 | 0 |
| Joint exMQ-QDESN | joint | exAL | 0.122648 | 0.160005 | 0 | 0 |

These are development-window oracle quantile-path diagnostics, not protected
forecast scores. AL has the stronger fit. The exAL cells are weaker but finite,
coherent, warning-free, and nonpathological, so they advance unchanged to
exact-M0 MCMC.

## Frozen MCMC continuation

The plan contains three chains for each of four model cells. AL uses 2,000
iterations, 500 burn-in iterations, thinning by two, and the corrected
positive unbounded scale update on `(0, Inf)`. exAL uses 4,000 iterations,
1,000 burn-in iterations, thinning by two, and exact M0
(`M0_v_collapsed_support_logit`). Scalar mixing is review evidence rather than
an automatic hard gate; finite compatible draws, stable score and quantile
functionals, and zero contract crossings remain mandatory.

## Hash receipts

| Artifact | SHA-256 |
|---|---|
| Final-VB module | `a54fef79fde8783377e694b6f926d414e20004b21f953f91e5d3b4a61f33bec7` |
| Source manifest | `6580fbac09cd44042ad9394e8b48bca30404bce49aa6ed5ae48ef5f5215549bd` |
| Selected specification | `68cdd3cc5ec7444071be4c8834a1c6b7c8608cbec8ec8cdad941815d3d29e59f` |
| Canonical fixture | `0e3ea4fc774aba76a5cf3d63fac9030a1c34b0f898eddfc172bd1721881a02ca` |
| Pure-DESN design | `7144c18663b4760ce8c920ab910803286c2f9b2517d3347dfd2ba5cf0ddf2237` |
| Joint-prior translation | `432e635f1f079eb4fc2e5bb73276377612af0101e7cf203380c8b3743d34cf2d` |
| VB packet registry | `fbfcd92cb26f5aa83b40ffc2b258968d459f4f79cc0d3b99115cf6b8b168ac9a` |
| Component summary | `5c38ebabbfdc81ef681945e66733e2af89a2a370e582892ea92dcdccb86fcd90` |
| Fit summary | `b4a4bad191272f2a4500d692bcba312e94737b19d7bdb5a43b97e9e671f3238d` |
| MCMC plan | `26a8185efc2c75c8e6023ebc9d2497c31c253ae1f9b7368630643ed56b73fdf7` |
| VB decision | `8b8b0b7b0db592c910268f07f07ad3bd5a3601b81f088c8f919afdef0e6d912d` |
| Final manifest | `18e2c257bcef5c7f86c835efdd82557a8186daafc6839d9a8990fc2fa329b8f1` |

All six worker-manifest entries and all nine final-manifest entries
independently verify by size and SHA-256.

## Next action

Bind one separate continuation to this closeout for the twelve fresh chains,
eight DGP-oracle shards, and eight VB/MCMC score cells. Preserve the selected
architecture, fixed-slab target, posterior-predictive-mixture forecast
operator, independent product-posterior coupling, and seven-level score
quadrature. Do not reopen selection or integrate this intermediate result.
