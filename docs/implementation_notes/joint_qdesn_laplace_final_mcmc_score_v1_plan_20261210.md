# Laplace Bridge Final MCMC and Score Plan

Date: 2026-12-10

## Decision

This is the frozen production plan for completing the selected
seven-level Laplace Bridge candidate with one fresh, protected MCMC and
posterior-predictive-mixture score packet. Final VB is closed, every required
artifact is bound by SHA-256, and the continuation remains fail-closed on any
source, target, kernel, or capacity mismatch. It does not reopen DESN
screening, retune priors, fit a dense quantile grid,
replace scenario or article authority, or publish anything.

The completed Laplace Bridge final-VB packet is the only initializer source. All 12
chains are computed fresh because no historical chain has the same complete
posterior target, selected learned- or fixed-slab prior, reservoir, and protected data
contract.

## Frozen Inputs

| Input | Frozen identity |
|---|---|
| Scientific branch | `work/joint-qdesn-laplace-r1a-v1-20261209` |
| Scientific HEAD | `613b0c0bccbc60878a2f15863ca6e34ae240bb85` |
| Final-VB branch | `work/joint-qdesn-laplace-final-vb-v1-20261210` |
| Final-VB HEAD | `dfdeaec326aca6a2a87cd380cc52a39808b497ce` |
| Final-VB closeout SHA-256 | `cd67c25b2212151a09f828173e91f4115be39f0f94bf7d3f03a721ead4739528` |
| Design SHA-256 | `7144c18663b4760ce8c920ab910803286c2f9b2517d3347dfd2ba5cf0ddf2237` |
| Fixture SHA-256 | `0e3ea4fc774aba76a5cf3d63fac9030a1c34b0f898eddfc172bd1721881a02ca` |
| Selected-spec SHA-256 | `68cdd3cc5ec7444071be4c8834a1c6b7c8608cbec8ec8cdad941815d3d29e59f` |
| VB packet SHA-256 | `5281ac97491f3fcf9ab5479e3c8e4a2567e6fe1f2df31c701c53cac91954c8d5` |
| MCMC plan SHA-256 | `26a8185efc2c75c8e6023ebc9d2497c31c253ae1f9b7368630643ed56b73fdf7` |

The launcher requires both source worktrees to be clean, pushed, synchronized,
and at these exact commits. Predictive-mixture, oracle, and score modules are
independently pinned by SHA-256 in the execution contract.

## Scientific Contract

- Scenario: `laplace_bridge` only.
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

The selected RHS scale and slab mode are imported exactly from final VB. The
fixed slab `zeta2 = 0.1` remains fixed in every sweep. The same selected scale
and slab contract are applied to joint anchor and adjacent-difference blocks.
Slab mode, initialization, and update rule are included in the complete target
and sampler identities; chain starting values remain separately identified.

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
   sampler identities, wrong exAL method, bounded AL scale, incorrect slab update,
   or contract crossings.
5. Run eight independent 4,096-path oracle shards and require split-half and
   analytic horizon-one checks to pass.
6. Score four VB and four MCMC cells with 126 coefficient draws and 16
   recursive paths per draw, or 2,016 forecast particles per cell.
7. Produce the eight-row packet, four joint-minus-independent contrasts,
   descriptive winners, diagnostics, and verified manifests.
8. Close as `LAPLACE_FINAL_SCORE_COMPLETE_NOT_INTEGRATED`, with scenario,
   article, main, and Overleaf promotion explicitly unauthorized.

Total production work is 28 worker units: 12 MCMC, 8 oracle, and 8 score.

## Resource Policy

Run on Muscat only. Use at most 12 distinct physical cores, one numerical
worker per core and one BLAS thread per worker. Leave at least eight physical
cores, 128 GiB of available memory, and 80 GiB of free `/data` space. The
launcher rejects occupied sibling cores and writes a capacity receipt. A
dynamic queue starts the six longer exAL chains before AL and reuses each
released slot without oversubscription. It never stops or modifies RNNC, K73,
PriceFM, or any unrelated process.

## Qualification and Resume Rules

Required checks include the focused target/kernel/initialization test, the
exact-additive source guard, Laplace Bridge final-VB and selection regressions, AL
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
