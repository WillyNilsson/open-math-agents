# Literature scope of the protected-marker hierarchy and factorial all-rate profile

12 December 2026. Targeted primary-source comparison by ChatGPT, directed
by Willy Nilsson. This is a limited antecedent check, not an exhaustive
novelty review.

## The pruning construction has an established antecedent

Chleboun, Faggionato and Martinelli's
[Time scale separation and dynamic heterogeneity in the low temperature East model](https://arxiv.org/abs/1212.2399)
defines deterministic elimination by increasing gap size. Section 5.2.2
of arXiv:1212.2399v2, equations (5.12)-(5.13) and Remark 5.6, removes
gap-one vacancies first, then gap-two vacancies, with right-to-left and
simultaneous elimination equivalent at each complete stage. Comparing the
definitions after reversing the zero/one convention, our recursively
pruned markers are the early stages of that construction. We therefore
credit the existing algorithm and make no claim to have originated it.

The same authors' [generalized-East paper](https://arxiv.org/abs/1404.7257)
extends the construction. Its Section 4.1, equation (4.3), explicitly
defines simultaneous gap elimination and cites the one-dimensional work.
This confirms that gap-based elimination is an established bottleneck
method in the East-model literature.

Lemma 5.11 of the same one-dimensional paper and the interval-growth
construction that follows it are also direct antecedents of the new
arbitrary-cutoff isolation argument. Their equation (5.19) bounds the
interval span after successive recruited vacancies by a power of two.
The current proof provides a self-contained fixed-cutoff version with
symmetric zero buffers, localizes the complete causal input window, and
uses the resulting seed count for the excitation-exchange witness. The
interval-growth principle and dyadic span bound are therefore credited
as established methodology.

## The intrinsic East gap is an established input

Proposition 1.4(i) of the same
[one-dimensional paper](https://arxiv.org/abs/1212.2399v2) recalls positivity
of the infinite-volume gap, its low-density asymptotic, and a comparison
valid for every finite interval. In the present excitation convention,
with lambda_E(c) denoting that infinite-volume gap,

\[
\frac{\log\lambda_E(c)^{-1}}{\log^2(1/c)}
\longrightarrow\frac1{2\log2},\qquad
\gamma_N(c,0)\ge\lambda_E(c)>0.
\]

Their Section 1.1 uses unit heat-bath refresh clocks and a fixed facilitating
vacancy. Complementing the spins identifies that vacancy density with our
c and requires no time rescaling. The growing-cutoff result imports this
theorem; it does not claim to derive the intrinsic East asymptotic anew.
The every-interval comparison is needed for the matching logarithmic
profile uniformly over finite sizes. A result only at interval length
approximately 1/c would not supply that input.

## What the preceding continuation established within the project

The project uses the pruned markers as interval observables for a generator
with additional **unconstrained nearest-neighbor exchanges of excitation
bits**. It derives their renewal law, count covariance and bounds on both
the facilitated flip energy and the actual exchange energy. The latter
must account for long gaps when a swap moves a retained marker.

The first, second and fourth levels supplied finite matching regimes
epsilon>=c^2 under Nc>=4, epsilon>=c^3 under Nc>=8, and epsilon>=c^4 under
Nc>=20, respectively, throughout 0<c<=1/4. The earlier bulk notes and
their smaller constants are retained. The fourth-level rarity calculation
uses a complete finite Boolean certificate. The arbitrary-cutoff lower
seed bound is proved by isolation and interval growth, with a separate
sharpness construction; finite screens are supporting checks.

The [finite hierarchy](weak_swap/FINITE_ALL_ALGEBRAIC_CROSSOVER.md) now
covers every fixed algebraic scale with explicit constants throughout
0<c<=1/4. At cutoff s>=1 its rate condition is
epsilon>=c^(floor(log_2 s)+2), with threshold
Nc>=27(s+1)^3+s(s+1)/2. A coordinate-influence argument bounds the signed
finite covariance error without requiring individual no-marker
derivatives to have one sign. It also retains every physical boundary
transition and exchange crossing the counted interval's endpoint.

The [growing-cutoff proof](weak_swap/GROWING_CUTOFF_CROSSOVER.md) counts
ordered interval-growth certificates and preserves the actual zero-block
probability as the cutoff grows like 1/c. It obtains, for every
0<c<=1/4, Nc^4>=4 and epsilon>=0,

\[
\tau_N\ge\frac{c^8}{E(c)+\epsilon},\qquad
\gamma_N\le c^{-8}[E(c)+\epsilon],\qquad
E(c)=\exp\left[-\frac{\log^2(1/c)}{2\log2}\right].
\]

Combining this with the established intrinsic-gap theorem and the project's
block comparison gives a logarithmic profile uniform over all exchange
rates and all sizes satisfying the finite condition. Both log tau_N and
log gamma_N^(-1), divided by log^2(1/c), track
min{1/(2 log 2), log_+(1/epsilon)/log^2(1/c)} with error tending uniformly
to zero. This includes zero exchange and rates below every fixed algebraic
power. That snapshot established leading logarithmic order. The next
section records the sharper result obtained in the current continuation.

## The factorial refinement and its established intrinsic input

The current [factorial proof](weak_swap/FACTORIAL_CROSSOVER.md) retains the
ordered span sequence of each recruitment certificate. A disjoint-box
comparison with an ordered simplex supplies the factorial denominator.
With `m=floor(log_2(1/c))` and
`Q(c)=c^m 2^(m(m-1)/2)/(m-1)!`, the resulting finite count witness gives
`tau_N >= c^8/(Q(c)+epsilon)` under the same `Nc^4>=4` condition.

The matching intrinsic input is now **CFM Theorem 2, equation (2.8)**,
at a fixed length constant `d=3`, rather than the leading-order asymptotic
alone. Its factorial estimate at lengths `L<=d/c` is established
mathematics. The companion
[finite-volume comparison](weak_swap/INTRINSIC_FACTORIAL_COMPARISON.md)
proves `gamma_N(c,0)>=gamma_(2 ceil(1/c))(c,0)/64` for every finite `N`.
It uses an oriented product-block martingale inequality and a partition
by the leftmost excitation in a good preceding block. This step makes
the finite-length published theorem applicable uniformly over volume.

For `ell=log(1/c)`, both logarithmic relaxation quantities consequently
equal

\[
\min\!\left\{\frac{\ell^2}{2\log 2}
 +\frac{\ell}{\log 2}\log\ell,\ \log_+(1/\epsilon)\right\}
+O(\ell),
\]

uniformly over every exchange rate and finite size satisfying `Nc^4>=4`,
as `c` tends to zero. The `ell log ell` correction on the intrinsic East
side is therefore explicitly credited to the published factorial
estimate. The present contribution within the project is its matching
extension through the excitation-exchange crossover, with the finite
witness and volume comparison stated and checked. A numerical value
for the external polynomial exponent, the coefficient of the remaining
linear-log term, a multiplicatively sharp crossover, and optimal size
thresholds have not been obtained.

The general pruning algorithm, Poisson variational inequality, renewal
reward calculation, and reversible form comparison are established tools.
The targeted check does not determine whether the particular combined
excitation-exchange inequalities, constants, or their sharper variants
already appear elsewhere. All uses of "new" in the continuation mean an
advance over this project's preceding snapshot. A mathematical-priority
claim requires a broader comparison.

## Formal progress and its scope

The [deterministic Lean development](lean/PROTECTED_MARKER_SCOPE.md)
formalizes the actual integer-lattice recursion, causal radius, separation,
global isolation, distinct-seed growth and localization to the occupied
causal window. Its final seed theorem proves the logarithmic lower bound.
The current [probability development](lean/PROTECTED_MARKER_PROBABILITY_SCOPE.md)
connects that barrier to an actual finite Bernoulli cylinder probability,
including an explicit bijection with the complete causal input window.
The [density-derivative development](lean/BERNOULLI_DENSITY_DERIVATIVE_SCOPE.md)
proves differentiation, count-covariance, and signed/absolute influence
identities for the actual product expectation of a fixed observable.
These are classical product-measure identities formalized for the
project's definitions. The construction attaining the seed bound,
sharper factorial probability estimate, renewal law, finite witness
covariance and conditional-energy arguments remain written. Exact
compilation and axiom-audit status is recorded in the corresponding
scope notes and verification receipt.

The separate [density-endpoint development](lean/FULL_EAST_DENSITY_ENVELOPE_SCOPE.md)
proves the actual finite-model dilute limit and exact supremum over physical
densities at each fixed positive exchange rate. It uses the original
normalized correlation integral and an explicit reservoir-trial error
bound, without assuming density monotonicity. These formalizations extend
the project's verified coverage; they do not establish mathematical
priority for the underlying statements. The preceding round-nine
integrated-CI status is retained in its
[historical receipt](verification/ALL_RATE_DENSITY_MARKER_ACTIONS_RECEIPT.md).

## Related swap terminology

[Gutierrez, Garrahan and Jack (2019)](https://arxiv.org/abs/1901.07797)
introduce local softness variables and swap moves involving those
variables. Our model exchanges excitation bits directly. The shared label
"East model with swaps" therefore does not identify identical generators.
The current results describe the stipulated kinetic process and do not
settle the molecular glass-transition landmark PC-911.

## References inspected

- P. Chleboun, A. Faggionato and F. Martinelli, *Communications in Mathematical
  Physics* 328 (2014), 955-993, [doi:10.1007/s00220-014-1985-1](https://doi.org/10.1007/s00220-014-1985-1),
  [arXiv:1212.2399v2](https://arxiv.org/abs/1212.2399v2).
- P. Chleboun, A. Faggionato and F. Martinelli, *Annals of Probability* 44
  (2016), 1817-1863, [doi:10.1214/15-AOP1011](https://doi.org/10.1214/15-AOP1011),
  [arXiv:1404.7257v2](https://arxiv.org/abs/1404.7257v2).
- R. Gutierrez, J. P. Garrahan and R. L. Jack, *Journal of Statistical
  Mechanics* (2019), 094006, [doi:10.1088/1742-5468/ab39d8](https://doi.org/10.1088/1742-5468/ab39d8),
  [arXiv:1901.07797v2](https://arxiv.org/abs/1901.07797v2).

## Additional bounded generator comparison

The [six-paper primary-source comparison](reviews/PRIMARY_GENERATOR_COMPARISON.md)
checks the exact local transitions of nearby CBSEP, asymmetric-facilitation,
coagulation/decoagulation, softness-swap and passive-tracer models. It found
no exact generator-and-theorem match among those inspected sources. CBSEP
and the earlier fragile-to-strong asymmetric-facilitation work are substantial
antecedents and useful starting points for a fuller citation-network review.
The bounded search does not establish mathematical priority.
