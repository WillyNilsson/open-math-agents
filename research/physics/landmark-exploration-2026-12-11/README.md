# Landmark exploration: a precise next target and a completed assumption audit

## Recommendation

The strongest next exploratory fit is **PC-000005, Black hole information paradox**, approached through operational quantum information: specify a physically justified input space, the radiation channel, and one decoder that works for every input, including inputs entangled with an external reference. Our finite-matrix and formal-verification work transfers naturally to that language. A substantial result would have to derive recovery, or a genuine obstruction to recovery, from assumptions established for an evaporating gravitational model. Re-proving an abstract information theorem alone would not meet the landmark statement.

I examined the official public catalog and completed a concrete audit of a tempting but invalid inference: **locally thermal radiation does not imply global information loss**. The accompanying Lean file verifies exact identities for an established three-qutrit secret-sharing code. The research note also derives a sharp, model-independent obstruction to combining globally input-independent radiation with accurate recovery. The latter is a written mathematical argument; it is not covered by this Lean certificate. Neither is claimed as a new physical resolution or a new secret-sharing construction.

## Verified catalog and shortlist

The live `openrsi-physics` Git tree was `ad3b4bbf2bda0bf6ddfcd244c38c269f23b724f5`. Its public founding catalog has 1,950 entries, including 13 with `tier: landmark`. The existing local 5,207,196-byte catalog matched the live Git blob SHA-1 `235dd4bc72494b24b84271e7c87b444fcc0a6a2b`. This checks the current catalog snapshot; it does not independently certify every scientific status recorded in it. The catalog's `generated` field is 2026-12-04, while some individual `checked` fields are later.

