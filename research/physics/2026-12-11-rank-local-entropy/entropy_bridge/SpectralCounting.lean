/-
Copyright 2026 Willy Nilsson. Original code: Apache-2.0.
Project direction: Willy Nilsson. Mathematics and formalization: ChatGPT.
-/

import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.Tactic

noncomputable section
open Real Set MeasureTheory
open scoped BigOperators

namespace SpectralCounting
variable {ι : Type*} [Fintype ι]

/-- The number of energy levels strictly below x, with multiplicity. -/
def countBelow (E : ι → ℝ) (x : ℝ) : ℝ :=
  ∑ i, if E i < x then 1 else 0

/-- A decaying exponential restricted to the half-line above one energy. -/
def cutoffExp (a e : ℝ) (x : ℝ) : ℝ :=
  (Ioi e).indicator (fun x : ℝ => exp (-a * x)) x

lemma countBelow_eq_card (E : ι → ℝ) (x : ℝ) :
    countBelow E x = ((Finset.univ.filter (fun i => E i < x)).card : ℝ) := by
  classical
  simp [countBelow]

lemma sum_cutoffExp (E : ι → ℝ) (a x : ℝ) :
    (∑ i, cutoffExp a (E i) x) = countBelow E x * exp (-a * x) := by
  classical
  simp only [countBelow, Finset.sum_mul]
  apply Finset.sum_congr rfl
  intro i hi
  by_cases h : E i < x <;> simp [cutoffExp, h]

lemma integrable_cutoffExp {a : ℝ} (ha : 0 < a) (e : ℝ) :
    Integrable (cutoffExp a e) := by
  apply (integrable_indicator_iff measurableSet_Ioi).mpr
  exact integrableOn_exp_mul_Ioi (neg_neg_of_pos ha) e

lemma integral_cutoffExp {a : ℝ} (ha : 0 < a) (e : ℝ) :
    (∫ x : ℝ, cutoffExp a e x) = exp (-a * e) / a := by
  change (∫ x : ℝ, (Ioi e).indicator (fun x : ℝ => exp (-a * x)) x) = _
  rw [integral_indicator measurableSet_Ioi, integral_exp_mul_Ioi (neg_neg_of_pos ha)]
  ring

lemma integrable_countBelow_exp (E : ι → ℝ) {a : ℝ} (ha : 0 < a) :
    Integrable (fun x : ℝ => countBelow E x * exp (-a * x)) := by
  have h := integrable_finsetSum Finset.univ (fun i _ => integrable_cutoffExp ha (E i))
  simpa only [sum_cutoffExp] using h

/-- Exact finite layer-cake identity, with no counting hypothesis. -/
theorem laplace_counting_identity (E : ι → ℝ) {a : ℝ} (ha : 0 < a) :
    a * (∫ x : ℝ, countBelow E x * exp (-a * x)) = ∑ i, exp (-a * E i) := by
  have hfun : (fun x : ℝ => countBelow E x * exp (-a * x)) =
      (fun x : ℝ => ∑ i, cutoffExp a (E i) x) := by
    funext x
    exact (sum_cutoffExp E a x).symm
  rw [hfun, integral_finsetSum _ (fun i _ => integrable_cutoffExp ha (E i))]
  simp_rw [integral_cutoffExp ha]
  rw [← Finset.sum_div, mul_div_cancel₀ _ (ne_of_gt ha)]

lemma countBelow_eq_zero_of_nonpos (E : ι → ℝ) (hE : ∀ i, 0 ≤ E i)
    {x : ℝ} (hx : x ≤ 0) : countBelow E x = 0 := by
  apply Finset.sum_eq_zero
  intro i hi
  have h : ¬ E i < x := by linarith [hE i]
  simp [h]

/-- An exponential counting envelope yields a dimension-independent partition bound. -/
theorem sum_exp_le_of_count_envelope (E : ι → ℝ) (hE : ∀ i, 0 ≤ E i)
    {a C : ℝ} (ha : 0 < a)
    (hcount : ∀ x : ℝ, 0 ≤ x → countBelow E x ≤ exp (C + a / 2 * x)) :
    (∑ i, exp (-a * E i)) ≤ 2 * exp C := by
  have hh : 0 < a / 2 := by positivity
  have hi := integrable_countBelow_exp E ha
  have hg := (integrable_cutoffExp hh 0).const_mul (exp C)
  have hpoint : ∀ x : ℝ, countBelow E x * exp (-a * x) ≤
      exp C * cutoffExp (a / 2) 0 x := by
    intro x
    by_cases hx : 0 < x
    · calc
        countBelow E x * exp (-a * x) ≤ exp (C + a / 2 * x) * exp (-a * x) :=
          mul_le_mul_of_nonneg_right (hcount x hx.le) (exp_pos _).le
        _ = exp C * cutoffExp (a / 2) 0 x := by
          simp only [cutoffExp, mem_Ioi, hx, indicator_of_mem]
          rw [← exp_add, ← exp_add]
          congr 1
          ring
    · have hzero := countBelow_eq_zero_of_nonpos E hE (le_of_not_gt hx)
      simp [hzero, cutoffExp, hx]
  calc
    (∑ i, exp (-a * E i)) = a * (∫ x : ℝ, countBelow E x * exp (-a * x)) :=
      (laplace_counting_identity E ha).symm
    _ ≤ a * (∫ x : ℝ, exp C * cutoffExp (a / 2) 0 x) :=
      mul_le_mul_of_nonneg_left (integral_mono hi hg hpoint) ha.le
    _ = 2 * exp C := by
      rw [integral_const_mul, integral_cutoffExp hh]
      simp only [mul_zero, exp_zero]
      field_simp

