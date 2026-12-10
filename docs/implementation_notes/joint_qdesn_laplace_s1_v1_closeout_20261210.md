# Laplace Bridge S1 matched-confirmation closeout

## Scope and identity

This closeout records the sealed internal comparison between the qualified
Laplace Bridge challenger and the operator-normalized historical authority. It
does not open protected evaluation rows, fit final VB or MCMC, modify article
assets, or authorize integration.

- Scientific source branch: `work/joint-qdesn-laplace-r1a-v1-20261209`
- Scientific source HEAD: `613b0c0bccbc60878a2f15863ca6e34ae240bb85`
- S1 control branch: `work/joint-qdesn-laplace-s1-v1-20261210`
- Execution commit: `d7a6b4e98fe48adb2ded45b7f38e901e8a388332`
- S1 source-manifest SHA-256:
  `22fe6f511019d8804c2cb4e9fcd9a61b174104b07ac84c002e4f72119d832ceb`
- Frozen model-plan SHA-256:
  `e018e1bea7fd65633621d2edb24f166ab38c13120ab477e7df592b1fd5538a13`
- Frozen oracle-plan SHA-256:
  `40a9e3575198a027c005ba009a9d0d61d1009d53d0d782189721ca1675b033ba`
- Final manifest SHA-256:
  `152c2bc3c92cf9cbe2418fb5e3627460d146cecdb36fffd2a75a1e3567d9f441`

The focused suite passed 20 checks against the real production roots. The
exact additive source guard passed 38 checks and three mutation rejections.

## Execution result

Five oracle banks completed before an authority sentinel exercised the
learned-slab historical specification at `tau0 = 1e-4`. The remaining nine
matched workers ran on distinct physical cores. The full launch used ten
physical workers, retained 18 physical cores unclaimed, had 166 GiB free on
`/data`, and had 454 GiB available memory.

| Gate | Result |
| --- | ---: |
| Oracle workers | 5 / 5 complete |
| Matched model workers | 10 / 10 complete |
| Failed or contract-disqualified workers | 0 |
| Authority / challenger fixtures | 5 / 5 |
| Promotion-eligible challengers | 1 |
| Raw / contract crossing pairs | 0 / 0 |
| Convergence / particle review fixtures | 0 / 0 |
| Protected rows opened | 0 |
| Article updates | 0 |

All ten model-worker manifests (40 artifacts), five oracle-worker manifests
(50 artifacts), and all seven final-manifest entries were independently
recomputed and matched by size and SHA-256.

## Scientific result

The fixed challenger `m1_rank01_scale05` defeated the fixed historical
authority on all five matched fixtures and passed every predeclared fit and
functional gate.

| Model | Mean canonical DGP score | Role |
| --- | ---: | --- |
| `laplace_bridge__aoa_v1_0001` | 0.335652 | Authority |
| `m1_rank01_scale05` | 0.333459 | Selected challenger |

The matched mean difference is `-0.0021928627`, a 0.6533% reduction relative
to the authority. The challenger was favorable in 5/5 fixtures, with no ties.
Its mean training MAE was `0.086441`, `0.031246`, and `0.108840` at levels
0.05, 0.50, and 0.95, respectively. The corresponding horizon-one means were
`0.091824`, `0.034223`, and `0.103036`.

## Frozen final-VB continuation

- S1 decision SHA-256:
  `6b85f6e111a823896e0ba662008693f58e637f632f6d3b78aff495e1477b4af3`
- Selected-specification SHA-256:
  `68cdd3cc5ec7444071be4c8834a1c6b7c8608cbec8ec8cdad941815d3d29e59f`
- Matched-contrast SHA-256:
  `bce482461a2cff8ee0dd9b4184bd23c3dee1d76ec0b4fe9e8c617e16dc0c9451`
- Selected profile: `m1_rank01_scale05`
- Architecture: `laplace_bridge__aoa_local1_v1_0577`

Final seven-level VB must run on a separate continuation branch, preserve this
single shared architecture across all four model cells, and remain the only
gateway to fresh compatible MCMC. No intermediate integration is authorized.
