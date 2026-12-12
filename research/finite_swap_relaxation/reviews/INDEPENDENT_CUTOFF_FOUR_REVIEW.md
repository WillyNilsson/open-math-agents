# Independent semantic review of the fourth-level bulk witness

12 December 2026. A separate internal ChatGPT mathematical review, with
project direction by Willy Nilsson. This is an AI-assisted written-proof
review, not external peer review, a priority claim, or a Lean certificate.

Reviewed proof: `CUTOFF_FOUR_BULK_CROSSOVER.md`, SHA-256
`2a0f782661b44dfc44d45b57e65979f7666d502c55e891ee1e439d37fdd06fbd`.

Reviewed checker: `verify_cutoff_four_bulk.py`, SHA-256
`511e3507980d52d402cf0f1140b3ea01ce4dfeaa0227526dc52c4927b82c5245`.

Recorded results: `cutoff_four_bulk_results.json`, SHA-256
`ec3b98e3a7731b316757f5265a4e0f1cbcfb151094ecb6e8d90b8a7e1a33ffc1`.

## Verdict and scope

**Semantic review: PASS.** The stated birth and exchange energy-density
bounds, covariance-density bound, fixed-density boundary passage and
variational conclusion follow from the supplied argument and its finite
Boolean certificate. In particular, the outside-anchor construction
preserves the full pivotal-event power of c; it does not divide by a rare
event when estimating the conditional gap moments.

The result is a computer-assisted written bulk theorem at every fixed
0<c<=1/4 and epsilon>=0. It gives matching bulk orders for epsilon>=c^4.
It does not supply a uniform finite-size threshold for c^4<=epsilon<c^3,
prove existence of thermodynamic limits, or formalize the result in Lean.
The opposite comparison bounds continue to use the previously written
all-size block theorem. I checked the algebra combining that stated
theorem with the new witness, without re-auditing the block construction
in this review.

I identified one nonblocking boundary-coupling precision issue. A finite
and stationary marker need not agree in the first ten physical sites.
The author clarified Section 7 so that the common left anchor must lie
beyond that boundary-affected strip. The reviewed hash above includes the
correction. It changes no exponent, estimate or constant.

## 1. Renewal construction and covariance

At level s, the preceding level's marks have minimum separation s.
The new rule therefore removes exactly marks whose incoming gap equals
s. Retained marks are those with incoming gap greater than s. The
successive previous-level gaps are iid, so stopping at the first next
gap greater than s gives

\[
D_s=sJ+B,\qquad
\Pr(J=j)=(1-r_s)r_s^j,\qquad
B\sim(D_{s-1}\mid D_{s-1}>s).
\]

The count J and terminal B are independent. The same description holds
for the backward gap at a specified retained point: its current incoming
long gap is independent of the preceding geometric run of short gaps.
There is no length bias under this retained-point conditioning.

The generating-function recursion and first two moments in the proof
follow from this stopped iid sequence. I independently checked the
specific coefficients

\[
r_1=c,\quad r_2=p,\quad r_3=p,\quad r_4=p(1-p)
\]

and the resulting interval-witness mean

\[
f_4(c)=\frac1p-2+\frac{5p}{1-p}
+\frac{4p(1-p)}{1-p+p^2}.
\]

The separate fourteen-state word automaton computes this mean directly
from the local Boolean marker rule. I reran that symbolic calculation
and the rational renewal identities successfully.

The covariance derivative is

\[
-pf_4'(c)=\frac{1-2c}{p}
\left[1-\frac{5p^2}{(1-p)^2}
-\frac{4p^2(1-2p)}{(1-p+p^2)^2}\right].
\]

The second subtracted term is bounded by 4p^2/(1-p)^2 because
1-2p<=1 and 1-p+p^2>=1-p. Thus the bracket is at least
`1-9(3/13)^2=88/169`. Multiplying by `(1-2c)/(1-c)>=2/3`
gives `-pf_4'(c)>=176/(507c)>1/(3c)`.

