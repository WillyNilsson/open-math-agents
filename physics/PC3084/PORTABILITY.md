# Reproducing the PC-3084 support-module checks

This project contains ordinary Lean proofs of supporting mathematical lemmas. It does not contain a proof of either complete Physics Commons target. A successful build here is separate from the official comparator and from acceptance by Physics Commons.

## Exact versions

The project pins Lean **4.35.0** in `lean-toolchain` and mathlib commit **56a005855ea17e0b0958f73ec801ae140b0a1679** in both Lake configuration and the lockfile. The transitive dependency commits come from that mathlib revision. These match the task's Lean and mathlib pins. The support modules import mathlib directly and do not require Physlib.

Install Lean's normal `elan` version manager, Git, and Python 3. From this project's directory, run:

```bash
lake exe cache get
lake env lean --version
python3 run_checks.py
```

The version command should report Lean 4.35.0, compiler commit `eb6cafb7290e8bd5f2937522d8d804f58f02bafc`. The script verifies every dependency checkout against the included lockfile, compiles each support file with one worker, writes its output to `checks/`, and records source hashes and exit codes in `checks/verification_report.json`. It also records the source files' printed axiom reports and rejects printed nonstandard axioms or Lean warnings about `sorry`. This reporting is not the official comparator's full environment audit.

For a conventional Lake build instead:

```bash
lake exe cache get
lake build
```

The default targets are the individual modules listed in `modules.json`; the checked scope is the same. To inspect one file directly, use `lake env lean -j1 MatrixCore.lean`, replacing the filename as needed. Files that import another support module should be checked after that dependency has been built; `lake build` handles dependency ordering automatically. The supplied checking script follows the declared module order and emits each module's `.olean` under `.lake/build/lib/lean` for subsequent direct imports.

Use the included lockfile without updating dependencies. These commands fetch the pinned versions; there is no need to run `lake update`. Downloading precompiled mathlib data requires network access and several gigabytes of free disk space. Narrow imports and one compiler worker help on machines with limited memory. Nonzero compiler exit codes or infrastructure errors should remain visible in the report rather than being described as a successful proof check.

## Exporting a fresh snapshot

The authoring configuration directory contains `export_project.py`. It copies the current six support sources into a fresh directory together with the portable configuration and checker script. It does not copy local `.lake` directories, toolchains, dependency repositories, or previously compiled objects.

```bash
python3 export_project.py --source ../PC3084Lean --destination ../PC3084_Lean_Verification
```

If the further scalar-window assembly has finished verification, add `--include ScalarWindow` and choose a fresh destination. The export operation itself makes no claim that newly copied or optional sources have compiled; run the checks on the final snapshot.
