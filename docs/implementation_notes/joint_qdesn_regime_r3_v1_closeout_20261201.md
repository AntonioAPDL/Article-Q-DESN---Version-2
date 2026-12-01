# JOINT regime-shift R3 closeout

## Scope and outcome

R3 is the predeclared reservoir-seed robustness confirmation for the frozen
regime-shift R2 frontier. It is complete. All 64 architectures were evaluated
on three unprotected selector fixtures and three reservoir-seed realizations,
using all ten teacher-forced internal origins and recursive forecasting within
each origin.

R3 did not reopen architecture screening. It did not load protected evaluation
rows, run RHS/VB/MCMC, fit a dense quantile grid, update article assets, merge
main or publish Overleaf.

| Gate | Result |
|---|---:|
| Expected workers | 576 |
| Completed workers | 576 |
| Execution failures | 0 |
| Contract disqualifications | 0 |
| Verified worker manifests | 576 |
| Protected rows loaded | 0 |
| Architectures | 64 |
| Fit-capable across all nine contexts | 12 |
| Fit-capable and baseline-improving | 10 |
| Final-manifest files verified | 11 |

The deterministic final state is
`R3_COMPLETE_ARCHITECTURE_SELECTED_DOWNSTREAM_NOT_LAUNCHED`.

## Frozen identities

- Scientific branch:
  `work/joint-qdesn-all-scenario-operator-aligned-base-v1-20261129`.
- Scientific HEAD:
  `aee8181eab15dcd7c87b8733a5af43550cebeb01`.
- R3 control branch:
  `work/joint-qdesn-regime-r3-v1-20261201`.
- R3 launch control HEAD:
  `f3fc3859944f3bd6baef9f3e9e5dba83bf1d5e7e`.
- Frozen R3 plan SHA-256:
  `be7c7ace57d3d29d6bd5188833204c3b712c6030c654d1da72cee43db91e7917`.
- R2 final-manifest SHA-256:
  `009ae1c8dd1444888cfcc650eba882bb154779b8ecabae11e836c6475c398dea`.
- Ten-origin oracle-manifest SHA-256:
  `bee90d28c1bdb091cd189415e22c06d3c24dd714c5eca6b04f3d62d28a210bf3`.

The launch used 14 distinct Muscat physical cores with affinity `0-13`, one
numerical thread per worker and three additional physical cores reserved. The
capacity receipt recorded 398 GiB available memory and 221 GiB free under
`/data` at launch.

## Selection result

The selected architecture is `regime_shift__aoa_v1_2548`.

| Quantity | Historical authority `0001` | R2 incumbent `1787` | R3 selection `2548` |
|---|---:|---:|---:|
| Mean DGP-integrated aCRPS | 0.474705352 | 0.473529608 | **0.469716895** |
| Worst-context aCRPS | 0.485689469 | 0.494707860 | **0.482814669** |
| Seed-mean score range | 0.007467806 | 0.020099836 | **0.004531903** |
| Mean training location MAE | 0.125301423 | 0.230752031 | **0.085971138** |
| Mean horizon-one location MAE | 0.126288639 | 0.246596241 | **0.085287344** |
| Mean recursive location MAE | 0.286609642 | 0.288618424 | **0.272179194** |
| Fit-capable across all seeds | yes | **no** | yes |

Relative to the historical authority, `2548` improves mean score by 1.050853%,
worst-context score by 0.591901%, training MAE by 31.388538%, horizon-one MAE
by 32.466337%, recursive MAE by 5.034879%, and seed-mean score range by
39.314128%. It beats the authority in seven of nine matched fixture-seed
contexts and two of three seed-level means.

Relative to the R2 incumbent, `2548` lowers the nine-context mean score by
0.805169% and the seed-mean score range by 77.453034%. It beats the incumbent
in only three of nine contexts and one of three seed-level means. This is not
a contradiction: the incumbent is excellent at its canonical reservoir seed
but becomes unstable under alternate seeds. Its training MAE changes from
0.088168 at seed offset 0 to 0.271663 and 0.332425 at offsets 101 and 202; its
horizon-one MAE changes from 0.080432 to 0.286163 and 0.373194. The resulting
nine-context means violate the frozen fit safeguards, so the incumbent is not
eligible for robust promotion.

The selection therefore means “best eligible seed-robust architecture,” not
“uniformly better than the R2 incumbent in every seed.” The R2 canonical-seed
result remains valid historical evidence and must remain visible as a
sensitivity comparator.

## Selected architecture

- Depth: 3.
- Layer widths: `19;35;18` (72 retained states).
- Response lags: 6.
- Leakage: `0.9995000000;0.9417231192;0.7481167246`.
- Spectral radii: `0.17890468825;0.06332492502;0.01000000000`.
- Recurrent sparsity: `0.2;0.2;0.2`.
- Input sparsity: `0.05;0.05;0.05`.
- Input scale: `0.003`.

Reservoir seeds were integrated as robustness evidence. No seed was selected
as a hyperparameter.

## Frozen runtime evidence

Runtime root:

`application/cache/joint_qdesn_all_scenario_operator_aligned_v1_20261129/scenarios/regime_shift`

Key runtime hashes:

- `r3_final_manifest.csv`:
  `ecfb333324d1c7d6950e6a7a9d2e9beaf63cd1f72e8033777eb02f5f4471a1bd`.
- `r3_decision.csv`:
  `756ce6e1f678b929b8b5e9f7aee60cf04451ee06e942b852f1933dde43f32455`.
- `r3_selected_architecture.csv`:
  `4560fbdb27ea2aedd2951df2505dfd8ef6937e4eac7851ecca12288e26148809`.
- `r3_shortlist.csv`:
  `7a287faa74f4fab5193f2462ff720fd55eeaeba5308c4c99321cd799f7b3c70c`.

These generated files and all worker directories remain ignored runtime
evidence. They must not enter Git or article projection.

## Verification completed

- R3 parser and Bash syntax checks: pass.
- R3 unit test: 9 checks, pass.
- R3 frozen-production preflight test: 11 checks, pass.
- R1B regression: 20 checks, pass.
- Local-expansion regression: 11 checks, pass.
- R2 regression: 13 checks, pass.
- Scientific source guard: 34 checks and 5 mutation rejections, pass.
- Source inventory: 9 files, all sizes, SHA-256 hashes and Git blobs match.
- Worker audit: 576/576 `DONE`, 576/576 worker manifests verified, all finite,
  all functionally passing and zero protected rows loaded.
- Final manifest: 11/11 files verified.

## Next decision

R3 closes architecture selection for regime shift. Do not run another
architecture expansion. The next scientific phase should be separately frozen
on a new dedicated branch and should carry:

1. `regime_shift__aoa_v1_2548` as the primary robust architecture;
2. `regime_shift__aoa_v1_1787` as the canonical-seed sensitivity comparator;
3. `regime_shift__aoa_v1_0001` as the historical authority comparator.

That phase may calibrate normal-RHS shrinkage using only unprotected internal
training/validation evidence, then propagate the frozen selected architecture
through the predeclared nested quantile VB workflow and exact-M0 exAL MCMC.
The selected and comparator roles, tau0 grid, seeds, budgets, score rules and
promotion gates must be frozen before launch. No downstream phase should
reinterpret R3 as evidence from protected evaluation data.

R3 is complete and ready for a downstream scientific contract. It is not a
request for article integration, because the requested super-final simulation
program is not yet complete.
