import ScalarWindow
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Algebra.Order.Floor.Semiring
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# An explicit scalar exponential window

This file constructs a positive odd integer transfer length and a growing window.
It is a scalar theorem. No thermal Hamiltonian realization is claimed here.
-/

open Set Filter
open scoped Topology

namespace PC3084.ExplicitWindow

noncomputable section

open PC3084.ScalarWindow

/-- The nearest positive odd integer, with ties rounded upward. -/
def chainLength (m : ℕ) : ℕ :=
  2 * Nat.floor (Real.log ((m : ℝ) + 2) / (2 * coefficient)) + 1

/-- Width for coupling g = 4. -/
def windowWidth (m : ℕ) : ℝ :=
  Real.sqrt (Real.sqrt (chainLength m : ℝ)) / 4

lemma coefficient_pos : 0 < coefficient := by
  unfold coefficient
  have := Real.log_pos (by norm_num : (1 : ℝ) < 2)
  have := Real.pi_pos
  positivity

lemma chainLength_pos (m : ℕ) : 0 < chainLength m := by
  unfold chainLength
  omega

lemma chainLength_odd (m : ℕ) : Odd (chainLength m) := by
  refine ⟨Nat.floor (Real.log ((m : ℝ) + 2) / (2 * coefficient)), ?_⟩
  unfold chainLength
  omega

lemma chainLength_rounding (m : ℕ) :
    |coefficient * (chainLength m : ℝ) - Real.log ((m : ℝ) + 2)| ≤ coefficient := by
  have hc := coefficient_pos
  have hm : 0 ≤ (m : ℝ) := by positivity
  have hlog : 0 ≤ Real.log ((m : ℝ) + 2) := Real.log_nonneg (by linarith)
  have hx : 0 ≤ Real.log ((m : ℝ) + 2) / (2 * coefficient) := by positivity
  have hl := Nat.floor_le hx
  have hr := Nat.lt_floor_add_one (Real.log ((m : ℝ) + 2) / (2 * coefficient))
  have hp : 0 < 2 * coefficient := by positivity
  have hl' := (le_div_iff₀ hp).mp hl
  have hr' := (div_lt_iff₀ hp).mp hr
  unfold chainLength
  push_cast
  apply abs_le.mpr
  constructor <;> nlinarith

lemma chainLength_tendsto : Tendsto (fun m ↦ (chainLength m : ℝ)) atTop atTop := by
  have hN : Tendsto (fun m : ℕ ↦ (m : ℝ) + 2) atTop atTop :=
    tendsto_atTop_mono (fun m ↦ by linarith) tendsto_natCast_atTop_atTop
  have hl : Tendsto (fun m : ℕ ↦ Real.log ((m : ℝ) + 2)) atTop atTop :=
    Real.tendsto_log_atTop.comp hN
  apply tendsto_atTop.mpr
  intro b
  filter_upwards [hl.eventually_ge_atTop (coefficient * (b + 1))] with m hm
  have hc := coefficient_pos
  have hr := (abs_le.mp (chainLength_rounding m)).1
  nlinarith

lemma chainLength_ge_one (m : ℕ) : (1 : ℝ) ≤ chainLength m := by
  exact_mod_cast chainLength_pos m

lemma windowWidth_nonneg (m : ℕ) : 0 ≤ windowWidth m := by
  unfold windowWidth
  positivity

lemma windowWidth_tendsto : Tendsto windowWidth atTop atTop := by
  change Tendsto (fun m ↦ Real.sqrt (Real.sqrt (chainLength m : ℝ)) / 4) atTop atTop
  have h := Real.tendsto_sqrt_atTop.comp (Real.tendsto_sqrt_atTop.comp chainLength_tendsto)
  have h' := h.const_mul_atTop (by norm_num : (0 : ℝ) < 1 / 4)
  simpa [windowWidth, Function.comp_def, div_eq_mul_inv, mul_comm] using h'

lemma width_square_ratio (m : ℕ) :
    windowWidth m ^ 2 / (chainLength m : ℝ) =
      (1 / 16 : ℝ) * (Real.sqrt (chainLength m : ℝ))⁻¹ := by
  unfold windowWidth
  rw [div_pow, Real.sq_sqrt (Real.sqrt_nonneg _)]
  norm_num
  rw [div_div, mul_comm (16 : ℝ), ← div_div, Real.sqrt_div_self]
  ring

