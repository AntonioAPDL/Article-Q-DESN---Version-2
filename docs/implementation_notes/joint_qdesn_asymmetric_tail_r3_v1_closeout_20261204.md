# JOINT asymmetric-tail R3 closeout

## Scope and outcome

R3 is the predeclared reservoir-seed robustness confirmation for the frozen
asymmetric-Laplace-tail R2 frontier. It is complete. All 64 architectures were
evaluated on three unprotected selector fixtures and three reservoir-seed
realizations, using all ten teacher-forced internal origins and recursive
forecasting within each origin.

R3 did not reopen architecture screening. It did not load protected evaluation
rows, launch RHS/VB/MCMC, fit a dense quantile grid, update article assets,
merge main, or publish Overleaf.

| Gate | Result |
| --- | ---: |
| Expected workers | 576 |
| Completed workers | 576 |
| Execution failures | 0 |
| Contract disqualifications | 0 |
| Verified worker manifests | 576 |
| Warnings | 0 |
| Nonfinite scores | 0 |
| Protected rows loaded | 0 |
| Architectures | 64 |
| Fit-capable across all nine contexts | 26 |
| Fit-capable and baseline-improving | 24 |
| Final-manifest files verified | 11 |

The deterministic final state is
`R3_COMPLETE_ARCHITECTURE_SELECTED_DOWNSTREAM_NOT_LAUNCHED`.

## Frozen identities

- Scientific branch:
  `work/joint-qdesn-asymmetric-tail-r1a-v1-20261203`.
- Scientific HEAD:
  `4fae1006d8b67622c61853e05d085e8fb32e0165`.
- R3 control branch:
  `work/joint-qdesn-asymmetric-tail-r3-v1-20261204`.
- R3 launch control HEAD:
  `3faee5a475dc243d725f27bc3f9f0ee3ee325e0b`.
- Frozen R3 plan SHA-256:
  `3696bf3970c018881716425456cbbabc80bbca9dd40112aa646e40af90ab52e3`.
- R2 final-manifest SHA-256:
  `6bf3c1e805ea623aa40d6cdf2c3f7ce2846f222b5438108a97c8e93fec0d44e4`.
- R2 decision SHA-256:
  `56ebcd6dc8da4702414a3fe44a10d8002ffa0caa6dace10ace6ad0105ee7f8d9`.
- Ten-origin oracle-manifest SHA-256:
  `5e2e9c28881939b4bfc5fb8f24e2fe108932d1d7af0635cb30f5afd409999904`.

The launch used 13 distinct Muscat physical cores with affinity
`0,2,3,4,5,6,7,9,10,11,12,13,14`, one numerical thread per worker, and three
additional physical cores reserved. The capacity receipt recorded 422 GiB
available memory and 203 GiB free under `/data`. R3 completed on December 4,
2026 at 11:47:52 AM Pacific.

## Selection result

The selected architecture is `asymmetric_laplace_tail__aoa_v1_1770`.

| Quantity | Historical authority `0001` | R2 incumbent `1154` | R3 selection `1770` |
| --- | ---: | ---: | ---: |
| Mean DGP-integrated aCRPS | 0.386662555 | 0.373453749 | **0.372881684** |
| Worst-context aCRPS | 0.442349081 | 0.383491233 | **0.380119878** |
| Seed-mean score range | 0.034779174 | 0.003080864 | **0.000654670** |
| Mean training location MAE | 0.155472436 | 0.150342944 | **0.150174179** |
| Mean horizon-one location MAE | 0.155471006 | **0.130766070** | 0.139844070 |
| Mean recursive location MAE | 0.322395232 | **0.296736700** | 0.298954917 |
| Fit-capable across all seeds | no | yes | yes |

Relative to the historical authority, `1770` improves mean score by 3.5641%,
worst-context score by 14.0679%, training MAE by 3.4078%, horizon-one MAE by
10.0514%, recursive MAE by 7.2707%, and seed-mean score range by 98.1176%.
It wins eight of nine matched fixture-seed contexts and all three seed-level
means.

