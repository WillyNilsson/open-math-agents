import ThermalGibbs

/-!
# Sharp spectral bandwidth envelope for thermal overlaps

The lower moment bound follows from Jensen. A known upper bound on the absolute
energy gaps also supplies a sharp upper envelope, by the secant of the same
proved convex function. The upper theorem includes zero response and all real
inverse temperatures. Explicit mixed diagonal/swap intensities attain it.

Original mathematics and formalization by ChatGPT; direction by Willy Nilsson.
-/

noncomputable section
open Set
open scoped BigOperators

namespace ThermalOverlap

@[simp] lemma thermalFactor_zero : thermalFactor 0 = 1 := by
  simp [thermalFactor]

/-- The thermal factor lies below the chord joining zero and a bounded gap. -/
theorem cosh_scaled_secant (a x K : ℝ) (hK : 0 < K) (hx : x ^ 2 ≤ K ^ 2) :
    (Real.cosh (a * x))⁻¹ ≤
      1 - ((1 - (Real.cosh (a * K))⁻¹) / K ^ 2) * x ^ 2 := by
  have hK2 : 0 < K ^ 2 := sq_pos_of_pos hK
  have hb : 0 ≤ x ^ 2 / K ^ 2 := div_nonneg (sq_nonneg _) hK2.le
  have hb1 : x ^ 2 / K ^ 2 ≤ 1 := (div_le_one hK2).mpr hx
  have h := convexOn_thermalFactor.2
    (show (0 : ℝ) ∈ Ici (0 : ℝ) by simp)
    (show (a * K) ^ 2 ∈ Ici (0 : ℝ) from Set.mem_Ici.mpr (sq_nonneg _))
    (show 0 ≤ 1 - x ^ 2 / K ^ 2 from sub_nonneg.mpr hb1) hb (by ring)
  have he : (1 - x ^ 2 / K ^ 2) • (0 : ℝ) +
      (x ^ 2 / K ^ 2) • (a * K) ^ 2 = (a * x) ^ 2 := by
    simp only [smul_eq_mul, mul_zero, zero_add]
    field_simp
  rw [he, thermalFactor_sq, thermalFactor_zero, thermalFactor_sq] at h
  simpa only [smul_eq_mul, mul_one] using h.trans_eq (by ring)

/-- Finite weighted secant bound. The weights may have arbitrary total mass. -/
theorem finite_spectral_bandwidth_upper {ι : Type*} (s : Finset ι) (w x : ι → ℝ)
    (hw : ∀ i ∈ s, 0 ≤ w i) (a K : ℝ) (hK : 0 < K)
    (hx : ∀ i ∈ s, x i ^ 2 ≤ K ^ 2) :
    (∑ i ∈ s, w i / Real.cosh (a * x i)) ≤
      (∑ i ∈ s, w i) - ((1 - (Real.cosh (a * K))⁻¹) / K ^ 2) *
        (∑ i ∈ s, w i * x i ^ 2) := by
  calc
    (∑ i ∈ s, w i / Real.cosh (a * x i)) ≤
        ∑ i ∈ s, w i *
          (1 - ((1 - (Real.cosh (a * K))⁻¹) / K ^ 2) * x i ^ 2) := by
      apply Finset.sum_le_sum
      intro i hi
      simpa only [div_eq_mul_inv] using
        mul_le_mul_of_nonneg_left (cosh_scaled_secant a (x i) K hK (hx i hi)) (hw i hi)
    _ = _ := by
      simp only [mul_sub, mul_one, Finset.sum_sub_distrib]
      rw [Finset.mul_sum]
      congr 1
      apply Finset.sum_congr rfl
      intro i hi
      ring

variable {ι : Type*} [Fintype ι] [Nonempty ι]

/-- Sharp Gibbs spectral upper envelope at bounded energy bandwidth. -/
theorem gibbsOverlap_bandwidth_upper (β : ℝ) (E : ι → ℝ) (d : ι × ι → ℝ)
    (hd : ∀ ij, 0 ≤ d ij) {Ω : ℝ} (hΩ : 0 < Ω)
    (hgap : ∀ ij, |gap E ij| ≤ Ω) :
    gibbsOverlap β E d ≤ symmetricMass β E d -
      ((1 - (Real.cosh ((β / 2) * Ω))⁻¹) / Ω ^ 2) * energyMoment β E d := by
  rw [gibbsOverlap_spectral]
  apply finite_spectral_bandwidth_upper Finset.univ (gibbsWeight β E d) (gap E)
    (fun ij _ => gibbsWeight_nonneg β E d hd ij) (β / 2) Ω hΩ
  intro ij _
  simpa only [sq_abs] using (sq_le_sq₀ (abs_nonneg _) hΩ.le).mpr (hgap ij)