lemma width_square_ratio_tendsto :
    Tendsto (fun m ↦ windowWidth m ^ 2 / (chainLength m : ℝ)) atTop (𝓝 0) := by
  simp_rw [width_square_ratio]
  simpa using (Real.tendsto_sqrt_atTop.comp chainLength_tendsto).inv_tendsto_atTop.const_mul
    (1 / 16 : ℝ)

lemma fourthRoot_le_sqrt (m : ℕ) :
    Real.sqrt (Real.sqrt (chainLength m : ℝ)) ≤ Real.sqrt (chainLength m : ℝ) := by
  apply (Real.sqrt_le_self_iff).mpr
  right
  exact (Real.one_le_sqrt).mpr (chainLength_ge_one m)

lemma width_ratio_tendsto :
    Tendsto (fun m ↦ windowWidth m / (chainLength m : ℝ)) atTop (𝓝 0) := by
  have hu : ∀ m, windowWidth m / (chainLength m : ℝ) ≤
      (1 / 4 : ℝ) * (Real.sqrt (chainLength m : ℝ))⁻¹ := by
    intro m
    have hn : 0 < (chainLength m : ℝ) := by exact_mod_cast chainLength_pos m
    have h := div_le_div_of_nonneg_right (fourthRoot_le_sqrt m) (le_of_lt hn)
    have h' := mul_le_mul_of_nonneg_left h (by norm_num : (0 : ℝ) ≤ 1 / 4)
    rw [Real.sqrt_div_self] at h'
    simpa [windowWidth, div_eq_mul_inv, mul_assoc, mul_comm, mul_left_comm] using h'
  apply squeeze_zero (fun m ↦ div_nonneg (windowWidth_nonneg m) (by positivity)) hu
  simpa using (Real.tendsto_sqrt_atTop.comp chainLength_tendsto).inv_tendsto_atTop.const_mul
    (1 / 4 : ℝ)

lemma window_phase_eventually : ∀ᶠ (m : ℕ) in atTop,
    |(4 : ℝ)| * windowWidth m / (chainLength m : ℝ) ≤ Real.pi / 12 := by
  have hz : Tendsto (fun m ↦ (4 : ℝ) * windowWidth m / (chainLength m : ℝ))
      atTop (𝓝 0) := by
    simpa [mul_div_assoc] using width_ratio_tendsto.const_mul (4 : ℝ)
  have hb := (tendsto_order.1 hz).2 (Real.pi / 12) (by positivity)
  filter_upwards [hb] with m hm
  simpa only [abs_of_pos (by norm_num : (0 : ℝ) < 4)] using hm.le

lemma window_start_eventually : ∀ᶠ (m : ℕ) in atTop,
    (1 : ℝ) ≤ center (chainLength m) 4 - windowWidth m := by
  have hr := (tendsto_order.1 width_ratio_tendsto).2 (Real.pi / 32) (by positivity)
  filter_upwards [hr, chainLength_tendsto.eventually_ge_atTop (32 / Real.pi)] with m hm hn
  have hp := Real.pi_pos
  have hnpos : 0 < (chainLength m : ℝ) := by exact_mod_cast chainLength_pos m
  have hw := (div_le_iff₀ hnpos).mp hm.le
  have hlen := (div_le_iff₀ hp).mp hn
  unfold PC3084.ScalarWindow.center
  norm_num
  nlinarith

lemma window_envelope_tendsto :
    Tendsto (fun m ↦ 4 * ((1 / 2 : ℝ) ^ chainLength m *
      Real.exp (2 * 4 * windowWidth m))) atTop (𝓝 0) := by
  have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hr := (tendsto_order.1 width_ratio_tendsto).2 (Real.log 2 / 16) (by positivity)
  have hbase := chainLength_tendsto.const_mul_atTop (by positivity : 0 < Real.log 2 / 2)
  have hneg : Tendsto (fun m ↦ -(Real.log 2 / 2 * (chainLength m : ℝ))) atTop atBot :=
    tendsto_neg_atTop_atBot.comp hbase
  have hexp := Real.tendsto_exp_atBot.comp hneg
  have hzero : Tendsto (fun m ↦ 4 * Real.exp (-(Real.log 2 / 2 * (chainLength m : ℝ))))
      atTop (𝓝 0) := by simpa using hexp.const_mul (4 : ℝ)
  refine squeeze_zero' (Eventually.of_forall (fun m ↦ by positivity)) ?_ hzero
  filter_upwards [hr] with m hm
  have hnpos : 0 < (chainLength m : ℝ) := by exact_mod_cast chainLength_pos m
  have hw := (div_le_iff₀ hnpos).mp hm.le
  rw [half_pow, ← Real.exp_add]
  apply mul_le_mul_of_nonneg_left _ (by norm_num)
  apply Real.exp_le_exp.mpr
  nlinarith

