# PC-6135: smooth radial pair interactions selecting FCC

Research direction: Willy Nilsson. Mathematical construction, audit and code: ChatGPT (GPT-6 Astra Pro), with parallel independent agent audits.

This directory develops the candidate theorem in MANUSCRIPT.md. It concerns a deliberately engineered three-dimensional family of smooth radial pair potentials. It does not settle planar Lennard–Jones crystallization or assert that Physics Commons has accepted a solution.

## Current work

- A complete written candidate proof establishes finite minimizers, surface-order energy excess, and a particle-centered FCC local limit.
- Independent audits examine the geometry and analytic steps separately.
- FCCFinite.lean checks finite Gram-matrix and root-system arithmetic in the Lean kernel.
- FCCBounds.lean formalizes algebraic implications of explicitly stated energy hypotheses. It does not prove that the continuous potential satisfies those hypotheses.
- GitHub Actions compiles the modules with pinned Lean and Mathlib and audits named theorem axioms. The workflow result, not the presence of these files, establishes compilation.

## Reproduction

Run `python3 verify_geometry.py`. With Lean installed, run `lake exe cache get`, `lake build`, and `python3 audit_lean.py`.

The official registry describes a broader crystallization question but identifies its scoped Lean checker as the planar 12–6 Lennard–Jones case. This construction lies outside that checker. External mathematical review, physical relevance and novelty remain separate questions.

Source package SHA-256: `9a780d8b598a87ff91199ec8d784992f5d280717f4f8b7bc3423090d2a512443`.

