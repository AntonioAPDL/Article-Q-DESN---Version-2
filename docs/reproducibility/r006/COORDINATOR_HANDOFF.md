# R006 | Simulation handoff for editorial review (V158)

**Decision requested:** adopt a descriptive raw reanalysis now, or retain
dynamic comparisons and defer those claims. Recommend the first. The
empirical comparison and the matched joint question are answerable today.
More dynamic fits cannot recover missing MQ contrasts. This is a review
packet, not authorization to merge, publish, or change the applications.

## Proposed replacement for the simulation results

We evaluated forecasts issued at 33 successive origins, each covering 30
leads. We report averages over 990 targets per configuration, not 990
independent replications. At each training length (500 and 1,300), the
reference was fixed at the type-8 empirical quantiles of the final 500
training observations. The reanalysis followed examination of earlier
results and is not independent confirmation.

For single quantiles, all 168 evaluated method and level combinations had
lower realized check loss than their respective empirical references.
These results concern issued response quantiles. They do not measure an
improvement over the earlier posterior-loss estimates or establish a
comparison with a dynamic model.

For multiple quantiles we inverted the pooled predictive distribution.
Of 128 entries, 97 were issued (60 VB and 37 MCMC); 31 were withheld.
Among issued entries, 70 improved on the reference in realized loss and
67 in oracle expected loss. All 15 issued persistent-heavy-tail entries
had higher expected loss than the reference. Comparing like methods within
scenario, training length and likelihood, joint estimation reduced expected
loss in 11 of 41 available pairs. The median relative change from independent
to joint fitting was +0.78%. The other 23 planned pairs were unavailable;
the missing cases may differ systematically. We find no general joint
advantage among the observed comparisons.

## Integration order for the coordinator

Locations refer to Version 2 main at ce54c280153723f97a2ad46dce33cedefbd8a505.
Reconcile by section on the integration branch, not by overwriting files.

1. Use [ARTICLE_REVIEW.md](ARTICLE_REVIEW.md) for abstract and discussion.
   Align the introduction. Remove unsupported dynamic superiority, complete
   rankings, interval calibration and raw crossing claims for the simulations.
2. In posterior computation and forecasting (main.tex 477-710), distinguish
   simulation-specific seasonal inputs, frozen selection and priors from the
   applications. Document issued actions versus posterior scores; preserve
   the seven-level weights in [supplement.tex](supplement.tex). Verify
   selections and seeds against upstream records, not forecast seeds alone.
3. Reconcile designs and results (711-944). Retire the eval300 table and
   figure inputs at 819/821 and the historical MQ display at 942 from the
   revised narrative. Keep the archived files. Use the six generated tables
   and held counts; do not reuse plots of different actions or windows.
   Check display overrides at 81, Appendix D in qdesn-supplement.tex,
   labels, captions, cross-references, computational materials and data
   access. Preserve streamflow and price results.
4. From this checkout run `bash docs/reproducibility/r006/build.sh`.
   Compare standalone.csv, mq.csv, paired.csv and holds.csv with the text.
   The PDF checks summary replay only. Before final handoff, obtain the
   upstream artifacts listed in [README.md](README.md), independently
   reproduce an issuance and score per implementation against the ledger,
   reconcile exceptions, and record reviewer, hashes and disposition.
   Compile both integrated documents and check references and stale claims.
   Coordinator owns integration and release; no direct main or Overleaf push.

## Work that need not delay drafting

Keep all 31 holds visible. The V156 in-sample sensitivity results support
review of two TT1300 flags, not retrospective inclusion. Keep the other
holds; no new screening or blanket chains. Report raw results separately
from any future bias correction and subsequent uncertainty calibration.

Only if dynamic evidence is retained: follow [DYNAMIC.md](DYNAMIC.md).
The first 30-lead receipt tests deployment, not comparative accuracy.
Require separate authorization and observer isolation before any extension.
The full VB comparison would require 84 x 32 additional prefix fits;
42 eligible DQLM MCMC configurations would require a further 42 x 32 x 3
chains. Neither is a prerequisite for the narrower claims above. No matched
RNNC comparison or exDQLM MCMC release is implied.
