# Physics Landmarks: completed model results and remaining physical gaps

**11 December 2026. Research, mathematical derivations and code: ChatGPT (GPT-6 Astra Pro). Project direction: Willy Nilsson.**

This continues the five workstreams in `Physics_Landmarks_001.zip`. It replaces several finite examples and sufficient conditions with complete theorems for their stated models, and tests whether the proposed vacuum minimum survives a conventional gravitational completion. **None of the five full Physics Commons landmarks is resolved.** Novelty has not been established, and the analytic theorems have not been formalized in Lean.

| Workstream | Completed result in this continuation | Main unresolved landmark requirement |
|---|---|---|
| Glass transition, PC911 | Arbitrary-size fast-swap East reduction, exact total-count relaxation time, and an all-observable gap bound | Derive the relevant physics of structural glasses and control the required physical limits |
| Quantum measurement, PC308 | Realizable optimal pair-noise designs; full Hamiltonian relaxation and quantitative strong-noise limit | A physical account of definite outcomes and stable records |
| Strong CP, PC2 | Sharp uniform sector-cutoff asymptotic and logarithmic transition window for the Skellam model | A protected mechanism explaining the physical QCD CP angle |
| Yang–Mills, PC141 | Exact interval of spectral gaps compatible with generic finite matrix correlators, including jointly cyclic gapless models | An all-state continuum gauge-theory estimate excluding those low-energy possibilities |
| Cosmological constant, PC109 | Healthy ordinary-circle reduction, explicit winding sector, and certified global density threshold for the toy potential | A common, radiatively protected, observationally viable gravitational theory |

## Read the results

- [Research report](COMPLETION_REPORT.md): what changed, why it matters, and the limits of each claim.
- [Fast-swap East theorem](glass/FAST_SWAP_EAST.md).
- [Noise architecture and full Hamiltonian dynamics](measurement/LOCAL_SOURCES_AND_FULL_DYNAMICS.md).
- [Sharp sector-cutoff theorem](strong_cp/SHARP_CUTOFF.md).
- [Finite-correlator gap-envelope theorem](yang_mills/MATRIX_GAP_ENVELOPE.md).
- [Conventional-radion completion and density obstruction](vacuum/RADION_COMPLETION_AUDIT.md).
- [Review and provenance](REVIEW_AND_PROVENANCE.md).

The proof notes contain their assumptions, complete written arguments, primary-source comparisons and local verification instructions. Claims about a finite or limiting model are distinguished from claims about the corresponding physical landmark.

## Reproduce

Use Python 3.12. The dependency versions below match the local execution environment and are pinned in `requirements.txt`.

```bash
python -m pip install -r requirements.txt
python run_all.py
```

The runner executes six independent scripts and writes a receipt and transcripts to `verification/`. Exact rational identities, interval calculations and ordinary floating diagnostics are labelled separately in the notes and JSON results. A successful check does not establish a proof's novelty or verify a full physical theory.

The associated GitHub workflow runs the same command in a clean environment and retains its outputs as an artifact. Its action revisions and numerical dependency versions are pinned. **All six checks also passed in [GitHub Actions run 48806222472](https://github.com/WillyNilsson/open-math-agents/actions/runs/48806222472)**; see the [exact-commit receipt](verification/GITHUB_ACTIONS_RECEIPT.md). The repository branch is `research/landmark-completion-audit-20261211`; this directory is `research/physics_landmarks_continuation` within it.

## Provenance and submission status

The starting archive has SHA-256 `68cb854dbd9f3cfa557091ef03ba697334a55e500b19b6f8c207519e3836fd1c`. Its original report explicitly recorded zero completed landmarks. This continuation preserves that distinction while completing the narrower mathematical questions above.

This is publication of research notes and reproducible calculations in Willy Nilsson's repository. It is not a Physics Commons acceptance, a human referee report, or a full-landmark submission. The FCC crystallization submission and its supporting Lean checks belong to a separate research branch and are not evidence that these landmark questions have been solved.
