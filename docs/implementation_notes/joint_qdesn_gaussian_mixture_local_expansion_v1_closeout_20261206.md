# JOINT Gaussian-mixture local-expansion closeout

## Final state

The single authorized `gaussian_mixture_bridge` local architecture expansion
completed successfully on 2026-12-06. The final state is
`LOCAL1_COMPLETE_R2_FROZEN_NOT_LAUNCHED`.

- Frozen scientific branch:
  `work/joint-qdesn-gaussian-mixture-r1a-v1-20261206`.
- Frozen scientific commit:
  `dac5ac0bf680847d8f548e857fafdd4e8a4d84c6`.
- Control branch:
  `work/joint-qdesn-gaussian-mixture-local-expansion-v1-20261206`.
- Executed control commit:
  `d37cb823d14a0732a01c5447efd216a093e844f6`.
- Runtime root, relative to the frozen scientific worktree:
  `application/cache/joint_qdesn_gaussian_mixture_r1a_v1_20261206/`.
- Scenario root:
  `scenarios/gaussian_mixture_bridge/` under that runtime root.

No protected final-evaluation row, article asset, Overleaf payload, RNNC
runtime, or other scenario was opened or changed.

## Execution result

The prepared design contained 1,024 unique local candidates from 32 stable
R1A/R1B anchors, with 32 deterministic perturbations per anchor. Every
candidate was evaluated on the same three internal selector fixtures.

| Gate | Result |
| --- | ---: |
| Local workers | 3,072 / 3,072 complete |
| Worker failures | 0 |
| Nonfinite primary scores | 0 |
| Protected rows loaded | 0 |
| Unique local candidates | 1,024 |
| Balanced three-fixture candidates | 1,024 / 1,024 |
| Combined R1A/R1B/local workers | 27,648 / 27,648 terminal |
| Combined candidates | 9,216 |
| Final-manifest entries verified | 10 / 10 |
| R2 candidates frozen | 1,024 |
| R2 workers frozen | 3,072 |
| R2 launched | No |

The Muscat capacity receipt records seven distinct physical workers on CPUs
23-29, eight reserved physical cores, 188 GiB free on `/data`, and 420 GiB
available memory at launch. Each numerical worker used one thread at nice
level 10.

## Scientific result

The expansion was useful but did not replace the broad-screen winner.

| Quantity | R1A/R1B broad screen | Local expansion |
| --- | ---: | ---: |
| Candidates | 8,192 | 1,024 |
| Fit-capable | 1,061 (12.95%) | 547 (53.42%) |
| Baseline-improving | 426 (5.20%) | 305 (29.79%) |

The retained rank-one candidate remains
`gaussian_mixture_bridge__aoa_v1_0523`, with mean
origin-marginal DGP-integrated finite-grid score `0.414319484132`. Relative to
the matched baseline score `0.423035710`, this is a 2.060400% improvement.
It remains an interior, fixture-stable candidate.

The best local candidate is
`gaussian_mixture_bridge__aoa_local1_v1_0578`, at combined rank two with score
`0.414374592326`. It improves the matched baseline by 2.047373% and trails the
retained winner by only `0.000055108195`, or 0.013301% relative to the winner's
score. Sixteen of the combined top 32 candidates are local and all 32 are
fixture-rank stable. The combined top-32 boundary count falls from the prior
26 to 21, but the predeclared stopping rule forbids another local expansion.

The appropriate interpretation is stability evidence: a targeted search that
was much more efficient at finding capable architectures populated half of the
combined top 32 but did not improve the original interior optimum. R2 should
therefore test the frozen combined frontier rather than reopen architecture
screening.

## Verification receipts

The following checks passed under pinned R 4.6.0 before launch:

- local contract test: 17 checks, zero production runs;
- local exact additive source guard: 33 checks and three mutation rejections;
- Gaussian-mixture R1A test: 19 checks;
- Gaussian-mixture R1A source guard: 20 checks and five mutation rejections;
- Gaussian-mixture R1B test: 20 checks;
- Gaussian-mixture R1B source guard: 33 checks and three mutation rejections;
- eight R entry points parsed;
- launcher shell syntax passed; and
- `git diff --check` passed.

Key runtime SHA-256 receipts are:

| Artifact | SHA-256 |
| --- | --- |
| `local1_final_decision.csv` | `2f385572700cd4c72a1e6820855963ce26358734d03add33e43cdb13e6ded600` |
| `local1_comparison.csv` | `58102a880d73a2473fa0947cadcdd60ad48a575503bd41f2d4fbd93bdb91c53c` |
| `local1_health.csv` | `505b7dedabdd10b0843b2b3adc7895c402fe4e17b8a3ae45b98c56955e718ba0` |
| `local1_final_manifest.csv` | `1267593129d6bc9e97eff93f8ed31c05674e8ea29095346f581587c5ae1fc1a9` |
| `local1_final_manifest_verification.csv` | `dba8b71c4479c11d562a8bf258a0b27451dc833c6b5c42a1a926ea33c5c23ad5` |
| `r1ab_local1_scores.csv` | `511b8d71f0919b35900173baa7e8b3718371f3a8e4806cc433d990af91eb2b03` |
| `r1ab_local1_aggregate.csv` | `aa98bf36a158e2133cd95329aa554f22200cbfcdace3f193ab7af08b4450746c` |
| `r2_worker_plan.csv` | `c87ec83d28811bc9733468075d8f126131b55c0fbdebb5bf33bafbf6c0e4da15` |

The frozen local plan identity is
`dcb574745ef49f67bfb97fcad33ec337f0c17adf1a4fb3f32eb3af362b25c0b1`.
The frozen R2 plan identity is
`c87ec83d28811bc9733468075d8f126131b55c0fbdebb5bf33bafbf6c0e4da15`.

## Next authorized decision

Do not repeat local architecture screening and do not integrate this lane
separately. The next scientific gate is an explicit review and launch decision
for the already frozen R2 plan. R2 must remain on the internal selector
fixtures; protected evaluation, RHS, quantile VB, MCMC, article projection,
and publication remain unauthorized by this closeout.
