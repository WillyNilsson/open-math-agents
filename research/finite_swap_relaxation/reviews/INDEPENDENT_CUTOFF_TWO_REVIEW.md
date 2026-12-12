# Independent semantic review of the cutoff-two bulk witness

12 December 2026. A separate internal ChatGPT mathematical review, with
project direction by Willy Nilsson. This note records a written-proof
review, not external peer review, a priority claim, or a Lean certificate.

Reviewed proof: `weak_extension/CUTOFF_TWO_BULK_CROSSOVER.md`, SHA-256
`d62b175e600d0568cb29d0c5f1a60bbe30c8891ea92a93578b077ed74f1d1db9`.
I also read the preceding exploratory note and inspected the companion
checker to distinguish its finite and symbolic checks from the written
probabilistic arguments. I did not rerun that checker for this review.

## Verdict and scope

**Semantic review: PASS.** I found no defect in the retained-gap law,
conditional gap estimates, overlapping birth edits, exchange decomposition,
or fixed-density boundary/differentiation passage. These obligations
support the stated bulk witness estimate

\[
 \liminf_{N\to\infty}\tau_N\ge
 \frac1{1640c^5+440000\epsilon c^2},\qquad
 \limsup_{N\to\infty}\gamma_N\le1640c^5+440000\epsilon c^2,
\]

at each fixed `0<c<=1/4` and `epsilon>=0`. The statement is a bulk
liminf/limsup result. This proof does not give a density-uniform finite
threshold in the additional region `c^3<=epsilon<c^2`, and it leaves the
settled finite c-squared theorem unchanged.

The matching opposite inequalities depend on the previously written block
comparison. This review checks the new witness argument and the algebra
combining it with that stated comparison; it does not re-audit the block
comparison or assert existence of thermodynamic limits.

## Retained renewal gaps and conditioning

Write `q=1-c`, `p=cq`, and `d=1-2c`. Ordinary cluster starts have iid gaps
`D=Geom(q)+Geom(c)`, with positive geometric variables. The second marker
rule retains an ordinary start exactly when its incoming ordinary gap is
greater than 2. A run of incoming gaps equal to 2 consequently leaves its
first start and deletes the following starts.

Starting at a retained mark, stop at the first subsequent ordinary gap
greater than 2. The preceding short gaps are all 2. Therefore

\[
 S=2R+B,\quad
 \Pr(R=r)=(1-p)p^r,\quad
 B\sim(D\mid D>2),
\]

with independent R and B. This also proves independence of successive
retained gaps by regeneration of the iid ordinary-gap sequence.

The backward gap at a specified retained mark has this same law. In the
ordinary-start Palm description, its current incoming gap is conditioned
to exceed 2; the earlier consecutive short gaps are independent of it and
have the geometric count R. This is observation at a specified retained
mark, so no extra length bias enters. Conditioning the current occupied
run on bits to the right of that mark leaves these preceding gaps
unchanged.

Likewise, when scanning backward from a specified occupied site, the
backward occupied-run length U is positive geometric(q). At the resulting
ordinary start, the earlier bits regenerate the ordinary-gap sequence.
The number J of preceding consecutive gaps equal to 2 is consequently
independent of U and has the displayed geometric law. This supplies the
independence used in the left-distance moment estimates.

The generating function and moments in the proof are consistent:

\[
 G_S(z)=\frac{G_D(z)-pz^2}{1-pz^2},\quad
 \mathbb ES=\frac1{p(1-p)},\quad
 \mathbb ES^2=\frac{2-3p}{p^2(1-p)}+\frac4{(1-p)^2}.
\]

Intensity times expected triangular gap reward gives
`f(c)=1/p-2+2p/(1-p)`. Differentiating gives
`p f'(c)=-d/p+2pd/(1-p)^2`. The stated lower bound on its absolute
value follows from `d/q>=2/3` and `p/(1-p)<=3/13`:
`(2/3)(151/169)>1/2`.

## Birth edits and their conditional gaps

An enabled birth changes ordinary starts only by removing the start at
j=i+1, and only when the bit there is occupied. Consequently the second
marker can change only at j and j+2. The two exact events are:

| Edit | Conditioned pattern | Actual left gap used in that edit | Right gap |
|---|---|---|---|
| Remove j | 1101 on i-2 through i+1 | U+2+2J, with U scanning from the specified occupied site i-2 | S |
| Insert j+2, after the possible removal | 10101 on i-1 through i+3 | U+3+2J, with U scanning from the specified occupied site i-1 | S |

The first left formula includes the two specified adjacent occupied sites.
The second also applies when the removal event fails: the ordinary start
at j was then already discarded, and the preceding retained mark is still
found by the same U,J scan. If both events occur, performing removal
before insertion makes the second formula correct for the intermediate
marker set.

For the removal event, no future bits after j are conditioned, so its
right gap has the unconditional retained-gap law S. For the insertion
event, the future after j+2 is unconditioned, giving the same S law for
the new right gap. In each calculation these future bits are independent
of U,J. The two events may overlap; the proof correctly uses
`(x+y)^2 <= 2x^2+2y^2` and does not add their squared jumps as if the
events were disjoint.

The moment bounds 16, 25, and `5/c^2`, together with the actual birth
rate c and event probabilities `c^3 q`, `c^3 q^2`, give
`e_A <= 2c^4(16q+25q^2)5/c^2 <= 410c^2`.

