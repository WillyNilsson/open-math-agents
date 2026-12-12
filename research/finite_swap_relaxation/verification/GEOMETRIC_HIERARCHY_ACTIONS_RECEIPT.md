# Clean verification receipt: geometric bounds and protected hierarchy

12 December 2026. Project direction: Willy Nilsson. Research, proofs,
formalization, code and writing: ChatGPT, GPT-6 Astra Pro.

**Both clean GitHub Actions workflows passed at tested source commit
`338aaf2001e8824e872325ab84519193d925f8a4`.** Their artifacts were downloaded
independently, their archive lengths and SHA-256 digests matched GitHub's
metadata, and their source, log and result hashes were checked against
the exact tested Git tree.

| Check | Result | Run |
|---|---|---|
| Lean 4.35.0 clean build | PASS, 25 modules | [48982299344](https://github.com/WillyNilsson/open-math-agents/actions/runs/48982299344) |
| Exhaustive public theorem/lemma axiom audit | PASS, 273 declarations | Same Lean run |
| All twelve research reproducibility programs | PASS | [48982299301](https://github.com/WillyNilsson/open-math-agents/actions/runs/48982299301) |

## Formal scope and source identity

The formal result includes the actual finite count-chain and reservoir-model
normalized improper correlation formulas, the actual full-East bracket

\[
\frac{1-(1-c)^n}{c}\le\tau_n(c,\epsilon)
\le n+\frac{(n-1)(2n-1)}{6\epsilon},
\]

and the actual full-model count IAT's nonincreasing dependence and convexity
in positive exchange rate. The final physical conditions are n>=1, 0<c<1
and positive rates. Poisson existence and integrability are proved. The
physical size in the configuration source is n=N+1.

The inventory contains 273 theorem/lemma declarations across 25 modules,
including intermediate and generic results. The audit derives the complete
declaration set from every module and invokes Lean's axiom printer for each.
Only the standard axioms `propext`, `Classical.choice` and `Quot.sound` appear.
The source screening rejects `sorry`, `admit`, declared `axiom`, `unsafe`
and `native_decide`, together with opaque or hidden theorem declarations.

The local evidence verification independently reconstructed the full
declaration list, compared it to every line of the axiom log, and checked all
31 source/configuration/generated-audit hashes. `AxiomAudit.lean` was
reconstructed from the sorted declaration names and matched the generated
source hash recorded by CI. The retained copy is under `round7_lean/`.

The pinned mathlib revision is
`56a005855ea17e0b0958f73ec801ae140b0a1679`, with its transitive revisions in
`lake-manifest.json`. CI verifies the actual installed revision and rejects
any modification of that manifest during setup. The clean build contains
nonfatal style/deprecation warnings; compilation and the axiom audit pass.

## Computational scope

All twelve programs ran successfully using Python 3.12.16 and the pinned
versions in `requirements.txt`. The receipt verifies all twelve checker
source hashes, twelve transcript hashes and twelve result-file hashes.
Current top-level output copies were replaced with the exact downloaded
artifact files. Previous-stage evidence remains in its historical folders.

The new finite second-marker check covers 364544 enabled births and 319489
oriented exchanges, exact finite covariance and energy identities, and an
N=32 transition-energy dynamic program. The new fourth-marker check covers
every one of 524288 birth windows, with 5767168 independent positionwise
truth-table comparisons, the exact pivotal polynomial, rational Bernstein
bounds, an independent fourteen-state automaton, and 98305 finite exchange
cases. These exact certificates are distinct from the retained floating
full-generator spectrum and Poisson diagnostics.

The finite second-marker crossover for Nc>=8 and epsilon>=c^3 and the
fourth-marker fixed-density bulk crossover for epsilon>=c^4 have written
analytic proofs and internal semantic reviews. Their analytic arguments
are outside the current Lean development. The fourth-marker proof uses
the exact local Python enumeration as a computer-assisted certificate.

## Downloaded archives

| Artifact | ID | Bytes | SHA-256 |
|---|---:|---:|---|
| Lean evidence | 16620212495 | 9188 | `320be5fb80ea3ac67a425338cece582fcb75f0c987f437548a43b21badbf097e` |
| Research evidence | 16619837835 | 43795 | `dd37915b70c1eb2fef2aa6f0abd55c2eee8b71190afa0487d9a9e3fee34f447a` |

The evidence verification checked 46 exact Git source/configuration/workflow
files. SHA-256 identities are recorded in the accompanying
[machine-readable receipt](GEOMETRIC_HIERARCHY_ACTIONS_RECEIPT.json).
The source comparison uses each local file's Git blob identity against
the exact tested tree, as well as the hashes recorded inside the artifacts.

## Publication boundary

The follow-up publication commit adds documentation, internal reviews,
manifests and verified output/evidence files. Its comparison with the tested
source preserves every mathematical Lean source, executable checker,
pinned dependency and workflow. The new `AxiomAudit.lean` under the evidence
folder is the reconstructed audit input, not a change to the tested library.

The results are available through [research review PR #1](https://github.com/WillyNilsson/open-math-agents/pull/1).
The package makes no claim of external peer review or acceptance,
mathematical priority, or completion of the molecular glass landmark PC-911.
The current report explains the model, finite/bulk distinction and remaining
formalization tasks.
