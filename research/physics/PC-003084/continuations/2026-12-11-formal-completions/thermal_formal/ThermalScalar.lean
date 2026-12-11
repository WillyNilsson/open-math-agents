import Mathlib

/-!
# Convex thermal factor and finite spectral moment inequality

Original formalization by ChatGPT; research directed by Willy Nilsson.
The scalar function is `sech(sqrt y)`, represented using reciprocal cosh.
The boundary point zero is handled by continuity; differentiation is required
only in the positive interior.
-/

noncomputable section

open Set
open scoped BigOperators

namespace ThermalOverlap

def thermalFactor (y : ℝ) : ℝ := (Real.cosh (Real.sqrt y))⁻¹

def curvatureNumerator (x : ℝ) : ℝ :=
  x * (Real.sinh x ^ 2 - 1) + Real.sinh x * Real.cosh x

lemma hasDerivAt_curvatureNumerator (x : ℝ) :
    HasDerivAt curvatureNumerator
      (3 * Real.sinh x ^ 2 + 2 * x * Real.sinh x * Real.cosh x) x := by
  have h := ((hasDerivAt_id x).mul (((Real.hasDerivAt_sinh x).pow 2).sub_const 1)).add
    ((Real.hasDerivAt_sinh x).mul (Real.hasDerivAt_cosh x))
  apply h.congr_deriv
  dsimp
  nlinarith [Real.cosh_sq_sub_sinh_sq x]

