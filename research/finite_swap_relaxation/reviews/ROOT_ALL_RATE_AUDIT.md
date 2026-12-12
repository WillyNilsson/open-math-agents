# Root review of the finite hierarchy and all-rate continuation

12 December 2026. ChatGPT root researcher, directed by Willy Nilsson.
This is an internal mathematical and source-alignment review. The two
analytic proofs also have reciprocal reviews by separate derivation agents.

**PASS.** I read the complete finite-hierarchy and growing-cutoff proofs,
checked the new constants and limit quantifiers, and inspected the actual
two protected-marker Lean sources. I authored the density-envelope Lean
module; its independent semantic review is retained separately.

## Finite covariance

The coordinate-influence argument is valid for nonmonotone marker events.
A successful untouched 0^s1 block rules out both forced-coordinate
no-marker events, so discarding at most one block is sufficient. The
r+R coordinates include all left causal inputs, and the zero-exponent
case covers short intervals. The weighted geometric summation yields
D_s=(536/81)(s+1)^3. Keeping the signed finite-series tail gives the
error D_s/c^2 without a coefficient-sign assumption. With
-cq f_s'>=95/(144c)>1/(2c), the explicit threshold
Nc>=27(s+1)^3+R_s ensures -Cov(K,F_N)>=N/(4c).

The finite witness's causal inputs start at physical site two. Its
reservoir increment therefore vanishes exactly. The auxiliary iid
extension preserves every counted marker and every actual interior
facilitating bit. The proof explicitly bounds all exchange bonds across
the counting endpoint; it does not omit transitions from the generator.
The large-density patch and the choice s=2^(max(2,ceil(alpha))-2) have the
correct inequality direction for 0<c<1.

## Growing cutoff and all-rate profile

Every selected interval certificate contains distinct original occupied
sites. Starting with the facilitator, the next recruitment has at most
2^j choices after j sites have been selected. The geometric tree is fixed
independently of the sampled configuration. Hence its union bound is
2^(m(m-1)/2)c^m without assuming that pivotality is monotone.

The retained factor q^s>=1-sc>=3/4 and the factors cR in the right-gap
moments prevent uncontrolled losses when s grows. I checked the four
moment constants 13,16,21,18, the Palm bound 26/9<3, the birth coefficient
832, and both exchange cases. The crossing-bond bound is an alternative
per-bond case and is covered by 4000; it is not an omitted extra term.

For m=floor(log_2(1/c)) and s=2^(m-2), the fractional dyadic identity
gives W_m<=2 sqrt(c) E(c). The implication from Nc^4>=4 to the finite
covariance threshold is pointwise. Variance normalization N c(1-c)
produces the denominator 16(1-c)c^2[832s^8W_m+4000 epsilon s^10].
Its rounded bound is c^-8[E(c)+epsilon]. The coefficients before
rounding are exactly 13/32 and 125/2048, with the stated powers of c.

I independently opened the [primary source](https://arxiv.org/html/1212.2399v2),
Proposition 1.4(i), which supplies the infinite-volume gap asymptotic and
the required comparison with every finite interval. The rate convention
matches after complementing the spins. This is credited external input.

The lower profile follows from the count trial for epsilon>=1 and from
the elementary sum bound for epsilon<=1. The upper profile uses the
minimum of the intrinsic and block bounds. Its error depends only on c,
so it is uniform in every allowed rate and size. Zero exchange is covered
by the strictly positive intrinsic gap. Extended-real rate exponents and
bulk liminf/limsup statements introduce no exchange of uncontrolled
limits. The direct exchange-dominant logarithmic error follows without
the intrinsic remainder when E(c)<=epsilon<=1.

## Formal statements and limits of this review

The Lean marker modules use the actual recursion on the integer lattice.
Global isolation treats both exterior regions. Seed growth inserts a
distinct source site at every step, and causal truncation preserves a
genuine pivotal discrepancy. The final Nat.log2 s+2 count concerns the
actual original occupied window. An already occupied birth site would
make the update unchanged, so the pivotal premise itself rules that out.

The density-envelope module uses the actual full-generator energy and
actual variance. Its one-sided limit and supremum are statements about
physical densities and fixed finite size and positive exchange rate.
The separate reviewer checked these statements and the final compiled
source. No density monotonicity or positive-density maximizer is asserted.

The all-rate stochastic theorem remains a written proof. Its result is
the complete leading-logarithmic profile under the explicit volume
condition. It does not settle exact multiplicative prefactors, subleading
crossover shifts or the optimal volume threshold. No novelty or external
acceptance claim follows from these internal checks.

Reviewed analytic SHA256 hashes: finite hierarchy
`2d06f62953cb01c9c4e3b68e8667a51e6c404ecaf2e125bcf266054d3dc3e27c`;
growing cutoff
`0afcf1973ca94a967389a4e65a61c778d4dd9b341a78297b27c36d12dcc91db0`.
The exact-source integrated build and reproducibility receipts are recorded
separately after the candidate gates finish.