## Exchange geometry and long-gap control

An exchange changes ordinary marks only at i,i+1,i+2, so the second
markers change only in i through i+4. A disjoint triple 001 forces a
retained mark at its last site regardless of the preceding bits. Beyond
that window, the first successful triple therefore bounds the first
unchanged right mark by `T=4+3G`, with `G~Geom(cq^2)`. These bits are
independent of the backward U,J scans. The proof's `E T^2<=116/c^2`
follows from `cq^2>=9c/16` and `32c^2<=2`.

In Case A the source site i is not retained. The common mark l to its
left has `i-l=U-1+2J`. This identity is used only on the indicated case;
discarding the case indicator subsequently bounds a nonnegative
expectation. Every intermediate edit remains between the unchanged l
and the unchanged right mark R. Its gap product is therefore at most
`(U+3+2J)(R-i)`, and there are at most five edits. Independence of T
from U,J yields the stated `72500/c^2` conditional contribution.

In Case B the source site i is retained, hence its left neighbor is zero.
The new mark at i+1 is necessarily retained. Moving i to i+1 first gives
the exact increment `L-(r-i)+1`, where r is the old next mark. The
remaining three potential edits each have left gap at most 3 because
i+1 remains present. The bound `|Delta F|<=L+10(R-i)+1` follows.
Intermediate marker sets need not obey the final minimum separation:
the triangular gap identity holds for any ordered marker set.

Conditional on this case and the oriented source pattern 10, L retains
the backward law S: the additionally specified next bit concerns only
the future occupied run. The proof can drop the case probability when
bounding each nonnegative term. Its `35000/c^2` bound follows, and
`cq(72500+35000)/c^2 <= 110000/c`. Counting only 10 to 01 is the
correct one-orientation convention for the reversible exchange energy.

## Fixed-c boundary passage and differentiation

The finite second-marker rule agrees with the stationary local rule
beyond the first three sites. Disjoint 001 triples give a geometric
no-mark tail uniformly in finite size and position, at each fixed c.
Conditioning a fixed local event changes its bound by only a finite
c-dependent factor. This supplies uniform gap moments through order
eight, including gaps stopped at artificial endpoints.

Couple finite and infinite configurations on their common interior bits.
A local jump is identical whenever common unchanged marks are found on
both sides of its edit window before the physical boundaries. The failure
probability decays geometrically with distance to the ends. A squared
jump is a polynomial of total degree at most four in the relevant gaps;
its square has degree at most eight. Cauchy-Schwarz therefore bounds the
expected squared-jump discrepancy by a constant times the square root
of that failure probability. Averaging over sites, then moving the
fixed boundary margin outward, proves the claimed energy-density bounds.
The finitely many reservoir and end events have bounded energy at fixed c.

For covariance, the no-mark event on r sites involves at most r+3
Bernoulli bits. Differentiating its finite product probability bounds
its absolute derivative by `(r+3)/min(c,q)` times the event probability.
On a compact neighborhood of any fixed c in (0,1), the triple tail has
a common geometric rate. Both the probabilities and their first
derivatives are consequently summable. Only at most three intervals
of each length see the exceptional left marker convention, so their
summed corrections and derivatives are O_c(1). The ordinary length
truncation is also controlled by the summable geometric tail.

This justifies division of the finite mean and its derivative by N,
termwise differentiation, and the limit `Cov(K,F_N^(2))/N -> p f'(c)`.
It does not justify replacing the fixed-c constants by uniform constants
along a joint density-volume sequence; the proof correctly makes no such
claim.

## Final algebra and verification boundary

The variational fraction is needed only for sufficiently large N. The
finite witness is constant for N=1,2 under the chosen boundary convention,
so its energy vanishes there. For sufficiently large N the nonzero
covariance-density limit forces a nonconstant witness; finite
irreducibility then makes its energy positive. Thus the quotient used in
the bulk passage has a strictly positive denominator. This qualification
does not change the asymptotic statement or any constant.

With `Var(K)=Nc q`, covariance density magnitude at least `1/(2c)`,
and the two energy-density bounds, the variational quotient gives
`1/(1640c^5+440000 epsilon c^2)` as stated. For epsilon>=c^3,
the denominator is at most `441640 epsilon c^2`, so rounding to
500000 is valid. The exact count trial supplies the additional bulk
`tau>=1/c`, `gamma<=c` scale. Combining these with the stated prior
block comparison gives the proposed minimum/maximum bounds.

The exact checker supplements the written argument with marker geometry,
symbolic moments, inequalities, and a finite-word automaton calculation.
It does not by itself prove the conditional independence or the boundary
passage reviewed above. No complete Lean formalization, uniform new
finite-size threshold, or mathematical priority claim follows from this
review.

## Integration addendum by the coordinating reviewer

The published proof is `weak_swap/CUTOFF_TWO_BULK_CROSSOVER.md`, SHA-256
`3282a0865f5991ad36e6895dbc583afb3d1273699329985051921dd1b4cf6df4`. Compared with the reviewed frozen text above, the
integrated version adds the explicit sufficiently-large-N qualification
already required and explained by this review, and credits the established
East gap-elimination construction. Its formulas, estimates, constants and
probabilistic arguments are unchanged.
