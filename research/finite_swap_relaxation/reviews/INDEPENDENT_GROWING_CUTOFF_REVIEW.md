# Independent AI-assisted review of the growing-cutoff crossover

12 December 2026. Reviewer: the ChatGPT finite-hierarchy agent, independently
of the ChatGPT growing-cutoff derivation agent. Project direction:
Willy Nilsson. I authored the imported finite covariance theorem; that
component has separate independent review. This review audits its use
and the additional probability, growing-cutoff energy, optimization,
literature, and limiting arguments. It is not external human peer review.

**PASS. No mathematical revision requested.** The proof establishes the
stated actual finite all-rate bounds, the uniform logarithmic profile,
and the extended-real rate-family crossover under Nc^4>=4. Its finer
exchange-dominant logarithmic corollary also follows with the stated
constants. The stochastic theorem remains a written proof with exact
supporting checks; only the separately identified deterministic core has
a compiled Lean formalization.

## Reviewed versions and reproducibility

| File in `round9/growing_cutoff/` | SHA256 |
| --- | --- |
| GROWING_CUTOFF_CROSSOVER.md | 0afcf1973ca94a967389a4e65a61c778d4dd9b341a78297b27c36d12dcc91db0 |
| verify_growing_cutoff.py | daaaaeb0b5f41f1a6a39c327445dd3c5618cb09472d2ba8db7eff58cb2c7dccb |
| growing_cutoff_results.json | ff407a535a5d456991b0f336b1208239e5b78a18910e86b82f7c6e2b7820188f |

I copied the checker byte for byte to the reviewer's owned
`round9/finite_hierarchy/growing_review_run/` directory, ran it there,
and reproduced the results hash exactly. Its exact checks passed for
2082 complete local birth windows, sixteen certificate-growth depths,
sixty geometric-moment cases, and sixty-three dyadic densities.

The final proof hash includes the subsequently added uniform profile
(7a), exchange-dominant estimate (8a), and corrected Lean-scope wording.
I read and checked these additions separately before freezing this review.
No source or shared repository file was edited during the review.

## 1. Probabilistic interval certificates

The deterministic interval-growing theorem applies to each pivotal
source after truncation to the complete causal input window. With j
distinct occupied sites already selected, its interval has span at most
2^(j-1), so the two adjacent buffers contain at most 2^j possible next
positions. The selected site is outside the current interval; consequently
it is new and cannot be the birth site zero, which stays inside the
interval throughout.

Multiplying these branching bounds for j=1,...,m-1 gives at most
2^(m(m-1)/2) ordered certificates. This bound concerns a geometric tree
defined independently of any sampled occupancy configuration. A pivotal
configuration has at least one path in that tree, even if a particular
selection algorithm also examines unselected occupied bits.

A fixed path specifies m distinct original occupied sites, including the
facilitator, and an empty birth site. Its probability is c^m(1-c), with
all unspecified bits unrestricted. Taking the union over certificates
and discarding the factor 1-c yields (10). Duplicate certificates,
overlaps between events, and nonmonotone pivotality do not invalidate
this union bound. There is no hidden factor for the birth position:
this is a bound at a fixed site, before summation over physical sites.

The bounded event is still measurable with respect to the complete
local birth input. Hence the outside-anchor variables remain independent
of it; the new certificate count does not reintroduce a conditioning loss.

## 2. Uniform moments and actual finite energies

The condition sc<=1/4 supplies q^s>=3/4 directly. No estimate that
deteriorates exponentially in s is used while the cutoff grows.

I independently recomputed the four geometric second-moment estimates.
For the left birth distance, the normalized contributions are bounded
by 4,16/3,32/9. For the right birth distance, retaining cR before
bounding gives 1/16,4/3,128/9. The analogous exchange bounds give
9,8,32/9 and 1/4,8/3,128/9. These yield the stated 13,16,21,18
roundings, uniformly for every positive integer s.

The Palm second moment is bounded by 26/(9c^2)<3/c^2. The backward
gap is conditioned on a retained source, without length bias; the next
zero bit is independent of that backward history.

The facilitated energy calculation retains the actual birth-rate factor
c and all m rare occupied bits. Its constant is
4*13*16=832, with s^8 and c^(-1) as stated. The interior exchange cases
give 3402s^10/c and less than 226s^10/c after multiplying by the
oriented source probability. The retained-source case moves the common
mark first and then uses its retained destination as a permanent left
anchor. Crossing-buffer bonds have the separate bound 648s^10/c;
this is below the common per-bond rounding 4000s^10/c and is not an
extra term that must be added to every interior bond.

The finite witness depends only on physical bits starting at site two,
so the reservoir increment is exactly zero. Interior enabling bits are
shared with the auxiliary iid extension. Clipping to the two counting
endpoints only shortens the distances to common anchors. Thus the
energies used in the optimization are actual finite estimates, including
all crossing exchanges and both physical ends. The exchange of the
fixed boundary is never inserted into the process.

## 3. Dyadic optimization and the all-rate finite bound

