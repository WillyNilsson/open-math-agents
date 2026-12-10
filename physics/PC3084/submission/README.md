# Generate the complete submission locally

The complete proof is provided through the original modules in this repository. The task dataset's access terms prohibit redistribution of its contents. The combined checker input therefore is generated locally from your own authorized copy of `Challenge.lean`; its copied task definitions are not included in this public directory.

From the package root, run:

```bash
python3 tools/prepare_submission.py --challenge /absolute/path/to/authorized/Challenge.lean
```

This produces `submission/Solution.lean` and `submission/assembly_manifest.json`. The script reproduces the required functional interfaces, excludes both original unfinished target bodies, combines the original proof modules with scope isolation, and defines the exact `PC003084.thermalChaosCounterexample` target through the completed helper theorem. It does not execute a checker or claim a verdict.

For the task revision and frozen proof sources recorded in the accompanying reports, the canonical generated `Solution.lean` has SHA-256:

```text
b8f7b863d0917b8917ba3ba0bcfc7a848d4a3f7264568ce3f11844145049c38a
```

Its size is 136,086 bytes. The generator enforces the recorded task-source SHA-256 by default. A different task revision requires the explicit `--allow-other-challenge` option and independent review and rechecking; canonical verification records do not apply to a changed interface. Changed proof source can also produce another hash. Inspect the assembly manifest before comparing verification records. The registered theorem's ordinary Lean 4.35.0 axiom audit contains only `propext`, `Classical.choice`, and `Quot.sound`.

Keep the generated interface-bearing file private and use it only as permitted by the dataset terms. Obtain task access at <https://huggingface.co/datasets/OpenPhysics-Bench/physics-commons-tasks>. The original checker, task archive, compiled objects, and runtime binaries are not redistributed here. A local checker outcome and a hosted Physics Commons acceptance are separate records.
