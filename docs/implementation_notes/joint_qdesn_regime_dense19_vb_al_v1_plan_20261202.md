# Regime-Shift Nested 19-Level Joint AL VB Sensitivity

## Purpose

This lane is a one-shot sensitivity experiment for the selected 1,300-row
regime-shift architecture. It asks whether a denser reported quantile grid
changes the fitted joint AL action, recursive predictive-mixture forecast, or
quantile-grid coherence. It does not reopen architecture selection, tune on
the protected evaluation realization, or replace the frozen seven-level
authority.

## Frozen Contrast

The reference is the completed seven-level joint AL VB fit at
`aee8181eab15dcd7c87b8733a5af43550cebeb01`. The candidate changes only the
quantile grid:

- reference: `0.05, 0.10, 0.25, 0.50, 0.75, 0.90, 0.95`;
- dense: the nested 19-level grid frozen in the execution contract;
- unchanged: DGP seed, 1,300 fit rows, 990 evaluation rows, DESN architecture,
  response lags, reservoir seed and scaling, pure-reservoir readout, AL target,
  `tau0`, `zeta2`, VB controls, and recursive predictive-mixture operator.

The seven source components remain unchanged. Only the 12 inserted
single-quantile AL components are fitted, initialized by linear interpolation
between their two frozen neighboring components. Those 19 components initialize
one joint AL VB fit.

## Scientific Comparisons

The primary comparison projects the dense action back to the seven shared
levels. It reports canonical fit and forecast scores plus posterior mean,
median, and 95% posterior score intervals. This is the only direct K=19 versus
K=7 score contrast.

The full 19-level trapezoidal score and crossing rates are secondary dense-grid
diagnostics. Raw crossing counts are normalized by the number of adjacent-level
opportunities. A raw K=19 total is never compared directly with a raw K=7
total. The 95% intervals describe posterior score uncertainty; they are not
frequentist confidence intervals or formal model-equivalence tests.

The finalized 32,768-path regime-shift DGP oracle shards are reused and
re-aggregated at the 19 levels. No new DGP simulation is run. The same
propagation uniforms, particle count, reporting uniforms, tail rule, and oracle
paths are used for both grids.

## Boundaries

- One scenario, one selected architecture, joint AL, and VB only.
- No independent dense comparator and no joint-versus-independent claim.
- No exAL, MCMC, rescreening, article edits, authority replacement, or Overleaf.
- Protected evaluation output cannot trigger a second candidate in this lane.
- A later dense-grid campaign requires a new written contract.

## Execution

The source branch is implemented and pushed before launch. The launcher verifies
both source worktrees and all artifact hashes, requires pinned R 4.6.0, uses one
physical core with BLAS threading disabled, and preserves at least eight free
physical cores. Runtime artifacts remain ignored under
`application/cache/joint_qdesn_regime_dense19_vb_al_v1_20261202`.

Completion requires finite fitted and forecast actions, zero post-contract
crossings, exact shared-grid nesting, verified manifests, and an explicit
closeout that keeps the seven-level model authoritative.
