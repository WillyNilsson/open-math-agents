# Prior-art audit of the engineered FCC construction

**Continuation update:** This note records the initial baseline comparison. [OPEN_CLASS_THEOREM.md](OPEN_CLASS_THEOREM.md) now establishes a relative open finite-range class modulo dilation, removing the shell-tuning restriction described below. [PRIOR_ART_UPDATE.md](PRIOR_ART_UPDATE.md) adds the 2009 Theil/Harris announcement and the later full-paper comparison. The priority and physical-relevance questions remain open to external review.

Audit date: 2026-12-11. Scope: a bounded comparison of the supplied construction with primary full texts, not a priority search or an independent certification of its proof.

Candidate inspected: the original `PC6135_FCC/README.md` and the current `research/pc6135_fcc/MANUSCRIPT.md`. The latter claims a smooth radial pair-potential class in three-dimensional free space, attained finite-particle minima, surface-order energy excess, and particle-centered FCC local limits along a subsequence of every sequence of exact minimizers. Its construction preserves exact lattice-shell values and uses a narrow attractive well, nonnegative barriers at selected distances, and a sufficiently small eventually strictly attractive tail.

## Verdict

**The inspected sources do not contain the complete conjunction claimed by this candidate.** Conditional on correctness of its proof, a smooth, single-species, radial pair-potential construction with unconstrained finite-cluster minimization and the stated FCC local-limit conclusion would appear to be a distinct mathematical result relative to these sources. This bounded audit does **not** establish novelty or priority. In particular, three-dimensional FCC ground states for engineered pair interactions are already present in Sütő's work, and local crystal rigidity followed by a small-defect argument is an established method.

The useful distinction to submit for review is the complete theorem and its quantifiers, not the broad phrase “first pair-potential FCC crystallization.” The class remains engineered: the present proof does not establish an open neighborhood of arbitrary smooth potentials, a Lennard–Jones theorem, or physical relevance. Whether it qualifies as a family “beyond existing restricted classes” in PC-6135 is a substantive expert-review question.

## Closest comparisons

### Sütő 2005 and 2006: important pair-only precedent

Sütő's 2005 construction uses nonnegative compactly supported Fourier transforms and identifies infinite-volume ground configurations at prescribed densities. At the threshold the three-dimensional periodic ground state is BCC; higher densities admit a large degenerate family. [S1, theorem and concluding examples]

The 2006 extension adds a nonnegative finite-range repulsion. Its theorem (iii) proves lattice ground states; the discussion following equation (18), with the preceding strict-positivity assumptions, explicitly identifies FCC as the unique ground state at the upper density endpoint. Smooth radial choices fit the framework. This cannot be described merely as a degenerate model with no FCC selection. The definitions concern infinite-volume stability under finite modifications; the characterization is developed through Bravais lattices and their unions. It is not the candidate's theorem about all sequences of unconstrained finite minimizers. The explicit examples have oscillatory tails. [S2, section II, theorem (i)–(iii), remarks 2 and 5, equations (12)–(18)]

**Comparison:** free finite-cluster minimizers, endogenous density selection, eventual one-sign attraction, and the precise local-limit quantifier are the candidate's possible additional content. The absence of an angular term alone is not a novelty distinction.

### Flatley–Theil: closest three-dimensional crystallization proof

Theorem 1.1 uses both two-body and three-body interactions and identifies the FCC limiting minimum energy per particle. Positional conclusions in Corollary 1.3 include clamped or periodic boundary conditions. The authors explicitly leave removal of the three-body term open. Their analysis treats local coordination, medium-range FCC/HCP selection, and long-range energy localization. [F, theorem 1.1, corollary 1.3, section 2.1]

The preprint dates to 2014 and the journal article to 2015. The “2018” in the Warwick PDF filename records a repository version/deposit, not a separate 2018 theorem. [F metadata]

**Comparison:** encoding enough angular rigidity through radial distance-shell constraints could be a meaningful new ingredient. This would establish a different, finely constrained pair-only class; it would not automatically remove the angular term throughout Flatley–Theil's original class.

### Šamaj–Travěnec 2025: status context, not a new 3D result

This paper studies equidistant and bipartite one-dimensional configurations at fixed density. Its introduction states that general three-dimensional crystallization for radial pair potentials is unproved and distinguishes unrestricted crystallization from lattice-restricted fixed-density optimization. [B, introduction]

**Comparison:** that introductory statement is useful context but is not an exhaustive priority certificate. It must be read with the different ground-state definitions and restrictions in Sütő's constructions. The paper does not itself supply a competing three-dimensional free-cluster theorem.

### Kreutz–Ziereis April 2026: general polycrystal framework

This work assumes local preference for a prescribed lattice and obtains compactness and an interfacial continuum limit. Its cell-energy assumptions include a hard minimum distance, an exact crystalline zero set, finite locality, and a fixed positive energy gap whenever the cell energy is nonzero. Its examples use discontinuous or angular ingredients. [K1, section 2.1, theorems 2.4 and 2.6, appendix A]

