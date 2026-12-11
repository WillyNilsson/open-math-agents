# Physics Commons portfolio screening and one completed finite target

## Outcome

The strongest immediately completable target found in this screening was
**PC-000253**, the finite 15-qubit tetrahedral syndrome-barrier milestone.
It is now complete: the exact optimum is four, with a three-flip upper path
and a five-configuration lower cut. The unchanged released checker returned
`valid: true`, level A, L3, score four and bounds `[4,4]`.
The proof, certificate and independent programs are in
[PC253 package](../PC-000253/finite-barrier-2026-12-11/README.md). An independent Lean
formalization is in [its Lean proof](../PC-000253/finite-barrier-2026-12-11/lean/README.md).

This is a full resolution of the registered finite milestone. The catalog's
larger question about finite-temperature self-correction remains open to this
work. The distinction is essential: a successful bounded certificate can be
a useful contribution without resolving the physics suggested by a broad
catalog title.

## Ranked continuation targets

The following table separates finite completion opportunities from more
general mathematical research. Each title and advertised milestone was
checked in the official catalog. Exact-title searches of current Commons
issues found no matching submission for these six targets at the screening
time, before any submission of our PC253 result. This is a search result,
not a scientific priority claim.

| Priority | Target and advertised scope | Reason to pursue it | Principal remaining risk |
|---|---|---|---|
| 1 — completed | **PC-253**, 15-qubit tetrahedral Z-face syndrome barrier | Exact finite problem; small all-path certificate, direct physical normalization and a reusable graph-cut argument | Broader self-correction is not implied |
| 2 — bounded formalization | **PC-238**, formalize Lemma 56 of Aaronson–Arkhipov for an iid standard complex Gaussian matrix | A complete known mathematical proof exists; a full formal result is realistic and supports random-matrix methods | Gaussian integration and permutation-cycle combinatorics must be formalized; this would not resolve the permanent hardness conjecture |
| 3 — bounded spectral computation | **PC-252**, certified spectral barrier for the open 3×3×3 Bacon–Shor cube under Z flips | Closely related to PC253 but genuinely tests noncommuting spectral energies | Sector ground energies need rigorous enclosures, not floating-point eigenvalues or a syndrome surrogate |
| 4 — bounded stabilizer problem | **PC-251**, logical Pauli basis and a path-barrier lower certificate for the periodic L=7 Xu–Xu code | Finite binary algebra and separating certificates reuse our methods | The physical state space is vastly larger; a scalable cut or syndrome quotient is needed |
| 5 — general algebraic theorem | **PC-3060**, a finite affine-energy test for the full even-ring AKLT tower at each fixed range | A constructive finite-dimensional characterization would apply to all sufficiently large sizes and all tower levels | The exact size threshold, completeness of the finite test and exceptional lengths must be proved; no completed route is asserted |
| 6 — general dynamics theorem | **PC-5540**, uniform joint time/Rényi-index upper bounds for arbitrary finite-range chains | Most compatible with the user's preference for broad results; builds on entanglement propagation rather than one engineered example | Requires new uniform estimates for all allowed Hamiltonians and arbitrarily small Rényi index; our free-chain examples do not prove this |

For PC238, the mathematical target is the known identity

\[
\mathbb E\left[\left(\frac{|\operatorname{per}X|^2}{n!}\right)^2\right]=n+1.
\]

It follows by expanding the fourth moment, using Gaussian rotational symmetry,
and counting two-colored permutation cycles. The identity and its proof are
Aaronson and Arkhipov's Lemma 56; our potential contribution would be complete
formal verification with proper attribution. The broader complexity conjecture
is a different question. The precise registered formal interface still needs
inspection before estimating the actual formalization effort.

For the broad scientific continuation, PC5540 is the most natural direction
of these six. For another bounded checker completion, PC252 or PC251 should
be inspected first. Neither is represented here as already solved or as a
guaranteed short task.

## Results excluded to avoid duplicate claims

The catalog's `open` field is not a reliable guide to current submission
status. Current issue evidence ruled out several initially attractive
choices as fresh targets:

- **PC2620** already has accepted, checker-passed issue
  [334](https://github.com/OpenRSI-Foundation/physics-commons/issues/334).
  We examined an independent one-orbital loss-only construction but did not promote it as a new target. That working derivation is not part of this completed-results package.
- **PC5536**, **PC6847**, **PC1363**, **PC6117**, and **PC870** have accepted
  checker-passed submissions
  [261](https://github.com/OpenRSI-Foundation/physics-commons/issues/261),
  [408](https://github.com/OpenRSI-Foundation/physics-commons/issues/408),
  [237](https://github.com/OpenRSI-Foundation/physics-commons/issues/237),
  [262](https://github.com/OpenRSI-Foundation/physics-commons/issues/262), and
  [457](https://github.com/OpenRSI-Foundation/physics-commons/issues/457).
- **PC346** already has accepted written issue
  [71](https://github.com/OpenRSI-Foundation/physics-commons/issues/71).
  Its newer scoped formal milestone should not be confused with a first
  reconstruction result.
- **PC1815** has a related proposed finite-menu criterion in
  [380](https://github.com/OpenRSI-Foundation/physics-commons/issues/380),
  including an erasure-channel reduction considered during screening. Its live labels include `needs-review` and `checker-failed`; acceptance is not inferred. We did not independently certify that submission and did not pursue a duplicate argument.
- **PC4440:** an exact interface audit excludes our existing long-period
  synthesis construction as a solution of its registered task. No complete
  counterexample or implication proof is claimed. The mathematical
  observation about long-period synthesis remains a statement about its own
  control model.

## Evidence and sources

The compact metadata and public issue-query results are saved in
[candidate_metadata.json](candidate_metadata.json) and
[issue_status_evidence.json](issue_status_evidence.json). These files contain
metadata and brief assessment, not copied problem statements or restricted
task files.

- Official catalog snapshot:
  <https://github.com/OpenRSI-Foundation/openrsi-physics/blob/ad3b4bbf2bda0bf6ddfcd244c38c269f23b724f5/data/commons_founding.json>.
- Submission and verification guidance:
  <https://github.com/OpenRSI-Foundation/physics-commons/blob/main/join.txt>.
- Aaronson–Arkhipov primary paper, Lemma 56:
  <https://arxiv.org/pdf/1011.3245>, pp. 73–74 in the original v1 PDF.
- Daguerre–Kim primary code geometry, Tables IV/V:
  <https://arxiv.org/pdf/2410.07327v3>.
- Spectral small-incremental-entangling source for PC5540:
  <https://arxiv.org/abs/2509.12014>.
- Bacon's primary subsystem-code paper for PC252:
  <https://arxiv.org/pdf/quant-ph/0506023>.
- The catalog's Xu–Xu source for PC251:
  <https://arxiv.org/abs/2605.10943>.
- The catalog's scar-commutant source for PC3060:
  <https://doi.org/10.1103/PhysRevX.14.041069>.

The final three sources are catalog-linked continuation references; no claim
of having checked their full technical proofs is made in this screening.

## Attribution

Willy Nilsson directed the research. ChatGPT performed the screening,
mathematics, implementation and verification, with independent agent review.
Prior constructions and pending submissions are credited explicitly. This
portfolio supports multiple carefully scoped contributions; it is not a
claim that a collection of finite benchmarks resolves the associated
landmark physics problems.

A focused quantitative assessment and a proved elementary spectral-counting lemma are in [NEXT_BROAD_TARGET.md](NEXT_BROAD_TARGET.md). The hard interacting-dynamics hypothesis remains open to this work.
