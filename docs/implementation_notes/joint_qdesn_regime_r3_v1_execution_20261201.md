# JOINT regime-shift R3 execution

## Decision and scope

R2 is complete, failure-free and frozen. It evaluated 333 architectures on all
ten internal rolling origins and three unprotected selector fixtures. The R2
winner, `regime_shift__aoa_v1_1787`, improves mean DGP-integrated aCRPS over
the historical authority by 1.477654%. The one predeclared local architecture
expansion enriched the frontier but did not replace that winner. A second
architecture expansion is therefore neither authorized nor scientifically
justified.

R3 answers the remaining question: does the architecture ranking persist when
the reservoir realization changes? It evaluates the already frozen 64-model
frontier on the same three fixtures and reservoir-seed offsets 0, 101 and 202.
The resulting 576 workers are confirmation evidence, not a new search.

## Frozen scientific contract

- Scientific scorer commit:
  `aee8181eab15dcd7c87b8733a5af43550cebeb01`.
- R2 final-manifest SHA-256:
  `009ae1c8dd1444888cfcc650eba882bb154779b8ecabae11e836c6475c398dea`.
- Ten-origin oracle-manifest SHA-256:
  `bee90d28c1bdb091cd189415e22c06d3c24dd714c5eca6b04f3d62d28a210bf3`.
- R3 plan SHA-256:
  `be7c7ace57d3d29d6bd5188833204c3b712c6030c654d1da72cee43db91e7917`.
- Primary score: origin-marginal DGP-integrated finite-grid aCRPS.
- Forecast operator: unchanged Gaussian posterior-predictive mixture.
- Origins: all ten teacher-forced internal origins, with recursive forecasting
  within each origin.
- Protected evaluation rows, article fixtures and protected arm B remain
  closed.

Reservoir seeds are repeated design realizations. They are aggregated as
robustness evidence and can never be selected as hyperparameters.

## Frozen selection rule

An architecture is eligible only when all nine fixture-seed contexts complete
with finite score and quantile functionals, the joint backend remains eligible,
and the existing training and horizon-one fit safeguards pass. Eligible models
are ranked by:

1. mean DGP-integrated aCRPS across all nine contexts;
2. worst context aCRPS;
3. range of the three seed-level mean scores;
4. worst recursive location MAE;
5. mean training location MAE;
6. state budget and candidate identifier.

The incumbent is replaced by a challenger when the challenger has a strictly
lower mean score, at least two of three seed-level means favor it, at least
five of nine matched contexts favor it, and training and horizon-one fit do not
materially deteriorate under the pre-existing fit margins. No minimum effect
size is imposed: a small supported mean improvement may be promoted. A purely
numerical minimum driven by one reservoir seed is retained as descriptive
evidence and does not replace the incumbent.

## Execution and stopping

The Muscat launcher requires pinned R 4.6.0, exact source and artifact hashes,
clean synchronized branches, distinct physical CPU affinity, one numerical
thread per worker, at least 80 GiB free under `/data`, at least 128 GiB
available memory and at least three unassigned physical cores. Restart reuse
requires exact scientific commit, R3 plan, control commit and module hash.

The finalizer writes worker scores, seed summaries, reference contrasts,
promotion diagnostics, an eight-model provenance shortlist, the selected
architecture, decision, provenance and verified final manifest. It then stops.
It does not launch normal-RHS calibration, VB, MCMC, protected confirmation,
dense-grid fitting, article generation, integration or Overleaf publication.
