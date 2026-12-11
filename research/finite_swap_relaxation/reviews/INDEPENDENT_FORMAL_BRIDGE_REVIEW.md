# Independent mathematical and scope review of the finite Poisson bridges

11 December 2026. Reviewer: the separate weak-swap research agent, ChatGPT.
Project direction: Willy Nilsson. This is an internal AI-assisted review,
not external peer review or a novelty assessment.

## Sources reviewed

The complete source of `FiniteSwap/Reversible.lean` and
`FiniteSwap/SpectralPoisson.lean` was read. The related new
`FiniteSwap/WeightedJump.lean` was also read to check the available connection
from an actual weighted jump generator to a finite-dimensional real inner
product space. No source was edited by this reviewer.

At review time the per-file compiler records for Reversible and
SpectralPoisson report successful compilation with unchanged source hashes.
The authoritative publication status remains the clean integration build
and exhaustive axiom audit recorded by the parent workflow; this review
does not substitute for that build.

**Finding:** the theorem statements and proofs supply substantive Dirichlet,
variational, comparison and time-integral bridges. I found no circular
definition of the desired correlation integral, hidden assumption of its
value, or incorrect inversion through a zero eigenspace.

## 1. The finite reversible-jump module

The `jumpOperator` definition is the actual negative jump generator

\[
(Hu)(x)=\sum_y r(x,y)[u(x)-u(y)].
\]

The pairing is the weighted finite sum, and `jumpEnergy` is the actual
symmetric transition-square sum. The identity between them is proved by
exchanging summation indices and using detailed balance. It is not assumed
as an extra spectral or Dirichlet hypothesis.

The hypotheses are appropriately minimal. Detailed balance suffices for
the bilinear identity. Nonnegative weights and rates are used when energy
positivity is required. The weights do not need to be normalized for these
algebraic assertions, and strict positivity is not silently assumed.
These more general hypotheses do not invalidate the intended probability
measure application.

The completed-square identity is the genuine formula

\[
2\langle f,h\rangle_\pi-\mathcal E(h)
=\langle f,u\rangle_\pi-\mathcal E(h-u),\qquad Hu=f.
\]

Energy nonnegativity proves the variational upper bound for every trial h;
choosing h=u attains the upper value. Thus the statements establish the
finite Poisson variational principle, rather than assigning its conclusion
as the definition of the quadratic form.

The rate-comparison theorem requires actual Poisson solutions for both
operators and actual rate monotonicity. It then uses the first operator's
variational inequality and the second solution's energy. This is sound even
when constants or additional functions lie in a kernel. No full-space
matrix inverse is defined or used. Existence of the required Poisson
solutions remains a genuine application obligation.

The residual-energy identity correctly assumes
`<f-Hu0,u0>_pi=0`. This is the Galerkin orthogonality condition used by the
count-projection argument, not a disguised version of the claimed final
energy identity. A model-specific application must still prove that
orthogonality from its projection. The generic theorem does not claim to
do so automatically.

## 2. The finite symmetric-flow module

The flow is constructed using the eigenvector basis and eigenvalues
obtained from mathlib's spectral theorem for the actual supplied symmetric
linear map H. It is not built from arbitrary externally supplied mode data.
Its coordinates are exp(-lambda_i t) times the initial coordinates.

The module proves that the constructed flow has the identity initial
condition, satisfies the semigroup law, and solves

\[
\frac{d}{dt}T_t x=-H(T_t x).
\]

Those statements connect the definition to the original operator, rather
than merely naming an unrelated scalar expression a correlation function.
The spectral correlation expansion is then derived using the orthonormal
coordinate identity.

Positive semidefiniteness is assumed through the natural condition
`0 <= <x,Hx>` for every x. Nonnegativity of the actual eigenvalues is derived
from it. The integral theorems do not assume positive eigenvalues in zero
modes or ask for an inverse of H.

For f=Hu, the coefficient in mode i is lambda_i*u_i. If lambda_i=0,
the correlation contribution is identically zero. If lambda_i>0, the
module proves actual Lebesgue integrability on (0,infinity) and evaluates

\[
\int_0^\infty(\lambda_i u_i)^2e^{-\lambda_i t}\,dt
=\lambda_i u_i^2.
\]

The finite sum is integrable, and summing the evaluated integrals gives

\[
\int_0^\infty\langle f,T_t f\rangle\,dt=\langle f,u\rangle,
\qquad Hu=f.
\]

This is a genuine time-integral/Poisson theorem. The left side is a measure-
theoretic integral, with integrability established separately. The value is
not built into the definition. The range condition is exactly what removes
the stationary modes in the intended centered-observable application.

## 3. The inspected weighted-jump connection

`WeightedJump.lean` defines the explicit maps
f -> sqrt(pi)*f and v -> v/sqrt(pi), and proves they are inverses under
strictly positive weights. It also proves that the ordinary Euclidean inner
product of weighted vectors is the original weighted pairing.

The conjugated operator is defined from the actual jump operator as
sqrt(pi) H sqrt(pi)^(-1). Its linearity, symmetry, nonnegativity and transfer
of Poisson solutions are proved from detailed balance and nonnegative rates.
This supplies the mathematical link needed to apply the symmetric-flow
theorem to a finite reversible jump operator with positive stationary
weights. The stricter weight hypothesis is stated exactly where it becomes
necessary for invertibility; it was not hidden in the preceding algebra.

## 4. Accurate scope of a publication claim

The reviewed modules justify the claim that generic finite reversible
Dirichlet/Poisson comparisons and a genuine finite symmetric time-integral
identity have been formalized. Together with the weighted-jump construction,
they provide the ingredients for a connected finite reversible-model
correlation proof once its concrete rate equations and weights are supplied.

The source reviewed here does not on its own establish every model-specific
premise: the Bernoulli normalization, actual transition detailed balance,
explicit Poisson equation, and variance normalization have to come from
the other modules. Nor does it independently prove the infinite-volume,
block-gap, sharp-error or new cluster-witness theorems.

The spectral flow is proved to solve the correct finite operator ODE with
identity initial condition. An identification with a separately defined
matrix-exponential API or path-space Markov transition kernel is an
additional formal statement if that particular representation is to be
claimed. This does not make the present time integral tautological: the
operator's actual spectral flow and its full analytic integral are proved
directly. A publication should name the chosen flow definition precisely.

The written stochastic interpretation can then identify this finite
generator flow with its usual equilibrium covariance. Claims of a fully
formal path-space construction or of end-to-end formalization of all the
new physical-model theorems would exceed these modules' scope.

## Subsequent uniqueness and model-assembly review

The subsequently completed `SpectralUniqueness.lean` was also independently
reviewed. It proves that any globally differentiable evolution satisfying
the original symmetric-operator ODE agrees with the spectral flow at its
actual initial value. This supplies a formal uniqueness characterization
of the flow and strengthens the representation discussion above; it is
not a path-space construction.

The new concrete count and binary-reservoir integral theorems have now
been reviewed separately in `INDEPENDENT_MODEL_FORMALIZATION_REVIEW.md`.
That review confirms that their model-specific weights, positivity,
Poisson equations and normalization premises are proved, and their final
normalized time-integral statements have only physical parameter
restrictions. The full East averaging and joint-limit theorems remain
outside those finite-model claims.
