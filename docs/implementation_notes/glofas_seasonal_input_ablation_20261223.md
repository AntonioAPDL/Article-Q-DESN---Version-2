# GloFAS seasonal inputs: bounded experimental campaign

## Decision and evidence

Keep the accepted article results frozen. This is a feature ablation, not an
inference correction, a new reservoir search, or evidence for switching the
article to a different model. The accepted paths encode season indirectly in
flow, PRISM and ERA5 lags. Search III selected via rainy-season origins, not
with a season predictor. The earlier historical DLM challenger added fitted
states together with other inputs and is not a calendar-only test.

The San Lorenzo dissertation (chapter 3 and hydrology appendix; see
`UCSC-Dissertation-Antonio-Aguirre` and Project1 seasonal constants) reports
periods of 363.5854, 181.7927, and about 2474.87 days. Its exAL-M-T1 component
removals worsened its reported 28-day CRPS, but the model and forecast operator
were different. Use only the fixed frequencies, not their fitted amplitude,
phase, states or climate PC. The prior river study cites exploratory analysis
of the same river history; this is not an independent frequency discovery.
Only around five slow cycles fit in this record. A low-frequency Fourier
pair can proxy drought, shifts in gauge behavior or trend; it is not a
prospective prediction of a physical drought cycle.

## Matched design

| Variant | Additional columns |
|---|---|
| `annual` | 363.5854-day sin/cos |
| `annual_semi` | Above plus 181.7927-day sin/cos |
| `annual_semi_slow` | Above plus sin/cos at 363.5854 * 6.8068493 days |

The basis is evaluated from the target date on a daily clock anchored at
1970-01-01. It is deterministic and has no latent response derivative.
Base input width, lag, recurrent matrix, old Win columns, old scaling and
bias gain are held fixed; appended columns use a separately seeded dense
normal of equal variance to the sparse Win. The three variants share the
same appended prefix, and scaling uses historical dates only. Readout
dimension is unchanged. Neither calendar lags (linear combinations of the
same pairs), higher harmonics, wet/dry thresholds, nor weather aggregates
belong in this round. Antecedent rainfall aggregates, independently tested
shorter lags, or exact calendar-year alignment are follow-ups only if
validated out of sample. A six-input design doesn't require a wider readout.

## Runtime and gates

1. Read the sealed Search III runtime, not the protected final cutoff truth.
   Match `search3_ref_001` and `search3_dis_007` by fold, seed and prior.
   Verify the artifact seal, model packets, scoring packets and archived
   controls. Recover the exact archived effective per-fold/seed tau0 rather
   than recalibrating it from the challenger Ridge. Reuse scored controls
   instead of refitting. Retain the incumbent slab and likelihood.
2. Run 108 development jobs: 3 variants x 18 folds x 2 components. Rebuild
   only each challenger design and compute its own Ridge initialization in
   the same process; the RHS schedule is exactly 200 iterations, with beta
   held for 20 and 180 actual solves. Test completion is not convergence.
   Use the same plug-in recursive Normal operator as the archive, conditional
   on oracle PRISM/ERA5. It is not a real-time operational weather test.
   Part 2 scores historical discrepancy directly, not an impossible
   issued correction using a future retrospective path.
3. Automation advances at most one variant per component: at least 1%
   phase-balanced 28-day CRPS improvement and improved pooled CRPS;
   wins in at least 3 of 4 wet seasons; no
   more than 10% degradation in the worst wet season, pooled guardrail
   origins or upper-tail check loss; each seed improves on average; all
   cells must be terminal-certified. Choose the simplest eligible within
   0.5 percentage point of the best. The thresholds are pragmatic, not
   significance claims. Keep and inspect noncertified results, but ship
   no automatic continuation or relaxed thresholds. Confirmation is
   36 jobs per finalist (18 later folds x original and prespecified second
   seed); the same gates apply. These are later Search III folds already
   used in the project, not a pristine independent test. The December
   25, 2022 article origin and subsequent outcomes are never used.
4. Stop at the Parts 1-2 decision. For a finalist, inspect wet-season
   and origin differences, signed bias, upper-tail loss and leave-one-season
   behavior. A passing full variant confirms its gain versus the no-calendar
   control, not an independent long-period-versus-semiannual contrast.
   If a gain comes only from the slow term, require its matched removal
   and preferably new origins before spending on Part 3.
5. Part 3 requires one prespecified comparison of Normal RHS joint models
   on aligned paired histories with identical scoring/origins and the
   accepted joint recursive operator. Change only the component that
   passed (if both pass, separate their contributions if the joint gain
   is ambiguous). Gate on joint USGS and tail performance; do not confuse
   individually better discrepancy scores with a better joint forecast.
   Part 4 requires issue-time-valid multi-origin packets and an explicit
   seasonal anchor contract, because its discrepancy input and latent
   target differ. Test its Normal and a targeted quantile comparator only
   after Part 3 passes; keep forecast-truth exclusion, member likelihood,
   and path-prior/reference operator matched or explicitly regenerate and
   declare that dependency. No Part 3/4 model fit or article edit is
   authorized by the current controller. A full quantile family rerun is
   not an efficient or identifiable first experiment.

## Operations

`application/scripts/454_glofas_seasonal_campaign.py` supports `prepare`,
`run` and `status`. Prepare takes `--root`, `--search3`, and
`--seal-sha256`. Run uses the same root with `--cpus` (one logical
thread per physical core, up to 20), one BLAS thread per worker and
nice priority 10. Launch
in detached tmux on Muscat where the sealed inputs reside. Keep unrelated
work and physical cores available. The controller preassigns a CPU to each
worker, prioritizes long reference jobs, and starts confirmation only after
selecting from completed development fits. A failure drains active workers
but starts no new work; rerun with `--retry-failed` after reviewing the error.
Completed jobs are hash-verified and reused, and scoring can resume without
re-running a completed fit. Logs and compact fit/trace/score CSVs are retained
under the ignored runtime. No heavy fitted objects or caches are needed.
Use the same pinned Git HEAD on resume; do not rebase a live run.

The focused R regression covers old/augmented weight and scaling parity,
nested input prefixes, history/forecast alignment, zero date-feature Jacobians,
past-only recursion, R vs. C++ parity, exact fitting controls and leakage
rejection. Preflight tests the sealed controls instead of using a broad pilot
campaign. The controller uses the R compiled-input recursive path, checked
against C++ without requiring every 30-day worker to compile a new DLL.
