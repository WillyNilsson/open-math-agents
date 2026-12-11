# Mathematical review and scope of the exact-distance completion

This note records the author's internal mathematical checks and the precise boundary of the new formalization. It is not external refereeing. The parent research agent also separately inspected the main algebraic and degree-cutoff source statements before publication.

## 1. Why trace orthogonality holds

Write Z_j for the actual on-site Pauli density and gamma_a for the existing basis Majorana with coordinate a=(site,component). The earlier exact commutator-norm theorem gives

`||[gamma_a,Z_j]|| = 0` whenever j differs from the endpoint site of a.

`basisMajorana_commutes_density` derives exact commutation from this norm-zero equation. Thus a product of Majoranas commutes with Z_j whenever none of its factors has endpoint j. A list of r Majoranas has at most r endpoint sites, even when coordinates repeat. If r<N, the proof compares the cardinality of its endpoint set to the N-site universe and produces an actual missing site.

For a Hermitian A that anticommutes with every Z_j, an untouched site gives

`Z_j (A*B) = -(A*B) Z_j`.

Since Z_j squared is the identity, cyclicity of trace gives `Tr(A*B)=-Tr(A*B)`, hence zero over the complex numbers. The proof carries this through to `Tr(A†B)=0` and extends it by complex span induction. No claim about coefficient sparsity, Hermiticity or normalization of B is used.

For the even quadratic space the same argument needs at least three sites: there is a site outside the two possible endpoints. The physical static application has six sites and therefore satisfies this condition. The source theorem is slightly more general than the even-N>=4 statement in the prior written note.

## 2. Why the distance is an exact operator-norm statement

The proof uses the unnormalized Hilbert–Schmidt square `hsSq B = Re Tr(B†B)` and derives

`hsSq B <= dim * ||B||^2`.

This follows from the earlier checked matrix norm lemma applied to B times the identity; it uses the Euclidean operator norm, not the entrywise supremum norm. Trace orthogonality gives the exact expansion

`hsSq(A-B) = hsSq A + hsSq B`.

For unitary A, `hsSq A = dim`, so nonnegativity of `hsSq B` implies `||A-B|| >= 1`. Zero is in each linear comparison space and has error `||A||=1`. This gives both the universal bound and an attained minimum, then the literal `Metric.infDist` identity.

For normalized bilinear-orbit elements Y, Hermiticity and unitarity follow from the previously proved orthogonal-row Majorana identities. Consequently `hsSq Y = dim` and the lower bound is sqrt(2). The explicit minimizing candidate is any original local Z_j: it is in the orbit by the earlier exact identity-rotation theorem, and anticommutation gives `(A-Z_j)†(A-Z_j)=2I`. The C*-norm identity then gives exactly sqrt(2).

## 3. What the spaces contain

`quadraticSpace` is the complex span of the identity and all gamma_a gamma_b. Including a=b permits constants again because gamma_a squared is the identity; it creates no gap in the definition. This is the full even quadratic space used in the earlier notes. Linear Majoranas are not included in this definition.

`lowDegreeSpace N d` is more inclusive: it contains every ordered word of length at most d, including zero-length identity, all linear terms when d>=1, and both parity sectors. Repeated coordinates are permitted. Every standard Majorana polynomial of degree at most d is therefore covered. The formal theorem with d=2 covers constant, linear and quadratic terms together; the six-site d=5 theorem covers all degrees through five.

The orbit is precisely the existing real-orthogonal normalized bilinear orbit. Its definition does not silently expand to every normalized element of the quadratic linear space. The stronger lower-degree subspace theorem separately covers arbitrary unnormalized complex combinations.

## 4. The connection to dynamics and perturbations

The actual six-site endpoint formula is imported from `StaticMain` and `StaticEvolution`; it is not assumed as a new axiom. Every physical conclusion includes the literal `timeEvolution staticHamiltonian (onSite 6 5 pauliZ) (3*pi/4)` expression. The all-X corollaries provide a separate explicit arbitrary-size family, without making an unsupported claim about an all-size dynamic proof.

The imported `DuhamelStability.evolution_perturbation_bound` is a new sibling proof. Its source differentiates a product of two unitary matrix exponentials, uses a Banach-space mean-value inequality, and expands the difference of two conjugations. This package substitutes the checked Hermiticity of H and the unit norm of Z_5, derives the coefficient 3*pi/2 at t=3*pi/4, and applies the one-Lipschitz property of distance to a fixed set.

The perturbation V is an arbitrary Hermitian matrix, so the distance theorem is valid in particular for Hermitian nearest-neighbor and parity-preserving perturbations. A norm bound on V concerns the whole perturbation. Per-bond tolerances require a separate sum-of-norms estimate. No dimension-uniform fixed-per-bond disorder claim is made.

A positive operator-distance conclusion is distinct from a positive-temperature Gibbs-response conclusion. This package proves the former; the sibling perturbation research package handles thermal response separately. None of these distance theorems establishes chaos or representation-independent nonintegrability.

## 5. Verification evidence

The final clean rebuild compiled all five frozen source modules and the generated audit, with zero warnings or errors. All 48 named declarations are audited. No declaration depends on an axiom outside `propext`, `Classical.choice`, and `Quot.sound`. The source scan rejects `sorry`, `admit`, `axiom`, and `native_decide`; source and verifier hashes are frozen in the manifest.

The final package deliberately excludes scratch test files and compiled source-folder artifacts. Reproduction starts from source and generated dependency import directories. The local receipt identifies exact compiler, Mathlib and dependency identities. Hosted compilation and any external review must be reported separately by the publication record.

**Credit:** Project direction by Willy Nilsson; mathematical work, code, formalization and this internal review note by ChatGPT. No literature-priority claim is made.
