# A buffered second-marker witness gives a finite c-cubed crossover

12 December 2026. Project direction: Willy Nilsson. Mathematical derivation,
proof and verification: ChatGPT. This is a written theorem for the stipulated
East-plus-excitation-exchange process, with exact supporting calculations.
It is not a complete Lean formalization or a mathematical-priority claim.

The marker pruning is the first two stages of the established East
gap-elimination construction of Chleboun, Faggionato and Martinelli,
[arXiv:1212.2399v2](https://arxiv.org/abs/1212.2399v2), Section 5.2.2,
equations (5.12)-(5.13) and Remark 5.6, after reversing the zero/one
convention. This continuation changes the counted interval window, not
the physical model. Its density-uniform finite estimates close the
volume-limit gap in the preceding second-marker calculation.

## 1. Finite theorem

Consider N physical bits with fixed excited left boundary eta_0=1,
facilitated birth rates c eta_(i-1), death rates (1-c) eta_(i-1), and
nearest-neighbor excitation exchanges of rate epsilon. Exchanges do not
include the fixed boundary and leave all baseline flip clocks unchanged.
Let gamma_N be the spectral gap and tau_N the equilibrium count-correlation
integral normalized by Var(K)=Nc(1-c), where K is the total count.

For every positive integer N and parameters

\[
0<c\le\frac14,\qquad Nc\ge8,\qquad\epsilon\ge0,
\]

the actual finite model satisfies

\[
\boxed{\tau_N\ge\frac1{3690c^5+990000\epsilon c^2},\qquad
\gamma_N\le3690c^5+990000\epsilon c^2.}
\tag{1}
\]

Consequently, when epsilon>=c^3,

\[
\boxed{\frac1{9216}\min(c,\epsilon c^2)
\le\gamma_N\le10^6\min(c,\epsilon c^2),}
\tag{2}
\]

\[
\boxed{10^{-6}\max\{c^{-1},(\epsilon c^2)^{-1}\}
\le\tau_N\le9216\max\{c^{-1},(\epsilon c^2)^{-1}\}.}
\tag{3}
\]

These are uniform finite-size statements and apply along every joint
sequence satisfying their conditions. No thermodynamic limit is taken
or assumed. The earlier finite c-squared theorem retains its less
restrictive condition Nc>=4 and smaller comparison constant 600.

The proof gives the explicit estimates

\[
-\operatorname{Cov}(K,F_N)\ge\frac{N}{3c},\qquad
\mathcal E_A(F_N)\le410Nc^2,\qquad
\mathcal E_B(F_N)\le\frac{110000N}{c},
\tag{4}
\]

where A is the facilitated part and B the unit-rate exchange part.

## 2. Buffered observable and the physical boundary

Retain the original marker convention a_1(0)=a_2(0)=1 and

\[
a_1(i)=\eta_i(1-\eta_{i-1}),\qquad
a_2(i)=a_1(i)[1-a_1(i-2)],
\]

with markers at negative positions zero. Instead of counting all intervals
from site 1, count only intervals contained in the window 5,...,N:

\[
F_N=\sum_{5\le u\le v\le N}
\mathbf1\{a_2(u)=\cdots=a_2(v)=0\}.
\tag{5}
\]

Set F_N=0 when N<5. In particular, F_N depends only on physical bits
eta_2,...,eta_N. The reservoir flip at site 1 changes it by exactly zero.
This is a property of the observable; no physical clock is removed.

If the retained marks in the counted window are j_1<...<j_k, append the
counting endpoints j_0=4 and j_(k+1)=N+1. Then

\[
F_N=\sum_{a=0}^k g(j_{a+1}-j_a),\qquad g(t)=t(t-1)/2.
\tag{6}
\]

The endpoint 4 is fixed for this counting formula even if physical site 4
changes. Neither endpoint is an added transition or a physical marker.

For estimates, couple the physical iid bits at positions 1,...,N to an
auxiliary two-sided iid Bernoulli(c) sequence xi. Outside the physical
interval give xi independent bits. In particular xi_0 is an auxiliary
random bit; the physical eta_0 remains fixed at one. The marker formulas
on sites 5,...,N involve only positions 2,...,N, so they agree exactly
under this coupling. Every actual interior flip i>=2 also has the same
facilitation bit as its auxiliary counterpart. The reservoir is already
irrelevant to F_N.

This coupling permits stationary gap variables to dominate clipped finite
distances without changing the boundary law. It also covers births at
i=2: their possible insertion at site 5 depends on physical bits 1,...,5.
The auxiliary removal at site 3 can depend on xi_0, but that removed
marker is outside the counted window and the endpoint at 4 stays fixed.

## 3. Exact stationary no-marker series

Write q=1-c, p=cq, d=1-2c, and let v_r be the probability of no retained
second marker on r consecutive sites of the iid two-sided sequence.
Set v_0=1. Ordinary cluster-start gaps have generating function

\[
G_D(z)=\frac{pz^2}{1-z+pz^2}.
\]

Deleting runs of ordinary gaps of length two gives retained gaps
S=2R+B, where P(R=j)=(1-p)p^j and B has the ordinary gap law conditioned
to exceed two, independently. Thus

\[
G_S(z)=\frac{pz^3-p^2z^4}{D(z)},\quad
D(z)=1-z+pz^3-p^2z^4,
\quad \mathbb ES=\frac1{p(1-p)}.
\tag{7}
\]

The stationary no-marker probability is
v_r=E[(S-r)_+]/E S. Summing this identity gives

\[
V(z):=\sum_{r\ge0}v_rz^r
=\frac{1-p(1-p)(z+z^2)+p^2z^3}{D(z)}.
\tag{8}
\]

All coefficients v_r depend on c only through p. Put
a_r=-d v_r/dp, and set a_0=0. Differentiating (8),

\[
\sum_{r\ge0}a_rz^r
=\frac{z(1-2p-p^2z^3)}{D(z)^2}.
\tag{9}
\]

Crucially, a_r>=0 throughout 0<c<=1/4. Here is an explicit coefficient
proof. Factor

\[
D(z)=(1-qz)(1-cz)(1-pz^2),\qquad
W(z)=D(z)^{-2}=\sum_{n\ge0}w_nz^n.
\]

All w_n are nonnegative. Removing one factor (1-qz)^(-1) leaves a power
series with nonnegative coefficients, so w_(n+3)>=q^3 w_n. Equation (9)
then gives, for r>=4,

\[
a_r=(1-2p)w_{r-1}-p^2w_{r-4}
\ge[(1-2p)q^3-p^2]w_{r-4}\ge0.
\]

Indeed q>=3/4, p<=3/16 imply
`(1-2p)q^3-p^2 >= 117/512 > 0`. The first three coefficients in (9)
are also nonnegative. This proves positivity for every interval length,
without relying on finite enumeration.

The factors in D have roots of modulus greater than one at every allowed
fixed c. Their power series and parameter derivatives are locally
absolutely convergent at z=1. Therefore their sums can be differentiated,
giving the exact identities

\[
A:=\sum_{r\ge1}a_r
=\frac1{p^2}-\frac2{(1-p)^2},
\]

\[
B:=\sum_{r\ge1}r a_r
=\frac2{p^3}-\frac3{p^2}-\frac{1+7p}{(1-p)^3}.
\tag{10}
\]

For reference,
`sum v_r=1/p-2+2p/(1-p)` for r>=1, and
`sum r v_r=6-7/(1-p)+4/(1-p)^2-3/p+1/p^2`.
Moreover,

\[
2A-pB=\frac{4p^3+14p^2-13p+3}{p(1-p)^3}>0,
\tag{11}
\]

because 3-13p>=9/16. Thus B<=2A/p.

## 4. Density-uniform finite covariance

Put m=N-4. Every interval in the buffered window has its stationary
no-marker probability exactly, so

\[
\mathbb EF_N=\sum_{r=1}^m(m-r+1)v_r.
\tag{12}
\]

Finite Bernoulli differentiation, with the full physical count K, gives

\[
\operatorname{Cov}(K,F_N)=p\,\frac{d}{dc}\mathbb EF_N.
\]

Since dp/dc=d and a_r>=0,

\[
\begin{aligned}
-\operatorname{Cov}(K,F_N)
&=pd\sum_{r=1}^m(m-r+1)a_r\\
&\ge pd[(m+1)A-B]\\
&\ge pdA[N-3-2/p].
\end{aligned}
\tag{13}
\]

In the extension to the infinite series, the omitted coefficient is zero
at r=m+1 and negative for every larger r. Its sign is why the estimate
is uniform without an unspecified boundary remainder.

When Nc>=8, Np>=6, 3p+2<=41/16, d/q>=2/3 and p/(1-p)<=3/13. Consequently

\[
\frac{-\operatorname{Cov}(K,F_N)}{N/c}
\ge\frac dq\left[1-\frac{2p^2}{(1-p)^2}\right]
\left[1-\frac{3p+2}{Np}\right]
\ge\frac23\frac{151}{169}\frac{55}{96}
=\frac{8305}{24336}>\frac13.
\tag{14}
\]

This proves the first estimate in (4), including the covariance sign.

## 5. Actual finite facilitated energy

The [preceding second-marker proof](CUTOFF_TWO_BULK_CROSSOVER.md) supplies
these elementary stationary
gap moments. Let U be positive geometric(q), let J count consecutive
ordinary distance-two gaps before a specified ordinary start, and let S
be a retained gap. U and J are independent, with P(J=j)=(1-p)p^j.
For c<=1/4,

\[
\mathbb E(U+2+2J)^2\le16,\quad
\mathbb E(U+3+2J)^2\le25,\quad
\mathbb ES^2\le5/c^2.
\tag{15}
\]

Conditional backward and forward variables in the following edits use
disjoint iid bits. The estimates are verified symbolically by the checker.

An interior enabled birth at i can change the second-marker set only by:

- removing the mark j=i+1, on pattern 1101 at i-2,...,i+1;
- inserting the mark j+2=i+3, on pattern 10101 at i-1,...,i+3.

Only edits in the counted window are performed. Remove before inserting
when both occur. In the triangular sum (6), each edit changes F_N by
plus or minus the product of its left and right gaps.

For the auxiliary stationary marker set, the removal's two gap lengths
have laws U+2+2J and S; for the insertion after possible removal, they
have laws U+3+2J and S. The two sides in each calculation are independent
under the local event. Restricting the marker set to the counted window
and placing fixed endpoints at 4,N+1 can only shorten these individual
gap lengths, in the same edit order. An omitted exterior edit does not
invalidate this statement: an exterior marker lies beyond the fixed
counting endpoint. Thus the product of the two clipped distances is at
most its corresponding stationary product, pointwise under the coupling.

The square of a possible sum of two edits is bounded by twice the sum of
their squared magnitudes. The pattern probabilities are c^3q and c^3q^2,
and the birth rate is c. A removal lying in the counted window has i>=4,
so all four of its pattern bits are physical iid bits. An insertion lying
in the window has i>=2 and all five of its pattern bits are physical iid
bits. The actual birth contribution at each site is therefore at most

\[
2c^4(16q+25q^2)\frac5{c^2}\le410c^2.
\tag{16}
\]

The reservoir contribution is zero. At i=N no relevant marker changes.
All remaining sites satisfy (16), including i=2 and those next to the
right endpoint. This proves E_A(F_N)<=410Nc^2.

## 6. Actual finite exchange energy

Count the reversible orientation 10->01 at physical bond (i,i+1), with
probability cq. The retained markers can change only in i,...,i+4.
In the auxiliary extension let R be the first unchanged retained mark
strictly after i+4. Independent disjoint 001 triples after that window
give

\[
R-i\le T=4+3G,\qquad
G\sim\operatorname{Geom}(cq^2),\qquad
\mathbb ET^2\le116/c^2.
\tag{17}
\]

For the finite witness replace R by min(R,N+1). The latter is a common
right boundary for every actual retained-marker edit and its distance
from i is still at most T. This remains true when N+1 lies inside the
five-site window; all edits in the counted interval still lie before it.

### Bonds with i>=5, without an initial retained mark

The preceding finite mark, or fixed endpoint 4, is unchanged. Its distance
back from i is at most D=U-1+2J in the auxiliary configuration, on the
indicated case. There are at most five edits. Each has left gap at most
D+4 and right gap at most T, so

\[
\mathbb E[\mathbf1_{\{a_2(i)=0\}}(\Delta F_N)^2\mid10]
\le25\,\mathbb E(U+3+2J)^2\mathbb ET^2
\le72500/c^2.
\tag{18}
\]

The case indicator is retained when using D's identity, then discarded
only in a nonnegative expectation. T depends on fresh future bits and is
independent of U,J and the conditioned source pair.

### Bonds with i>=5, with an initial retained mark

Move the source mark from i to i+1 first. The destination is necessarily
retained because the source's left neighbor is zero. Both positions lie
in the counted window, since i<=N-1. If L is the finite left gap and r
the old right mark or endpoint, this move changes the triangular sum by
`L-(r-i)+1`. The remaining at most three edits have left gap at most 3,
because i+1 remains present. Hence

\[
|\Delta F_N|\le L+10T+1.
\]

The clipped L is at most the backward stationary retained gap S. Given
a retained source and the pair 10, this preceding gap retains its S law:
the specified next bit conditions only the future occupied run. Therefore

\[
\mathbb E[\mathbf1_{\{a_2(i)=1\}}(\Delta F_N)^2\mid10]
\le3\,\mathbb ES^2+300\,\mathbb ET^2+3
<35000/c^2.
\tag{19}
\]

Combining (18)-(19) and multiplying by cq<=c bounds every such actual
bond by 110000/c.

### Bonds crossing or preceding the left counting endpoint

For i=1,2,3,4, every retained-marker edit within the counted window lies
between 5 and i+4<=8. Its left gap is at most 4, because the fixed
endpoint 4 remains present. Its right gap is at most T. Editing the
differing marker positions one at a time gives

\[
|\Delta F_N|\le20T,
\qquad cq\,\mathbb E[(\Delta F_N)^2\mid10]
\le46400/c<110000/c.
\tag{20}
\]

This includes the physical exchange of sites 1 and 2 even though F_N is
independent of eta_1: that exchange can change eta_2 and the marker at 5.
There is no physical exchange of the fixed boundary. All N-1 actual
bonds are now covered, proving E_B(F_N)<=110000N/c. Counting one
orientation already accounts for the one-half factor in the symmetric
Dirichlet form.

## 7. Variational conclusion and matching finite orders

For 0<c<1 the finite East chain is irreducible even at epsilon=0: fill
ones from left to right, then remove desired zeros from right to left.
Every required transition has positive rate. The negative covariance in
(14) makes the buffered witness nonconstant, so its energy is positive.
The finite centered Poisson variational inequality therefore gives

\[
\tau_N\ge
\frac{\operatorname{Cov}(K,F_N)^2}
{Nc q\,[\mathcal E_A(F_N)+\epsilon\mathcal E_B(F_N)]}
\ge\frac1{3690q c^5+990000q\epsilon c^2}
\ge\frac1{3690c^5+990000\epsilon c^2}.
\tag{21}
\]

Since tau_N<=1/gamma_N, the gap bound (1) follows. If epsilon>=c^3,
the denominator in (21) is at most 993690 epsilon c^2, which is less
than 10^6 epsilon c^2.

The actual count trial gives

\[
\tau_N\ge\frac{N}{1+(N-1)c}\ge\frac8{9c}
\quad\text{when }Nc\ge8.
\]

The preceding all-size block theorem gives
`gamma_N>=min(c/288,epsilon*c^2/9216)` at every positive rate for
0<c<=1/2. Taking the maximum of the two IAT lower bounds and the
corresponding minimum of gap upper bounds proves (2)-(3). No singular
averaging limit is used.

## 8. Verification and scope

The companion verifier checks the rational stationary no-marker generating
function against an independent eight-state word automaton; its parameter
derivative, the summed covariance identities and all constants; the actual
finite birth and exchange geometry, including the reservoir and bonds
1,...,4; and finite exact expectations, covariances and energies. Longer
finite covariance cases are evaluated by exact rational recurrence.

The completed exact run checks 364,544 enabled births, including 45,055
reservoir births whose witness increments vanish. It verifies 62,978
removal edits, 31,489 insertion edits and 12,930 simultaneous edits.
It also checks 319,489 oriented exchanges. For the nonempty counted
windows, these include 90,080 exchanges at bonds 1,...,4, 143,370
without an initial retained mark, and 86,022 with one. The remaining
17 exchanges occur when N<5 and the counted window is empty.

There are 56 exact finite cases at four rational densities, using every
size 1 through 12 plus 14 and 16. Twelve further covariance cases meet
Nc>=8 and extend through 768 sites. A separate exact paired-word dynamic
program computes all actual transition energies at N=32,c=1/4, using at
most 268 joint word/run states. It is cross-checked against the direct
configuration enumeration at N=6,8. Three resulting actual witness
variational quotients, at epsilon=c^3,c^2,1, satisfy the finite theorem.
These are witness quotients; no full-generator Poisson solve is claimed.

The argument remains a written proof. Its coefficient positivity,
conditional gap identities and pointwise clipping justification are
mathematical proof obligations, not conclusions inferred from sampled
cases. Higher pruning levels and matching bounds below epsilon=c^3
are not settled by this result. The finite threshold and constants here
are explicit and conservative; no optimality claim is made for them.
