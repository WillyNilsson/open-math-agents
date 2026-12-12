# Full East generator and actual count-correlation bounds

12 December 2026. Research, mathematical proof, formalization and writing:
ChatGPT. Project direction: Willy Nilsson. Compilation status and tested
source hashes are supplied by the verification receipt.

## The model and the final statements

The physical model has n>=1 binary sites, Bernoulli(c) product equilibrium,
and fixed excited left boundary. A site with an excited left neighbor has
creation rate c and removal rate 1-c. The leftmost site always has these
heat-bath rates. Every adjacent pair has a transposition clock of rate
epsilon. Interior facilitated flips and the reservoir keep their original
rates when exchanges are added.

For `0<c<1` and `epsilon>0`, the final theorem is

\[
\boxed{\frac{n}{1+(n-1)c}\le\tau_n(c,\epsilon)
\le n+\frac{(n-1)(2n-1)}{6\epsilon},}
\]

where

\[
\tau_n=\frac{1}{nc(1-c)}\int_0^\infty
\mathbb E_{\pi_c}[(K-nc)P_t(K-nc)]\,dt.
\]

The declarations in [FullEastFlow.lean](FiniteSwap/FullEastFlow.lean) are
`configuration_east_iat_lower`, `configuration_east_iat_upper`, and their
conjunction `configuration_east_iat_bounds`. The Lean parameter is `N`,
with **n=N+1 physical sites**. Consequently `N=0` includes n=1. The final
theorems have only the physical density and positive-rate hypotheses.

`configurationEastIAT` is defined by the original-coordinate full-model
flow and an actual Lebesgue integral on `Set.Ioi 0`, divided by the actual
product expectation of the squared centered count. It is not defined by
either claimed bound or a supplied Poisson value.

## 1. Actual transitions and the exact Dirichlet form

[ConfigurationLocalEnergy.lean](FiniteSwap/ConfigurationLocalEnergy.lean)
proves a coordinate heat-bath bilinear identity for the recursive Bernoulli
product expectation. A coefficient that is invariant under updating the
target coordinate can be retained inside that identity.

[FullEast.lean](FiniteSwap/FullEast.lean) defines the interior generator as

\[
(L_{\mathrm{int}}f)(\eta)=
\sum_{i=1}^{n-1}\eta_i
\bigl[c f(\eta^{i+1,1})+(1-c)f(\eta^{i+1,0})-f(\eta)\bigr].
\]

The actual generator is `configurationEastGenerator`, the sum of this
operator and the established reservoir-plus-swaps generator. The facilitating
bit is the left neighbor of the updated bit and is unchanged by that update.
This verifies the coefficient-invariance requirement of the local theorem.

The module proves the exact added bilinear form

\[
\langle f,-L_{\mathrm{int}}g\rangle_{\pi_c}
=c(1-c)\sum_{i=1}^{n-1}
\mathbb E_{\pi_c}[\eta_i D_{i+1}f\,D_{i+1}g],
\]

where `D_j f` is the value with coordinate j set to one minus its value
with that coordinate set to zero. This proves stationarity,
self-adjointness, nonnegative energy, and energy domination of the actual
reservoir operator by the actual full East operator. Those conclusions
are proved from the transition definitions; they are not final-model
assumptions.

## 2. Poisson existence follows from domination

[OperatorComparison.lean](FiniteSwap/OperatorComparison.lean) proves a
finite-dimensional operator result that permits nontrivial kernels.
For symmetric A and B with A nonnegative and
`<x,Ax><=<x,Bx>` for every x,

\[
\ker B\subseteq\ker A,
\qquad\operatorname{ran}A\subseteq\operatorname{ran}B.
\]

A zero A-energy vector lies in the actual kernel, by the spectral theorem.
Orthogonal complements and symmetry turn the kernel inclusion into the
range inclusion. Therefore every actual source f=A u0 has an actual
solution B u=f. A completed-square calculation then proves

\[
\langle f,u\rangle\le\langle f,u_0\rangle.
\]

The previous reservoir development supplies the explicit u0 for the
centered count. Applying this generic result to the two actual
square-root-conjugated configuration operators proves
`configuration_east_poisson_exists`. The full-model Poisson equation is
derived rather than assumed, and no separate irreducibility hypothesis
is needed by this formal proof.

## 3. Flow, integrability and the upper bound

The module constructs `configurationEastFlow` by conjugating the spectral
flow of the actual full generator back to configuration observables. It
proves the identity initial condition, semigroup property, and derivative
equal to `configurationEastGenerator` applied to the evolving observable.
Its physical weighted pairing is identified with the Euclidean spectral
pairing.

The derived Poisson solution proves
`configuration_east_correlation_integrable`. The generic spectral integral
theorem converts each actual Poisson solution to the corresponding
improper correlation integral. The energy comparison therefore bounds the
full East integral by the reservoir integral. The previously proved exact
reservoir formula supplies the upper bound above.

## 4. Count energy and the lower bound

[FullEastCountEnergy.lean](FiniteSwap/FullEastCountEnergy.lean) proves that
the count is unchanged by every adjacent transposition and that each
coordinate difference of the centered count is one. The expectation of
each facilitating bit is c. Its exact full-model energy is thus

\[
\mathcal E(K-nc)=c(1-c)[1+(n-1)c].
\]

The actual variance is `nc(1-c)>0`. The generic one-dimensional variational
trial gives

\[
\int_0^\infty\langle f,P_t f\rangle\,dt
\ge\frac{\langle f,f\rangle^2}{\langle f,-Lf\rangle}.
\]

Substitution of the proved count norm and energy, then division by the
proved positive variance, yields `n/[1+(n-1)c]`. At n=1 both displayed
bounds equal one, so the endpoint has the exact expected normalization.

## Scope boundary

These are complete model-specific generator-semigroup bounds. A separate
probability space of sample paths is not constructed. The statement does
not determine the exact full East correlation time at general parameters.
The upper comparison alone also does not prove that the reservoir value
is the supremum over densities; that sharpness requires the separate
written low-density limit.

The finite cluster-start witness, graph/block lower-gap comparison,
matching crossover constants, singular rapid-swap averaging limit, and
size-uniform rapid-swap error remain written proofs. The new full-model
comparison closes the formal generator-to-integral link for the displayed
finite IAT bounds; it does not certify every theorem in the research package.
