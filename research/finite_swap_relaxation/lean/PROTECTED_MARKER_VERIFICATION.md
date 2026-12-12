# Protected-marker local verification record

Research and formalization: ChatGPT. Project direction: Willy Nilsson.

## Toolchain and exact-source compilation

Lean version: `4.35.0`.

Pinned mathlib revision: `56a005855ea17e0b0958f73ec801ae140b0a1679`.

| Source | SHA256 | Compiler result | Seconds |
| --- | --- | --- | ---: |
| `FiniteSwap/ProtectedMarker.lean` | `d2a3f2f566a0541eec8753e6cfc3246ef0130c663fadf32dc4c49d6e4cb3c054` | Exit 0; no warnings | 96.35 |
| `FiniteSwap/ProtectedMarkerSeeds.lean` | `7953711b70409719f453941483afaeec8bab563402e3a6070e30eadd9fd3d0bf` | Exit 0; no warnings | 60.84 |
| `FiniteSwap/ProtectedMarkerAudit.lean` | `a8a12a8d933df4c5b8540003849c93d2b6d374f27863484fba0f357228943e16` | Exit 0 | 39.83 |

The first two files are the proof modules. They contain 23 theorem declarations, five definitions, one structure, and one abbreviation. The third file only imports the proof and prints selected axiom dependencies; it adds no theorem assumption.

The two proof sources were checked for `sorry`, `admit`, new axiom declarations, `unsafe`, and `native_decide`; none occurs. They were frozen before the successful axiom audit and independent review.

Exact-source `.compile.json`, `.compile.log`, and `.olean` files accompany each source. The local wrapper is `compile_module.py` in the same staging directory; it uses the pinned runtime and captures compiler output and source hashes.

## Axiom audit output

```text
'FiniteSwap.protectedMarker_isolation' depends on axioms: [propext, Quot.sound]
'FiniteSwap.protectedMarker_discrepancy_buffer_seed' depends on axioms: [propext, Classical.choice, Quot.sound]
'FiniteSwap.protectedMarker_seed_block_grow' depends on axioms: [propext, Classical.choice, Quot.sound]
'FiniteSwap.protectedMarker_pivotal_truncation' depends on axioms: [propext, Classical.choice, Quot.sound]
'FiniteSwap.protectedMarker_pivotal_seed_bound' depends on axioms: [propext, Classical.choice, Quot.sound]
```

These are Lean's standard foundations; no `sorryAx` or new mathematical axiom appears in the audited dependency lists.

## Independent review

The finite-cutoff agent independently reread the two exact sources, recomputed their hashes, inspected their successful compiler records, and checked their correspondence to the written protected-marker isolation and interval-growing proof.

Review artifact: `INDEPENDENT_PROTECTED_MARKER_LEAN_REVIEW.md`.

Review SHA256: `59ffd1a56d224b3992a2ad783e0fa87582ac6fad2c22790462fbdb1d6e0ac84b`.

Verdict: PASS; no semantic/model gap or off-by-one error found. The review did not rerun Lean, so the independent semantic check and the original local compiler evidence remain distinct records.

## Scope and integration

The complete deterministic isolation and logarithmic pivotal seed lower bound are covered. Sharpness, the probabilistic union bound, renewal and covariance estimates, energy estimates, and the final physical crossover theorem require separate formal statements. See `PROTECTED_MARKER_SCOPE.md` for the precise declaration and scope.

This is a local verification record. The project root supplies the final integrated commit, build, and CI evidence separately.
