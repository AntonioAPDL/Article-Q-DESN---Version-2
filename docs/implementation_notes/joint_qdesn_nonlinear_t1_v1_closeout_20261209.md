# Nonlinear T1 tail-qualification closeout

## Scope and identity

This closeout records lower- and upper-tail AL qualification for
`nonlinear_reservoir_friendly`. It does not open protected evaluation rows,
run S1, fit final VB or MCMC, modify article assets, or authorize integration.

- Scientific source branch: `work/joint-qdesn-nonlinear-r1a-v1-20261207`
- Scientific source HEAD: `1694af33d5da5179d3108a919927550a96be7a91`
- T1 control branch: `work/joint-qdesn-nonlinear-t1-v1-20261208`
- Execution commit: `e43bb184172698ecf574fcda275e33e478d427f9`
- T1 source-manifest SHA-256:
  `9717d50c02f29d7cf594130fe45ca603361ec9bee814d0bc1b46b412b7f74851`
- Frozen T1 worker-plan SHA-256:
  `efbfadd09df0bc8d9cb98ff46587a29f894e6442aabfe9355dad8d381ecce17a`
- Final manifest SHA-256:
  `b7411ab48b283bebb1e6ca87cbe75b5d1acc4a13b06707c63e4a2437b43f892e`

The focused test passed 20 checks. The exact additive source guard passed 36
checks and three mutation rejections. A real production-root preflight passed
against the frozen scientific worktree and the verified M1 closeout before any
oracle or tail fit ran.

## Execution result

Three origin-marginal oracle workers completed before the production sentinel.
The sentinel passed and was bound to the execution commit, module hash, and
worker artifact manifest. The full launch used 12 distinct physical cores and
left 13 physical cores free. All numerical libraries used one thread. At full
launch, `/data` had 173 GiB free and 433 GiB memory was available.

| Gate | Result |
| --- | ---: |
| Oracle workers | 3 / 3 complete |
| T1 workers | 54 / 54 complete |
| Failed or contract-disqualified workers | 0 |
| Paired contexts | 27 |
| Fit-capable profiles | 1 |
| Selected profiles | 1 |
| Raw / contract crossing pairs | 0 / 0 |
| Convergence / particle review contexts | 0 / 0 |
| Protected rows opened | 0 |
| Article updates | 0 |

All 54 worker artifact manifests were independently recomputed: 432 artifacts
matched by size and SHA-256. Every entry in the 10-row final manifest also
matched independently.

## Scientific result

T1 selected `m1_rank03_scale07`, based on architecture
`nonlinear_reservoir_friendly__aoa_v1_0773`. It uses four reservoir layers with
widths `8;13;19;24`, one response lag, AL `tau0 = 0.1`, and learned slab scale.
The three-level DGP-expected score averaged `0.4279816866` across all nine fresh
contexts.

| Quantity | Mean | Worst |
| --- | ---: | ---: |
| Lower-tail training MAE | 0.105206 | 0.116269 |
| Median training MAE | 0.052377 | 0.059035 |
| Upper-tail training MAE | 0.145000 | 0.194538 |
| Lower-tail horizon-one MAE | 0.104215 | 0.123174 |
| Median horizon-one MAE | 0.058005 | 0.076678 |
| Upper-tail horizon-one MAE | 0.126897 | 0.185886 |

The other two M1 profiles failed the predeclared fit-competence frontier and do
not advance. This is a qualification result, not post-hoc score selection.

## Frozen S1 continuation

- T1 decision SHA-256:
  `9f40e18723951e057648806de89000e17c4a3268e0007dee4c6afbb714054af2`
- T1 selection SHA-256:
  `a17a0f3251711e4b80702fc401367a95b1cf008bcdb5086d992cda2a6d8b8633`
- S1 challenger-plan SHA-256:
  `01d7f4dbbcf0153508196e26c3f238a0728280a94872e1d5000584b5d1f00394`
- S1 fixture-manifest SHA-256:
  `232cb3ad9f4fa3939933889896a0a7b3e6f12ba9ef379adb0f7106c8cd828d76`
- S1 challenger workers: 5, one per fresh unprotected fixture.

S1 must add its separately matched normalization baseline, run on a separate
continuation branch, and remain protected-row-free. No intermediate integration
is authorized.
