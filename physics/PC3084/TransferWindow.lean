import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
# Scalar transfer-window estimates

This file proves scalar analytic facts used by the engineered-transfer construction.
It does not assert that a matrix Hamiltonian realizes this profile, and does not prove
either target in the official PC-003084 challenge.
-/

open Set Filter
open scoped Topology

namespace PC3084.TransferWindow

noncomputable section

def logSin (x : ℝ) : ℝ := Real.log (Real.sin x)

def cot (x : ℝ) : ℝ := Real.cos x / Real.sin x

def angleInterval : Set ℝ := Icc (Real.pi / 6) (Real.pi / 3)

lemma sin_lower {x : ℝ} (hx : x ∈ angleInterval) : 1 / 2 ≤ Real.sin x := by
  have hp := Real.pi_pos
  have h := Real.sin_le_sin_of_le_of_le_pi_div_two
    (x := Real.pi / 6) (y := x) (by linarith)
    (by rcases hx with ⟨hl, hr⟩; linarith) hx.1
  simpa only [Real.sin_pi_div_six] using h

lemma sin_ne_zero {x : ℝ} (hx : x ∈ angleInterval) : Real.sin x ≠ 0 := by
  have := sin_lower hx
  linarith

lemma hasDerivAt_logSin {x : ℝ} (hx : Real.sin x ≠ 0) :
    HasDerivAt logSin (cot x) x := by
  change HasDerivAt (fun z ↦ Real.log (Real.sin z)) (Real.cos x / Real.sin x) x
  exact (Real.hasDerivAt_sin x).log hx

lemma hasDerivAt_cot {x : ℝ} (hx : Real.sin x ≠ 0) :
    HasDerivAt cot (-1 / Real.sin x ^ 2) x := by
  change HasDerivAt (fun z ↦ Real.cos z / Real.sin z) (-1 / Real.sin x ^ 2) x
  have hnum : -Real.sin x * Real.sin x - Real.cos x * Real.cos x = -1 := by
    nlinarith [Real.sin_sq_add_cos_sq x]
  simpa only [hnum] using (Real.hasDerivAt_cos x).fun_div (Real.hasDerivAt_sin x) hx

lemma cot_derivative_norm {x : ℝ} (hx : x ∈ angleInterval) :
    ‖(-1 : ℝ) / Real.sin x ^ 2‖ ≤ 4 := by
  have h := sin_lower hx
  have hp : 0 < Real.sin x ^ 2 := sq_pos_of_pos (by linarith)
  rw [Real.norm_eq_abs, abs_div, abs_neg, abs_one, abs_of_pos hp]
  apply (div_le_iff₀ hp).2
  nlinarith

lemma cot_lipschitz {x y : ℝ} (hx : x ∈ angleInterval) (hy : y ∈ angleInterval) :
    |cot y - cot x| ≤ 4 * |y - x| := by
  simpa only [Real.norm_eq_abs] using
    (convex_Icc (Real.pi / 6) (Real.pi / 3)).norm_image_sub_le_of_norm_hasDerivWithin_le
      (fun z hz ↦ (hasDerivAt_cot (sin_ne_zero hz)).hasDerivWithinAt)
      (fun z hz ↦ cot_derivative_norm hz) hx hy

lemma center_mem : Real.pi / 4 ∈ angleInterval := by
  constructor <;> linarith [Real.pi_pos]

lemma cot_center : cot (Real.pi / 4) = 1 := by
  unfold cot
  rw [Real.cos_pi_div_four, Real.sin_pi_div_four]
  apply div_self
  positivity

/-- A finite quantitative estimate for the logarithmic transfer profile. -/
theorem logSin_tangent_bound {x : ℝ} (hx : x ∈ angleInterval) :
    |logSin x - logSin (Real.pi / 4) - (x - Real.pi / 4)| ≤
      4 * (x - Real.pi / 4) ^ 2 := by
  let f : ℝ → ℝ := fun z ↦ logSin z - logSin (Real.pi / 4) - (z - Real.pi / 4)
  have hsub : uIcc (Real.pi / 4) x ⊆ angleInterval :=
    uIcc_subset_Icc center_mem hx
  have hd : ∀ z ∈ uIcc (Real.pi / 4) x,
      HasDerivWithinAt f (cot z - 1) (uIcc (Real.pi / 4) x) z := by
    intro z hz
    exact (((hasDerivAt_logSin (sin_ne_zero (hsub hz))).sub_const _).sub
      ((hasDerivAt_id z).sub_const _)).hasDerivWithinAt
  have hb : ∀ z ∈ uIcc (Real.pi / 4) x,
      ‖cot z - 1‖ ≤ 4 * |x - Real.pi / 4| := by
    intro z hz
    rw [Real.norm_eq_abs, ← cot_center]
    exact (cot_lipschitz center_mem (hsub hz)).trans
      (mul_le_mul_of_nonneg_left (abs_sub_left_of_mem_uIcc hz) (by norm_num))
  have hmv := (convex_uIcc (Real.pi / 4) x).norm_image_sub_le_of_norm_hasDerivWithin_le
    hd hb left_mem_uIcc right_mem_uIcc
  simpa [f, Real.norm_eq_abs, mul_assoc, ← sq, sq_abs] using hmv

