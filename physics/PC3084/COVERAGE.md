# Formal coverage: completed registered counterexample

## Main conclusion

PC3084.FullCounterexample.counterexample proves the exact proposition

~~~lean
∃ (F : PC003084.Family) (T rate : ℝ),
  F.HasThermalGrowth T rate ∧ 2 * Real.pi * T < rate
~~~

The modular proof has compiled using the actual supplied Challenge definitions. Its complete axiom closure is propext, Classical.choice and Quot.sound; it does not depend on either original unfinished target. The standalone submission reproduces the required functional definitions and exposes this proof under the registered name PC003084.thermalChaosCounterexample.

The earlier gap list is preserved in [historical/seven_module_COVERAGE.md](historical/seven_module_COVERAGE.md). All physical-family obligations listed there for the simplified registered counterexample have now been discharged. The official comparator's separate outcome is in [CHECKER_STATUS.md](CHECKER_STATUS.md).

## Completed statement mapping

| Obligation | Verified result |
|---|---|
| Actual product basis | QubitTensor uses configurations Fin N → Fin 2, identical to constant local dimension two in the task. Tensor multiplication and on-site formulas are proved. |
| Correct embeddings and locality | OfficialLocality identifies the concrete matrices with the actual onSite and embed definitions, and proves literal IsKLocal 2 with its finite-subset sum witness. |
| Hermiticity and norms | AdmissibilityBounds uses the registered L2 operator norm. It proves probe norm one, Hamiltonian norm ≤4N, and local commutator norm ≤16 for every local contraction. |
| Couplings and spectators | EngineeredWeights proves all couplings bounded by four and exactly zero after the active segment. |
| Concrete fermionic algebra | JordanWigner derives anticommutation, quadratic closure, conserved unitary parity, endpoint commutators and the nearest-neighbor Pauli identity from explicit matrices. |
| Exact dynamics | DynamicsBridge derives exponential conjugation from finite commutator closure; no ODE or dynamical evolution identity is assumed. |
| Gibbs normalization | GibbsThermal proves half-factor multiplication, conservation under exponentiation, positive/nonzero partition trace, and exact cancellation. |
| Transfer amplitude | PerfectTransfer proves the product-spin amplitude; DickeCompression proves the normalized layer intertwiner and endpoint conditions; EngineeredTransfer proves spectator inclusion. No transfer or compression identity remains a hypothesis. |
| Physical correlator | EngineeredTransfer proves the actual finite-chain correlator equals the sine-power profile for every real time and every positive temperature. |
| All system sizes | ChainIndexFit proves the positive odd logarithmic separation is ≤m+1 for every m. Selected sites are distinct, with no small-system modification. |
| Growth quantifiers | ScalarWindow supplies the exact inverse-system-size prefactor, positive microscopic cutoff, diverging duration, uniform relative fit, and simultaneous uniform smallness. |
| Official family and conclusion | OfficialFamily proves literal IsAdmissible. FullCounterexample identifies the registered correlator with the scalar response and supplies F, T=1, rate=8 with 2π<8. |

The standalone dependency closure contains 20 local source modules. The three additional baseline collective-response modules below are not needed for this target.

## Broader manuscript results remain separate

MatrixCore proves the weighted finite response-matrix estimate, including construction of its nested-vector decomposition, from its stated matrix hypotheses. The Hamiltonian derivation of the strip sum rule and rectangular bounds is separate.

SpectralGram proves the explicit thermal spectral Gram matrix is positive semidefinite. Identifying that matrix with the broader manuscript's boundary derivative remains separate.

GrowthWindow proves a strict rate bound and finite-window deficit from a global thermal integral budget. The registered selected-pair hypotheses do not supply that budget, and the proof never silently assumes that they do. This conditional collective statement is consistent with the exceptional selected pair in the completed counterexample.

Thus a complete registered counterexample is not a claim that every broader manuscript theorem or its stronger complete-graph construction has been formalized. The amended manuscript's all-probe commutator-constant correction remains in force.

## Validation and interpretation

The final theorem is a fully quantified physical-family counterexample. Local kernel verification, standalone compilation, official comparison and hosted human review are recorded as distinct steps.

The statement concerns one selected pair and permits spectator qubits. It does not certify extensive chaotic scrambling, establish priority, or invalidate stronger chaos-bound formulations with further assumptions. See [SEMANTIC_STATEMENT_AUDIT.md](SEMANTIC_STATEMENT_AUDIT.md).
