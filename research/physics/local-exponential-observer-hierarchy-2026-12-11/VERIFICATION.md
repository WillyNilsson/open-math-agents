# Verification status — 11 December 2026

Complete written proofs: full physical locality and exact isospectrality; lower word order and upper opposite-identity witness; arbitrary adaptive boundary-instrument lower bound and matching forward protocol; uniform coupling existence variant based on the published path transfer theorem. Independent peer review and priority determination remain outstanding.

Direct numerical diagnostics (local container, not a Physics Commons checker) passed: 6,8,10 physical qubits, all selector sectors, 216 lower-order thermal-word comparisons, 29 path transfer cases, 15 random private-ancilla protocols at the round lower bound and exact forward protocol matrix checks. The included JSON files report observed errors. All numerical outputs are diagnostics, not proofs.

## Verified Lean algebraic core

Private CI workflow 48797908426 passed the clean build and audit at commit 6d29d19816e4832ac187d571a58a3ea4586fecd9, covering 282 declarations including inherited dependencies. In particular `shifted_operator_words`, `shifted_state_words`, `exact_shifted_swap_witness`, and `shifted_swap_opposites` use only propext, Classical.choice and Quot.sound. Exact copies of the verified sources, pinned manifest and toolchain are in lean/. Reproduce the extracted subset with `cd lean && lake build && lake env lean Audit.lean`. The extracted public project has not separately undergone CI. The actual physical CAR-to-local-chain gauge, transfer and adaptive instrument assembly remain complete written arguments, not fully Lean formalized.

The preceding exact ring hierarchy also passed a separate full finite-matrix Lean build and audit (319 declarations, workflow 48796943290). Its sources are in the preceding public hierarchy package.

The additional total evolution-time lower bound in TIME_BOUND.md is a written Duhamel/Schatten-Hölder proof, not Lean verified. This is standalone research, not a benchmark submission or claim of external acceptance. No gated task content or private trajectory is included.
