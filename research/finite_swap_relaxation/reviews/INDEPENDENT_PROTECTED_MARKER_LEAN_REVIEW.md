# Independent semantic review of the protected-marker Lean modules

12 December 2026. Reviewer: the ChatGPT finite-hierarchy agent, independently
of the ChatGPT formalization agent. Project direction: Willy Nilsson.
This is a semantic/model review, not external human peer review.

**PASS. No model mismatch or off-by-one error found.** The two sources
formalize the actual deterministic recursion and the stated logarithmic
lower bound on original occupied seeds. They do not merely assume the
isolation or interval-doubling estimates as abstract hypotheses.

## Reviewed sources and compilation evidence

| Source in `round9/marker_lean/FiniteSwap/` | SHA256 |
| --- | --- |
| ProtectedMarker.lean | d2a3f2f566a0541eec8753e6cfc3246ef0130c663fadf32dc4c49d6e4cb3c054 |
| ProtectedMarkerSeeds.lean | 7953711b70409719f453941483afaeec8bab563402e3a6070e30eadd9fd3d0bf |

I independently recomputed these source hashes, read both sources in
full, and inspected their saved compiler records. Both records identify
these exact hashes and exit code zero; their logs contain no warnings or
errors. I did not repeat the compiler invocation. A source scan found no
`sorry`, `admit`, added `axiom`, `unsafe` declaration, or disabling option.
The requested scope here is semantic correspondence; integrated build
and toolchain provenance remain with the formalization and root agents.

## Recursion, geometry, and isolation

`IntegerConfiguration` is the full integer-lattice type `ℤ → Bool`.
`protectedMarker` uses simultaneous deletion from the preceding level:
at level s+1, the predecessor is exactly s+1 sites to the left. Its
radius recursion and `protectedMarker_radius_twice` give
2R_s=s(s+1), agreeing with the written radius and inclusive causal window.

The separation theorem states s<y-x for two distinct level-s marks,
which on the integer lattice is precisely minimum separation s+1.
The causal theorem uses [i-R_s,i], and the difference-range theorem
allows changed outputs only through b+R_s when the original difference
is confined to [a,b]. Endpoints and strict inequalities agree with the
written argument.

The isolation theorem uses interval span ell=b-a, not the number of
sites in the interval. Its buffers are [a-ell,a) and (b,b+ell], exactly
the integer buffers in the written theorem. Only one configuration's
buffer zeros are explicit, but exterior agreement transfers them to the
other configuration. Both occupied left endpoints are explicit.

The proof separately establishes persistence of the common left anchor,
agreement on the full left exterior, agreement on the full right exterior
through ell levels, and absence of other interior marks by separation.
The right-exterior lemma is essential and is actually proved; the source
does not infer global agreement solely from interior separation. Allowing
ell=0 is a harmless strengthening of the written ell>=1 statement.
Equality at level ell is then proved to persist at every larger level.

## Distinct seeds, truncation, and the final bound

The growth theorem obtains a genuinely new occupied original site from
the isolation contrapositive. Its buffer location puts it outside the
entire previous interval, hence outside the selected finite set. Inserting
it increases cardinality exactly by one and enlarges the span by at most
a factor two. The initial interval is [-1,0], of span one, and initially
selects precisely the facilitating excitation at -1.

The finite-support intermediate theorem permits S to be any finite
superset of the occupied support. This is appropriate for its cardinality
conclusion. The final theorem instantiates S with the actual occupied
sites in [-R_s,R_s], so its conclusion counts occupied original sites,
not an arbitrarily padded support set. Although the block structure does
not separately assert that every listed member is occupied, the final
membership in this exact occupied-site set supplies that fact.

The causal-truncation theorem finds an actually discrepant output,
proves its location is in [0,R_s], and shows that both original and
birth-modified outputs there depend only on [-R_s,R_s]. It therefore
preserves a discrepancy when all exterior original bits are removed.
The final result requires no finite-support hypothesis on the initial
configuration.

The iteration uses k+1 extensions to obtain k+2 seeds when 2^k<=s.
Substituting k=Nat.log2 s, with s>=1, yields exactly
floor(log2 s)+2. The facilitator lies in the causal window because
R_s>=s>=1. These details resolve the potential seed-count and window
off-by-one issues.

The main theorem does not explicitly assume eta(0)=false. This does not
weaken the claim: if eta(0)=true, updating it to true leaves the entire
configuration unchanged, contradicting the pivotal-discrepancy premise.
The separate `protectedMarker_birth_not_source_seed` theorem explicitly
excludes zero from the original seed set when eta(0)=false.

## Model and scope boundary

The index zero in these modules is the location of a possible birth in
an arbitrary two-sided configuration; its facilitator is at -1. It is
not the fixed excited boundary of the finite physical chain. This is
exactly the deterministic auxiliary-lattice theorem used in the written
pivotal-probability argument. Applying it to the buffered finite witness
and retaining the physical reservoir is a separate analytic/model bridge,
handled in the finite written theorem.

The modules prove the arbitrary-cutoff deterministic lower barrier:
actual recursion, separation, causality, global two-buffer isolation,
distinct-seed growth, causal truncation, and the logarithmic occupied-seed
bound. They do not prove sharpness, the probabilistic union bound,
renewal laws, covariance estimates, conditional Dirichlet energies, or
the physical spectral-gap/IAT crossover. The companion scope document
makes these limitations clear. The compiled sources support a claim of
formalizing this deterministic core, not the full stochastic theorem.
