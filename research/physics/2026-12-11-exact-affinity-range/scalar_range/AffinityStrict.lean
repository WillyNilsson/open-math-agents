import FourthKernel

/-!
# Strict affinity Jensen and finite moment endpoint cases

All moments below are moments of the nonnegative squared log gap.
Project direction: Willy Nilsson. Mathematics and formalization: ChatGPT.
-/

noncomputable section
open Set Filter
open scoped BigOperators Topology

namespace ThermalAffinityRange

def affinityFactor (y : ℝ) : ℝ :=
  (Real.cosh (Real.sqrt y / 2))⁻¹

def upperAffinity (M J4 : ℝ) : ℝ :=
  1 - M ^ 2 / J4 * (1 - affinityFactor (J4 / M))

@[simp] lemma affinityFactor_zero : affinityFactor 0 = 1 := by
  simp [affinityFactor]

lemma affinityFactor_pos (y : ℝ) : 0 < affinityFactor y := by
  exact inv_pos.mpr (Real.cosh_pos _)

lemma affinityFactor_le_one (y : ℝ) : affinityFactor y ≤ 1 := by
  simpa only [one_div, affinityFactor] using
    (div_le_self (by norm_num : (0 : ℝ) ≤ 1) (Real.one_le_cosh (Real.sqrt y / 2)))

lemma continuous_affinityFactor : Continuous affinityFactor := by
  unfold affinityFactor
  exact (Real.continuous_cosh.comp (Real.continuous_sqrt.div_const 2)).inv₀
    (fun y => ne_of_gt (Real.cosh_pos _))

