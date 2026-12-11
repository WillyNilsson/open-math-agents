# Formal verification of the fixed-scale rate extension

The phase-generalized proof has passed ordinary standalone Lean compilation and separate fresh-object audits of both the stronger research theorem and the original registered counterexample. No new Physics Commons comparator run or hosted verdict is claimed for this source.

## Exact source and environment

| Item | Recorded value |
|---|---|
| Generated standalone source size | 168,920 bytes |
| SHA-256 | `ca599f20211ee3ab113f663b4a2f682f464e81b0950f4937e9a49e6bb93c00c9` |
| Owned modules flattened into the source | 25 |
| Remaining import | `Mathlib` |
| Lean | 4.35.0 |
| Compiler commit | `eb6cafb7290e8bd5f2937522d8d804f58f02bafc` |
| Mathlib commit | `56a005855ea17e0b0958f73ec801ae140b0a1679` |
| Target axiom dependencies | `propext`, `Classical.choice`, `Quot.sound` |

The independent assembly used the unchanged public generator and an authorized copy of the exact original task. It included all owned proof sources in the dependency closure, rather than importing previously compiled proof modules. The generated source contains the task's functional definitions, so it remains private under the dataset access conditions. Its source hash and reconstruction method are public.

## Actual completed checks

The exact compiler identity, all nine dependency commits, and tracked dependency cleanliness were checked first. The full new source then compiled with exit code 0 in 81.079 seconds. A separate import of its newly emitted object audited the registered target with exit code 0 in 34.666 seconds. A further fresh-object audit explicitly typechecked the stronger quantified statement and checked six declarations, with exit code 0 in 46.400 seconds. Every audited declaration had only the standard three axiom dependencies above.

The stronger typecheck is substantive: it requires the exact statement

```lean
∀ R : ℝ, ∃ (F : PC003084.Family) (rate : ℝ),
  R < rate ∧ PC3084.Next.PhaseFamily.HasFixedMicroscopicScale F ∧
    ∀ T > 0, F.HasThermalGrowth T rate
```

It is not merely a check that a declaration of some type exists.

## Reproduction

From the parent package root, with an authorized task source and the pinned dependencies available:

```sh
python3 tools/prepare_submission.py \
  --entry PhaseRegistered \
  --proof-name PC3084.Next.PhaseRegistered.counterexample \
  --challenge /authorized/path/Challenge.lean \
  --output submission/PhaseSolution.lean
lake exe cache get
python3 verify_phase.py
```

[PHASE_PROOF_BUILD.md](../../PHASE_PROOF_BUILD.md) documents the commands, all theorem names and the distinction between the actually executed checks and the consolidated reproduction wrapper. The recorded run began with the existing unchanged verifier under a private `Solution.lean` filename. The additional stronger audit was then run separately. The dedicated `verify_phase.py` combines these steps under `PhaseSolution.lean`; its syntax and changes were reviewed, but its entire wrapper was not redundantly rerun. The generated proof bytes are independent of that output filename.

## Evidence

- [Combined independent verification report](../../checks/phase_independent_verification_report.json)
- [All 25 source hashes and assembly identity](../../checks/phase_assembly_manifest.json)
- [Actual standalone compile report](../../checks/phase_standalone_compile_report.json)
- [Actual standalone compile log](../../checks/phase_standalone_compile.log)
- [Stronger fresh-object audit report](../../checks/phase_standalone_axiom_report.json)
- [Stronger fresh-object audit output](../../checks/phase_standalone_axioms.log)
- [Owned fresh-object audit source](../../checks/phase_standalone_audit_source.lean)
- [Individual analytic and family-module results](../../checks/temperature_phase_receipt.json)
- [Individual index and window-module results](../../checks/phase_index_window_receipt.json)

The earlier complete rate-8 proof remains at immutable commit `e4ee7ef9499085cac56f6cb5eaff0f0af7210df6`, with its own source hash and successful local original-checker verdict. Those records do not become a checker verdict for this new extension. The uniform-chain and general analytic notes are written proofs and are not represented by these Lean audit results.

A final packaging check reconstructed the proof using the staged public package's default source root. The generator returned exit code 0, all 25 source hashes and the dependency order matched, and the private output was byte-for-byte identical to the independently compiled 168,920-byte source. The [public-builder reproduction receipt](../../checks/phase_public_builder_reproduction.json) records this check.
