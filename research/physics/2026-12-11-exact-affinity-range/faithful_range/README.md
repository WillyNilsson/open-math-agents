# Complete quantum affinity range in four dimensions

**11 December 2026. Three proof modules, 13 named declarations, fresh build and exhaustive standard-axiom audit passed with zero warnings.**

This package joins the actual noncommuting-state spectral law, the exact scalar interval, and the explicit faithful-state realization. Its main theorem is an equivalence for all real data M, J4, A. Every allowed triple is realized by commuting positive-definite trace-one matrices indexed by `Fin 2 × Bool`, a four-dimensional Hilbert space.

## The exact statement

For faithful density matrices rho and sigma, put X=log(rho), Y=log(sigma), L=X−Y and T=X²−2XY+Y². The data are

\[
M=\tfrac12\operatorname{Tr}[(\rho+\sigma)L^2],\qquad
J_4=\tfrac12\operatorname{Re}\operatorname{Tr}(\rho TT^\dagger+\sigma T^\dagger T),
\qquad A=\operatorname{Tr}(\sqrt\rho\sqrt\sigma).
\]

The ordered expression defining J4 matters for noncommuting states. In general it is not the ordinary fourth power of L.

Write F(y)=sech(sqrt(y)/2) and

\[
U(M,J_4)=1-\frac{M^2}{J_4}\left[1-F(J_4/M)\right].
\]

The complete feasible set consists of exactly these cases:

| Moments | Allowed affinity |
|---|---|
| M=0, J4=0 | A=1 |
| M>0, J4=M² | A=F(M) |
| M>0, J4>M² | F(M)<A≤U(M,J4) |

Every other real triple is impossible for faithful finite states. In the nondegenerate case the lower endpoint is an unattained infimum and the upper endpoint is attained. The separately verified scalar continuous family approaches the lower endpoint while holding both moments exactly fixed.

The declaration `FaithfulRange.fourDimensional_exact_range` proves the equivalence

```lean
FourDimensionalRealizable M J4 A ↔ FeasibleData M J4 A
```

`FourDimensionalRealizable` includes literal `Matrix.PosDef`, trace-one, `Commute`, and equalities with the actual `FaithfulAffinity.logMoment`, `logFourthMoment`, and `affinity` definitions. It is not a predicate that assumes a supplied correspondence with an abstract probability law.

`FaithfulRange.faithful_pair_has_fourDimensional_realization` then proves that every faithful finite pair, of any dimension and with arbitrary noncommutation, has exactly the same three data as some commuting four-dimensional pair. This matches three statistics; it makes no assertion about preserving the full states, measurements, or dynamics.

## Proof architecture

`FaithfulSpectralLaw.lean` obtains a nonnegative normalized squared-gap law from the literal block Hamiltonian and block-swap unitary of the preceding faithful-state package. Its second moment, fourth moment and sech average equal M, J4 and A. This is the necessity bridge for arbitrary noncommuting states.

`FaithfulNecessaryRange.lean` applies strict finite Jensen, the zero-mean and zero-variance cases, and the previously proved fourth-moment upper bound. It gives the complete three-way necessary classification.

`FaithfulExactRange.lean` uses the scalar two-atom interpolation and the actual diagonal-state construction. For positive p,q with p+q=1 and squared gaps a,b, the four diagonal probabilities of rho are the paired entries

\[
\frac{p e^{\pm\sqrt a/2}}{2\cosh(\sqrt a/2)},\qquad
\frac{q e^{\pm\sqrt b/2}}{2\cosh(\sqrt b/2)}.
\]

Sigma swaps the signs within each pair. The atomic realization package proves the actual logarithm and square-root identities, positivity, normalization and commutation. The scalar package proves the exact interpolation by continuity and the intermediate value theorem. Thus no increase of dimension or direct-sum interpolation is needed.

## Verification

Lean is pinned at 4.35.0; Mathlib is pinned at `56a005855ea17e0b0958f73ec801ae140b0a1679`. The portable verifier `verify_range.py` clears its build folder, compiles all three sources, and audits every named declaration. It checks the source manifest and verifier hash and rejects incomplete audits, warnings, source changes and dependencies beyond `propext`, `Classical.choice`, and `Quot.sound`.

Build the preceding thermal, thermal-envelope, fourth-kernel, fourth-moment and faithful-state packages, then this continuation's scalar-range and atomic-realization packages. Pass their compiled output folders through repeated `--include` arguments. The scalar package's final output is `verified/lib/lean`; the atomic package's output is `build/lib/lean`. The aggregate runner supplies those paths and rebuilds all dependencies first.

`range_verification.json` records the successful fresh 13/13 audit. Documentation of sharp qubit upper extremizers is preserved in the preceding written range note; this formal package's realization guarantee is four-dimensional and commuting.

Research direction: Willy Nilsson. Mathematics, implementation, formalization and internal review: ChatGPT. Compilation establishes the encoded statements; external review and literature priority are separate questions.