lemma sqrt_affine_majorant {a B x : ℝ} (ha : 0 < a) (hx : 0 ≤ x) :
    B * sqrt x ≤ a / 2 * x + B ^ 2 / (2 * a) := by
  apply (mul_le_mul_iff_right₀ (show 0 < 2 * a by positivity)).mp
  have hs := sq_nonneg (a * sqrt x - B)
  have hsq := sq_sqrt hx
  have heq : (2 * a) * (a / 2 * x + B ^ 2 / (2 * a)) = a ^ 2 * x + B ^ 2 := by
    field_simp
  rw [heq]
  have hsqa : a ^ 2 * (sqrt x) ^ 2 = a ^ 2 * x := by rw [hsq]
  nlinarith [hsqa]

/-- Square-root energy counting gives an explicit 1/a partition envelope. -/
theorem sum_exp_le_of_sqrt_count (E : ι → ℝ) (hE : ∀ i, 0 ≤ E i)
    {a A B : ℝ} (ha : 0 < a)
    (hcount : ∀ x : ℝ, 0 ≤ x → countBelow E x ≤ exp (A + B * sqrt x)) :
    (∑ i, exp (-a * E i)) ≤ 2 * exp (A + B ^ 2 / (2 * a)) := by
  apply sum_exp_le_of_count_envelope E hE ha
  intro x hx
  apply (hcount x hx).trans
  apply exp_le_exp.mpr
  linarith [sqrt_affine_majorant (B := B) ha hx]

/-- Polynomial form of the optimized two-thirds-power Young inequality. -/
lemma cubic_affine_majorant {a B y : ℝ} (ha : 0 < a) (hB : 0 ≤ B) (hy : 0 ≤ y) :
    B * y ^ 2 ≤ a / 2 * y ^ 3 + 16 * B ^ 3 / (27 * a ^ 2) := by
  have hpos : 0 ≤ (3 * a * y - 4 * B) ^ 2 * (3 * a * y + 2 * B) := by positivity
  have hid : (3 * a * y - 4 * B) ^ 2 * (3 * a * y + 2 * B) =
      27 * a ^ 3 * y ^ 3 - 54 * a ^ 2 * B * y ^ 2 + 32 * B ^ 3 := by ring
  rw [hid] at hpos
  have hm : B * y ^ 2 - a / 2 * y ^ 3 ≤ 16 * B ^ 3 / (27 * a ^ 2) := by
    apply (le_div_iff₀ (show 0 < 27 * a ^ 2 by positivity)).mpr
    nlinarith [hpos]
  linarith

lemma twoThirds_affine_majorant {a B x : ℝ} (ha : 0 < a) (hB : 0 ≤ B) (hx : 0 ≤ x) :
    B * x ^ (2 / 3 : ℝ) ≤ a / 2 * x + 16 * B ^ 3 / (27 * a ^ 2) := by
  let y : ℝ := x ^ (1 / 3 : ℝ)
  have hy : 0 ≤ y := rpow_nonneg hx _
  have hy2 : y ^ 2 = x ^ (2 / 3 : ℝ) := by
    dsimp [y]
    rw [← rpow_two, ← rpow_mul hx]
    norm_num
  have hy3 : y ^ 3 = x := by
    dsimp [y]
    rw [← rpow_natCast _ 3, ← rpow_mul hx]
    norm_num
  simpa only [hy2, hy3] using cubic_affine_majorant ha hB hy

/-- The two-thirds counting exponent yields an inverse-square index cost. -/
theorem sum_exp_le_of_twoThirds_count (E : ι → ℝ) (hE : ∀ i, 0 ≤ E i)
    {a A B : ℝ} (ha : 0 < a) (hB : 0 ≤ B)
    (hcount : ∀ x : ℝ, 0 ≤ x → countBelow E x ≤ exp (A + B * x ^ (2 / 3 : ℝ))) :
    (∑ i, exp (-a * E i)) ≤ 2 * exp (A + 16 * B ^ 3 / (27 * a ^ 2)) := by
  apply sum_exp_le_of_count_envelope E hE ha
  intro x hx
  apply (hcount x hx).trans
  apply exp_le_exp.mpr
  linarith [twoThirds_affine_majorant ha hB hx]

/-- The conventional inclusive spectral counting function. -/
def countAtMost (E : ι → ℝ) (x : ℝ) : ℝ :=
  ∑ i, if E i ≤ x then 1 else 0

lemma countAtMost_eq_card (E : ι → ℝ) (x : ℝ) :
    countAtMost E x = ((Finset.univ.filter (fun i => E i ≤ x)).card : ℝ) := by
  classical
  simp [countAtMost]

lemma countBelow_le_countAtMost (E : ι → ℝ) (x : ℝ) :
    countBelow E x ≤ countAtMost E x := by
  apply Finset.sum_le_sum
  intro i hi
  by_cases h : E i < x
  · simp [h, h.le]
  · simp [h]
    split_ifs <;> norm_num

end SpectralCounting
