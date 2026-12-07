# Gaussian-mixture S1 Matched Confirmation Closeout

## Terminal state

Gaussian-mixture S1 completed on Muscat under control commit
`941e763dddcc15870e2962c285d1c8490ea85ef0`. All five DGP-oracle workers and
all fifteen model-fixture workers completed. There were no worker failures,
contract disqualifications, protected rows, convergence reviews, particle
reviews, warnings, raw crossings, or contract crossings.

The terminal decision is
`S1_COMPLETE_CHALLENGER_SELECTED_FINAL_VB_PENDING_NOT_LAUNCHED`. S1 selected
`m1_rank02_scale05`, based on candidate
`gaussian_mixture_bridge__aoa_v1_0452`. Final seven-level VB was not launched
by this lane.

## Matched result

| Model | Role | Mean expected score | SD | Lower fit MAE | Median fit MAE | Upper fit MAE | Lower h1 MAE | Median h1 MAE | Upper h1 MAE |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `m1_rank02_scale05` | challenger | 0.3851444 | 0.0006821 | 0.0760817 | 0.0273301 | 0.0504874 | 0.0823066 | 0.0235105 | 0.0497271 |
| `m1_rank02_scale01` | challenger | 0.3851514 | 0.0006768 | 0.0760817 | 0.0273301 | 0.0504874 | 0.0819052 | 0.0235104 | 0.0493051 |
| `gaussian_mixture_bridge__aoa_v1_0001` | authority | 0.3934121 | 0.0028327 | 0.1963442 | 0.1404983 | 0.1909502 | 0.2448544 | 0.1984573 | 0.2462523 |

The selected-minus-authority score difference is `-0.0082676515`, a relative
mean reduction of about `2.1015%`. All five fixtures favor each challenger.
For the selected challenger, lower, median, and upper fit MAE improve by about
`61.25%`, `80.55%`, and `73.56%`; the corresponding horizon-one improvements
are about `66.39%`, `88.15%`, and `79.81%`. Both challengers pass every frozen
authority-relative competence gate.

The two challenger scores differ by only `0.0000070379`; S1 selects
`m1_rank02_scale05` because it has the lower frozen primary score. This should
be described as a deterministic selection under the preregistered rule, not
as evidence that the two challenger priors are scientifically distinguishable.

## Selected specification

The selected architecture has one reservoir layer with 48 states, one
response lag, leakage `0.9072776161`, spectral radius `0.8517515627`, weight
sparsity `0.01`, input sparsity `0.03`, and input scale `0.05`. Its normal and
AL RHS scales are both `tau0 = 100000`, with fixed `zeta2 = 0.01`.

S1 preserved the median AL posterior-predictive feedback operator, exact
finite AL-mixture tail quantiles, shared median paths, 32 common-random-number
components, ten teacher-forced origins, and recursive 30-step forecasts within
each origin.

## Reproducibility receipts

- Scientific source: `dac5ac0bf680847d8f548e857fafdd4e8a4d84c6`
- S1 implementation commit: `941e763dddcc15870e2962c285d1c8490ea85ef0`
- Application source manifest: `4622706251d0baa4420ba054de6d568ababfa4c5af4086bac3ef62dc79b3eb88`
- Model worker plan: `15df01be0e304709e3f8d75fce52f9e26757825512db140180cd891c6c2186b0`
- Oracle worker plan: `b44039d8d6b356570d51df9a2e9f6c655845534e836bdae5e2fa6dbaa7c3a8c3`
- Oracle final manifest: `d6f41ea13d69ab477d9b6bd11cf6fb08bd42193251edea6baa24eb6aaf999568`
- S1 score table: `4941ce5806c5d569189b7e15767bd9a4f6df3a57592e9c76345ebc8e9aba49d4`
- S1 aggregate: `8062c5307bfd9b0c78fbf44f0fe8a3e5f73953a542d6de41162370d835b14d6d`
- S1 contrasts: `b0b4cbdffd4add3911ed845db1e9ed98ae66c7793c123566d1712c2aaa80dc10`
- S1 selected specification: `8af150e4fc6458d90035ded83ab1f78bdf7baab52f12fcd41e90263d67bb87df`
- S1 decision: `5b0de3374aa2dfed097718ecff3239f385e339d19563b3d9feebaeba2b87ec96`
- S1 final manifest: `540b4ee697ad958b8da94caaf67702ba9eaad4b750db4ac54d6b1b9e6a293b98`
- Manifest verification: `eb1aa1058e8476c9c2872838c790a2381a0bbc5db582883608139eac94db2915`

All seven final-manifest entries exist and match both recorded sizes and
SHA-256 hashes. Runtime artifacts remain ignored in the frozen scientific
worktree.

## Next gate

The next authorized work is a separate continuation lane that consumes this
frozen S1 selection and fits the four final VB cells: independent/joint by
AL/exAL on the complete seven-level grid. It must then run compatible fresh
MCMC with the corrected unbounded-scale AL kernel and exact-M0 exAL, construct
the Gaussian-mixture eight-cell score packet and DGP oracle, and close the
scenario. S1 itself must not be integrated separately, and no article or
Overleaf asset may change before all eight scenarios are closed.
