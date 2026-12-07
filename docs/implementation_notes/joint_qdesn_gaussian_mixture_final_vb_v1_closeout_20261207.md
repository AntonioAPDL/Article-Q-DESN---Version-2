# Gaussian-mixture Final Seven-Level VB Closeout

## Terminal state

The selected Gaussian-mixture model completed its final seven-level VB refit.
All four independent/joint and AL/exAL cells are finite, the twelve-chain MCMC
plan is frozen, and the runtime state is
`FINAL_VB_COMPLETE_MCMC_FROZEN_NOT_LAUNCHED`.

This lane did not compute a protected forecast score, launch MCMC, reopen
screening, edit article assets, merge `main`, or publish Overleaf.

## Frozen identities

| Item | Value |
|---|---|
| Scientific worktree | `/data/jaguir26/local/src/Article-Q-DESN---Version-2__wt__joint_gaussian_mixture_r1a_v1_20261206` |
| Scientific branch | `work/joint-qdesn-gaussian-mixture-r1a-v1-20261206` |
| Scientific HEAD | `dac5ac0bf680847d8f548e857fafdd4e8a4d84c6` |
| Control worktree | `/data/jaguir26/local/src/Article-Q-DESN---Version-2__wt__joint_gaussian_mixture_final_vb_v1_20261207` |
| Control branch | `work/joint-qdesn-gaussian-mixture-final-vb-v1-20261207` |
| Production control commit | `38cb724fb59f207f5bb7c9d8036a21b59d5c5221` |
| Runtime scenario | `application/cache/joint_qdesn_gaussian_mixture_rhs_frontier_v1_20261206/scenarios/gaussian_mixture_bridge` in the scientific worktree |
| Runtime policy | R 4.6.0, one pinned physical core, one BLAS thread |

## Preserved contract

The packet uses architecture `gaussian_mixture_bridge__aoa_v1_0452`: one
layer with 48 states, all 48 states retained, one response lag, no exogenous
lags, and reservoir seed `202609250`. The readout contains only an intercept
and all reservoir states. It excludes raw inputs and performs no state
reduction.

The Gaussian and quantile RHS scales are both `100000`; the slab is fixed at
`zeta2=0.01`. Joint anchor and adjacent-difference blocks use the declared
`selected_fixed_slab_anchor_innovation_v1` translation. The canonical fixture
uses seed `202607203`, 1,300 fitting rows, and 990 later evaluation rows.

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
longest component was independent exAL at `tau=0.95`, with 75 iterations. The
complete serial fit took 222.8 seconds on physical core 31.

## Training-fit audit

| Model | Structure | Family | Fit MAE | Fit RMSE | Raw crossings | Contract crossings |
|---|---|---|---:|---:|---:|---:|
| Independent QDESN | independent | AL | 0.0355963 | 0.0462386 | 0 | 0 |
| Independent exQDESN | independent | exAL | 0.1461826 | 0.1687727 | 0 | 0 |
| Joint MQ-QDESN | joint | AL | 0.0377294 | 0.0489915 | 0 | 0 |
| Joint exMQ-QDESN | joint | exAL | 0.1464819 | 0.1686782 | 0 | 0 |

These are development-window oracle quantile-path diagnostics, not final
forecast scores. AL has the stronger fit. The exAL cells are weaker but finite,
coherent, warning-free, and nonpathological, so they correctly advance to
exact-M0 MCMC for the protected forecast comparison.

## Frozen MCMC continuation

The plan contains three chains for each of four model cells. AL uses 2,000
iterations, 500 burn-in iterations, thinning by two, and the corrected
positive unbounded scale update. exAL uses 4,000 iterations, 1,000 burn-in
iterations, thinning by two, and exact M0
(`M0_v_collapsed_support_logit`). The fixed `zeta2=0.01` contract is preserved
for independent and joint targets.

## Hash receipts

| Artifact | SHA-256 |
|---|---|
| Final-VB module | `d819b4b23ed23f07abb155b27f4189f098438818db47fea9d6ab7bc35cd760a7` |
| Source manifest | `bd1406744d14592047459a260b5486b02b865c7506bfa363924e0ee407576dd9` |
| Selected specification | `8575b612635e3549125f5900126223c4b50a71d9fd1060fdb0a8e271e0c9597d` |
| Canonical fixture | `b35d482394424837fd9cb1fac66cb37102257c7b5dcbdf776cac5bebb68b5f7e` |
| Pure-DESN design | `aacb3d0fb05c6690a091c1e7fc0a9d8bdb3dec1c533a70dc84cc2a80d104c556` |
| Joint-prior translation | `545c2dbf03948dae0bc2dd431101e1384763b36840c1e09328fa3d5c3ddaae3e` |
| VB packet | `fbd084dad71bf6ac85da28600f7839804170fdfe56016387d6b3d08c181ae5e7` |
| Component summary | `6d82bc4fa4356bcbd99a11172c3b694759a7af5eb20bca9b3da3081cd0b8109a` |
| Fit summary | `4d139ba443b6cedf607844602af237033aa8039050b602b1c3e681e63eaf2d95` |
| MCMC plan | `1afd24be93759afabbe869513944fe49011663d4b07c5c9ddf86a0fbfbc36f84` |
| VB decision | `8b8b0b7b0db592c910268f07f07ad3bd5a3601b81f088c8f919afdef0e6d912d` |
| Final manifest | `3ae29f9d21d8e3cd70005bdf05fdf9f1c831d3340955a99780e191113a9ea893` |

All final-manifest entries verify by size and SHA-256.

## Next action

Create one separate continuation for the twelve fresh chains, eight
DGP-oracle shards, and eight VB/MCMC score cells. Preserve the selected
architecture, fixed-slab prior, posterior-predictive-mixture forecast operator,
independent product-posterior coupling, and seven-level score quadrature. Do
not reopen selection or integrate this intermediate result. Integration remains
deferred until every scenario is closed and the combined packet is reviewed.
