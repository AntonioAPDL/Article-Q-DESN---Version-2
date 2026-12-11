# Normal Bridge S1 Matched Confirmation Closeout

## Frozen identity

- Scientific scorer: `e70124a1da864fa547e75fdcbf5efcdf5e15bfc3` on
  `work/joint-qdesn-normal-r1a-v1-20261210`.
- S1 implementation commit: `31061ed86145af195e7f7c734e74208d97877909` on
  `work/joint-qdesn-normal-s1-v1-20261211`.
- Runtime root: `application/cache/joint_qdesn_normal_rhs_frontier_v1_20261210`.
- Scenario: `normal_bridge`.
- Protected evaluation rows opened: `FALSE`.
- Final VB or MCMC launched by S1: `FALSE`.

The immutable source campaign, completed T1 outputs, candidate registry,
historical authority contract, and five S1 fixtures were verified against the
SHA-256 pins in the S1 execution contract before any worker ran.

## Completion

| Gate | Expected | Completed | Failed | Result |
| --- | ---: | ---: | ---: | --- |
| Origin-marginal DGP oracles | 5 | 5 | 0 | pass |
| Matched model-fixture cells | 15 | 15 | 0 | pass |
| Warning rows | 0 | 0 | 0 | pass |
| Contract-disqualified cells | 0 | 0 | 0 | pass |
| Convergence-review fixtures | 0 | 0 | 0 | pass |
| Particle-review fixtures | 0 | 0 | 0 | pass |
| Raw crossing pairs | 0 | 0 | 0 | pass |
| Contract crossing pairs | 0 | 0 | 0 | pass |

The completed runtime state is
`S1_COMPLETE_CHALLENGER_SELECTED_FINAL_VB_PENDING_NOT_LAUNCHED`.

## Matched result

| Model | Role | Mean DGP score | Fixtures favored | Fit capable | Promotion eligible |
| --- | --- | ---: | ---: | --- | --- |
| `m1_rank01_scale03` | challenger | 0.3184884 | 5/5 | yes | yes |
| `m1_rank01_scale01` | challenger | 0.3184961 | 5/5 | yes | yes |
| `normal_bridge__aoa_v1_0001` | authority | 0.3210519 | reference | yes | reference |

The selected specification is `m1_rank01_scale03`: one reservoir layer with
48 retained states, response lag 1, leakage 0.9, spectral radius
0.8479953997, recurrent sparsity 0.003189623379, input sparsity
0.03174165699, input scale 0.0005, normal RHS `tau0=0.01`, fixed slab
`zeta2=0.01`, and AL RHS `tau0=0.001`. Its five-fixture mean score improves
over the authority by 0.002563479, and every matched fixture favors it.

The near-tied `m1_rank01_scale01` differs only in AL RHS `tau0=1e-5`. The
decision rule selects the lower observed matched mean without claiming a
material difference between these two challengers.

## Verification receipts

- S1 oracle final manifest SHA-256:
  `071d6508da69de06793b3f05c74616dd748b8d74ca216e0eee04db471207fbd5`.
- S1 final manifest SHA-256:
  `334bca348994b88b9eea6540bd4f015eee73479b9903c334952d646682d12b3a`.
- S1 decision SHA-256:
  `b349d9674cf8051137bc4aac34070c462c907b02485f9c71199c93cada54c7e5`.
- S1 selected specification SHA-256:
  `a1b7577b34212a58241f68ebd8c7e598aad8946fe8a786ce3990b829bd42dce7`.
- S1 aggregate SHA-256:
  `cfa589e1678d858d8b80437bb4007b83a971574091ff918d5d54af6501922917`.
- S1 contrasts SHA-256:
  `1fc2843d51ef7f15130b17e24e64236e96edd64d5579ba043e5380728a75ba05`.

Focused implementation tests passed 18 checks. The additive source guard
passed 38 checks and rejected all three manifest mutations. The inherited T1
behavioral test passed 20 checks. The historical standalone T1 source guard is
not an applicable terminal test after additive S1 files exist; the S1 guard
instead verifies every predecessor T1 source byte and Git blob against the
frozen parent tree.

## Next boundary

The next authorized action is a separate continuation branch that consumes
only `s1_selected_spec.csv`, fits the four final seven-level VB cells
(independent/joint by AL/exAL), and stops before MCMC. S1 itself did not alter
the source campaign, article, Overleaf, main, or any unrelated runtime.
