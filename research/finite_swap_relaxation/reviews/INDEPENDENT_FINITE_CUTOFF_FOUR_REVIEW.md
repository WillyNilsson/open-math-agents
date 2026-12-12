# Independent review of the finite fourth-cutoff theorem

12 December 2026. Review by a separate ChatGPT research agent from the
finite theorem's author. Project direction: Willy Nilsson.

**Result: PASS within the stated scope.** No mathematical or computational
issue was found in the frozen written theorem for 0<c<=1/4, Nc>=20 and
epsilon>=0, or its matching crossover consequence for epsilon>=c^4 with
constants 4000000000 and 9216. This is an independent written-proof review
and exact-check reproduction, not external peer review or a complete Lean
formalization.

## Frozen sources reviewed

The source files are in `round8/finite_c4/`.

| File | SHA256 |
|---|---|
| FINITE_CUTOFF_FOUR_CROSSOVER.md | aa7e54ae1a6cee084003b74d6e192e37138608cef450d047a30f3a5698f316d1 |
| verify_finite_cutoff_four.py | 8562abc0c8d6abea3589f8653981aed0e748f430b8f16337ee677fcc888a7099 |
| finite_cutoff_four_results.json | 533a309344a38dad39f70d25cf9324435b8122729e2224a3b32f2bfcd5008d95 |

The proof's final change before freezing only added completed verification
counts and the exact automaton certificate description. Those additions
were also read and checked.

## Mathematical reconstruction

The reviewer independently reconstructed the renewal denominator D, the
intensity D(1), the derivative numerator T, the mean f, and the length
moment V'(1), starting from the product formula for D. In particular,
with lambda=D(1), D_1=D'(1) and D_2=D''(1), the independent calculation used

\[
f=-D_1/\lambda,\qquad
V'(1)=D_1^2/\lambda^2-D_1/\lambda-D_2/(2\lambda).
\]

It then reconstructed R_0, R_1 and J without importing the author's
checker. All three polynomials have strictly positive Bernstein
coefficients on their stated parameter intervals. Their independently
obtained minima are exactly

\[
24071/4194304,\qquad1859/262144,\qquad
855350157/68719476736,
\]

respectively, matching the frozen proof.

The delayed-coefficient argument is valid for all indices, including
negative delayed indices set to zero. The u_9 term absorbs u_10 using
w_(n+1)>=q w_n. Bounding the other negative coefficients gives the
minimum of P_0 and P_1 without an assumption about the sign of u_6.
Thus a_r>=0 is established for every r, rather than only for the
coefficients computed in a finite run.

The finite covariance extension also has the correct inequality
direction: weights beyond r=m+1 are negative, while a_r>=0. The bounds
B<=2A/p and pdA>=176/(507c) yield

\[
-\operatorname{Cov}(K,F_N)/(N/c)
\ge(176/507)(89/120)=1958/7605>1/4
\]

under Nc>=20. No thermodynamic limit or unspecified boundary error is
used in this step.

## Boundary and transition audit

The counted window starts at 12 and every counted marker depends only
on physical bits from 2 onward. The physical reservoir flip at site 1
therefore has exactly zero witness increment. The auxiliary random bit
at position zero does not change the permanently excited physical
boundary. Interior flips have the same actual facilitating bits under
the auxiliary extension.

For birth transitions, clipping to counting endpoints 11 and N+1
shortens distances to the common outside anchors. The outside scan
variables remain independent of the full pivotal input pattern, so the
rare-event probability is preserved in the gap-weighted energy bound.
The preceding complete cutoff-four Boolean certificate supplies the
local c^4 pivotal probability; it is not being inferred from the smaller
finite-chain transition tests in this continuation.

For exchange bonds whose source is inside the counted window, the
retained-source destination lemma, the exact first-move identity, the
Palm backward-gap conditioning and the subsequent clipped edits all
remain valid. Bonds 1 through 11 are separately covered by the fixed
left counting endpoint: every possible counted edit has left gap at
most 11, leading to the verified 10454400/c bound. This includes the
bond (1,2). There is no exchange with the fixed physical boundary.

The resulting energy constants give the claimed denominator
1296000000 c^6 + 2080000000 epsilon c^2. The count trial and existing
all-size block comparison complete the crossover with the rounded
constant 4000000000. All exponent, normalization and one-orientation
Dirichlet factors were checked.

## Reproduced exact checker

A byte-identical copy of the frozen checker was run in the reviewer's
own directory `round8/hierarchy/finite_c4_review_run/`. It passed in
approximately 19 seconds and reproduced the results file byte for byte,
with the SHA256 listed above. The reproduced run covers:

- 360446 finite configurations;
- 1638400 enabled births, including 180223 reservoir births with zero
  increment;
- 1458177 oriented exchanges, including 979968 crossing-buffer bonds;
- 64 exact finite mean, covariance and energy cases;
- 12 larger covariance cases and three N=80 variational checks;
- all 2048 local Boolean words, a fourteen-state marker automaton, and
  the degree-eleven vector annihilator with its eleven initial values;
- exact paired-word energy propagation with at most 2758 simultaneous
  states, independently compared with direct enumeration first.

The vector annihilator and initial values prove the no-marker generating
function for all lengths: multiplying the vector identity by successive
powers of the killed transition matrix supplies every later recurrence.
The finite scalar coefficients alone would not have sufficed, and the
checker does not rely on that weaker inference.

No revision is requested for this frozen finite theorem. Optimal
constants, a finite theorem for the complete hierarchy and a Lean
formalization of these protected-marker arguments remain outside its
claimed scope.
