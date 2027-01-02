# V157 | Guarded VB candidate, not a release

The worker and queue are staged only. No release.csv, observed responses,
credentials or review approvals are in this repository. Do not use the
inventory as authorization. Run from docs/reproducibility/r006:

    sha256sum -c vb.sha256
    python3.11 -B test_vb_queue.py
    Rscript --vanilla test_vb_worker.R

Tests cover two synthetic 33-block histories including the receipt handoff,
not a production launch or an end-to-end cluster run. R requires digest.

### Proposed scope and stop rules

1. On one approved host with the verified V60b training root and R 4.6.0,
   check the V155 receipts again. Use the same worker checkout throughout.
   Separate the data custodian process from the fit account; require a
   private shared filesystem with controlled read/write access and reliable
   locks and atomic renames. Verify actual ACLs and transfer latency first.
   Jerez and Muscat paths must not be assumed shared. The observer needs
   the pinned V34 generator environment. No remote auto-copy.
2. Request only the first Normal TT500 DQLM median VB block (job 7),
   no observation access or scoring. Require a reviewed 30-lead receipt
   before separately approving subsequent prefixes. The V58 release
   record is external. The operator projects approved rows into a private
   release.csv: id,key,scope,host,observer,expires,last. Use training_match
   row numbers starting at one, exact VB keys, VB_ISSUE_ONLY, exact host
   names, Unix expiry within 72 hours, last=1 or 33. Verify digest against
   the approved record out of band. It is an integrity check, not a signature.
3. Run vb_queue.py with Python 3.11 -B and three arguments: absolute V60b
   root, absolute private run directory, approved release SHA-256. The
   controller checks V60 capacity twice 120-360 seconds apart, reserves
   eight idle physical cores, caps workers at eight, requires 192 GiB RAM,
   150 GiB disk, >100000 inodes and <5% I/O wait. Max compact block 16 MiB:
   2772 blocks <44 GiB, excluding logs, observations and scratch. Check
   competing commitments separately. No worker is promised by a sample.
4. For a separately approved full run first_review.json must bind decision
   ACCEPT, numeric id, block_sha and release (new manifest digest). Retain
   the first route and its original block. Start the observer after the
   controller heartbeat, using Rscript --vanilla vb_observer.R with run
   directory, approved digest, training.rds and V34 oracle.R. This observer
   uses the legacy generator internally; only a receipt-bound block exits
   it. Supply original shifted responses, not standardized values. Do not
   expose the series to the fitting worker. Stop if isolation is unavailable.
5. First origin reuses the V60b parent. Later fit seeds are 157000000 +
   1000*id + 10*block; evolution uses offsets 1 and 2. Keep 2000 draws.
   Save the first action only if both finite forecasts agree within .05
   prefix SD at every lead. This checks evolution noise, not fit uncertainty.
   Retain terminal draws and AL starts. No tuning, MCMC, scoring, calibration
   or retrospective decisions. A separate MCMC release is still required.
6. Monitor status.json, heartbeat and worker.log. DRAIN stops admission and
   workers at the next guard; no forced retries. REVIEW and stale claims
   require manual reconciliation. Before resume verify no live owners, seals,
   prior observations and approval; never delete a failed fit to force retry.
   A changed worker invalidates block identity. Budget and reauthorize in
   bounded periods. Review actual first-block timing before setting an ETA.

### V156 | Training-only compatibility

Two actual VB fits used Normal median rows 7701 through 8230, with
source clock starting at 9701. This simulates the first 30-row expansion
inside training, not the actual evaluation origin. Both converged.
The full V50 and compact terminal calculations agreed exactly over all
30 leads. Changing only the evolution seed moved actions by at most
0.001226 training SD (DQLM) and 0.001091 (exDQLM). Fit elapsed seconds
123.333 and 230.039 respectively. The AL CDF was subsequently vectorized
and checked against the original scalar at all seven levels and in the
synthetic suite. These two VB checks do not certify tail precision,
MCMC convergence, repeated updates, or production throughput.

With the same library and inputs as below run from this directory:

    Rscript --vanilla real_prefix.R "$TRAINING_RDS" "$V50_DYNAMIC_R" dqlm
    Rscript --vanilla real_prefix.R "$TRAINING_RDS" "$V50_DYNAMIC_R" exdqlm

Decision: no more general pilots. For a dynamic article claim, freeze
the method scope, prefix-specific streams, precision limits, separate
issuance authorization and storage allocation before scheduling. Budget
VB and MCMC separately. Do not run all 6720 fits speculatively. Validate
the first authorized block end-to-end before parallel expansion. Retain
chain-level diagnostics and terminal draws, not full state paths.

## MQ training sensitivity

