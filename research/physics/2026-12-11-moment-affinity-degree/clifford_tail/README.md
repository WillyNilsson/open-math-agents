# Exact finite Clifford-tail distance

This package proves a general operator-norm approximation theorem for finite complex matrices. The all-size spin-chain application is proved separately on paper in [the chain theorem](../exploration/DEGREE_TAIL_THEOREM.md); its Pauli/Jordan–Wigner identification, dynamics, reflection averages, thermal comparison, and operator Schmidt decomposition are not formalized by this module.

## Formal statement

Let `P i` be a finite family of actual complex matrices on a nonempty finite-dimensional Hilbert space, with

\[
P_i^*=P_i,\qquad P_i^2=I,\qquad P_iP_j=-P_jP_i\quad(i\ne j).
\]

Let the coefficients `c i` be real. Let `S` be a complex linear subspace of the entire matrix algebra, and let `s` be a retained subset of indices. Assume that `P i` belongs to `S` for every retained index, and that every omitted `P i` is trace-orthogonal to **every** element of `S`. Then

\[
\operatorname{dist}_{\rm op}\left(\sum_i c_iP_i,S\right)
=\sqrt{\sum_{i\notin s}c_i^2}.
\]

The operator norm is Mathlib's Hilbert-space L2 operator norm. Approximants range over all of `S`, including arbitrary complex, non-Hermitian matrices. The source derives the scalar-square identity of the omitted Clifford sum from the Hermitian/CAR assumptions, derives its norm using the matrix C* identity, and obtains the lower bound from Hilbert–Schmidt orthogonality and the operator/HS comparison. It does not assume the claimed distance, minimizer, or norm formula. The retained sum supplies the matching upper bound and attains the infimum.

The main declaration is `PC3084.CliffordTail.finite_clifford_tail_infDist`. The earlier `scalar_tail_infDist` isolates the actual matrix trace argument. The file contains 10 named declarations in total.

## Verification

The saved fresh-build receipt reports **PASS**, with **10/10 declarations audited, zero warnings, and only `propext`, `Classical.choice`, and `Quot.sound`**. The build recompiles this package into a newly created `build/lib/lean` directory and then compiles a generated exhaustive `#print axioms` audit. It rejects forbidden proof tokens, hash mismatches, missing declaration audits, unexpected axioms, warnings, and source changes during the run. Source-directory `.olean` files are not an import fallback.

The pinned environment is Lean 4.35.0 and Mathlib commit `56a005855ea17e0b0958f73ec801ae140b0a1679`. Prerequisite import directories must supply the already verified `TraceSeparation` module, `TraceBound`, and their transitive imports. In the aggregate repository these come from the earlier exact-distance and prerequisite packages, built first. This verifier fresh-builds its own proof and audit; the parent aggregate verifier is responsible for fresh-building prerequisite packages.

Run from any working directory, substituting your installed toolchain and dependency directories:

```bash
python3 verify_clifford_tail.py \
  --lean-binary "$LEAN_BINARY" \
  --mathlib-root "$MATHLIB_ROOT" \
  --include "$PREREQUISITE_OLEANS" \
  --include "$THERMAL_MATRIX_OLEANS" \
  --include "$EXACT_DISTANCE_OLEANS" \
  --timeout 600
```

`--include` is repeatable; the timeout defaults to 600 seconds per source file. There are no fixed workspace paths in the runner. `source_manifest.json` pins the proof source and runner; `clifford_tail_verification.json` records actual source, log, and compiled-output hashes. Dependency paths recorded in a receipt identify that particular run and do not become requirements for later runs.

Root independently inspected the theorem's assumptions and source. That internal semantic review and the Lean kernel audit are distinct kinds of evidence. Neither certifies the separate physical-model bridge or establishes novelty.
