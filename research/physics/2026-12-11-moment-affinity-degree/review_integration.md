# Independent integration review

**Result: no build or proof-scope blocker found. Publication packaging still has the completion items listed below.**

Reviewer: `formal_distance`, 11 December 2026. Scope: read-only review of the new continuation, aggregate `verify_published.py`, and `physics-proofs.yml`, with static hash/receipt comparisons. No proof sources or runners were edited, and no additional Lean builds or optional numerical tests were run. This is not a hosted-CI success claim.

## Build sequence and import paths

The aggregate contains 15 stages. Its four new stages are ordered correctly:

| Stage | Required earlier outputs | Own fresh output |
|---|---|---|
| `fourth_moment_kernel` | Existing thermal-matrix build, including `ThermalScalar` | `fourth_kernel/verified/lib/lean` |
| `fourth_moment_matrix` | Thermal matrices, thermal envelope, fourth kernel | `fourth_moment/build/lib/lean` |
| `faithful_state_affinity` | Thermal matrices, thermal envelope, fourth kernel, fourth-moment matrices | `faithful_states/build/lib/lean` |
| `clifford_tail_distance` | Thermal matrices and exact-distance build | `clifford_tail/build/lib/lean` |

The Clifford source imports only `TraceSeparation` from the exact-distance package, whose project dependency is `TraceBound`; the supplied thermal build covers it. It does not import the static or Majorana modules, so extra static-chain dependency directories are unnecessary.

Each runner clears its own fresh output directory and imports prior project results through compiled output folders. The kernel uses `verified` rather than `build`, and both the downstream includes and the kernel's own cleanup correctly account for that distinction. None of the reviewed runners contains a hard-coded scratch/workspace import path. The aggregate propagates the pinned Lean executable and Mathlib root, and all four runners enforce the pinned versions.

## Frozen sources, receipts, and audits

At the reviewed snapshot, **all 103 aggregate frozen proof/runner hashes match**. The component manifests and the source/audit hashes in the four local receipts also match the copied publication files.

| Package | Proof modules | Audited named declarations | Receipt |
|---|---:|---:|---|
| Fourth kernel | 2 | 35 | PASS |
| Fourth-moment matrices | 1 | 39 | PASS |
| Faithful states | 2 | 75 | PASS |
| Clifford tail | 1 | 10 | PASS |
| **Total** | **6** | **159** | **All pass** |

All receipts report zero warnings, unchanged proof sources, no missing audits, and no axioms outside `propext`, `Classical.choice`, and `Quot.sound`. The kernel and fourth-moment verifier scripts are pinned by the aggregate manifest; the faithful and Clifford component manifests additionally pin their verifier hashes. The kernel README explicitly distinguishes its later wrapper-portability checks from the preceding proof compilation.

The new publication tree contains **no `.olean`, `.ilean`, `.o`, `.a`, or `.so` files**. Absolute development paths found in historical receipt dependency records are evidence metadata, not active import fallbacks. The aggregate collects JSON/log evidence while excluding generated `build` artifacts. Successful stages require both a successful process exit and a receipt with `passed: true`; an old success receipt cannot mask a failed runner exit.

## Claims and workflow

The documented formal scopes match the sources: actual finite Gibbs matrices, actual faithful state logarithms/square roots and ordered fourth moments, and an abstract Clifford-subspace distance theorem. The physical all-size Jordan–Wigner/chain identification, exact attainable state range, and centered-log extension remain explicitly written results rather than being presented as consequences already fully formalized in Lean.

The workflow includes the new proof, runner, and manifest paths, retains the existing intended repository/branch guard, uses pinned action revisions, and invokes the fresh aggregate after installing the pinned runtime. The 60-minute job timeout and component 600-second defaults are consistent with the new build arrangement; the pending Clifford timeout recopy is noted below.

## Completion items before publication

These are packaging items, not theorem or import defects. At review time the main README links to files not yet present:

- `PUBLICATION.json`
- `REPRODUCE.md`
- `exploration/CENTERED_AFFINITY.md`
- `clifford_tail/README.md` — the parent already identified this as a pending recopy.

The kernel README also mentions `run_lean.py`, but that development helper is not included in the publication tree. Include it or remove that incidental reference.

The copied Clifford runner still has a 300-second default while its final 600-second version is pending. After that recopy, refresh the component verifier hash and the aggregate frozen manifest before submission. The 103-file all-match finding applies to the reviewed snapshot, not automatically to subsequent runner edits.


## Root packaging resolution

The listed pre-publication links are now resolved: PUBLICATION.json and REPRODUCE.md exist; the centered note uses its final filename CENTERED_AFFINITY_EXTENSION.md; the final Clifford README was copied; and the incidental development-helper reference was removed. The final Clifford runner/receipt were recopied and the aggregate manifest refreshed. These are packaging updates and do not change any proof source.