/-- Both sharp one-moment envelopes, with the positive mass hypothesis needed
only for the lower envelope's normalized moment. -/
theorem gibbsOverlap_bandwidth_bounds (β : ℝ) (E : ι → ℝ) (d : ι × ι → ℝ)
    (hd : ∀ ij, 0 ≤ d ij) (hR : 0 < symmetricMass β E d)
    {Ω : ℝ} (hΩ : 0 < Ω) (hgap : ∀ ij, |gap E ij| ≤ Ω) :
    symmetricMass β E d /
        Real.cosh ((|β| / 2) * Real.sqrt (energyMoment β E d / symmetricMass β E d))
      ≤ gibbsOverlap β E d ∧
    gibbsOverlap β E d ≤ symmetricMass β E d -
      ((1 - (Real.cosh ((β / 2) * Ω))⁻¹) / Ω ^ 2) * energyMoment β E d :=
  ⟨gibbsOverlap_moment_lower β E d hd hR,
    gibbsOverlap_bandwidth_upper β E d hd hΩ hgap⟩

/-- Intensities of a two-level unitary with diagonal probability `1-r` and
transition probability `r`. Nonnegativity is proved separately. -/
def mixedTwoLevelIntensity (r : ℝ) (ij : Bool × Bool) : ℝ :=
  if ij.1 = ij.2 then 1 - r else r

lemma mixedTwoLevelIntensity_nonneg {r : ℝ} (hr : 0 ≤ r) (hr1 : r ≤ 1)
    (ij : Bool × Bool) : 0 ≤ mixedTwoLevelIntensity r ij := by
  unfold mixedTwoLevelIntensity
  split
  · exact sub_nonneg.mpr hr1
  · exact hr

theorem mixedTwoLevel_symmetricMass (β Ω r : ℝ) :
    symmetricMass β (twoLevelEnergy Ω) (mixedTwoLevelIntensity r) = 1 := by
  have hp := sum_gibbsProbability β (twoLevelEnergy Ω)
  simp only [Fintype.sum_bool] at hp
  simp only [symmetricMass, Fintype.sum_prod_type, Fintype.sum_bool,
    gibbsWeight, mixedTwoLevelIntensity]
  norm_num only [Bool.true_eq_false, Bool.false_eq_true, ite_true, ite_false]
  nlinarith

theorem mixedTwoLevel_energyMoment (β Ω r : ℝ) :
    energyMoment β (twoLevelEnergy Ω) (mixedTwoLevelIntensity r) = r * Ω ^ 2 := by
  have hp := sum_gibbsProbability β (twoLevelEnergy Ω)
  simp only [Fintype.sum_bool] at hp
  calc
    energyMoment β (twoLevelEnergy Ω) (mixedTwoLevelIntensity r) =
        (gibbsProbability β (twoLevelEnergy Ω) true +
          gibbsProbability β (twoLevelEnergy Ω) false) * r * Ω ^ 2 := by
      simp only [energyMoment, Fintype.sum_prod_type, Fintype.sum_bool,
        gibbsWeight, mixedTwoLevelIntensity, gap, twoLevelEnergy]
      norm_num only [Bool.true_eq_false, Bool.false_eq_true, ite_true, ite_false]
      ring
    _ = r * Ω ^ 2 := by rw [hp, one_mul]

theorem mixedTwoLevel_exact_overlap (β Ω r : ℝ) :
    gibbsOverlap β (twoLevelEnergy Ω) (mixedTwoLevelIntensity r) =
      1 - r + r / Real.cosh (β * Ω / 2) := by
  rw [gibbsOverlap_spectral]
  have hp := sum_gibbsProbability β (twoLevelEnergy Ω)
  simp only [Fintype.sum_bool] at hp
  simp only [Fintype.sum_prod_type, Fintype.sum_bool, gibbsWeight,
    mixedTwoLevelIntensity, gap, twoLevelEnergy]
  norm_num only [Bool.true_eq_false, Bool.false_eq_true, ite_true, ite_false,
    sub_self, mul_zero, Real.cosh_zero, div_one]
  have h1 : β / 2 * (Ω / 2 - -Ω / 2) = β * Ω / 2 := by ring
  have h2 : β / 2 * (-Ω / 2 - Ω / 2) = -(β * Ω / 2) := by ring
  rw [h1, h2, Real.cosh_neg]
  have hc : Real.cosh (β * Ω / 2) ≠ 0 := ne_of_gt (Real.cosh_pos _)
  have hp' : gibbsProbability β (twoLevelEnergy Ω) false =
      1 - gibbsProbability β (twoLevelEnergy Ω) true := by linarith
  rw [hp']
  field_simp [hc]
  ring

theorem mixedTwoLevel_upper_saturates (β Ω r : ℝ) (hΩ : Ω ≠ 0) :
    gibbsOverlap β (twoLevelEnergy Ω) (mixedTwoLevelIntensity r) =
      symmetricMass β (twoLevelEnergy Ω) (mixedTwoLevelIntensity r) -
        ((1 - (Real.cosh ((β / 2) * Ω))⁻¹) / Ω ^ 2) *
          energyMoment β (twoLevelEnergy Ω) (mixedTwoLevelIntensity r) := by
  rw [mixedTwoLevel_exact_overlap, mixedTwoLevel_symmetricMass, mixedTwoLevel_energyMoment]
  have he : β / 2 * Ω = β * Ω / 2 := by ring
  rw [he]
  field_simp
  ring

end ThermalOverlap
