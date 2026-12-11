# Independent review of the completed finite-model correlation formulas

11 December 2026. Reviewer: the separate weak-swap research agent, ChatGPT.
Project direction: Willy Nilsson. Internal AI-assisted mathematical/scope
review; no external peer-review or novelty claim.

## Finding

The two final model theorems genuinely evaluate normalized improper time
integrals for explicitly defined finite-generator flows. Their assumptions
contain the physical parameter restrictions, not a supplied Poisson value,
spectral estimate, variance formula or target integral. I found no circular
definition or hidden target assumption.

| Final theorem | Remaining parameter premises | Result |
|---|---|---|
| `countCorrelation_normalized_integral` | N>0 and 0<c<1 | [1-(1-c)^N]/c |
| `configuration_reservoir_iat_exact` | N natural, 0<c<1, epsilon>0; physical site count n=N+1 | n+(n-1)(2n-1)/(6 epsilon) |

The source modules were reported compiled before this review. Their final
publication status and exhaustive axiom lists must be taken from the clean
integration workflow receipt, not inferred from this review alone.

## 1. The actual averaged count chain

I read `CountHamiltonian.lean` and `BinomialPoisson.lean` in full, together
with the previously reviewed jump and spectral bridges.

`finiteCountRates` is the actual nearest-neighbor birth-death rate table on
`Fin (N+1)`. It uses

\[
b_k=c(N-k)(k+1)/N,\qquad d_k=(1-c)k^2/N.
\]

The finite type and explicit neighbor conditions handle both endpoints.
`finiteCount_jumpOperator` proves equality to minus the already defined
finite count generator, rather than assuming an operator identification.

These are the intended conditional-average rates for the East model under
uniform exchange at fixed count: the boundary birth contributes
c(N-k)/N and the internal births contribute ck(N-k)/N; boundary death
contributes qk/N and internal deaths qk(k-1)/N. Their sums are exactly b_k
and d_k above. This mathematical identification should be distinguished
from an end-to-end Lean theorem taking the original full-process
epsilon-up-to-infinity limit, which is not established by these modules.

The equilibrium weights are explicit binomial coefficients times
c^k(1-c)^(N-k). Their normalization, positivity, detailed balance,
stationarity, count mean and count variance are proved from the finite sum.
The Stein identities used for the harmonic-potential pairing are proved
from Bernoulli convolution; the desired covariance is not assumed.

The model theorem builds a genuine Euclidean operator by the explicit
sqrt(weight) conjugation. Its symmetry and positivity follow from the
actual rates and detailed balance. The fixed harmonic potential is proved
to solve H u=f for f=k-Nc. Its pairing with f is then evaluated under the
actual binomial law, and the squared norm is proved equal to Nc(1-c).

Finally, `countCorrelation` is defined by the actual spectral flow of that
operator. Integrability is established separately before the integral is
evaluated. The final normalized theorem has only N>0, 0<c and c<1 as
hypotheses. Its denominator is the actual squared observable norm, and
the physical premises justify the cancellation. No desired integral,
Poisson equation, spectral gap or normalization value is passed in by
the caller.

## 2. The full binary reservoir-plus-swap process

I read `ConfigurationEnergy.lean` and the frozen
`ConfigurationSemigroup.lean` in full, with their `Configuration`,
`BernoulliConfiguration` and `ConfigurationReversible` dependencies.

The state space is every binary configuration on n=N+1 sites, not a
count-only projection. The generator is an actual heat-bath reservoir
at the left site, with creation rate c and removal rate 1-c, plus exactly
N adjacent transposition clocks at rate epsilon. Updating to the current
bit or exchanging equal bits correctly produces zero change.

The expectation is recursively defined by independent Bernoulli(c) bits.
The singleton weights in ConfigurationSemigroup are its actual point
masses. Their positivity, total mass one, and equality of weighted sums
with the recursive expectation are proved. The weight construction is
independent of the eventual correlation formula.

The product-law adjoint identity is proved from resampling and swap
symmetry. The configuration Dirichlet form is explicitly derived as
the reservoir conditional variance plus epsilon/2 times the sum of
swap-square expectations. Thus positivity and symmetry are consequences
of the physical transitions for all observables; they are not final-model
assumptions.

The explicit linear potential, whose coefficients are the killed-walk
profile, solves the actual configuration Poisson equation pointwise.
The product covariance identity gives its pairing with the centered
count and the actual variance n c(1-c). These are proved at all positive
site counts, including the one-site case.

`configurationReservoirFlow` is obtained by unweighting the spectral flow
of the proved symmetric conjugate. The module proves its identity initial
condition, semigroup law, and derivative under the original configuration
generator. The correlation is therefore expressed in physical configuration
coordinates, using the explicit product expectation.

`configurationReservoirIAT` is a genuine measure-theoretic integral over
(0,infinity), divided by the product-law count variance. It is not defined
as a Poisson pairing or as the claimed closed form. The integral is proved
integrable, then equated to the explicit Poisson pairing through the generic
analytic theorem. The final formula requires only 0<c<1 and epsilon>0;
positive site count is encoded as n=N+1.

The process here is the reservoir-plus-swaps comparison process. Its
generator deliberately has no interior East flips. The exact formula
must not be presented as the full East-plus-swaps IAT at finite density.
Transferring it as an upper bound or a density supremum for the full East
model uses the additional comparison and dilute-limit arguments.

## 3. Generic conjugation and uniqueness

`WeightedLinear.lean` constructs actual linear maps for weighting,
unweighting and conjugation. Its generic symmetry and positivity premises
are explicitly discharged in the concrete reservoir module using the
configuration adjoint and energy theorems. They do not survive as unproved
premises of the final model integral formula.

I also reviewed the frozen `SpectralUniqueness.lean`. It proves uniqueness
for globally differentiable solutions of the original finite symmetric
operator equation y'=-Hy, by an integrating factor in each actual
eigenvector coordinate. It therefore identifies any independently defined
global differentiable evolution satisfying that equation with the same
spectral flow and initial vector. No positive spectral gap is assumed,
and the argument includes zero modes.

This strengthens the earlier formal-flow interpretation: the chosen flow
is characterized by the operator's evolution equation, rather than merely
being one named formula. It does not construct probability measures on
sample paths, nor does it by itself prove a separate stochastic-averaging
limit. Those are different formalization tasks.

## 4. Recommended precise claim

It is accurate, once the clean build and axiom audit pass, to describe the
two displayed results as complete Lean proofs of normalized time-integrated
count correlations for the specified finite count generator and the
specified full binary reservoir-plus-swaps generator.

The formalization now includes actual state spaces, rates or transitions,
equilibrium weights, centering and variance, positive symmetric operator
construction, explicit Poisson solutions, generator flow, integrability,
and the final normalized integral. This is materially stronger than
isolated Poisson algebra.

It does not establish an end-to-end formalization of the full East-plus-
swaps sharp crossover, the weak-swap cluster witness, infinite-volume
limits, or the physical molecular-glass problem. The averaging limit from
the full excitation model to the count chain also remains outside the
concrete count theorem reviewed here.
