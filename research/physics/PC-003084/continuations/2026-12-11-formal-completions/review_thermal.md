# Independent internal review of the thermal-overlap formalization

**Reviewer:** a separate ChatGPT agent from the agents who implemented the
thermal modules. **Date:** 11 December 2026.

## Scalar and finite Gibbs-spectrum modules

**Assessment: no mathematical or semantic gap found in the stated scope.**
I read both source files in full, their README, the portable verification
runner, the declaration inventory and verification receipt. I independently
checked the analytic derivatives and the spectral normalization on paper.

Reviewed source hashes:

- `ThermalScalar.lean`:
  `c31056545ccf60a891a975945902a9da989464b29053a9dc88bfceee60eebecd`.
- `ThermalGibbs.lean`:
  `a45f7ac0c724c9fa1db90d066942bb0d93ce1da9d84b7a7a4dbd47a8590691db`.

### Mathematical checks

1. The function is exactly `1 / cosh(sqrt y)`. Its second derivative for
   positive `y`, writing `x = sqrt y`, has numerator
   `x(sinh(x)^2 - 1) + sinh(x)cosh(x)` and positive denominator
   `4 x^3 cosh(x)^3`. Differentiating that numerator gives
   `3 sinh(x)^2 + 2 x sinh(x)cosh(x)`, nonnegative for `x ≥ 0`.
   The proof treats zero using continuity on the closed half-line and
   differentiates only in the positive interior.
2. Weighted Jensen is applied to squared energy-gap variables with
   explicitly nonnegative weights and a strictly positive total mass.
   Convexity, normalization and the desired inequality are derived rather
   than supplied as hypotheses.
3. The Boltzmann partition function is positive for every real inverse
   temperature on a finite nonempty energy list. Its probabilities are
   positive and sum to one.
4. The pair identity uses the arithmetic/geometric ratio of two Boltzmann
   weights. The sign of the energy gap and inverse temperature is handled
   by the evenness of cosh. The resulting denominator is correctly
   `cosh((abs beta / 2) * sqrt(V / R))`.
5. Transition intensities need only be nonnegative; no symmetry,
   normality, stochasticity or unitary condition is smuggled into the
   arbitrary-operator spectral model.
6. Zero total mass is proved equivalent to all intensities vanishing.
   The positive-mass theorem therefore does not omit a nonzero-intensity
   degeneracy. Exact two-level saturation has `R=1`, `V=kappa^2`, and
   `Q=1/cosh(beta*kappa/2)`, including zero beta and zero kappa.

### Formal and reporting checks

The recorded 48-declaration audit covers both modules. The runner compiles
the sources before the audit, compares source hashes before and after,
rejects admitted proofs and new axiom declarations, and rejects transitive
axiom dependencies outside `propext`, `Classical.choice`, and `Quot.sound`.
The stored source hashes match the files I reviewed. The compilation logs
are empty, consistent with the reported clean builds.

The README accurately identifies these two files as finite real-spectrum
and nonnegative-intensity theorems. They do not themselves diagonalize an
arbitrary Hermitian matrix, identify the spectral sum with a canonical
square-root trace, or bound the moment by a commutator operator norm.
Those are required matrix bridges, and the documentation does not claim
them implicitly. The two-level saturation is proved as a spectral swap
intensity; the matching concrete matrix interpretation belongs to the
matrix extension.

## Companion matrix extension

**Assessment of the matrix modules: no mathematical or semantic gap
found.** I read `DiagonalThermalMatrix.lean`,
`UnitaryThermalMatrix.lean`, `GibbsMatrixBound.lean`, and
`ThermalMatrixSharpness.lean` in full, followed by the complete
`ThermalUnitaryBound.lean` extension and the exact two-level commutator-norm
sharpness addition. I also reviewed the portable verification runner and
the completed fresh-build receipt, and checked that every current source
hash matches the successful receipt.

Reviewed final matrix-source hashes:

- `DiagonalThermalMatrix.lean`:
  `376d46c07ec1dc85034d550b080b2fdff9fb38ee81390384787a453e7eb38179`.
- `UnitaryThermalMatrix.lean`:
  `2b559663f7abf7c6ffee6e3738ccebb6b982bf2bec370436f64e1baa04ad449c`.
- `GibbsMatrixBound.lean`:
  `a19383ea305565f96ebb8d5d95616e2890b3899eb4fbc14b8a19a78ccace4a06`.
- `ThermalUnitaryBound.lean`:
  `76543ffbcdb304874caa8441e6a92f1c0f576a28fbeb82a22f76b716cda204cd`.
- `ThermalMatrixSharpness.lean`:
  `3cb14ec240f4117aee1f4b879060e2664dcd3131d6b1a3e354c53576738c66cb`.

