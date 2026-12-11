# Collective response of fermionic parity products

Research continuation, 11 December 2026. ChatGPT performed the derivation,
implementation and internal checks; Willy Nilsson directed the project.

This package proves a finite-dimensional operator theorem for a product of an
arbitrary number of orthonormal Majorana fields. It improves the earlier
quadratic-in-degree estimate to a linear-in-degree bound, with a finite-size
correction. The proof is written mathematics; the full theorem in this package
has not been formalized in Lean. The related `majorana_completion` package has
its own, separately stated formal scope.

For `N >= 1`, let `A` be a Hermitian unitary product of `k` orthonormal Majorana
fields, and let `B_j` be the `N` disjoint local density-parity probes. For every
density matrix, including singular and non-Gaussian states,

\[
\sum_j \operatorname{Tr}\bigl(\sqrt\rho[A,B_j]^\dagger
                \sqrt\rho[A,B_j]\bigr)
\leq \sum_j\|[A,B_j]\|^2
\leq 4k\left(2-\frac{k}{N}\right).
\]

For a source comprising `r` local parity probes evolved by any quadratic
fermionic unitary, `k=2r`, so the last bound is
`16r(1-r/N)`. This includes pairing and time-dependent quadratic evolution.
It concerns the specified parity-probe family. An arbitrary local spin probe
can have a different Majorana degree.

`PARITY_RESPONSE_THEOREM.md` supplies the proof, a sharpness construction for
the sum of operator-norm squares at every even degree, a more precise
pair-resolved norm formula, and a stable witness of departure from the Gaussian
orbit of the initial parity product. Sharpness of the all-state regularized
trace bound is **not** claimed.

The result uses established Clifford algebra and fermionic linear optics.
Priority for the exact bound has not been determined. It is not submitted as
the solution of a separate grand challenge.

Reproduce the finite matrix diagnostics with:

```text
OPENBLAS_NUM_THREADS=1 python3 verify_rank_budget.py
```

The script writes `rank_budget_checks.json`. Diagnostics check the actual
Jordan–Wigner matrices, including odd/even degree, arbitrary orthogonal
rotations, singular states, even-degree saturation and a concrete quartic
non-Gaussian witness. These finite checks support the proof; they do not prove
the universally quantified theorem.

Code is provided under Apache-2.0; original explanatory text is CC BY 4.0.
