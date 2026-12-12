# Factorial crossover and actual Bernoulli probability bridges

12 December 2026. Project direction: Willy Nilsson. Mathematical research,
proofs, formalization, implementation and writing: ChatGPT, GPT-6 Astra Pro.

**Written proof status:** complete within the model and parameter range below,
using the named published finite-East theorem. **New Lean status:** candidate
sources are being compiled and audited; the final verification receipt will
record the checked source and exact declaration inventory.

## 1. The stronger result

The preceding continuation determined the leading logarithmic crossover
uniformly over every exchange rate. Its error was only known to be
`o(log(1/c)^2)` on the intrinsic side. This continuation determines the next
term and reduces that uncertainty to `O(log(1/c))` throughout the same
finite-volume regime.

The model has `N` physical binary sites, a permanently occupied left
boundary, East birth and death rates `c eta_(i-1)` and
`(1-c) eta_(i-1)`, and an additional exchange clock of rate `epsilon` on
each neighboring physical pair. The boundary never exchanges. The
reversible law is independent Bernoulli(`c`). Let `gamma_N` be its full
spectral gap and let

\[
\tau_N=\frac{1}{Nc(1-c)}\int_0^\infty
\operatorname{Cov}_{\pi_c}(K(t),K(0))\,dt
\]

be the normalized integrated total-count covariance. These are distinct
quantities, with `tau_N <= gamma_N^(-1)`.

Set

\[
\ell=\log(1/c),\quad m=\lfloor\log_2(1/c)\rfloor,\quad
Q(c)=\frac{c^m2^{m(m-1)/2}}{(m-1)!},\quad
F(\ell)=\frac{\ell^2}{2\log2}+\frac{\ell}{\log2}\log\ell.
\]

For every `0<c<=1/4`, `Nc^4>=4`, and `epsilon>=0`, the finite witness proves

\[
\boxed{\tau_N\ge
\frac{c^8}{(13/256)Q(c)+(125/2048)\epsilon}
\ge\frac{c^8}{Q(c)+\epsilon},\qquad
\gamma_N\le c^{-8}[Q(c)+\epsilon].}
\]

For some fixed constants `A>=0`, `C>=1`, and `c_0>0`, independent of
volume and exchange rate, the intrinsic comparison supplies
`gamma_N(c,0)>=C^(-1)c^A Q(c)` at every `N>=1` and
`0<c<=min(c_0,1/4)`. Combining it with the existing exchange comparison
and count trial gives, with `log_+(1/0)=+infinity`,

\[
\mathcal H(c,\epsilon)=
\min\!\left\{F(\ell),\log_+(1/\epsilon)\right\},
\]

\[
\boxed{
\mathcal H-14\ell-\log2
\le\log\tau_N\le\log\gamma_N^{-1}
\le\mathcal H+
\left(\max\{A,2\}+\frac32\right)\ell+
\log\max\{C,9216\}.}
\]

Consequently, as `c` tends to zero, both logarithmic relaxation quantities
equal `H(c,epsilon)+O(ell)`, with a single error constant valid for every
`epsilon>=0` and every finite `N` satisfying `Nc^4>=4`. Zero exchange,
oscillating rate families, and arbitrarily large rates are included.

The intrinsic choice in the companion proof is `A=a+3`, `C=128`, where
`a` is a fixed exponent from CFM Theorem 2 at length constant `d=3`.
The argument does not assign that external exponent a numerical value.

## 2. Why the factorial correction is justified

The actual protected-marker rule deletes an occupied site at level `t`
when another retained mark stands exactly `t` sites to its left. A
facilitated birth that remains pivotal at cutoff `s` forces an ordered
growth certificate containing at least `floor(log_2 s)+2` original
occupied sites. Its initial interval is `[-1,0]`; each recruitment lies
outside the interval at distance at most its current span.

The earlier count maximized the number of choices separately at each
recruitment. The improved argument retains the whole sequence of spans.
If `l_0=1` and `l_(j-1)+1<=l_j<=2l_(j-1)`, then the normalized spans
`l_j/2^j` are ordered. Place disjoint half-open lattice boxes around
these vectors and translate coordinate `j` by
`sum_(r>j) 2^(-r)`. Every resulting box lies in the ordered simplex
`0<z_k<...<z_1<2`. Its volume is `2^k/k!`.

The box volume is `2^(-k(k+1)/2)`. A span sequence together with its
left/right recruitment bits reconstructs the certificate uniquely.
Therefore the complete geometric certificate family obeys

\[
\#\mathcal C_m\le
\frac{4^{m-1}2^{m(m-1)/2}}{(m-1)!}.
\]

Each certificate specifies distinct occupied sites, including the
facilitator and excluding the new birth. The union bound is valid even
when certificates overlap and pivotality is nonmonotone. Restriction to
the complete causal input window preserves the independence of the
outside anchors used in the existing energy proof.

Choosing `s=2^(m-2)` keeps `sc<=1/4`. The explicit covariance and energy
estimates then produce the finite bound above. The factorial contributes
`(ell/log2) log ell` to `log Q^(-1)`. Elementary integral bounds give the
quantified remainder

\[
F(\ell)-6\ell\le\log Q(c)^{-1}\le F(\ell)+\frac32\ell.
\]

The complete argument and retained constants are in
[FACTORIAL_CROSSOVER.md](weak_swap/FACTORIAL_CROSSOVER.md).

## 3. Obtaining the matching intrinsic bound at every volume

A finite-East result at length of order `1/c` cannot be used at arbitrary
volume without a comparison. The companion proof supplies that step.
For product block coordinates, an oriented East resampling chain with
bad-block probability `rho<1/2` has gap at least