The bound r_s<=c is valid: conditioning a retained point at zero concerns
only nonpositive bits, while a next mark at s requires the independent
positive-site bit eta_s=1. The moment recursion then gives

\[
\mathbb ED_s\le\frac1{cq^s},\qquad
\frac{\mathbb ED_s^2}{\mathbb ED_s}
\le\frac2c+\frac{2cR_s}{q}.
\]

At s=4 this yields `E D_4^2<=2816/(243c^2)<12/c^2`, including the
backward retained gap used in the exchange calculation.

## 2. Scope of the exhaustive pivotal certificate

The radius R_4=10 follows by adding the successive causal dependencies
1,2,3,4. A birth at i can therefore affect only level-four marks in
i,...,i+10. Its enabled source fixes eta_(i-1)=1 and eta_i=0. The
21-site input window leaves nineteen independent free bits, and the
checker visits all 2^19 choices using a Gray-code traversal.

The alternate truth-table calculation evaluates the recursive Boolean
definition position by position on each complete eleven-bit dependency
word. The comparison covers every affected marker position. Bits outside
the enumerated input window cannot affect the marker difference, by the
proved radius bound. Thus this is a complete finite certificate for the
local pivotal predicate, not a random sample of full configurations.

The histogram-to-probability conversion is correct:

\[
\Pr(\text{enabled source and a mark change})
=cq\sum_k n_kc^kq^{19-k}=c^4q\,\beta(c).
\]

The Bernstein coefficients are those of beta(x/4), on x in [0,1].
Their membership in [0,7] proves beta(c)<=7 throughout c<=1/4.
The enabled birth leaves its source absent at level one, so only the
ten positions i+1,...,i+10 can change. Each old or new marker set has
separation at least five and has at most two marks there. Hence the
four-edit bound is also supported by an arbitrary-size geometric argument.

I inspected the complete enumeration logic and its retained results;
I did not repeat the unchanged 524288-window enumeration in this review.
The main integrated reproducibility run should retain its actual output.

The warning about the failed minimal-pattern union bound is sound.
I independently checked the supplied excitation pattern
`[-6,-3,-2,-1,+1]`: it is pivotal, while none of its four-excitation
subpatterns containing the facilitator is pivotal. An inclusion argument
using only minimal pivotal patterns would therefore be invalid.

## 3. Birth anchors preserve the rare-event factor

A word of four zeros followed by the first subsequent occupied site
guarantees a retained fourth-level mark at that occupied site. Each
possible suppressing predecessor has an initially zero bit, so the
claim is independent of earlier history.

For an enabled birth, the unchanged facilitating excitation at i-1
ensures that the first occupied site following a successful all-zero
block to the left occurs before the birth. That mark is common to the
old and new configurations. The scan uses only blocks strictly before
i-10, giving H~Geom(q^4). The right 00001 scan uses blocks strictly
after i+10 and gives G~Geom(cq^4). Both scans are independent of every
bit in the pivotal input window and of each other.

The actual left anchor can depend on intermediate bits, but its distance
bound U=20+4H depends only on the outside scan. This distinction is
sufficient: the bound's moments, rather than the anchor location itself,
factor from the pivotal event. Similarly the right bound is V=10+5G.
Every intermediate insertion/removal stays between the unchanged anchors,
so `|Delta F|<=4UV` for the actual gap-sum change.

Consequently

\[
\mathbb E[\mathbf1_{\mathrm{pivotal}}(\Delta F)^2]
\le16\,\Pr(\mathrm{pivotal})\mathbb EU^2\mathbb EV^2.
\]

There is no conditional-probability denominator to weaken the c^4 event
probability. The further physical birth-rate factor c is retained.
The bounds E U^2<1200 and E V^2<600/c^2 therefore give
`e_A<=80640000c^3<=81000000c^3` with the correct one-orientation
Dirichlet convention.

## 4. Exchange anchors and the permanent destination mark

