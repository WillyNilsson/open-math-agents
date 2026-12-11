import ChernoffEntropy

/-! A uniform sharp lower bound for the binary Chernoff endpoint expression.
This module is scalar. Quantum reverse-test or operator-mean reductions are
separate obligations and are not assumed as axioms here.
-/

noncomputable section
open Set Filter
open scoped Topology

namespace ChernoffScalar

def endpointOverlap (x s c : ℝ) : ℝ :=
  (Real.exp (s * c) * Real.sinh ((1-s) * x) +
    Real.exp (-(1-s) * c) * Real.sinh (s * x)) / Real.sinh x

lemma exp_logMinimum_le {s a b : ℝ} (hs0 : 0 < s) (hs1 : s < 1)
    (ha : 0 < a) (hb : 0 < b) (c : ℝ) :
    Real.exp ((1-s) * (Real.log a - Real.log (1-s)) +
      s * (Real.log b - Real.log s)) ≤
      Real.exp (s*c) * a + Real.exp (-(1-s)*c) * b := by
  have ht : 0 < 1-s := sub_pos.mpr hs1
  let u := Real.log a - Real.log (1-s) + s*c
  let v := Real.log b - Real.log s + (-(1-s)*c)
  have h := convexOn_exp.2
    (show u ∈ (Set.univ : Set ℝ) from Set.mem_univ _)
    (show v ∈ (Set.univ : Set ℝ) from Set.mem_univ _)
    ht.le hs0.le (show (1-s)+s=1 by ring)
  simp only [smul_eq_mul] at h
  have hu : Real.exp u = a / (1-s) * Real.exp (s*c) := by
    dsimp [u]
    rw [Real.exp_add, Real.exp_sub, Real.exp_log ha, Real.exp_log ht]
  have hv : Real.exp v = b / s * Real.exp (-(1-s)*c) := by
    dsimp [v]
    rw [Real.exp_add, Real.exp_sub, Real.exp_log hb, Real.exp_log hs0]
  calc
    _ = Real.exp ((1-s)*u+s*v) := by
      congr 1
      dsimp [u, v]
      ring
    _ ≤ (1-s)*Real.exp u+s*Real.exp v := h
    _ = _ := by
      rw [hu, hv]
      field_simp [ne_of_gt ht, ne_of_gt hs0]

theorem chernoff_numerator_bound {x s : ℝ} (hx : 0 < x)
    (hs0 : 0 < s) (hs1 : s < 1) (c : ℝ) :
    2 * Real.sinh (x/2) ≤
      Real.exp (s*c) * Real.sinh ((1-s)*x) +
        Real.exp (-(1-s)*c) * Real.sinh (s*x) := by
  have ht : 0 < 1-s := sub_pos.mpr hs1
  have hhalf : 0 < 2 * Real.sinh (x/2) :=
    mul_pos (by norm_num) (Real.sinh_pos_iff.mpr (half_pos hx))
  have hlog := Real.exp_le_exp.mpr (entropy_pair_lower hx hs0 hs1)
  rw [Real.exp_log hhalf] at hlog
  have hexp := exp_logMinimum_le hs0 hs1
    (Real.sinh_pos_iff.mpr (mul_pos ht hx))
    (Real.sinh_pos_iff.mpr (mul_pos hs0 hx)) c
  have he : (1-s) * (Real.log (Real.sinh ((1-s)*x)) - Real.log (1-s)) +
      s * (Real.log (Real.sinh (s*x)) - Real.log s) =
      entropy x s + entropy x (1-s) := by
    unfold entropy
    ring
  rw [he] at hexp
  exact hlog.trans hexp

lemma inv_cosh_mul_sinh (x : ℝ) :
    (Real.cosh (x/2))⁻¹ * Real.sinh x = 2 * Real.sinh (x/2) := by
  have hd : Real.sinh x = 2 * Real.sinh (x/2) * Real.cosh (x/2) := by
    simpa only [mul_div_cancel₀ _ (by norm_num : (2 : ℝ) ≠ 0)] using
      Real.sinh_two_mul (x/2)
  rw [hd]
  field_simp [ne_of_gt (Real.cosh_pos (x/2))]

theorem chernoff_endpoint_bound {x s : ℝ} (hx : 0 < x)
    (hs0 : 0 < s) (hs1 : s < 1) (c : ℝ) :
    (Real.cosh (x/2))⁻¹ ≤ endpointOverlap x s c := by
  unfold endpointOverlap
  apply (le_div_iff₀ (Real.sinh_pos_iff.mpr hx)).mpr
  rw [inv_cosh_mul_sinh]
  exact chernoff_numerator_bound hx hs0 hs1 c

lemma endpointOverlap_zero {x : ℝ} (hx : 0 < x) (c : ℝ) :
    endpointOverlap x 0 c = 1 := by
  simp [endpointOverlap, ne_of_gt (Real.sinh_pos_iff.mpr hx)]

lemma endpointOverlap_one {x : ℝ} (hx : 0 < x) (c : ℝ) :
    endpointOverlap x 1 c = 1 := by
  simp [endpointOverlap, ne_of_gt (Real.sinh_pos_iff.mpr hx)]

theorem chernoff_endpoint_bound_closed {x s : ℝ} (hx : 0 < x)
    (hs0 : 0 ≤ s) (hs1 : s ≤ 1) (c : ℝ) :
    (Real.cosh (x/2))⁻¹ ≤ endpointOverlap x s c := by
  have hc : (Real.cosh (x/2))⁻¹ ≤ 1 := by
    simpa only [one_div] using
      div_le_self (by norm_num : (0 : ℝ) ≤ 1) (Real.one_le_cosh (x/2))
  rcases hs0.eq_or_lt with he | hp
  · rw [← he, endpointOverlap_zero hx]
    exact hc
  · rcases hs1.eq_or_lt with he | hl
    · rw [he, endpointOverlap_one hx]
      exact hc
    · exact chernoff_endpoint_bound hx hp hl c

theorem endpointOverlap_half_zero {x : ℝ} (hx : 0 < x) :
    endpointOverlap x (1/2) 0 = (Real.cosh (x/2))⁻¹ := by
  unfold endpointOverlap
  have he : (1/2 : ℝ)*x = x/2 := by ring
  norm_num only [mul_zero, Real.exp_zero, one_mul]
  rw [he]
  apply (div_eq_iff (ne_of_gt (Real.sinh_pos_iff.mpr hx))).mpr
  rw [inv_cosh_mul_sinh]
  ring

end ChernoffScalar
