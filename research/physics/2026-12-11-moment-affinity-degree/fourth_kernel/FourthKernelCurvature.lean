import Mathlib

/-! Elementary positivity of the fourth-moment kernel's curvature numerator.
Original formalization by ChatGPT; project direction: Willy Nilsson.
-/

noncomputable section
open Set
namespace ThermalOverlap

def fourthCurvature (x : ℝ) : ℝ :=
  2 * Real.cosh (3*x) + 6 * Real.cosh x - 4 * Real.cosh (2*x) - 4 -
    (5/2 : ℝ) * x * Real.sinh (2*x) - (1/2 : ℝ) * x^2 * Real.cosh (2*x) +
    (3/2 : ℝ) * x^2

def fourthCurvatureD1 (x : ℝ) : ℝ :=
  6 * Real.sinh (3*x) + 6 * Real.sinh x - (21/2 : ℝ) * Real.sinh (2*x) -
    6*x*Real.cosh (2*x) - x^2*Real.sinh (2*x) + 3*x

def fourthCurvatureD2 (x : ℝ) : ℝ :=
  18*Real.cosh (3*x) + 6*Real.cosh x - 27*Real.cosh (2*x) -
    14*x*Real.sinh (2*x) - 2*x^2*Real.cosh (2*x) + 3

def fourthCurvatureD3 (x : ℝ) : ℝ :=
  54*Real.sinh (3*x) + 6*Real.sinh x - 68*Real.sinh (2*x) -
    32*x*Real.cosh (2*x) - 4*x^2*Real.sinh (2*x)

def fourthCurvatureD4 (x : ℝ) : ℝ :=
  162*Real.cosh (3*x) + 6*Real.cosh x - 168*Real.cosh (2*x) -
    72*x*Real.sinh (2*x) - 8*x^2*Real.cosh (2*x)

lemma hasDerivAt_fourthCurvature (x : ℝ) :
    HasDerivAt fourthCurvature (fourthCurvatureD1 x) x := by
  have hi := hasDerivAt_id x
  have h2 := hi.const_mul 2
  have h3 := hi.const_mul 3
  have h := (((((h3.cosh.const_mul 2).add ((Real.hasDerivAt_cosh x).const_mul 6)).sub
    (h2.cosh.const_mul 4)).sub_const 4).sub
    ((hi.const_mul (5/2 : ℝ)).mul h2.sinh)).sub
    (((hi.pow 2).const_mul (1/2 : ℝ)).mul h2.cosh)
  apply (h.add ((hi.pow 2).const_mul (3/2 : ℝ))).congr_deriv
  dsimp [fourthCurvatureD1]
  ring

lemma hasDerivAt_fourthCurvatureD1 (x : ℝ) :
    HasDerivAt fourthCurvatureD1 (fourthCurvatureD2 x) x := by
  have hi := hasDerivAt_id x
  have h2 := hi.const_mul 2
  have h3 := hi.const_mul 3
  have h := ((((h3.sinh.const_mul 6).add ((Real.hasDerivAt_sinh x).const_mul 6)).sub
    (h2.sinh.const_mul (21/2 : ℝ))).sub
    ((hi.const_mul 6).mul h2.cosh)).sub ((hi.pow 2).mul h2.sinh)
  apply (h.add (hi.const_mul 3)).congr_deriv
  dsimp [fourthCurvatureD2]
  ring

lemma hasDerivAt_fourthCurvatureD2 (x : ℝ) :
    HasDerivAt fourthCurvatureD2 (fourthCurvatureD3 x) x := by
  have hi := hasDerivAt_id x
  have h2 := hi.const_mul 2
  have h3 := hi.const_mul 3
  have h := ((((h3.cosh.const_mul 18).add ((Real.hasDerivAt_cosh x).const_mul 6)).sub
    (h2.cosh.const_mul 27)).sub
    ((hi.const_mul 14).mul h2.sinh)).sub (((hi.pow 2).const_mul 2).mul h2.cosh)
  apply (h.add_const 3).congr_deriv
  dsimp [fourthCurvatureD3]
  ring

lemma hasDerivAt_fourthCurvatureD3 (x : ℝ) :
    HasDerivAt fourthCurvatureD3 (fourthCurvatureD4 x) x := by
  have hi := hasDerivAt_id x
  have h2 := hi.const_mul 2
  have h3 := hi.const_mul 3
  have h := ((((h3.sinh.const_mul 54).add ((Real.hasDerivAt_sinh x).const_mul 6)).sub
    (h2.sinh.const_mul 68)).sub
    ((hi.const_mul 32).mul h2.cosh)).sub (((hi.pow 2).const_mul 4).mul h2.sinh)
  apply h.congr_deriv
  dsimp [fourthCurvatureD4]
  ring