\[
(\sqrt{1-\rho}-\sqrt\rho)^2.
\]

This follows from reverse martingale differences and conditional
Cauchy--Schwarz, retaining every internal state of a block. It is an
oriented one-block theorem; the earlier symmetric pair-resampling
comparison is not an input.

Take blocks of length `b=ceil(1/c)`. A block is good if it contains an
excitation, so `rho=(1-c)^b<=e^(-1)<3/8`; the coarse gap is at least
`1/32`. Partition a good preceding block according to its leftmost
excitation. Conditional on that prefix, every coordinate to the right
retains its independent product law. Finite-East Poincare on an interval
of length at most `2b` compares the block update with the actual physical
updates. The prefix events are disjoint, and every physical site is
counted at most twice. Padding only on the right handles all partial
blocks. The result is

\[
\gamma_N(c,0)\ge\gamma_{2\lceil1/c\rceil}(c,0)/64
\quad\text{for every }N\ge1.
\]

CFM Theorem 2, equation (2.8), bounds the relaxation time at length
`L<=d/c` by `c^(-a) n!/[c^n 2^(n(n-1)/2)]`, with
`n=ceil(log_2 L)` and fixed `d`. Set `d=3` and
`L=2ceil(1/c)`. The difference `n-m` is one or two, so direct comparison
of factorials yields the stated polynomial multiple of `Q(c)`.
Complementing the source's vacancy convention matches the present
excitation convention and leaves the unit heat-bath clocks unchanged.

See [INTRINSIC_FACTORIAL_COMPARISON.md](weak_swap/INTRINSIC_FACTORIAL_COMPARISON.md)
and the primary paper, [Chleboun, Faggionato and Martinelli,
arXiv:1212.2399v2](https://arxiv.org/html/1212.2399v2).
The East factorial entropy and the underlying pruning/interval-growth
method are credited established mathematics.

## 4. Formal bridges added in this continuation

The three marker probability modules connect the deterministic barrier
to the actual finite Bernoulli product law. Their intended final result,
for `R_s=s(s+1)/2` and `m_s=floor(log_2 s)+2`, is

\[
\mathbb P_c(\eta_{-1}=1,\eta_0=0,
\ a_s(\eta)\ne a_s(\eta^{0\to1}))
\le(1-c)\binom{2R_s-1}{m_s-1}c^{m_s}.
\]

The probability is an expectation of the actual event indicator, rather
than a name assigned to the bound. The proof derives the occupied-count
tail recursively, reserves independent coordinates for the facilitator
and the empty source, enumerates every other causal-window site exactly
once, and proves that arbitrary changes outside the window preserve the
pivotal event. The probability interpretation holds for `0<=c<=1`,
including both degenerate endpoints.

The fourth module differentiates the actual product expectation of an
arbitrary fixed observable `f`. Its identities are

\[
c(1-c)\frac{d}{dc}\mathbb E_c[f]
=\mathbb E_c[(K-Nc)f],\qquad
\frac{d}{dc}\mathbb E_c[f]
=\sum_i\mathbb E_c[f(\eta^{i\to1})-f(\eta^{i\to0})].
\]

It also bounds the absolute derivative and count covariance by absolute
coordinate influences. The multiplied covariance identity has an
algebraic interpretation at every real density; division requires
`0<c<1`. The observable, volume and any marker cutoff are fixed during
differentiation. One may subsequently select the cutoff as a function of
the density. These are distinct from differentiating that changing
observable.

See the [probability scope](lean/PROTECTED_MARKER_PROBABILITY_SCOPE.md)
and [density-derivative scope](lean/BERNOULLI_DENSITY_DERIVATIVE_SCOPE.md).
The formal probability estimate is the fixed-cutoff binomial bound.
The sharper factorial count used in the all-rate theorem is a separate
written proof, as are the renewal and conditional-energy arguments.

## 5. Checks and independent internal review

The exact factorial checker covers 178,711 complete short span boxes,
13,427 oriented certificate reconstructions, full geometric-tree counts
through 21 selected seeds, 2,082 complete local pivotal input windows,
315 exact rational parameter cases, and the symbolic dyadic log identity.
The intrinsic checker adds 24 rational Poincare matrix checks, including
three-state block coordinates, 156 factorial-index/ratio checks and 784
prefix/energy-overlap configurations. Separate agents reviewed each
other's full written arguments and independently reproduced each other's
result files byte for byte.

A third exact checker enumerates all 526,370 remaining-coordinate
assignments for cutoffs one through four, verifies the seed implication,
and calculates the actual probability at five rational densities,
including zero and one. The root independently reproduced its output
byte for byte. These finite checks support the universal proofs; they do
not replace them.

The new formal sources have independent semantic reviews. Compilation,
exhaustive axiom auditing and exact source identity are separate gates.
The verification receipt records those results after the final clean
run. Reviews by other AI agents are internal reviews, not external
peer review.

## 6. What remains unresolved

The coefficient of the remaining `O(ell)` term, a multiplicatively sharp
uniform crossover formula, and optimal finite-size thresholds remain
open in this project. The finite theorem needs no assumption that a
thermodynamic limit exists. The existing sharper algebraic-regime bounds
still describe the density powers that an `O(ell)` logarithmic remainder
can conceal.

The new probability and derivative bridges do not complete the entire
stochastic proof in Lean. The factorial counting, renewal calculation,
finite witness covariance estimate, outside-anchor energies, block
comparison and imported CFM estimate still have written proof status.
Mathematical priority, external acceptance, and a resolution of the
molecular glass-transition landmark PC-911 are not established by this
model-specific result.