/-- Rescaling the transfer angle produces a logarithmic error bounded by
`8*g^2*u^2/n`, the estimate needed for any width `o(sqrt n)`. -/
theorem scaled_log_profile_bound {n g u : ℝ} (hn : 0 < n)
    (ha : Real.pi / 4 + g * u / n ∈ angleInterval) :
    |2 * n * (logSin (Real.pi / 4 + g * u / n) - logSin (Real.pi / 4)) - 2 * g * u| ≤
      8 * g ^ 2 * u ^ 2 / n := by
  have h := logSin_tangent_bound ha
  have hn0 : n ≠ 0 := ne_of_gt hn
  have heq :
      2 * n * (logSin (Real.pi / 4 + g * u / n) - logSin (Real.pi / 4)) - 2 * g * u =
      (2 * n) * (logSin (Real.pi / 4 + g * u / n) - logSin (Real.pi / 4) -
        (Real.pi / 4 + g * u / n - Real.pi / 4)) := by
    field_simp
    ring
  rw [heq, abs_mul, abs_of_pos (by positivity : 0 < 2 * n)]
  calc
    2 * n * |logSin (Real.pi / 4 + g * u / n) - logSin (Real.pi / 4) -
      (Real.pi / 4 + g * u / n - Real.pi / 4)| ≤
        2 * n * (4 * (Real.pi / 4 + g * u / n - Real.pi / 4) ^ 2) :=
          mul_le_mul_of_nonneg_left h (by positivity)
    _ = 8 * g ^ 2 * u ^ 2 / n := by field_simp; ring

lemma abs_exp_sub_one {e δ : ℝ} (h : |e| ≤ δ) :
    |Real.exp e - 1| ≤ Real.exp δ - 1 := by
  obtain ⟨hl, hr⟩ := abs_le.mp h
  apply abs_le.mpr
  constructor
  · have h₁ := Real.add_one_le_exp e
    have h₂ := Real.add_one_le_exp δ
    linarith
  · have := Real.exp_le_exp.mpr hr
    linarith

theorem exp_profile_relative_error {n g u : ℝ} (hn : 0 < n)
    (ha : Real.pi / 4 + g * u / n ∈ angleInterval) :
    |Real.exp (2 * n * logSin (Real.pi / 4 + g * u / n)) /
        Real.exp (2 * n * logSin (Real.pi / 4) + 2 * g * u) - 1| ≤
      Real.exp (8 * g ^ 2 * u ^ 2 / n) - 1 := by
  rw [← Real.exp_sub]
  have heq :
      2 * n * logSin (Real.pi / 4 + g * u / n) -
          (2 * n * logSin (Real.pi / 4) + 2 * g * u) =
      2 * n * (logSin (Real.pi / 4 + g * u / n) - logSin (Real.pi / 4)) - 2 * g * u := by
    ring
  rw [heq]
  exact abs_exp_sub_one (scaled_log_profile_bound hn ha)

lemma exp_logSin_mul_nat (n : ℕ) {x : ℝ} (hx : x ∈ angleInterval) :
    Real.exp (2 * (n : ℝ) * logSin x) = Real.sin x ^ (2 * n) := by
  have hsin : 0 < Real.sin x := by have := sin_lower hx; linarith
  have hcast : 2 * (n : ℝ) = ((2 * n : ℕ) : ℝ) := by simp
  rw [hcast, Real.exp_nat_mul, logSin, Real.exp_log hsin]

lemma exp_logSin_center (n : ℕ) :
    Real.exp (2 * (n : ℝ) * logSin (Real.pi / 4)) = (1 / 2 : ℝ) ^ n := by
  rw [exp_logSin_mul_nat n center_mem, pow_mul]
  have hsq : Real.sin (Real.pi / 4) ^ 2 = (1 / 2 : ℝ) := by
    have h := Real.sin_sq_add_cos_sq (Real.pi / 4)
    rw [Real.cos_pi_div_four, Real.sin_pi_div_four] at h
    rw [Real.sin_pi_div_four]
    linarith
  rw [hsq]

