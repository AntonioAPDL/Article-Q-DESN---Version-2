# Student-t T1 qualification closeout

## Scope and identity

This closeout records the operator-aligned lower- and upper-tail AL
qualification for `student_t_location_scale`. It does not open protected rows,
fit final VB or MCMC models, modify article assets, or authorize integration.

- Scientific source branch: `work/joint-qdesn-student-t-location-scale-v1-20261204`
- Scientific source HEAD: `31460efca76482ca596112e6d12a0e20d21b158f`
- T1 control branch: `work/joint-qdesn-student-t-t1-v1-20261206`
- Corrected execution commit: `7461b9e51df9809d172b0e04cada4e1b5d8a10dc`
- Frozen T1 plan SHA-256: `925e3d7e396158ec062c77d11fcbf30b124ef0ae61cf3b9bf79184f9dd9b5fec`
- Final manifest SHA-256: `0692818b30d8f2520798a6eab0c7e461ab86e60cf04b69701b4dbdfda3d3d2ff`

## Execution result

The three origin-marginal oracle banks passed split-half and analytic
horizon-one checks. The production sentinel passed before the full launch.
All 54 T1 workers then completed under pinned R 4.6.0 with one numerical
thread per distinct physical core.

| Gate | Result |
| --- | ---: |
| T1 workers | 54 / 54 complete |
| Failed or contract-disqualified workers | 0 |
| Paired profile contexts | 27 |
| Hard functional failures | 0 |
| Raw crossing pairs | 0 |
| Contract crossing pairs | 0 |
| Convergence review contexts | 0 |
| Particle review contexts | 0 |
| Protected rows opened | 0 |
| Final manifest entries verified | 10 / 10 |

The terminal packet uses only artifacts carrying control HEAD
`7461b9e51df9809d172b0e04cada4e1b5d8a10dc` and module SHA-256
`e2ec3a879ff8cbbc9075a5ca0f03573bb064b709a842bd2d012a982d6f599760`.
No artifact from the earlier control identity was combined into the packet.

## Qualification decision

Exactly one profile passed every predeclared fit, horizon-one, identity,
crossing, and functional gate:

- Quantile profile: `m1_rank01_scale05`
- Architecture: `D=4`, widths `22;14;14;22`, retained state budget 72
- Response lags: 1
- Normal and AL RHS `tau0`: 100
- Fixed slab profile: `zeta2=0.01`
- Three-level expected score: `0.368513884554251`
- Mean training MAE at levels 0.05, 0.50, 0.95:
  `0.08962094`, `0.03852356`, `0.06533893`
- Mean horizon-one MAE at levels 0.05, 0.50, 0.95:
  `0.09802767`, `0.03382530`, `0.07904565`

`m1_rank03_scale05` ranked second by expected score but failed lower-tail and
median competence limits. `m1_rank02_scale05` failed multiple lower-tail,
median, upper-tail, and horizon-one limits. Neither is eligible for S1.

## Cardinality correction

The first complete 54-worker execution exposed an operational mismatch: the
contract required two eligible profiles even though eligibility was correctly
defined independently of the desired shortlist size. All workers were valid,
but only one passed every scientific gate. The correction changed only the
advancement cardinality from exactly two to between one and two. It did not
relax any fit, horizon-one, crossing, convergence, particle, provenance, or
protected-row rule.

Focused regressions now prove that one eligible profile advances alone, two or
more are capped at two, and zero eligible profiles still fail closed. After the
correction, all oracle and T1 artifacts were regenerated under the new control
commit; the prior artifacts were treated as incompatible.

## Frozen continuation

Five fresh, unprotected S1 fixtures and five challenger rows are frozen:

- Challenger plan SHA-256: `81c6b95f85d7c0e1a3e3ed5b0936716ec1fdd6e60ada4422bdf030379196f74a`
- Fixture manifest SHA-256: `e0809ef6f59799a7f9f94c7ce0685386877f4b5038a45c964babaf7fc305fef0`

The matched authority baseline is still pending. S1 must be implemented on a
separate continuation branch and must evaluate the authority and challenger
under the same fixtures, oracle truth, recursive median predictive-feedback
operator, posterior-component budget, and score functional. T1 itself did not
launch S1.

## Verification

The focused T1 test, exact additive source guard, M1 regression, Student-t R3
and RHS-frontier regressions, recursive predictive-mixture regression,
corrected unbounded-scale AL-kernel regression, exact-M0 recovery regression,
shell syntax check, and `git diff --check` all passed.

The next authorized action is the separate matched-authority S1
implementation and sealed confirmation. No article, Overleaf, main-branch, or
intermediate integration action is authorized.
