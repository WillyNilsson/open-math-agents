# Clean GitHub reproduction passed

**Observed 11 December 2026.** [GitHub Actions run 48806222472](https://github.com/WillyNilsson/open-math-agents/actions/runs/48806222472) completed successfully for exact commit `21227c20c6bd4980d3a37aaf593e922f56bfd089`.

The retrieved job log confirms Python 3.12.16 and installation of NumPy 2.3.5, SciPy 1.17.0, SymPy 1.14.0 and mpmath 1.3.0. All six scoped model checks passed:

```text
PASS strong_cp/verify_sharp_cutoff.py
PASS yang_mills/verify_matrix_gap_envelope.py
PASS measurement/verify_local_sources.py
PASS measurement/verify_full_dynamics.py
PASS vacuum/verify_radion_completion.py
PASS glass/verify_fast_swap.py
All six model-specific checks passed.
```

Every job step, including output retention, returned success. The retained artifact is `landmark-model-verification`, ID `16532263377`, size 17,808 bytes, with reported SHA-256:

`2b54ea1e11eecb1fafc59d352819167c0ecee2ad31efb74c60e476d5ce56e709`

The artifact was created at 14:49:15 UTC (15:49:15 Stockholm) on 11 December 2026 and is scheduled to expire on 11 March 2027. The source scripts and local receipts remain in the repository so the calculations can be rerun after artifact expiry.

The later documentation-only commit records this receipt, the independent reviews and the explicit N>=2 qualification for the glass fast-subspace notation. Its mathematical scripts and workflow are unchanged from the successful tested commit. No additional code verification is inferred from that documentation commit.

This verifies reproducibility of the specified exact, interval and numerical calculations. It does not formalize the written analytic proofs, establish novelty, constitute external scientific acceptance, or solve any of the five full landmarks. The structured metadata are in `GITHUB_ACTIONS_RECEIPT.json`.
