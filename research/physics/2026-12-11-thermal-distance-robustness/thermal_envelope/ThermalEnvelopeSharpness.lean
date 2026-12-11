import ThermalMatrixEnvelope
import ThermalMatrixSharpness

/-! Actual two-level unitary matrices attain the full upper thermal envelope.
Original formalization: ChatGPT. Project direction: Willy Nilsson. -/

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace ThermalMatrix
noncomputable section
open ThermalOverlap

def mixedUnitaryProbe (r : ℝ) : Matrix Bool Bool ℂ :=
  fun i j => if i = j then (Real.sqrt (1 - r) : ℂ)
    else Complex.I * (Real.sqrt r : ℂ)

theorem mixedUnitaryProbe_star_mul (r : ℝ) (hr : 0 ≤ r) (hr1 : r ≤ 1) :
    (mixedUnitaryProbe r)ᴴ * mixedUnitaryProbe r = 1 := by
  have ha : (Real.sqrt (1 - r) : ℂ) ^ 2 = ((1 - r : ℝ) : ℂ) := by
    exact_mod_cast Real.sq_sqrt (sub_nonneg.mpr hr1)
  have hb : (Real.sqrt r : ℂ) ^ 2 = (r : ℂ) := by
    exact_mod_cast Real.sq_sqrt hr
  ext i j
  cases i <;> cases j <;>
    simp [Matrix.mul_apply, Matrix.conjTranspose_apply, mixedUnitaryProbe,
      Complex.conj_ofReal, Complex.conj_I]
  all_goals ring_nf
  all_goals simp_all [Complex.I_sq]

theorem mixedUnitaryProbe_mem (r : ℝ) (hr : 0 ≤ r) (hr1 : r ≤ 1) :
    mixedUnitaryProbe r ∈ Matrix.unitaryGroup Bool ℂ := by
  apply Matrix.mem_unitaryGroup_iff'.mpr
  exact mixedUnitaryProbe_star_mul r hr hr1

theorem mixedUnitaryProbe_intensity (r : ℝ) (hr : 0 ≤ r) (hr1 : r ≤ 1) :
    intensity (mixedUnitaryProbe r) = mixedTwoLevelIntensity r := by
  funext ij
  by_cases h : ij.1 = ij.2
  · simp [intensity, mixedUnitaryProbe, mixedTwoLevelIntensity, h,
      Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (Real.sqrt_nonneg _),
      Real.sq_sqrt (sub_nonneg.mpr hr1)]
  · simp [intensity, mixedUnitaryProbe, mixedTwoLevelIntensity, h,
      Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (Real.sqrt_nonneg _),
      Real.sq_sqrt hr]

theorem mixed_unitary_matrix_response (β Ω r : ℝ) (hr : 0 ≤ r) (hr1 : r ≤ 1) :
    symmetricResponse (matrixHalfGibbs β (twoLevelHamiltonian Ω))
      (mixedUnitaryProbe r) = 1 := by
  rw [twoLevelHamiltonian, diagonal_symmetricResponse,
    mixedUnitaryProbe_intensity r hr hr1]
  exact mixedTwoLevel_symmetricMass β Ω r

theorem mixed_unitary_matrix_moment (β Ω r : ℝ) (hr : 0 ≤ r) (hr1 : r ≤ 1) :
    commutatorMoment (matrixHalfGibbs β (twoLevelHamiltonian Ω))
      (twoLevelHamiltonian Ω) (mixedUnitaryProbe r) = r * Ω ^ 2 := by
  rw [twoLevelHamiltonian, diagonal_commutatorMoment,
    mixedUnitaryProbe_intensity r hr hr1]
  exact mixedTwoLevel_energyMoment β Ω r

theorem mixed_unitary_matrix_overlap (β Ω r : ℝ) (hr : 0 ≤ r) (hr1 : r ≤ 1) :
    regularizedTrace (matrixHalfGibbs β (twoLevelHamiltonian Ω))
      (mixedUnitaryProbe r) = 1 - r + r / Real.cosh (β * Ω / 2) := by
  rw [twoLevelHamiltonian, diagonal_regularizedTrace,
    mixedUnitaryProbe_intensity r hr hr1]
  exact mixedTwoLevel_exact_overlap β Ω r

/-- Every allowed normalized second moment is attained by an actual unitary
at the upper-envelope boundary in an actual two-level Gibbs state. -/
theorem mixed_unitary_matrix_saturates (β Ω r : ℝ) (hr : 0 ≤ r) (hr1 : r ≤ 1)
    (hΩ : Ω ≠ 0) :
    mixedUnitaryProbe r ∈ Matrix.unitaryGroup Bool ℂ ∧
      regularizedTrace (matrixHalfGibbs β (twoLevelHamiltonian Ω))
          (mixedUnitaryProbe r) =
        symmetricResponse (matrixHalfGibbs β (twoLevelHamiltonian Ω))
            (mixedUnitaryProbe r) -
          ((1 - (Real.cosh ((β / 2) * Ω))⁻¹) / Ω ^ 2) *
            commutatorMoment (matrixHalfGibbs β (twoLevelHamiltonian Ω))
              (twoLevelHamiltonian Ω) (mixedUnitaryProbe r) := by
  refine ⟨mixedUnitaryProbe_mem r hr hr1, ?_⟩
  rw [twoLevelHamiltonian, diagonal_regularizedTrace, diagonal_symmetricResponse,
    diagonal_commutatorMoment, mixedUnitaryProbe_intensity r hr hr1]
  exact mixedTwoLevel_upper_saturates β Ω r hΩ

end
end ThermalMatrix
