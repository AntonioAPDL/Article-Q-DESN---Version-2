# K73 Posterior Forecast-UQ Replay

## Purpose

The completed K73 regime-shift sensitivity run saved canonical recursive
forecast paths and aggregate posterior score draws, but not its pointwise
draw-specific forecast quantile array. The dissertation can therefore compare
forecast accuracy and posterior score uncertainty, while its K73 pointwise
forecast interval-width entry remains unevaluated.

This lane reconstructs that missing posterior-action uncertainty from the
frozen K73 VB packet. It does not fit, tune, select, or modify a model.

## Frozen contract

- Source branch: `work/joint-qdesn-regime-dense73-vb-al-v1-20261203`
- Source commit: `303bc53017909711cf36980dfa2b23dea152bae5`
- Posterior coefficient draws: 126
- Recursive response paths per draw: 16
- Total particles: 2,016
- Forecast targets: 990
- Dense grid: 73 levels
- Reported comparison grid: the seven levels shared with K7
- Interval convention: R quantile type 8 at 0.025 and 0.975
- Forecast operator: the frozen posterior predictive mixture

The replay uses the original coefficient-draw seed, propagation seed,
recursive uniforms, tail completion, reservoir design, and score oracle.
Rolling origins may be split across workers because every origin starts from
its own teacher-forced reservoir snapshot and consumes a disjoint frozen block
of propagation uniforms. Rows are restored to their original order before any
verification or summary.

## Qualification gates

1. Every declared source hash and both original artifact manifests verify.
2. The frozen K73 and K7/K19/K37 carrier branches remain at their pinned heads.
3. Replayed canonical K73 paths agree with the archive within `1e-10`.
4. All 378 direct K73 posterior score rows agree with the archive within
   `1e-10`, with crossing counts matching exactly.
5. The K73 width is computed pointwise across 126 posterior actions, summarized
   by the median across 990 targets at each shared probability, divided by the
   corresponding K7 median, and finally summarized by the median over seven
   probabilities.

The intervals are credible intervals for estimated forecast quantile actions.
They are not predictive intervals for future observed responses.

## Outputs

The ignored runtime contains the shared-seven posterior draw cube, pointwise
interval paths, per-level and overall width ratios, replayed score rows,
verification receipts, a transfer inventory, an audit PDF, and a concise
handoff for the dissertation coordinator. The source K73 runtime and the
dissertation repository remain unchanged.