For m=floor(log2(1/c)) and s=2^(m-2), one has s>=1, m_s=m, and
sc<=1/4 throughout 0<c<=1/4. The fractional dyadic remainder identity
is correct; its remainder lies between zero and log 2. Hence
W_m<=2 sqrt(c) exp[-log^2(1/c)/(2 log 2)].

The finite covariance threshold is indeed implied by Nc^4>=4:
27(s+1)^3+R_s<=217s^3<=217/(64c^3)<4/c^3<=Nc.
This implication holds pointwise for each c and chosen integer cutoff;
it is not an inference from any fixed-cutoff volume limit.

With covariance magnitude N/(4c), the variational denominator is
16q c^2[832s^8 W_m+4000 epsilon s^10]. Discarding q<=1 weakens the
IAT lower bound in the correct direction. Substituting the chosen s
and the W_m estimate gives exactly

\[
\frac{13}{32}c^{-11/2}E(c)
+\frac{125}{2048}c^{-8}\epsilon
\le c^{-8}[E(c)+\epsilon].
\]

Both numerical coefficients, both powers of c, and the final rounding
are correct. This proves tau_N>=c^8/[E(c)+epsilon] and its reciprocal
gap upper bound for every finite epsilon>=0. At epsilon=0 the denominator
remains positive; irreducibility of the finite East process and the
nonzero covariance justify the variational argument at that endpoint.

The exact count-trial bound is valid for this unchanged-clock process
and combines with the witness bound as a maximum for IAT and a minimum
for the gap. It is not replaced by a fast-exchange averaged process.

## 4. Primary-source intrinsic East input

I independently opened the [version-two primary source](https://arxiv.org/html/1212.2399v2).
Proposition 1.4(i) states positivity of the infinite-volume gap, the
coefficient 1/(2 log 2) in its log-squared inverse-gap asymptotic, and
that every finite interval has gap at least that infinite-volume gap.
Section 1.1 uses independent unit-rate refresh clocks and a fixed vacancy
immediately to the left of the interval. Complementing the spins maps
the paper's vacancy density to the present c and gives exactly the
specified birth/death rates, without a time rescaling. The imported
finite-volume comparison therefore has the required direction and
applies to the stated boundary convention.

Adding the nonnegative reversible exchange form increases the gap.
Combining that fact with the established block comparison gives the
quantity L in (3), including epsilon=0 where the block contribution is
zero. The source is credited as an external theorem; the new paper does
not claim to derive its intrinsic-gap asymptotic from a finite system
of size approximately 1/c.

## 5. Uniform profile, endpoints, and joint limits

Let alpha=a_E ell^2 and u=log(1/epsilon), allowing u=+infinity at
epsilon=0. When u>=0, the elementary sum bound gives
-log(E+epsilon)>=min(alpha,u)-log 2. When u<0, the count trial supplies
the needed lower bound with h_c=0. Thus the lower side of (7a) is valid
uniformly over all rates, including rates greater than one.

For the upper side, the block comparison gives an inner maximum bounded
by max(u,0)+2ell+log 9216. The intrinsic term is at most alpha+r_E.
Monotonicity and stability of the minimum then give exactly
h_c+r_E+2ell+log 9216. The error depends only on c, so the normalized
profile is uniform simultaneously over all finite rates and all sizes
satisfying Nc^4>=4.

At epsilon=0, h_c=alpha and the intrinsic-gap term keeps the upper
bound finite. If the normalized log rate tends to +infinity, the
normalized profile tends to a_E, including families with zero rates.
For a finite nonnegative limit beta it tends to min(a_E,beta). For a
negative limit or -infinity the count trial and block bound give zero.
Thus all extended-real cases in (8) are covered without subtracting
infinities or silently excluding the zero-exchange endpoint.

For E<=epsilon<=1, the block minimum is its exchange term, since
epsilon c<=1/4<32. The upper bound is therefore 9216/(epsilon c^2),
while the lower bound is c^8/(2epsilon). These imply (8a) directly.
If log(1/epsilon)/ell tends to infinity, its additive O(ell) errors
vanish after division by log(1/epsilon). That conclusion also covers
the stated superpolynomial families with beta=0.

The lower and upper estimates are uniform in finite N under the explicit
threshold, so choosing N as any function of c introduces no exchange of
limits. For bulk liminf and limsup, taking the volume limit separately
at fixed c and epsilon preserves the same positive finite sandwich;
the subsequent c limit is therefore justified without existence of a
thermodynamic limit.

## 6. Scope and remaining questions

The result completes the leading log-squared crossover and supplies the
explicit uniform profile (7a). It also gives the stronger relative-log
statement on the exchange-dominant superpolynomial range. It does not
prove a universal multiplicative comparison with
lambda_E(c)+epsilon c^2, determine subleading intrinsic-East corrections,
or optimize the finite-size threshold. The final source makes these
distinctions and the Lean scope explicit. I found no unsupported
completeness claim beyond the identified asymptotic scale.
