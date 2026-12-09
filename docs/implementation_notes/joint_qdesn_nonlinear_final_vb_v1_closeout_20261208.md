# Nonlinear Final Seven-Level VB Closeout

## Terminal state

The selected `nonlinear_reservoir_friendly` model completed its final
seven-level VB refit on 2026-12-09. All four independent/joint and AL/exAL
cells are finite, the twelve-chain MCMC plan is frozen, and the runtime state
is `FINAL_VB_COMPLETE_MCMC_FROZEN_NOT_LAUNCHED`.

This lane did not compute a protected forecast score, launch MCMC, reopen
selection, edit article assets, merge `main`, or publish Overleaf.

## Frozen identities

| Item | Value |
|---|---|
| Scientific worktree | `/data/jaguir26/local/src/Article-Q-DESN---Version-2__wt__joint_nonlinear_r1a_v1_20261207` |
| Scientific branch | `work/joint-qdesn-nonlinear-r1a-v1-20261207` |
| Scientific HEAD | `1694af33d5da5179d3108a919927550a96be7a91` |
| Control worktree | `/data/jaguir26/local/src/Article-Q-DESN---Version-2__wt__joint_nonlinear_final_vb_v1_20261208` |
| Control branch | `work/joint-qdesn-nonlinear-final-vb-v1-20261208` |
| Production control commit | `131ce61b7d995010095c753447a21751a65b3e31` |
| Runtime scenario | `application/cache/joint_qdesn_nonlinear_rhs_frontier_v1_20261209/scenarios/nonlinear_reservoir_friendly` in the scientific worktree |
| Runtime policy | R 4.6.0, physical core `1:1`, one BLAS thread, 24 physical cores reserved at launch |

The production preflight pinned the S1 decision and selected row, T1
architecture manifest, S1 challenger registry, source campaign contracts, and
canonical article seed. The runtime contains the full 2,290-row frozen
context, but final VB used only the 1,300 development rows and consumed zero
protected evaluation rows.

## Preserved contract

The packet uses architecture
`nonlinear_reservoir_friendly__aoa_v1_0773`: four layers with widths
`8;13;19;24`, all 64 states retained, one response lag, no exogenous lags,
and reservoir seed `202609250`. The readout contains only an intercept and all
states from every layer. It excludes raw inputs and performs no state
reduction.

The Gaussian RHS scale is `0.01`, the quantile RHS scale is `0.1`, and the
slab is learned. Its positive final-VB initialization is
`zeta2=0.121259711999946`. Joint anchor and adjacent-difference blocks use the
declared `selected_learned_slab_anchor_innovation_v1` translation. This is an
identity-preserving translation of the selected S1 prior, not additional
tuning. The canonical fixture uses seed `202607209`, 1,300 fitting rows, and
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
longest component was independent structured exAL at `tau=0.95`, with 97
iterations. The complete serial fit took 299.75 seconds. The launch had 433
GiB available memory and 172 GiB free on `/data`.

## Training-fit audit

| Model | Structure | Family | Fit MAE | Fit RMSE | Raw crossings | Contract crossings |
|---|---|---|---:|---:|---:|---:|
| Independent QDESN | independent | AL | 0.0955420 | 0.1267219 | 0 | 0 |
| Independent exQDESN | independent | exAL | 0.1524148 | 0.1935495 | 0 | 0 |
| Joint MQ-QDESN | joint | AL | 0.0906046 | 0.1203025 | 0 | 0 |
| Joint exMQ-QDESN | joint | exAL | 0.1518924 | 0.1924552 | 0 | 0 |

These are development-window oracle quantile-path diagnostics, not protected
forecast scores. AL has the stronger fit. The exAL cells are weaker,
particularly at the upper two levels, but are finite, coherent, warning-free,
and nonpathological. They therefore advance unchanged to exact-M0 MCMC so the
protected recursive forecast can determine whether the fit difference is
predictively material.

## Frozen MCMC continuation

The plan contains three chains for each of four model cells. AL uses 2,000
iterations, 500 burn-in iterations, thinning by two, and the corrected
positive unbounded scale update on `(0, Inf)`. exAL uses 4,000 iterations,
1,000 burn-in iterations, thinning by two, and exact M0
(`M0_v_collapsed_support_logit`). The learned-slab inverse-gamma update with
shape `2` and rate `4` is preserved; `0.121259711999946` is only its positive
initializer. Scalar mixing is review evidence rather than an automatic hard
gate, while finite compatible draws, stable score and quantile functionals,
and zero contract crossings remain mandatory.

## Hash receipts

| Artifact | SHA-256 |
|---|---|
| Final-VB module | `27b48065643a0d0f64eb60a843f48873cf1d5aca7bb7c301c4bbe59b622edc03` |
| Source manifest | `7359018bd6a904c6d4becf93b2c5f9170a327ef77af23ff9859dcb9025bd64d4` |
| Selected specification | `c4ddc2877e78dd76f95be77b8afeb1f2c7f0d2d155ffe9692007d748e7cbec7f` |
| Canonical fixture | `8d0a9085a3d2e06b09ac2638e39af1fd6b2fecf079c99400301a5002fcebc142` |
| Pure-DESN design | `1c226fd8f53f2c75324918ca0ed4986318c1d10554c5144cfaaa9a696388d693` |
| Joint-prior translation | `d337a8ac596cf9f15d2cb48f5747ca5e5212fa85cb1821156d762ff7664e7ae4` |
| VB packet | `7194277bebf1c4553ea8a022b6eb035bbe2180a61c39b373f71451ba6b7c12bd` |
| Component summary | `45ada3425b6bcf326ddca1f923e54c69e80b4a5c6382866436dc721ed681ea68` |
| Fit summary | `749857369240676d72db955d2195c4b83b8809dec4fadc8bb6a45c555d503098` |
| MCMC plan | `cc8b2664cdb14c5f1ca03aed7aeef8b646a3eadd96446ee9fc02ea6b39b49673` |
| VB decision | `50903896580b53cc65e3dec63e22e89d15e82bf4a92bedcfb78f5ec7199855ed` |
| Final manifest | `f194689c31e7e27d81c2d0c57595bc995054cdfab99dff4471f5663645be6e8a` |

The retained ignored runtime is approximately 5.9 MiB across the final packet
and atomic worker directory. All six worker-manifest entries and all nine
final-manifest entries independently verify by size and SHA-256.

## Next action

Bind one separate continuation to this closeout for the twelve fresh chains,
eight DGP-oracle shards, and eight VB/MCMC score cells. Preserve the selected
architecture, learned-slab target, posterior-predictive-mixture forecast
operator, independent product-posterior coupling, and seven-level score
quadrature. Do not reopen selection or integrate this intermediate result.
Integration remains deferred until every scenario is closed and the combined
packet is reviewed.
