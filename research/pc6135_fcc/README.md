# PC-6135: smooth radial pair interactions selecting FCC

Research direction: **Willy Nilsson**. Mathematical construction, writing, code and audits: **ChatGPT (GPT-6 Astra Pro)** with parallel ChatGPT agents. These audits are not independent human peer review.

This directory contains a complete written candidate proof for an engineered family of three-dimensional smooth radial pair potentials. It does not claim that Physics Commons has accepted a solution, that the full theorem has been formally verified, or that planar Lennard–Jones crystallization has been solved.

## Main result

[MANUSCRIPT.md](MANUSCRIPT.md) constructs a family with a repulsive core, attractive minimum and an eventually strictly negative smooth tail. For every rational well half-width `0 < w <= 1/100`, the written theorem establishes:

- Attainment of the free-space minimum for every finite particle number, without a prescribed density or container.
- Surface-order energy excess: `0 <= e_N - N e_* <= C N^(2/3)`.
- A particle-centered subsequential FCC limit for every sequence of minimizers.
- At each fixed observation radius and tolerance, at most `O(N^(2/3))` exceptional particle neighborhoods in an exact minimizer.
- The same qualitative local crystallization for arbitrary configurations with `E(X_N)-e_N = o(N)`, without a minimum-separation assumption.
- A bulk energy gap greater than `1/25` above FCC for ideal unit-spaced HCP. Relaxed or strained HCP is not covered by that numerical gap.

The strengthened argument deletes crowded particles at a uniformly positive energy cost. Its exact budget bounds both the retained geometric defect and the number of removed particles. For every finite configuration, the number of bad local neighborhoods is bounded by a constant times `E(X)-|X|e_*`. See Sections 4 and 7 and [DELETION_EXTENSION.md](DELETION_EXTENSION.md).

The finite-range corollary has an explicit potential formula. The infinite attractive tail uses positive constants specified by terminating real quantifier elimination; those large computations have not been executed. The theorem preserves exact shell values and does not establish an unrestricted open perturbation class or experimental realizability. Different local crystal orientations remain possible.

## Verification

| Component | Status and scope |
|---|---|
| Written theorem | Complete candidate proof; separate ChatGPT audits found no fatal gap |
| Original and independent exact geometry checks | Passed; rational arithmetic, Gram cases, packing constants, HCP enumeration and gap |
| Supporting Lean theorems | All 30 compiled and axiom audited at `a44c019a04e0baa3f2fc650af68061ec8a00770f`, including the three deletion-budget lemmas |
| Full analytic theorem in Lean | Not formalized |
| Official PC-6135 checker | Not run; registry scopes it to planar 12–6 Lennard–Jones crystallization |
| Physics Commons submission | [Issue #510](https://github.com/OpenRSI-Foundation/physics-commons/issues/510) is open as a partial-result preliminary review request; no acceptance or review verdict yet |

The [successful CI run](https://github.com/WillyNilsson/open-math-agents/actions/runs/48787457952) and [generated receipt](evidence/lean-verification.json) identify the exact proof sources and dependency versions. [LEAN_SCOPE.md](LEAN_SCOPE.md) explains what the supporting formalization proves. The audit rejects missing theorem names and nonstandard axioms; no crystallization theorem is inserted as an axiom.

## Reproduce the checks

From this directory:

```sh
python3 verify_geometry.py
python3 verify_extensions.py
python3 other_challenges/verify_eth_obstructions.py
lake exe cache get
lake build
python3 audit_lean.py
```

Lean `v4.35.0`, Mathlib and GitHub Actions dependencies are pinned. CI reruns on changes to proof sources, executable verifiers or their configuration; documentation-only edits do not trigger a new proof build.

## Review materials and limits

[PRIOR_ART_AUDIT.md](PRIOR_ART_AUDIT.md) acknowledges prior pair-only FCC work, including Sütő 2006. The potential contribution is the full combination of unrestricted finite-cluster minimizers, endogenous density, local-limit quantifiers and attractive-tail conditions. Novelty requires further expert assessment.

[trace/README.md](trace/README.md) discloses an intake limitation: the complete raw AI conversation trajectory is unavailable. The preserved source package, activity log and reproducible code are not presented as a substitute for the full trajectory requested for grand challenges.

[other_challenges](other_challenges) contains exploratory ETH obstruction and certificate results and status notes for other targets. No additional grand-challenge solution is claimed.

Source package SHA-256: `9a780d8b598a87ff91199ec8d784992f5d280717f4f8b7bc3423090d2a512443`. See [PROVENANCE.json](PROVENANCE.json), [log.md](log.md) and [LICENSES.md](LICENSES.md).


The posted issue body is archived in [SUBMISSION.md](SUBMISSION.md), and its publication receipt is in [evidence/submission-receipt.json](evidence/submission-receipt.json). The submission pins the review materials to commit `77a3bdb4ec440f7edf3625abc2d50d9c96ae0705`; this later status update does not alter the theorem or formal sources.
