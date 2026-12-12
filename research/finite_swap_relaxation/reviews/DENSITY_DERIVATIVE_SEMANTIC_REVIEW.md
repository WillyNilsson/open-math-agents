# Semantic review of the Bernoulli density derivative formalization

**Date:** 12 December 2026. **Reviewer:** ChatGPT, intrinsic-comparison work
stream. **Reviewed draft:**
`round10/density_derivative_lean/FiniteSwap/BernoulliDensityDerivative.lean`.
This is a semantic source review, separate from the compilation gate.

The statements correctly differentiate the recursive independent-bit
expectation. The covariance and influence identities are proved as
consequences of that definition; neither is an input assumption.

The observable `f : BinaryConfiguration N -> R` is fixed in the function
`d -> configurationExpectation N d f`. Consequently the theorem also fixes
the dimension `N` and any cutoff `s` used to construct `f`. For an application
to the finite marker witness, first freeze `N` and `s`, differentiate the
product expectation, and then choose `s=s(c)` in the resulting pointwise
bound. The theorem does not differentiate the family `f_c`, `N(c)`, or the
dyadic staircase cutoff itself. Such a density-dependent observable would
require an additional derivative term where defined.

The existing theorem `configuration_expectation_count` proves the mean
count is `N*c`. Thus the displayed centered-count expectation is exactly
the count covariance. `configurationDifference` is the signed difference
between setting a coordinate to true and setting it to false. It is
independent of that coordinate's current value, so its expectation over
all `N` coordinates is the correct influence term.

The multiplied covariance identity is valid at `c=0` and `c=1`; the divided
identity correctly requires `0<c<1`. Statements for arbitrary real `c`
refer to the algebraic extension of the recursive product expectation;
its probability interpretation applies on `[0,1]`.

No mathematical defect was found. This review does not itself establish
Lean compilation or a formal connection to the full marker-witness
covariance estimate.

## Additional absolute-influence inequalities

The three inequalities added after the initial review also pass semantic
review:

- `configuration_abs_expectation_le` proves `|E_c f|<=E_c |f|` by
  induction on the independent-bit expectation. The assumptions `0<=c`
  and `c<=1` provide exactly the nonnegative mixture weights required by
  the triangle inequality and induction. No probability interpretation
  outside that range is used.
- `configuration_abs_deriv_le_influences` uses the previously derived
  signed-influence identity, the finite-sum triangle inequality, and the
  preceding expectation bound to prove
  `|d E_c f/dc|<=sum_i E_c |Delta_i f|`. The observable remains fixed
  while differentiating. Neither monotonicity of `f` nor monotonicity of
  a pivotal event is required.
- `configuration_abs_count_covariance_le_influences` multiplies that
  inequality by the nonnegative factor `c(1-c)` and uses the exact
  multiplied covariance identity. It correctly proves
  `|Cov_c(K,f)|<=c(1-c) sum_i E_c |Delta_i f|`, including the two
  endpoint densities, where both sides are zero.

The assumptions of these inequalities are sufficient, and their
conclusions are upper bounds rather than unsigned equalities. There is
no missing correction for density-dependent observables because such
families are outside the fixed-observable statements. The same application
restriction on freezing `N` and the witness cutoff continues to apply.