The final receipt `thermal_matrix_verification.json` has SHA-256
`460eba1c74467b540ed576ed2083f2271d1589ea3db6a978c90fb2132864710b`.
It records a fresh successful build of all five matrix modules, the two
scalar dependencies, and the published `TraceBound` dependency. All eight
source compilation logs are empty. The axiom audit covers **147 of 147
named declarations: 89 new matrix declarations and 58 dependency
declarations**, with only `propext`, `Classical.choice`, and `Quot.sound`;
there are no missing declarations, unexpected axioms, or source drift.
The runner excludes previous project libraries from its import path and
removes the package outputs before rebuilding; its dependency source
hashes and the Mathlib commit are pinned.

For a finite nonempty complex matrix index type, real inverse temperature
`beta`, Hermitian Hamiltonian `H`, and arbitrary complex matrix `D`, the
definitions are exactly

\[
 Z=\operatorname{Tr}(e^{-\beta H}),\qquad
 \rho=Z^{-1}e^{-\beta H},\qquad K=\sqrt\rho,
\]

\[
 Q=\Re\operatorname{Tr}(K D^\dagger K D),\quad
 R=\tfrac12\Re\operatorname{Tr}\!\left(\rho(D^\dagger D+DD^\dagger)\right),
 \quad V=\tfrac12\Re\operatorname{Tr}\!\left(\rho(C^\dagger C+CC^\dagger)\right),
 \quad C=HD-DH.
\]

For `R > 0`, `gibbs_trace_moment_bounds` proves

\[
 \frac{R}{\cosh\!\left(\frac{|\beta|}{2}\sqrt{V/R}\right)}
 \le Q\le R.
\]

When `R = 0`, the nonnegativity and upper-bound theorems give `Q = 0`.
The unconditional Lean statement also covers this case using Lean's total
division convention; a conventional mathematical statement should specify
the zero case separately rather than leave `V/R` undefined.

The main semantic checks were:

1. The matrix Gibbs density uses the actual matrix exponential. Its
   partition function is defined using the real part of the trace, and
   spectral transport proves that this is the positive real sum of
   Boltzmann factors. Positivity and trace one are proved, not assumed.
2. The matrix half-Gibbs expression is proved equal to the canonical
   `CFC.sqrt` by its square and positivity. This closes the square-root
   identification rather than choosing an arbitrary factor of the density.
3. The arbitrary-Hermitian-matrix bridge invokes Mathlib's spectral
   theorem and transports the actual probe into that eigenbasis. The
   conclusion has no eigenbasis, transition-weight, or commutator formula
   supplied as a hypothesis.
4. The diagonal calculations use `abs(D_ij)^2` without requiring `D` to be
   Hermitian, normal, or unitary. The symmetric response is precisely the
   arithmetic weighting `(p_i+p_j)/2`, and the commutator moment has the
   squared actual gap `(E_i-E_j)^2`. Index transpositions in the trace and
   Hilbert--Schmidt formulas are handled correctly.
5. Unitary transport preserves the matrix exponential, trace, adjoint,
   products, positive semidefiniteness, and all three response quantities.
   Therefore the inequality is not restricted to diagonal Hamiltonians.
6. The concrete two-dimensional witness is the off-diagonal swap matrix
   and a Hamiltonian with energies `+kappa/2` and `-kappa/2`. Hermiticity,
   the probe's square-one identity, `R=1`, `V=kappa^2`, and the actual
   canonical trace `Q=1/cosh(beta*kappa/2)` are proved. The moment lower
   bound is attained for every real `beta` and `kappa`, including zero.
7. `ThermalUnitaryBound.lean` proves the ordinary response bound
   `R <= ||D||^2` from both Hilbert--Schmidt product inequalities and the
   normalized Gibbs half-density. For an arbitrary unitary probe, `R=1`
   follows from both unitary product identities and `trace(rho)=1`.
   Applying the same response bound to the actual commutator gives
   `V <= ||[H,U]||^2`. Therefore the final canonical trace theorem proves

   \[
   \operatorname{sech}\!\left(\frac{|\beta|}{2}\|[H,U]\|\right)
   \le\Re\operatorname{Tr}(\sqrt\rho\,U^\dagger\sqrt\rho\,U)\le1.
   \]

   The matrix norm is the Hilbert-space operator norm. No band support,
   assumed moment bound, or assumed response normalization remains in this
   theorem; only Hermiticity of `H` and actual unitarity of `U` are required.
8. The sharpness extension proves, for the concrete two-level family,
   `[H,D]^dagger [H,D] = kappa^2 I` and hence the actual Hilbert-space
   operator norm `||[H,D]|| = abs(kappa)`. Its membership in the matrix
   unitary group is proved from the Hermitian and square-one identities.
   The exact overlap
   therefore also attains the operator-norm lower bound, not only the
   moment refinement.

This is a finite-dimensional result at finite real inverse temperature.
It does not include an infinite-dimensional extension or the
zero-temperature limit as an additional theorem. The source does not
restrict the thermal theorem to a locality class of Hamiltonians.

## Review limitations

This is an independent internal source and semantic review, alongside Lean's
kernel check. It is not external expert acceptance or a literature-priority
assessment. I did not edit the reviewed thermal sources.
