import ThermalScalar
import FourthKernelCurvature

/-! Convexity, including the continuous endpoint, of the fourth-moment kernel.
Original formalization by ChatGPT; project direction: Willy Nilsson.
-/

noncomputable section
open Set Filter
open scoped Topology
namespace ThermalOverlap

def fourthKernel (y : ℝ) : ℝ :=
  if y = 0 then 1/2 else (1 - (Real.cosh (Real.sqrt y))⁻¹) / y

def scaledFourthKernel (c y : ℝ) : ℝ :=
  if y = 0 then c^2/2 else (1 - (Real.cosh (c*Real.sqrt y))⁻¹) / y

@[simp] lemma fourthKernel_zero : fourthKernel 0 = 1/2 := by
  simp [fourthKernel]

@[simp] lemma scaledFourthKernel_zero (c : ℝ) : scaledFourthKernel c 0 = c^2/2 := by
  simp [scaledFourthKernel]

@[simp] lemma scaledFourthKernel_zero_scale (y : ℝ) : scaledFourthKernel 0 y = 0 := by
  simp [scaledFourthKernel]

lemma fourthKernel_of_ne {y : ℝ} (hy : y ≠ 0) :
    fourthKernel y = (1-thermalFactor y)/y := by
  simp [fourthKernel, thermalFactor, hy]

lemma fourthKernel_sq_dslope {x : ℝ} (hx : 0 ≤ x) :
    fourthKernel (x^2) = (dslope Real.sinh 0 x)^2 /
      (Real.cosh x * (Real.cosh x + 1)) := by
  by_cases hx0 : x = 0
  · norm_num [hx0, fourthKernel, Real.deriv_sinh]
  have hc : Real.cosh x ≠ 0 := ne_of_gt (Real.cosh_pos x)
  have hc1 : Real.cosh x + 1 ≠ 0 := by positivity
  rw [fourthKernel, ite_eq_right (pow_ne_zero _ hx0), Real.sqrt_sq hx,
    dslope_of_ne _ hx0]
  simp only [slope_def_field, sub_zero, Real.sinh_zero]
  field_simp [hx0, hc, hc1]
  rw [Real.sinh_sq]
  ring

lemma fourthKernel_eq_dslope {y : ℝ} (hy : 0 ≤ y) :
    fourthKernel y = (dslope Real.sinh 0 (Real.sqrt y))^2 /
      (Real.cosh (Real.sqrt y) * (Real.cosh (Real.sqrt y) + 1)) := by
  simpa only [Real.sq_sqrt hy] using fourthKernel_sq_dslope (Real.sqrt_nonneg y)

lemma continuous_fourthSinhSlope : Continuous (dslope Real.sinh 0) := by
  rw [continuous_iff_continuousAt]
  intro x
  by_cases hx : x = 0
  · subst x
    exact continuousAt_dslope_same.mpr (Real.hasDerivAt_sinh 0).differentiableAt
  · exact (continuousAt_dslope_of_ne hx).mpr Real.continuous_sinh.continuousAt

theorem continuousOn_fourthKernel : ContinuousOn fourthKernel (Ici (0 : ℝ)) := by
  have hc : Continuous (fun y : ℝ => Real.cosh (Real.sqrt y)) :=
    Real.continuous_cosh.comp Real.continuous_sqrt
  have h : Continuous (fun y : ℝ => (dslope Real.sinh 0 (Real.sqrt y))^2 /
      (Real.cosh (Real.sqrt y) * (Real.cosh (Real.sqrt y) + 1))) := by
    apply ((continuous_fourthSinhSlope.comp Real.continuous_sqrt).pow 2).div
      (hc.mul (hc.add continuous_const))
    intro y
    change Real.cosh (Real.sqrt y) * (Real.cosh (Real.sqrt y) + 1) ≠ 0
    exact mul_ne_zero (ne_of_gt (Real.cosh_pos _))
      (ne_of_gt (by linarith [Real.cosh_pos (Real.sqrt y)]))
  apply h.continuousOn.congr
  intro y hy
  exact fourthKernel_eq_dslope hy

def fourthKernelDeriv (y : ℝ) : ℝ :=
  (-thermalFactorDeriv y * y - (1-thermalFactor y)) / y^2

def fourthKernelSecond (y : ℝ) : ℝ :=
  (-thermalFactorSecond y * y^2 + 2*thermalFactorDeriv y*y +
    2*(1-thermalFactor y)) / y^3

lemma hasDerivAt_fourthKernel {y : ℝ} (hy : 0 < y) :
    HasDerivAt fourthKernel (fourthKernelDeriv y) y := by
  have h := ((hasDerivAt_thermalFactor hy).const_sub 1).div
    (hasDerivAt_id y) (ne_of_gt hy)
  have he : fourthKernel =ᶠ[𝓝 y] (fun z => (1-thermalFactor z)/z) := by
    filter_upwards [eventually_ne_nhds (ne_of_gt hy)] with z hz
    exact fourthKernel_of_ne hz
  apply (h.congr_of_eventuallyEq he).congr_deriv
  simp [fourthKernelDeriv]

