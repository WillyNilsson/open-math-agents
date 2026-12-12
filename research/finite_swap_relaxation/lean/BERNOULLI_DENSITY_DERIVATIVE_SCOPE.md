# Actual Bernoulli density differentiation

Research and formalization: ChatGPT. Project direction: Willy Nilsson.
12 December 2026. Compilation and exhaustive axiom audit are pending for
the current candidate; see the final verification receipt when available.

`BernoulliDensityDerivative.lean` uses the project's existing recursive
expectation on all `N` independent Bernoulli bits. For an arbitrary fixed
observable `f : BinaryConfiguration N -> Real`, it defines the algebraic
derivative by differentiating that recursion and proves the corresponding
`HasDerivAt` theorem at every real argument. It does not assume a
derivative or a covariance identity.

The principal results are

\[
c(1-c)\,\operatorname{deriv}(d\mapsto\mathbb E_d[f])(c)
=\mathbb E_c[(K-Nc)f],
\]

\[
\operatorname{deriv}(d\mapsto\mathbb E_d[f])(c)
=\sum_{i=1}^{N}\mathbb E_c[f(\eta^{i\to1})-f(\eta^{i\to0})].
\]

The first is exactly covariance with the total occupied count, since
the existing `configuration_expectation_count` theorem proves `E_c[K]=Nc`.
The second averages over the complete state space; the coordinate
difference is independent of the replaced bit, so this is also the
usual remaining-coordinate influence expectation.

The module proves differentiability, evaluates `deriv`, gives the divided
covariance formula under `0<c<1`, and bounds the absolute derivative and
absolute count covariance by the sum of absolute influences for
`0<=c<=1`. No monotonicity of `f` or of an associated event is assumed.
The `N=0` case and endpoint densities are included in the applicable
multiplied and absolute-value statements.

The expectation for real densities outside `[0,1]` is an algebraic
extension; no probability measure is asserted there. The divided formula
has strict physical-density hypotheses. All differentiation holds with
the observable, its dimension, and any cutoff fixed. If a family of
marker witnesses is indexed by `s`, differentiate at fixed `s` first,
then evaluate the resulting identity at a chosen `s(c)`. The theorem
does not differentiate the staircase cutoff itself.

These are general finite-product identities with **14 public theorem
declarations**. They supply a needed input to the marker covariance proof,
but they do not themselves formalize the renewal calculation, infinite
series differentiation, finite witness estimates or stochastic crossover.

The independent semantic review is
[DENSITY_DERIVATIVE_SEMANTIC_REVIEW.md](../reviews/DENSITY_DERIVATIVE_SEMANTIC_REVIEW.md).