**Comparison:** the framework does not itself realize those properties with one smooth radial pair potential in three dimensions. The candidate's continuous local defect can be arbitrarily small under small noncrystalline deformations, so it does not satisfy the fixed positive jump assumption (E6). Its positive compactness gaps apply after prescribing a nonzero geometric deviation. Thus the framework is relevant prior methodology, but cannot simply be cited as completing this candidate's smooth-potential argument.

The September 2026 Kreutz–Ziereis paper studies charged particles in two dimensions with discontinuous hard-sphere/sticky interactions. It is likewise not the candidate's single-species smooth 3D setting. [K2, model definition]

## What remains unestablished

1. **Priority of the radial-shell construction.** In the bounded searches and relevant full-text sections inspected, no earlier theorem was located with this exact integral-distance-shell mechanism and the candidate's full free-cluster conclusion. An unsuccessful bounded search is not proof of absence. A specialist should examine inverse-design and mathematical crystallization literature more broadly.
2. **Independent proof validation.** This note compares statements and assumptions. It does not certify the local root classification, compactness-gap construction, tail estimates, minimizer existence, or passage to local limits.
3. **Genericity and application.** Exact shell preservation does not imply robustness to arbitrary perturbations. Smoothness and a repulsive core plus an attractive tail do not alone demonstrate physical relevance.
4. **Official problem scope.** The current PC-6135 registry has a broader written problem but a scoped Lean milestone for particle-centered full-rank local crystallization of planar 12–6 Lennard–Jones minimizers. This 3D engineered-potential theorem is outside that milestone. It should be presented as a candidate contribution for written expert assessment, not as a completed official checker result. [P]

The older Blanc–Lewin review also makes clear why fixed-density optimization and unconfined finite-cluster crystallization are different questions. It discusses strict binding from eventual attraction as an established minimizer-existence ingredient. These individual proof components should not be presented as novel by themselves. [R, sections 1 and 2.4]

## Primary sources and exact locators

- **[S1]** A. Sütő, *Crystalline ground states for classical particles*, Physical Review Letters **95**, 265501 (2005). [Full text](https://arxiv.org/pdf/math-ph/0508004).
- **[S2]** A. Sütő, *From bcc to fcc: interplay between oscillating long-range and repulsive short-range forces*, Physical Review B **74**, 104117 (2006). [Full text, v3](https://arxiv.org/pdf/math-ph/0608041). Particularly printed pages 2–5, theorem (iii), strict-positivity qualification before equation (16), and FCC claim after equation (18).
- **[F]** L. Flatley and F. Theil, *Face-centered cubic crystallization of atomistic configurations*, Archive for Rational Mechanics and Analysis **218**, 363–416 (2015), [DOI](https://doi.org/10.1007/s00205-015-0862-1). [2014 preprint record](https://arxiv.org/abs/1407.0692); [full text hosted at Warwick](https://wrap.warwick.ac.uk/id/eprint/108478/3/WRAP-face-centered-cubic-crystallization-atomistic-configurations-Theil-2018.pdf); [repository metadata](https://wrap.warwick.ac.uk/id/eprint/108478/).
- **[B]** L. Šamaj and I. Travěnec, *Equidistant versus bipartite ground states for 1D classical fluids at fixed particle density* (2025). [Full text](https://arxiv.org/html/2502.16639v2); [DOI](https://doi.org/10.1007/s13324-025-01076-4).
- **[K1]** L. Kreutz and T. Ziereis, *Emergence of rigid polycrystals from atomistic systems with general interactions* (April 2026). [Author-deposited record](https://cvgmt.sns.it/paper/7670/); [full text](https://cvgmt.sns.it/document/10898/). Section 2.1 assumptions (E1)–(E10); appendix A for examples.
- **[K2]** L. Kreutz and T. Ziereis, *The charge dependent hard-sphere model: Polycrystals as low-energy configurations* (September 2026). [Author-deposited record](https://cvgmt.sns.it/paper/7988/); [full text](https://cvgmt.sns.it/document/11265/).
- **[R]** X. Blanc and M. Lewin, *The crystallization conjecture: a review* (2015). [Full text](https://arxiv.org/pdf/1504.01153).
- **[P]** Physics Commons founding registry, [official GitHub source](https://github.com/OpenRSI-Foundation/openrsi-physics/blob/main/data/commons_founding.json), entry with `no: 6135`, read 2026-12-11. Retrieved blob SHA: `235dd4bc72494b24b84271e7c87b444fcc0a6a2b` (blob identifier, not repository commit).

All named full texts were accessible during this audit; the Kreutz–Ziereis April PDF briefly failed on one direct reopen, but its previously retrieved complete text remained available. Relevant sections were examined rather than every proof in each long paper.
