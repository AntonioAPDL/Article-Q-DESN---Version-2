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

## Stop conditions

The launcher fails closed for any source, plan, fixture, oracle, capacity,
manifest or protected-row mismatch. The finalizer runs only after 999 complete,
failure-free workers. It writes and verifies one closeout manifest, freezes R3,
and stops. No VB, MCMC, article generation, main merge or Overleaf publication
is authorized in this lane.
