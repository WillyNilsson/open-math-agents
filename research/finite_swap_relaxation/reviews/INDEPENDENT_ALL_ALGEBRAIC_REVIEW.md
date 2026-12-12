# Independent AI-assisted review: every fixed algebraic exchange scale

12 December 2026. Reviewer: the ChatGPT finite-cutoff agent, independently
of the ChatGPT hierarchy derivation agent. Project direction: Willy Nilsson.
This is a mathematical and reproducibility review, not external human
peer review and not a Lean certificate.

## Result and reviewed versions

**PASS. No mathematical revision requested.** I found no gap in the
arbitrary-cutoff pivotal barrier, its sharpness, the renewal and covariance
argument, the conditional energy estimates, the physical boundary passage,
or the extension from the explicit small-density interval to all
0<c<=1/4. The proof supports its stated bulk liminf/limsup theorem.

Reviewed files in `round8/hierarchy/`:

| File | SHA256 |
| --- | --- |
| ALL_ALGEBRAIC_BULK_CROSSOVER.md | b1550f049cc7554ab750a9f5ef26e196e13b5b428119533153ee5b5a5e6d742c |
| verify_all_algebraic_bulk.py | 0a8de7a39eeb2d977588f408c93edd4d87f6bd659ad05eabc4687be20f2a3372 |
| all_algebraic_bulk_results.json | 08b0e91dffad3b33d64bc8cd630028fe03e085cf736e967cdba03ac6fdc9487e |

I copied the checker byte for byte to the reviewer's owned
`round8/finite_c4/general_review_run/` directory, ran it there, and reproduced
the exact results-file hash above. The review did not modify the source
proof, checker, results, or shared repository.

## 1. The universal seed barrier

The isolation lemma is valid for two arbitrary interior configurations
under its common occupied left endpoint and two zero buffers. Its proof
has three separate components, all necessary:

- The common left endpoint survives through the span of the interval,
  because it has no original predecessor at any relevant distance.
- At the final level, minimum separation removes every other possible
  interior mark, independently of the two initial interiors.
- Induction prevents an interior discrepancy from crossing the right
  zero buffer: any update beyond that buffer consults only a position
  inside the zero buffer or another already common exterior position.
  Causality handles the entire left exterior.

Thus the lemma does not rely on monotonicity of the pruning map, nor on
the birth being the only possible kind of interior difference.

Truncating the pivotal pair to [-R_s,R_s] is legitimate. Every potentially
changed level-s output lies in [0,R_s], and every such output has its
entire input contained in the truncated window. A discrepancy therefore
survives truncation.

Starting from [-1,0], the interval-growing argument selects a distinct
original excitation whenever its span is at most s. If no such excitation
lay in either adjacent buffer, the isolation lemma would remove the
discrepancy before level s. Enlarging to include an excitation in one
buffer at most doubles the span. With j selected excitations, the span is
at most 2^(j-1). This forces at least floor(log2(s))+2 original occupied
sites. Extra occupied sites already inside a grown interval do not weaken
this argument; it only needs a lower bound on the number selected.

I also checked the induction giving sharpness. After the preceding
power-of-two cutoff, the shorter pair contains the common mark -1 and
exactly one discrepant right mark. The newly added right mark survives
all earlier levels, is deleted in exactly one configuration at the next
power-of-two level, and the old discrepant mark is simultaneously deleted.
The new discrepancy then persists until the next power of two. This
proves the exact minimum throughout each cutoff band, not just at its
two endpoints. The examples fit the full causal window as claimed.

The union bound in equation (10) consequently retains the complete
factor c^m. It conditions on the facilitating excitation and empty birth
site, then requires at least m-1 further occupied bits. It does not assume
that pivotal patterns contain a minimal pivotal subpattern.

## 2. Renewal, covariance, and Palm moments

At level j-1 all gaps have length at least j, so a mark is removed at
level j precisely when its incoming previous-level gap is j. Stopping at
the first gap greater than j yields the displayed geometric concatenation
and regenerates independent gaps. In particular the backward gap at a
retained mark has the Palm gap law without length bias.

The claimed future-bit representation of r_j is valid even though the
retained source event depends on a negative history. The source mark
survives every preceding level. During level t, a positive site below t
is already absent by separation; all other positive updates consult
nonnegative sites. The positive evolution therefore uses only the future
bits and the common permanent source. This gives both r_j<=c and the
Boolean-event derivative bound |r_j'|<=j without monotonicity.

Differentiating the renewal reward formula gives the stated covariance
estimate. For delta_s=1/(4S_s), the error after multiplying by c^2 is at
most 1/(9S_s), hence at most 1/9. Therefore
-cq f_s'(c)>=2/(3c), which safely implies the relaxed 1/(2c) used later.
The signs, density powers, and constants are consistent.

The second-moment bound follows directly by dividing the second-moment
recursion by its mean. Its coefficient is
q^(-s)[2+2c^2R_s/q], bounded by
(4/3)^s[2+R_s/6] on 0<c<=1/4. No bulk or length-biased gap moment is
silently substituted into a conditional left-gap estimate.

