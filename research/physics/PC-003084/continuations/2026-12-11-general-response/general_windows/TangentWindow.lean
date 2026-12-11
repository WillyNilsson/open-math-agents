import TransferWindow
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Tactic.GCongr

/-!
# Local tangent windows for general positive profiles

This module proves scalar analytic estimates. It makes no claim that a quantum
Hamiltonian realizes an input profile. The derivative-control hypotheses below
are checked mathematical properties, not assumptions of the desired fit itself.
-/

open Set Filter
open scoped Topology

namespace PC3084.TangentWindow

noncomputable section

/-- A first-order Taylor estimate from a Lipschitz bound relative to the center.
The constant is deliberately non-optimal; the scale is what the window needs. -/
theorem tangent_bound (f f' : ℝ → ℝ) (c x L : ℝ) (hL : 0 ≤ L)
    (hd : ∀ z ∈ uIcc c x, HasDerivAt f (f' z) z)
    (hlip : ∀ z ∈ uIcc c x, |f' z - f' c| ≤ L * |z - c|) :
    |f x - f c - f' c * (x - c)| ≤ L * (x - c)^2 := by
  let r : ℝ → ℝ := fun z => f z - f c - f' c * (z - c)
  have hr : ∀ z ∈ uIcc c x,
      HasDerivWithinAt r (f' z - f' c) (uIcc c x) z := by
    intro z hz
    convert (((hd z hz).sub_const (f c)).sub
      (((hasDerivAt_id z).sub_const c).const_mul (f' c))).hasDerivWithinAt using 1
    all_goals first | rfl | simp only [mul_one]
  have hb : ∀ z ∈ uIcc c x, ‖f' z - f' c‖ ≤ L * |x - c| := by
    intro z hz
    rw [Real.norm_eq_abs]
    exact (hlip z hz).trans (mul_le_mul_of_nonneg_left
      (abs_sub_left_of_mem_uIcc hz) hL)
  have hm := (convex_uIcc c x).norm_image_sub_le_of_norm_hasDerivWithin_le
    hr hb left_mem_uIcc right_mem_uIcc
  simpa [r, Real.norm_eq_abs, mul_assoc, ← sq, sq_abs] using hm

/-- On the rescaled time variable, bounded curvature costs `u² / n`. -/
theorem scaled_tangent_bound (f f' : ℝ → ℝ) (c n u L : ℝ)
    (hn : 0 < n) (hL : 0 ≤ L)
    (hd : ∀ z ∈ uIcc c (c + u / n), HasDerivAt f (f' z) z)
    (hlip : ∀ z ∈ uIcc c (c + u / n), |f' z - f' c| ≤ L * |z - c|) :
    |n * f (c + u/n) - n * f c - f' c * u| ≤ L * u^2 / n := by
  have hb := tangent_bound f f' c (c + u/n) L hL hd hlip
  have heq : n * f (c + u/n) - n * f c - f' c * u =
      n * (f (c + u/n) - f c - f' c * ((c + u/n) - c)) := by
    field_simp
    <;> ring
  rw [heq, abs_mul, abs_of_pos hn]
  calc
    n * |f (c + u/n) - f c - f' c * ((c + u/n) - c)|
        ≤ n * (L * ((c + u/n) - c)^2) :=
      mul_le_mul_of_nonneg_left hb hn.le
    _ = L * u^2 / n := by field_simp; ring

/-- A varying smooth amplitude contributes a first-order `|u| / n` term. -/
theorem log_profile_bound (f f' b : ℝ → ℝ) (c n u L B : ℝ)
    (hn : 0 < n) (hL : 0 ≤ L)
    (hd : ∀ z ∈ uIcc c (c + u / n), HasDerivAt f (f' z) z)
    (hlip : ∀ z ∈ uIcc c (c + u / n), |f' z - f' c| ≤ L * |z - c|)
    (hb : |b (c + u/n) - b c| ≤ B * |u| / n) :
    |n * f (c + u/n) + b (c + u/n) - (n * f c + b c + f' c * u)|
      ≤ L * u^2 / n + B * |u| / n := by
  have hf := scaled_tangent_bound f f' c n u L hn hL hd hlip
  calc
    _ = |(n * f (c + u/n) - n * f c - f' c * u) +
          (b (c + u/n) - b c)| := by congr 1; ring
    _ ≤ |n * f (c + u/n) - n * f c - f' c * u| +
          |b (c + u/n) - b c| := abs_add_le _ _
    _ ≤ _ := add_le_add hf hb

/-- A finite quantitative conversion from logarithmic error to relative error. -/
theorem relative_error_of_log_error (C D δ : ℝ) (hC : 0 < C) (hD : 0 < D)
    (hlog : |Real.log C - Real.log D| ≤ δ) :
    |C / D - 1| ≤ Real.exp δ - 1 := by
  have h := PC3084.TransferWindow.abs_exp_sub_one hlog
  simpa [Real.exp_sub, Real.exp_log hC, Real.exp_log hD] using h

/-- The local tangent estimate yields a finite relative exponential fit. -/
theorem exponential_profile_fit (f f' b : ℝ → ℝ) (c n u L B p : ℝ)
    (hn : 0 < n) (hL : 0 ≤ L)
    (hd : ∀ z ∈ uIcc c (c + u / n), HasDerivAt f (f' z) z)
    (hlip : ∀ z ∈ uIcc c (c + u / n), |f' z - f' c| ≤ L * |z - c|)
    (hb : |b (c + u/n) - b c| ≤ B * |u| / n) :
    |Real.exp (n * f (c + u/n) + b (c + u/n) - p * Real.log n) /
        Real.exp (n * f c + b c - p * Real.log n + f' c * u) - 1|
      ≤ Real.exp (L * u^2 / n + B * |u| / n) - 1 := by
  rw [← Real.exp_sub]
  apply PC3084.TransferWindow.abs_exp_sub_one
  convert log_profile_bound f f' b c n u L B hn hL hd hlip hb using 1
  congr 1
  ring

/-- Uniform control follows by bounding `|u|` by the chosen half-width. -/
theorem exponential_profile_uniform_fit (f f' b : ℝ → ℝ) (c n w L B p : ℝ)
    (hn : 0 < n) (hw : 0 ≤ w) (hL : 0 ≤ L) (hB : 0 ≤ B)
    (hd : ∀ u, |u| ≤ w → ∀ z ∈ uIcc c (c + u / n), HasDerivAt f (f' z) z)
    (hlip : ∀ u, |u| ≤ w → ∀ z ∈ uIcc c (c + u / n),
      |f' z - f' c| ≤ L * |z - c|)
    (hb : ∀ u, |u| ≤ w → |b (c + u/n) - b c| ≤ B * |u| / n) :
    ∀ u, |u| ≤ w →
      |Real.exp (n * f (c + u/n) + b (c + u/n) - p * Real.log n) /
          Real.exp (n * f c + b c - p * Real.log n + f' c * u) - 1|
        ≤ Real.exp (L * w^2 / n + B * w / n) - 1 := by
  intro u hu
  apply (exponential_profile_fit f f' b c n u L B p hn hL
    (hd u hu) (hlip u hu) (hb u hu)).trans
  apply sub_le_sub_right
  apply Real.exp_le_exp.mpr
  have hsq : u^2 ≤ w^2 := by nlinarith [sq_abs u, abs_nonneg u]
  exact add_le_add
    (div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left hsq hL) hn.le)
    (div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left hu hB) hn.le)

/-- Centered profiles may be rewritten with a prefactor in absolute time. -/
theorem absolute_time_factorization (f f' b : ℝ → ℝ) (c n u p : ℝ) :
    Real.exp (n * f c + b c - p * Real.log n + f' c * u) =
      Real.exp (b c - p * Real.log n - (f' c * c - f c) * n) *
        Real.exp (f' c * (c * n + u)) := by
  rw [← Real.exp_add]
  congr 1
  ring

/-- Bounded logarithmic calibration gives an inverse-size prefactor, even with
an arbitrary real polynomial exponent. The rounding construction is separate. -/
theorem inverse_size_prefactor (a p J n N E : ℝ) (hN : 0 < N)
    (hcal : |J*n + p*Real.log n - Real.log N| ≤ E) :
    Real.exp (a-E) / N ≤ Real.exp (a-p*Real.log n-J*n) ∧
      Real.exp (a-p*Real.log n-J*n) ≤ Real.exp (a+E) / N := by
  obtain ⟨hl, hr⟩ := abs_le.mp hcal
  have hlo : a - E - Real.log N ≤ a-p*Real.log n-J*n := by linarith
  have hhi : a-p*Real.log n-J*n ≤ a + E - Real.log N := by linarith
  constructor
  · have h := Real.exp_le_exp.mpr hlo
    simpa only [Real.exp_sub, Real.exp_log hN] using h
  · have h := Real.exp_le_exp.mpr hhi
    simpa only [Real.exp_sub, Real.exp_log hN] using h

/-- Vanishing uniform logarithmic errors give vanishing uniform relative errors.
This applies equally to exact profiles and to controlled asymptotic remainders. -/
theorem uniform_relative_limit (C D : ℕ → ℝ → ℝ) (W : ℕ → Set ℝ)
    (δ : ℕ → ℝ) (hδ : Tendsto δ atTop (𝓝 0))
    (hlog : ∀ᶠ m in atTop, ∀ t ∈ W m,
      0 < C m t ∧ 0 < D m t ∧ |Real.log (C m t) - Real.log (D m t)| ≤ δ m) :
    ∀ ε > 0, ∀ᶠ m in atTop, ∀ t ∈ W m, |C m t / D m t - 1| ≤ ε := by
  have hlim : Tendsto (fun m => Real.exp (δ m) - 1) atTop (𝓝 0) := by
    simpa using (Real.continuous_exp.continuousAt.tendsto.comp hδ).sub_const 1
  intro ε hε
  have he : ∀ᶠ m in atTop, Real.exp (δ m) - 1 < ε :=
    (tendsto_order.1 hlim).2 ε hε
  filter_upwards [hlog, he] with m hm hem
  intro t ht
  obtain ⟨hC,hD,hbound⟩ := hm t ht
  exact (relative_error_of_log_error _ _ _ hC hD hbound).trans hem.le

#print axioms tangent_bound
#print axioms scaled_tangent_bound
#print axioms log_profile_bound
#print axioms relative_error_of_log_error
#print axioms exponential_profile_fit
#print axioms exponential_profile_uniform_fit
#print axioms absolute_time_factorization
#print axioms inverse_size_prefactor
#print axioms uniform_relative_limit

end
end PC3084.TangentWindow
