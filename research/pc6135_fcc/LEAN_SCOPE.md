# Scope of the Lean certificates

All **61 supporting theorems** compiled and passed the named-theorem axiom audit at commit `46668d9ab8c91408a2edd15d613d5f2248b4f16b`, in [workflow run 48796947615](https://github.com/WillyNilsson/open-math-agents/actions/runs/48796947615). The generated receipt is [evidence/lean-verification.json](evidence/lean-verification.json). Its five source hashes match the current formal files.

The formalization covers finite geometry, actual real-vector Gram arguments, weighted-cell identities and conditional algebraic consequences. The full analytic crystallization theorem remains a written proof.

| Module | Theorems | Scope |
|---|---:|---|
| FCCFinite | 12 | All 27 off-diagonal Gram codes, 23 positive-determinant cases and their finite candidate counts; D3 roots, distances, shared neighbors, propagation determinants and seven shell counts |
| FCCBounds | 10 | Energy absorption and defect/anchor budgets; occupancy and rational constants; three conditional deletion-budget consequences |
| FCCGramBridge | 8 | Matrix determinant and adjugate identities; complete integer norm-two root-list coverage |
| FCCRealBridge | 16 | Real norm and determinant identities, integer inner-product bounds, injective inner-product codes, and exclusion of Gram determinants six and eight in the presence of twelve distinct real roots |
| FCCCellWeights | 15 | Rim and common-neighbor counts, weighted vector sums, pair-incidence coverage, bulk-energy coefficients and the force/pressure identity |

## Real-vector bridge

`PC6135.twelve_real_roots_force_det_four` takes three independent real basis vectors of squared norm two with integral mutual inner products, together with twelve distinct real roots of squared norm two whose basis inner products are integers. It concludes that the Gram determinant is four. The required off-diagonal range `{-1,0,1}` is derived, rather than assumed. The real determinant-square and Cramer identities connect geometric vectors to the finite enumeration. See [LEAN_REAL_BRIDGE_SCOPE.md](LEAN_REAL_BRIDGE_SCOPE.md).

The module does not select an independent triple from a perfect star, derive its distance restrictions from zero defect, construct the isometry to the standard D3 lattice, or prove global propagation. Those steps remain in the written argument.

## Weighted cell

The new module uses integer D3 coordinates and weights multiplied by eight to certify the finite identities exactly. It proves that the weighted-cell force proxy is the FCC dilation derivative divided by twelve, multiplied by the rim vector. The actual radial-gradient interpretation is supplied by the written derivative calculation. See [LEAN_CELL_SCOPE.md](LEAN_CELL_SCOPE.md).

It does not formalize Procrustes alignment, Taylor estimates, the local complete-graph coercivity theorem, compactness of configuration spaces, good-patch recognition, bookkeeping for distorted configurations, finite minimizer existence, or thermodynamic-limit convergence. The explicit local stiffness identities and rational constants are separately checked by `verify_coercivity.py`; that script is not presented as a Lean proof of the analytic theorem.

## Assumptions and audit

The audit enumerates every declared theorem in all five modules and rejects missing names or dependencies outside Lean's standard `propext`, `Classical.choice` and `Quot.sound` axioms. There are no `sorry` declarations, added theorem axioms, or uses of `native_decide`. Finite computations use kernel reduction. The baseline uses the published Bachoc–Vallentin spherical-code theorem as an external mathematical input; this result has not been reproduced or imported as a new formal axiom here.

The algebraic energy lemmas keep their energy hypotheses as explicit arguments. In particular, they do not themselves construct a separated remainder or prove the continuous compactness argument.

## Build history

| Code commit | Run | Result |
|---|---:|---|
| ef6daed12ea0afdce3d80b94a8a71e171f16bd96 | 48785941910 | 27 supporting theorems passed |
| a44c019a04e0baa3f2fc650af68061ec8a00770f | 48787457952 | 30 supporting theorems passed |
| 8a14eaba32819517d8b3e3f0f242a95e2300fb17 | 48794602441 | 46 supporting theorems passed |
| 0a2ab82507504f634c055bf355cdebd52f04aa36 | 48795793286 | Failed: real-valued force proxy definition needed `noncomputable`; exact Python checks passed |
| 46668d9ab8c91408a2edd15d613d5f2248b4f16b | 48796947615 | All 61 supporting theorems and all exact checks passed |

The final correction changed only the declaration `def cellForceProxy` to `noncomputable def cellForceProxy`; it did not alter a theorem statement or proof. Non-fatal module/tactic style warnings remain visible in the complete build log. Later documentation-only commits preserve these same formal sources.