lemma affinityFactor_eq_thermalFactor (y : ℝ) :
    affinityFactor y = ThermalOverlap.thermalFactor (y / 4) := by
  unfold affinityFactor ThermalOverlap.thermalFactor
  rw [Real.sqrt_div' y (by norm_num : (0 : ℝ) ≤ 4)]
  norm_num

lemma thermalCurvature_pos {x : ℝ} (hx : 0 < x) :
    0 < ThermalOverlap.curvatureNumerator x := by
  have hmono : StrictMonoOn ThermalOverlap.curvatureNumerator (Ici (0 : ℝ)) := by
    apply strictMonoOn_of_hasDerivWithinAt_pos (convex_Ici (0 : ℝ))
      (f' := fun z => 3 * Real.sinh z ^ 2 + 2 * z * Real.sinh z * Real.cosh z)
    · exact (show Continuous ThermalOverlap.curvatureNumerator from by
        unfold ThermalOverlap.curvatureNumerator
        fun_prop).continuousOn
    · intro z hz
      exact (ThermalOverlap.hasDerivAt_curvatureNumerator z).hasDerivWithinAt
    · intro z hz
      have hz0 : 0 < z := by simpa using hz
      have hs : 0 < Real.sinh z := Real.sinh_pos_iff.mpr hz0
      have hc : 0 < Real.cosh z := Real.cosh_pos z
      positivity
  have h := hmono (by simp) hx.le hx
  simpa [ThermalOverlap.curvatureNumerator] using h

theorem strictConvexOn_thermalFactor :
    StrictConvexOn ℝ (Ici (0 : ℝ)) ThermalOverlap.thermalFactor := by
  have hm : StrictMonoOn ThermalOverlap.thermalFactorDeriv (Ioi (0 : ℝ)) := by
    apply strictMonoOn_of_hasDerivWithinAt_pos (convex_Ioi (0 : ℝ))
      (f' := ThermalOverlap.thermalFactorSecond)
    · intro y hy
      exact (ThermalOverlap.hasDerivAt_thermalFactorDeriv hy).continuousAt.continuousWithinAt
    · intro y hy
      have hy' : 0 < y := by simpa using hy
      exact (ThermalOverlap.hasDerivAt_thermalFactorDeriv hy').hasDerivWithinAt
    · intro y hy
      have hy' : 0 < y := by simpa using hy
      unfold ThermalOverlap.thermalFactorSecond
      exact div_pos (thermalCurvature_pos (Real.sqrt_pos.mpr hy')) (by positivity)
  apply StrictMonoOn.strictConvexOn_of_deriv (convex_Ici (0 : ℝ))
    ThermalOverlap.continuous_thermalFactor.continuousOn
  intro x hx y hy hxy
  have hx' : 0 < x := by simpa using hx
  have hy' : 0 < y := by simpa using hy
  rw [(ThermalOverlap.hasDerivAt_thermalFactor hx').deriv,
    (ThermalOverlap.hasDerivAt_thermalFactor hy').deriv]
  exact hm hx' hy' hxy

theorem strictConvexOn_affinityFactor :
    StrictConvexOn ℝ (Ici (0 : ℝ)) affinityFactor := by
  refine ⟨convex_Ici (0 : ℝ), ?_⟩
  intro x hx y hy hxy a b ha hb hab
  have hxy4 : x / 4 ≠ y / 4 := by
    intro h
    apply hxy
    linarith
  have h := strictConvexOn_thermalFactor.2
    (show x / 4 ∈ Ici (0 : ℝ) from div_nonneg (show 0 ≤ x from hx) (by norm_num : (0 : ℝ) ≤ 4))
    (show y / 4 ∈ Ici (0 : ℝ) from div_nonneg (show 0 ≤ y from hy) (by norm_num : (0 : ℝ) ≤ 4))
    hxy4 ha hb hab
  simp only [smul_eq_mul, affinityFactor_eq_thermalFactor] at h ⊢
  convert h using 1
  congr 1
  ring

theorem finite_affinity_lower {ι : Type*} (s : Finset ι) (w y : ι → ℝ)
    (hw : ∀ i ∈ s, 0 ≤ w i) (hy : ∀ i ∈ s, 0 ≤ y i)
    (hW : ∑ i ∈ s, w i = 1) :
    affinityFactor (∑ i ∈ s, w i * y i) ≤
      ∑ i ∈ s, w i * affinityFactor (y i) := by
  simpa only [smul_eq_mul] using
    strictConvexOn_affinityFactor.convexOn.map_sum_le hw hW hy

theorem finite_affinity_lower_strict {ι : Type*} (s : Finset ι) (w y : ι → ℝ)
    (hw : ∀ i ∈ s, 0 ≤ w i) (hy : ∀ i ∈ s, 0 ≤ y i)
    (hW : ∑ i ∈ s, w i = 1)
    (hvar : (∑ i ∈ s, w i * y i) ^ 2 < ∑ i ∈ s, w i * y i ^ 2) :
    affinityFactor (∑ i ∈ s, w i * y i) <
      ∑ i ∈ s, w i * affinityFactor (y i) := by
  have hle := finite_affinity_lower s w y hw hy hW
  by_contra hn
  have heq : affinityFactor (∑ i ∈ s, w i * y i) =
      ∑ i ∈ s, w i * affinityFactor (y i) := le_antisymm hle (le_of_not_gt hn)
  have hsupp : ∀ j ∈ s, w j ≠ 0 → y j = ∑ i ∈ s, w i * y i := by
    have h := (strictConvexOn_affinityFactor.map_sum_eq_iff' hw hW hy).mp
      (by simpa only [smul_eq_mul] using heq)
    simpa only [smul_eq_mul] using h
  have hsecond : (∑ i ∈ s, w i * y i ^ 2) = (∑ i ∈ s, w i * y i) ^ 2 := by
    calc
      _ = ∑ i ∈ s, w i * (∑ j ∈ s, w j * y j) ^ 2 := by
        apply Finset.sum_congr rfl
        intro i hi
        by_cases hwi : w i = 0
        · simp [hwi]
        · rw [hsupp i hi hwi]
      _ = _ := by rw [← Finset.sum_mul, hW, one_mul]
  exact (ne_of_lt hvar) hsecond.symm

lemma finite_variance_identity {ι : Type*} (s : Finset ι) (w y : ι → ℝ)
    (hW : ∑ i ∈ s, w i = 1) :
    (∑ i ∈ s, w i * (y i - ∑ j ∈ s, w j * y j) ^ 2) =
      (∑ i ∈ s, w i * y i ^ 2) - (∑ i ∈ s, w i * y i) ^ 2 := by
  let M := ∑ i ∈ s, w i * y i
  change (∑ i ∈ s, w i * (y i - M) ^ 2) = (∑ i ∈ s, w i * y i ^ 2) - M ^ 2
  calc
    _ = ∑ i ∈ s, (w i * y i ^ 2 - 2 * M * (w i * y i) + w i * M ^ 2) := by
      apply Finset.sum_congr rfl
      intro i hi
      ring
    _ = _ := by
      rw [Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum,
        ← Finset.sum_mul, hW]
      change (∑ i ∈ s, w i * y i ^ 2) - 2 * M * M + 1 * M ^ 2 =
        (∑ i ∈ s, w i * y i ^ 2) - M ^ 2
      ring

theorem finite_moment_feasibility {ι : Type*} (s : Finset ι) (w y : ι → ℝ)
    (hw : ∀ i ∈ s, 0 ≤ w i) (hW : ∑ i ∈ s, w i = 1) :
    (∑ i ∈ s, w i * y i) ^ 2 ≤ ∑ i ∈ s, w i * y i ^ 2 := by
  have hnonneg : 0 ≤ ∑ i ∈ s, w i * (y i - ∑ j ∈ s, w j * y j) ^ 2 :=
    Finset.sum_nonneg fun i hi => mul_nonneg (hw i hi) (sq_nonneg _)
  rw [finite_variance_identity s w y hW] at hnonneg
  exact sub_nonneg.mp hnonneg

theorem finite_affinity_eq_of_zero_variance {ι : Type*} (s : Finset ι) (w y : ι → ℝ)
    (hw : ∀ i ∈ s, 0 ≤ w i) (hW : ∑ i ∈ s, w i = 1)
    (hvar : (∑ i ∈ s, w i * y i ^ 2) = (∑ i ∈ s, w i * y i) ^ 2) :
    (∑ i ∈ s, w i * affinityFactor (y i)) =
      affinityFactor (∑ i ∈ s, w i * y i) := by
  have hzsum : (∑ i ∈ s, w i * (y i - ∑ j ∈ s, w j * y j) ^ 2) = 0 := by
    rw [finite_variance_identity s w y hW, hvar, sub_self]
  have hzero := (Finset.sum_eq_zero_iff_of_nonneg
    (fun i hi => mul_nonneg (hw i hi) (sq_nonneg (y i - ∑ j ∈ s, w j * y j)))).mp hzsum
  calc
    _ = ∑ i ∈ s, w i * affinityFactor (∑ j ∈ s, w j * y j) := by
      apply Finset.sum_congr rfl
      intro i hi
      by_cases hwi : w i = 0
      · simp [hwi]
      · have hs : (y i - ∑ j ∈ s, w j * y j) ^ 2 = 0 :=
          (mul_eq_zero.mp (hzero i hi)).resolve_left hwi
        have he : y i = ∑ j ∈ s, w j * y j := sub_eq_zero.mp (sq_eq_zero_iff.mp hs)
        rw [he]
    _ = _ := by rw [← Finset.sum_mul, hW, one_mul]

theorem finite_affinity_zero_mean {ι : Type*} (s : Finset ι) (w y : ι → ℝ)
    (hw : ∀ i ∈ s, 0 ≤ w i) (hy : ∀ i ∈ s, 0 ≤ y i)
    (hW : ∑ i ∈ s, w i = 1) (hM : ∑ i ∈ s, w i * y i = 0) :
    (∑ i ∈ s, w i * y i ^ 2) = 0 ∧
      (∑ i ∈ s, w i * affinityFactor (y i)) = 1 := by
  have hz := (Finset.sum_eq_zero_iff_of_nonneg
    (fun i hi => mul_nonneg (hw i hi) (hy i hi))).mp hM
  constructor
  · apply Finset.sum_eq_zero
    intro i hi
    rcases mul_eq_zero.mp (hz i hi) with h | h <;> simp [h]
  · calc
      _ = ∑ i ∈ s, w i := by
        apply Finset.sum_congr rfl
        intro i hi
        rcases mul_eq_zero.mp (hz i hi) with h | h <;> simp [h]
      _ = 1 := hW

end ThermalAffinityRange
