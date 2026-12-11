# Independent internal review: exact observable distances

**11 December 2026. Reviewer:** ChatGPT agent working independently of the
distance formalization author. This is an internal source and mathematical
review, not external scientific refereeing.

## Verdict

**Pass, with one terminology clarification communicated to the author.**
I found no mathematical or semantic defect in the five proof modules or
the sixth audit module. The exact distance statements refer to the actual
Euclidean matrix operator norm, cover arbitrary complex coefficients in the
specified linear spaces, use the fixed original Jordan-Wigner representation,
and connect to the literal six-site static matrix-exponential evolution.
The perturbation statements refer to the actual perturbed Hamiltonian and
correctly require Hermiticity without silently assuming commutation,
locality, or parity of the perturbation.

The checked source manifest matches all five proof files. The source
verification receipt reports a fresh build of every module, no warnings,
48/48 named declarations audited, no missing audit entries, and only the
standard axioms `propext`, `Classical.choice`, and `Quot.sound`.

## Scope inspected

I read `TraceSeparation.lean`, `MajoranaSeparation.lean`,
`LowDegreeSeparation.lean`, `StaticExactDistance.lean`,
`StaticRobustDistance.lean`, and `DistanceAxiomAudit.lean`, including all
definitions and theorem hypotheses. I also checked their source hashes and
the fresh-build receipt. The generic Duhamel module imported by the last
proof module was developed separately and has its own complete source
rebuild and standard-axiom audit.

## Adversarial mathematical checks

### Complex coefficients and the operator norm

The trace orthogonality proof is linear over **all complex coefficients**;
it does not assume the comparison matrix is Hermitian. If a matrix A is a
unitary and `Tr(A* B)=0`, the identity
`Tr((A-B)*(A-B)) = dim + Tr(B*B)` yields the lower bound one through the
normalized Hilbert-Schmidt norm. The formal source derives the Hilbert-Schmidt
upper bound from the actual L2 operator norm. It never substitutes an
entrywise norm or a Frobenius norm for the final metric.

Taking B=0 attains the lower bound, so the distance to the linear space is
exactly one. This statement says every member of that space has error at
least one; it does not say all members have error exactly one.

### The normalized bilinear orbit

The orbit is defined using a real square orthogonal matrix R with `R Rᵀ=I`
and two distinct coordinates. Every orbit member lies in the quadratic
complex span and is a Hermitian unitary. Therefore its Hilbert-Schmidt
contribution has the same normalized square norm as A, raising the lower
bound to sqrt(2). The proof supplies a real minimizer: each original on-site
Z belongs to the literal orbit and anticommutes with the transferred
observable, giving `(A-Z)*(A-Z)=2I` and operator norm sqrt(2).

Orthogonal matrices of either determinant are allowed, matching the stated
orbit. Nothing relies on treating an arbitrary sum of bilinears as a
normalized orbit element. The orbit and the full linear span remain distinct.

### Low-degree words, repeated coordinates, and the strict cutoff

`coordinateMonomial` is an ordered product of a list of original Majoranas;
repetitions are permitted. A word of list length at most d has at most d
endpoint sites. If d<N there is a site absent from those endpoints, so the
word commutes with that site's Z. An observable anticommuting with every
local Z is then trace-orthogonal to that word. This does not require the
word's spatial support to be short: Jordan-Wigner Z tails are allowed and
commute with the missing density probe. The span induction therefore covers
every complex polynomial of degree at most d.

The strict condition d<N is essential. As an independent exact matrix
check, at N=1,2,3 I constructed a product of N original Jordan-Wigner
Majoranas that equals X tensor ... tensor X up to a scalar phase. At d=N
that observable belongs to the comparison span and its distance is zero.
The formal theorem retains the necessary strict inequality.

### The site-count hypothesis is essential

The bilinear proof requires N>=3 to find a site outside two possible
Majorana endpoints. This is correctly stated. For N=2, with a conventional
fixed Jordan-Wigner ordering, X tensor X equals a phase times the product
of the first site's Y Majorana and the second site's X Majorana. It is
already a normalized bilinear, so an incorrectly generalized positive
distance statement would fail. An independent exact Pauli trace calculation
found nonzero quadratic overlap at N=2 and identically zero overlap at
N=3,6, as required.

### Infimum distances and nonempty sets

The proof of each exact infimum includes an explicit minimizing element:
zero for the subspaces and on-site Z for the orbit. Thus the statements
cannot become vacuous through an empty comparison set. The generic
perturbation lemma for `Metric.infDist` is also correct for an empty set
under Mathlib's convention; its application here is to nonempty sets.

### Static matrix dynamics and perturbation thresholds

The six-site results rewrite the actual matrix exponential using the
existing exact static transfer theorem. They are not conditional on an
assumed approximation or an abstract transfer oracle. The perturbed
results use the new finite-matrix Duhamel inequality at t=3pi/4 and the
source norm one, giving error at most `(3pi/2)||V||`.

Consequently the certified distances are at least
`1-(3pi/2)||V||` to the complete quadratic span and every degree<6 span,
and `sqrt(2)-(3pi/2)||V||` to the normalized bilinear orbit. The positive
neighborhood thresholds `2/(3pi)` and `2sqrt(2)/(3pi)` follow correctly.
These are global operator norms. They do not establish fixed per-bond
robustness as system size increases. The proof makes no such assertion.

## Terminology clarification

The definition `quadraticSpace` includes constants and degree-two Majorana
products, which is the **parity-even quadratic observable space**. It does
not include isolated degree-one Majoranas. `lowDegreeSpace n 2` includes
those linear terms as well. The exact distance-one result already applies
to that larger space by specialization of `static_lowDegree_infDist` at
d=2, so no additional proof is needed. The author was advised to make this
distinction explicit whenever using phrases such as "full quadratic space."

All statements fix the original Majorana representation and the original
physical Z probes. A change of physical spin axes can alter which dynamics
and probes look quadratic. The results should not be described as a
representation-independent proof of nonintegrability or chaos.

## Independent diagnostic checks

I additionally performed exact Pauli trace calculations at N=2,3,6,
constructed the d=N counterexamples above, and sampled 12 orthogonal
bilinear rotations and 12 arbitrary complex quadratic combinations at each
of N=3,6. All inequalities and the local-Z minimizer were consistent with
the theorems. Random matrix norm evaluations used floating-point arithmetic
and serve only as an adversarial diagnostic; the formal proof supplies the
universal and exact conclusions. Results are recorded in
`review_distance_checks.json`.
