# Asymmetric-Laplace-Tail T1 Qualification Plan

## Purpose

T1 continues the frozen asymmetric-Laplace-tail M1 closeout. It evaluates the lower and
upper AL quantile fits for the three selected median-prior profiles on fresh,
unprotected internal DGP contexts. It does not reopen architecture or M1 prior
selection, use final evaluation rows, fit exAL or joint models, update article
assets, or integrate an intermediate result.

## Frozen Inputs

- Scientific scorer branch:
  `work/joint-qdesn-asymmetric-tail-r1a-v1-20261203`
- Scientific HEAD: `4fae1006d8b67622c61853e05d085e8fb32e0165`
- Control parent: `e8f32e76ccb4fdd1e4bf815cb9bda20ec8c2e7bf`
- M1 final manifest:
  `6be836f67e01c3133d9efebf58451b456fdb369fdb8eddf9b3501bbab0ac246b`
- T1 plan: 54 rows with SHA-256
  `9de63ff3a6c65dd7e4f15edc1f624bf1eb3ed0d156e3b718c64bee6e8aaa2597`
- Three M1 profiles, two tails, three fresh fixtures, three reservoir seeds,
  ten teacher-forced origins, and 30 recursive steps per origin.

No protected or article-fixture row is available to T1.

## Forecast Operator

Every worker refits its normal initializer and median AL companion on the fresh
fixture, then initializes the requested tail from that median fit. The median
and tail posterior approximations are represented by 32 common-random-number
components.

Only the median AL posterior-predictive mixture generates future responses for
the recursive lag buffer. The tail fit is evaluated on those shared component
state paths and reports the requested exact finite-mixture quantile. A lower
or upper working AL likelihood therefore cannot create a different future
response process. Teacher forcing occurs only between origins.

The paired lower and upper workers must reproduce the same median quantile path
within `1e-10` and the same component-feedback hash. Any mismatch fails closed.

## Truth and Scores

Three reusable origin-marginal DGP oracle banks are generated before fitting,
using the frozen 8 by 4,096 path design and its split-half and horizon-one
analytic checks. Candidate workers cannot regenerate truth.

The primary selector is the normalized three-level score

`0.25 S_0.05 + 0.50 S_0.50 + 0.25 S_0.95`,

where each component is twice the expected check loss under the known
origin-marginal DGP. This is a sparse three-level diagnostic and is not called
aCRPS. The realized score, oracle recovery, crossings, particle stability,
warnings, convergence, and runtime remain diagnostics.

## Decision Rule

Hard eligibility requires 9/9 complete paired contexts, finite fit and
forecast functionals, identical median feedback paths across tails, zero
contract crossings, complete manifests, and no protected rows.

Fit competence is assessed separately for lower tail, median, and upper tail.
Relative to the best complete profile in the frozen T1 pool, median fit may
worsen by at most `max(10%, 0.005)`, each tail fit by at most
`max(15%, 0.015)`, and horizon-one error by at most `max(15%, 0.015)`.
These are competence gates, not optimization weights. Convergence and particle
warnings remain review-level when the reported functionals are finite and
stable.

Among fit-capable profiles, lower mean three-level DGP score ranks first. No
positive practical-improvement threshold is imposed. Worst-tail fit, median
fit, raw crossings, and profile ID break ties. The best two profiles advance.

T1 freezes five fresh S1 fixtures and a ten-worker challenger plan. The matched
authority baseline remains explicitly pending a separate operator-normalized
baseline stage. T1 cannot launch S1.

## Execution

1. Verify all M1, plan, fixture, source, and control hashes.
2. Pass focused and inherited tests under pinned R 4.6.0.
3. Commit and push this dedicated control branch.
4. Generate and verify all three fresh oracle banks.
5. Run one tail production sentinel and inspect its manifest and scientific
   metrics.
6. Launch only on reviewed distinct Muscat physical cores with one numerical
   thread each and at least three physical cores reserved.
7. Finalize only after 54/54 tail workers are terminal and failure-free.
8. Verify every worker manifest and the final packet, write the closeout, and
   stop before S1.

No article, Overleaf, main-branch, or integration action is authorized.
