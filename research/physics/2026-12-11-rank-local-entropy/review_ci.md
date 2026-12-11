# Independent internal review of public physics verification CI

**Review date:** 11 December 2026. **Reviewer:** a separate ChatGPT agent from the entropy workstream. This is an internal infrastructure review, not external scientific refereeing.

## Reviewed immutable version and observed result

The reviewed public commit is `ef7895d98cfda1c65020d439c4b18611c3865979`. I fetched all four infrastructure files from that exact GitHub commit and compared their full text with the local reviewed copies; all four matched. I read the four delegated component runners as well as the installer, orchestration script, manifest, and workflow.

The GitHub API reports [workflow run48758509612](https://github.com/WillyNilsson/open-math-agents/actions/runs/48758509612) completed successfully on that exact head commit. Its single job149892056707 succeeded at installation, proof rebuilding, axiom auditing and artifact retention. I fetched and inspected the actual hosted job log. It reports:

| Stage | Audited declaration entries | Result |
|---|---:|---|
| Public prerequisites | 428/428 | Passed |
| Interacting witness and response continuity | 63/63 | Passed |
| Thermal matrix, scalar and trace dependencies | 147/147 | Passed |
| PC-253 finite barrier | 32/32 | Passed |

These inventories include definitions and support lemmas, and overlapping dependencies must not be added as distinct new theorems. The aggregate record reports `passed: true`, no source drift, repository commit `ef7895d98cfda1c65020d439c4b18611c3865979`, and source-manifest SHA-256 `382f70de1c25c010981b9c824da01ef55a7833dbcc31f3e47bc5540139259433`.

## Source coverage and stale artifact review

The manifest contains44 files:39 Lean source paths and5 runner/manifest files. Every listed local hash matches the frozen manifest. All project-module imports found in the Lean sources are represented; Mathlib, Lean, Std and Init imports are the dependency exception. The two TraceBound source copies have identical content and are rebuilt in separate component libraries.

The orchestration runs the four stages sequentially. Before each stage it removes that component's `build` directory. The prerequisite runner derives a dependency order from explicit public imports, rejects unknown project dependencies, and builds into its own library. The response runner imports only its fresh output, that fresh prerequisite library, and the pinned dependency libraries. The thermal runner explicitly excludes all source directories and previously built project libraries, building its bundled trace dependency and scalar dependencies before the matrix theorems. The PC-253 runner imports only its fresh output and the pinned package libraries. The pipeline therefore does not load source-directory `.olean` files as a fallback.

Existing checked-in JSON receipts do not make a failing stage pass: the aggregate requires both process exit zero and `passed: true` in the designated receipt. Each current delegated runner rewrites its designated receipt during a successful run. A compiler failure produces a nonzero runner result. Source hashes are checked before the pipeline and again after all stages, and component runners also perform their own relevant source-drift checks.

The output collection copies JSON and log files from each component outside its build folder. This can include historical supplementary JSON or logs already present in the checkout. The aggregate summary identifies the current designated receipt and its exact hash; that is the record to use for a specific stage. The workflow's fresh checkout and fresh runtime prevent those extra archived files from substituting for compiled proof inputs.

## Toolchain and workflow controls

The installer requires a previously nonexistent runtime directory. It verifies the SHA-256 of the Lean4.35.0 Linux release archive before extracting it. Mathlib is fetched at the exact commit `56a005855ea17e0b0958f73ec801ae140b0a1679`; its dependency manifest pins the packages used by `lake exe cache get`. The aggregate checks the compiler version and Mathlib commit. The first prerequisite stage additionally checks the full expected Lean compiler commit `eb6cafb7290e8bd5f2937522d8d804f58f02bafc`.

This is a clean rebuild of the project proofs against a pinned public Mathlib cache. It is not a source rebuild of the entire Lean compiler or every Mathlib dependency. The hosted job log confirms the expected compiler commit and all four audit results.

The checkout and upload actions are pinned to full commit hashes. The workflow has read-only repository contents permission, disables persisted checkout credentials, restricts execution to the intended repository and research branch, and has a60-minute job timeout. It runs on matching pushes or manual dispatch; no schedule or literature-monitoring service is created. The GitHub-hosted Ubuntu image is `ubuntu-latest`, so the operating-system image itself is not frozen. The mathematically relevant Lean release and Mathlib revision are pinned.

## Scientific scope of the successful run

This version verifies the earlier public PC-3084 prerequisite and supplement modules and the PC-253 finite barrier proof. It does not run the private Physics Commons checker, prove that all scientific prose is correct, establish novelty, or grant expert acceptance. It does not check the PC-252 integer certificate. In particular, its public PC-3084 prerequisite reconstruction is distinct from the maintainer's assembly and original-checker run on the registered gated target.

At this reviewed commit, round6's rank, local-protocol and entropy packages are not yet stages of `verify_published.py`. Their successful local audits must remain separate until the workflow is extended and a hosted run checks the new immutable commit. New package paths and all component runners/manifests need to be added to the allowlist and workflow triggers when that integration occurs.

## Finding

No stale-project-artifact route or material mismatch between the reviewed workflow and its reported hosted proof-rebuild result was found. The four source families named above were actually rebuilt and audited in the successful hosted job. No shared source or infrastructure file was modified during this review.

## Reviewed infrastructure hashes

| File | SHA-256 |
|---|---|
| `install_runtime.sh` | `5303bbfab1cec6389a979b09a5122c4edd23a2cb52683a0f62e25e20a7c4f73b` |
| `verify_published.py` | `438df4d35467bfa51aa13768c4dea79c62e0dba20b7755b734f94e29de71c332` |
| `source_manifest.json` | `382f70de1c25c010981b9c824da01ef55a7833dbcc31f3e47bc5540139259433` |
| `.github/workflows/physics-proofs.yml` | `005b42f6cb89c249a9b0bb65dd3c1959ae6553b2d884ce6298b64b8668296f30` |
