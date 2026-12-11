import LocalPropagator
import LocalThermal
import ParityRankCorollaries

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.LocalWitness
noncomputable section
open PC3084.SpinTransfer PC3084.InteractingWitness PC3084.MajoranaCompletion
open PC3084.ResponseStability PC3084.SharpRank

local instance sixDecidableSharp : DecidableEq (Qubits 6) := qubitsDecidableEq 6

def sharpGap : ℝ := 1 - Real.sqrt 5 / 3

theorem sharpGap_positive : 0 < sharpGap := by
  have h : Real.sqrt (5:ℝ) < 3 := (Real.sqrt_lt (by norm_num) (by norm_num)).2 (by norm_num)
  unfold sharpGap
  linarith

lemma sharpGap_eq :
    (Real.sqrt 24 - Real.sqrt (40/3 : ℝ)) / (2 * Real.sqrt 6) = sharpGap := by
  have h4 : Real.sqrt (4:ℝ) = 2 := by
    rw [show (4:ℝ) = 2^2 by norm_num, Real.sqrt_sq (by norm_num)]
  have h9 : Real.sqrt (9:ℝ) = 3 := by
    rw [show (9:ℝ) = 3^2 by norm_num, Real.sqrt_sq (by norm_num)]
  have h24 : Real.sqrt (24:ℝ) = 2 * Real.sqrt 6 := by
    rw [show (24:ℝ) = 4*6 by norm_num, Real.sqrt_mul (by norm_num), h4]
  have h40 : Real.sqrt (40/3:ℝ) = 2 * Real.sqrt 6 * Real.sqrt 5 / 3 := by
    rw [show (40/3:ℝ) = (4*6*5)/9 by norm_num, Real.sqrt_div (by norm_num),
      Real.sqrt_mul (by norm_num), Real.sqrt_mul (by norm_num), h4, h9]
  rw [h24, h40]
  unfold sharpGap
  have h6 : Real.sqrt (6:ℝ) ≠ 0 := ne_of_gt (by positivity)
  field_simp [h6]

/-- The newly sharp finite-size budget is 40/3 for six modes. -/
theorem six_mode_sharp_budget
    (R : Matrix (MajoranaCoordinates 6) (MajoranaCoordinates 6) ℝ)
    (hR : R * Rᵀ = 1) (a b : MajoranaCoordinates 6) (hab : a ≠ b)
    (ρ : Op 6) (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) :
    (∑ j, sourceDensityResponse 6 (rotatedSource 6 R a b) ρ j) ≤ 40/3 := by
  have h := rotated_bilinear_all_state_bound 6 (by norm_num) R hR a b hab ρ hρ htrace
  norm_num at h ⊢
  exact h

/-- Combining the local interacting output and the arbitrary-rank theorem
improves the operator-norm separation to 1 - sqrt(5)/3, approximately 0.254644. -/
theorem local_sharp_distance
    (R : Matrix (MajoranaCoordinates 6) (MajoranaCoordinates 6) ℝ)
    (hR : R * Rᵀ = 1) (a b : MajoranaCoordinates 6) (hab : a ≠ b) :
    sharpGap ≤ ‖output - rotatedSource 6 R a b‖ := by
  let B : Fin 6 → Op 6 := fun j => onSite 6 j pauliZ
  have hB (j : Fin 6) : ‖B j‖ ≤ 1 :=
    (PC3084.SpinNorms.hermitian_involution_norm _ (density_star _ _) (density_sq _ _)).le
  have hX : response mixed output B = 24 := local_collective_response
  have hY : response mixed (rotatedSource 6 R a b) B ≤ 40/3 :=
    six_mode_sharp_budget R hR a b hab mixed mixed_positive mixed_trace
  have hd := distance_lower_bound mixed output (rotatedSource 6 R a b) B
    mixed_positive mixed_trace hB (by norm_num) (40/3) hY
  rw [hX] at hd
  have hs : (0:ℝ) ≤ Real.sqrt 24 - Real.sqrt (40/3:ℝ) :=
    sub_nonneg.mpr (Real.sqrt_le_sqrt (by norm_num))
  simpa only [max_eq_right hs, Fintype.card_fin, Nat.cast_ofNat, sharpGap_eq] using hd

/-- The sharp comparison budget also holds in the actual Ising Gibbs preparation. -/
theorem thermal_sharp_budget (w : Fin 5 → ℝ) (T : ℝ) (hT : 0 < T)
    (R : Matrix (MajoranaCoordinates 6) (MajoranaCoordinates 6) ℝ)
    (hR : R * Rᵀ = 1) (a b : MajoranaCoordinates 6) (hab : a ≠ b) :
    (∑ j, sourceDensityResponse 6 (rotatedSource 6 R a b)
      (gibbsDensity (isingPreparation w) T) j) ≤ 40/3 :=
  six_mode_sharp_budget R hR a b hab _
    (gibbsDensity_posSemidef _ T (isingPreparation_isHermitian w) hT)
    (gibbsDensity_trace _ T (isingPreparation_isHermitian w) hT)

end
end PC3084.LocalWitness