lemma hasDerivAt_fourthKernelDeriv {y : ℝ} (hy : 0 < y) :
    HasDerivAt fourthKernelDeriv (fourthKernelSecond y) y := by
  have hi := hasDerivAt_id y
  have h1 := hasDerivAt_thermalFactor hy
  have h2 := hasDerivAt_thermalFactorDeriv hy
  have h := ((h2.neg.mul hi).sub (h1.const_sub 1)).div
    (hi.pow 2) (pow_ne_zero _ (ne_of_gt hy))
  apply h.congr_deriv
  dsimp [fourthKernelSecond]
  field_simp
  ring

lemma fourthKernelSecond_eq {y : ℝ} (hy : 0 < y) :
    fourthKernelSecond y = fourthCurvature (Real.sqrt y) /
      (4 * Real.sqrt y^6 * Real.cosh (Real.sqrt y)^3) := by
  have hx : Real.sqrt y ≠ 0 := ne_of_gt (Real.sqrt_pos.mpr hy)
  have hc : Real.cosh (Real.sqrt y) ≠ 0 := ne_of_gt (Real.cosh_pos _)
  rw [fourthCurvature_eq]
  unfold fourthKernelSecond thermalFactorSecond thermalFactorDeriv thermalFactor
    curvatureNumerator
  have hxy := Real.sq_sqrt (le_of_lt hy)
  generalize he : Real.sqrt y = x at *
  rw [← hxy]
  field_simp [hx, hc]
  rw [Real.sinh_sq]
  ring

theorem convexOn_fourthKernel : ConvexOn ℝ (Ici (0 : ℝ)) fourthKernel := by
  apply convexOn_of_hasDerivWithinAt2_nonneg (convex_Ici (0 : ℝ))
    continuousOn_fourthKernel
    (f' := fourthKernelDeriv) (f'' := fourthKernelSecond)
  · intro y hy
    exact (hasDerivAt_fourthKernel (by simpa using hy)).hasDerivWithinAt
  · intro y hy
    exact (hasDerivAt_fourthKernelDeriv (by simpa using hy)).hasDerivWithinAt
  · intro y hy
    rw [fourthKernelSecond_eq (by simpa using hy)]
    exact div_nonneg (fourthCurvature_nonneg (Real.sqrt_nonneg _)) (by positivity)

lemma scaledFourthKernel_eq {c : ℝ} (hc : 0 ≤ c) {y : ℝ} (_hy : 0 ≤ y) :
    scaledFourthKernel c y = c^2 * fourthKernel (c^2*y) := by
  by_cases hc0 : c = 0
  · simp [hc0]
  by_cases hy0 : y = 0
  · simp [hy0]
    ring
  have hcy : c^2*y ≠ 0 := mul_ne_zero (pow_ne_zero _ hc0) hy0
  simp only [scaledFourthKernel, fourthKernel, ite_eq_right hy0, ite_eq_right hcy]
  rw [Real.sqrt_mul (sq_nonneg c), Real.sqrt_sq hc]
  field_simp

theorem convexOn_scaledFourthKernel {c : ℝ} (hc : 0 ≤ c) :
    ConvexOn ℝ (Ici (0 : ℝ)) (scaledFourthKernel c) := by
  refine ⟨convex_Ici 0, ?_⟩
  intro x hx y hy a b ha hb hab
  have hx' : 0 ≤ x := hx
  have hy' : 0 ≤ y := hy
  have hxy : 0 ≤ a*x+b*y := add_nonneg (mul_nonneg ha hx') (mul_nonneg hb hy')
  simp only [smul_eq_mul]
  rw [scaledFourthKernel_eq hc hxy, scaledFourthKernel_eq hc hx',
    scaledFourthKernel_eq hc hy']
  have hJ := convexOn_fourthKernel.2
    (mul_nonneg (sq_nonneg c) hx') (mul_nonneg (sq_nonneg c) hy') ha hb hab
  simp only [smul_eq_mul] at hJ
  have hmul := mul_le_mul_of_nonneg_left hJ (sq_nonneg c)
  calc
    c^2 * fourthKernel (c^2*(a*x+b*y)) =
        c^2 * fourthKernel (a*(c^2*x)+b*(c^2*y)) := by
      congr 2
      ring
    _ ≤ c^2 * (a*fourthKernel (c^2*x)+b*fourthKernel (c^2*y)) := hmul
    _ = a*(c^2*fourthKernel (c^2*x))+b*(c^2*fourthKernel (c^2*y)) := by ring

end ThermalOverlap