lemma fourthCurvature_eq (x : ℝ) :
    fourthCurvature x = 8*(Real.cosh x^3 - Real.cosh x^2) -
      5*x*Real.sinh x*Real.cosh x - x^2*Real.cosh x^2 + 2*x^2 := by
  unfold fourthCurvature
  rw [Real.cosh_three_mul, Real.cosh_two_mul, Real.sinh_two_mul, Real.sinh_sq]
  ring

lemma fourth_nonneg_from_deriv {f f' : ℝ → ℝ}
    (hf : ∀ x, HasDerivAt f (f' x) x)
    (h0 : f 0 = 0) (hn : ∀ x, 0 ≤ x → 0 ≤ f' x)
    {x : ℝ} (hx : 0 ≤ x) : 0 ≤ f x := by
  have hm : MonotoneOn f (Ici (0 : ℝ)) := by
    apply monotoneOn_of_hasDerivWithinAt_nonneg (convex_Ici (0 : ℝ))
      (f' := f')
    · exact (continuous_iff_continuousAt.mpr (fun z => (hf z).continuousAt)).continuousOn
    · intro z hz
      exact (hf z).hasDerivWithinAt
    · intro z hz
      exact hn z (interior_subset hz)
  have h := hm (by simp) hx hx
  simpa [h0] using h

lemma fourth_cosh_quadratic {x : ℝ} (hx : 0 ≤ x) :
    x^2 ≤ 2*(Real.cosh x - 1) := by
  have hd : ∀ z : ℝ, HasDerivAt (fun z => 2*(Real.cosh z-1)-z^2)
      (2*Real.sinh z-2*z) z := by
    intro z
    apply ((((Real.hasDerivAt_cosh z).sub_const 1).const_mul 2).sub
      ((hasDerivAt_id z).pow 2)).congr_deriv
    dsimp
    ring
  have h := fourth_nonneg_from_deriv hd (by simp) (fun z hz => by
    have hs := Real.self_le_sinh_iff.mpr hz
    linarith) hx
  linarith

lemma fourthCurvatureD4_nonneg {x : ℝ} (hx : 0 ≤ x) :
    0 ≤ fourthCurvatureD4 x := by
  have hc := Real.one_le_cosh x
  have hs := Real.sinh_nonneg_iff.mpr hx
  have hxs := Real.self_le_sinh_iff.mpr hx
  have hxc := fourth_cosh_quadratic hx
  have ha := mul_le_mul_of_nonneg_right hxc
    (add_nonneg (sq_nonneg (Real.sinh x)) (sq_nonneg (Real.cosh x)))
  have hb := mul_le_mul_of_nonneg_right hxs
    (mul_nonneg hs (Real.cosh_pos x).le)
  have hp : 0 ≤ (Real.cosh x - 1) *
      (472*Real.cosh x^2+168*Real.cosh x-152) := by
    apply mul_nonneg (by linarith)
    nlinarith [sq_nonneg (Real.cosh x-1)]
  unfold fourthCurvatureD4
  rw [Real.cosh_three_mul, Real.cosh_two_mul, Real.sinh_two_mul]
  ring_nf at hb
  rw [Real.sinh_sq] at ha hb ⊢
  nlinarith

lemma fourthCurvatureD3_nonneg {x : ℝ} (hx : 0 ≤ x) :
    0 ≤ fourthCurvatureD3 x :=
  fourth_nonneg_from_deriv hasDerivAt_fourthCurvatureD3
    (by norm_num [fourthCurvatureD3]) (fun _ hz => fourthCurvatureD4_nonneg hz) hx

lemma fourthCurvatureD2_nonneg {x : ℝ} (hx : 0 ≤ x) :
    0 ≤ fourthCurvatureD2 x :=
  fourth_nonneg_from_deriv hasDerivAt_fourthCurvatureD2
    (by norm_num [fourthCurvatureD2]) (fun _ hz => fourthCurvatureD3_nonneg hz) hx

lemma fourthCurvatureD1_nonneg {x : ℝ} (hx : 0 ≤ x) :
    0 ≤ fourthCurvatureD1 x :=
  fourth_nonneg_from_deriv hasDerivAt_fourthCurvatureD1
    (by norm_num [fourthCurvatureD1]) (fun _ hz => fourthCurvatureD2_nonneg hz) hx

theorem fourthCurvature_nonneg {x : ℝ} (hx : 0 ≤ x) :
    0 ≤ fourthCurvature x :=
  fourth_nonneg_from_deriv hasDerivAt_fourthCurvature
    (by norm_num [fourthCurvature]) (fun _ hz => fourthCurvatureD1_nonneg hz) hx

end ThermalOverlap
