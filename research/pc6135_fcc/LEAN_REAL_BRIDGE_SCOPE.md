# Real-vector Gram bridge

## The new theorem

`PC6135.twelve_real_roots_force_det_four` concerns actual vectors in `RealTriple = ℝ × ℝ × ℝ`.

It takes three independent real basis vectors `a,b,c`, each with squared norm two, and assumes that their mutual inner products are integers. It also takes twelve distinct real vectors, each of squared norm two, whose three inner products with `a,b,c` are integers. It concludes that the Gram determinant of `a,b,c` equals four.

The off-diagonal basis-code bound `{-1,0,1}` is not an assumption of the final theorem. It is proved from real norm constraints and independence. Integer inner products first lie in `[-2,2]`. The real Gram determinant is the square of the coordinate determinant, so it is positive. Kernel enumeration then eliminates every code containing an endpoint `±2`.

## Proof components

1. Nonnegativity and polarization identities for real squared norms.
2. The real identity `det(Gram(a,b,c)) = det(a,b,c)^2`.
3. The real identity `kᵀ adj(G) k = ||v||² det(G)`, where `k` contains the inner products of a real vector `v` with the basis.
4. Integer inner-product bounds from nonnegative squared norms of `a-v` and `a+v`.
5. Membership of every real root's integer code in the finite candidate list.
6. Injectivity of those codes, proved from three explicit real Cramer identities and the nonzero basis determinant.
7. An exact finite candidate-set cardinality table: determinant four has twelve candidates, determinant six has eight, determinant eight has six.
8. A `Fintype.card_le_of_injective` argument excluding determinants six and eight in the presence of twelve distinct real roots.

The module contains sixteen named theorems and uses `decide`, not `native_decide`, for finite certificates. It introduces no new axioms or `sorry` declarations. Successful compilation and axiom auditing were established in run 48794602441 (46 supporting theorems), then reconfirmed in run 48796947615 (61 supporting theorems). See evidence/lean-verification.json for the final source hashes.

## What remains outside the module

The theorem does not prove that the local potential defect vanishes, derive the distance-shell constraints from the potential, select an independent triple from a perfect star, construct a global orthogonal transformation to the standard D3 roots, establish star propagation, or formalize compactness and crystallization. Its input assumptions are meaningful geometric hypotheses already proved in the written argument, rather than the desired determinant conclusion.

The new module therefore closes a substantial real-to-integer enumeration gap, while remaining a supporting formalization rather than the full crystallization theorem.

## Primary API checks

Mathlib sources were consulted at pinned revision `56a005855ea17e0b0958f73ec801ae140b0a1679`:

- `Mathlib/Data/Fintype/Card.lean`: `Fintype.card_le_of_injective` and `Fintype.card_coe`.
- `Mathlib/Data/Finset/Card.lean`: finite image cardinality APIs (the final proof uses the Fintype route).

The determinant, adjugate quadratic and Cramer identities were also independently expanded symbolically in SymPy 1.14.0. All residual polynomials were identically zero. This preliminary symbolic check was followed by the successful commit-specific Lean build.
