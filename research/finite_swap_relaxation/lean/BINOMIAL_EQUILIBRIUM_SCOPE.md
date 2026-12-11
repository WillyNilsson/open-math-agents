# Formal binomial equilibrium and the count Poisson quadratic form

11 December 2026. Project direction: Willy Nilsson. Mathematical derivation,
formalization and writing: ChatGPT, GPT-6 Astra Pro.

**Module-level scope note:** the later `CountHamiltonian` and `CountFlow`
modules complete the actual time-integral bridge for this count chain. See
[the combined count-flow scope](FINITE_COUNT_FLOW_SCOPE.md). The boundaries
below describe `BinomialPoisson` in isolation.

## What this module adds

`FiniteSwap/BinomialPoisson.lean` contains 25 theorem declarations. It closes
two finite algebraic bridges left outside the earlier formalization: the
actual binomial equilibrium calculation and the weighted quadratic form of
the previously proved count-chain Poisson solution.

The definitions are explicit finite sums:

\[
w_{N,c}(k)=\binom Nk c^k(1-c)^{N-k},\qquad
\mathbb E_{N,c}[f]=\sum_{k=0}^Nw_{N,c}(k)f(k).
\]

The desired means, covariance, stationarity and quadratic-form identities
are proved from these definitions. They do not occur as theorem hypotheses.

## Equilibrium law and actual count generator

The module proves that the weights sum to one, are nonnegative for
`0<=c<=1`, and are strictly positive on `0,...,N` when `0<c<1`. It proves
the Bernoulli convolution identity directly from the binomial sum, using
mathlib's finite Pascal-sum identity. Thus the expectation is not merely
defined to satisfy the desired moment identities.

The existing count-chain module defines

\[
b_k=\frac{c(N-k)(k+1)}N,\qquad
d_k=\frac{(1-c)k^2}N.
\]

The new `binomial_count_detailed_balance` proves

\[
w_{N,c}(k)b_k=w_{N,c}(k+1)d_{k+1},\qquad k<N.
\]

`binomial_count_stationary` then proves, for every test function,

\[
\mathbb E_{N,c}[L f]=0,
\]

using the actual `countGenerator` definition. Its proof pairs neighboring
transitions and checks the boundary terms through the already proved zero
boundary rates. The expectation is supported on the allowed finite states;
values of the extended test function outside that range do not contribute.

## General moment identities

The first-moment Stein theorem holds for an arbitrary test function:

\[
\mathbb E_{N+1,c}[Kf(K)]
=(N+1)c\,\mathbb E_{N,c}[f(K+1)].
\]

Its centered version is

\[
\mathbb E_{N+1,c}[(K-(N+1)c)f(K)]
=(N+1)c(1-c)\mathbb E_{N,c}[f(K+1)-f(K)].
\]

The module derives the mean, zero centered mean, variance `Nc(1-c)`, and
strict positivity of that variance in the physical parameter range. It
also derives

\[
(N+1)c\,\mathbb E_{N,c}\!\left[\frac1{K+1}\right]
=1-(1-c)^{N+1}.
\]

The zero-count probability is evaluated directly from the explicit weights;
the reciprocal-moment identity follows by using the first-moment theorem
with the reciprocal test function. Lean's value of division by zero causes
no ambiguity: the zero-count term is separately evaluated as zero.

## Exact Poisson quadratic form

For `harmonicPotential N k = N H_k`, the previous module proved the actual
finite-state equation `L(N H_k)=Nc-k`. The new module evaluates its binomial
quadratic form:

\[
\mathbb E_{N,c}[(K-Nc)NH_K]
=N(1-c)\bigl[1-(1-c)^N\bigr].
\]

The proof uses the centered Stein identity, the proved harmonic-potential
increment, and the proved reciprocal moment. It does not assume the target
covariance formula.

For positive `N`, nonzero `c`, and nonzero `1-c`, division by `Nc(1-c)`
gives the geometric expression already defined in `CountChain`:

\[
\frac{\mathbb E_{N,c}[(K-Nc)NH_K]}{Nc(1-c)}
=\sum_{j=0}^{N-1}(1-c)^j
=\frac{1-(1-c)^N}{c}.
\]

The final theorem `binomial_count_poisson_certificate` combines the actual
`Fin (N+1)` generator equation with the ratio of the actual binomial
quadratic form to the actual binomial variance. Its only hypotheses are
`N>0` and `0<c<1`.

## Exact formalization boundary

This module establishes the finite equilibrium and Poisson algebra for the
averaged count chain. It does not itself formalize a continuous-time Markov
semigroup, integration of its equilibrium covariance, uniqueness modulo
constants through an irreducibility theorem, or convergence from the full
configuration process to this averaged chain. The identification of the
Poisson ratio with an integrated autocorrelation therefore still needs its
separate analytic bridge. This scope should not be described as a complete
formalization of the rapid-swap stochastic limit or the new block theorem.

## Compilation

The source compiled locally with Lean 4.35.0 and pinned mathlib revision
`56a005855ea17e0b0958f73ec801ae140b0a1679`, using the previously published
`CountChain` prerequisite. The successful compiler run took 39.289 seconds
and emitted no errors or warnings. Source SHA-256:

`899a72176315433770d0c00131b9a60da37976cb059299ae568951b6f0a1ae99`.

The root project's clean GitHub compilation and exhaustive axiom audit
remain the authoritative publication receipt. No new axioms, unfinished
proofs, native decision procedures or unproved model assumptions were added.
