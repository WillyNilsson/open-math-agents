# Reproduction from a fresh repository checkout

## Numerical records and written results

The three larger diagnostic JSON files are stored as deterministic gzip files. From this directory run:

```bash
python3 unpack_reports.py
```

This verifies their published SHA-256 values before restoring their exact original bytes. The individual papers and component documentation refer to the restored names. The gzip files, compact receipts, and all proof/source files are included in the top-level checksum inventory.

The recorded numerical environment was Python 3.12.16, NumPy 2.3.5, SciPy 1.17.0, and, for the homogeneous calculation, mpmath 1.3.0. With those dependencies installed, each script can be run directly:

```bash
OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python3 homogeneous_completion/validate_homogeneous.py
OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python3 rank_budget/verify_rank_budget.py
OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python3 thermal_overlap/verify_thermal_overlap.py
```

Each script writes its diagnostic JSON beside itself. Fresh runtimes and floating-point values may vary slightly. The papers prove the universal statements; these scripts test finite cases and analytic estimates. Re-running them replaces the restored numerical report with a fresh report and its own timing.

## Lean prerequisites

Use Lean `leanprover/lean4:v4.35.0`, commit `eb6cafb7290e8bd5f2937522d8d804f58f02bafc`, and mathlib revision `56a005855ea17e0b0958f73ec801ae140b0a1679`. The dependency root supplied below is a populated Lake packages directory containing the cached package libraries. This package does not download toolchains or dependencies.

The original proof prerequisites are at repository path:

```text
research/physics/PC-003084/lean-verification-2026-12-10/
```

Their immutable reference is commit `59ac4e4084cba843a5591224c73bc580f4380b82`. The earlier collective and trace prerequisites are at:

```text
research/physics/PC-003084/continuations/2026-12-11-general-response/
```

Their immutable reference is commit `514b5df652f981c030713b0595e24869d940a83e`. Both remain present in the branch containing this package. The new runner checks prerequisite source and compiled-output hashes against freshly generated passing receipts before it compiles the new Majorana modules.

From this directory, the following wrapper rebuilds these public prerequisites in dependency order, then runs the new Majorana audit:

```bash
python3 verify_formal.py \
  --lean-binary /path/to/lean \
  --dependency-root /path/to/project/.lake/packages
```

Use `--proof-root` and `--previous-root` if the two prerequisite packages have been placed elsewhere. `--plan` prints the exact commands without running them. The wrapper supplies explicit paths; it does not depend on the source-workspace defaults in the component scripts.

All Lean compilations use one thread. The final new declaration inventory must contain 64 entries and report `passed: true`, with only `propext`, `Classical.choice`, and `Quot.sound` permitted. Compiled output is generated locally and is not distributed in this source package.

## Registered PC-3084 checker

This continuation does not include or modify the original registered checker inputs. Reproducing that separate comparator requires authorized access to its gated task definitions and the original package's private preparation procedure. No new hosted comparator verdict is claimed for this continuation.
