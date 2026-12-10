# Complete PC-003084 target verification record

The complete counterexample target has been compiled as a single Lean 4.35.0 source. The unused universal-bound target is omitted, and the combined source contains no `sorry`, `admit`, custom axiom, or `native_decide`.

## Exact input

- Target: `PC003084.thermalChaosCounterexample`.
- Proof term: `PC3084.OfficialFamily.complete_counterexample`.
- Combined input: 155,566 bytes.
- SHA-256: `59c609fedb0b12ab7fc67c66ddc633ecacd9976e005a5ec497c0cda7103de3d1`.
- Direct compilation: exit 0 in 49.193 seconds.
- Printed target axioms: `propext`, `Classical.choice`, `Quot.sound` only.

`combined_input_receipt.json` lists all 19 source modules and their hashes. The registered definitions were copied from the original Challenge prefix without substantive changes. The target header is read directly from the original declaration. Each former module is wrapped in its own section to preserve its local scopes, attributes and options. The definition and theorem-type comparison by the comparator is a separate check.

The combined Solution and its copied official definitions remain private because they include gated task contents. The preparation script contains none of those contents; an authorized user supplies the original Challenge.lean to reproduce the bundle.

## Untouched official checker

The exact unmodified checker returned an environment failure before theorem checking:

```json
{"valid": false, "level": null, "milestone": null, "score": null, "message": "Lean environment not found at /opt/lean-env"}
```

The input and checker hashes, timing and full output are preserved in `untouched_official_receipt.json` and `untouched_official_output.txt`. This is not a mathematical rejection or acceptance.

## Local adapted checker

A separately labeled local adapter loads the original checker unchanged, rebases only the absent runtime/project paths, and inserts a one-thread resource setting. The two copied Lake configuration files receive only a literal `/opt/lean-env` prefix replacement. Challenge.lean and lean-toolchain are byte-exact. The targets, permitted axioms, theorem comparison, kernel replay and milestone scoring remain unchanged.

The resource delegate is necessary because both the checker and Lake's sandbox launcher clear the environment; Lake does not forward LEAN_NUM_THREADS. It adds only `--setenv LEAN_NUM_THREADS 1` before the child command and delegates all remaining arguments to the supplied unchanged opb-bwrap. The adapter does not disable a sandbox. The supplied entry point itself reports its designed outside-Judge behavior: this workspace cannot provide the Judge sandbox, so the local command runs unconfined. Any resulting local verdict is therefore not official Physics Commons acceptance.

The first-call timeout is 600 seconds using the checker's documented LEAN_CHECK_TIMEOUT setting. Per-target fallback timeouts remain 900 seconds. Full comparator outputs and exact configs are recorded under `local_adapter/`.

### Completed local outcome

The complete original checker logic finished in **802.675 seconds**, retaining its two targets and per-target fallback. The counterexample-only comparator invocation finished in **365.382 seconds with exit code 0**. Its final output explicitly states:

```text
Running Lean default kernel on solution
Lean default kernel accepts the solution
Your solution is okay!
```

The local adapted checker returned `valid: true`, `level: "A"`, `milestone: "L3"`, `score: 1`, accepting exactly `PC003084.thermalChaosCounterexample`. The complete raw JSON is in `local_adapter_verdict.json`; it is not an official Commons verdict.

This means the target's elaborated statement and all definitions it refers to matched the original Challenge, its proof dependencies used only the original permitted axioms, and the exported solution environment passed replay by Lean's kernel. The replayed export was 406,558,445 bytes with SHA-256 `cbd66151f3eb8b8020d27ee869811d0504656955f56df5a8ac23563adf2f05b2`. The export itself remains ephemeral/private; its receipt is preserved.

The initial all-target call and the separate universal-bound call stopped because `PC003084.thermalChaosBound` is absent from Solution. No proof of this logically opposite target was supplied. The original harness labels one accepted target L3 because L4 requires both alternatives; accepting the counterexample settles the stated either-or question. The checker scoring was not modified.

The supplied outside-Judge sandbox entry point reported that its local child commands ran unconfined. This environment distinction remains material: the result is successful local exact-target comparison and kernel replay through the original checker logic, not official Judge acceptance or Physics Commons certification.

The raw comparator outputs and adaptation receipts retain their original bytes and nonpersonal temporary workspace paths so that their recorded hashes remain checkable. The replayed export and gated task sources are excluded. The runnable adaptation scripts are in `../tools/`.