The exchange affects marks only in i,...,i+11. The right outside scan
gives the unchanged right-anchor bound T=11+5G, with
`c^2 E T^2<600`.

In Case A the source is not retained. The first excitation following a
successful left all-zero block occurs at or before i. It cannot equal
i, since then i itself would be retained. Thus it is a common anchor
strictly before the edit window. Every edit has left gap at most
21+4H and right gap at most T. The case indicator is kept until this
pointwise assertion is established and is then discarded only in a
nonnegative expectation. The outside scans remain independent of the
conditioned source pair 10. This yields `108000000/c^2` before
multiplication by cq.

In Case B the source is retained. The destination survives every pruning
level after the exchange. For level one the vacated source bit gives
this directly. For level s>=2, the possible predecessor i+1-s lies
strictly before the changed sites. It was absent at level s-1 because
the old source was a level-(s-1) mark and the minimum separation there
is s, while its distance is s-1. Causality keeps that predecessor
unchanged. This completes the induction for the retained destination.

Moving the source mark one step first gives the exact triangular-sum
increment `L-(r_0-i)+1`. The destination then remains present during
every remaining edit. At most ten such edits have left gap at most ten,
which proves `|Delta F|<=L+101T+1`.

Given a retained source, its preceding gap has law D_4. Conditioning
the next bit to be zero affects only the future and leaves that
backward gap law unchanged. The square bound uses three separate
nonnegative terms, so independence of L and T is not needed. It gives
`[3*12+3*101^2*600+3/16]/c^2`. The last term uses c^2<=1/16.
Adding the two exchange cases and multiplying by cq<=c yields
`e_B<=130000000/c`. There is no missing factor of two: only the
10->01 reversible orientation is counted.

## 5. Fixed-density passage to the finite physical model

The clarified coupling condition requires the left common anchor to lie
beyond the first ten boundary-affected physical sites and the right
common anchor to lie before N+1. On that event the actual finite and
stationary local marker changes agree exactly. Independent 00001 blocks
give geometric tails for failing to find these anchors, at each fixed c.
The additional fixed-width boundary strip changes only the constants.

Uniform eighth moments suffice: a jump is a finite sum of gap products,
its square has degree at most four, and the square of a squared-jump
discrepancy has degree at most eight. Cauchy-Schwarz then bounds the
expected discrepancy by a fixed-c constant times the square root of the
failure probability. The finitely many reservoir and end events have
bounded fixed-c energies. Cesaro averaging proves the stated energy-density
limsup estimates.

For covariance, differentiating an event involving at most r+10 iid bits
gives the score bound `(r+10)v_r/min(c,q)`. The forced 00001 blocks provide
a common geometric majorant on a compact neighborhood of each fixed c.
The interval probabilities and their first derivatives are summable.
Only at most ten intervals of each length encounter the exceptional left
convention, and their probability and derivative corrections sum to
O_c(1). The ordinary length truncation is controlled by the same tails.
This justifies both the mean-density limit and its differentiation.

All of these constants may depend on c in the boundary passage. The
argument correctly claims no new uniform finite-size threshold.

## 6. Final constants and remaining verification boundary

The covariance-density magnitude is at least 1/(3c). With Var(K)=Ncq,
the variational denominator becomes

\[
9qc^3(81000000c^3+130000000\epsilon/c)
\le729000000c^6+1170000000\epsilon c^2.
\]

For epsilon>=c^4, this is at most
`1899000000 epsilon c^2 < 2000000000 epsilon c^2`.
The actual count trial supplies the additional bulk 1/c scale, and the
prior all-size block theorem supplies the matching opposite comparison.
The finite witness can be constant at small N; the proof properly applies
the quotient only for sufficiently large N, where the nonzero covariance
density and finite irreducibility ensure positive energy.

I independently reran the symbolic renewal/automaton calculation and the
rational constant checks successfully. The written conditional-anchor
arguments above are necessary even with those successful checks. The
computer-assisted proof remains distinct from a Lean theorem and from
an external novelty or scientific-acceptance assessment.
