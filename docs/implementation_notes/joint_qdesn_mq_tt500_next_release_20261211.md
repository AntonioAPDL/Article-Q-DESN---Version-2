# TT500 Next Release

## Decision

Keep the twelve-core ridge/RHS service and three-core qualification
watcher unchanged. As of this checkpoint no RHS shortlist is sealed.
Heavy-tail tranche B was triggered by the prespecified rules. It is
not a second pilot. Follow qualification with a fit-only VB watcher;
arm no production MCMC or protected score until real fits and timing
receipts are available. Use no test result to tune the search.

| Stage | What is now wired | Separate release gate |
| --- | --- | --- |
| Development | Existing ridge/RHS and median/tail/K7 services on exact prior sources | One scenario may advance as soon as its own winner seals. |
| Final VB | Read the sealed production qualification manifest and pinned source; regenerate the matched last 500, verify raw outcomes and conditional truth against the frozen T1300 fit, then publish 17 components plus the fit-only chain input | Both generated-width resource checks, live capacity, and per-scenario qualification. |
| MCMC | Twelve tasks per scenario, three independently initialized chains per model; exact fit/VB, target, kernel and start identities; atomic verified packets | Real VB closeout and measured wall/RSS budget. Keep the existing 2,000/500 AL and 4,000/1,000 exAL budgets, thin 2, unbounded AL scale and exact M0. |
| Forecast | Eight cells after every chain seals; exact source oracle, geometry and fit replay, fixed forecast seed and equal retained posterior rows per chain | Explicit score dispatch on the final cohort. No partial fit fallback or unverified protected artifact. |
| RNNC development | 96 broad native ESNs; optional 32 boundary candidates; up to 12 architecture refinements, four by 12 bandwidth/prior combinations, and up to six higher-fidelity finalists | Same 410/90 role split, one scientific seed, separate worker pool. Final native refit and UQ are a separate release. |

The final smoke test consumes the already generated qualification receipt,
seals VB and all four short chain packets, checks restart and incompatible
target rejection, then reconstructs a full 990-key generated score and
coverage packet. It never touches the article realization. The dimension
benchmark uses width 42 with a fixed slab and width 84 with a learned
slab; short runs screen for numerical or resource problems, not
convergence. Production MCMC remains disabled in the watcher regardless of
the benchmark result.

The real VB watcher sends only the fit-only stage. It reserves a separate
physical core and polls without model workers. Benchmark receipts must
match the exact current commit, and the watcher repeats the resource
admission check before starting a new fit. A missing benchmark or
shortlist cannot silently trigger a fit. No no-op runtime is needed for
scoring; explicitly release score workers only after all twelve packets.

## Reporting

Use the matched 500- and 1,300-row studies as separately selected
procedures, not a fixed-specification experiment. The T500 fit view is
exactly 500 likelihood rows, never the 410 selector rows. The main
forecast contrast uses identical 990 targets, K7 weights and last-500
training empirical anchor. A fixed-spec sensitivity is separate.
Keep consensus monotone forecast crossings distinct from unavailable raw
forecast crossings. Save paired score mean/median and equal-tailed
intervals, fit and recursive oracle quantile coverage, rolling coverage,
probability hits, expected and realized skill, and functional diagnostics.
No interval is a simultaneous band. No grade is assigned by scalar
mixing alone, and no arbitrary sampler freezing or post hoc draw trimming.

The native RNNC reference does not need its ESN or prior to match MQ
internally. Use the same forecasting information and scoring targets.
The deterministic calibration worker ranks by recursive score only
within the fit-capable set and reuses the inherited broad registry and
native parameter-mean plug-in response recursion. A fixed-width,
one-candidate restart test is not a model comparison.

This does not clear the historical exact-additive source guards for
publication from the broad research branch. No article changes, no push
to main, and no Overleaf publish.
