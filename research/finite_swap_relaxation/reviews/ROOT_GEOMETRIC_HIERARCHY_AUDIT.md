# Root semantic audit of the geometric and protected-marker continuation

12 December 2026. Mathematical review: coordinating ChatGPT agent. Project
direction: Willy Nilsson. This checks model fidelity and proof scope; the
separate clean Lean and computational receipts establish executable status.

## Verdict and frozen mathematical sources

PASS on the harmonic actual-model bridge, finite second-marker theorem,
and fourth-marker bulk theorem after the boundary-strip clarification.
The rate-comparison modules have a separate independent review.

| Source | SHA-256 |
|---|---|
| ConfigurationCountProjection.lean | 9e5cb0a84564f0914ad15a60e6b1855102805e0d557749a8b6d4de391b4d3d33 |
| FullEastGeometricLower.lean | 45405a0962135a942fef12c98cd0dff10c8b5756d08e2526aea4d242d2e3ac94 |
| FINITE_CUTOFF_TWO_CROSSOVER.md | 190e1f13a5475da9b025e8f2a88fde22c4db254c035a64b7130075dd763d1e1a |
| CUTOFF_FOUR_BULK_CROSSOVER.md | 2a0f782661b44dfc44d45b57e65979f7666d502c55e891ee1e439d37fdd06fbd |

## Actual-model count bridge

The natural count is tied to the existing physical count by a proved cast
identity. The pushforward uses the original recursive Bernoulli expectation
and the actual binomial convolution. The energy identity derives the
reservoir term and each facilitated adjacent coordinate; exchanges preserve
the count pointwise. It does not assume an invariant count-function space
or an effective count generator for the full dynamics.

For h(k)=nH_k, both the covariance and actual energy are
n(1-c)[1-(1-c)^n]. Applying the completed-square inequality to the already
proved actual Poisson solution yields the correct lower pairing. The
normalized improper-integral theorem divides by nc(1-c), which is strictly
positive under the final physical hypotheses. Configuration code uses
n=N+1; the case N=0 has one physical site and bound one. The final statement
has no unproved model identity as a premise. The comparison with the older
n/[1+(n-1)c] lower bound is also derived, not merely asserted in prose.

## Finite second-marker proof

The witness counts mark-free intervals inside 5,...,N. Its input lies in
2,...,N, so actual reservoir births and deaths have zero increment.
The proof does not remove any physical transition. Auxiliary two-sided iid
bits are used only for stationary domination. In particular, an auxiliary
random bit at index zero does not replace the physical fixed excitation
eta_0=1. The clipped counting endpoint absorbs edits outside the window.

The denominator factorization
D=(1-qz)(1-cz)(1-pz^2), p=cq, is correct. The coefficientwise sign argument
for -dV/dp uses the shift domination of D^-2 coefficients and the positive
margin (1-2p)q^3-p^2>=117/512. The moment ratio bound B<=2A/p follows from
the displayed nonnegative polynomial over the permitted interval.
Extending the weighted coefficient sum is in the correct direction because
the omitted weights are nonpositive. With Nc>=8, the resulting normalized
covariance factor is 8305/24336>1/3.

Ordered marker edits retain pointwise gap-product domination after clipping.
The first four exchange bonds use a distinct estimate with left gap at most
four and a future 001-block anchor. The bound includes the actual (1,2)
exchange. Right-end truncation shortens the relevant gaps. Thus the same
per-site East bound 410c^2 and per-bond exchange bound 110000/c remain
available for the finite chain.

Using Var(K)=Ncq and -Cov>=N/(3c), the variational denominator is bounded by
3690c^5+990000 epsilon c^2. Under epsilon>=c^3 this is at most
993690 epsilon c^2, which is below 10^6 epsilon c^2. The actual count lower
bound supplies at least 8/(9c) under Nc>=8; the previously proved block
comparison supplies the opposite constant 9216. Every displayed finite
condition is retained in the final min/max theorem.

The exact checker includes a larger N=32 dynamic program and finite
variational quotients. Those are witness energy checks, not new exact
full-generator Poisson inversions. The all-N theorem relies on the written
coefficient and boundary arguments. A separate reviewer independently reran
the full finite checker and obtained byte-identical result JSON.

## Fourth-marker bulk proof

The renewal recursion follows by grouping consecutive gaps equal to the
current deletion scale until the next larger gap. The geometric run length
and terminal gap are independent under the iid renewal law, so the stated
first and second moment recurrences follow. The retained event at the
origin is past measurable; hence r_s<=c by independence of the future bit.
The fourth-level probabilities, exact interval mean and covariance
derivative agree with the independent fourteen-state automaton.

The complete birth dependency window is i-10,...,i+10, with nineteen free
bits after eta_(i-1)=1 and eta_i=0. Only marker positions i,...,i+10 can
change. The birth at i is removed at level one, so surviving edits lie in
i+1,...,i+10. The five-site minimum spacing bounds the total at four edits.
The full probability polynomial, rather than a union over minimal pivotal
patterns, supplies the pivotal probability bound. The discarded union
argument has explicit counterexamples in the checker output.

For birth energy, the left all-zero-block scan is strictly outside the
complete local window. The unchanged facilitating excitation ensures that
the first occupied site following the successful block exists before the
birth. It is a common retained marker. The future 00001 scan lies strictly
to the right of the window. Both scans are independent of the local pattern
and each other. The second-moment bounds therefore multiply the pivotal
probability without an unjustified conditional independence step. With
at most four edits, the stated gap product and actual rate c give an energy
bound 80640000c^3, safely rounded to 81000000c^3.

For exchange energy without an initial retained source, the same past
anchor is strictly before the source: if the first occupied site after
the zero block were the source, it would be retained, contrary to the case
assumption. With a retained source, the shifted destination remains retained
at every pruning level. At level s its predecessor is unchanged and absent
by the previous minimum separation. Moving this mark first leaves a short
left gap for the remaining edits. The backward retained gap has the renewal
law; fixing the next physical bit to zero is independent of that past event.
The two cases give the conservative combined density 130000000/c.

For fixed c, geometric tails and eighth moments control boundary errors.
Finite and infinite marker sets may disagree throughout the first ten
physical sites. The proof was corrected so the common left anchor used
for exact jump agreement lies beyond that strip. This is stronger than
merely asking that it lie to the right of site zero. The same fixed-density
tail argument then applies. No uniformity as c tends to zero is inferred.

The covariance factor 1/(3c) and energy densities produce exactly
729000000c^6+1170000000 epsilon c^2. Under epsilon>=c^4 this is at most
1899000000 epsilon c^2, below 2000000000 epsilon c^2. The all-size opposite
bound and bulk count lower bound complete the min/max statement. The
conclusion uses liminf and limsup and does not assume thermodynamic-limit
existence. The additional c^4<=epsilon<c^3 regime remains bulk only.

## Limits of this audit

The finite local enumeration is an exact computer-assisted certificate;
its Python execution is outside the Lean kernel. The four newly added
formal modules cover the geometric lower bound and rate dependence, not
the protected-marker analysis. The general fixed-cutoff renewal and anchor
lemmas do not by themselves prove an arbitrary-cutoff rarity theorem or
cutoff-uniform constants. Prior gap-pruning work is credited separately;
this review does not certify priority or external acceptance.
