# Asymmetric-Laplace-Tail Final Seven-Level VB Closeout

## Frozen scope and terminal state

This lane completed the selected asymmetric-Laplace-tail model's final
seven-level VB refit. It retained the S1-selected architecture and prior
profile, fitted all four independent/joint and AL/exAL model cells, and froze
the twelve-chain MCMC plan. It did not score the protected evaluation window,
launch MCMC, edit an article file, integrate to `main`, or publish Overleaf.

The terminal state is
`FINAL_VB_COMPLETE_MCMC_FROZEN_NOT_LAUNCHED`. The final VB packet is complete;
MCMC and DGP-integrated scoring remain a separate continuation.

## Source identities

| Item | Frozen value |
|---|---|
| Scientific worktree | `/data/jaguir26/local/src/Article-Q-DESN---Version-2__wt__joint_asymmetric_tail_r1a_v1_20261203` |
| Scientific branch | `work/joint-qdesn-asymmetric-tail-r1a-v1-20261203` |
| Scientific HEAD | `4fae1006d8b67622c61853e05d085e8fb32e0165` |
| Control worktree | `/data/jaguir26/local/src/Article-Q-DESN---Version-2__wt__joint_asymmetric_tail_final_vb_v1_20261204` |
| Control branch | `work/joint-qdesn-asymmetric-tail-final-vb-v1-20261204` |
| Production control commit | `663a2f3b4132151fcdf2962581377d32beed090c` |
| Runtime root | `application/cache/joint_qdesn_asymmetric_tail_r1a_v1_20261203/scenarios/asymmetric_laplace_tail` in the scientific worktree |
| Runtime | R 4.6.0, one pinned numerical thread |

## Preserved selection contract

The packet uses architecture `asymmetric_laplace_tail__aoa_v1_1770`: two
reservoir layers of widths `12;12`, three response lags, leakage
`0.9995;0.5723149445`, spectral radii `0.999;0.4531566038`, recurrent
sparsity `0.001;0.001`, input sparsity `0.1;0.1`, and input scale `0.03`.
The readout contains an intercept and all reservoir layers, with no raw input
term.

The Gaussian RHS scale is `1e5`; every quantile RHS scale is `1e6`; and the
slab remains learned. The joint anchor and adjacent-difference blocks use the
predeclared `selected_learned_slab_anchor_innovation_v1` translation. This is
an identity translation of the selected scale and learned-slab mode, not a
fresh joint-prior search.

The canonical fixture uses seed `202607205`, 1,300 development rows, and 990
later evaluation rows. Evaluation rows were materialized only after S1 was
frozen and were not scored or used to alter the model in this stage.

## Execution health

| Gate | Expected | Observed | Failed | Status |
|---|---:|---:|---:|---|
| Gaussian RHS components | 1 | 1 | 0 | pass |
| Independent AL components | 7 | 7 | 0 | pass |
| Independent exAL components | 7 | 7 | 0 | pass |
| Joint AL components | 1 | 1 | 0 | pass |
| Joint exAL components | 1 | 1 | 0 | pass |
| Total VB components | 17 | 17 | 0 | pass |
| Model cells | 4 | 4 | 0 | pass |
| Frozen MCMC workers | 12 | 12 planned | 0 | not launched |

All 17 components are finite and carry convergence labels under the frozen
500-iteration, `1e-3` VB rule. The longest component was independent exAL at
the 0.95 level with 51 iterations. No component emitted a warning.

## Training-fit audit

| Model | Structure | Family | Fit MAE | Fit RMSE | Raw crossings | Contract crossings |
|---|---|---|---:|---:|---:|---:|
| Independent QDESN | independent | AL | 0.0716370 | 0.1020919 | 0 | 0 |
| Independent exQDESN | independent | exAL | 0.1107780 | 0.1850730 | 0 | 0 |
| Joint MQ-QDESN | joint | AL | 0.0659276 | 0.0955451 | 0 | 0 |
| Joint exMQ-QDESN | joint | exAL | 0.1129487 | 0.1848157 | 0 | 0 |

These are oracle quantile-path recovery diagnostics on the development data,
not protected forecast scores. Joint AL has the smallest development RMSE.
The weaker exAL development fits remain finite and coherent and therefore
advance under the frozen contract; the final forecast score, not this table,
decides their empirical value.

## MCMC plan frozen for continuation

The plan contains three chains for each of four model cells. AL uses 2,000
iterations, 500 burn-in iterations, thinning by two, and positive unbounded
scale support. exAL uses 4,000 iterations, 1,000 burn-in iterations, thinning
by two, and exact M0 (`M0_v_collapsed_support_logit`). All chains preserve the
selected learned-slab initialization. No MCMC artifact exists in this lane.

## Hash receipts

| Artifact | SHA-256 |
|---|---|
| Final-VB module | `2443f5b1f16c07fc82351d4e6d6832fb20292da10f3a88052cd84751ca88fcf1` |
| Source manifest | `6e3db16e44deaf9248bca2fcef3f4748e1fc25c8eaa62870704cc15029fcf136` |
| Selected specification | `fcf76192339764771722c2eb3b9e23967ed9e5048051ef00bb23d817183eeb6f` |
| Design | `d3b24a6bc989fc6c9bd7dc9ac2c07752ca0965dbd8ecfc331dae698a371b1e5e` |
| Joint-prior translation | `766a52202eb966b65fd7be5752c925ef1b9e9eda27e987f21bfb26e82a970754` |
| VB component summary | `ef49a90876042ddefc6879a29fe78453d6142f4f6b521637003f1fc64153eb2d` |
| VB fit summary | `3cda315168c3b764ed090d37f7c4f56c28122d32202b4163aee64a80a32433d` |
| MCMC plan | `27d08445ae4d4562e55846685a39309bd51123610c531497512dc63861761dfa` |
| VB decision | `50903896580b53cc65e3dec63e22e89d15e82bf4a92bedcfb78f5ec7199855ed` |
| VB final manifest | `82476a4f9b475f55c3641bfabc441322c3d4c700b7fe470d5673a7aa8b501f71` |
| Manifest verification | `c1171787ecb5b2b9ee6ffc9f2cf381eb5c2e9ae66550fd4b304858c4e58aa64a` |

The ignored final packet is approximately 1.8 MiB and its worker directory is
approximately 184 KiB. Both remain retained in the scientific worktree.

## Verification completed

- final-VB focused test: 22 checks, including the completed production root;
- exact-additive source guard: 38 checks;
- predecessor S1 regression: 16 checks;
- final manifest verification: 9 of 9 artifacts exist and match size and hash;
- launcher syntax and `git diff --check`: pass.

## Next action and boundary

Create one continuation from this closeout for all twelve planned chains,
eight DGP-oracle shards, and eight VB/MCMC score cells. Preserve the four model
cells, selected architecture, priors, recursive posterior-predictive-mixture
operator, seven-level quadrature, and independent product-posterior coupling.
Do not reuse regime-shift workers, reopen screening, or use protected outcomes
to change the MCMC target.

This closeout is ready for the MCMC-and-score continuation. It is not an
article or integration packet.

`NOT_READY_FOR_INTEGRATION`
