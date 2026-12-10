import Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Tactic.Ring

/-! Finite energy-basis positivity of the covariance term in the PC-3084 sum rule.
This proves positivity for explicit complex feature arrays. It does not assert
the unformalized equality between these arrays and a physical sum-rule integral. -/

namespace PC3084.SpectralGram

set_option linter.unusedSectionVars false

open scoped BigOperators

variable {ι κ : Type*} [Fintype ι] [Fintype κ]

noncomputable def realGram (w : κ → ℝ) (v : ι → κ → ℝ) (i j : ι) : ℝ :=
  ∑ r, w r * v i r * v j r

noncomputable def complexGram (w : κ → ℝ) (v : ι → κ → ℂ) (i j : ι) : ℝ :=
  ∑ r, w r * (star (v i r) * v j r).re

lemma realGram_identity (w : κ → ℝ) (v : ι → κ → ℝ) (x : ι → ℝ) :
    (∑ i, ∑ j, x i * realGram w v i j * x j) =
      ∑ r, w r * (∑ i, x i*v i r)^2 := by
  unfold realGram
  simp_rw [Finset.mul_sum, Finset.sum_mul]
  calc
    (∑ i, ∑ j, ∑ r, x i * (w r * v i r * v j r) * x j) =
        ∑ r, ∑ i, ∑ j, x i * (w r * v i r * v j r) * x j := by
      calc
        _ = ∑ i, ∑ r, ∑ j, x i * (w r * v i r * v j r) * x j := by
          apply Finset.sum_congr rfl
          intro i _
          exact Finset.sum_comm
        _ = _ := Finset.sum_comm
    _ = _ := by
      apply Finset.sum_congr rfl
      intro r _
      rw [pow_two]
      simp_rw [Finset.sum_mul, Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro i _
      apply Finset.sum_congr rfl
      intro j _
      ring

lemma complexGram_eq_realGrams (w : κ → ℝ) (v : ι → κ → ℂ) (i j : ι) :
    complexGram w v i j = realGram w (fun i r => (v i r).re) i j +
      realGram w (fun i r => (v i r).im) i j := by
  unfold complexGram realGram
  rw [← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro r _
  simp [Complex.mul_re]
  ring

/-- Exact sum-of-squares representation of the signed covariance quadratic form. -/
theorem complexGram_identity (w : κ → ℝ) (v : ι → κ → ℂ) (x : ι → ℝ) :
    (∑ i, ∑ j, x i * complexGram w v i j * x j) =
      ∑ r, w r * ((∑ i, x i*(v i r).re)^2 + (∑ i, x i*(v i r).im)^2) := by
  simp_rw [complexGram_eq_realGrams, mul_add, add_mul, Finset.sum_add_distrib]
  rw [realGram_identity, realGram_identity]

/-- Nonnegative spectral weights imply PSD, without requiring the Gram entries
    themselves to be nonnegative. -/
theorem complexGram_nonnegative (w : κ → ℝ) (v : ι → κ → ℂ)
    (hw : ∀ r, 0 ≤ w r) (x : ι → ℝ) :
    0 ≤ ∑ i, ∑ j, x i * complexGram w v i j * x j := by
  rw [complexGram_identity]
  apply Finset.sum_nonneg
  intro r _
  exact mul_nonneg (hw r) (add_nonneg (sq_nonneg _) (sq_nonneg _))

lemma thermal_weight_nonnegative (h ω : ℝ) (hh : 0 ≤ h) :
    0 ≤ ω * Real.tanh (h*ω) := by
  rw [Real.tanh_eq_sinh_div_cosh]
  by_cases hω : 0 ≤ ω
  · exact mul_nonneg hω (div_nonneg (Real.sinh_nonneg_iff.mpr (mul_nonneg hh hω))
      (Real.cosh_pos _).le)
  · have hω' : ω ≤ 0 := le_of_not_ge hω
    exact mul_nonneg_of_nonpos_of_nonpos hω'
      (div_nonpos_of_nonpos_of_nonneg
        (Real.sinh_nonpos_iff.mpr (mul_nonpos_of_nonneg_of_nonpos hh hω'))
        (Real.cosh_pos _).le)

/-- PSD for exactly the thermal energy-gap weights used in Theorem A. -/
theorem thermal_spectralGram_nonnegative
    (ω : κ → ℝ) (v : ι → κ → ℂ) (h : ℝ) (hh : 0 ≤ h) (x : ι → ℝ) :
    0 ≤ ∑ i, ∑ j, x i * complexGram (fun r => ω r*Real.tanh (h*ω r)) v i j * x j := by
  apply complexGram_nonnegative
  intro r
  exact thermal_weight_nonnegative h (ω r) hh

#print axioms complexGram_identity
#print axioms thermal_spectralGram_nonnegative

end PC3084.SpectralGram
