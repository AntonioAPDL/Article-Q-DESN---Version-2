# GloFAS seasonal features: readout and hydrology companion

## Decision

Preserve the accepted article authority and its migration qualification.
The simulation-to-application audit identifies a missing model comparison,
not a demonstrated defect in the accepted VB inference. The period-90
synthetic study knew calendar structure; changing its design also changed
reservoir size and dynamics. Its gains and tuning constants are not
transportable. The lesson is to test the information itself and what the
reservoir adds relative to a capable plain baseline.

The first seasonal experiment is still a valid, different contrast.
Leave its branch at `7b538744705b33e7e612e46dc15a43541e8d17a3` and its
`glofas_seasonal_ablation_20261223_r1` runtime unchanged. Add this
companion in a separate worktree and runtime; never revise the first
screen's gates after looking at results. At review the first run used
only megabytes and /data had approximately 208 GiB free. Do not delete
runtime evidence or open a cleanup lane without a verified space need.

Evidence: shared `QDESN_APPLICATION_AUDIT_20261223/README.md`, the
standalone `article_comparison_20261223/DIAGNOSIS.md`, and the sibling
[reservoir-input ablation plan](glofas_seasonal_input_ablation_20261223.md).
The San Lorenzo studies are precedent for a frequency hypothesis, not
independent GloFAS confirmation. The first eligible training history
covered all calendar months and the annual, semiannual and slow pairs
were full rank. The 16 primary origins on each panel cover October to
March target dates and the four within-year columns are around ten times
more ill-conditioned there than over the full training calendar.
Generalization outside the wet season is unproven. The approximately
81-month component has only about five cycles in the record.

## Fixed development design

Use all 18 reference development origins, including the two guards,
and reuse the sealed incumbent Normal RHS scores. On every origin:

| Arm | Forecast predictors | Fit |
|---|---|---|
| Direct annual | Unchanged DESN history/weights plus two date columns in the readout only | Normal RHS with the incumbent prior on original state slopes |
| Hydrology | Response lags 1/3/7, current log1p PPT, current soil, log1p of the preceding 7-day rainfall total | Normal Ridge |
| Hydrology + annual | Identical hydrology columns plus the same date pair | Normal Ridge |

The pair uses exactly the first screen's 363.5854-day period, Jan 1 1970
epoch and unbroken UTC-style Date day count, including leap days. This
is a fixed-period comparison, not an exact calendar-year anniversary
feature. All training dates and response rows match the incumbent.
Historical states and existing scalers do not change for the direct
pair; they are rebuilt deterministically from sealed packets because
the controls are compact, not full state caches. Both direct coefficients
have independent zero-mean Gaussian priors, SD 0.25 on each separately
training-standardized column. They do not enter the state-coefficient
RHS global/local/slab updates. The incumbent per-cell numerical tau0,
slab and intercept precision are unchanged. No prior grid. The direct
fit uses its own same-design Ridge start and 200 RHS iterations with
20 frozen beta iterations, not an incumbent coefficient transplant.

The simple benchmark is a transparent alternative estimator, not a
causal attribution of every difference in predictors and priors. Only
the hydrology calendar toggle isolates adding that pair without the
reservoir. Compare both to archived incumbent and to the matched
reservoir-input annual arm when both are complete. No new frequencies,
extra direct weather columns, compact reservoir sweep, MCMC or additional
quantile launch now. Lack of a discrepancy readout test is intentional:
start with a fold-safe analysis of pre-origin discrepancy residuals if
the current discrepancy input screen or a credible residual pattern
justifies it. Do not import fitted seasonal states or retune frequencies
on these forecasts.

## Evaluation and stop rules

Fit sees historical responses and the sealed conditional weather only.
Scoring is separate; no future flow can enter a recursive lag. Request
30 days for exact alignment but judge H28. Keep final Dec 25, 2022 and
all its outcomes outside every decision. These are realized-PRISM/ERA5
conditional hindcasts. A genuine operational test needs archived
issue-time weather, availability checks and compatible ensemble vintages.
Do not mix those scores; the later Search III folds are already used
research periods, not pristine confirmation.

Report phase-balanced and pooled CRPS, paired fold/season deltas,
upper-tail check loss and bias; also original-flow median MAE/bias,
peak size/timing and 80 percent forecast interval hit rate and width
as diagnostics, not optimization targets. Compare the two hydrology
arms directly. Review leave-one-wet-season-out paired deltas rather
than treating days or repeated seeds as independent replicates.
The parent development gates (1 percent phase-balanced gain, pooled
direction, three of four wet seasons, guards and tail loss) are triage,
not statistical significance. Ridge numerical completion is not VB
convergence. Report both honestly; a noncertified RHS output cannot
advance unattended. If evidence is weak, retain the current model.
If the simple model is within practical noise of richer fits, do not
claim extra DESN skill. No automatic confirmation from this companion:
after both development comparisons only a repeatable finalist (or
distinct near-tied simpler comparator) warrants a bounded second stage.
Requires new or properly reserved origins before promotion.

For a surviving component, next compare one matched Part 3 combined
Normal model on joint USGS skill. If the Part 4 question remains open,
first check issued-packet availability and independence; these vintages
overlap the historical development/confirmation evidence. Preserve the
two-source likelihood, unit ensemble weights, historical and candidate
lag definitions, and future-USGS exclusion. Rebuild only changed
designs/readouts and reseed or rebuild the common Normal driver bank
only when its dependencies change, using the same coupling in
comparisons. Keep posterior target changes explicit; a forecast-only
change and a different Part 4 prior are not interchangeable. Do not
use calibration or UQ to rescue a losing model; require separate
prospective evaluation. Neither controller promotes outputs.

## Reproduce and operate

Use the controller's `prepare-readout --root ... --parent-plan ...
--seal-sha256 ...`, then `run --root ... --cpus ...` in detached
tmux. The parent plan SHA256 is
`d69125b0dc331026380290904944578aa78af9c2fd2a09f2caad970ba39684c1`.
Run the same command to resume, with the pinned worktree, after reviewing
failure receipts; `--retry-failed` is explicit. Cheap Ridge jobs run
first. Allow one thread per physical core, use nice 10, avoid pins of
unrelated jobs and siblings of live seasonal workers. Expand a future
launch only after sustained measurements show real spare cores and I/O
headroom. Three or four companion workers are enough while both
experiments and unrelated work overlap. Enough work exists to finish
the question, not to leave the server busy indefinitely.

Preserve plan, job/score receipts, logs, compact CSVs and source hashes.
No large objects need to persist. A later cleanup would be a separate
exact-path, hash-verified decision after promotion, never a prerequisite
for these experiments. Stop after the bounded comparison and review the
two experiments together.
