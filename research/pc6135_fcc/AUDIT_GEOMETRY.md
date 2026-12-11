## Continuation status

This report records an earlier audit snapshot. The final manuscript adds the deletion-and-remainder extension proved in DELETION_EXTENSION.md, which removes the earlier separation restriction for o(N)-excess configurations. Formal-verification outcomes are recorded separately by commit; any earlier pending-build statement below is historical.

# Independent geometry audit of the PC-6135 candidate

Date: 2026-12-11. Reviewer: a separately delegated ChatGPT agent. This is an independent pass by another model instance, not independent human peer review.

## Verdict

I found no counterexample or fatal logical gap in the original Sections 2–4 after independently checking the finite root classification, star propagation, local compactness argument, and tail-energy absorption. The original exact arithmetic script passes. I also constructed a different finite verifier using Gaussian elimination rather than the original adjugate computation; it gives the same 23 positive-definite cases.

This verdict is limited. The full theorem remains a written mathematical claim requiring expert assessment. Its credibility does not follow solely from the finite program. The external spherical-code theorem, configuration-space compactness, finite-minimizer existence, infinite-series construction, and thermodynamic passage are mathematical dependencies not proved by the executable checks. The engineering and physical-relevance questions remain separate.

## Detailed checks and possible pitfalls resolved

1. **The neighbor cap has a genuine margin.** For the original width, the squared chord bound simplifies exactly to `997/1001`. The relevant upper bound on direction inner products is below the external spherical-code threshold. I opened the primary Bachoc–Vallentin paper and located the needed rational threshold directly, rather than relying on a rounded angle.
2. **Zero defects really force unit neighbors.** The count at most twelve includes the closed interval `[a,b]`. Thus an extra particle at an endpoint, where the auxiliary well vanishes, cannot coexist with the twelve negative unit bonds required for equality. This rules out a superficially possible loophole at the piecewise boundaries.
3. **Pairwise root integrality uses neighboring defects.** A zero defect only at the central particle is insufficient. The original Lemma 2 correctly assumes zero defects at its twelve neighbors, which enforce the mutual distances. The proof does not silently infer this from the central defect alone.
4. **The determinant cases are complete.** The three independent roots have off-diagonal Gram entries in `{-1,0,1}`; values `±2` would make two roots dependent. Of 27 triples, 23 give positive determinant: one determinant-eight case, six determinant-six cases, and sixteen determinant-four cases. Their integer inner-product sphere counts are six, eight, and twelve respectively.
5. **The determinant-four lattice argument is valid.** The explicit root bases generate `D3`, their dual is `Z^3 ∪ (Z+1/2)^3`, and the half-integer norm congruence excludes squared length two. There are exactly twelve remaining roots.
6. **Propagation does not overlook an alternative FCC orientation.** The three common displacement vectors have determinant magnitude two and generate the first `D3`; the second FCC star generates another lattice of the same covolume containing that sublattice. Equality follows. The script checks a generating triple in all twelve possible nearest-neighbor directions.
7. **The local rigidity radius is ample.** The unit-step path has length below `4(R+1)` and its necessary neighbor stars stay strictly inside the specified zero-defect region. The covering radius is below `a`, excluding extra particles.
8. **The compactness gap is not a gap between arbitrary small strains and FCC.** It is a gap for shell-count mistakes or particles entering specific transition intervals a positive distance from all FCC shell radii. Small strains which remain inside the plateaus are not declared bad. This distinction makes the positive gap plausible and the compactness proof valid.
9. **The bad set is closed.** Its complement has no particles in the closed transition intervals, so the plateau count is locally constant. After truncation at `S_j+R_1`, the relevant configuration spaces are finite unions of compact labeled separated sets. The weight vanishes at `S_j` and `g` at `R_1`, so crossing artificial truncation boundaries does not introduce discontinuity into the energy being minimized.
10. **The tail coefficients absorb the correct ordered-pair quantity.** `H_j` counts neighbors per anchor, while physical energy sums unordered pairs. The factor `1/2` is present. The stated coefficient cap leaves exactly at least half the total defect penalty.
11. **Smoothness and decay are compatible.** Derivative caps impose summability for each fixed derivative order after finitely many early terms. A support reaching arbitrarily far ensures strict negativity beyond `R0`; finite supports of individual terms do not make the total tail finite-range.

## Strengthening completed

The companion `fcc_width_extension.md` gives a standalone statement and written proof with rational widths `0 < w ≤ 1/100`, as well as a non-effective extension to real widths. At the endpoint the direction inner product is at most `105/202`, below the cited `209/400` threshold by the exact margin `109/40400`. The core and occupancy argument still applies because `a ≥ 99/100 > sqrt(3)/2` and `b ≤ 101/100 < 3/2`.

The same compactness mechanism also gives a stronger positional conclusion: at every fixed radius and tolerance, the number of particle centers whose local configuration is separated from all rotated FCC patterns is `O(N^(2/3))`. Hence their fraction vanishes. A continuous weighted-measure distance avoids ambiguity at a hard radial boundary. This allows different local orientations; it does not prove a single macroscopic grain.

Finally, an exact shell enumeration gives ideal HCP defect

`d_HCP = P_w(sqrt(8/3)) + 6 P_w(sqrt(11/3)) > 2/25`

uniformly over the width range. The candidate energy inequality implies an ideal-HCP bulk energy gap greater than `1/25` above the FCC value, even with its permitted attractive tail. The width-endpoint defect is in the rationally certified decimal interval `[0.08152571162785884, 0.08152571246539675]`. This is a comparator calculation, not a replacement for the arbitrary-configuration proof.

## Source actually opened

Christine Bachoc and Frank Vallentin, *New upper bounds for kissing numbers from semidefinite programming*, JAMS 21 (2008), 909–924.

- Full primary text: https://arxiv.org/pdf/math/0608426
- DOI: https://doi.org/10.1090/S0894-0347-07-00589-9
- Bound: page 16, `A(3, arccos(0.5225)) ≤ 12.99`.
- The source discusses rational verification on page 15.
- Web full-text ref: `turn214721899view1`; targeted find ref: `turn793291229view0`.

I also opened Musin–Tarasov's arXiv abstract at https://arxiv.org/abs/1002.1439, confirming the published strong thirteen-spheres result, but the wider-family proof uses the directly stated Bachoc–Vallentin bound.

## Files and reproducibility

`audit_geometry_independent.py` has no third-party dependencies and uses exact integer and rational operations. Running it emits structured JSON with the root cases, threshold margin, occupancy bound, HCP shell table, exact HCP interval, and explicit unchecked dependencies. No external publication was made by this audit agent.
