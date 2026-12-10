# Reproducing the PC-3084 full proof and historical support checks

The package now contains all original proof modules for the complete registered counterexample. The public preparation script combines them with an authorized local task interface. The generated interface-bearing source remains private under the task dataset's access terms.

For the full proof, follow [FULL_PROOF_BUILD.md](FULL_PROOF_BUILD.md):

```sh
python3 tools/prepare_submission.py --challenge /path/to/authorized/Challenge.lean
lake exe cache get
python3 verify_full.py
```

These commands check the exact compiler and dependency pins, compile the complete generated proof, and audit the registered theorem's transitive axiom dependencies. They write actual execution evidence to `checks/full_verification_report.json` and `checks/full_verification.log`.

The original Physics Commons comparator was also run successfully on this exact source. Its distinct result, statement-comparison scope, source identity and local-environment qualification are recorded in [CHECKER_STATUS.md](CHECKER_STATUS.md). A local checker acceptance and an external scientific review remain separate.

## Exact versions

The project pins Lean 4.35.0, compiler commit `eb6cafb7290e8bd5f2937522d8d804f58f02bafc`, and Mathlib commit `56a005855ea17e0b0958f73ec801ae140b0a1679`. The transitive dependency commits are pinned in `lake-manifest.json`. Use the included lockfile without updating dependencies.

Install Elan, Git and Python 3. Cache retrieval needs network access and several gigabytes of free disk space. The checking helper uses a single Lean worker and records infrastructure errors as failures. See the full build guide for selecting a Lake executable and adjusting the per-command timeout.

After preparing the generated source, `lake build` builds the default `PC3084Full` target rooted at `submission.Solution`. It performs ordinary compilation. The Python helper adds exact pin checks and a fresh-object audit of the registered theorem's axiom dependencies.

## Historical seven-module checks

The original support-module checker remains available:

```sh
python3 run_checks.py
```

Its scope is the seven modules listed in `modules.json`; its historical evidence is in `checks/verification_report.json`. It does not by itself establish the full physical counterexample or replace the full verifier. The explicit Lake support targets are `MatrixCore`, `SpectralGram`, `GrowthWindow`, `TransferWindow`, `GibbsParity`, `TransferIndex`, and `ScalarWindow`.

The original support-only portability instructions are preserved under `historical/seven_module_PORTABILITY.md`. Their former default-target description applies only to that earlier snapshot. The current default target is the full generated solution.