/-- The standalone numerical growth-window property. This makes no reference
 to a Hamiltonian or to a Gibbs correlator. -/
def HasScalarGrowthWindow (C : ℕ → ℝ → ℝ) (rate : ℝ) : Prop :=
  0 < rate ∧ ∃ a left right : ℕ → ℝ,
    (∃ c₁ c₂ : ℝ, 0 < c₁ ∧ 0 < c₂ ∧ ∀ᶠ (m : ℕ) in atTop,
      c₁ / ((m : ℝ) + 2) ≤ a m ∧ a m ≤ c₂ / ((m : ℝ) + 2)) ∧
    (∃ t₀ : ℝ, 0 < t₀ ∧ ∀ᶠ (m : ℕ) in atTop, t₀ ≤ left m ∧ left m ≤ right m) ∧
    Tendsto (fun m ↦ right m - left m) atTop atTop ∧
    (∀ ε > 0, ∀ᶠ (m : ℕ) in atTop, ∀ t ∈ Icc (left m) (right m),
      |C m t - a m * Real.exp (rate * t)| ≤
        ε * (a m * Real.exp (rate * t)) ∧ |C m t| ≤ ε)

/-- Unconditional scalar construction at g = 4, with fixed rate 8. -/
theorem explicit_scalar_window :
    HasScalarGrowthWindow (fun m t ↦ profile (chainLength m) 4 t) 8 := by
  simpa only [HasScalarGrowthWindow, show (2 : ℝ) * 4 = 8 by norm_num] using
    scalar_window_from_sequences chainLength windowWidth 4 (by norm_num)
      (Eventually.of_forall chainLength_pos) (Eventually.of_forall windowWidth_nonneg)
      window_phase_eventually width_square_ratio_tendsto windowWidth_tendsto
      ⟨1, by norm_num, window_start_eventually⟩
      ⟨coefficient, Eventually.of_forall chainLength_rounding⟩ window_envelope_tendsto

/-- The scalar rate is larger than 2π at the comparison temperature T = 1.
A physical realization is a separate theorem. -/
theorem explicit_scalar_rate_exceeds_thermal_coefficient :
    HasScalarGrowthWindow (fun m t ↦ profile (chainLength m) 4 t) 8 ∧
      2 * Real.pi * 1 < (8 : ℝ) := by
  exact ⟨explicit_scalar_window, by nlinarith [Real.pi_lt_four]⟩

/-- The nontrivial chain fits within the total number of sites eventually;
 the finitely many earlier family members can be supplied separately. -/
theorem chainLength_fits_eventually : ∀ᶠ (m : ℕ) in atTop,
    chainLength m + 1 ≤ m + 2 := by
  filter_upwards [eventually_ge_atTop (2 : ℕ)] with m hm
  have hmR : (2 : ℝ) ≤ m := by exact_mod_cast hm
  have hc : (3 / 2 : ℝ) ≤ coefficient := by
    unfold coefficient
    have hl := Real.log_nonneg (by norm_num : (1 : ℝ) ≤ 2)
    have hp := Real.pi_gt_three
    linarith
  have hn := chainLength_ge_one m
  have hr := (abs_le.mp (chainLength_rounding m)).2
  have hl := Real.log_le_sub_one_of_pos (show (0 : ℝ) < (m : ℝ) + 2 by positivity)
  have hmul := mul_le_mul_of_nonneg_right hc (show 0 ≤ (chainLength m : ℝ) - 1 by linarith)
  have hfit : (chainLength m : ℝ) + 1 ≤ (m : ℝ) + 2 := by nlinarith
  exact_mod_cast hfit

end
end PC3084.ExplicitWindow
