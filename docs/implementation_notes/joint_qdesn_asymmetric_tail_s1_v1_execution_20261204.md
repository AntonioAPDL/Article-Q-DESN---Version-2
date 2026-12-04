# Asymmetric-Laplace-Tail S1 Matched Confirmation Plan

## Purpose

S1 is the terminal internal confirmation of the asymmetric-Laplace-tail architecture and
AL prior search. It compares the two T1-selected challengers with the exact
historical authority on five fresh, unprotected fixtures. It does not reopen
screening, alter the selected specifications, use final evaluation rows, fit
joint or exAL models, launch final VB or MCMC, or modify article assets.

## Why the authority must be refit

The historical authority is `asymmetric_laplace_tail__aoa_v1_0001`, sourced from
`asymmetric_laplace_tail__stronger_0001`. Its architecture is one layer of width
20 with five response lags, leakage `0.97138749`, spectral radius `0.7868366`,
recurrent sparsity `0.05`, input sparsity `0.5`, input scale `0.1`, and
historical normal/AL RHS `tau0 = 1e-4` with a learned slab.

Its old article score used a shorter-window, recursive-mean-state operator.
That score is not comparable with the current 1,300-observation,
posterior-predictive-mixture procedure. S1 therefore performs a fixed-spec
refit. It preserves the historical authority prior and does not lend it the
challengers' fixed slab or tuned scales.

## Matched experiment

The two challengers are `m1_rank02_scale07` and `m1_rank01_scale07`. The
authority and both challengers are evaluated on the same five frozen fixtures,
ten teacher-forced origins, and 30 recursive steps per origin. This yields 15
model-fixture cells and five reusable DGP-oracle banks.

Each cell refits the normal RHS initializer, median AL model, lower AL tail,
and upper AL tail. Only the median AL posterior-predictive mixture generates
future response lags. Lower and upper models report their quantiles on that
same response process. Thirty-two common-random-number components are used,
and a split-half score remains a stability diagnostic.

The three raw quantile paths are passed through the frozen monotone reporting
contract. The primary score is the known-DGP expected score of this canonical
three-level action with weights `0.25, 0.50, 0.25`. Raw crossings and monotone
adjustments remain visible diagnostics. This sparse score is not called aCRPS.

## Decision rule

A challenger may replace the authority only when all of the following hold:

1. all five matched cells complete with finite functionals and verified
   manifests;
2. the canonical mean score is strictly lower than the authority mean;
3. at least three of five matched fixtures favor the challenger;
4. lower-tail, median, upper-tail, and horizon-one fit competence remain within
   the frozen authority-relative margins;
5. contract crossings are zero; and
6. no unstable functional mode drives the result.

No positive practical-improvement threshold is imposed. Convergence and
particle warnings remain review evidence when score and quantile functionals
are stable. Raw crossings do not independently disqualify a model because the
article reports the monotone contract action.

If both challengers qualify, the lower mean canonical score wins. If neither
qualifies, the authority remains selected. The finalizer freezes one selected
specification and stops before final seven-level VB.

## Execution order

1. Verify T1, authority, fixture, source, and execution hashes.
2. Pass focused and inherited tests under pinned R 4.6.0.
3. Commit and push this dedicated control branch.
4. Freeze the combined 15-row plan and five-row oracle plan.
5. Generate and verify all five oracle banks.
6. Run one authority sentinel to exercise the learned-slab path.
7. Launch remaining workers only on reviewed distinct Muscat physical cores,
   with one numerical thread and at least three physical cores reserved.
8. Finalize only after 15/15 model cells are complete and failure-free.
9. Verify manifests, write the closeout, commit and push, then stop.

No main, article, Overleaf, protected-evaluation, or integration action is
authorized.
