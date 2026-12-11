import ThermalUnitaryBound

/-! A concrete two-dimensional matrix witness attains the thermal lower bound. -/

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace ThermalMatrix
noncomputable section
open ThermalOverlap

def twoLevelProbe : Matrix Bool Bool ℂ := fun i j ↦ if i = j then 0 else 1

def twoLevelHamiltonian (κ : ℝ) : Matrix Bool Bool ℂ := realDiagonal (twoLevelEnergy κ)

theorem twoLevelProbe_isHermitian : twoLevelProbe.IsHermitian := by
  change twoLevelProbeᴴ = twoLevelProbe
  ext i j
  simp [twoLevelProbe, Matrix.conjTranspose_apply, eq_comm]

theorem twoLevelProbe_sq : twoLevelProbe * twoLevelProbe = 1 := by
  ext i j
  cases i <;> cases j <;> simp [Matrix.mul_apply, twoLevelProbe]

theorem twoLevelProbe_mem_unitaryGroup : twoLevelProbe ∈ Matrix.unitaryGroup Bool ℂ := by
  apply Matrix.mem_unitaryGroup_iff'.mpr
  change twoLevelProbeᴴ * twoLevelProbe = 1
  rw [twoLevelProbe_isHermitian.eq, twoLevelProbe_sq]

theorem twoLevelHamiltonian_isHermitian (κ : ℝ) : (twoLevelHamiltonian κ).IsHermitian := by
  apply Matrix.isHermitian_diagonal_iff.mpr
  intro i
  simp [isSelfAdjoint_iff]

theorem intensity_twoLevelProbe : intensity twoLevelProbe = swapIntensity := by
  funext ij
  by_cases h : ij.1 = ij.2 <;> simp [intensity, twoLevelProbe, swapIntensity, h]

theorem two_level_matrix_response (β κ : ℝ) :
    symmetricResponse (matrixHalfGibbs β (twoLevelHamiltonian κ)) twoLevelProbe = 1 := by
  rw [twoLevelHamiltonian, diagonal_symmetricResponse, intensity_twoLevelProbe]
  exact twoLevel_symmetricMass β κ

theorem two_level_matrix_moment (β κ : ℝ) :
    commutatorMoment (matrixHalfGibbs β (twoLevelHamiltonian κ))
      (twoLevelHamiltonian κ) twoLevelProbe = κ ^ 2 := by
  rw [twoLevelHamiltonian, diagonal_commutatorMoment, intensity_twoLevelProbe]
  exact twoLevel_energyMoment β κ

theorem two_level_matrix_overlap (β κ : ℝ) :
    regularizedTrace (matrixHalfGibbs β (twoLevelHamiltonian κ)) twoLevelProbe =
      (Real.cosh (β * κ / 2))⁻¹ := by
  rw [twoLevelHamiltonian, diagonal_regularizedTrace, intensity_twoLevelProbe]
  exact twoLevel_exact_overlap β κ

/-- Equality in the proved lower bound, for actual Gibbs matrices at every β. -/
theorem two_level_matrix_saturates (β κ : ℝ) :
    regularizedTrace (matrixHalfGibbs β (twoLevelHamiltonian κ)) twoLevelProbe =
      symmetricResponse (matrixHalfGibbs β (twoLevelHamiltonian κ)) twoLevelProbe /
        Real.cosh ((|β| / 2) * Real.sqrt
          (commutatorMoment (matrixHalfGibbs β (twoLevelHamiltonian κ))
              (twoLevelHamiltonian κ) twoLevelProbe /
            symmetricResponse (matrixHalfGibbs β (twoLevelHamiltonian κ)) twoLevelProbe)) := by
  rw [two_level_matrix_overlap, two_level_matrix_response, two_level_matrix_moment,
    div_one, Real.sqrt_sq_eq_abs, one_div]
  have h : |β| / 2 * |κ| = |β * κ / 2| := by
    rw [abs_div, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
    ring
  rw [h, Real.cosh_abs]

theorem two_level_canonical_trace_saturates (β κ : ℝ) :
    let ρ := matrixGibbsDensity β (twoLevelHamiltonian κ)
    let K := CFC.sqrt ρ
    traceResponse ρ twoLevelProbe = 1 ∧
      traceResponse ρ (commutator (twoLevelHamiltonian κ) twoLevelProbe) = κ ^ 2 ∧
      (K * twoLevelProbeᴴ * K * twoLevelProbe).trace.re = (Real.cosh (β * κ / 2))⁻¹ := by
  dsimp only
  have hρ := matrixGibbsDensity_posSemidef β (twoLevelHamiltonian κ)
    (twoLevelHamiltonian_isHermitian κ)
  rw [← symmetricResponse_sqrt _ twoLevelProbe hρ,
    ← symmetricResponse_sqrt _ (commutator (twoLevelHamiltonian κ) twoLevelProbe) hρ,
    matrixHalfGibbs_eq_sqrt β _ (twoLevelHamiltonian_isHermitian κ)]
  exact ⟨two_level_matrix_response β κ, two_level_matrix_moment β κ,
    two_level_matrix_overlap β κ⟩

theorem two_level_commutator_star_mul (κ : ℝ) :
    (commutator (twoLevelHamiltonian κ) twoLevelProbe)ᴴ *
      commutator (twoLevelHamiltonian κ) twoLevelProbe =
        ((κ ^ 2 : ℝ) : ℂ) • (1 : Matrix Bool Bool ℂ) := by
  ext i j
  cases i <;> cases j <;>
    simp [Matrix.mul_apply, Matrix.conjTranspose_apply, twoLevelHamiltonian,
      commutator_realDiagonal_apply, twoLevelProbe, twoLevelEnergy, map_ofNat] <;> ring

theorem two_level_commutator_norm (κ : ℝ) :
    ‖commutator (twoLevelHamiltonian κ) twoLevelProbe‖ = |κ| := by
  have hn := congrArg norm (two_level_commutator_star_mul κ)
  rw [Matrix.l2_opNorm_conjTranspose_mul_self, norm_smul, norm_one, mul_one,
    Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)] at hn
  apply (sq_eq_sq₀ (norm_nonneg _) (abs_nonneg κ)).mp
  rw [sq_abs]
  simpa only [pow_two] using hn

/-- The unitary operator-norm lower bound is attained by this two-level family. -/
theorem two_level_operator_norm_saturates (β κ : ℝ) :
    regularizedTrace (matrixHalfGibbs β (twoLevelHamiltonian κ)) twoLevelProbe =
      (Real.cosh ((|β| / 2) * ‖commutator (twoLevelHamiltonian κ) twoLevelProbe‖))⁻¹ := by
  rw [two_level_matrix_overlap, two_level_commutator_norm]
  have h : |β| / 2 * |κ| = |β * κ / 2| := by
    rw [abs_div, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
    ring
  rw [h, Real.cosh_abs]

end
end ThermalMatrix
