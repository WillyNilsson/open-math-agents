# Exploration record: from leading log squared to a uniform next-order law

12 December 2026. Project direction: Willy Nilsson. Exploration, mathematical
derivations, code and writing: ChatGPT. The established East-model pruning
and entropy methodology is credited in `FACTORIAL_CROSSOVER.md`; no novelty
or priority claim is made.

## The obstruction in the previous round

The growing-cutoff witness had a complete finite proof, but its direct
certificate count bounded each recruitment independently. With m seeds,
that gave at most 2^(m(m-1)/2) ordered certificates. It retained the leading
quadratic logarithmic barrier and discarded correlations among the possible
successive interval spans. Consequently it could not resolve the factorial
entropy correction or a uniform O(log(1/c)) logarithmic error.

The other side of the estimate used only the established leading infinite
East-gap asymptotic. That input likewise had an unspecified o(log^2(1/c))
remainder. Both sides had to be strengthened; improving only the witness
count would not complete a next-order theorem.

## Successful exploratory reduction

Let l_j be the current span after j recruitments, with l_0=1. The geometric
certificate rule imposes l_(j-1)<l_j<=2l_(j-1). The normalized spans
y_j=l_j/2^j therefore form a nonincreasing sequence. This order relation is
the dependence discarded by the older independent-choice count.

A naive simplex argument on the discrete points alone would be incomplete:
one needs a disjoint positive-volume set around each point, and ordinary
axis-aligned boxes can cross the ordering diagonals. The repair is a
coordinatewise translation. Use box width 2^(-j) in coordinate j and shift
that coordinate by sum_(r>j) 2^(-r). Every shifted box lies strictly within
the ordered simplex 0<z_k<...<z_1<2, while all boxes remain disjoint. The
simplex volume contributes 1/k! exactly, where k=m-1. Retaining the two
possible recruitment directions gives

\[
C_m\le\frac{4^{m-1}2^{m(m-1)/2}}{(m-1)!}.
\]

This is a count of the complete geometric certificate family, so it remains
a valid union-bound cover for the nonmonotone pivotal event. It does not
require that a certificate be sufficient for pivotality. It only uses the
already proved fact that pivotality produces at least one certificate.

## What survives from the preceding finite proof

The observable, marker recursion, boundary buffer, covariance estimate,
complete causal window and independent outside anchors are unchanged. The
previous energy estimates accept an arbitrary valid pivotal probability
bound. Inserting the factorial bound with the same dyadic cutoff gives
the exact normalized coefficients 13/256 for Q(c), and 125/2048 for the
exchange rate, where

\[
Q(c)=\frac{2^{m(m-1)/2}c^m}{(m-1)!},
\qquad m=\lfloor\log_2(1/c)\rfloor.
\]

Both coefficients are less than one. Thus the same clean prefactor c^8
continues to work:

\[
\tau_N\ge\frac{c^8}{Q(c)+\epsilon},\qquad
\gamma_N\le c^{-8}[Q(c)+\epsilon],\qquad Nc^4\ge4.
\]

The volume condition was not weakened in this exploration. Its advantage
is that it already controls the finite covariance error for the growing
cutoff, without a nonuniform interchange of limits.

## Completing the opposite comparison

The parallel intrinsic comparison establishes a uniform reduction from
arbitrary N to a pure East interval of length 2 ceil(1/c), with a factor
64 in relaxation time. Its proof uses an oriented coarse-block Poincare
inequality, conditions on the leftmost occupied site of the previous
block, and charges each physical East update at most twice. It then uses
the explicit finite-size factorial estimate in CFM Theorem 2.

The resulting bound is

\[
\gamma_N(c,0)\ge\frac{c^{A}}{128}Q(c)
\]

for a fixed A>=3 and all sufficiently small c, uniformly in N. The source
theorem's polynomial-error exponent is not numerically evaluated. This
is sufficient because the goal is a uniform O(ell) error on the logarithm,
where ell=log(1/c).

Elementary factorial estimates give, with
F(ell)=ell^2/(2 log2)+(ell/log2) log ell,

\[
F(\ell)-6\ell\le\log Q(c)^{-1}\le F(\ell)+\tfrac32\ell.
\]

Combining the intrinsic and exchange lower gap bounds with the new witness
bound therefore gives the same all-rate profile for the integrated count
relaxation and the reciprocal spectral gap:

\[
\log\tau_N, \log\gamma_N^{-1}
=\min\!\left\{F(\ell),\log_+(1/\epsilon)\right\}+O(\ell).
\]

A single fixed error constant works for every admissible finite N and
every epsilon>=0. In particular, rates need not have a limiting exponent.

## Exact validation performed

`verify_factorial_crossover.py` completed successfully and wrote the
deterministic `factorial_crossover_results.json`:

| Check | Coverage |
|---|---:|
| Complete short span boxes with exact translated endpoints | 178,711 |
| Oriented certificates reconstructed and decoded injectively | 13,427 |
| Full geometric-tree recurrence depths | 21 seed counts |
| Maximum span in the full-tree recurrence | 1,048,576 |
| Complete local facilitated-birth input windows | 2,082 |
| Exact rational dyadic density/cutoff/volume cases | 315 |

The new factorial cap first improves the old independent-choice cap at
10 selected seeds. At 21 selected seeds, the ratio of the old cap to the
new cap is exactly 20!/4^20. The full tree recurrence is an independent
finite check; the universal improvement is proved by the disjoint-box
volume argument, not extrapolated from those depths.

The dyadic log identity and all new energy constants are verified
symbolically or with exact rational arithmetic. The program performs no
floating-point gap calculations and fits no asymptotic coefficient.

## Remaining mathematical and formal scope

The second-order logarithmic profile is complete for the stipulated
finite process, subject to the stated size regime and the named published
pure-East input. The polynomial prefactors remain deliberately loose.
The argument does not identify the coefficient of a remaining linear
ell term, a multiplicative crossover function, or a spectral-gap/count-
relaxation ratio tending to one.

The simplex volume proof, finite probabilistic variational estimates,
and intrinsic block comparison are written proofs. The earlier Lean seed
barrier covers a specified deterministic component only. Separate work
on finite product-probability lemmas is reported with its own build
evidence and is not assumed by this written proof. A complete Lean formalization
of the stochastic analytic theorem would require substantially more
probability, Dirichlet-form, and finite/infinite comparison infrastructure.
No unsupported full-formalization claim is made.