Primary metadata sources: [pinned full public catalog](https://github.com/OpenRSI-Foundation/openrsi-physics/blob/ad3b4bbf2bda0bf6ddfcd244c38c269f23b724f5/data/commons_founding.json), [official compact problem index](https://github.com/OpenRSI-Foundation/physics-commons/blob/main/problems/index.json), and [participation and verification guidance](https://github.com/OpenRSI-Foundation/physics-commons/blob/main/join.txt). The accompanying JSON contains only compact metadata and source links, not copied problem statements.

| Target | Current catalog classification | Why it belongs on this shortlist | Main obstacle to a full result |
|---|---|---|---|
| [PC-000005: Black hole information paradox](https://openrsi.foundation/openrsi-physics/#commons/p/PC-5) | Landmark; partially resolved; expert review; E3; checked 2026-11-29 | General channel and recovery statements can be precise, independently checkable, and useful across candidate models. The completed audit already distinguishes local thermal observations from an operational loss-of-information claim. | The radiation channel and its approximation error must come from gravitational dynamics. A finite-dimensional code is an illustration of logical possibilities, not a model of evaporation. |
| [PC-000141: Yang–Mills existence and mass gap](https://openrsi.foundation/openrsi-physics/#commons/p/PC-141) | Landmark; partially resolved; expert review; E3; checked 2026-11-29 | This is the cleanest long-term target for a fully general mathematical theorem: a rigorous four-dimensional theory for every compact simple gauge group, with a positive physical mass gap. | Existence of the continuum theory, its required axioms and short-distance structure, nontriviality, and the gap must be established together. Finite-lattice spectral computations do not supply those bridges. |
| [PC-000308: The quantum measurement problem](https://openrsi.foundation/openrsi-physics/#commons/p/PC-308) | Landmark; disputed; expert review; E3; checked 2026-11-29 | Precise rules, explicit quantifiers and an assumption audit are valuable. Finite-matrix proofs can test whether a proposed mechanism actually produces the claimed records and probabilities. | A theorem about reduced density matrices or decoherence does not by itself specify a universally applicable account of individual outcomes. Competing interpretations do not share one agreed mathematical target. |

All three entries have `has_checker: false` in the compact index; the full catalog says `verification: expert`. The public guidance defines this as review of the written argument, without a machine checker. A supporting Lean theorem can strengthen a submission but does not replace that review. The shortlist uses public statements and papers; no gated task package was accessed or copied for this exploration.

Two nearby names require especially careful status handling. The catalog labels **PC-000713**, the broader Navier–Stokes alternatives, `solved`, with a note about forced breakdown and independent replay; it labels **PC-000964**, unforced whole-space Navier–Stokes, `disputed`. These are catalog reports, not a fresh audit of the underlying claims. I would not frame either as an untouched open problem or invest in it before checking the competing releases. The other landmark entries largely require new empirical mechanisms or much wider physical theory, making them less direct extensions of the current formal-mathematics capability.

## What was completed here

`LocalThermalCode.lean` implements the code of Cleve, Gottesman and Lo, with explicit attribution to their [1999 paper](https://arxiv.org/abs/quant-ph/9901025). It uses complex matrices indexed by three elements and by triples of those elements. It verifies:

1. The sparse encoded matrix is exactly `E ρ E† / 3`.
2. The unnormalized encoding satisfies `E† E = 3 I`.
3. Each of the three one-share partial traces is `(trace ρ) I / 3`, for **every complex input matrix** `ρ`.
4. An explicit permutation on shares 0 and 1, followed by discarding the two unused outputs, recovers `ρ` exactly.
5. Therefore every trace-one input has three identical maximally mixed one-share marginals and is still exactly recoverable from shares 0 and 1.

These are identities for arbitrary matrices, so they apply in particular to density matrices. Positivity of the encoding follows mathematically from its displayed `E ρ E† / 3` form, and its isometry normalization is checked. The file does not use a quantum-channel library to package complete positivity as a separate declaration. It formally checks recovery from shares **0 and 1**; the paper's broader any-two recovery result is not claimed as a theorem of this file.

The result is a strong check on definitions: even **exact** local input-independence leaves perfect global recovery possible. The unknown input may be arbitrary; no chosen initial state or numerical sampling is involved. Calling the marginals thermal means maximally mixed here, as at infinite temperature or for a degenerate local Hamiltonian. This does not establish a finite-temperature Hawking spectrum.

`PC000005_Recovery_Audit.md` gives the separate general channel argument. If a radiation channel is within half-diamond distance `ε` of a fixed replacement channel and a decoder reconstructs the unknown `d`-dimensional input within error `δ`, then

\[
\varepsilon+\delta\ge 1-\frac{1}{d^2}.
\]

The constant is sharp, and the proof uses an entangled reference. The note explains why this global assumption cannot be inferred merely from thermal small subsystems, and why an entropy curve for a single prepared state is not a complete recovery certificate.

## The substantive continuation criterion

Continue on PC-000005 if a candidate model can provide an explicit, physically justified channel on an entire fixed-charge code space and a controllable error statement for that channel. A worthwhile theorem should survive increasing code dimension or removing a regulator with specified error control. It should identify exactly which semiclassical approximation changes, and whether the same decoder works for all code states. Established no-hiding, information-disturbance and quantum-error-correction results provide the baseline; reproducing them is not a new solution.

For PC-000141, the corresponding gate is a regulator-independent construction and a physical gap that survives the limits. The [Jaffe–Witten Clay specification](https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf) requires substantially more than a positive eigenvalue gap of a finite matrix. For example, every cutoff of the diagonal operator with excited energies `1, 1/2, …, 1/N` has a positive gap, while the infinite sequence accumulates at zero. This elementary audit does not refute any specific Yang–Mills proposal; it identifies the uniformity obligation that an applicable proof must address.

This exploration is published as a research benchmark and has not been submitted as a landmark solution. The formalized code is a known result used to prevent a false inference. It is not presented as partial resolution of the black-hole landmark or as evidence that any of the three landmarks has been solved.

## Reproduction and evidence

Run `verify_lean.py` with explicit Lean and Mathlib dependency paths, as shown by its `--help`. It compiles the source with Lean 4.35.0 using one thread, audits every named declaration, and writes the source hash and allowed-axiom report. See `lean_verification_receipt.json`, `LocalThermalCode.log`, and `LocalThermalCodeAxiomAudit.log` for the actual result. The public catalog metadata, primary-source list and work log are included beside them.

## Attribution and license

ChatGPT performed the formalization, research and internal checks. Willy Nilsson directed the project. The code formalizes an explicitly attributed known construction. Original code is Apache-2.0 and original explanatory text is CC BY 4.0, consistently with the project.
