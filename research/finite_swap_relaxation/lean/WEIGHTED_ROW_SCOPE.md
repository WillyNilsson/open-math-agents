# Weighted-row formalization scope

Project direction: Willy Nilsson. Mathematical formalization: ChatGPT.

`FiniteSwap/WeightedRow.lean` contains a substantive finite-matrix theorem:
if every off-diagonal entry is nonnegative, every weight is positive, and
the weighted row sums are at most `-delta` times the corresponding weight,
then every real eigenvalue with a nonzero real eigenvector is at most
`-delta`. The proof chooses an actual maximal weighted absolute component
over the finite index type and treats both signs of that component. It does
not assume the claimed eigenvalue bound, a spectral gap, diagonal positivity,
or a matrix norm estimate.

The seven declarations are:

1. `FiniteSwap.eigenvalue_le_of_positive_weighted_max`
2. `FiniteSwap.weighted_row_eigenvalue_le`
3. `FiniteSwap.weighted_row_mulVec_eigenvalue_le`
4. `FiniteSwap.dual_cut_row_identity`
5. `FiniteSwap.dual_reservoir_row_identity`
6. `FiniteSwap.dual_reservoir_row_le`
7. `FiniteSwap.dual_delta_pos`

The last four declarations prove the exact square-root-weighted local row
identities and inequalities used for the branching-coalescing comparator.
The parameter `s` denotes the square root of the equilibrium vacancy
probability. The algebraic identities state `s != 0` explicitly; the
reservoir comparison assumes `0 <= s <= 1`.

These are components of the written uniform-gap proof. This module does not
yet formalize the construction of the empty-set dual matrix, completeness of
the centered empty-set basis, its similarity to the reversible generator,
the two-site positive-operator comparison, or the infinite-volume closure.
It therefore must not be described as a complete Lean formalization of the
physical stochastic-model spectral-gap theorem.

The generic finite maximum API was checked against
`Mathlib/Data/Finset/Max.lean` at pinned mathlib commit
`56a005855ea17e0b0958f73ec801ae140b0a1679`; its `exists_max_image`
declaration supplies the actual maximizing index.

Compilation and axiom-audit status are recorded by the parent package's
GitHub workflow. This note does not claim successful compilation in advance
of that run.
