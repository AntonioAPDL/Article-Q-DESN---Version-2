# Gaussian-mixture Final MCMC and Score Plan

Date: 2026-12-07

## Decision

Complete the selected seven-level Gaussian-mixture bridge candidate with one
fresh, protected MCMC and posterior-predictive-mixture score packet. This lane
does not reopen DESN screening, retune priors, fit a dense quantile grid,
replace scenario or article authority, or publish anything.

The completed Gaussian-mixture final-VB packet is the only initializer source. All 12
chains are computed fresh because no historical chain has the same complete
posterior target, fixed-slab prior, selected reservoir, and protected data
contract.

## Frozen Inputs

| Input | Frozen identity |
|---|---|
| Scientific branch | `work/joint-qdesn-gaussian-mixture-r1a-v1-20261206` |
| Scientific HEAD | `dac5ac0bf680847d8f548e857fafdd4e8a4d84c6` |
| Final-VB branch | `work/joint-qdesn-gaussian-mixture-final-vb-v1-20261207` |
| Final-VB HEAD | `076e08a3260d22aca136b691b7a435421743a037` |
| Final-VB closeout SHA-256 | `ecdb5245d1a7944ebbf0220fa6934bd63f50da970e5b983cf9ed7215b8c8939c` |
| Design SHA-256 | `aacb3d0fb05c6690a091c1e7fc0a9d8bdb3dec1c533a70dc84cc2a80d104c556` |
| Fixture SHA-256 | `b35d482394424837fd9cb1fac66cb37102257c7b5dcbdf776cac5bebb68b5f7e` |
| Selected-spec SHA-256 | `8575b612635e3549125f5900126223c4b50a71d9fd1060fdb0a8e271e0c9597d` |
| VB packet SHA-256 | `fbd084dad71bf6ac85da28600f7839804170fdfe56016387d6b3d08c181ae5e7` |
| MCMC plan SHA-256 | `1afd24be93759afabbe869513944fe49011663d4b07c5c9ddf86a0fbfbc36f84` |

The launcher requires both source worktrees to be clean, pushed, synchronized,
and at these exact commits. Predictive-mixture, oracle, and score modules are
independently pinned by SHA-256 in the execution contract.

## Scientific Contract

- Scenario: `gaussian_mixture_bridge` only.
- Fit window: 1,300 development observations.
- Final evaluation: 990 fixed rolling-origin rows, excluded from fitting and
  selection.
- Quantile grid: `0.05, 0.10, 0.25, 0.50, 0.75, 0.90, 0.95`.
- aCRPS weights: `0.025, 0.100, 0.200, 0.250, 0.200, 0.100, 0.025`.
- Models: independent AL, joint AL, independent exAL, and joint exAL Q-DESN.
- Forecast operator: posterior predictive mixture, with teacher forcing
  between rolling origins and recursive propagation within each origin.
- Reported action: finite-grid quantiles after the monotone contract; raw
  crossings remain diagnostic evidence.
- Primary score: DGP-integrated finite-grid aCRPS with posterior mean, median,
  95% interval, and canonical-action score.
- Independent fits use frozen product-posterior coupling by quantile; joint
  fits retain native joint posterior rows.

## Selected Target and Kernel

The selected RHS prior uses `tau0 = 100000` and a fixed slab variance
`zeta2 = 0.01`. The same scale and slab are applied to the joint anchor and
adjacent-difference blocks. There is no inverse-gamma slab hyperprior and no
slab update. The fixed value is part of the complete target identity; numerical
starting values are recorded in a separate initialization identity.

AL chains use the corrected direct inverse-gamma scale conditional on positive,
unbounded support `(0, Inf)`. exAL chains use exact M0
`M0_v_collapsed_support_logit`. Complete target, effective sampler control,
and chain-specific initialization hashes are recorded separately.

Each model has three chains:

| Likelihood | Iterations | Burn-in | Thin | Retained per chain |
|---|---:|---:|---:|---:|
| AL | 2,000 | 500 | 2 | 750 |
| exAL | 4,000 | 1,000 | 2 | 1,500 |

Scalar gamma and sigma mixing is review evidence, not an automatic hard gate.
Finite compatible draws, stable score and quantile functionals, zero contract
crossings, and nonpathological fit and forecast behavior remain mandatory.

## Execution

1. Verify source commits, hashes, manifests, final-VB decision, Git state,
   pinned R 4.6.0, disk, memory, and physical-core availability.
2. Copy immutable inputs into a new ignored runtime and construct a fit-only
   design containing zero protected evaluation rows.
3. Freeze plans and SHA-256 receipts for 12 MCMC, 8 oracle, and 8 score
   workers.
4. Run 12 fresh chains; fail closed on nonfinite draws, incompatible target or
   sampler identities, wrong exAL method, bounded AL scale, mutable fixed slab,
   or contract crossings.
5. Run eight independent 4,096-path oracle shards and require split-half and
   analytic horizon-one checks to pass.
6. Score four VB and four MCMC cells with 126 coefficient draws and 16
   recursive paths per draw, or 2,016 forecast particles per cell.
7. Produce the eight-row packet, four joint-minus-independent contrasts,
   descriptive winners, diagnostics, and verified manifests.
8. Close as `GAUSSIAN_MIXTURE_FINAL_SCORE_COMPLETE_NOT_INTEGRATED`, with scenario,
   article, main, and Overleaf promotion explicitly unauthorized.

Total production work is 28 worker units: 12 MCMC, 8 oracle, and 8 score.

## Resource Policy

Run on Muscat only. Use at most 12 distinct physical cores, one numerical
worker per core and one BLAS thread per worker. Leave at least six physical
cores, 128 GiB of available memory, and 80 GiB of free `/data` space. The
launcher rejects occupied sibling cores and writes a capacity receipt. A
dynamic queue starts the six longer exAL chains before AL and reuses each
released slot without oversubscription. It never stops or modifies RNNC, K73,
PriceFM, or any unrelated process.

## Qualification and Resume Rules

Required checks include the focused target/kernel/initialization test, the
exact-additive source guard, Gaussian-mixture final-VB and selection regressions, AL
unbounded-scale and exact-M0 regressions, predictive-mixture and oracle
regressions, R parse, Bash syntax, `git diff --check`, and clean synchronized
Git state.

Workers publish atomically through temporary directories and `DONE` markers.
A failed worker writes `FAILED` and is never counted complete. Resume is
permitted only under the same frozen plans, seeds, targets, source identities,
and worker IDs. Any scientific-contract change requires a new versioned lane.

## Boundaries

Do not modify either frozen source worktree, inspect protected results during
fitting, retune from final evaluation, splice favorable rows, fit K-grid or
RNNC experiments here, alter other scenarios, edit article files, merge
`main`, or publish Overleaf. This packet remains scenario-review evidence.
Integration is deferred until all eight scenarios have closed and the combined
32-row campaign packet is reviewed.
