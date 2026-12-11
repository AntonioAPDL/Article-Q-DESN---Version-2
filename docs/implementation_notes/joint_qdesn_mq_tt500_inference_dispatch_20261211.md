# MQ-TT500 Inference and Score Release

This isolated continuation closes the gap after development qualification.
It does not supersede the frozen MQ-1300 packet, change the TT500 shortlist,
or edit article assets. It keeps the 410/90 fit and recursive validation
roles within development; final inference refits on all 500 training
observations. The final score lattice is the archived 33 by 30, not an
extension to the 10 unused test observations. State summaries, priors,
seed policies, seven levels, and forecast recursion are unchanged.

## Verified prerequisites

| Source | Pin and role |
| --- | --- |
| Development | `1fc20d3372a58ac86ee88fb881b57c10a6074068`; Normal ridge/RHS shortlist |
| Qualification | `f0f2d2952c31589d8a116f1c72b5e8b22d84af7e`; production median, tail and K7 winner |
| VB | `4ab425df8b9e62d7d5b5985af9bfa0a4e4faf766`; fit-only 17-component packet |
| Generated benchmark, width 42 | `4a6e7276da98640324422f622011c1a5ece1917c`; fixed slab |
| Generated benchmark, width 84 | `4ab425df8b9e62d7d5b5985af9bfa0a4e4faf766`; learned slab |
| Matched T1300 archive | SHA-256 `77eefc6995b12536524695ee7a2a41d38a16f5f45af358125d29febd88a871f1` |

The original VB admission rule mistakenly expected both benchmark receipts
to carry the older commit. The second ran after a watcher-only commit.
Numerical R, configuration, bootstrap, and benchmark driver are identical
between those revisions. The fix verifies each actual pin and rejects a
wrong receipt at startup. Neither benchmark needs to be rerun.

## Order and stop rules

1. Read the sealed production VB packet without writing into its source
   worktree. Reproduce its chain plan, require all 17 finite components,
   check the exact fit rows, and reconstruct four VB fit functionals.
   Record finite nonconverged VB components as review. Never accept invalid
   support, nonfinite prediction, incompatible provenance, or leaked rows.
2. Start only after the Muscat admission check: two distinct physical
   slots (CPU 3/11 in the dedicated service), no conflicts with the
   reserved MQ/RNNC pools, at least eight nominally free physical cores,
   128 GiB available memory and 80 GiB free disk. Affinity and single-thread
   BLAS are enforced. The busy-core check is a live sample, not an
   exclusive reservation across users. No work is offloaded to Jerez.
3. Run or verify 12 chain packets per released scenario (three per model,
   AL 2,000/500, exAL 4,000/1,000, thin 2). Exact M0 and unbounded AL
   scale are unchanged. Only combine compatible chains with independent
   start and RNG identities. Review fit/forecast functionals in context;
   do not accept, extend or reject a chain by scalar R-hat alone.
4. Open the archived oracle only after all 12 compatible chain packets
   verify. Bind target IDs, observed outcomes, weights, and matched
   training design. Seal four VB and four MCMC scores using 126 draws
   (MCMC: 42 per chain) and 16 response paths per draw. A single simulated
   response updates the common lag input for all quantiles within a path.
   Store cumulative/per-horizon skill, probability hits, and 95% pointwise
   fit/forecast functional coverage, including pooled and rolling summaries.
   Score summaries distinguish canonical action loss from the posterior
   distribution of scores. Missing raw forecast crossings are not zeros.
5. Once all eight closeouts verify, seal the 64 MQ score cells (32 MCMC)
   and the common-key skill comparison. Use one last-500 empirical
   reference for **both** procedures, not the archived T1300 empirical
   denominator. Report common oracle loss, realized and expected loss
   differences and skill, and oracle gap closure only where the reference
   gap is positive. Never retune on these outcomes or claim equivalence
   from overlapping credible intervals.

A corrupt or incompatible artifact stops advancement; a temporarily
unavailable slot waits. Restart with the same source, input roots and
output root to reuse verified packets. No implicit repair, trimming,
fallback, or publication is performed. The benchmark is a runtime guide
only: twice the linearized eight-sweep chain time gives roughly 12
hours per scenario on two cores at tested widths, *after* qualifying VB,
excluding score time and queues. Re-estimate after real chains seal.

## Reproduce and Follow Up

Run from the dedicated clean worktree using R 4.6.0. Pass the development
qualification root, frozen T1300 archive, fit-only production root,
generated benchmark root, ignored output root, allowed CPUs and VB
service name to `watch_joint_qdesn_mq_tt500_inference.sh`. The driver
accepts `preflight`, `run` for a single scenario and `finalize`. The
generated test verifies fit evidence, the oracle barrier, eight score
cells, restart and mutation rejection. The separate skill test verifies
key matching, baseline recalculation and mismatched-oracle rejection.
These tests do not certify real-chain mixing or predictive performance.

RNNC has its own fit-first development selector and does not block MQ.
The next RNNC gate is a pinned native all-500 refit for each sealed
winner; benchmark one matched scoring/UQ shard first and retain paired
beta/lambda draws. Use the same oracle and observed information at each
origin, and keep the parameter-mean primary action separate from
conditional-quantile posterior bands. Do not run sensitivity seeds or
compare RNNC development outputs with MQ test outcomes. Single-QDESN
T1300 alignment and any article transfer remain separate.
