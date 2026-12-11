import StaticProperties
import ThermalUnitaryBound
import Mathlib.Analysis.Complex.ExponentialBounds

open Matrix Kronecker
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.LocalStatic
noncomputable section
open PC3084.SpinTransfer PC3084.InteractingWitness PC3084.LocalWitness
open PC3084.MajoranaCompletion PC3084.ResponseStability ThermalMatrix

local instance sixDecidableStaticThermal : DecidableEq (Qubits 6) := qubitsDecidableEq 6

/-- The state is the actual normalized exponential of the static transfer Hamiltonian. -/
def staticDensity (β : ℝ) : Op 6 := matrixGibbsDensity β staticHamiltonian

theorem staticDensity_positive (β : ℝ) : (staticDensity β).PosSemidef :=
  matrixGibbsDensity_posSemidef β staticHamiltonian staticHamiltonian_isHermitian

theorem staticDensity_trace (β : ℝ) : (staticDensity β).trace = 1 :=
  matrixGibbsDensity_trace_one β staticHamiltonian staticHamiltonian_isHermitian

def channel (j : Fin 6) : Op 6 := output * onSite 6 j pauliZ

def channelUnitary (j : Fin 6) : Matrix.unitaryGroup (Qubits 6) ℂ :=
  ⟨channel j, Matrix.mem_unitaryGroup_iff'.2 (output_channel_unitary j)⟩

lemma channel_norm_le (j : Fin 6) : ‖channel j‖ ≤ 1 := by
  calc
    _ ≤ ‖output‖ * ‖onSite 6 j pauliZ‖ := norm_mul_le _ _
    _ = 1 := by rw [output_norm,
      PC3084.SpinNorms.hermitian_involution_norm _ (density_star _ _) (density_sq _ _)]; norm_num

/-- Exactly the first XX edge and the target's own XX edge can contribute. -/
lemma pulse_channel_commutator (p : Fin 5) (j : Fin 6) :
    comm (pulse p) (channel j) =
      if (p = 4 ∧ 2 ≤ j.val) ∨ (p = 2 ∧ 2 ≤ j.val ∧ j.val < 4) ∨
        (p = 0 ∧ 4 ≤ j.val) then (2 : ℂ) • (pulse p * channel j) else 0 := by
  rw [pulse_words]
  unfold channel
  rw [exact_output]
  fin_cases p <;> fin_cases j <;>
    norm_num [PC3084.SpinTransfer.comm, site0, site1, site2, site3, site4, site5,
      word6, ← Matrix.mul_kronecker_mul, pauliX_sq, pauliY_sq, pauliZ_sq,
      pauliXY, pauliYX, pauliYZ, pauliZY, pauliXZ, pauliZX,
      Matrix.smul_kronecker, Matrix.kronecker_smul, smul_smul,
      tensor_neg_left, tensor_neg_right, Complex.I_mul_I] <;> module

lemma static_channel_commutator (j : Fin 6) :
    comm staticHamiltonian (channel j) =
      if j.val < 2 then 0 else
      (2 : ℂ) • (((coupling 4 : ℂ) • pulse 4 +
        if j.val < 4 then (coupling 2 : ℂ) • pulse 2 else
          (coupling 0 : ℂ) • pulse 0) * channel j) := by
  rw [staticHamiltonian_eq_sum]
  have heq : comm (∑ p : Fin 5, (coupling p : ℂ) • pulse p) (channel j) =
      ∑ p : Fin 5, (coupling p : ℂ) • comm (pulse p) (channel j) := by
    simp [PC3084.SpinTransfer.comm, Finset.sum_mul, Finset.mul_sum,
      smul_sub, Finset.sum_sub_distrib]
  rw [heq]
  simp only [pulse_channel_commutator]
  fin_cases j <;> norm_num [Fin.sum_univ_succ] <;>
    simp only [add_mul, smul_mul_assoc, smul_add] <;> module

lemma static_channel_norm_le_four (j : Fin 6) : ‖comm staticHamiltonian (channel j)‖ ≤ 4 := by
  rw [static_channel_commutator]
  split_ifs with hj hj4
  · norm_num
  · rw [norm_smul]
    norm_num only [Complex.norm_ofNat]
    have hb : ‖(coupling 4 : ℂ) • pulse 4 + (coupling 2 : ℂ) • pulse 2‖ ≤ 2 :=
      (norm_add_le _ _).trans (by linarith [local_term_norm 4, local_term_norm 2])
    have hm := norm_mul_le ((coupling 4 : ℂ) • pulse 4 + (coupling 2 : ℂ) • pulse 2) (channel j)
    have hprod := mul_le_mul hb (channel_norm_le j) (norm_nonneg _) (by norm_num : (0:ℝ) ≤ 2)
    nlinarith
  · rw [norm_smul]
    norm_num only [Complex.norm_ofNat]
    have hb : ‖(coupling 4 : ℂ) • pulse 4 + (coupling 0 : ℂ) • pulse 0‖ ≤ 2 :=
      (norm_add_le _ _).trans (by linarith [local_term_norm 4, local_term_norm 0])
    have hm := norm_mul_le ((coupling 4 : ℂ) • pulse 4 + (coupling 0 : ℂ) • pulse 0) (channel j)
    have hprod := mul_le_mul hb (channel_norm_le j) (norm_nonneg _) (by norm_num : (0:ℝ) ≤ 2)
    nlinarith

