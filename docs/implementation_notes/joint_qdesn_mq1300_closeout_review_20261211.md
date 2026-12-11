# MQ-1300 review closeout

This lane packages frozen results for review. It does not change the article,
replace an official model, fit a model, simulate an oracle, or make new forecasts.
Produce all outputs in a new ignored directory; do not write to source runtimes.

## Scope and acceptance

- **Coverage:** Reuse the 56 MQ and seven RNNC non-Normal cells only after
  verifying the original coverage manifest and source inventory. Read the
  Normal saved forecast draws and reconstruct its fitted quantile actions from
  the saved posterior. Re-evaluate the Normal RNNC action draws against the
  same Normal MQ oracle. Expect 64 MQ cells, eight RNNC cells and 1,296 summary
  rows. Report marginal 95% true-quantile coverage, width and miss direction by
  quantile and pooled, and descriptive rolling, horizon and origin rates.
  Neither the rates nor pooled bands are simultaneous credible sets or
  outcome-coverage estimates. The separate historical single-quantile
  diagnostics do not need a rerun.
- **Scores:** Preserve all 64 MQ rows (32 per inference method) and all eight
  RNNC rows. Require matching training targets and all forecast keys and
  verify MQ canonical aCRPS, realized aCRPS and quantile RMSE against the
  frozen score receipts. Use each RNNC reference's existing type-1 plug-in
  action on the MQ bank for point comparisons. Keep RNNC's native posterior
  summary separate. Different operators, posterior couplings and calibrations
  limit causal or inferential comparisons. A canonical action score need not
  lie within its model's draw-wise score interval. Interval overlap is not a
  formal equivalence test. A numerical minimum is not a promotion rule.
- **Crossings:** Keep the frozen fields and distinguish crossings in the saved
  monotone canonical action from crossings in the unprojected readout. The
  latter are not identified by saved contracted forecast paths. Do not impute
  raw zeros. Preserve upstream fitted crossing summaries.
- **Supplementary forecast skill (FS0 subset):** Compare fixed forecast actions
  with a time-invariant empirical quantile baseline learned on the 1,300 fitting
  observations only; report expected and realized check loss and aCRPS over
  origins, by quantile and lead. Show shortfall relative to the simulated
  conditional oracle; report fraction of the gap closed only when the training
  reference's oracle gap is positive. The finite simulation bank is a numerical
  reference, not a population bound. No selection uses these diagnostics. A
  new calibration experiment (FS1), T500 replication and single-quantile 1300
  campaign are separate future work.

## Reproduction

From this review worktree, with its sibling source worktrees at the registry
commits and R 4.6.0, use fresh output paths:

```bash
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 MKL_NUM_THREADS=1
R_BIN=/data/jaguir26/local/opt/R/4.6.0/bin/Rscript
PARENT=$(dirname "$PWD")
BASE="$PARENT/Article-Q-DESN---Version-2__wt__joint_functional_coverage_v1_20261210"
FROZEN="$BASE/local_trackers/joint_qdesn_functional_coverage_v1_20261210"
OUT="$PWD/local_trackers/joint_mq1300_review_20261211"
"$R_BIN" application/tests/test_joint_qdesn_functional_coverage_v1.R
"$R_BIN" application/tests/test_joint_qdesn_mq1300_review.R
"$R_BIN" application/scripts/run_joint_qdesn_functional_coverage_v1.R \
  "$OUT/coverage" "$PARENT" --complete-eight "$FROZEN"
"$R_BIN" application/scripts/run_joint_qdesn_mq1300_scores_review.R \
  "$OUT/scores" "$PARENT"
bash application/scripts/check_joint_qdesn_mq1300_review_sources.sh --historical
```

Long checks can run in independent single-threaded services. A result has
not sealed until its output manifest verifies and its DONE marker is written.
Keep source inventories with the review; their absolute paths describe the
Muscat inputs and must be rebound and reverified for another host.

## Integration gate

The composition check reproduces the exact merge of the Normal and coverage
heads, constrains the review delta, and runs historical source-guard tests on
their own detached pinned trees (including the original mutation tests).
It is not a full-suite pass for the new scientific tree. The Python 3.11
appendix check passed on a detached checkout of current main
`ce54c280153723f97a2ad46dce33cedefbd8a505`. The same check fails on this
review tree at the first byte pin for
`application/R/joint_qdesn_stronger_window_campaign.R`. It is one of three
modified files intersecting the old appendix admissions, along with
`application/R/joint_qdesn_stronger_window_quantile.R` and
`application/R/joint_qvp_qdesn.R`.

Do not use the whole accumulated research history as an implicit allowlist:
the candidate differs from current main by 1,248 additions and ten
modifications. In the final integration lane:

1. Project the final packet and its minimum verified regeneration/provenance
   surface. Keep historical screening and replicated development branches
   available as pinned sources, not automatic publication changes.
2. If final source changes must coexist with old pinned evidence, verify the
   historical sources at the immutable publication commit and separately
   admit the exact new source identities (path, mode, blob, SHA-256 and
   ancestry). Test changed bytes, added/untracked paths, deletions, dirty
   index, wrong pins and unexpected historical replacements. Do not repin or
   skip the historical validation.
3. Review the complete eight-scenario packet and diagnostics, run the complete
   repository suite, and compile the manuscript/supplement in isolation before
   one final integration. No push to authoritative main or publication is part
   of this work.

## Verified locally

- Historical functional coverage: 15 focused checks. Single-quantile coverage:
  nine. Normal scoring: 29 behavior checks and 34 frozen-source checks.
- Review scoring: score-identity test and seven rejected artifact/key mutations.
- Composition check and six historical guard invocations passed. The
  historical v3 wrapper's printed mutation count is informational; the
  dedicated v3 test actually exercises five rejection cases.
- Coverage sealed with 72 cells, 1,296 summary rows and no forecast replay or
  model refit. The atlas has 41 pages. Weighted median MQ MCMC coverage is
  73.3% for fitted quantile bands and 95.1% for forecast quantile bands. The
  respective model/scenario ranges are 56.5% to 90.3% and 78.5% to 99.7%.
  These are descriptive across the saved cells, not a calibration guarantee.
- The score packet sealed all eight matching scenarios. The best canonical
  MQ MCMC action in each scenario has 2.06% to 5.67% lower common-bank
  aCRPS than the RNNC reference. This is a retrospective comparison of
  issued actions, not a winner-selection rule. Joint has a lower draw-wise
  mean than independent in seven of 16 MCMC within-likelihood comparisons;
  all 16 marginal score intervals overlap. Median joint/independent score
  interval width ratios are 0.990 for AL and 1.012 for exAL.
- All 72 saved actions beat the training empirical baseline on aggregate
  DGP-integrated aCRPS, with median relative skill of 9.39% for MCMC,
  9.17% for VB and 6.12% for RNNC. This is the single-baseline FS0 subset.
  Outcome-hit calibration, the historical TT500 archive and a prospective
  correction experiment are not results of this packet.

| Output manifest | SHA-256 |
| --- | --- |
| `coverage/output_manifest.csv` | `996bab2607f4bd092153536a89d2f5099aa7263083d677a15eaaad0c8c1734df` |
| `scores/output_manifest.csv` | `77eefc6995b12536524695ee7a2a41d38a16f5f45af358125d29febd88a871f1` |
