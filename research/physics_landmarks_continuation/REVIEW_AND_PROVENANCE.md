# Review, provenance and verification scope

**11 December 2026. Project direction: Willy Nilsson. Research: ChatGPT, GPT-6 Astra Pro.**

## Starting material

This continues `Physics_Landmarks_001.zip`, created on 11 December 2026 and supplied through the user's earlier Explore Physics Problems work. Its SHA-256 is:

`68cb854dbd9f3cfa557091ef03ba697334a55e500b19b6f8c207519e3836fd1c`

The source report was read in full. The original model definitions, audits and scripts for the five branches were inspected before extending them. That package recorded zero full landmark solutions, no Lean verification and no established novelty. This continuation does not revise those statuses by inference from passing numerical tests.

The target catalogue identifiers used here are PC2 (strong CP), PC109 (cosmological constant), PC141 (Yang–Mills), PC308 (measurement), and PC911 (glass). The source package's catalogue snapshot is a record of the selected targets; its labels are not treated as independent scientific certification.

## Division of research and independent review

Separate agents developed the measurement, vacuum and Yang–Mills branches. The Yang–Mills agent then developed the glass continuation. The coordinating agent developed the sharp strong-CP cutoff argument, read every final proof, independently checked the main algebra and logical hypotheses, and ran all six scripts.

| Result | Independent checks retained |
|---|---|
| Sharp sector cutoff | Yang–Mills agent rederived the uniform tail step, angular supremum, sign, logarithmic window and normalization; separately evaluated the constants. Its audit is in `strong_cp/AUDIT_SHARP_CUTOFF_YM_AGENT.md`. |
| Full measurement dynamics | Coordinating agent checked the source optimality, spectral inequality, fast-variable elimination and entropy factors. Vacuum agent independently repeated the estimates, including a one-qubit normalization check; see `measurement/INDEPENDENT_DYNAMICS_AUDIT.md`. |
| Conventional radion | Coordinating agent checked the reduction, dimensional coefficients, stationary-point derivative and interval tails. Measurement agent independently checked the full calculation and reran the global certificate; see `vacuum/INDEPENDENT_RADION_AUDIT.md`. |
| Finite matrix gap envelope | Coordinating agent checked the polynomial-space moment realization through degree 2n+1, the continuous-tail construction, cyclicity and the singular-boundary exception. The rational verifier was rerun independently. |
| Fast-swap East model | Coordinating agent independently derived the weighted-gradient killing rate, checked the exact Poisson solution, fixed-size limit, inverse-operator bound and strict-acceleration argument. The measurement agent independently checked both gradient boundary rows, the spectral bound, semigroup and inverse-generator limits, finite-rate estimate and strict acceleration; it found no substantive gap. Symbolic and rational full-generator checks passed. |

These are internal AI audits. They are not human peer review, external acceptance or proof-assistant verification. Review corrections included explicit uniformity in the cutoff proof, the distinction between local bracket uniqueness and global uniqueness of the radion minimum, an explicit real-field assumption in the measurement Hamiltonian, and an explicit N>=2 qualifier on the glass formulas using a nonempty fast-swap subspace.

## What the six scripts verify

1. `strong_cp/verify_sharp_cutoff.py`: 100-digit Bessel-tail diagnostics for 20 slope cases and four critical-window cases, sampled angular checks, and four independent direct Fourier-sum comparisons. Ordinary multiprecision arithmetic is used, not directed interval arithmetic. The theorem's all-angle and asymptotic statements are proved in the note.
2. `yang_mills/verify_matrix_gap_envelope.py`: exact noncommuting matrix moments, positive rational minors, restored finite moments after adding a continuous spectral component, joint Krylov ranks and a boundary exception. The general representation theorem is a written proof.
3. `measurement/verify_local_sources.py`: exact integer/Fraction checks of odd-cycle inequalities, concrete balanced source architectures and the sharp bow-tie obstruction. The arbitrary-size result is proved analytically.
4. `measurement/verify_full_dynamics.py`: exact effective-generator and hypercube identities, with 48 floating matrix-exponential comparisons and four finite spectral examples. Floating matrix computations are diagnostics, not interval certificates.
5. `vacuum/verify_radion_completion.py`: directed interval arithmetic, with explicit analytic bounds on all omitted windings, for the local vacuum bracket and global density threshold. The two infinite parts of the radius domain are controlled analytically. Correctness of `mpmath.iv` is trusted.
6. `glass/verify_fast_swap.py`: symbolic arbitrary-index identities, exact count-sector enumeration through N=8, and rational Poisson solves for small full chains at five swap rates. The arbitrary-N and singular-limit statements have separate written proofs.

The coordinating local run passed all six checks using Python 3.12.16, NumPy 2.3.5, SciPy 1.17.0, SymPy 1.14.0 and mpmath 1.3.0. `verification/verification_summary.json` records source hashes, output hashes, dependency versions and the actual execution timestamp. These values document a reproducible check, not a landmark completion.

## Clean-environment reproduction

The workflow `.github/workflows/landmark-model-checks.yml` runs the same runner on the dedicated research branch. The action revisions were resolved from their official repositories before use:

| Action | Pinned commit |
|---|---|
| actions/checkout v4 | `11d5960a326750d5838078e36cf38b85af677262` |
| actions/setup-python v5 | `a26af69be951a213d495a4c3e4e4022e16d87065` |
| actions/upload-artifact v4 | `ea165f8d65b6e75b540449e92b4886f43607fa02` |

The workflow requests read-only repository permissions, installs the four pinned numerical dependencies, and retains check transcripts and result JSON files. [Run 48806222472](https://github.com/WillyNilsson/open-math-agents/actions/runs/48806222472) completed successfully for commit `21227c20c6bd4980d3a37aaf593e922f56bfd089`, and all six PASS lines were retrieved from its job log. The [receipt](verification/GITHUB_ACTIONS_RECEIPT.md) records the exact run, dependencies and artifact digest. The subsequent documentation-only commit leaves every checked mathematical script and the workflow unchanged.

## Literature and source boundaries

Every branch links primary prior work and distinguishes an independently supplied proof from a theorem invoked only by citation. Established ingredients include Bessel asymptotics, matrix moment constructions, covariance decomposition, strong-measurement limits, birth–death gradient bounds, and Casimir stabilization. The searches were targeted and do not establish priority.

Several primary PDFs were read through the research tools, while some source endpoints were inaccessible. The affected notes state the limitations. Downloaded third-party paper files used during research are excluded from this publication; citations link to their authors or publishers instead.

## Scientific and submission status

- Full Physics Commons landmarks resolved by this continuation: **zero**.
- New Lean formalizations in this continuation: **zero**.
- Completed written results: the scoped theorems and conditional diagnostics described in the five notes.
- External scientific acceptance: **none claimed**.
- Publication: research notes and reproducible calculations in the user's GitHub repository, on `research/landmark-completion-audit-20261211`.

The separate FCC crystallization submission has its own manuscript, supporting Lean files, checker history and review status. None of those constitute verification of the different results in this directory.
