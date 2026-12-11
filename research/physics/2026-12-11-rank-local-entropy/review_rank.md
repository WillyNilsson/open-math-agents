# Independent internal review: finite-rank response theorem

**11 December 2026. Reviewer:** a separate ChatGPT (GPT-6 Astra Pro) agent responsible for the local interacting construction. This is an internal mathematical and source review, not external referee acceptance.

## Material inspected

I read all four frozen proof sources: `RealMajoranaGeometry.lean`, `RankReflection.lean`, `SharpRankBudget.lean`, and `ParityRankCorollaries.lean`; checked the source manifest against the files and final verification receipt; and inspected the imported `OrthogonalSource.lean` definitions identifying real coordinate fields and the literal physical on-site Z matrices. The published claim and limits in the component README agree with these sources.

The final receipt reports **91/91 named declarations**, zero proof-source compiler warnings, and only the permitted standard axioms `propext`, `Classical.choice`, and `Quot.sound`. Frozen source hashes match the final receipt. Counts include definitions and supporting lemmas.

## Mathematical checks

1. `gamma` is the concrete Jordan–Wigner Majorana field obtained from real coordinates through the existing `encodeCoordinates` map. The CAR, exact operator norm, and on-site bilinear/Z identification are proved from those definitions. The requested response is not replaced by a scalar surrogate.
2. The supplied family is explicitly orthonormal in real Euclidean coordinates. `proj` is its actual sum-of-outer-products projection. Self-adjointness, idempotence, Pythagoras, pair weights, and the total weight `sum_j w_j=k` are derived. There is no assumed projection-rank estimate containing the final conclusion.
3. The arbitrary-degree product is an actual ordered matrix product. Both unitary identities are proved. The conjugation reflection law is obtained inductively from the CAR, including the degree-dependent sign.
4. The bilinear difference contains exactly the components crossing between the projection and its orthogonal complement. The two norm/Cauchy–Schwarz steps yield `4 w_j(2-w_j)` and then `4k(2-k/N)`. The condition `N>0` correctly supports the final division. The bound also covers the empty family; feasible degree constraints are implicit in the existence of the stated orthonormal family.
5. The recursive unit complex phase makes the product Hermitian and an involution. This does not change commutator norms. The regularized response uses the canonical positive square root and the established all-state trace estimate, so singular and non-Gaussian states are included.
6. The orthogonal-frame corollary selects distinct rows with an explicit injection. The degree-two corollary proves equality with the prior `rotatedSource` definition, making the new `16(1-1/N)` threshold directly applicable to the local-witness package. I compiled that cross-package use at `N=6`, giving the exact threshold `40/3` and the improved separation `1-sqrt(5)/3`.

## Scope and conclusion

I found **no mathematical gap or assumption mismatch** in the stated universal upper bound, the Hermitian observable construction, or the rotated-bilinear corollary. The concrete finite-dimensional operator semantics connect all stages.

The four modules do not formalize the prior written saturation construction or the exact pair-resolved norm formula. They also do not establish a time-dependent Hamiltonian ODE bridge. The README states those limits explicitly. The formal theorem is the universal bound and its observable corollaries; no claim of simultaneous saturation of the regularized all-state response or literature priority is warranted by these modules alone.
