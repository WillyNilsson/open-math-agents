# Integrated joint-crossover and Lean verification receipt

Verified on 11 December 2026. Project direction: Willy Nilsson. Research,
formalization, code and verification: ChatGPT, GPT-6 Astra Pro.

## Exact tested source

Both workflows ran successfully at commit
`2fb683d23d67e87e0d50cb777c475a2c2efc9e0f` in
`WillyNilsson/open-math-agents`, branch
`research/finite-swap-glass-20261211`.

| Workflow | Result | Retained evidence |
|---|---|---|
| [Research run 48819609226](https://github.com/WillyNilsson/open-math-agents/actions/runs/48819609226) | All six check programs passed | [Artifact 16541205612](https://github.com/WillyNilsson/open-math-agents/actions/runs/48819609226/artifacts/16541205612) |
| [Lean run 48819609138](https://github.com/WillyNilsson/open-math-agents/actions/runs/48819609138) | Build and exhaustive audit of 33 declarations passed | [Artifact 16539858063](https://github.com/WillyNilsson/open-math-agents/actions/runs/48819609138/artifacts/16539858063) |

Both archives were downloaded. Their SHA-256 digests were checked before
extraction:

- Research: `9d59fe84f554a775e8f63faa19282b3c3d55490b5a7c7d1abadbce1bb4fdfa46`, 34321 bytes.
- Lean: `c6e35c540c8a10b42dcc88528362a5564756553fa02eb4153f5c77841fbf8e34`, 3502 bytes.

Every research source hash, output-log hash and result-file hash recorded
by the runner was checked. Every Lean source, dependency-lock and audit-script
hash recorded by the Lean workflow matches the publication. The current
machine-readable receipt also records all tested Python, Lean, workflow and
build-configuration hashes so later documentation-only updates can be
checked without obscuring the source that actually ran.

## Research checks

The successful programs were:

1. `glass_fast_limit/verify_fast_swap.py`.
2. `glass_uniform/verify_uniform_gap.py`.
3. `glass_numerics/verify_empty_interval_witness.py`.
4. `glass_corrector/verify_uniform_corrector.py`.
5. `glass_numerics/explore_finite_swaps.py --large`.
6. `joint_limit/verify_joint_crossover.py`.

They ran with Python 3.12.16 and the pinned dependency versions. The runner's
combined measured program time was approximately 12.18 seconds in this CI
run; setup and Lean compilation are separate. The exact joint checker
covers the documented finite cross matrices, quadratic-energy examples,
reservoir and full-model Poisson comparisons, heterogeneous generators,
and symbolic identities.

[Verification summary and source hashes](verification_summary.json) and
[the joint checker output](joint_limit_verify_joint_crossover.txt) retain
the actual CI observations. All six result JSON files in the scientific
subdirectories are the corresponding verified CI outputs.

## Lean checks

The clean build compiled all three modules using Lean 4.35.0 and pinned
mathlib revision `56a005855ea17e0b0958f73ec801ae140b0a1679`. The exhaustive
source-derived audit checked all 33 public theorem and lemma declarations.
Only `propext`, `Classical.choice`, and `Quot.sound` occurred in their axiom
lists. The build had non-fatal linter/style warnings; the build and audit
both exited successfully.

[Lean receipt](LEAN_ACTIONS_RECEIPT.md),
[declaration and source-hash audit](lean/lean-verification.json), and
[printed axiom lists](lean/axioms.log) specify this scope.

## Interpretation

The new arbitrary-size crossover, sharp joint error and density-envelope
results are written proofs with separate internal AI-assisted review.
Finite exact certificates support their algebra and implementation;
floating full-generator outputs remain diagnostics. The 33 Lean statements
are genuine supporting components, not an end-to-end formalization of the
stochastic model, the block argument or the limiting proof.

These workflow results establish reproducibility and the stated formal
components. They do not establish mathematical priority, external peer
review, or completion of the molecular glass-transition landmark PC-911.

The current receipts, observations and documentation are retained in a
follow-up commit with no changes to the tested code or configuration.
The tested commit above remains the authoritative source snapshot.
