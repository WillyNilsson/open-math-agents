import DensityDynamics
import TraceBound

/-! A dimension-free all-target bound for actual Pauli-Z density responses.
The state is any positive semidefinite trace-one matrix on the full qubit Fock
space. No Gibbs, Gaussian, locality, or temperature assumption is imposed. -/

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.CollectiveDensity
noncomputable section
open PC3084.SpinTransfer PC3084.SpinDynamics

/-- The literal half-density regularization, using the canonical positive square root. -/
def densityResponse (n : ℕ) (h : Matrix (Fin n) (Fin n) ℂ) (ρ : Op n)
    (t : ℝ) (i j : Fin n) : ℝ :=
  let D := physicalDensityCommutator n h t i j
  (CFC.sqrt ρ * Dᴴ * CFC.sqrt ρ * D).trace.re

theorem physicalDensityCommutator_norm_le (n : ℕ)
    (h : Matrix (Fin n) (Fin n) ℂ) (hh : h.IsHermitian) (t : ℝ) (i j : Fin n) :
    ‖physicalDensityCommutator n h t i j‖ ≤
      8 * ‖oneParticlePropagator n h t i j‖ := by
  rw [physicalDensityCommutator_eq n h t hh]
  exact densityCommutator_norm_le _ _ _
    (linearAnnihilator_anti n _ j) (linearAnnihilator_mixed n _ j)
    (linearAnnihilator_norm_le n _ (propagator_row_normalized n h t hh i))
    (annihilator_norm_le n j)

/-- A resolved pair response is bounded by the actual transition probability. -/
theorem densityResponse_le_transition_probability (n : ℕ)
    (h : Matrix (Fin n) (Fin n) ℂ) (hh : h.IsHermitian) (ρ : Op n)
    (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) (t : ℝ) (i j : Fin n) :
    densityResponse n h ρ t i j ≤ 64 * ‖oneParticlePropagator n h t i j‖ ^ 2 := by
  have htrace' : ρ.trace.re = 1 := by rw [htrace]; rfl
  have ht := PC3084.TraceBound.density_regularized_trace_le ρ
    (physicalDensityCommutator n h t i j) hρ htrace'
  have hn := physicalDensityCommutator_norm_le n h hh t i j
  change (CFC.sqrt ρ * (physicalDensityCommutator n h t i j)ᴴ *
    CFC.sqrt ρ * physicalDensityCommutator n h t i j).trace.re ≤ _
  nlinarith [norm_nonneg (physicalDensityCommutator n h t i j),
    norm_nonneg (oneParticlePropagator n h t i j)]

/-- A slightly more general statement for an arbitrary normalized Hermitian factor. -/
theorem normalized_factor_collective_bound (n : ℕ)
    (h : Matrix (Fin n) (Fin n) ℂ) (hh : h.IsHermitian) (K : Op n)
    (hK : K.IsHermitian) (htrace : (K * K).trace.re = 1) (t : ℝ) (i : Fin n) :
    (∑ j, (K * (physicalDensityCommutator n h t i j)ᴴ * K *
      physicalDensityCommutator n h t i j).trace.re) ≤ 64 := by
  calc
    _ ≤ ∑ j, ‖physicalDensityCommutator n h t i j‖ ^ 2 := by
      apply Finset.sum_le_sum
      intro j _
      exact PC3084.TraceBound.normalized_regularized_trace_le _ _ hK htrace
    _ ≤ 64 := quadratic_density_collective_norm_bound n h hh t i

/-- All targets, every time, and every density matrix for the actual finite Fock dynamics.
This theorem sums only the on-site Pauli-Z density-probe family. -/
theorem quadratic_density_all_targets_bound (n : ℕ)
    (h : Matrix (Fin n) (Fin n) ℂ) (hh : h.IsHermitian) (ρ : Op n)
    (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) (t : ℝ) (i : Fin n) :
    ∑ j, densityResponse n h ρ t i j ≤ 64 := by
  calc
    _ ≤ ∑ j, 64 * ‖oneParticlePropagator n h t i j‖ ^ 2 := by
      apply Finset.sum_le_sum
      intro j _
      exact densityResponse_le_transition_probability n h hh ρ hρ htrace t i j
    _ = 64 := by rw [← Finset.mul_sum, propagator_row_normalized n h t hh i, mul_one]

/-- The mean response over the selected density probes is at most 64/n. -/
theorem quadratic_density_average_bound (n : ℕ)
    (h : Matrix (Fin n) (Fin n) ℂ) (hh : h.IsHermitian) (ρ : Op n)
    (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) (t : ℝ) (i : Fin n) :
    (∑ j, densityResponse n h ρ t i j) / (n : ℝ) ≤ 64 / (n : ℝ) :=
  div_le_div_of_nonneg_right
    (quadratic_density_all_targets_bound n h hh ρ hρ htrace t i) (Nat.cast_nonneg n)

end
end PC3084.CollectiveDensity
