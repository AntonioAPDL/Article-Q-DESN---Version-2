# Normal Bridge T1 qualification plan

## Purpose

T1 continues the frozen Normal Bridge M1 closeout. It evaluates AL lower- and
upper-tail fits for the three retained, case-specific architecture/prior
profiles on fresh unprotected internal DGP contexts. It does not reopen the
architecture or median calibration, use protected evaluation rows, fit exAL or
joint models, update article assets, or integrate an intermediate result.

## Frozen inputs

- Scientific branch: `work/joint-qdesn-normal-r1a-v1-20261210`
- Scientific HEAD: `e70124a1da864fa547e75fdcbf5efcdf5e15bfc3`
- Control parent: `464e604445724bce0611727f24f890cac2ce0125`
- M1 final manifest:
  `40a750e6547103d3c853d10262862ea935405526b3246c30002f68ce48b59682`
- T1 plan: 54 rows, SHA-256
  `cb2406e9d9d70d0c13570fd4b55c0ee561017bffc4fc85f5bae0398e142bd3a3`
- Three M1 profiles, two tails, three fresh fixtures, three reservoir seeds,
  ten teacher-forced origins, and 30 recursive steps per origin.

T1 pins `m1_rank01_scale01`, `m1_rank01_scale03`, and
`m1_rank01_scale02`. These are three distinct shrinkage profiles that share
the independently selected Normal Bridge architecture
`aoa_local1_v1_0429`. T1 audits the profile and architecture identities
separately; no copied width, depth, or candidate identity is admissible.

The runtime root contains the completed RHS/M1 evidence. The immutable R1A
source root separately supplies the source campaign contract, base contract,
and oracle execution contract. The implementation verifies both roots by hash;
it does not copy or symlink provenance files between them.

## Forecast operator

Each worker refits its normal initializer and median AL companion on its fresh
fixture, then initializes the requested tail from the median fit. Thirty-two
common-random-number posterior components represent both approximations.

Only the median AL posterior-predictive mixture generates future responses for
the recursive lag buffer. The tail fit is evaluated on those shared component
state paths and reports its exact finite-mixture quantile. Lower and upper tail
workers for a matched context must reproduce the same median path within
`1e-10` and the same component-feedback hash. Teacher forcing occurs only
between origins.

## Truth and scores

Three reusable origin-marginal DGP oracle banks are generated before fitting,
using the frozen 8 by 4,096 path design with split-half and horizon-one analytic
checks. Candidate workers cannot regenerate truth.

The primary selector is the normalized three-level score

`0.25 S_0.05 + 0.50 S_0.50 + 0.25 S_0.95`,

where each component is twice the expected check loss under the known
origin-marginal DGP. This is a sparse three-level diagnostic, not aCRPS.
Realized scores, oracle recovery, crossings, particle stability, warnings,
convergence, and runtime remain diagnostics.

## Decision rule

Hard eligibility requires 9/9 complete paired contexts, finite fit and
forecast functionals, identical median feedback paths across tails, zero
contract crossings, complete manifests, and no protected rows.

Fit competence is evaluated separately for the lower tail, median, upper tail,
and horizon one. Relative to the best complete profile, median fit may worsen
by at most `max(10%, 0.005)` and each tail or horizon-one fit by at most
`max(15%, 0.015)`. These are competence gates, not score weights.
Convergence and particle warnings remain review evidence when reported
functionals are finite and stable.

Among fit-capable profiles, lower mean three-level DGP score ranks first. No
positive practical-improvement threshold is imposed. Worst-tail fit, median
fit, raw crossings, and profile ID break ties. Up to two profiles advance. At
least one must pass every competence gate; if exactly one passes, it advances
alone rather than admitting an ineligible runner-up. Zero qualified profiles
still stop the stage.

T1 freezes five fresh S1 fixtures and a five- or ten-worker challenger plan,
depending on whether one or two profiles qualify. The matched authority
baseline remains pending a separate operator-normalized S1 stage. T1 cannot
launch S1.

## Execution

1. Verify every M1, T1-plan, fixture, source-runtime, and control hash.
2. Pass focused, exact additive source-guard, and inherited regressions under
   pinned R 4.6.0.
3. Commit and push the dedicated control branch.
4. Generate and verify all three fresh oracle banks.
5. Run one production tail sentinel and inspect its manifest and functionals.
6. Launch on reviewed distinct Muscat physical cores, one numerical thread per
   worker, retaining at least eight free physical cores.
7. Finalize only after 54/54 workers are terminal and failure-free.
8. Verify the final packet, write a closeout, and stop before S1.

No article, Overleaf, main-branch, or integration action is authorized.
