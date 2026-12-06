# Student-t S1 Matched Confirmation Closeout

## Terminal state

Student-t S1 completed on Muscat under control commit
`ef0a307ec4f4ad6d07967a776fc8feee0776ceed`. All five DGP-oracle workers and
all ten model-fixture workers completed. There were no worker failures,
contract disqualifications, protected rows, convergence reviews, particle
reviews, warnings, raw crossings, or contract crossings.

The terminal decision is
`S1_COMPLETE_CHALLENGER_SELECTED_FINAL_VB_PENDING_NOT_LAUNCHED`. S1 selected
`m1_rank01_scale05`, based on candidate
`student_t_location_scale__aoa_local1_v1_0741`. Final seven-level VB was not
launched by this lane.

## Matched result

| Model | Role | Mean expected score | SD | Lower fit MAE | Median fit MAE | Upper fit MAE | Lower h1 MAE | Median h1 MAE | Upper h1 MAE |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `m1_rank01_scale05` | challenger | 0.3701526 | 0.0026822 | 0.0811993 | 0.0437313 | 0.1137135 | 0.0702258 | 0.0521172 | 0.1224977 |
| `student_t_location_scale__aoa_v1_0001` | authority | 0.3707394 | 0.0025705 | 0.1030852 | 0.0571779 | 0.1089724 | 0.0968681 | 0.0643814 | 0.1197862 |

The matched selected-minus-authority score difference is `-0.0005867248`, a
relative mean reduction of about `0.1583%`. All five fixtures favor the
challenger. The challenger passes the frozen authority-relative fit and
horizon-one competence margins. Its lower and median fit improve materially;
its upper fit and upper horizon-one MAE are slightly higher but remain inside
the preregistered limits.

The result therefore satisfies the explicit policy that any strict mean
improvement may promote when at least three of five fixtures favor the
challenger and all competence, functional, provenance, and crossing gates
pass. The result should not be described as a large effect or formal
equivalence test.

## Selected specification

The selected architecture has four reservoir layers with widths
`22;14;14;22`, one response lag, normal and AL RHS `tau0 = 100`, and fixed
`zeta2 = 0.01`. The S1 confirmation preserved the median AL
posterior-predictive feedback operator, exact finite AL-mixture tail
quantiles, shared median paths, 32 common-random-number components, ten
teacher-forced origins, and recursive 30-step forecasts within each origin.

## Reproducibility receipts

- Scientific source: `31460efca76482ca596112e6d12a0e20d21b158f`
- S1 implementation commit: `ef0a307ec4f4ad6d07967a776fc8feee0776ceed`
- Model worker plan: `a232ea51950cc8df4701efedac82a48a518c1f36ff380bf77287e3214c233f86`
- Oracle worker plan: `0361d140da066835bc28af4f755b696b5b886775f3d242d84b5e1c10b7303dcf`
- Oracle final manifest: `1dd5c12c570b08e5a5ca5ad6a8d76d2c552fbaeecfb099af8f45252109799b2e`
- S1 score table: `e5f33e078019acfb714e3e56ddf99e98361cc550ca40162f8d9ece17bfd55b30`
- S1 aggregate: `717683f7a2eeba30ab85b3314c2b9f2b0f67621d6349c288f3ebd40748a12968`
- S1 contrasts: `225d397941ccdbae6060adc7408142b5ab0f2ebd2fa6865d7ce679a509ca2515`
- S1 selected specification: `eb66f6653db22425f0a67aeeeccacbd9c27c9884fc10b27fed0eb7508c6551d5`
- S1 decision: `faaabda919cd22de1ab9a34dc3fb8ed582318a4cd3eed5452a2f60ab477baa35`
- S1 final manifest: `cd45027c74c2cab0826e1eb5c5af0aca3a8e629805cf90272f27631106d73b7d`
- Manifest verification: `eb1aa1058e8476c9c2872838c790a2381a0bbc5db582883608139eac94db2915`

All seven final-manifest entries exist and match both recorded sizes and
SHA-256 hashes. The control branch was clean and synchronized before every
production stage. Runtime artifacts remain ignored in the frozen scientific
worktree.

## Next gate

The next authorized work is a separate continuation lane that consumes this
frozen S1 selection and fits the four final VB cells: independent/joint by
AL/exAL on the complete seven-level grid. It must then run compatible fresh
MCMC with the corrected unbounded-scale AL kernel and exact-M0 exAL, construct
the Student-t eight-cell score packet and DGP oracle, and close the scenario.
S1 itself must not be integrated separately, and no article or Overleaf asset
may change before all eight scenarios are closed.
