import Mathlib

/-! Convexity of t ↦ t log(sinh(t x)/t), the scalar entropy behind a
uniform hyperbolic lower bound for binary Chernoff endpoint formulas.
Direction: Willy Nilsson. Mathematics and formalization: ChatGPT.
-/

noncomputable section
open Set Filter
open scoped Topology

namespace ChernoffScalar

def curvature (u : ℝ) : ℝ :=
  2 * u * Real.sinh u * Real.cosh u - Real.sinh u ^ 2 - u ^ 2

lemma hasDerivAt_curvature (u : ℝ) :
    HasDerivAt curvature (4 * u * Real.sinh u ^ 2) u := by
  have hi := hasDerivAt_id u
  have hs := Real.hasDerivAt_sinh u
  have hc := Real.hasDerivAt_cosh u
  have h := ((((hi.const_mul 2).mul hs).mul hc).sub (hs.pow 2)).sub (hi.pow 2)
  apply h.congr_deriv
  dsimp
  have he := congrArg (fun z : ℝ => 2 * u * z) (Real.cosh_sq_sub_sinh_sq u)
  nlinarith [he]

lemma curvature_nonneg {u : ℝ} (hu : 0 ≤ u) : 0 ≤ curvature u := by
  have hm : MonotoneOn curvature (Ici (0 : ℝ)) := by
    apply monotoneOn_of_hasDerivWithinAt_nonneg (convex_Ici (0 : ℝ))
      (f' := fun u => 4 * u * Real.sinh u ^ 2)
    · exact (show Continuous curvature from by unfold curvature; fun_prop).continuousOn
    · intro u hu
      exact (hasDerivAt_curvature u).hasDerivWithinAt
    · intro u hu
      have hu0 : 0 ≤ u := (interior_subset hu : u ∈ Ici (0 : ℝ))
      positivity
  have h := hm (by simp) hu hu
  simpa [curvature] using h

def entropy (x t : ℝ) : ℝ :=
  t * (Real.log (Real.sinh (t * x)) - Real.log t)

def entropyDeriv (x t : ℝ) : ℝ :=
  Real.log (Real.sinh (t * x)) - Real.log t +
    t * x * Real.cosh (t * x) / Real.sinh (t * x) - 1

def entropySecond (x t : ℝ) : ℝ :=
  curvature (t * x) / (t * Real.sinh (t * x) ^ 2)

lemma hasDerivAt_entropy {x t : ℝ} (hx : 0 < x) (ht : 0 < t) :
    HasDerivAt (entropy x) (entropyDeriv x t) t := by
  have htne : t ≠ 0 := ne_of_gt ht
  have hsne : Real.sinh (t * x) ≠ 0 := ne_of_gt (Real.sinh_pos_iff.mpr (mul_pos ht hx))
  have hs := ((hasDerivAt_id t).mul_const x).sinh
  have h := (hasDerivAt_id t).mul ((hs.log hsne).sub (Real.hasDerivAt_log htne))
  apply h.congr_deriv
  dsimp [entropyDeriv]
  field_simp [htne, hsne]
  ring

lemma hasDerivAt_entropyDeriv {x t : ℝ} (hx : 0 < x) (ht : 0 < t) :
    HasDerivAt (entropyDeriv x) (entropySecond x t) t := by
  have htne : t ≠ 0 := ne_of_gt ht
  have hsne : Real.sinh (t * x) ≠ 0 := ne_of_gt (Real.sinh_pos_iff.mpr (mul_pos ht hx))
  have hi := hasDerivAt_id t
  have hs := (hi.mul_const x).sinh
  have hc := (hi.mul_const x).cosh
  have h := (((hs.log hsne).sub (Real.hasDerivAt_log htne)).add
    (((hi.mul_const x).mul hc).div hs hsne)).sub_const 1
  apply h.congr_deriv
  dsimp [entropySecond, curvature]
  field_simp [htne, hsne]
  rw [Real.cosh_sq]
  ring

theorem convexOn_entropy {x : ℝ} (hx : 0 < x) :
    ConvexOn ℝ (Ioi (0 : ℝ)) (entropy x) := by
  apply convexOn_of_hasDerivWithinAt2_nonneg (convex_Ioi (0 : ℝ))
    (f' := entropyDeriv x) (f'' := entropySecond x)
  · intro t ht
    exact (hasDerivAt_entropy hx ht).continuousAt.continuousWithinAt
  · intro t ht
    have ht' : 0 < t := by simpa using ht
    exact (hasDerivAt_entropy hx ht').hasDerivWithinAt
  · intro t ht
    have ht' : 0 < t := by simpa using ht
    exact (hasDerivAt_entropyDeriv hx ht').hasDerivWithinAt
  · intro t ht
    have ht' : 0 < t := by simpa using ht
    unfold entropySecond
    exact div_nonneg (curvature_nonneg (mul_nonneg ht'.le hx.le)) (by positivity)

lemma entropy_half {x : ℝ} (hx : 0 < x) :
    2 * entropy x (1/2) = Real.log (2 * Real.sinh (x / 2)) := by
  have hs : Real.sinh (x / 2) ≠ 0 := ne_of_gt (Real.sinh_pos_iff.mpr (half_pos hx))
  have he : (1/2 : ℝ) * x = x / 2 := by ring
  have hl : Real.log (1/2 : ℝ) = -Real.log 2 := by rw [one_div, Real.log_inv]
  unfold entropy
  rw [he, hl, Real.log_mul (by norm_num : (2 : ℝ) ≠ 0) hs]
  ring

theorem entropy_pair_lower {x s : ℝ} (hx : 0 < x) (hs0 : 0 < s) (hs1 : s < 1) :
    Real.log (2 * Real.sinh (x / 2)) ≤ entropy x s + entropy x (1 - s) := by
  have h := (convexOn_entropy hx).2 hs0 (sub_pos.mpr hs1)
    (by norm_num : (0 : ℝ) ≤ 1/2) (by norm_num : (0 : ℝ) ≤ 1/2)
    (by norm_num : (1/2 : ℝ) + 1/2 = 1)
  simp only [smul_eq_mul] at h
  have he : (1/2 : ℝ) * s + (1/2 : ℝ) * (1-s) = 1/2 := by ring
  rw [he] at h
  rw [← entropy_half hx]
  linarith

end ChernoffScalar