/-- The actual scalar sine-power profile has a relative exponential approximation.
The constant `4` in the physical correlator cancels from this ratio. -/
theorem sin_power_exponential_fit (n : ℕ) (hn : 0 < n) (g u : ℝ)
    (ha : Real.pi / 4 + g * u / (n : ℝ) ∈ angleInterval) :
    |Real.sin (Real.pi / 4 + g * u / (n : ℝ)) ^ (2 * n) /
        ((1 / 2 : ℝ) ^ n * Real.exp (2 * g * u)) - 1| ≤
      Real.exp (8 * g ^ 2 * u ^ 2 / (n : ℝ)) - 1 := by
  have h := exp_profile_relative_error (n := (n : ℝ)) (g := g) (u := u)
    (Nat.cast_pos.mpr hn) ha
  simpa only [Real.exp_add, exp_logSin_mul_nat n ha, exp_logSin_center n] using h

lemma angle_mem_of_small_shift {v : ℝ} (hv : |v| ≤ Real.pi / 12) :
    Real.pi / 4 + v ∈ angleInterval := by
  obtain ⟨hl, hr⟩ := abs_le.mp hv
  constructor <;> linarith

/-- A bound valid simultaneously at every time displacement `|u| ≤ w`. -/
theorem sin_power_uniform_fit (n : ℕ) (hn : 0 < n) (g w : ℝ)
    (_hw : 0 ≤ w) (hphase : |g| * w / (n : ℝ) ≤ Real.pi / 12) :
    ∀ u : ℝ, |u| ≤ w →
      |Real.sin (Real.pi / 4 + g * u / (n : ℝ)) ^ (2 * n) /
          ((1 / 2 : ℝ) ^ n * Real.exp (2 * g * u)) - 1| ≤
        Real.exp (8 * g ^ 2 * w ^ 2 / (n : ℝ)) - 1 := by
  intro u hu
  have hnR : 0 < (n : ℝ) := Nat.cast_pos.mpr hn
  have hsmall : |g * u / (n : ℝ)| ≤ Real.pi / 12 := by
    rw [abs_div, abs_mul, abs_of_pos hnR]
    exact (div_le_div_of_nonneg_right
      (mul_le_mul_of_nonneg_left hu (abs_nonneg g)) (le_of_lt hnR)).trans hphase
  have hfit := sin_power_exponential_fit n hn g u (angle_mem_of_small_shift hsmall)
  have hsq : u ^ 2 ≤ w ^ 2 := by
    have h := mul_self_le_mul_self (abs_nonneg u) hu
    simpa only [← sq, sq_abs] using h
  exact hfit.trans (sub_le_sub_right (Real.exp_le_exp.mpr
    (div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left hsq (by positivity))
      (le_of_lt hnR))) 1)

/-- If the width squared divided by chain length tends to zero, the scalar
relative fit tends to zero uniformly throughout the entire window. The hypotheses
here are conditions on the chosen widths and lengths, with no physics assumptions. -/
theorem sin_power_uniform_relative_limit (n : ℕ → ℕ) (w : ℕ → ℝ) (g : ℝ)
    (hn : ∀ᶠ m in atTop, 0 < n m)
    (hw : ∀ᶠ m in atTop, 0 ≤ w m)
    (hphase : ∀ᶠ m in atTop, |g| * w m / (n m : ℝ) ≤ Real.pi / 12)
    (hquad : Tendsto (fun m ↦ w m ^ 2 / (n m : ℝ)) atTop (𝓝 0)) :
    ∀ ε > 0, ∀ᶠ m in atTop, ∀ u : ℝ, |u| ≤ w m →
      |Real.sin (Real.pi / 4 + g * u / (n m : ℝ)) ^ (2 * n m) /
          ((1 / 2 : ℝ) ^ n m * Real.exp (2 * g * u)) - 1| ≤ ε := by
  have hδ : Tendsto (fun m ↦ 8 * g ^ 2 * w m ^ 2 / (n m : ℝ)) atTop (𝓝 0) := by
    simpa only [mul_zero, mul_div_assoc] using
      (tendsto_const_nhds (x := 8 * g ^ 2)).mul hquad
  have hlim : Tendsto (fun m ↦ Real.exp (8 * g ^ 2 * w m ^ 2 / (n m : ℝ)) - 1)
      atTop (𝓝 0) := by
    have hexp := Real.continuous_exp.continuousAt.tendsto.comp hδ
    simpa using hexp.sub_const 1
  intro ε hε
  have hbound : ∀ᶠ m in atTop, Real.exp (8 * g ^ 2 * w m ^ 2 / (n m : ℝ)) - 1 < ε :=
    (tendsto_order.1 hlim).2 ε hε
  filter_upwards [hn, hw, hphase, hbound] with m hnm hwm hpm hbm
  intro u hu
  exact (sin_power_uniform_fit (n m) hnm g (w m) hwm hpm u hu).trans hbm.le

end

end PC3084.TransferWindow

#print axioms PC3084.TransferWindow.logSin_tangent_bound
#print axioms PC3084.TransferWindow.sin_power_exponential_fit
#print axioms PC3084.TransferWindow.sin_power_uniform_fit
#print axioms PC3084.TransferWindow.sin_power_uniform_relative_limit
