# Verification status

Previous QutritRoute, ChargeSelection and BoundarySymmetry passed clean private CI workflow 48814619269 (365 distinct audited declarations, only propext, Classical.choice and Quot.sound).

The corrected new block/potential workflow 48827119890 failed; no completed audit is claimed. See private CI logs.

The current numerical workflow 48827119889 passed, including scripts/explicit_qutrit.py. Independent local runs with explicit integer sparse dtype passed 105 exact modular full-matrix trace checks through L=7 (dimension 4374), 15 arbitrary-precision integer trace checks and 20 finite-temperature sign/spectrum diagnostics through L=5. Independent control_rank.py passed exact ranks 143,286,1295 and rational cubic traces through L=7. See evidence/summary.json. These tests are checks, not all-size proofs.

The copied Lean files target the actual block multiplication, triangular powers, prefix trace recurrence, integer route/potential and modular charge selection. The full physical tensor assembly, homogeneous word expansion and trace identification, finite-temperature complex-time proof and entire simultaneous-control theorem are written proofs, not wholly Lean formalized. The extracted public project has not separately undergone CI. No independent peer review or priority determination.

## Correction

The failed block-module build was caused by order-notation ambiguity (`k<i` parsed as a principal segment) and an over-applied finite-index tactic. Corrected source commit 73f2c0bd661150e5f7b82e91fc2612d4f85f4f5f is now copied here. Its verification workflow is [48828821004](https://github.com/WillyNilsson/Physics-challenge-solution/actions/runs/48828821004); no successful completion is asserted until its result is confirmed. The companion numerical workflow 48828820970 completed successfully. All prior physical proof and exact-test scopes are unchanged.