lemma curvatureNumerator_nonneg {x : ℝ} (hx : 0 ≤ x) :
    0 ≤ curvatureNumerator x := by
  have hmono : MonotoneOn curvatureNumerator (Ici (0 : ℝ)) := by
    apply monotoneOn_of_hasDerivWithinAt_nonneg (convex_Ici (0 : ℝ))
      (f' := fun x => 3 * Real.sinh x ^ 2 + 2 * x * Real.sinh x * Real.cosh x)
    · exact (show Continuous curvatureNumerator from by unfold curvatureNumerator; fun_prop).continuousOn
    · intro z hz
      exact (hasDerivAt_curvatureNumerator z).hasDerivWithinAt
    · intro z hz
      have hz0 : 0 ≤ z := (interior_subset hz : z ∈ Ici (0 : ℝ))
      have hs := Real.sinh_nonneg_iff.mpr hz0
      have hc := (Real.cosh_pos z).le
      positivity
  have h := hmono (by simp) hx hx
  simpa [curvatureNumerator] using h

lemma continuous_thermalFactor : Continuous thermalFactor := by
  unfold thermalFactor
  exact (Real.continuous_cosh.comp Real.continuous_sqrt).inv₀
    (fun x => ne_of_gt (Real.cosh_pos _))

def thermalFactorDeriv (y : ℝ) : ℝ :=
  -(Real.sinh (Real.sqrt y)) /
    (2 * Real.sqrt y * Real.cosh (Real.sqrt y) ^ 2)

def thermalFactorSecond (y : ℝ) : ℝ :=
  curvatureNumerator (Real.sqrt y) /
    (4 * Real.sqrt y ^ 3 * Real.cosh (Real.sqrt y) ^ 3)

lemma hasDerivAt_thermalFactor {y : ℝ} (hy : 0 < y) :
    HasDerivAt thermalFactor (thermalFactorDeriv y) y := by
  have hs := Real.hasDerivAt_sqrt (ne_of_gt hy)
  have hc : Real.cosh (Real.sqrt y) ≠ 0 := ne_of_gt (Real.cosh_pos _)
  have hx : Real.sqrt y ≠ 0 := ne_of_gt (Real.sqrt_pos.mpr hy)
  apply (hs.cosh.inv hc).congr_deriv
  dsimp [thermalFactorDeriv]
  field_simp [hc, hx]

lemma hasDerivAt_thermalFactorDeriv {y : ℝ} (hy : 0 < y) :
    HasDerivAt thermalFactorDeriv (thermalFactorSecond y) y := by
  have hs := Real.hasDerivAt_sqrt (ne_of_gt hy)
  have hc : Real.cosh (Real.sqrt y) ≠ 0 := ne_of_gt (Real.cosh_pos _)
  have hx : Real.sqrt y ≠ 0 := ne_of_gt (Real.sqrt_pos.mpr hy)
  have hd : 2 * Real.sqrt y * Real.cosh (Real.sqrt y) ^ 2 ≠ 0 := by positivity
  have h := hs.sinh.neg.div ((hs.const_mul 2).mul (hs.cosh.pow 2)) hd
  apply h.congr_deriv
  dsimp [thermalFactorSecond, curvatureNumerator]
  field_simp [hc, hx]
  rw [Real.cosh_sq]
  ring

theorem convexOn_thermalFactor : ConvexOn ℝ (Ici (0 : ℝ)) thermalFactor := by
  apply convexOn_of_hasDerivWithinAt2_nonneg (convex_Ici (0 : ℝ))
    continuous_thermalFactor.continuousOn
    (f' := thermalFactorDeriv) (f'' := thermalFactorSecond)
  · intro y hy
    have hy' : 0 < y := by simpa using hy
    exact (hasDerivAt_thermalFactor hy').hasDerivWithinAt
  · intro y hy
    have hy' : 0 < y := by simpa using hy
    exact (hasDerivAt_thermalFactorDeriv hy').hasDerivWithinAt
  · intro y hy
    unfold thermalFactorSecond
    exact div_nonneg (curvatureNumerator_nonneg (Real.sqrt_nonneg _)) (by positivity)

@[simp] lemma thermalFactor_sq (x : ℝ) :
    thermalFactor (x ^ 2) = (Real.cosh x)⁻¹ := by
  simp [thermalFactor, Real.sqrt_sq_eq_abs, Real.cosh_abs]

theorem finite_spectral_moment_bound {ι : Type*} (s : Finset ι) (w x : ι → ℝ)
    (hw : ∀ i ∈ s, 0 ≤ w i) (hW : 0 < ∑ i ∈ s, w i) :
    (∑ i ∈ s, w i) /
        Real.cosh (Real.sqrt ((∑ i ∈ s, w i * x i ^ 2) / (∑ i ∈ s, w i)))
      ≤ ∑ i ∈ s, w i / Real.cosh (x i) := by
  have hJ := convexOn_thermalFactor.map_centerMass_le hw hW
    (p := fun i => x i ^ 2)
    (fun i (_ : i ∈ s) => Set.mem_Ici.mpr (sq_nonneg (x i)))
  have hJ' : (Real.cosh
      (Real.sqrt ((∑ i ∈ s, w i * x i ^ 2) / (∑ i ∈ s, w i))))⁻¹
      ≤ (∑ i ∈ s, w i / Real.cosh (x i)) / (∑ i ∈ s, w i) := by
    simpa only [Finset.centerMass, smul_eq_mul, Function.comp_apply,
      thermalFactor_sq, thermalFactor, Real.sqrt_sq_eq_abs, Real.cosh_abs, div_eq_mul_inv, mul_comm, mul_left_comm,
      mul_assoc] using hJ
  have hm := (le_div_iff₀ hW).mp hJ'
  simpa only [div_eq_mul_inv, mul_comm] using hm

theorem finite_spectral_upper_bound {ι : Type*} (s : Finset ι) (w x : ι → ℝ)
    (hw : ∀ i ∈ s, 0 ≤ w i) :
    (∑ i ∈ s, w i / Real.cosh (x i)) ≤ ∑ i ∈ s, w i := by
  apply Finset.sum_le_sum
  intro i hi
  exact div_le_self (hw i hi) (Real.one_le_cosh _)

theorem antitoneOn_thermalFactor : AntitoneOn thermalFactor (Ici (0 : ℝ)) := by
  intro x hx y hy hxy
  unfold thermalFactor
  apply inv_anti₀ (Real.cosh_pos _)
  apply Real.cosh_le_cosh.mpr
  simpa only [abs_of_nonneg (Real.sqrt_nonneg _)] using Real.sqrt_le_sqrt hxy

theorem normalized_spectral_moment_bound {ι : Type*} (s : Finset ι) (w x : ι → ℝ)
    (hw : ∀ i ∈ s, 0 ≤ w i) (hW : ∑ i ∈ s, w i = 1) :
    (Real.cosh (Real.sqrt (∑ i ∈ s, w i * x i ^ 2)))⁻¹
      ≤ ∑ i ∈ s, w i / Real.cosh (x i) := by
  simpa [hW, one_div] using finite_spectral_moment_bound s w x hw (by simp [hW])

theorem normalized_spectral_norm_bound {ι : Type*} (s : Finset ι) (w x : ι → ℝ)
    (hw : ∀ i ∈ s, 0 ≤ w i) (hW : ∑ i ∈ s, w i = 1)
    {K : ℝ} (_hK : 0 ≤ K) (hV : ∑ i ∈ s, w i * x i ^ 2 ≤ K ^ 2) :
    (Real.cosh K)⁻¹ ≤ ∑ i ∈ s, w i / Real.cosh (x i) := by
  have hm : 0 ≤ ∑ i ∈ s, w i * x i ^ 2 :=
    Finset.sum_nonneg (fun i hi => mul_nonneg (hw i hi) (sq_nonneg _))
  have h := antitoneOn_thermalFactor hm (sq_nonneg K) hV
  rw [thermalFactor_sq] at h
  exact h.trans (normalized_spectral_moment_bound s w x hw hW)

theorem finite_spectral_constant_gap {ι : Type*} (s : Finset ι) (w x : ι → ℝ)
    {K : ℝ} (hgap : ∀ i ∈ s, |x i| = |K|) :
    (∑ i ∈ s, w i / Real.cosh (x i)) = (∑ i ∈ s, w i) / Real.cosh K := by
  rw [Finset.sum_div]
  apply Finset.sum_congr rfl
  intro i hi
  rw [← Real.cosh_abs (x := x i), hgap i hi, Real.cosh_abs]

end ThermalOverlap
