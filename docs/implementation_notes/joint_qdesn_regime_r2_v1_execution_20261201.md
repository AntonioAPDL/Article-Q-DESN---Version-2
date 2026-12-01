# JOINT regime-shift R2 execution

## Purpose

The complete broad screen and its single predeclared local expansion are
closed. They evaluated 9,216 architectures in 27,648 worker-context runs. The
local expansion enriched the usable frontier but did not replace the primary
score winner. R2 therefore resolves the remaining rank uncertainty by scoring
the frozen 333-candidate fit-capable frontier on all ten internal calibration
origins and all three unprotected selector fixtures.

R2 is confirmation of the architecture screen, not a new search. The scientific
scorer remains frozen at `aee8181eab15dcd7c87b8733a5af43550cebeb01` and the
R2 plan remains frozen at SHA-256
`9233468c6faaa55e0f5fc5cdc3f3c71347fb4035add1f15a7e0514674c93768b`.

## Scientific contract

- Primary ranking metric: origin-marginal DGP-integrated finite-grid aCRPS.
- Supporting gates: finite functionals, training and one-step fit competence,
  recursive stability, matched fixture behavior, and zero protected rows.
- Secondary diagnostics: realized aCRPS, recursive MAE, warning counts and
  runtime. They cannot replace the primary ranking.
- Forecast operator: the unchanged Gaussian posterior-predictive mixture used
  in R1A, R1B and local1.
- Origins: all ten teacher-forced internal origins, each with recursive
  multi-step forecasting inside the origin.
- Oracle: a dedicated R2 bank covers the same ten origins. The historical
  broad-screen oracle bank covers only origins 1, 5 and 10 and remains
  immutable.
- Repeated local architecture expansion is forbidden.
- Final evaluation rows, article fixtures and protected arm B remain closed.

## Frozen advancement rule

After 999/999 workers finish and all manifests verify, candidates are ranked by
primary mean score, worst primary score, recursive worst-case MAE, training MAE,
state budget and candidate ID. The historical authority and numerical winner
are retained. One eligible representative per observed role and up to sixteen
best one-per-stratum representatives preserve architecture diversity before
numerical filling to 64 candidates.

The finalizer freezes a 576-worker R3 plan: 64 candidates by three selector
fixtures by the canonical reservoir seed and offsets 101 and 202. It does not
launch R3. Seed robustness is necessary before normal-RHS or quantile fitting;
the empirically best reservoir seed can never become a tuning target.

## Execution and resources

The Muscat launcher requires pinned R 4.6.0, one numerical thread per worker,
clean and synchronized control/scientific branches, exact source and plan
hashes, at least 80 GiB free under `/data`, at least 128 GiB available memory,
and at least three physical cores left unassigned. It accepts no more than 15
distinct physical CPU IDs and records the reviewed allocation.

Workers write only compact metrics, warnings, timing and manifests. Restart
reuse requires exact scientific HEAD, plan hash, control commit and R2 module
hash identities. The original R1A/R1B/local1 outputs remain immutable.

## Corrected launch audit

The first execution attempt completed 999 workers but every worker failed
closed before scoring because the ten-origin R2 plan had been paired with the
historical three-origin oracle bank. The forecast-map identity guard detected
the mismatch, so no candidate scores or rankings were produced. The failed
attempt is retained under the ignored runtime `failed_attempts` directory.

The correction adds a separate three-worker, ten-origin oracle stage before
R2. Its plan, control commit, module hash, worker manifests, registry and final
manifest are verified before any R2 score worker can start. This repairs the
orchestration mismatch without changing the frozen scorer, candidate set,
fixtures, DGP seeds, forecast operator, ranking metric or stopping policy.
The production oracle-plan SHA-256 is
`615555363713d51d5e35e9abd3a444cdcb1c09d7fb03b7f8e0f160a2911ca09d`.

## Frozen R2 closeout

The corrected launch used 13 distinct Muscat physical cores and retained four
free physical cores at the recorded capacity check. The full-origin oracle
stage completed 3/3 workers and R2 completed 999/999 workers, with zero process
failures and zero contract disqualifications. Of 333 candidates, 302 passed the
fit-capability rules and 246 improved the frozen baseline. The single local
expansion contributed 146 fit-capable candidates and 124 baseline-improving
candidates.

The full-origin primary-score winner is unchanged from the pre-R2 frontier:
`regime_shift__aoa_v1_1787`, with mean DGP-integrated aCRPS `0.4665229556`,
training location MAE `0.0881680351`, horizon-one location MAE `0.0804318466`
and recursive location MAE `0.2603135371`. Its primary score is 1.477654%
lower than the historical authority's `0.4735199409`, and it wins on each of
the three matched selector fixtures. The best newly generated local-expansion
candidate, `regime_shift__aoa_local1_v1_0948`, has better training and
horizon-one fit but a 0.190238% higher primary score (`0.4674121507`). It does
not replace the frozen winner.

The verified R2 manifest has SHA-256
`009ae1c8dd1444888cfcc650eba882bb154779b8ecabae11e836c6475c398dea`.
The finalizer froze, but did not launch, a 576-worker R3 plan containing 64
architectures by three fixtures by reservoir-seed offsets 0, 101 and 202. Its
SHA-256 is
`be7c7ace57d3d29d6bd5188833204c3b712c6030c654d1da72cee43db91e7917`.
No protected rows were opened, no article asset was changed and repeated local
architecture expansion remains forbidden. R3 seed robustness is the next
scientific gate; it is not another architecture screen.

## Stop conditions

The launcher fails closed for any source, plan, fixture, oracle, capacity,
manifest or protected-row mismatch. The finalizer runs only after 999 complete,
failure-free workers. It writes and verifies one closeout manifest, freezes R3,
and stops. No VB, MCMC, article generation, main merge or Overleaf publication
is authorized in this lane.
