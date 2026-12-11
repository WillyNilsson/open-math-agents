# Lean formalization of finite-swap proof components

Project direction: Willy Nilsson. Mathematical formalization and code:
ChatGPT, GPT-6 Astra Pro. 11 December 2026.

This package formalizes concrete steps from the finite-swap research notes:

- `FiniteSwap.LocalComparison`: the actual two-site quadratic forms, an exact
  sum-of-squares certificate, their operator-form comparison at every real
  vector, and the density-factor inequality in the simple gap constant.
- `FiniteSwap.WeightedRow`: the maximum principle for nonzero real eigenvectors
  of an arbitrary finite matrix, with nonnegative off-diagonal entries and
  a weighted row inequality; also the exact dual row identities.
- `FiniteSwap.CountChain`: the finite birth-death generator, the harmonic
  potential's Poisson identity including both boundaries, the finite geometric
  expression, and the exact killed-walk Poisson profile and its mean.

The definitions use the actual rates and formulas from the mathematical
package. The theorems do not assume their desired Poisson equations or
eigenvalue conclusions. The weighted-row theorem states its genuine row
and sign hypotheses explicitly.

The separate empty-set basis/generator identification, graph-wide spectral
comparison, stationary IAT interpretation, infinite-volume passage,
uniform-corrector theorem, and new density-dependent block and sharp joint
error theorems remain written proofs. This package does not claim that the
complete stochastic-model theorem is formalized.

The toolchain is Lean 4.35.0 with mathlib commit
`56a005855ea17e0b0958f73ec801ae140b0a1679`; all transitive package revisions
are pinned by `lake-manifest.json`.

```bash
lake exe cache get
lake build
python3 audit_lean.py
```

The audit enumerates every public theorem and lemma in the modules, invokes
Lean's axiom printer, and accepts only `propext`, `Classical.choice`, and
`Quot.sound`. It records the theorem list and source hashes.

**Verified:** all 33 declarations compiled and passed the exhaustive axiom
audit in [GitHub Actions run 48817864925](https://github.com/WillyNilsson/open-math-agents/actions/runs/48817864925)
at commit `4ac6f65ff978285bd0e07ce8a8c55c36c558c0ed`. The downloaded artifact's
SHA-256 was checked and every recorded Lean source hash was compared with
this package. The breakdown is 8 local-comparison declarations, 7 weighted-row
declarations, and 18 count-chain declarations.

[Verification receipt](../verification/LEAN_ACTIONS_RECEIPT.md),
[machine-readable audit](../verification/lean/lean-verification.json),
[count-chain scope](COUNT_CHAIN_SCOPE.md), and
[weighted-row scope](WEIGHTED_ROW_SCOPE.md) specify exactly what is proved.
