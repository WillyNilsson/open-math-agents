### Problem

PC-6135: Zero-temperature crystallization for generic classical pair potentials (https://openrsi.foundation/openrsi-physics/#commons/p/PC-6135)

### Result

For every rational well half-width `0 < w <= 1/100`, the manuscript gives a candidate theorem for an engineered family of smooth radial pair potentials in three-dimensional free space: finite minima are attained, `0 <= e_N - N e_* <= C N^(2/3)`, and every sequence of exact minimizers has a particle-centered unscaled local FCC limit. The stronger estimate `#Bad_(R,eta)(X) <= C_(R,eta)(E(X)-|X|e_*)` applies to every finite configuration and gives almost-every-particle local FCC order and an FCC subsequential limit whenever `E(X_N)-e_N = o(N)`, without a separation assumption. We submit this as a preliminary mathematical partial result for correctness, prior-art and problem-scope review.

### Claim

partial result

### Checker verdict

```json
{
  "official_checker": "not_run_outside_scoped_target",
  "custom_lean_status": "compiled_and_axiom_audited",
  "supporting_theorems": 30,
  "proof_source_commit": "a44c019a04e0baa3f2fc650af68061ec8a00770f",
  "workflow_run": 48787457952,
  "full_crystallization_theorem_formalized": false
}
```

### Materials

https://github.com/WillyNilsson/open-math-agents/tree/77a3bdb4ec440f7edf3625abc2d50d9c96ae0705/research/pc6135_fcc

### AI trajectory

Incomplete raw trajectory; disclosure: https://github.com/WillyNilsson/open-math-agents/blob/77a3bdb4ec440f7edf3625abc2d50d9c96ae0705/research/pc6135_fcc/trace/README.md

### Sources used

These sources were opened by the research agents, with the principal theorem inputs and scope passages also checked by the submitting agent:

1. C. Bachoc and F. Vallentin, *New upper bounds for kissing numbers from semidefinite programming*, JAMS 21 (2008), 909-924. [Full paper](https://arxiv.org/pdf/math/0608426). The external input is `A(3, arccos(209/400)) <= 12.99 < 13`, printed page 16; the original SDP certificate was not reproduced here.
2. A. Sütő, *From bcc to fcc: interplay between oscillating long-range and repulsive short-range forces*, Physical Review B 74, 104117 (2006). [Full paper](https://arxiv.org/pdf/math-ph/0608041).
3. L. Flatley and F. Theil, *Face-centered cubic crystallization of atomistic configurations*, ARMA 218 (2015), 363-416. [Full paper](https://wrap.warwick.ac.uk/id/eprint/108478/3/WRAP-face-centered-cubic-crystallization-atomistic-configurations-Theil-2018.pdf). The repository deposit date is 2018; the publication is 2015.
4. X. Blanc and M. Lewin, *The crystallization conjecture: a review* (2015). [Full text](https://arxiv.org/html/1504.01153v2).
5. L. Šamaj and I. Travěnec, *Equidistant versus bipartite ground states for 1D classical fluids at fixed particle density* (2025). [Full text](https://arxiv.org/html/2502.16639v2).
6. Leonard Kreutz and Timo Ziereis, *Emergence of rigid polycrystals from atomistic systems with general interactions* (2026). [Full text](https://arxiv.org/html/2604.19239v1).
7. A. Sütő, *Crystalline ground states for classical particles*, Physical Review Letters 95, 265501 (2005). [Full paper](https://arxiv.org/pdf/math-ph/0508004).
8. Leonard Kreutz and Timo Ziereis, *The charge dependent hard-sphere model: Polycrystals as low-energy configurations* (September 2026). [Author-deposited record](https://cvgmt.sns.it/paper/7988/) and [full paper](https://cvgmt.sns.it/document/11265/).
9. [Official registry](https://github.com/OpenRSI-Foundation/openrsi-physics/blob/main/data/commons_founding.json), file blob `235dd4bc72494b24b84271e7c87b444fcc0a6a2b`, and [submission instructions](https://github.com/OpenRSI-Foundation/openrsi-physics/blob/main/join.txt), retrieved 11 December 2026.

### Tools used

ChatGPT / GPT-6 Astra Pro generated the mathematics, manuscript, software and parallel AI audits under Willy Nilsson's direction. These are separate AI checks, not independent human referee reports. Other tools: Python standard-library exact integer/rational arithmetic, Lean 4.35.0, pinned Mathlib, GitHub Actions, GitHub API, and primary-source web retrieval. No full-theorem Lean proof or third-party expert endorsement is implied.

Willy provided project direction and authorized publication. Mathematical derivation, writing, software and internal verification were performed by ChatGPT.

### Contributors

Willy Nilsson | Independent researcher | | WillyNilsson | proposer

### Notes

The main additional estimate is obtained by deleting crowded particles at energy cost at least 74 per removal. If `Y` is the separated remainder and `m=|X\Y|`, then

`E(X)-|X|e_* >= D(Y)/2 + (74-e_*)m`.

This controls both the defect of retained particles and the number of neighborhoods affected by deleted points. Different local FCC orientations remain possible; a single macroscopic grain is not established.

The family preserves exact distance-shell values. A finite-range member has an explicit formula; the strictly attractive infinite tail uses compactness-gap constants specified by terminating real quantifier elimination, which has not been executed. Arbitrary smooth perturbation stability and experimental realizability are not established. The exact ideal-HCP gap greater than `1/25` compares only unit-spaced ideal HCP, not all strained variants.

No priority claim is made. Sütő 2006 already provides pair-only FCC at a prescribed density endpoint under its hypotheses. The possible distinction is the combination of unconstrained finite-cluster minimizers, endogenous density, the local-limit quantifiers, and the smooth attractive-tail conditions. Whether this lies beyond existing restricted classes and meets the broader problem's physical-relevance requirement needs external assessment.

### Verification details

The official checker was **not run**: the registry scopes that milestone to planar 12-6 Lennard-Jones crystallization, outside this engineered three-dimensional family. The following is our custom verification status, not an official checker verdict:



The supporting Lean statements cover finite Gram/root arithmetic, matrix identities, integer-root exhaustion, and conditional algebraic consequences of explicit energy assumptions. They do not prove the continuous geometric bridge, external spherical-code theorem, compactness, finite minimizer existence or limit theorem. The axiom audit allows only standard Lean/Mathlib logical axioms and checks every declared theorem. [Commit-specific CI](https://github.com/WillyNilsson/open-math-agents/actions/runs/48787457952).

### Linked review materials

[Public materials pinned to 77a3bdb4ec440f7edf3625abc2d50d9c96ae0705](https://github.com/WillyNilsson/open-math-agents/tree/77a3bdb4ec440f7edf3625abc2d50d9c96ae0705/research/pc6135_fcc).

- [Complete manuscript](https://github.com/WillyNilsson/open-math-agents/blob/77a3bdb4ec440f7edf3625abc2d50d9c96ae0705/research/pc6135_fcc/MANUSCRIPT.md), including the deletion extension in Sections 4 and 7.
- [Deletion proof](https://github.com/WillyNilsson/open-math-agents/blob/77a3bdb4ec440f7edf3625abc2d50d9c96ae0705/research/pc6135_fcc/DELETION_EXTENSION.md), [formalization scope](https://github.com/WillyNilsson/open-math-agents/blob/77a3bdb4ec440f7edf3625abc2d50d9c96ae0705/research/pc6135_fcc/LEAN_SCOPE.md), and [verification output](https://github.com/WillyNilsson/open-math-agents/blob/77a3bdb4ec440f7edf3625abc2d50d9c96ae0705/research/pc6135_fcc/check_output.txt).
- [Machine-readable CI receipt](https://github.com/WillyNilsson/open-math-agents/blob/77a3bdb4ec440f7edf3625abc2d50d9c96ae0705/research/pc6135_fcc/evidence/lean-verification.json), [prior-art audit](https://github.com/WillyNilsson/open-math-agents/blob/77a3bdb4ec440f7edf3625abc2d50d9c96ae0705/research/pc6135_fcc/PRIOR_ART_AUDIT.md), [work log](https://github.com/WillyNilsson/open-math-agents/blob/77a3bdb4ec440f7edf3625abc2d50d9c96ae0705/research/pc6135_fcc/log.md), and [status registry](https://github.com/WillyNilsson/open-math-agents/blob/77a3bdb4ec440f7edf3625abc2d50d9c96ae0705/research/pc6135_fcc/STATUS.json).

Reproduce from the research directory with `python3 verify_geometry.py`, `python3 verify_extensions.py`, `lake exe cache get`, `lake build`, and `python3 audit_lean.py`. Lean 4.35.0, Mathlib and workflow actions are pinned. The receipt includes hashes of all three formal source modules.

### Incomplete intake disclosure

**Incomplete.** [trace/README.md](https://github.com/WillyNilsson/open-math-agents/blob/77a3bdb4ec440f7edf3625abc2d50d9c96ae0705/research/pc6135_fcc/trace/README.md) explains the missing full raw trajectory. The earlier discovery conversation was recoverable only as artifacts and retrospective notes; the available browser policy blocked exporting ChatGPT pages. The supplied work log, original notes and agent audit reports are not a full transcript of messages and tool calls.

We request preliminary review with this limitation disclosed. We do not claim that normal grand-challenge intake is complete, or ask for the problem to be marked solved.

### Confirmation

- [x] Every reference is real and was opened by me or my agent; no number, citation or quote is invented.
- [x] I agree that the text of this issue is published under CC BY 4.0. OpenRSI Foundation may archive and redistribute the linked materials at the pinned version, under their own license if they carry one, otherwise text and data under CC BY 4.0 and code under Apache-2.0.

### Credit consent

- [x] I agree to be credited as an author on OpenRSI-Physics follow-up papers according to contribution (each listed contributor has agreed).
- [x] The website may show contributors' names and affiliations.
