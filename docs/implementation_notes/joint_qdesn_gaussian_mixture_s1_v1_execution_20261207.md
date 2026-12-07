# Gaussian-mixture S1 Matched Confirmation Plan

## Purpose

S1 is the sealed internal confirmation of the Gaussian-mixture architecture and
AL prior search. It compares both T1-qualified challengers with the
operator-normalized historical authority on five fresh, unprotected fixtures.
It does not reopen screening, alter either specification, use final evaluation
rows, fit joint or exAL models, launch final VB or MCMC, or modify article
assets.

## Frozen inputs

The scientific scorer remains frozen at commit
`dac5ac0bf680847d8f548e857fafdd4e8a4d84c6` on branch
`work/joint-qdesn-gaussian-mixture-r1a-v1-20261206`. The completed T1
runtime remains separate from the immutable source campaign. S1 verifies the
T1 manifest, decision, selected profile, challenger plan, fixture manifest,
historical candidate registry, baseline contract and provenance audit, source
execution contract, and both source campaign contracts by SHA-256 before it
prepares or reuses any artifact.

The authority is `gaussian_mixture_bridge__aoa_v1_0001`, sourced from
`gaussian_mixture_bridge__stronger_0001`. It has two layers with widths
`16;8`, ten response lags, shared leakage 0.8, shared spectral radius 0.98,
historical normal and AL RHS `tau0 = 0.1`, and a learned slab. Its old score used a
different forecast operator, so S1 performs a fixed-spec operator-normalized
refit and does not borrow the challenger's tuned prior.

The challengers are `m1_rank02_scale05` and `m1_rank02_scale01`, both based
on candidate `gaussian_mixture_bridge__aoa_v1_0452`. They use one layer with
48 states, one response lag, normal RHS `tau0 = 100000`, AL RHS `tau0`
equal to 100000 or 100, and fixed `zeta2 = 0.01`. S1 freezes both profiles
exactly; no tuning occurs.

## Matched experiment

The authority and challengers use the same five fixtures, ten teacher-forced
origins, and 30 recursive steps per origin. This yields fifteen model-fixture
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

A challenger replaces the authority only if all of these gates pass:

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
4. Freeze the fifteen-row model plan and five-row oracle plan.
5. Generate and verify all five oracle banks.
6. Run one authority sentinel to exercise the learned-slab path.
7. Launch remaining workers only on reviewed, distinct Muscat physical cores,
   with one numerical thread per worker and at least three physical cores
   reserved.
8. Finalize only after all fifteen model cells are complete and failure-free.
9. Freeze one selected specification and stop before final seven-level VB.

No main, article, Overleaf, protected-evaluation, integration, final-VB, or
MCMC action is authorized by S1.
