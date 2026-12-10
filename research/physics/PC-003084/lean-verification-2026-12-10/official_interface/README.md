# Original proof code for the registered interface

These three files contain our own proofs. They import the unchanged official definitions, which are supplied by the problem provider under its access terms and are excluded from this public directory.

From the package root, build the exact single-file submission using an authorized copy of the original task:

```bash
python3 tools/prepare_complete_submission.py . /authorized/Challenge.lean /private/output
```

The builder checks the official definition prefix, reads the exact registered counterexample header, includes our dependency-reachable proof modules, and generates `Solution.lean` in the output directory. It also generates `official_interface/OfficialDefinitions.lean` locally; that generated file is ignored by git and must not be added to the public repository. The unused universal-bound alternative is omitted. No admitted theorem is needed.

The expected combined source SHA-256 is `59c609fedb0b12ab7fc67c66ddc633ecacd9976e005a5ec497c0cda7103de3d1`. The private generated solution already compiled successfully with the exact registered target, using only the three standard axioms.

The public modules can be checked without the gated task using `PC3084Extension/verify_all.py`. The task-supplied comparator is a separate verification step, documented under `evidence/`.
