# Lean compilation and exhaustive axiom-audit receipt

Verified on 11 December 2026. Project direction: Willy Nilsson. Mathematical
formalization, code and verification: ChatGPT, GPT-6 Astra Pro.

## Observed successful run

- Repository: `WillyNilsson/open-math-agents`.
- Compiled commit: `2fb683d23d67e87e0d50cb777c475a2c2efc9e0f`.
- [Workflow run 48819609138](https://github.com/WillyNilsson/open-math-agents/actions/runs/48819609138): completed, success.
- Job `150104578451`: all build and axiom-audit steps completed successfully.
- Lean version: 4.35.0.
- Mathlib revision: `56a005855ea17e0b0958f73ec801ae140b0a1679`.
- [Artifact 16539858063](https://github.com/WillyNilsson/open-math-agents/actions/runs/48819609138/artifacts/16539858063): `finite-swap-lean-evidence`, 3502 bytes.
- Archive SHA-256: `c6e35c540c8a10b42dcc88528362a5564756553fa02eb4153f5c77841fbf8e34`.

The artifact was downloaded through the authenticated GitHub connector. Its
SHA-256 was checked locally. All recorded Lean-source, dependency-lock and
audit-script hashes match the files in this publication. The generated
`AxiomAudit.lean` is deterministically created by the audit script; its hash
is retained in the machine-readable artifact report.

## Formal scope

All 33 public theorem and lemma declarations compile. The audit derives the
declaration list from the source, asks Lean to print every declaration's
axioms, and requires exact coverage. It rejects unfinished proof tokens and
accepts only the standard axioms `propext`, `Classical.choice`, and
`Quot.sound`. No `sorryAx`, additional assumed theorem or custom axiom appears.

The declaration counts are 8 in `LocalComparison`, 7 in `WeightedRow`, and
18 in `CountChain`. They establish the stated local quadratic-form
comparisons, a genuine finite-matrix weighted-eigenvalue theorem, and the
explicit count-generator and killed-walk Poisson identities.

The full stochastic interpretation, empty-set basis/generator bridge,
graph-wide gap transfer, joint density block theorem and uniform sharp-error
theorem remain written proofs. This receipt does not certify their complete
formalization or scientific novelty.

## Retained evidence

- [Machine-readable Lean audit](lean/lean-verification.json).
- [All printed axiom lists](lean/axioms.log).
- [Build log](lean/build.log).
- [Toolchain output](lean/toolchain.txt).
- [Mathlib revision output](lean/mathlib-revision.txt).

The original workflow artifact has a 90-day retention period. The text
contents above are retained in the repository as durable evidence. The
recorded tested commit remains the authoritative source snapshot even when
later documentation-only commits update this receipt.