lemma static_channel_zero (j : Fin 6) (hj : j.val < 2) : comm staticHamiltonian (channel j) = 0 := by
  simp [static_channel_commutator, hj]

def channelAffinity (β : ℝ) (j : Fin 6) : ℝ :=
  (CFC.sqrt (staticDensity β) * (channel j)ᴴ * CFC.sqrt (staticDensity β) * channel j).trace.re

lemma channelAffinity_bounds (β : ℝ) (j : Fin 6) :
    (Real.cosh ((|β|/2) * ‖comm staticHamiltonian (channel j)‖))⁻¹ ≤ channelAffinity β j ∧
      channelAffinity β j ≤ 1 := by
  exact gibbs_unitary_trace_bounds β staticHamiltonian staticHamiltonian_isHermitian (channelUnitary j)

lemma channelAffinity_first_two (β : ℝ) (j : Fin 6) (hj : j.val < 2) :
    channelAffinity β j = 1 := by
  have h := channelAffinity_bounds β j
  rw [static_channel_zero j hj, norm_zero, mul_zero, Real.cosh_zero, inv_one] at h
  exact le_antisymm h.2 h.1

lemma channelAffinity_lower (β : ℝ) (j : Fin 6) :
    (Real.cosh (2 * |β|))⁻¹ ≤ channelAffinity β j := by
  have harg : |β|/2 * ‖comm staticHamiltonian (channel j)‖ ≤ 2 * |β| := by
    nlinarith [mul_le_mul_of_nonneg_left (static_channel_norm_le_four j) (abs_nonneg β)]
  have hc : Real.cosh (|β|/2 * ‖comm staticHamiltonian (channel j)‖) ≤ Real.cosh (2 * |β|) :=
    Real.cosh_le_cosh.mpr (by
      rw [abs_of_nonneg (show 0 ≤ |β|/2 * ‖comm staticHamiltonian (channel j)‖ by positivity),
        abs_of_nonneg (show 0 ≤ 2 * |β| by positivity)]
      exact harg)
  have hi := one_div_le_one_div_of_le (Real.cosh_pos (|β|/2 * ‖comm staticHamiltonian (channel j)‖)) hc
  have hi' : (Real.cosh (2 * |β|))⁻¹ ≤
      (Real.cosh (|β|/2 * ‖comm staticHamiltonian (channel j)‖))⁻¹ := by
    simpa only [one_div] using hi
  exact hi'.trans (channelAffinity_bounds β j).1

lemma static_response_channel (β : ℝ) (j : Fin 6) :
    sourceDensityResponse 6 output (staticDensity β) j = 4 * channelAffinity β j := by
  unfold sourceDensityResponse
  rw [output_commutator]
  change (CFC.sqrt (staticDensity β) * ((2 : ℂ) • channel j)ᴴ *
    CFC.sqrt (staticDensity β) * ((2 : ℂ) • channel j)).trace.re = _
  simp only [Matrix.conjTranspose_smul, smul_mul_assoc, mul_smul_comm,
    smul_smul, Matrix.trace_smul, channelAffinity]
  norm_num [Complex.mul_re]

/-- Same-Hamiltonian Gibbs response, at every real finite inverse temperature. -/
theorem static_thermal_response_bounds (β : ℝ) :
    8 + 16 * (Real.cosh (2 * |β|))⁻¹ ≤
      (∑ j, sourceDensityResponse 6 output (staticDensity β) j) ∧
    (∑ j, sourceDensityResponse 6 output (staticDensity β) j) ≤ 24 := by
  simp only [static_response_channel]
  constructor
  · have h0 := channelAffinity_first_two β 0 (by norm_num)
    have h1 := channelAffinity_first_two β 1 (by norm_num)
    have h2 := channelAffinity_lower β 2
    have h3 := channelAffinity_lower β 3
    have h4 := channelAffinity_lower β 4
    have h5 := channelAffinity_lower β 5
    norm_num [Fin.sum_univ_succ]
    linarith
  · calc
      _ ≤ ∑ j : Fin 6, (4 : ℝ) * 1 := by
        exact Finset.sum_le_sum fun j _ ↦ mul_le_mul_of_nonneg_left (channelAffinity_bounds β j).2 (by norm_num)
      _ = 24 := by norm_num


/-- The inverse-temperature parameter multiplies the actual same Hamiltonian. -/
theorem staticDensity_eq_exp (β : ℝ) :
    staticDensity β =
      ((((NormedSpace.exp (((-β : ℝ) : ℂ) • staticHamiltonian)).trace.re)⁻¹ : ℝ) : ℂ) •
        NormedSpace.exp (((-β : ℝ) : ℂ) • staticHamiltonian) := rfl

