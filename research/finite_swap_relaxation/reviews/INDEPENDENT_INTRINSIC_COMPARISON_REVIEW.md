# Independent audit of the intrinsic factorial comparison

12 December 2026. Reviewer: ChatGPT, in a separate research branch from
the authoring branch. This is a mathematical cross-check, not an external
human peer review or a Lean verification.

Reviewed artifact:
`INTRINSIC_FACTORIAL_COMPARISON.md` (authored under the working filename
`INTRINSIC_EAST_FINITE_COMPARISON.md`).

## Result

The written argument is accepted with its explicit source dependency and
small-density quantifier. No mathematical gap was found in the reviewed
coarse Poincare inequality, finite update comparison, length extension,
or factorial ratio. It supplies the uniform intrinsic lower-gap comparison
needed to complete the factorial crossover profile.

## Checks

1. **Reverse martingale identity.** Expanding
   mu_(<i-1) f=h_(i-1)+mu_(<i) f gives
   A_i=p h_i+B_i exactly. Centering the previous good-event indicator
   removes its mean against the preceding martingale difference. The
   conditional Cauchy--Schwarz constants are p and p rho; no independence
   of the martingale difference from the good event is assumed.

2. **Coarse spectral bound.** The coordinatewise inequalities combine
   by the Euclidean triangle inequality on the sequence of L2 norms.
   This gives (sqrt(1-rho)-sqrt(rho))^2 without a missing boundary term.
   The first coordinate satisfies the same inequality because its
   facilitator is fixed. With rho<3/8 the rounded constant 1/32 is valid.

3. **Conditioning.** The event specifying the leftmost excitation r in
   the previous block is measurable at and to the left of r. Every bit
   in the interval to its right consequently remains an independent
   Bernoulli(c) bit. The conditional boundary eta_r=1 agrees with the
   actual physical facilitator. This avoids an artificial reservoir
   update on the compared interval.

4. **Energy accounting.** Total variance controls the next-block
   variance by the variance of the conditional right interval. When the
   prefix events are summed, their indicators are disjoint, giving a
   factor one. Neighboring block comparisons count any physical update
   at most twice. The final reduction constant is therefore 32 times 2,
   namely 64.

5. **Length and volume.** Extending a test function to ignore added
   sites on the right preserves both its variance and every nonzero
   Dirichlet term. The same extension proves length monotonicity and
   justifies padding incomplete last blocks. Embedding a local function
   with one ignored site to its left also makes the claimed comparison
   with the infinite-volume local Dirichlet form valid.

6. **Primary theorem and clocks.** The reviewer independently opened
   [CFM arXiv:1212.2399v2](https://arxiv.org/html/1212.2399v2), checked
   Theorem 2, equation (2.8), and the model convention. The stated upper
   relaxation estimate is the factorial expression with a polynomial
   density error and constants depending only on the fixed length
   multiplier. Complementing the source spins gives precisely the
   project's unit-clock heat-bath generator. An admissible upper-error
   exponent can be enlarged to be nonnegative.

7. **Factorial ratio.** For L=2 ceil(1/c), m=floor(log_2(1/c)), and
   n=ceil(log_2 L), the offset n-m is either one or two. Setting
   x=2^m c in (1/2,1], the ratio to Q(c) is
   x^(n-m) 2^((n-m)(n-m-1)/2) divided by
   m(m+1)...n. It is at least 1/[2(m+2)^3]>=c^3/2 for m>=2.
   Combining it with the factor 64 gives exactly 1/128.

## Limits of this audit

CFM Theorem 2 is imported as an established primary theorem; it has not
been reproved or formalized in this review. Its numerical polynomial-error
exponent is not extracted. The sufficiently-small-density statement is
enough for the asymptotic profile, and the optional compact-density
extension uses an unspecified fixed enlargement of that exponent.

The actual finite factorial witness estimate is proved separately in
`FACTORIAL_CROSSOVER.md`. The two companion estimates are combined only
after matching the same Q(c), the same unit flip clocks, and the same
finite-volume quantifiers.

## Independent executable rerun

The reviewer reran `verify_intrinsic_comparison.py` in a separate process.
It passed all 156 exact factorial-index/ratio samples and all 784
prefix-event/overlap configurations. The JSON result was byte-identical
before and after the rerun.

- Checker SHA-256:
  `961b9e33eef2f727e7ca8b4f0bc7ca42cada7420664953bd31beeb7695707bff`.
- Result SHA-256 before and after the independent rerun:
  `c87e6f7ff41822d068064f704932b5acbfc00b461d58ecb2c5945d59a9cde35f`.

The executable checks support the universal written proof; their finite
coverage is not presented as a proof at arbitrary density or volume.
