import StaticEvolution
import StaticThermal

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.LocalStatic
noncomputable section
open PC3084.SpinTransfer PC3084.SpinDynamics
open PC3084.InteractingWitness PC3084.MajoranaCompletion PC3084.LocalWitness

local instance sixDecidableStaticMain : DecidableEq (Qubits 6) := qubitsDecidableEq 6

/-- Literal physical Heisenberg evolution in the Gibbs state of the same
bounded, time-independent, nearest-neighbor two-body Hamiltonian. -/
theorem static_dynamical_gibbs_bounds (β : ℝ) :
    8 + 16 * (Real.cosh (2 * |β|))⁻¹ ≤
      (∑ j, sourceDensityResponse 6
        (timeEvolution staticHamiltonian (onSite 6 5 pauliZ) (3*Real.pi/4))
        (staticDensity β) j) ∧
    (∑ j, sourceDensityResponse 6
      (timeEvolution staticHamiltonian (onSite 6 5 pauliZ) (3*Real.pi/4))
      (staticDensity β) j) ≤ 24 := by
  rw [static_exact_transfer]
  exact static_thermal_response_bounds β

/-- The actual static evolution exceeds the finite-size quadratic density budget. -/
theorem static_dynamical_exceeds_budget (β : ℝ) (hβ : |β| ≤ 1/2) :
    (40/3 : ℝ) < ∑ j, sourceDensityResponse 6
      (timeEvolution staticHamiltonian (onSite 6 5 pauliZ) (3*Real.pi/4))
      (staticDensity β) j := by
  rw [static_exact_transfer]
  exact static_thermal_exceeds_budget β hβ

/-- At temperature two in the fixed local-energy units, the response even
exceeds the older size-independent budget sixteen. -/
theorem static_at_temperature_two :
    (16 : ℝ) < ∑ j, sourceDensityResponse 6
      (timeEvolution staticHamiltonian (onSite 6 5 pauliZ) (3*Real.pi/4))
      (staticDensity (1/2)) j := by
  have h := (static_dynamical_gibbs_bounds (1/2)).1
  have hl := static_lower_gt_sixteen (1/2) (by norm_num)
  linarith

/-- The same exact static evolution has response24 in the maximally mixed state. -/
theorem static_dynamical_mixed_response :
    (∑ j, sourceDensityResponse 6
      (timeEvolution staticHamiltonian (onSite 6 5 pauliZ) (3*Real.pi/4)) mixed j) = 24 := by
  rw [static_exact_transfer]
  exact local_collective_response

/-- A state-independent operator-norm separation from the specified original
Majorana-bilinear density orbit. -/
theorem static_dynamical_sharp_distance
    (R : Matrix (MajoranaCoordinates 6) (MajoranaCoordinates 6) ℝ)
    (hR : R * Rᵀ = 1) (a b : MajoranaCoordinates 6) (hab : a ≠ b) :
    sharpGap ≤ ‖timeEvolution staticHamiltonian (onSite 6 5 pauliZ) (3*Real.pi/4) -
      rotatedSource 6 R a b‖ := by
  rw [static_exact_transfer]
  exact local_sharp_distance R hR a b hab

/-- The same-H Gibbs witness separately supplies its temperature-dependent gap. -/
theorem static_dynamical_thermal_distance (β : ℝ)
    (R : Matrix (MajoranaCoordinates 6) (MajoranaCoordinates 6) ℝ)
    (hR : R * Rᵀ = 1) (a b : MajoranaCoordinates 6) (hab : a ≠ b) :
    staticThermalGap β ≤
      ‖timeEvolution staticHamiltonian (onSite 6 5 pauliZ) (3*Real.pi/4) -
        rotatedSource 6 R a b‖ := by
  rw [static_exact_transfer]
  exact static_thermal_distance β R hR a b hab

end
end PC3084.LocalStatic
