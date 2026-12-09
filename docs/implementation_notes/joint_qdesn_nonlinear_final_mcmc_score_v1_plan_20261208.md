# Nonlinear Final MCMC and Score Plan

Date: 2026-12-08

## Decision

This is the frozen production plan for completing the selected
seven-level Nonlinear candidate with one fresh, protected MCMC and
posterior-predictive-mixture score packet. Final VB is closed, every required
artifact is bound by SHA-256, and the continuation remains fail-closed on any
source, target, kernel, or capacity mismatch. It does not reopen DESN
screening, retune priors, fit a dense quantile grid,
replace scenario or article authority, or publish anything.

The completed Nonlinear final-VB packet is the only initializer source. All 12
chains are computed fresh because no historical chain has the same complete
posterior target, selected learned- or fixed-slab prior, reservoir, and protected data
contract.

## Frozen Inputs

| Input | Frozen identity |
|---|---|
| Scientific branch | `work/joint-qdesn-nonlinear-r1a-v1-20261207` |
| Scientific HEAD | `1694af33d5da5179d3108a919927550a96be7a91` |
| Final-VB branch | `work/joint-qdesn-nonlinear-final-vb-v1-20261208` |
| Final-VB HEAD | `2d5bd8a015b7cd089ead376e8ecbab088cf41cb8` |
| Final-VB closeout SHA-256 | `7d52b08d5167550ec08d15b121bfc8a781000e45578f32f4b462e30a8d081f9b` |
| Design SHA-256 | `1c226fd8f53f2c75324918ca0ed4986318c1d10554c5144cfaaa9a696388d693` |
| Fixture SHA-256 | `8d0a9085a3d2e06b09ac2638e39af1fd6b2fecf079c99400301a5002fcebc142` |
| Selected-spec SHA-256 | `c4ddc2877e78dd76f95be77b8afeb1f2c7f0d2d155ffe9692007d748e7cbec7f` |
| VB packet SHA-256 | `7194277bebf1c4553ea8a022b6eb035bbe2180a61c39b373f71451ba6b7c12bd` |
| MCMC plan SHA-256 | `cc8b2664cdb14c5f1ca03aed7aeef8b646a3eadd96446ee9fc02ea6b39b49673` |

The launcher requires both source worktrees to be clean, pushed, synchronized,
and at these exact commits. Predictive-mixture, oracle, and score modules are
independently pinned by SHA-256 in the execution contract.

## Scientific Contract

- Scenario: `nonlinear_reservoir_friendly` only.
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

The selected RHS scale and slab mode are imported exactly from final VB. A
fixed slab remains fixed in every sweep. A learned slab uses the established
inverse-gamma full conditional with shape `2` and rate `4`; its positive VB
posterior value is only the MCMC initialization. In both modes, the same
selected scale and slab contract are applied to joint anchor and
adjacent-difference blocks. Slab mode, initialization, update rule, and any
active hyperprior are included in the complete target and sampler identities;
chain starting values remain separately identified.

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
8. Close as `NONLINEAR_FINAL_SCORE_COMPLETE_NOT_INTEGRATED`, with scenario,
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
exact-additive source guard, Nonlinear final-VB and selection regressions, AL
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