lemma cosh_one_lt_two : Real.cosh (1 : ℝ) < 2 := by
  have he := Real.exp_one_lt_three
  have hm : Real.exp (-1 : ℝ) < 1 := Real.exp_lt_one_iff.mpr (by norm_num)
  rw [Real.cosh_eq]
  linarith

lemma static_lower_gt_sixteen (β : ℝ) (hβ : |β| ≤ 1/2) :
    16 < 8 + 16 * (Real.cosh (2 * |β|))⁻¹ := by
  have ha : 2 * |β| ≤ 1 := by linarith
  have hc : Real.cosh (2 * |β|) < 2 := by
    apply lt_of_le_of_lt _ cosh_one_lt_two
    apply Real.cosh_le_cosh.mpr
    rw [abs_of_nonneg (show 0 ≤ 2 * |β| by positivity), abs_one]
    exact ha
  have hi := one_div_lt_one_div_of_lt (Real.cosh_pos (2 * |β|)) hc
  have hh : (1/2 : ℝ) < (Real.cosh (2 * |β|))⁻¹ := by simpa only [one_div] using hi
  linarith

/-- Includes beta=1/2, i.e. temperature two in the fixed local energy units. -/
theorem static_thermal_exceeds_budget (β : ℝ) (hβ : |β| ≤ 1/2) :
    (40/3 : ℝ) < ∑ j, sourceDensityResponse 6 output (staticDensity β) j := by
  have h := (static_thermal_response_bounds β).1
  have hl := static_lower_gt_sixteen β hβ
  linarith

theorem static_same_state_not_bilinear (β : ℝ) (hβ : |β| ≤ 1/2)
    (R : Matrix (MajoranaCoordinates 6) (MajoranaCoordinates 6) ℝ)
    (hR : R * Rᵀ = 1) (a b : MajoranaCoordinates 6) (hab : a ≠ b) :
    output ≠ rotatedSource 6 R a b := by
  intro heq
  have hupper := six_mode_sharp_budget R hR a b hab (staticDensity β)
    (staticDensity_positive β) (staticDensity_trace β)
  rw [← heq] at hupper
  exact (not_lt_of_ge hupper) (static_thermal_exceeds_budget β hβ)

/-- A temperature-dependent bound measured in the same static Gibbs state. -/
def staticThermalGap (β : ℝ) : ℝ :=
  (Real.sqrt (8 + 16 * (Real.cosh (2 * |β|))⁻¹) - Real.sqrt (40/3 : ℝ)) /
    (2 * Real.sqrt 6)

theorem static_thermal_gap_positive (β : ℝ) (hβ : |β| ≤ 1/2) :
    0 < staticThermalGap β := by
  have hL : (40/3 : ℝ) < 8 + 16 * (Real.cosh (2 * |β|))⁻¹ := by
    linarith [static_lower_gt_sixteen β hβ]
  unfold staticThermalGap
  apply div_pos _ (by positivity)
  exact sub_pos.mpr (Real.sqrt_lt_sqrt (by norm_num) hL)

/-- Quantitative distance from the specified quadratic density orbit. -/
theorem static_thermal_distance (β : ℝ)
    (R : Matrix (MajoranaCoordinates 6) (MajoranaCoordinates 6) ℝ)
    (hR : R * Rᵀ = 1) (a b : MajoranaCoordinates 6) (hab : a ≠ b) :
    staticThermalGap β ≤ ‖output - rotatedSource 6 R a b‖ := by
  let B : Fin 6 → Op 6 := fun j ↦ onSite 6 j pauliZ
  have hB (j : Fin 6) : ‖B j‖ ≤ 1 :=
    (PC3084.SpinNorms.hermitian_involution_norm _ (density_star _ _) (density_sq _ _)).le
  have hY : response (staticDensity β) (rotatedSource 6 R a b) B ≤ 40/3 :=
    six_mode_sharp_budget R hR a b hab _ (staticDensity_positive β) (staticDensity_trace β)
  have hd := distance_lower_bound (staticDensity β) output (rotatedSource 6 R a b) B
    (staticDensity_positive β) (staticDensity_trace β) hB (by norm_num) (40/3) hY
  have hX : 8 + 16 * (Real.cosh (2 * |β|))⁻¹ ≤ response (staticDensity β) output B :=
    (static_thermal_response_bounds β).1
  have hs := Real.sqrt_le_sqrt hX
  have hnum : Real.sqrt (8 + 16 * (Real.cosh (2 * |β|))⁻¹) - Real.sqrt (40/3 : ℝ) ≤
      max 0 (Real.sqrt (response (staticDensity β) output B) - Real.sqrt (40/3 : ℝ)) :=
    (sub_le_sub_right hs _).trans (le_max_right _ _)
  have hdiv := div_le_div_of_nonneg_right hnum (show 0 ≤ 2 * Real.sqrt 6 by positivity)
  exact hdiv.trans (by simpa only [Fintype.card_fin, Nat.cast_ofNat] using hd)

end
end PC3084.LocalStatic
