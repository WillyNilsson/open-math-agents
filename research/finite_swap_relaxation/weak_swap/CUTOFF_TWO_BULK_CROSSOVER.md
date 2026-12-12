# A second protected-anchor witness and the bulk c-cubed swap threshold

12 December 2026. Project direction: Willy Nilsson. Mathematical derivation,
proof and verification: ChatGPT. This is a separate written theorem; the
finite c-squared theorem is unchanged. Priority and external review are
unestablished, and this result is not claimed to be formalized in Lean.

The marker pruning is the first two stages of the established East
gap-elimination construction of Chleboun, Faggionato and Martinelli,
[arXiv:1212.2399v2](https://arxiv.org/abs/1212.2399v2), Section 5.2.2,
equations (5.12)-(5.13) and Remark 5.6, after reversing the zero/one
convention. This note calculates an interval witness and its energies for
the additional excitation-exchange generator. See the
[literature comparison](../LITERATURE_SCOPE_2026-12-12.md) for the limits
of the novelty check.

## 1. Statement and scope

Use the same East-plus-adjacent-excitation-swaps model, with the original
flip clocks unchanged. Write q=1-c, p=cq, d=1-2c, and let gamma_N and
tau_N denote the full gap and normalized count correlation integral.

For every fixed 0<c<=1/4 and epsilon>=0, the witness constructed below gives

\[
\boxed{\liminf_{N\to\infty}\tau_N\ge
\frac1{1640c^5+440000\epsilon c^2},\qquad
\limsup_{N\to\infty}\gamma_N\le1640c^5+440000\epsilon c^2.}
\tag{1}
\]

Consequently, combining this with the preceding all-size block comparison,
for every fixed 0<c<=1/4 and **epsilon>=c^3**,

\[
\boxed{\frac1{9216}\min(c,\epsilon c^2)
\le\liminf_N\gamma_N\le\limsup_N\gamma_N
\le500000\min(c,\epsilon c^2),}
\tag{2}
\]

\[
\boxed{\frac1{500000}\max\{c^{-1},(\epsilon c^2)^{-1}\}
\le\liminf_N\tau_N\le\limsup_N\tau_N
\le9216\max\{c^{-1},(\epsilon c^2)^{-1}\}.}
\tag{3}
\]

No existence of a thermodynamic limit is assumed. The estimates take volume
to infinity at each fixed density and rate. They do not assert the finite
threshold Nc>=4 in the additional region c^3<=epsilon<c^2. The large
universal constants come from deliberately coarse but explicit swap bounds.

## 2. Definition and renewal structure

On the doubly infinite independent Bernoulli(c) sequence, let

\[
a_1(i)=\eta_i(1-\eta_{i-1}),\qquad
a_2(i)=a_1(i)[1-a_1(i-2)].
\tag{4}
\]

Thus a_2 removes every ordinary cluster start whose predecessor is exactly
two sites away. It retains the first mark of a run of distance-two gaps.
Distinct surviving marks have separation at least three. In a finite chain,
use eta_0=1, a_1(0)=a_2(0)=1, and no marks at negative sites; the physical
mark a_1(1) is zero, as before. Define F_N^(2) to count intervals in
1,...,N without a_2 marks, equivalently the triangular gap sum with endpoints
0 and N+1. The endpoint N+1 is only a counting device.

Ordinary cluster starts form a renewal process. Their independent gap is
D=U+W, where U is positive geometric(q) and W is positive geometric(c),
independently. Therefore

\[
\mathbb P(D=2)=p,\quad
G_D(z)=\frac{pz^2}{1-z+pz^2},\quad
\mathbb E D=\frac1p,\quad
\mathbb E D^2=\frac{2-3p}{p^2}.
\]

Between consecutive retained a_2 marks there are R discarded distance-two
gaps and a terminal gap B>2. Here
`P(R=r)=(1-p)p^r`, B has law D conditioned on D>2, and R,B are independent.
The retained gap S=2R+B consequently satisfies

\[
G_S(z)=\frac{G_D(z)-pz^2}{1-pz^2},\qquad
\mathbb E S=\frac1{p(1-p)},
\]

\[
\mathbb E S^2=
\frac{2-3p}{p^2(1-p)}+\frac4{(1-p)^2}.
\tag{5}
\]

The retention rule depends on the preceding ordinary gap, so the future
ordinary gaps at a retained mark remain independent with the original law.
This verifies the renewal assertion for retained marks. The backward gap
at a retained mark has the same S law; it is the terminal B plus a geometric
number of preceding distance-two gaps. Conditioning the current occupied
run on its future bits does not change this preceding-gap law.

## 3. Exact covariance density

The intensity of retained marks is p(1-p)=1/E S. A gap of length S contains
S(S-1)/2 unmarked intervals. Counting those intervals by their preceding
retained mark gives the stationary mean interval count per site,

\[
f(c)=\frac{\mathbb E[S(S-1)]}{2\mathbb E S}
=\frac1p-2+\frac{2p}{1-p}.
\tag{6}
\]

This can equivalently be obtained by summing the probabilities of no
retained mark on an interval of each possible length. The finite boundary
and differentiation justification is given in Section 7. It gives

\[
\frac{\operatorname{Cov}(K,F_N^{(2)})}{N}
\longrightarrow p f'(c)
=-\frac d p+\frac{2pd}{(1-p)^2}.
\tag{7}
\]

For c<=1/4, one has d/q>=2/3, p<=3/16, and 1-p>=13/16. Hence

\[
\left|pf'(c)\right|
=\frac{d}{cq}\left[1-\frac{2p^2}{(1-p)^2}\right]
\ge\frac1c\frac23\frac{151}{169}
>\frac1{2c}.
\tag{8}
\]

The covariance is negative and nonzero throughout this density range.

## 4. Gap moments needed for actual energy estimates

Let J be the number of consecutive ordinary distance-two gaps immediately
preceding a given ordinary cluster start. Then

\[
\mathbb P(J=j)=(1-p)p^j,\qquad
\mathbb E J=\frac p{1-p},\quad
\mathbb E J^2=\frac{p(1+p)}{(1-p)^2}.
\]

Walking backward from an occupied site, its occupied-run length U is
positive geometric(q). The ordinary gaps preceding that run are independent
of U, so J is independent of U. For a retained mark's future gap S, the bits
strictly to its right are independent of these backward variables.

For c<=1/4, direct moment evaluation gives

\[
\mathbb E(U+2+2J)^2\le16,\qquad
\mathbb E(U+3+2J)^2\le25,\qquad
\mathbb E S^2\le\frac5{c^2}.
\tag{9}
\]

For the first two bounds, each positive moment term increases with c on
this interval; substitute q=3/4, p=3/16 into
`E U^2+a^2+4E J^2+2a E U+4E U E J+4a E J`, for a=2,3.
For the last bound, (5) gives
`c^2 E S^2<=512/117+64/169<5`.

We also need a right gap bound independent of the left bits. Past any fixed
five-site window, partition the future bits into disjoint triples. A triple
001 guarantees an a_2 mark at its last site, regardless of earlier bits.
Its probability is r=cq^2>=9c/16. If G is positive geometric(r), the first
retained mark strictly after the window is at distance at most
`T=4+3G` from the window's initial site. Thus

\[
\mathbb E T^2\le32+36/r^2
\le\frac{116}{c^2}.
\tag{10}
\]

The auxiliary G uses only future triple bits and is independent of the
backward occupied run and the preceding chain of distance-two gaps.

## 5. Bulk East energy: the two actual pivotal mechanisms

Consider an enabled birth at i, with eta_(i-1)=1 and eta_i=0. If eta_(i+1)=0,
no ordinary cluster start changes. Otherwise the ordinary mark at j=i+1
is removed. Equation (4) shows that the only possible retained-marker edits
are:

- Removal of the a_2 mark at j=i+1, occurring when eta_(i-2)=1 as well.
  The local pattern is 1101, of probability c^3q.
- Addition of an a_2 mark at j+2=i+3, occurring when eta_(i+2)=0 and
  eta_(i+3)=1. The local pattern is 10101, of probability c^3q^2.

Both edits can occur together. Perform the removal first and then the
insertion. For a triangular-gap witness, removing a mark with adjacent
gaps L,R changes F by LR; inserting a mark changes it by -LR. Therefore
the square of the total change is at most twice the square of each edit,
summed. This step controls the actual witness increment, not merely the
probability of a local pattern.

On the removal event, the occupied run ending at i-1 has length 1+U.
The distance back to its last retained mark is extended by 2J. Hence the
removed mark's left gap is exactly U+2+2J, and its right gap has law S.
These sides are independent under the stated local event. Its birth-rate
weighted squared edit is
`c^4 q E(U+2+2J)^2 E S^2`.

On the insertion event, after the possible removal at j, the preceding
retained mark comes from the occupied run ending at i-1. Its distance to
the newly inserted mark i+3 is U+3+2J, where U now includes the occupied
site i-1. The gap to the next retained mark again has law S, independently.
The squared edit has rate-weighted expectation
`c^4 q^2 E(U+3+2J)^2 E S^2`.

Using (9) and the two-edit square inequality, the bulk East energy per site
is bounded by

\[
\boxed{e_A^{(2)}(c)
\le2c^4(q\,16+q^2\,25)\frac5{c^2}
\le410c^2.}
\tag{11}
\]

## 6. Bulk swap energy: control of the long gaps

Consider the orientation 10->01 at sites i,i+1. Its probability is cq.
The ordinary markers can change only at i,i+1,i+2. Consequently the retained
markers can change only in the five-site window i,...,i+4.
Let R be the first unchanged retained marker after i+4. Its distance
R-i is bounded by the independent T in (10).

### Case A: the original site i is not a retained marker

Let l<i be the last retained marker on its left. This marker is unchanged
by the exchange. Conditional on the source bit eta_i=1, the backward
occupied run U and preceding short-gap chain J have the laws above, and

\[
D=i-l=U-1+2J.
\]

This identity is used with the case indicator; discarding that indicator
only increases a nonnegative expectation. Transform the old retained-marker
set into the new one by editing its differing positions in i,...,i+4,
at most five edits. At every such edit, the nearest left marker lies at or
to the right of l, and the nearest right marker lies at or to the left of R. Each
absolute gap-product change is therefore at most (D+4)(R-i). Thus

\[
|\Delta F|\le5(D+4)(R-i),\qquad
\mathbb E[\mathbf1_A(\Delta F)^2\mid10]
\le25\cdot25\cdot116/c^2=72500/c^2.
\tag{12}
\]

The expectation factors because T uses future bits beyond i+4 while U,J
use only bits at or left of i. Conditioning eta_(i+1)=0 does not change
either collection. This is the step that prevents an unjustified
two-long-gap estimate.

### Case B: the original site i is a retained marker

Then eta_(i-1)=0, so the new mark at i+1 is necessarily retained after the
swap: its ordinary predecessor at i-1 is absent. First move the mark from
i to i+1, then edit the remaining differing markers at i+2,i+3,i+4.

If L is the original left gap at i, the initial move changes the triangular
sum by `L-(r-i)+1`, where r is its original next marker. Since r<=R, its
absolute value is at most L+(R-i)+1. Every subsequent edit has left gap
at most three because the common marker i+1 stays present, and right gap
at most R-i. There are at most three such edits. Therefore

\[
|\Delta F|\le L+10(R-i)+1.
\]

Conditional on a retained mark at i, L has the backward retained-gap law S.
Conditioning the next bit eta_(i+1)=0 affects only its future occupied run,
so this preceding-gap law is unchanged. Dropping the case probability gives

\[
\mathbb E[\mathbf1_B(\Delta F)^2\mid10]
\le3\,\frac5{c^2}+300\,\frac{116}{c^2}+3
<35000/c^2.
\tag{13}
\]

Combining (12)-(13), and multiplying by cq<=c, gives the unit-rate bulk
exchange energy bound

\[
\boxed{e_B^{(2)}(c)\le110000/c.}
\tag{14}
\]

Only one reversible exchange orientation has been counted; no extra factor
two is required. The actual equilibrium Dirichlet form uses the usual
one-half factor when both orientations are summed.

## 7. Finite boundaries and covariance differentiation

These bulk calculations transfer to the finite-chain witness at each fixed
0<c<1. The local formula for a_2 matches the stationary infinite formula
away from the first three sites. An independent triple 001 inside the chain
forces a retained mark. Hence an interval of length r without a retained
mark has probability at most a fixed multiple of
`(1-cq^2)^(floor((r-3)/3))`. The same bound holds after conditioning a fixed
local pattern, up to its positive probability factor. These bounds are
uniform in N and location at fixed c, including truncated boundary gaps.

All gap moments are therefore uniformly finite, including degree eight.
A local witness jump is a sum of finitely many products of two gap lengths,
so its squared jump has degree at most four. Couple finite and infinite
configurations with the same interior bits. Away from the physical ends,
the jump agrees whenever the required retained marks are reached before
the boundary. The probability of failure decays geometrically in that
distance. The eighth-moment bound and Cauchy-Schwarz make the expected
squared-jump discrepancy vanish. Exceptional reservoir and end events have
bounded energy at fixed c and do not affect energy divided by N. Cesaro
averaging gives

\[
\limsup_N\frac{\mathcal E_A(F_N^{(2)})}{N}\le410c^2,
\qquad
\limsup_N\frac{\mathcal E_B(F_N^{(2)})}{N}\le110000/c.
\tag{15}
\]

For the covariance, let v_r(c) be the stationary probability that a length-r
interval has no a_2 mark. It depends on at most r+3 Bernoulli bits. Its first
derivative has absolute value at most `(r+3)/min(c,q)` times v_r. On a small
compact neighborhood of each fixed c, the triple bound gives a common
geometric domination for v_r and its derivative. Thus both sums can be
differentiated termwise. Finite intervals touching the first three sites
contribute O_c(1), including their derivatives, and the remaining intervals
have the stationary probabilities v_r. Dividing the finite mean and its
derivative by N proves (6)-(7). No density-uniform boundary error or joint
finite-size threshold is inferred in this argument.

## 8. Variational conclusion

Apply the quotient below for sufficiently large N. The witness is constant
at N=1,2 under the chosen boundary convention. For all sufficiently large
N, the nonzero covariance-density limit in (7)-(8) makes it nonconstant;
finite irreducibility then makes its Dirichlet energy strictly positive.
Thus the limiting argument uses no zero-energy denominator.

The finite reversible inequality is

\[
\tau_N\ge
\frac{\operatorname{Cov}(K,F_N^{(2)})^2}
{Nc q\,\mathcal E_{A+\epsilon B}(F_N^{(2)})}.
\]

Equations (8) and (15) give

\[
\liminf_N\tau_N\ge
\frac1{4c^3q(410c^2+110000\epsilon/c)}
\ge\frac1{1640c^5+440000\epsilon c^2}.
\]

The reciprocal bounds the gap limsup. For epsilon>=c^3 the last denominator
is at most 441640 epsilon c^2, which is below the stated rounded constant
500000 epsilon c^2. The actual count-observable bound
`tau_N>=N/[1+(N-1)c]` gives liminf tau_N>=1/c and limsup gamma_N<=c.
Combining these with the previous all-size block comparison proves (2)-(3).

The finite East chain is irreducible for 0<c<1 even at epsilon=0, by filling
ones left-to-right and removing desired zeros right-to-left. Thus the finite
centered Poisson variational formula used here is valid throughout the
stated parameter range.

## 9. Verification boundary

The companion checker `verify_cutoff_two_bulk.py` verifies the renewal
generating-function moments, the exact covariance expression, the uniform
moment inequalities and constants, and the actual local retained-marker
edits and geometric bounds on finite configurations. A separate eight-state
word automaton computes the interval survival sum directly from the local
formula (4) and independently reproduces (6).

The completed exact run, recorded in `cutoff_two_bulk_results.json`, checks
8,704 enabled births, including 2,176 removal edits, 1,088 insertion edits
and 544 simultaneous double edits. It also checks 4,408 exchanges without
an initial retained mark and 2,920 exchanges with one. All symbolic and
configuration checks pass. These are exact arithmetic and combinatorial
checks, rather than sampled configurations or floating-point comparisons.

The complete result still relies on the written renewal,
conditional-independence and fixed-density boundary arguments.
It is not a conclusion based only on rare-event counts, a numerical fit,
or a fully formalized Lean theorem. The previously proved finite-size
c-squared theorem remains the uniform joint-parameter result; this new
c-cubed extension is a bulk liminf/limsup result.
