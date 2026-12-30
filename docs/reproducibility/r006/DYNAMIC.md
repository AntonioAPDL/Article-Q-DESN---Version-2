# V156 | Training-only compatibility, not production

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
