# Independent semantic review of actual rate comparison

12 December 2026. Separate ChatGPT review; project direction Willy Nilsson.
This review checks mathematical scope and arguments. Compilation and the
exhaustive axiom audit must be established separately on the final sources.

## Verdict

PASS on both generic and actual-model statements. The final parameter
restrictions, normalization and underlying generator definitions agree
with the existing actual full-East IAT. The inequalities establish
nonincreasing dependence and convexity, without claiming strictness.
The one-site process is independent of the exchange rate, so that
distinction is necessary.

## Generic convexity with zero modes

For actual solutions A u_A=f, B u_B=f and C u_C=f, the two completed-square
variational inequalities can both use u_C as a trial. Multiplying them
by a and 1-a, respectively, and adding gives the claimed comparison
because the quadratic-form identity at u_C identifies the weighted
energy sum with <u_C,f>. Nonnegative weights are proved from 0<=a<=1.
Neither invertibility nor uniqueness of the Poisson solutions is needed.

The first algebraic pairing theorem does not require C to be symmetric: its
form identity and actual source equation suffice. The integral theorem
correctly adds symmetry for all three operators, derives C's nonnegative
energy from the convex form identity, and invokes the previously proved
Poisson-to-improper-integral identities. All source equations are explicit
generic premises, and the actual-model theorem supplies them by proved
Poisson existence. There is no circular assumption of the target IAT.

## Actual transition-rate dependence

The full-model affine form identity is derived by expanding its actual
Dirichlet form. Only the adjacent-exchange squared increments carry the
rate coefficient epsilon/2; the reservoir and interior East contributions
remain unchanged. The monotone form comparison uses the product-law
nonnegativity of those squared increments on 0<=c<=1.

Square-root conjugation preserves the pairings, so both identities transfer
to the actual symmetric operators on the full binary configuration space.
The source vector and equilibrium weights do not depend on exchange rate.
For monotonicity, the smaller positive rate supplies an actual Poisson
solution, and energy domination gives the required integral comparison
at the larger rate. Thus e1>0 and e1<=e2 imply the desired physical
positivity at both endpoints.

For convexity, both endpoint rates are positive. The proof separately
handles a=1 and proves positivity of the mixed rate otherwise, including
a=0. All three required Poisson solutions are consequently available.
The final division uses the same strictly positive count variance at all
rates. The algebraic conclusion is exactly

    tau(a e1+(1-a)e2) <= a tau(e1)+(1-a)tau(e2).

There is no claim of path-space construction, strict convexity, or
thermodynamic-limit control in these finite-size parameter inequalities.

## Source identity

- `OperatorConvexity.lean`: `9a5659c4a11f07bcecb1cc68a8978fc39bab862d8da7349df3cf07b61f48a5a5`
- `FullEastRateComparison.lean`: `8c61a1d42620d18a721dbb5188c26f8bfed7362eb3e0fae71bb82703702d59ed`

## Final-source addendum

The repaired sources were reviewed again. **Verdict: PASS.** Reversing
exactly the three documented proof-script repairs reproduces the original
reviewed source hashes above, confirming that no definition, theorem
statement, premise or mathematical scope changed.

The changes orient the real inner-product commutation in the direction
needed by the Poisson pairing; use the current API's correct order for
adding the common form terms in the monotonicity proof; and explicitly
derive a=1 from a<=1 and not(0<1-a) before invoking the existing hypothesis
a!=1. The endpoint treatment and all positivity conditions are preserved.
No Lean sources were edited during this review.

Final source SHA-256 values:

- `OperatorConvexity.lean`: `0d4b70d610b55ee09451feb985df86273b24d13330dbac55121f36eb14a5ac24`.
- `FullEastRateComparison.lean`: `c5d2896afa000be0d3eac44ef48fc3fcc8da98c2c7a339c5845bea06e5a29820`.

Compilation and exhaustive axiom-audit status remain the responsibility
of the coordinating verification receipt for these exact sources.
