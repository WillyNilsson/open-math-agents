# Internal review record

**11 December 2026. Scope: complete written mathematics with separate finite diagnostics.**

The root research agent independently read the complete `DEGREE_TAIL_THEOREM.md` and reported no defect in the exact degree-tail/minimizer argument, normalized even-degree orbit construction, reflection residue classes, finite-horizon constant (error 1/8 yielding time density 1/6), all-time thermal norm estimate, or actual-Gibbs structured perturbation derivation.

The implementation agent separately checked the literal Pauli/Jordan–Wigner identities using exact integer phases and independently constructed the full matrix evolution and Gibbs response. The saved deterministic diagnostics pass. The written theorem is not inferred from these finite checks.

The review explicitly distinguishes the fixed original Majorana representation from alternative free encodings; distinguishes operator Schmidt rank of the observable from implementation memory of its unitary channel; and distinguishes the arbitrary reflection-symmetric infinite-time result from the uniform-chain polynomial horizon. The endpoint cancellation and arbitrarily small nonzero endpoint examples delimit the perturbation and time claims.

The literature comparison recognizes established perfect transfer, spectral dephasing, operator-size/Krylov relations, finite MPOs and sequential MPS preparation. Priority for the exact combined norm result is unestablished. This is an internal mathematical review, not external refereeing or acceptance.

Any accompanying Lean module certifies only its explicit abstract statement. The physical all-size chain and original-degree identification remain written mathematics unless a later source explicitly proves those bridges.

## Final package additions

The root research agent also independently inspected the actual `CliffordTailDistance.lean` source and its assumptions, reporting the scope sound. Its own fresh build and exhaustive audit passed for all 10 named declarations, with zero warnings and only the standard `propext`, `Classical.choice`, and `Quot.sound` axioms. The abstract source proves the matrix norm and exact infimum from supplied Hermitian CAR and full-subspace trace orthogonality; it does not formalize the physical chain bridge.

The root agent independently checked the weighted two-block argument in `CENTERED_AFFINITY_EXTENSION.md`: partition function 2cosh(c/2), overlap equal to affinity/cosh(c/2), commutator norm ||log rho−log sigma−cI||, exact binary endpoint ratio, and the Gibbs spectral-width consequence. The note also supplies the underlying spectral/Jensen proof. This extension remains written mathematics, with its own separate deterministic noncommuting-matrix diagnostics; no Lean status is claimed for its centered or trace-distance statements.

The N=64 uniform-chain figure was visually inspected by both the implementation and root agents. Its plotted values come from the invariant Jacobi-chain calculation and are numerical illustrations of the written exact identities. The accompanying code, CSV, plot metadata, and PNG/PDF are included in the manifest.
