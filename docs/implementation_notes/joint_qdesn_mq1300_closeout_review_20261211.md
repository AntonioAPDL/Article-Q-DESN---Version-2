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
It is not a full-suite pass for the new scientific tree. The historical
appendix validator separately rejects a changed
`application/R/joint_qdesn_stronger_window_campaign.R` under its old JOINT
admission manifest. Preserve those protections. Before final integration,
the coordinator should explicitly admit the exact reviewed scientific delta
against the current main, review both source types and the frozen outputs,
run the complete repository suite and compile the manuscript/supplement in
isolation. Do not repin the old appendix snapshot to make a test pass or
integrate the results one scenario at a time. No push to authoritative main
or publication is part of this work.