## 3. Actual conditional transition energies

The independent outside-anchor construction is correct. The all-zero
left block together with an existing unchanged occupied site supplies a
common retained anchor without requiring an extra rare excitation. The
right success word supplies a retained anchor with the stated geometric
search law. The searches are strictly outside the full local birth input
window and independent of that window. Consequently the pivotal
probability c^m is multiplied by unconditional outside moments, and the
actual birth-rate factor c is retained.

The maximum number of birth edits is
2 ceil(R_s/(s+1))=2 ceil(s/2), using separation in each of the old and new
marker sets separately. The resulting East energy power c^(m-1) is
therefore correct.

Both exchange cases are sound. If the source is unretained, the first
occupied site after the successful left zero block must occur strictly
before it, so it remains a common anchor after exchange. If the source
is retained, the destination survives every pruning level. At level t>=2
its potential predecessor is unchanged and absent by the level-(t-1)
minimum separation from the old source. This is a causal argument, not
an assumed shift covariance of the marker rule.

Moving the retained source first has exactly the stated triangular-gap
increment. The permanent destination mark then bounds all remaining
left gaps by R_s. Conditioning the next physical bit to zero does not
alter the retained source's backward Palm gap. Keeping the case
indicator until the pointwise estimate, then discarding it only inside
nonnegative expectations, gives the two conditional estimates with no
lost density powers. Multiplication by cq gives the claimed B_s/c.

I checked the geometric-moment expansions and nonnegative coefficient
conditions for arbitrary s. In particular
2R_s(s+1)-(s+1)^2=(s+1)^2(s-1)>=0, including the endpoint s=1.
Every replacement by c<=1/4 or q^s>=(3/4)^s therefore has the stated
inequality direction.

## 4. Boundaries, limits, and extension in density

The actual fixed excited boundary remains in the finite process. The
finite and stationary marker rules agree only beyond the first R_s sites;
the proof explicitly requires the common left anchor to lie beyond that
strip before asserting equality of the local jumps. The right anchor
must also precede the counting endpoint. Both restrictions matter and
are present in the reviewed version.

At fixed c and s, disjoint success words give exponential tails for gap
lengths, including under a specified finite source condition. Eighth gap
moments bound fourth moments of a local gap-product jump. Cauchy-Schwarz
then makes the squared-jump discrepancy vanish with distance from both
ends. The finitely many exceptional boundary transitions have bounded
energy at fixed c and s. This suffices for the stated Cesaro energy
passage; no density-uniform boundary moment is asserted.

For covariance, the derivative bound on each finite-bit no-marker event
is valid by the product Bernoulli score. The tail and its derivative are
summable on a compact neighborhood of each fixed c. At most R_s intervals
of each length meet the exceptional left strip, with a summable
length-weighted derivative tail. This justifies the differentiated
mean-density limit with the actual physical count K and no derivative
of the fixed boundary bit.

The variational argument gives the powers c^(m+2) and epsilon c^2 exactly.
Reciprocating the positive IAT lower bound gives the gap limsup upper
bound without assuming either thermodynamic limit exists. For c>=delta_s,
the count trial and epsilon c>=delta_s^(m+1) justify the last term in C_s.
The count bound and the witness bound together yield the maximum in IAT
and minimum in the gap. The prior all-size block theorem supplies the
opposite bounds.

Choosing s=2^(max(2,ceil(alpha))-2) indeed gives the required exponent
m=max(2,ceil(alpha)), with epsilon>=c^alpha implying epsilon>=c^m.
Thus every fixed positive algebraic exponent is covered by constants
depending only on that exponent.

## 5. Reproduced checks and precise scope

The byte-identical checker rerun passed:

- 12288 isolation source pairs;
- 62761 full-window patterns below the predicted seed threshold;
- 21 sharpness cases;
- 8190 finite future words compared with the renewal recurrence;
- 16 exact rational cutoff-constant evaluations.

I separately checked the isolation conclusion for every arbitrary
interior word at spans one through eight and all choices of six exterior
bits. All 32640 configurations give the same final output as the
corresponding empty interior. The small independent script and results
are in `general_review_run/independent_isolation.py` and
`general_review_run/independent_isolation_results.json`. These extra
checks probe the lemma's arbitrary-interior hypothesis, whereas the
source checker primarily uses enabled-birth pairs.

The proof, rather than these finite screens, establishes the unbounded
cutoff hierarchy. Its theorem is a uniform-in-density statement about
separate fixed-c bulk limits. It does not imply a uniform finite volume
threshold along joint c,N sequences. It also does not give bounds uniform
as alpha grows, or cover exchange below every fixed algebraic power.
These distinctions are explicitly acknowledged in the source. The
separate finite c4 theorem handles its stated Nc>=20 regime.

The source appropriately credits antecedents, identifies its exact
computational support, and makes no complete Lean or priority claim.
