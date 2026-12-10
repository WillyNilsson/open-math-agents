# Completed local original-checker verification

**The unchanged supplied Physics Commons checker accepted the complete registered counterexample.** Its process exited with code 0 after 820.245 seconds. The result is a local checker acceptance; a hosted Judge run and Physics Commons' scientific review are separate.

Selected fields of the actual returned JSON are:

```json
{"valid": true, "level": "A", "milestone": "L3", "score": 1}
```

Accepted target: `PC003084.thermalChaosCounterexample`.

The complete unabridged JSON is in [checks/full_original_checker_verdict.json](checks/full_original_checker_verdict.json). [checks/full_original_checker_stdout.txt](checks/full_original_checker_stdout.txt) and [check_output.txt](check_output.txt) preserve the identical literal 1,112-byte combined output. The [execution receipt](checks/full_original_checker_execution_receipt.json) records the real command, times, exit code and source hashes; its local workspace prefix and process identifier are the only sanitized execution metadata.

## Exact checked input

The generated standalone input is 136,086 bytes, SHA-256:

```text
b8f7b863d0917b8917ba3ba0bcfc7a848d4a3f7264568ce3f11844145049c38a
```

It contains the required functional interface and complete counterexample, imports only Mathlib, and contains neither original unfinished target body. In particular it does not import Challenge or rely on the unproved universal-bound declaration. Ordinary Lean 4.35.0 compilation also returned exit 0. The final theorem's transitive axiom dependencies are only `propext`, `Classical.choice`, and `Quot.sound`.

The [ordinary compilation receipt](checks/full_solution_ordinary_compile.json), [source audit](checks/full_solution_source_audit.json), and [printed target axiom closure](checks/full_target_axioms.txt) record those checks separately. The ordinary compilation receipt's comparator flag describes that earlier compile-only operation; the completed comparator result is the later evidence linked above.

## What ran

The original `tests/verifier/check.py` and supplied `opb-bwrap` wrapper were used without edits. An outer mount sandbox exposed the exact installed runtime read-only at the checker’s expected `/opt/lean-env` path and supplied a private `/tmp`. The first combined-target comparator budget was 1,800 seconds; the original fallback comparators retained their 900-second budgets. An outer 3,900-second watchdog was not reached.

The runtime was Lean 4.35.0, compiler commit `eb6cafb7290e8bd5f2937522d8d804f58f02bafc`, with Mathlib `56a005855ea17e0b0958f73ec801ae140b0a1679`. The unchanged comparator compares the task definitions and target statement, checks permitted axioms, and replays the exported proof environment through its kernel checker.

This execution mounted the environment at the original expected path; it did not rewrite the checker’s paths, target logic, axiom policy or scoring. It ran locally, outside the hosted Judge. No equivalence to the hosted Judge’s complete isolation environment is asserted.

## Why the result says one out of two

The task offers two alternatives: prove the universal bound, or construct a strict counterexample to it. This submission proves the counterexample. The unused universal-bound declaration is absent.

The generic checker first attempted both names, then each separately. Its literal message records acceptance of `PC003084.thermalChaosCounterexample` and rejection of the absent `PC003084.thermalChaosBound`. The diagnostic backtrace belongs to the unused target's export attempt. It does not indicate a missing lemma in the accepted counterexample. The reported comparator times were approximately 320 seconds combined, 145 seconds for the unused bound, and 342 seconds for the counterexample.

The supplied scoring labels one accepted alternative as L3 with score 1; L4 would require accepting both logically opposite alternatives. The written either-or question is settled by the accepted counterexample. We preserve the actual L3 label and have requested clarification of the scoring convention in the public issue.

## Reproduction and publication

The dataset access terms prohibit redistributing its contents. The combined checker input includes supplied definitions and is therefore excluded from this public repository. All original proof modules and a generator are public. An authorized task holder can reconstruct the exact input:

```sh
python3 tools/prepare_submission.py --challenge /path/to/authorized/Challenge.lean
```

The generated `submission/Solution.lean` should have the hash and size above before being supplied to the original checker in its documented runtime. The [preparation receipt](checks/preparation_verification_receipt.json) records byte-for-byte reconstruction from the public modules. [FULL_PROOF_BUILD.md](FULL_PROOF_BUILD.md) documents the separate portable compiler and axiom-audit command.

This completed run supersedes the earlier seven-module attempt that was stopped before any JSON verdict. Its older evidence remains explicitly historical. The different completed implementation already linked in issue 483 has its own source hash and runtime-adapted checker record; no verdict from that source is attributed to this source.

## Scientific status

The accepted theorem is the registered selected-pair counterexample, realized by an engineered active chain and spectator qubits. All registered admissibility and growth-window conditions are proved. The result does not itself establish extensive chaotic scrambling, settle stronger formulations, determine literature priority, or constitute independent human peer review.
