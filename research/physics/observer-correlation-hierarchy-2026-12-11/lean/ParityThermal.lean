import Mathlib

/-! Thermal marginal identity and exact error propagation after
conditioning a product sign measure on its total parity. The finite
independent-spin factorization is established in the written report. -/
namespace PhysicsResearch.Hierarchy
noncomputable section

theorem conditioned_weight_difference (m u p : ℝ)
    (hp : |p|<1) :
    (1+m*u)/(1+p)-(1-m*u)/(1-p) = 2*(m*u-p)/(1-p^2) := by
  have ha := (abs_lt.mp hp).1
  have hb := (abs_lt.mp hp).2
  have h1 : 1+p≠0 := by linarith
  have h2 : 1-p≠0 := by linarith
  have h3 : 1-p^2≠0 := by nlinarith
  field_simp [h1,h2,h3] <;> ring

/-- Exact absolute deviation of a biased sign with mean a. -/
theorem sign_absolute_deviation (a : ℝ) (ha : |a|≤1) :
    ((1+a)/2)*|1-a|+((1-a)/2)*|-1-a|=1-a^2 := by
  obtain ⟨hl,hu⟩ := abs_le.mp ha
  rw [abs_of_nonneg (by linarith : 0≤1-a),
    abs_of_nonpos (by linarith : -1-a≤0)]
  ring

/-- Ratio of the parity-conditioned marginal total variation is at most
one, once the hidden coordinates have mean of absolute value ≤1. -/
theorem parity_ratio_le_one (a b : ℝ) (ha : |a|≤1) (hab : |a*b|<1)
    (hb : |b|≤1) :
    (1-a^2)/(1-(a*b)^2)≤1 := by
  have hbs : b^2≤1 := by
    have h := (sq_le_sq₀ (abs_nonneg b) (by norm_num : (0:ℝ)≤1)).mpr hb
    simpa only [sq_abs,one_pow] using h
  have hprod := mul_le_mul_of_nonneg_left hbs (sq_nonneg a)
  have hc : (a*b)^2<1 := by
    have h := (sq_lt_sq₀ (abs_nonneg (a*b)) (by norm_num : (0:ℝ)≤1)).mpr hab
    simpa only [sq_abs,one_pow] using h
  apply (div_le_iff₀ (by linarith : 0<1-(a*b)^2)).mpr
  rw [one_mul,mul_pow]
  nlinarith only [hprod]

theorem parity_conditioned_l1_bound (a b : ℝ) (ha : |a|≤1)
    (hb : |b|≤1) (hab : |a*b|<1) :
    2*|b| * ((1-a^2)/(1-(a*b)^2))≤2*|b| := by
  calc
    _ ≤ 2*|b| * 1 := mul_le_mul_of_nonneg_left
      (parity_ratio_le_one a b ha hab hb) (by positivity)
    _ = _ := mul_one _

/-- An expectation difference for any complex bounded observable is
controlled by the finite L1 difference of the weights. -/
theorem bounded_complex_expectation {ι : Type*} [Fintype ι]
    (p q : ι → ℝ) (f : ι → ℂ) (hf : ∀ i, ‖f i‖≤1) :
    ‖(∑ i, (p i:ℂ)*f i)-(∑ i, (q i:ℂ)*f i)‖ ≤ ∑ i, |p i-q i| := by
  rw [← Finset.sum_sub_distrib]
  apply (norm_sum_le _ _).trans
  apply Finset.sum_le_sum
  intro i _
  rw [← sub_mul,norm_mul,← Complex.ofReal_sub,Complex.norm_real,Real.norm_eq_abs]
  calc
    _ ≤ |p i-q i| * 1 := mul_le_mul_of_nonneg_left (hf i) (abs_nonneg _)
    _ = _ := mul_one _

end
end PhysicsResearch.Hierarchy