Relative to the R2 incumbent, `1770` improves mean score by 0.1532%,
worst-context score by 0.8791%, training MAE by 0.1123%, and seed-mean score
range by 78.7504%. It wins six of nine matched contexts and two of three
seed-level means. Its horizon-one MAE is 6.9422% higher and recursive MAE is
0.7475% higher than the incumbent, but both remain within the frozen fit
safeguards. This is a supported score-and-stability promotion, not uniform
dominance over every recovery diagnostic.

At the canonical seed, the incumbent remains slightly better in mean score:
0.371921669 versus 0.372477464. At seed offsets 101 and 202, `1770` is better
and much more stable. The incumbent seed means span 0.371921669 to 0.375002533;
the selected model spans only 0.372477464 to 0.373132134. The R2 canonical-seed
result therefore remains valid sensitivity evidence and must stay visible.

## Selected architecture

- Candidate role: `local_fit`.
- Depth: 2.
- Layer widths: `12;12` (24 retained states).
- Response lags: 3.
- Leakage: `0.9995000000;0.5723149445`.
- Spectral radii: `0.9990000000;0.4531566038`.
- Recurrent sparsity: `0.001;0.001`.
- Input sparsity: `0.1;0.1`.
- Input scale: `0.03`.

Reservoir seeds were integrated as robustness evidence. No seed was selected
as a hyperparameter.

## Frozen runtime evidence

Runtime root:

`application/cache/joint_qdesn_asymmetric_tail_r1a_v1_20261203/scenarios/asymmetric_laplace_tail`

Key runtime hashes:

- `r3_final_manifest.csv`:
  `403d0652a0257ab5ca3568bd9cb5d8e8eada08b515aa6e9ae730f28480b6f010`.
- `r3_decision.csv`:
  `5e21c69d15ff54b993f5d467430e5d1efb32a342a521d9efc44065b5a3408553`.
- `r3_selected_architecture.csv`:
  `3eb210273663728aa813531018e8f5d66cebb02090e74cc7020a6dc484388f34`.
- `r3_shortlist.csv`:
  `3a241fdb3848acc4e71969880388abf6b25ab3a810c5e9336997d2e49c7376d0`.
- `r3_reference_contrasts.csv`:
  `57843c69b2eab15e632226e4e177180f6a498f5ce103b34538833a3818d63c8d`.

These generated files and all worker directories remain ignored runtime
evidence. They must not enter Git or an article projection.

## Verification completed

- R3 parser and Bash syntax checks: pass.
- R3 unit test: 10 checks, pass.
- R3 frozen-production preflight test: 12 checks, pass.
- R1A regression: 16 checks, pass.
- R1B regression: 20 checks, pass.
- Local-expansion regression: 12 checks, pass.
- R2 regression: 13 checks, pass.
- Exact additive source guard: 37 checks, pass.
- Source inventory: 9 application files; all modes, SHA-256 hashes, Git blobs,
  and index entries match.
- Worker audit: 576/576 `completed`, 576/576 worker manifests independently
  verified, all scores finite, zero warnings, and zero protected rows loaded.
- Final manifest: 11/11 files verified.

## Next decision

R3 closes ridge architecture selection for this case. Do not run another
architecture expansion. The next separately frozen scientific phase should
carry:

1. `asymmetric_laplace_tail__aoa_v1_1770` as the primary robust architecture;
2. `asymmetric_laplace_tail__aoa_v1_1154` as the canonical-seed sensitivity
   comparator;
3. `asymmetric_laplace_tail__aoa_v1_0001` as the historical authority.

That phase may calibrate normal-RHS shrinkage using only unprotected internal
training/validation evidence, then propagate the frozen selected architecture
through the predeclared nested quantile VB workflow and AL/exAL MCMC. Every
exAL MCMC fit must use exact M0. Candidate roles, tau0 grid, seeds, budgets,
score rules, and promotion gates must be frozen before launch.

No article integration is justified yet: the all-scenario super-final program
is incomplete, and R3 contains no protected evaluation evidence.
