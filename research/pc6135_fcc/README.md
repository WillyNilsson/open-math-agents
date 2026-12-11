# PC-6135: FCC crystallization for an open finite-range pair-potential class

Research direction: **Willy Nilsson**. Mathematical construction, writing, code and audits: **ChatGPT (GPT-6 Astra Pro)** with parallel ChatGPT agents. These audits are not independent human peer review.

## Current result

[OPEN_CLASS_THEOREM.md](OPEN_CLASS_THEOREM.md) gives a complete written candidate proof of FCC crystallization for a **nonempty relative open class of smooth finite-range radial pair potentials in three-dimensional free space**, with the equilibrium lattice spacing allowed to adjust. The new argument removes the previous requirement that every interacting FCC shell be an individual stationary point of the potential. Both shell values and shell slopes may vary.

For every potential in this sufficiently small neighborhood of the explicit baseline, the written theorem establishes finite-particle minimizer existence, a surface-order energy bound, and FCC local limits along a subsequence of every sequence of exact minimizers. No density, container or initial lattice is prescribed. For each fixed observation radius and tolerance, only `O(N^(2/3))` particle neighborhoods in an exact minimizer can fail the FCC test. For arbitrary configurations with `E(X_N)-e_N=o(N)`, without an input separation assumption, the exceptional fraction tends to zero and a particle-centered subsequence has the same unscaled FCC limit.

The word **open** is relative to the specified weighted `C^2` norm on smooth potentials supported below `2.20`. A nearby dilation normalizes the equilibrium FCC spacing and keeps the interaction range below `2.21 < sqrt(5)`. The perturbation radius has a terminating mathematical prescription but has not been evaluated. The result remains a deliberately designed potential class; physical applicability and novelty need external assessment.

[MANUSCRIPT.md](MANUSCRIPT.md) contains the baseline defect/rigidity proof, the explicit smooth potential, and the original engineered attractive-tail construction. The new theorem also permits a suitably weakened version of that strictly attractive infinite tail. It does not claim openness under arbitrary changes to long-range interactions.

## How the extension works

A weighted cell contains a center and its twelve FCC neighbors. The weights have two simultaneous properties: overlapping cells count each interacting FCC pair exactly once, and every cell force vanishes whenever the single FCC dilation derivative vanishes. Thus small perturbations need only be balanced at their equilibrium lattice scale.

[COERCIVITY.md](COERCIVITY.md) proves the explicit local estimate `dist_rigid(cell,FCC)^2 <= 3 D_cell`. Together with the complete pair-counting identity, it yields

```
|E_W(X) - |X| e_W| <= C ||W||_(C^2) D(X).
```

The original nonnegative defect absorbs this perturbation error, giving

```
E_U(X) >= |X| e_U + D(X)/2
```

for every separated configuration. The previously proved deletion budget extends the conclusion to arbitrary configurations. The complete proof includes the global counting step; it does not assume a common orientation for all local crystal patches.

## Verification

| Component | Current status |
|---|---|
| Open-class written theorem | Complete candidate argument; two separate ChatGPT audits checked its main analytic and counting steps |
| Local stiffness and weighted-cell arithmetic | Passed exact standard-library Python checks, including the complete-graph rigidity identity and all incidence coefficients |
| Supporting Lean theorems | **61 compiled and axiom audited** at `46668d9ab8c91408a2edd15d613d5f2248b4f16b` |
| Real geometry to finite enumeration | A new 16-theorem module proves that twelve independent-coded real roots force Gram determinant four |
| Weighted-cell Lean certificates | A new 15-theorem module verifies shell counts, common-neighbor counts, pair coverage and the force/pressure identity |
| Full analytic theorem in Lean | Not formalized |
| Physics Commons | [Issue #510](https://github.com/OpenRSI-Foundation/physics-commons/issues/510); initial automatic checker returned `valid:false` because `submission/Solution.lean` was missing; broader expert review and acceptance remain pending |
| Official checker scope | Planar 12–6 Lennard–Jones crystallization; the present 3D potential class does not solve that scoped milestone |

The [successful CI run](https://github.com/WillyNilsson/open-math-agents/actions/runs/48796947615) and [generated receipt](evidence/lean-verification.json) identify the exact proof sources and dependency versions. The downloaded artifact SHA-256 is `54d9db6fd2c9a36eab734745ed4d19d9ba8291c6eba763c68348005c27e6167a`; every formal-source hash in the receipt matches the files here. [LEAN_SCOPE.md](LEAN_SCOPE.md) separates the verified statements from the remaining written analytic steps. The audit rejects missing theorem names and nonstandard axioms. No crystallization conclusion is introduced as an axiom.

The local rigidity check also found a useful obstruction: the isolated nearest-neighbor FCC star has one extra infinitesimal deformation mode. The proof uses farther-shell penalties to remove it. A nearest-neighbor-only stiffness claim would have been insufficient.

## Reproduction

From this directory:

```sh
python3 verify_geometry.py
python3 verify_extensions.py
python3 verify_cell_weights.py
python3 verify_coercivity.py
python3 other_challenges/verify_eth_obstructions.py
lake exe cache get
lake build
python3 audit_lean.py
```

Lean `v4.35.0`, Mathlib and GitHub Actions dependencies are pinned. CI reruns on changes to proof sources, executable verifiers or their configuration; documentation-only edits do not trigger another proof build. [check_output.txt](check_output.txt) preserves the complete current generated build, axiom and exact-arithmetic outputs.

## Review materials and provenance

[PRIOR_ART_AUDIT.md](PRIOR_ART_AUDIT.md) and [PRIOR_ART_UPDATE.md](PRIOR_ART_UPDATE.md) compare primary sources. Prior pair-only FCC ground-state results, especially Sütő 2006, must be acknowledged. The claim submitted for assessment is the complete free finite-cluster theorem, its local-limit quantifiers, and the new relative open perturbation class. No first-ever or established-priority claim is made.

The analysis and bookkeeping reviews are [AUDIT_OPEN_CLASS_ANALYSIS.md](AUDIT_OPEN_CLASS_ANALYSIS.md) and [AUDIT_OPEN_CLASS_BOOKKEEPING.md](AUDIT_OPEN_CLASS_BOOKKEEPING.md). Their identified corrections were incorporated before publication.

Willy supplied a [shared discovery conversation](https://chatgpt.com/share/6b1c00eb-0eb8-83eb-8f16-e69a60cb5b65) for the Physics Commons trajectory requirement. Its contents and tool-output coverage could not be inspected with the available reader. [trace/README.md](trace/README.md) records that limitation; the link is not certified as a complete raw trajectory.

The initial submission body is archived in [SUBMISSION.md](SUBMISSION.md). The stronger update was [posted to Physics Commons](https://github.com/OpenRSI-Foundation/physics-commons/issues/510#issuecomment-7622916385), with review materials pinned to `c87942c54f9b11d62e88c70fb612cec7d1c73847`; its exact body is in [SUBMISSION_UPDATE.md](SUBMISSION_UPDATE.md) and its receipt is in [evidence/submission-update-receipt.json](evidence/submission-update-receipt.json). Current machine-readable status is [STATUS.json](STATUS.json). [other_challenges](other_challenges) retains bounded ETH explorations; no additional grand-challenge solution was obtained in that work.

Source package SHA-256: `9a780d8b598a87ff91199ec8d784992f5d280717f4f8b7bc3423090d2a512443`. See [PROVENANCE.json](PROVENANCE.json), [log.md](log.md) and [LICENSES.md](LICENSES.md).
