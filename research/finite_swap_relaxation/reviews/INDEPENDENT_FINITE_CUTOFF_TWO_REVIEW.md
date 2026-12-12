# Independent review of the buffered finite second-marker theorem

12 December 2026. A separate internal ChatGPT mathematical review, with
project direction by Willy Nilsson. This is AI-assisted semantic review
and an independent exact rerun, not external peer review or a Lean proof.

Reviewed proof: `FINITE_CUTOFF_TWO_CROSSOVER.md`, SHA-256
`190e1f13a5475da9b025e8f2a88fde22c4db254c035a64b7130075dd763d1e1a`.

Reviewed checker: `verify_finite_cutoff_two.py`, SHA-256
`3cf84e77548b270bc61e93fd42df2c21fdf2c96475a0d2dcc4d07548e0f123ba`.

Frozen result: `finite_cutoff_two_results.json`, SHA-256
`0b57b6aac1d0e618f5404cee65218526f71a6f9682af63978b3de2a9094343ce`.

## Verdict

**PASS.** I found no missing boundary term, invalid conditional gap law,
incorrect covariance sign, or missing premise in the finite crossover
argument. The written proof supports the stated conditions
`0<c<=1/4`, `Nc>=8`, with the all-rate witness denominator
`3690c^5+990000 epsilon c^2`, and matching orders for `epsilon>=c^3`
with constants `1000000` and `9216`.

The proof uses the earlier stationary second-marker moment estimates and
the previously proved all-size block comparison. I checked how those
results apply here and inspected the moment calculations in the new
checker. I did not repeat the entire earlier block proof in this pass.

## Buffer, physical boundary and exact coupling

The counted intervals begin at physical site 5. Their first marker uses
only bits 2,3,4,5, so the complete observable is independent of eta_1.
Consequently the physical reservoir flip contributes exactly zero energy.
The reservoir clock itself remains present in the generator.

The two-sided auxiliary sequence agrees with the physical bits on
1,...,N. Its xi_0 can be random because the counted marker formulas never
use it. Every contributing facilitated flip has i>=2 and therefore uses
the same physical and auxiliary facilitation bit. In particular, the
insertion at site 5 from a birth at site 2 uses only physical iid bits
1,...,5. The potential auxiliary removal at site 3 lies outside the
counted window and cannot move its fixed counting endpoint at 4.

This verifies that the argument changes the observable, not the physical
boundary distribution or the transition rates.

## Positivity and the uniform covariance estimate

The no-marker generating function has denominator

\[
D(z)=(1-qz)(1-cz)(1-pz^2).
\]

The displayed derivative generating function is algebraically correct.
Writing D(z)^(-2)=sum w_n z^n gives nonnegative coefficients. Factoring
off one geometric factor proves `w_(n+3)>=q^3 w_n`; this establishes the
claimed nonnegativity of every a_r=-dv_r/dp, not just finitely many tested
coefficients. The uniform margin is correctly evaluated as 117/512.

The identities for A=sum a_r and B=sum r a_r follow by differentiating
the absolutely convergent rational series at z=1. The proof of
`B<=2A/p` has a positive numerator because `3-13p>=9/16` in the stated
density interval. The remaining positive terms only strengthen it.

For m=N-4, the exact finite mean is
`sum_(r=1)^m (m-r+1)v_r`. Extending the derivative sum to infinity gives
a lower bound because the omitted weights are zero at r=m+1 and negative
thereafter. This is the essential sign step that removes an unspecified
boundary remainder.

The finite Bernoulli differentiation identity uses the full count K;
its eta_1 contribution simply vanishes because the witness is independent
of eta_1. With Nc>=8, the resulting normalized covariance factor is

\[
\frac23\frac{151}{169}\frac{55}{96}
=\frac{8305}{24336}>\frac13.
\]

Thus the covariance is negative and has magnitude at least N/(3c).

## Facilitated energy and pointwise clipping

For each retained-marker insertion or removal inside the counted window,
the nearest finite left boundary is the larger of 4 and its stationary
predecessor, and the nearest finite right boundary is the smaller of N+1
and its stationary successor. Both clipped distances are at most the
stationary distances. The triangular-gap increment is their product.

The same statement holds throughout the specified removal-before-insertion
order. An exterior edit can change a stationary predecessor or successor,
but it remains beyond the fixed counting endpoint, so omitting it in the
finite observable does not invalidate the domination. This covers the
delicate site-2 insertion and right-end truncations.

The two birth patterns, their probabilities and the actual birth-rate
factor c are correct. Squaring a possible sum of two edits with
`(x+y)^2<=2x^2+2y^2` accounts for simultaneous edits. Applying the stated
conditional moments yields 410c^2 per actual interior site. The reservoir
has zero increment, so `E_A<=410Nc^2` follows without an extra boundary
energy term.

## Exchanges, including the left crossing bonds

For i>=5, the two cases agree with the stationary decomposition while
clipping only shortens the relevant gaps. In the case without an initial
retained source, the indicator is kept until the distance identity is
used, and then removed only inside a nonnegative expectation. The future
001-block variable is independent of the backward gap variables and the
conditioned source pair.

For a retained source, moving its marker to i+1 first is valid and keeps
that marker throughout the remaining at most three edits. The exact
first-move increment is `L-(r-i)+1`, giving the bound `L+10T+1`.
Conditioning eta_(i+1)=0 affects only future bits and leaves the backward
retained-gap law unchanged.

The exceptional bonds i=1,2,3,4 are treated separately. Their counted
edits lie between sites 5 and 8, so the fixed endpoint at 4 bounds every
left gap by four. The bound `20T` is conservative and yields at most
46400/c per bond, below the common 110000/c bound. This explicitly includes
exchange of sites 1 and 2, which can change the witness through eta_2.
No exchange of the permanently excited boundary is introduced.

The one-orientation convention correctly incorporates the one-half factor
of the reversible Dirichlet form.

## Variational constants and applicability

The negative covariance makes the witness nonconstant at every permitted
size. Finite East irreducibility supplies strictly positive energy even
when epsilon=0. Substituting the finite covariance and energy bounds gives
the denominator `3690q c^5+990000q epsilon c^2`, which is bounded above by
the displayed denominator after dropping q<=1.

For epsilon>=c^3, the denominator is at most
`993690 epsilon c^2 < 1000000 epsilon c^2`. The actual count trial gives
`tau_N>=8/(9c)` under Nc>=8. The earlier block theorem applies because it
covers every N and every positive epsilon for c<=1/2. These bounds combine
to the stated minimum/maximum comparison. No averaging limit or
thermodynamic passage is used.

## Independent reproduction

I copied the checker into a separate review directory and ran it without
modifying the author's source or outputs. It passed all exact checks:
364544 enabled births, including 45055 zero-increment reservoir births;
319489 oriented exchanges; 56 finite rational-density cases; twelve longer
covariance cases; and three theorem-size witness quotients.

The paired-word dynamic program is a second exact method for actual finite
energies. I inspected its probability weights, memory initialization,
counted-window run reset and first/second-moment updates. Its initial
three-bit memory does not alter the physical boundary because only sites
5 onward enter the witness, after that memory has been replaced by
physical bits 2,3,4. The small-size cross-check against direct enumeration
and the N=32,c=1/4 calculation both passed.

The independently generated JSON exactly matched the frozen result bytes
and SHA-256 above. The finite computations support the written arguments;
the coefficient-positivity and clipping proofs establish the arbitrary-size
steps that enumeration alone cannot supply.
