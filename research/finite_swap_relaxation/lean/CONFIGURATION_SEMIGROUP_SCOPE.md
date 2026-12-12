# End-to-end reservoir/exchange correlation theorem in Lean

11 December 2026. Project direction: Willy Nilsson. Mathematical
formalization and code: ChatGPT.

## Exact theorem and actual model

For M=N+1 binary sites, the generator contains a Bernoulli(c) heat-bath
reservoir at site zero and an adjacent transposition clock of rate epsilon
on each of the N edges. It acts on every real observable on the complete
configuration space `Fin (N+1) -> Bool`. The ordinary operator definition
uses actual coordinate replacements and transpositions; proposing the
existing bit or swapping equal bits contributes zero.

The formal density assumptions are `0<c<1` and `epsilon>0`. For every
natural N, including the one-site case N=0, Lean proves

\[
\boxed{
\frac{\int_0^\infty E_{\pi_c}[(K-Mc)P_t(K-Mc)]\,dt}
     {E_{\pi_c}[(K-Mc)^2]}
=M+\frac{(M-1)(2M-1)}{6\epsilon}.
}
\]

The final declaration is
`FiniteSwap.configuration_reservoir_iat_exact` in
`FiniteSwap/ConfigurationSemigroup.lean`.

The left side is defined using a genuine improper time integral over
`Set.Ioi 0`. Its integrability is a separate proved theorem. It is not
defined as a Poisson pairing or as the claimed closed form.

## Every model-specific bridge is proved

1. **Actual finite configurations and transitions.** `Configuration.lean`
   defines the reservoir and each adjacent exchange on binary configurations.
   It evaluates the generator on arbitrary linear observables, proves the
   finite path integration-by-parts identity, and establishes the full
   configuration Poisson equation `-L U = K-Mc` for the explicit potential.

2. **Actual product law and normalization.** `BernoulliConfiguration.lean`
   recursively defines independent Bernoulli(c) expectation. It proves
   the mean count, count variance, covariance of arbitrary centered linear
   observables, and the explicit potential's normalized Poisson value.
   `ConfigurationSemigroup.lean` defines each state's probability as the
   expectation of its singleton indicator, proves the finite weighted-sum
   representation of every expectation, and proves all state weights
   strictly positive and summing to one.

3. **Stationarity and reversibility for the actual operator.**
   `ConfigurationReversible.lean` proves invariance under each adjacent
   transposition, the heat-bath adjoint identity, full-generator
   self-adjointness, and `E[Lf]=0` for every observable. These properties
   are conclusions, not assumptions in the model theorem.

4. **Positive inner product and exact energy.** `ConfigurationEnergy.lean`
   proves `E[f^2]=0` if and only if f is identically zero at a nondegenerate
   density. It derives the exact reservoir conditional-variance term and
   the rate-epsilon/2 sum of squared exchange increments. Positivity of
   minus the actual generator follows from that identity.

5. **Actual generator linear map and its symmetric representation.**
   `ConfigurationSemigroup.lean` proves additivity and scalar linearity
   directly from the defined transitions. The square-root-weight
   conjugation uses the generic `WeightedLinear` module, with its
   positivity and adjoint hypotheses discharged by the preceding actual
   model theorems. The explicit full-configuration Poisson solution is
   transferred to this conjugate operator.

6. **Actual flow and time integration.** The configuration-coordinate
   flow is the inverse weight transform of `SpectralPoisson.spectralFlow`
   for that actual conjugated operator. Lean proves its identity initial
   condition, semigroup composition law, and the derivative equation
   `d/dt P_t f = L(P_t f)` in the original configuration coordinates.
   The general spectral theorem then proves integrability and evaluates
   the count correlation integral using the actual Poisson solution.
   The exact covariance and variance calculation supplies the closed
   normalized answer above.

No hypothesis in the final theorem assumes a Poisson identity, an adjoint
identity, a spectral gap, an integrated-correlation formula, or a desired
covariance value. The stationary constant mode is handled by the general
spectral proof for observables in the range of a nonnegative operator.

## Interpretation and boundaries

This is an end-to-end formal theorem for the finite generator-semigroup
formulation of the reservoir-plus-adjacent-exchange model. The formal flow
is tied to the specified transition operator through its initial condition,
semigroup law and differential equation. The proof does not construct an
additional probability space of sample paths; the equilibrium correlation
is stated in its standard finite semigroup form.

The full East process contains further facilitated flips. The comparison
between that process and this reservoir process, the supremum over density
for the full East process, the joint density-swap block theorem, and the
sharp uniform error theorem are not claimed as end-to-end formalized here.
They remain distinct written arguments in the research package. This result
also makes no mathematical-priority, external peer-review or molecular-glass
completion claim.

## Compilation and dependencies

All five configuration modules compiled locally with Lean 4.35.0 and the
pinned mathlib revision `56a005855ea17e0b0958f73ec801ae140b0a1679`. Their
source hashes, declaration counts and compiler receipts are retained in
`RESERVOIR_LOCAL_COMPILATION.json` and next to each source. The root GitHub
workflow and exhaustive source-derived axiom audit are the publication
verification gates.

The configuration modules import the existing `CountChain` and the generic
`Reversible`, `WeightedJump`, `WeightedLinear`, and `SpectralPoisson` modules.
All are project sources with separately compiled proofs, not hidden assumed
model interfaces.
