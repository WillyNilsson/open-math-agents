# Independent review of the joined faithful-state range

Reviewed on 11 December 2026 after the scalar package's fresh 57-declaration audit.

## Result

I found no mathematical statement, normalization, data-ordering, or endpoint defect in the three modules:

- `FaithfulSpectralLaw.lean`;
- `FaithfulNecessaryRange.lean`;
- `FaithfulExactRange.lean`.

The joined result establishes the complete feasible triples of affinity, symmetric second log moment, and ordered fourth modular moment for arbitrary finite faithful density matrices. Every feasible triple already has a commuting faithful realization on `Fin 2 × Bool`, hence in dimension four.

## Definitions and ordering

The actual quantities used are

\[
A=\operatorname{Re}\operatorname{Tr}\sqrt\rho\sqrt\sigma,\qquad
M=\frac12\operatorname{Re}\operatorname{Tr}[(\rho+\sigma)(X-Y)^2],
\quad X=\log\rho,\quad Y=\log\sigma,
\]

and

\[
T=X^2-2XY+Y^2,\qquad
J_4=\frac12\operatorname{Re}\operatorname{Tr}[\rho TT^\dagger+\sigma T^\dagger T].
\]

The ordered fourth expression is retained throughout. In general it is not the fourth ordinary power of \(X-Y\).

The imported atomic realization returns its data in the order \(A,M,J_4\). `fourDimensional_of_two_atoms` unpacks those conclusions in that order and explicitly repacks them into `FourDimensionalRealizable M J4 A`. There is no permutation error.

## Necessity

`faithful_spectral_law` produces a nonnegative normalized law of squared gaps from the actual block Gibbs/swap construction. The index set is \(((\iota\times\mathrm{Bool})\times(\iota\times\mathrm{Bool}))\); zero weights are allowed and handled by the scalar Jensen equality theorem.

The overlap identity uses \(\sqrt{\Delta^2}=|\Delta|\), the evenness of cosh, and the factor \(1/2\). The first and second moments of the squared-gap law are exactly \(M\) and \(J_4\), respectively.

`faithful_affinity_data_cases` exhausts all possibilities:

1. \(M=0\) implies \(J_4=0,A=1\).
2. \(M>0,J_4=M^2\) gives the singleton \(A=F(M)\).
3. \(M>0,J_4>M^2\) gives \(F(M)<A\le U(M,J_4)\).

Nonnegativity of \(M\) and the feasibility bound \(M^2\le J_4\) exclude all other cases. Strict Jensen makes the nondegenerate lower endpoint genuinely open. The upper endpoint remains closed.

## Sufficiency and dimension

The two squared-gap atom locations are nonnegative, and both atom probabilities are strictly positive. Taking their square roots in `exists_atomic_squared_realization` therefore produces a faithful commuting binary block for each atom, including the zero-gap atom at the upper endpoint.

The endpoint \(M=J_4=0,A=1\) is realized through the zero-variance construction with two identical zero atom locations and probabilities \(1/2,1/2\). Thus the dimension-four witnesses remain faithful even in this degenerate case.

The final theorem `fourDimensional_exact_range` is an equivalence for all real \(M,J_4,A\), with no separate feasibility assumptions silently omitted. `faithful_pair_has_fourDimensional_realization` then transports the exact three quantities of any finite faithful pair to such a commuting four-dimensional pair.

This dimension reduction is a statement about the three recorded scalar quantities. It does not assert an equivalence of the full quantum statistical models or a channel taking the original pair to the constructed one.

## Verification hygiene

The observed root receipt reports all 13 declarations audited, zero warnings, and only the three standard Lean axioms.

At review time that receipt imported the development scalar outputs from `scalar_range/build/lib/lean`. Three of those object files predated warning-only source cleanup. The final frozen scalar source manifest and fresh audit instead correspond to `scalar_range/verified/lib/lean`. This does not change any theorem statement or mathematical proof, but the final aggregate reproduction should use the verified directory or rebuild those scalar sources first. The parent was notified before publication.

No reviewed proof source was edited.
