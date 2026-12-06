# Student-t S1 Matched Confirmation Plan

## Purpose

S1 is the sealed internal confirmation of the Student-t architecture and AL
prior search. It compares the single T1-qualified challenger with the
operator-normalized historical authority on five fresh, unprotected fixtures.
It does not reopen screening, alter either specification, use final evaluation
rows, fit joint or exAL models, launch final VB or MCMC, or modify article
assets.

## Frozen inputs

The scientific scorer remains frozen at commit
`31460efca76482ca596112e6d12a0e20d21b158f` on branch
`work/joint-qdesn-student-t-location-scale-v1-20261204`. The completed T1
runtime remains separate from the immutable source campaign. S1 verifies the
T1 manifest, decision, selected profile, challenger plan, fixture manifest,
historical candidate registry, baseline contract and provenance audit, source
execution contract, and both source campaign contracts by SHA-256 before it
prepares or reuses any artifact.

The authority is `student_t_location_scale__aoa_v1_0001`, sourced from
`student_t_location_scale__stronger_0001`. It has three layers of width 8,
one response lag, shared leakage 0.8, shared spectral radius 0.75, historical
normal and AL RHS `tau0 = 0.01`, and a learned slab. Its old score used a
different forecast operator, so S1 performs a fixed-spec operator-normalized
refit and does not borrow the challenger's tuned prior.

The challenger is the sole T1-qualified profile `m1_rank01_scale05`, based on
candidate `student_t_location_scale__aoa_local1_v1_0741`. It has four layers
with widths `22;14;14;22`, one response lag, normal and AL RHS `tau0 = 100`,
and fixed `zeta2 = 0.01`. S1 freezes this profile exactly; no tuning occurs.

## Matched experiment

The authority and challenger use the same five fixtures, ten teacher-forced
origins, and 30 recursive steps per origin. This yields ten model-fixture
workers and five reusable DGP-oracle workers.

Each model-fixture cell refits the normal RHS initializer, median AL model,
lower AL tail, and upper AL tail. Only the median AL posterior-predictive
mixture generates future response lags. Lower and upper models report exact
finite-AL-mixture quantiles on those shared response paths. Thirty-two common
random-number components are used, with split-half stability retained as a
review diagnostic.

The three raw quantile paths pass through the frozen monotone reporting
contract. The primary score is the known-DGP expected quantile score of the
canonical action at levels `0.05, 0.50, 0.95`, weighted
`0.25, 0.50, 0.25`. Raw crossings and monotone adjustments remain visible;
this sparse score is not labeled aCRPS.

## Decision rule

The challenger replaces the authority only if all of these gates pass:

1. all five matched cells and all oracle workers complete with verified
   manifests and finite functionals;
2. its mean canonical score is strictly lower than the authority mean;
3. at least three of five matched fixtures favor it;
4. lower-tail, median, upper-tail, and horizon-one fit remain inside the frozen
   authority-relative margins;
5. contract crossings are zero; and
6. no unstable score or quantile functional drives the result.

There is no positive practical-improvement threshold: any strict mean
improvement may promote when the other gates pass. Scalar convergence and
particle warnings remain review evidence when score and quantile functionals
are stable. Raw crossings do not independently disqualify a model because the
reported action is the monotone contract path. If the challenger fails any
gate, the authority remains selected.

## Execution and stop boundary

1. Pass focused and inherited tests under pinned R 4.6.0.
2. Commit and push this dedicated control branch.
3. Run the production preflight with separate runtime and source roots.
4. Freeze the ten-row model plan and five-row oracle plan.
5. Generate and verify all five oracle banks.
6. Run one authority sentinel to exercise the learned-slab path.
7. Launch remaining workers only on reviewed, distinct Muscat physical cores,
   with one numerical thread per worker and at least three physical cores
   reserved.
8. Finalize only after all ten model cells are complete and failure-free.
9. Freeze one selected specification and stop before final seven-level VB.

No main, article, Overleaf, protected-evaluation, integration, final-VB, or
MCMC action is authorized by S1.
