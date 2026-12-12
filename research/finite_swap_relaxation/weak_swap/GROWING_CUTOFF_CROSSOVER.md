# Controlled cutoff growth and the complete leading-logarithmic crossover

12 December 2026. Project direction: Willy Nilsson. Mathematical derivation,
proof and verification: ChatGPT. This is a written theorem with exact
supporting checks, not a Lean formalization or a mathematical-priority claim.

The deterministic pruning and interval-growth methodology are credited to
Chleboun, Faggionato and Martinelli, *Time scale separation and dynamic
heterogeneity in the low temperature East model*,
[arXiv:1212.2399v2](https://arxiv.org/abs/1212.2399v2), Section 5.2.2,
Lemma 5.11 and equation (5.19). We also use the established intrinsic
East spectral-gap asymptotic and finite-interval comparison recalled in
their Proposition 1.4(i). The excitation convention is reversed relative
to that paper. The combination below concerns the stipulated process
with additional exchanges of excitation bits; no novelty claim is made.

## 1. The all-rate finite and bulk bounds

Use the N-site East-plus-adjacent-excitation-exchange process, with fixed
left excitation, birth rate c eta_(i-1), death rate (1-c) eta_(i-1), and
rate epsilon for an unequal adjacent pair to exchange. The original flip
clocks are unchanged and the fixed boundary is not exchanged. Let gamma_N
be its spectral gap and let tau_N be the integrated equilibrium count
covariance divided by Nc(1-c).

For 0<c<=1/4 put

\[
\ell=\log(1/c),\qquad
a_E=\frac1{2\log2},\qquad
E(c)=\exp[-a_E\ell^2].
\tag{1}
\]

All logarithms are natural unless a base is displayed. The new estimate is

\[
\boxed{Nc^4\ge4\quad\Longrightarrow\quad
\tau_N(c,\epsilon)\ge\frac{c^8}{E(c)+\epsilon},\qquad
\gamma_N(c,\epsilon)\le c^{-8}[E(c)+\epsilon],}
\tag{2}
\]

for **every epsilon>=0**. This includes zero exchange, rates below every
fixed algebraic power, and rates on either side of the intrinsic East
scale. The finite threshold is deliberately conservative.

The uniform finite assertion uses the buffered covariance theorem proved
in the companion `FINITE_ALL_ALGEBRAIC_CROSSOVER.md`, Sections 3--5. It is
not inferred from a fixed-density bulk limit. The additional growing-cutoff
probability and energy estimates needed for (2) are proved here.

Let lambda_E(c) be the infinite-volume gap of the process without swaps,
in the same rate convention, and define

\[
L(c,\epsilon)=\max\left\{\lambda_E(c),
\min\left(\frac c{288},\frac{\epsilon c^2}{9216}\right)\right\}.
\tag{3}
\]

The established East comparison and the previously proved block bound
give gamma_N>=L(c,epsilon) for every finite N. Therefore, under the
conditions of (2), a useful complete quantitative sandwich is

\[
\boxed{
\max\left\{\frac{N}{1+(N-1)c},\frac{c^8}{E(c)+\epsilon}\right\}
\le\tau_N\le\gamma_N^{-1}\le L(c,\epsilon)^{-1}.}
\tag{4}
\]

Equivalently,

\[
L(c,\epsilon)\le\gamma_N\le
\min\left\{c+\frac{1-c}{N},\ c^{-8}[E(c)+\epsilon]\right\}.
\tag{5}
\]

At each fixed c,epsilon the volume condition eventually holds. Thus

\[
\liminf_N\tau_N\ge
\max\{c^{-1},c^8/[E(c)+\epsilon]\},\qquad
\limsup_N\gamma_N\le\min\{c,c^{-8}[E(c)+\epsilon]\},
\tag{6}
\]

with the opposite bounds supplied by L. No thermodynamic limit is assumed
to exist. These bulk statements first take N->infinity at fixed c and
epsilon. The separate finite statement (2) is what permits joint choices
of N,c,epsilon.

## 2. A complete leading-logarithmic crossover law

There is a uniform version that does not require the normalized rate to
converge. Define log_+(1/epsilon)=max(log(1/epsilon),0), with value
+infinity at epsilon=0, and put

\[
h_c(\epsilon)=\min\{a_E\ell^2,\log_+(1/\epsilon)\},\qquad
r_E(c)=|\log\lambda_E(c)^{-1}-a_E\ell^2|=o(\ell^2).
\]

For every epsilon>=0 and every finite N with Nc^4>=4,

\[
\boxed{h_c(\epsilon)-8\ell-\log2
\le\log\tau_N\le\log\gamma_N^{-1}
\le h_c(\epsilon)+r_E(c)+2\ell+\log9216.}
\tag{7a}
\]

Thus the error after division by ell^2 tends to zero uniformly over all
those sizes and all exchange rates. This conclusion comes from the
finite theorem, not from making a fixed-density bulk estimate uniform.

Consider any rate family epsilon(c)>=0 and any integer-valued size family
N(c) satisfying N(c)c^4>=4 for all sufficiently small c. Suppose the
extended-real limit

\[
\beta=\lim_{c\downarrow0}
\frac{\log(1/\epsilon(c))}{\log^2(1/c)}
\in[-\infty,+\infty]
\tag{7}
\]

exists, with log(1/0)=+infinity. Then

\[
\boxed{
\lim_{c\downarrow0}\frac{\log\tau_{N(c)}(c,\epsilon(c))}{\log^2(1/c)}
=\lim_{c\downarrow0}\frac{\log\gamma_{N(c)}(c,\epsilon(c))^{-1}}
{\log^2(1/c)}
=\min\{a_E,\max(\beta,0)\}.}
\tag{8}
\]

The same value holds if either finite observable is replaced by either
of its bulk liminf/limsup quantities from (6). In that interpretation
the volume limit is taken separately before c tends to zero.

For example, epsilon(c)=exp[-beta log^2(1/c)] with beta>=0 has exponent
beta when beta<a_E, and exponent a_E when beta>=a_E. Pure East dynamics,
and exchanges with beta=+infinity, have the same leading exponent a_E.
Faster rates, including beta<0, have exponent zero on this logarithmic
scale. This is a complete crossover at the leading log-squared scale;
it is not a multiplicative-sharp crossover formula.

The explicit bounds also resolve a useful scale finer than log-squared.
Uniformly for E(c)<=epsilon<=1 and Nc^4>=4,

\[
\log(1/\epsilon)-8\ell-\log2
\le\log\tau_N\le\log\gamma_N^{-1}
\le\log(1/\epsilon)+2\ell+\log9216.
\tag{8a}
\]

Consequently, if epsilon>=E(c) and log(1/epsilon)/ell tends to infinity,
both log tau_N and log gamma_N^(-1), divided by log(1/epsilon), tend to
one. This includes superpolynomial rates whose normalized log-squared
exponent beta is zero.

## 3. Counting interval-growth certificates

Retain the marker rule

\[
a_0(i)=\eta_i,\qquad
a_t(i)=a_{t-1}(i)[1-a_{t-1}(i-t)].
\]

At cutoff s its causal radius is R=s(s+1)/2, and the sharp minimum
number of original excitations for an enabled pivotal birth is
m=floor(log_2 s)+2. These deterministic facts were proved in
`ALL_ALGEBRAIC_BULK_CROSSOVER.md`. We refine the probability estimate,
without assuming that pivotality is monotone in the occupied set.

Place the birth at zero and the facilitator at -1, then zero-extend the
complete causal input window [-R,R]. The interval-growth proof selects
m distinct original occupied sites, beginning with -1. After j sites
have been selected, the current interval I_j contains the birth site
and has span at most 2^(j-1). The next selected site lies outside I_j
within its current span of one of its endpoints. At most 2^j integer
positions are available for this choice. Thus the number of possible
ordered certificates is at most

\[
\prod_{j=1}^{m-1}2^j=2^{m(m-1)/2}.
\tag{9}
\]

Every such certificate specifies m distinct occupied bits including the
facilitator; zero is never among them. A fixed certificate and the empty
birth source have probability c^m(1-c). Additional bits are unrestricted.
A union bound therefore gives

\[
\boxed{\mathbb P(\eta_{i-1}=1,\eta_i=0,
\text{a level-s marker changes})\le W_m(c),\qquad
W_m(c)=2^{m(m-1)/2}c^m.}
\tag{10}
\]

Certificates may overlap, and different occupancy patterns may produce
the same certificate. A union bound requires neither disjointness nor a
monotonicity property. Certificates extending outside the causal window
can simply be discarded. The event whose probability is bounded remains
measurable with respect to the entire local input window, so the outside
anchor independence used for energy estimates is unchanged.

This estimate replaces the earlier binomial count over all R-scale input
sites. Its entropy grows as exp[O(m^2)], which is essential when the
cutoff itself grows with decreasing density.

## 4. Covariance and zero-block probabilities for growing cutoff

Assume for this section

\[
s\ge1,\qquad 0<c\le\frac1{4s}.
\tag{11}
\]

Then q=1-c>=3/4 and Bernoulli's inequality gives q^s>=1-sc>=3/4.
Thus a zero block of length s has a success probability bounded away
from zero even when s grows.

The renewal identity is

\[
f_s(c)=\frac qc+\sum_{j=1}^s\frac{jr_j(c)}{1-r_j(c)}.
\]

Conditioning on a retained mark at zero leaves the future bits iid and
shields their pruning from the negative history. The event defining r_j
uses j future bits and requires the last one to be occupied. Consequently
r_j=c h_j, with h_j a Boolean-event probability on j-1 bits, and

\[
0\le r_j\le c,\qquad |r_j'|\le1+c(j-1).
\]

Since sum j=R<=s^2 and sum j(j-1)=(s^3-s)/3<=s^3/3,

\[
c^2\sum_{j=1}^s\frac{jr_j'}{(1-r_j)^2}
\le\frac{16}{9}\left[(sc)^2+\frac{(sc)^3}{3}\right]
\le\frac{13}{108}.
\]

It follows that

\[
\boxed{-cq f_s'(c)\ge\frac{95}{144c}>\frac1{2c}.}
\tag{12}
\]

The companion finite hierarchy proof turns this density into the actual
finite covariance bound

\[
\boxed{-\operatorname{Cov}(K,F_N^{(s)})\ge\frac{N}{4c}
\quad\text{if}\quad Nc\ge27(s+1)^3+R.}
\tag{13}
\]

Here F_N^(s) counts intervals without a marker only inside R+2,...,N.
Its fixed counting endpoints are R+1 and N+1, and its input bits start
at physical site 2, making its actual reservoir increment exactly zero.

For clarity, the finite covariance result is based on the influence bound

\[
|v_r'(c)|\le(r+R)
(1-cq^s)^{\max(\lfloor r/(s+1)\rfloor-1,0)},
\]

obtained by discarding at most one disjoint success word containing a
differentiated coordinate. Its first length moment is at most
536(s+1)^3/(81c^3). Comparing the signed finite derivative sum with
(N-R)f_s'(c) then proves (13). No assumption that individual v_r' have
one sign, and no exchange of size and density limits, is used.

## 5. Uniform conditional energy estimates

Write b=s+1. Use independent outside scan indices H positive geometric(q^s)
and G positive geometric(cq^s), with zero s-blocks strictly left of a
complete input window and 0^s1 words strictly right of it. The unchanged
facilitator supplies a common left retained anchor after a successful
zero block. The right success word itself is a common retained anchor.
The indices are independent of each other and of the complete pivotal
input pattern.

The triangular-gap witness changes by LR when a mark with neighboring
gaps L,R is removed and by -LR when one is inserted. For a birth, every
intermediate edit has left and right gaps bounded by

\[
U=2R+sH,\qquad V=R+bG.
\]

For an exchange, the corresponding left bound in the unretained-source
case and the common right bound are

\[
U_A=2R+1+sH,\qquad T=R+1+bG.
\]

The following moment estimates are uniform over (11):

\[
\mathbb E U^2\le13s^4,\qquad c^2\mathbb E V^2\le16s^2,
\qquad\mathbb E U_A^2\le21s^4,\qquad
c^2\mathbb E T^2\le18s^2.
\tag{14}
\]

To verify them, use E X=1/r and E X^2=(2-r)/r^2 for a positive
geometric(r) variable. Also R<=s^2, b<=2s, cR<=s/4 and
c(R+1)<=s/2. With rho=3/4, the four bounds reduce respectively to

\[
4+16/3+32/9=116/9<13,
\]

\[
1/16+4/3+128/9=2249/144<16,
\]

\[
9+8+32/9=185/9<21,
\]

\[
1/4+8/3+128/9=617/36<18.
\]

The Palm backward gap D_s at a retained source satisfies, by the renewal
moment recurrence,

\[
c^2\mathbb E D_s^2
\le q^{-s}\left(2+\frac{2c^2R}{q}\right)
\le\frac43\left(2+\frac16\right)=\frac{26}{9}<3.
\tag{15}
\]

### Facilitated energy

At most 2 ceil(s/2)<=2s markers change under an enabled birth. Thus
|Delta F|<=2sUV. Multiplying its squared bound by the actual birth
rate c and by (10), and using independence from the complete local
event, gives

\[
\boxed{\mathcal E_A(F_N^{(s)})/N
\le\frac{832s^8W_m(c)}c.}
\tag{16}
\]

For the finite observable, restricting to counted markers and clipping
exterior anchors to R+1,N+1 only shortens the gap bounds. The physical
site-1 reservoir has zero increment; every other facilitating bit is
shared with the auxiliary iid sequence. Hence (16) is an actual finite
energy estimate, not merely a stationary bulk density.

### Exchange energy

In the orientation 10->01, with probability cq<=c, first suppose the
source i is not retained. The successful zero-block construction then
gives a common mark strictly before i; otherwise its first occupied site
would be i and would force it to be retained. At most R+2<=3s^2 edits
give conditional squared increment at most

\[
(3s^2)^2(21s^4)(18s^2/c^2)=3402s^{10}/c^2.
\]

If the source is retained, its destination is retained after the swap
at every pruning level. Move that mark first, using the exact increment
L-(r_0-i)+1, and then perform at most R remaining edits with left gap
bounded by R. The resulting bound is

\[
|\Delta F|\le L+(1+R^2)T+1.
\]

The next-bit condition is independent of the backward Palm gap L.
Keeping the case indicator until the pointwise estimate, then discarding
it within nonnegative expectations, gives a conditional squared increment
at most

\[
\frac{9+216s^{10}+3/16}{c^2}
<\frac{226s^{10}}{c^2}.
\]

The sum of these two cases, multiplied by cq<=c, is below
3628s^10/c. For finite bonds whose source is outside the counted window,
the fixed endpoint R+1 bounds every edit's left gap by R+1. Their
conditional squared increment is at most

\[
(R+2)^2(R+1)^2\mathbb E T^2
\le648s^{10}/c^2.
\]

This includes every crossing bond, including (1,2). All inside-window
cases remain valid after clipping; no exchange with the fixed physical
boundary is present. We have therefore proved the uniform finite bound

\[
\boxed{\mathcal E_B(F_N^{(s)})/N\le4000s^{10}/c.}
\tag{17}
\]

The birth and exchange orientations used above are the reversible
single-orientation Dirichlet convention; there is no missing factor two.

## 6. Dyadic optimization and the simple polynomial size threshold

For any 0<c<=1/4 set

\[
m=\left\lfloor\log_2(1/c)\right\rfloor\ge2,
\qquad s=2^{m-2}.
\tag{18}
\]

Then m_s=m, s<=1/(4c), and the previous estimates apply. Writing
delta=log_2(1/c)-m in [0,1), direct algebra gives

\[
\log W_m(c)
=-\frac{\ell^2}{2\log2}-\frac\ell2
+\frac{\log2}{2}\delta(\delta+1).
\]

Since delta(delta+1)<2,

\[
\boxed{W_m(c)\le2\sqrt c\,E(c).}
\tag{19}
\]

This choice keeps the cutoff comparable to 1/c while retaining a
density-uniform zero-block probability. Freezing q^s below by (3/4)^s
would lose this control and is not used.

The finite covariance condition (13) is implied by Nc^4>=4. Indeed,

\[
27(s+1)^3+R\le217s^3
\le\frac{217}{64c^3}<\frac4{c^3}\le Nc.
\tag{20}
\]

Using (13), (16) and (17) in the covariance variational inequality gives

\[
\tau_N\ge
\frac1{16c^2[832s^8W_m(c)+4000\epsilon s^{10}]},
\tag{21}
\]

where dropping q<=1 only weakens the lower bound. Combining (18)-(19)
shows that its denominator is at most

\[
\frac{13}{32}c^{-11/2}E(c)
+\frac{125}{2048}c^{-8}\epsilon
\le c^{-8}[E(c)+\epsilon].
\tag{22}
\]

This proves (2). In particular all polynomial losses have explicit,
controlled exponents; no cutoff-dependent constant has been hidden in an
O_s notation while s grows.

## 7. The intrinsic East input and the logarithmic squeeze

Proposition 1.4(i) of the cited CFM paper records positivity of the
infinite-volume East gap, its low-density asymptotic, and the comparison
with every finite interval. In the present convention these statements are

\[
\lambda_E(c)>0,\qquad
\frac{\log\lambda_E(c)^{-1}}{\log^2(1/c)}\longrightarrow a_E,
\qquad\gamma_N(c,0)\ge\lambda_E(c).
\tag{23}
\]

This is an external established theorem, not a conclusion inferred here
from a finite interval of size approximately 1/c. Both papers use unit
heat-bath update clocks; complementing the spins changes their facilitating
vacancy density into our c without a time rescaling.

Adding a nonnegative reversible exchange form can only increase the gap,
so gamma_N(c,epsilon)>=lambda_E(c). The prior block theorem gives
gamma_N>=min(c/288,epsilon c^2/9216) at epsilon>0; at zero its right-hand
side is zero. This proves (3)-(5) for every allowed rate.

Under Nc^4>=4, the exact count trial is at least 1/(2c). Hence the
logarithms of tau_N and gamma_N^(-1) are both squeezed below by

\[
\max\{\ell-\log2,\ -8\ell-\log(E(c)+\epsilon)\},
\]

and above by

\[
\min\left\{\log\lambda_E(c)^{-1},
\max\left(\ell+\log288,
\log(1/\epsilon)+2\ell+\log9216\right)\right\}.
\tag{24}
\]

For epsilon=0 the second entry of the inner maximum is +infinity, so
the intrinsic East term still gives a finite upper bound. The elementary
bound max(E,epsilon)<=E+epsilon<=2 max(E,epsilon), together with (7)
and (23), gives the same normalized limit on both sides of (24), namely
min(a_E,max(beta,0)). This proves (8), including infinite beta and
negative beta. For bulk liminf/limsup, the same squeeze follows directly
from (6) and L, with the volume limit already taken.

For the uniform formulation (7a), write u=log(1/epsilon). If u>=0,
the lower bound follows from -log(E+epsilon)>=min(a_E ell^2,u)-log2.
If u<0, the count-trial lower bound suffices, since h_c=0. For the upper
bound, the inner maximum in (24) is at most
max(u,0)+2ell+log9216. The elementary stability inequality for the
minimum then gives h_c+r_E+2ell+log9216. Its error bounds depend on c
alone. Finally, when E<=epsilon<=1, the block term directly gives
gamma_N^(-1)<=9216/(epsilon c^2), while (2) gives
tau_N>=c^8/(2epsilon). These are exactly (8a).

## 8. What is complete, and what the scale does not resolve

The earlier fixed-exponent hierarchy left rates below every fixed power
outside its scope. The controlled cutoff now yields an all-rate finite
bound and the intrinsic-East/exchange crossover at leading log-squared
order, including the zero-exchange endpoint. Its finite condition
Nc^4>=4 explicitly controls a joint size-density limit.

The factor c^-8 and the established intrinsic-gap remainder disappear
after division by log^2(1/c). They need not disappear on finer scales.
This theorem therefore does not prove a universal multiplicative formula
gamma_N comparable to lambda_E(c)+epsilon c^2, locate subleading shifts
of the crossover, or optimize the required finite size. Earlier fixed-
exponent and finite c^4 bounds remain stronger where they apply. The
deterministic marker recursion, isolation and seed barrier now have a
separate compiled Lean development. The stochastic renewal, influence,
conditional-energy and all-rate analytic theorem here remain written
mathematics; the intrinsic-gap asymptotic is an imported literature result.

The companion exact checker verifies the certificate-count recurrence,
dyadic algebra, rational moment bounds, finite threshold conversion,
and constant arithmetic. Finite examples support these calculations;
the universal isolation, influence, energy and limiting arguments are
the proofs, rather than extrapolations from those examples.

Its successful exact run checks all 2082 birth input windows at cutoffs
one through three, every geometric certificate choice through sixteen
selected seeds, sixty rational geometric-moment cases through cutoff
256, and sixty-three dyadic density choices through c=2^(-64). The
fractional dyadic remainder and all universal rounding constants are
checked symbolically or by rational identities. No numerical fit to an
asymptotic exponent is used.
