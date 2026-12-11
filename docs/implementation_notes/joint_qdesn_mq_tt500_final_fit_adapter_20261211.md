# MQ-TT500 Final Fit Adapter

This continuation is separate from the running development controllers.
The numerical VB ladder reuses the original Normal Bridge numerical file
interface via private fit-only inputs. The original module and its source
guard remain unchanged. The TT500 adapter takes a separately admitted
specification and only a retained washout plus fit view. The 90 selector-
validation rows enter the final likelihood after selection freezes; none
of the 990 evaluation rows do.

The adapter prepares independent AL and exAL and joint AL and exAL on the
same pure-DESN design. Normal and quantile tau0 are recorded separately.
The selected slab is either fixed or learned; the same chosen scale and
slab convention is translated to the joint anchor and adjacent innovation
blocks. This is a declared translation, not a new joint-prior search.
MCMC uses independent initialization/target/kernel identities, corrected
unbounded-scale AL and exact-M0 exAL, with an update to beta on every sweep.

The score adapter separately verifies the 33 x 30 horizon map, simulated
response, grid, weights, exact fit design matrices and preprocessing
against the fit-only view. It does not read any model output nor certify
the oracle by itself: require the sealed oracle/path manifest in the
production scorer. The generated test does not change canonical files.

Verification under pinned R 4.6.0:

```bash
/data/jaguir26/local/opt/R/4.6.0/bin/Rscript --vanilla \
  application/tests/test_joint_qdesn_mq_tt500_final_fit.R
```

Before any production dispatch, bind the qualification source/manifest,
verify the retained outcome and truth prefix against the T0 evidence,
seal fit-only worker artifacts, and benchmark realistic VB and MCMC
dimensions for both slab modes. The smoke chain budget does not certify
mixing, functionality at large widths, or compute capacity. Qualification
does not launch these fits. The remaining production drivers must provide
chain pooling guards, deterministic forecast-draw coupling, stable
predictive-mixture scoring, coverage/skill outputs and clearly declared
missing-cell behavior. Native RNNC remains separate.

The native RNNC adapter binds the same 410/90 role map and common
development oracle using the pinned readout implementation. It exposes
the inherited 96-candidate ESN registry, bounded boundary extension
and 12 prior/bandwidth settings. An independent scheduler and matched
fit-first shortlist/final UQ manifests are still needed. No RNNC jobs
are submitted by the MQ watcher.

The historical Normal final-VB numerical regression passed. Its
exact-additive source guard, scoped to the old Normal integration
branch, rejects the wider research branch's application-path delta
after checking the original pinned file bytes. The guard was not
modified or bypassed; this adapter is not cleared for main integration.