See V156_PROTOCOL.md and data/mq_stability.csv. Each route used three
6000-draw chains separately, common innovations, three in-sample origins,
30 leads and seven levels. Regime shift joint exAL: max across-chain
range 0.00831 SD, max odd-subset gap 0.01550 SD (rounded up).
Student joint AL: 0.01181 and 0.02145. Both below 0.05. No additional
chains recommended. Keep the original fitted flags and NO_TEST until
separate adjudication. This is not out-of-sample performance.

Custodian replay: use a fresh private sibling of r006_bind_v121 in the
R006 study root. Set RC to this directory, RECOVERY to the archived
simulation_recovery helpers, REPO to the Version 2 git repository and
CPU to an available core. Requires the V70 pinned environment, original
V118/V121/V132/V134/V139 artifacts and the frozen V11 bank helpers.

    taskset -c "$CPU" Rscript --vanilla "$RC/mq_stability.R" "$RECOVERY" "$REPO"
    cmp stability.csv "$RC/data/mq_stability.csv"

## V155 | Initial structural audit

Decision: preserve the first-origin fits. No evidence supports treating
terminal samples as a filtering state for 32 additional origins. V58
proposes refitting from the original window start through each cutoff.
This differs from a fixed readout with observed-history resets. State that
difference in any article comparison. No held-out series is read here.

## Reproduction

From this directory, Python 3.11 generates an inventory, not commands:

    python3.11 -I prefix_plan.py > /tmp/r006-prefix-review.csv

Use the existing reporting build first to check the input manifests.
The first 126 rows by block (one per eligible configuration at block 1)
need no new fits. The 42 missing exDQLM MCMC configurations are absent,
not silently counted as successes. Every row remains NO_TEST.

The following additional checks require custodian access. Use R 4.6.0
and the frozen V60b exdqlm library (digest checked in test_dynamic.R).
The test reads the models from the V60 training packet, not the test set.
V50 is the frozen development reference, not an independent oracle.

    Rscript --vanilla test_dynamic.R "$TRAINING_RDS" "$V50_DYNAMIC_R"

From the V60b training root, with digest available and RC set to this
directory, run the read-only initial audit:

    Rscript --vanilla "$RC/validate_initial.R" < "$RC/data/dynamic_map.csv"

All 84 VB and 126 DQLM MCMC files matched their initial receipts, seeds,
input targets, retained sample counts and terminal trace/fit values.
Their empirical terminal covariance matrices were positive definite.
This is structural verification, not independent convergence evidence.
The synthetic test checked 66 boundaries including truncated histories,
clock and design corruption, and 240 lead calculations (two sizes,
two tails, two likelihoods, 30 leads) against V50 to 1e-9. No real
prefix refit or forecast was run. The callback in refit_at is a test
interface, not production authorization or a sandbox for untrusted code.

## Work and cost

| Route | Initial configs | Later prefixes | Later fit tasks | Initial elapsed worker-hours |
|---|---:|---:|---:|---:|
| DQLM VB | 42 | 1,344 | 1,344 | 1.103 |
| exDQLM VB | 42 | 1,344 | 1,344 | 1.214 |
| DQLM MCMC | 42 | 1,344 | 4,032 | 47.607 |

For each size N, multiply initial summed elapsed hours by the sum of
(N + 30*i)/N over i=1..32. VB initial hours by size: 0.73278, 1.58446.
MCMC: 13.93015, 33.67695. Linear extrapolation gives about 117 VB and
2,375 MCMC worker-hours, excluding issuance, retries, diagnostics and
queueing. This is a planning scenario, not an ETA or upper bound.
The MCMC warm start uses the same-prefix DQLM VB parent; count it once.

## Next decision

1. For a descriptive revision without dynamic claims, stop here. For a
   dynamic benchmark, first freeze the article claim and inference method.
   VB-only cannot substantiate historical MCMC comparisons. Use the same
   990 targets and issued response-quantile loss, not a posterior loss
   interval. Do not choose the method by subsequent scores.
2. Before protected work, bind a production worker to the verified model,
   level shift and original units, exact library, independent seeds and
   V60 budgets. Verify a real expanding fit on training-only data, terminal
   extraction and action precision. Use discount (.995,.99) in blocks (2,4),
   empirical terminal covariance and pooled CDF inversion with equal chain
   mass after diagnostics, never average chain quantiles. The development
   scalar CDF loop is not a production throughput estimate.
3. Obtain separate prefix/issuance authorization, capacity and budget.
   Only after saving the previous 30-lead block may its observations enter
   the next prefix. Parallelize across configurations; require the correct
   VB parent before each DQLM chain set. Stop an affected route on a missing
   receipt, leakage, convergence failure or invalid state. No fallback to
   online filtering. Require a separate scoring release. No exDQLM MCMC
   until mixing and retained latent-state requirements are resolved.
