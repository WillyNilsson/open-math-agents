# Verified full-East and protected-marker continuation

12 December 2026. Project direction: Willy Nilsson. Research, mathematical
proofs, formalization, verification code and writing: ChatGPT, GPT-6 Astra Pro.

## Tested source and clean runs

Both GitHub Actions workflows passed at the exact source commit
[`1576660b8e99cda0aa1b3507f26a8e68b33aef6b`](https://github.com/WillyNilsson/open-math-agents/commit/1576660b8e99cda0aa1b3507f26a8e68b33aef6b).

| Check | Clean run | Outcome |
|---|---|---|
| Lean build and exhaustive axiom audit | [48913396321](https://github.com/WillyNilsson/open-math-agents/actions/runs/48913396321) | 244 declarations in 21 modules compiled; only the three permitted standard axioms |
| Research reproduction | [48913396329](https://github.com/WillyNilsson/open-math-agents/actions/runs/48913396329) | All ten programs passed |

The Lean job is `150434204287`; the research job is `150434204276`.
The former uses Lean 4.35.0 and mathlib revision
`56a005855ea17e0b0958f73ec801ae140b0a1679`, with its dependency manifest
pinned. The allowed axioms are `propext`, `Classical.choice`, and `Quot.sound`.
The audit enumerates all public theorem and lemma declarations and rejects
unfinished proofs and additional axioms.

The ten research programs cover the existing finite count and graph
calculations, interval witness, corrector, numerical diagnostics, block
comparisons, the earlier cluster witness, the finite cluster extension,
the second-marker bulk calculation, and the bounded local pruning screen.
Python 3.12.16 and the versions in `requirements.txt` were used.

## Downloaded evidence and independent identity checks

Both artifacts were downloaded after the workflows completed. Their
archive byte counts and SHA-256 digests match GitHub's reported values:

| Artifact | ID | Bytes | SHA-256 |
|---|---:|---:|---|
| `finite-swap-lean-evidence` | 16590156240 | 8425 | `b15f72dc0c065ee4a6bf2eab85898e3239038d6d68377625ef887941f6884913` |
| `finite-swap-relaxation-verification` | 16589277037 | 33429 | `da9a444a99ec01d426c4b0d0a7a9e3cf5a3d13b5375442ac78b70efb6320dc48` |

The coordinating check then verified all 27 Lean source, configuration
and generated-audit hashes. Tracked file bytes were compared with the
tested Git tree. The generated `AxiomAudit.lean` was reconstructed from
the complete sorted declaration list, and its hash matched the compiled
audit's recorded hash. A fresh source enumeration found exactly the same
244 declarations, and the printed axiom log matched the JSON dependency
record for every one. The build log reports successful completion.

For the research artifact, all ten checker-source hashes were matched to
the tested commit, every exit status was zero, and all ten retained log
hashes and all ten result-file hashes matched. The recorded commit and
run identifiers were also checked. These checks identify the evidence
with the submitted sources; they do not turn numerical diagnostics into
arbitrary-size mathematical proofs.

The extracted records are retained in [round6_lean](round6_lean/) and
[round6_research](round6_research/). The top-level reproducibility logs,
result files and summary are synchronized with this verified research run.
The [machine-readable receipt](FULL_EAST_ACTIONS_RECEIPT.json) records every
retained evidence hash. Earlier receipts remain historical records of
preceding source snapshots.

## Scope of the completed verification

Lean now proves the actual full-model count correlation bounds

\[
\frac{n}{1+(n-1)c}\le\tau_n(c,\epsilon)
\le n+\frac{(n-1)(2n-1)}{6\epsilon},
\quad n\ge1,\quad 0<c<1,\quad\epsilon>0.
\]

The full transition definitions, equilibrium law, exact forms, count
variance and energy, Poisson existence, original-coordinate flow and
correlation integrability are connected to the genuine normalized improper
integral. The earlier exact averaged-count and reservoir formulas remain
included. The final model hypotheses do not assume the target integral
or the target Poisson equation.

The finite `Nc>=4`, `epsilon>=c^2` crossover and the additional fixed-density
bulk extension to `epsilon>=c^3` are written theorems with separate
AI-assisted semantic reviews and exact supporting checkers. Their
probabilistic and boundary arguments are not fully formalized in Lean.
The local screen for higher protected levels is exploratory evidence.
No uniform finite threshold in `c^3<=epsilon<c^2` is claimed.

The final evidence-and-documentation follow-up preserves all tested Lean
sources, executable checkers, pinned dependencies and workflows. Its exact
diff is checked before packaging. The research is available through
[PR #1](https://github.com/WillyNilsson/open-math-agents/pull/1).
Mathematical priority, external scientific acceptance and completion of
the molecular glass-transition landmark PC-911 are not asserted.
