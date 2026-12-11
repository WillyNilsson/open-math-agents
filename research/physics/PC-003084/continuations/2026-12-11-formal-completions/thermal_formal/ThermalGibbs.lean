import ThermalScalar

/-!
# Actual finite Boltzmann spectra

This file specializes the proved scalar moment inequality to arbitrary finite
energy lists and arbitrary nonnegative transition intensities. It derives the
Gibbs spectral identity rather than assuming it.
-/

noncomputable section
open Set
open scoped BigOperators

namespace ThermalOverlap

lemma exp_midpoint_cosh (x y : ℝ) :
    Real.exp ((x + y) / 2) * Real.cosh ((x - y) / 2) =
      (Real.exp x + Real.exp y) / 2 := by
  rw [Real.cosh_eq, ← mul_div_assoc, mul_add, ← Real.exp_add, ← Real.exp_add]
  have h1 : (x + y) / 2 + (x - y) / 2 = x := by ring
  have h2 : (x + y) / 2 + -((x - y) / 2) = y := by ring
  rw [h1, h2]

lemma sqrt_exp (x : ℝ) : Real.sqrt (Real.exp x) = Real.exp (x / 2) := by
  apply (Real.sqrt_eq_iff_eq_sq (Real.exp_pos _).le (Real.exp_pos _).le).mpr
  rw [pow_two, ← Real.exp_add]
  congr 1
  ring

lemma sqrt_boltzmann_pair (x y Z : ℝ) (hZ : 0 < Z) :
    Real.sqrt (Real.exp x / Z) * Real.sqrt (Real.exp y / Z) =
      Real.exp ((x + y) / 2) / Z := by
  rw [Real.sqrt_div (Real.exp_pos x).le, Real.sqrt_div (Real.exp_pos y).le,
    sqrt_exp, sqrt_exp, div_mul_div_comm, ← Real.exp_add,
    Real.mul_self_sqrt hZ.le]
  congr 2
  ring

lemma gibbs_pair_identity (x y Z : ℝ) (hZ : 0 < Z) :
    Real.sqrt (Real.exp x / Z) * Real.sqrt (Real.exp y / Z) =
      ((Real.exp x / Z + Real.exp y / Z) / 2) / Real.cosh ((x - y) / 2) := by
  rw [sqrt_boltzmann_pair x y Z hZ]
  apply (eq_div_iff (ne_of_gt (Real.cosh_pos _))).mpr
  rw [div_mul_eq_mul_div, exp_midpoint_cosh]
  ring

variable {ι : Type*} [Fintype ι] [Nonempty ι]

def partition (β : ℝ) (E : ι → ℝ) : ℝ := ∑ i, Real.exp (-β * E i)

lemma partition_pos (β : ℝ) (E : ι → ℝ) : 0 < partition β E := by
  apply Finset.sum_pos
  · intro i hi
    exact Real.exp_pos _
  · exact Finset.univ_nonempty

def gibbsProbability (β : ℝ) (E : ι → ℝ) (i : ι) : ℝ :=
  Real.exp (-β * E i) / partition β E

lemma gibbsProbability_pos (β : ℝ) (E : ι → ℝ) (i : ι) :
    0 < gibbsProbability β E i :=
  div_pos (Real.exp_pos _) (partition_pos _ _)

lemma sum_gibbsProbability (β : ℝ) (E : ι → ℝ) :
    ∑ i, gibbsProbability β E i = 1 := by
  simp only [gibbsProbability, ← Finset.sum_div]
  exact div_self (ne_of_gt (partition_pos β E))

def gap (E : ι → ℝ) (ij : ι × ι) : ℝ := E ij.1 - E ij.2

def gibbsWeight (β : ℝ) (E : ι → ℝ) (d : ι × ι → ℝ) (ij : ι × ι) : ℝ :=
  ((gibbsProbability β E ij.1 + gibbsProbability β E ij.2) / 2) * d ij

def symmetricMass (β : ℝ) (E : ι → ℝ) (d : ι × ι → ℝ) : ℝ :=
  ∑ ij, gibbsWeight β E d ij

def energyMoment (β : ℝ) (E : ι → ℝ) (d : ι × ι → ℝ) : ℝ :=
  ∑ ij, gibbsWeight β E d ij * gap E ij ^ 2

def gibbsOverlap (β : ℝ) (E : ι → ℝ) (d : ι × ι → ℝ) : ℝ :=
  ∑ ij, Real.sqrt (gibbsProbability β E ij.1) *
    Real.sqrt (gibbsProbability β E ij.2) * d ij

lemma gibbsWeight_nonneg (β : ℝ) (E : ι → ℝ) (d : ι × ι → ℝ)
    (hd : ∀ ij, 0 ≤ d ij) (ij : ι × ι) : 0 ≤ gibbsWeight β E d ij := by
  unfold gibbsWeight
  have h1 := (gibbsProbability_pos β E ij.1).le
  have h2 := (gibbsProbability_pos β E ij.2).le
  exact mul_nonneg (by positivity) (hd ij)

lemma energyMoment_nonneg (β : ℝ) (E : ι → ℝ) (d : ι × ι → ℝ)
    (hd : ∀ ij, 0 ≤ d ij) : 0 ≤ energyMoment β E d := by
  exact Finset.sum_nonneg fun ij _ =>
    mul_nonneg (gibbsWeight_nonneg β E d hd ij) (sq_nonneg _)

theorem gibbsOverlap_spectral (β : ℝ) (E : ι → ℝ) (d : ι × ι → ℝ) :
    gibbsOverlap β E d =
      ∑ ij, gibbsWeight β E d ij / Real.cosh ((β / 2) * gap E ij) := by
  unfold gibbsOverlap
  apply Finset.sum_congr rfl
  intro ij hij
  have h := gibbs_pair_identity (-β * E ij.1) (-β * E ij.2)
    (partition β E) (partition_pos β E)
  have he : (-β * E ij.1 - -β * E ij.2) / 2 = -((β / 2) * gap E ij) := by
    unfold gap
    ring
  rw [he, Real.cosh_neg] at h
  simp only [gibbsProbability] at *
  rw [h]
  unfold gibbsWeight gibbsProbability
  ring

theorem gibbsOverlap_upper (β : ℝ) (E : ι → ℝ) (d : ι × ι → ℝ)
    (hd : ∀ ij, 0 ≤ d ij) : gibbsOverlap β E d ≤ symmetricMass β E d := by
  rw [gibbsOverlap_spectral]
  exact finite_spectral_upper_bound Finset.univ (gibbsWeight β E d)
    (fun ij => (β / 2) * gap E ij) (fun ij _ => gibbsWeight_nonneg β E d hd ij)

theorem gibbsOverlap_moment_lower (β : ℝ) (E : ι → ℝ) (d : ι × ι → ℝ)
    (hd : ∀ ij, 0 ≤ d ij) (hR : 0 < symmetricMass β E d) :
    symmetricMass β E d /
        Real.cosh ((|β| / 2) * Real.sqrt (energyMoment β E d / symmetricMass β E d))
      ≤ gibbsOverlap β E d := by
  have h := finite_spectral_moment_bound Finset.univ (gibbsWeight β E d)
    (fun ij => (β / 2) * gap E ij) (fun ij _ => gibbsWeight_nonneg β E d hd ij) hR
  have hm : (∑ ij, gibbsWeight β E d ij * ((β / 2) * gap E ij) ^ 2) /
      symmetricMass β E d =
      (β / 2) ^ 2 * (energyMoment β E d / symmetricMass β E d) := by
    unfold energyMoment
    rw [← mul_div_assoc, Finset.mul_sum]
    congr 1
    apply Finset.sum_congr rfl
    intro ij hij
    ring
  have hc : Real.sqrt ((β / 2) ^ 2 *
      (energyMoment β E d / symmetricMass β E d)) =
      (|β| / 2) * Real.sqrt (energyMoment β E d / symmetricMass β E d) := by
    rw [Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq_eq_abs, abs_div, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
  rw [← gibbsOverlap_spectral] at h
  change symmetricMass β E d / Real.cosh (Real.sqrt
    ((∑ ij, gibbsWeight β E d ij * ((β / 2) * gap E ij) ^ 2) /
      symmetricMass β E d)) ≤ _ at h
  rwa [hm, hc] at h

lemma symmetricMass_pos_of_pos (β : ℝ) (E : ι → ℝ) (d : ι × ι → ℝ)
    (hd : ∀ ij, 0 ≤ d ij) (hpos : ∃ ij, 0 < d ij) :
    0 < symmetricMass β E d := by
  obtain ⟨ij, hij⟩ := hpos
  apply Finset.sum_pos' (fun kl _ => gibbsWeight_nonneg β E d hd kl)
  refine ⟨ij, Finset.mem_univ _, ?_⟩
  unfold gibbsWeight
  have hi := gibbsProbability_pos β E ij.1
  have hj := gibbsProbability_pos β E ij.2
  exact mul_pos (by positivity) hij

omit [Nonempty ι] in
lemma gibbsOverlap_nonneg (β : ℝ) (E : ι → ℝ) (d : ι × ι → ℝ)
    (hd : ∀ ij, 0 ≤ d ij) : 0 ≤ gibbsOverlap β E d := by
  apply Finset.sum_nonneg
  intro ij hij
  exact mul_nonneg (mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)) (hd ij)

/-- A bound on the symmetric energy-transfer moment gives a uniform thermal
comparison. No normality or row/column stochasticity is assumed here. -/
theorem gibbsOverlap_of_moment_le (β : ℝ) (E : ι → ℝ) (d : ι × ι → ℝ)
    (hd : ∀ ij, 0 ≤ d ij) (hR : 0 < symmetricMass β E d)
    {K : ℝ} (hK : 0 ≤ K)
    (hV : energyMoment β E d ≤ K ^ 2 * symmetricMass β E d) :
    symmetricMass β E d / Real.cosh ((|β| / 2) * K) ≤ gibbsOverlap β E d := by
  have hs : Real.sqrt (energyMoment β E d / symmetricMass β E d) ≤ K := by
    apply Real.sqrt_le_iff.mpr
    exact ⟨hK, (div_le_iff₀ hR).mpr hV⟩
  have ha : 0 ≤ |β| / 2 := by positivity
  have ha1 : 0 ≤ (|β| / 2) * Real.sqrt (energyMoment β E d / symmetricMass β E d) :=
    mul_nonneg ha (Real.sqrt_nonneg _)
  have ha2 : 0 ≤ (|β| / 2) * K := mul_nonneg ha hK
  have hc : Real.cosh ((|β| / 2) * Real.sqrt (energyMoment β E d / symmetricMass β E d))
      ≤ Real.cosh ((|β| / 2) * K) := by
    apply Real.cosh_le_cosh.mpr
    simpa only [abs_of_nonneg ha1, abs_of_nonneg ha2] using mul_le_mul_of_nonneg_left hs ha
  exact (div_le_div_of_nonneg_left hR.le (Real.cosh_pos _) hc).trans
    (gibbsOverlap_moment_lower β E d hd hR)

theorem gibbsOverlap_normalized_of_moment_le (β : ℝ) (E : ι → ℝ) (d : ι × ι → ℝ)
    (hd : ∀ ij, 0 ≤ d ij) (hR : symmetricMass β E d = 1)
    {K : ℝ} (hK : 0 ≤ K) (hV : energyMoment β E d ≤ K ^ 2) :
    (Real.cosh ((|β| / 2) * K))⁻¹ ≤ gibbsOverlap β E d := by
  have hp : 0 < symmetricMass β E d := by rw [hR]; norm_num
  simpa only [hR, one_div] using gibbsOverlap_of_moment_le β E d hd hp hK (by simpa [hR] using hV)

def twoLevelEnergy (κ : ℝ) (b : Bool) : ℝ := if b then κ / 2 else -κ / 2

def swapIntensity (ij : Bool × Bool) : ℝ := if ij.1 = ij.2 then 0 else 1

lemma swapIntensity_nonneg (ij : Bool × Bool) : 0 ≤ swapIntensity ij := by
  unfold swapIntensity
  split <;> norm_num

theorem twoLevel_symmetricMass (β κ : ℝ) :
    symmetricMass β (twoLevelEnergy κ) swapIntensity = 1 := by
  have hp := sum_gibbsProbability β (twoLevelEnergy κ)
  simp only [Fintype.sum_bool] at hp
  simp only [symmetricMass, Fintype.sum_prod_type, Fintype.sum_bool, gibbsWeight,
    swapIntensity]
  norm_num only [Bool.true_eq_false, Bool.false_eq_true, ite_true, ite_false,
    mul_zero, mul_one, add_zero, zero_add]
  linarith

theorem twoLevel_energyMoment (β κ : ℝ) :
    energyMoment β (twoLevelEnergy κ) swapIntensity = κ ^ 2 := by
  have hp := sum_gibbsProbability β (twoLevelEnergy κ)
  simp only [Fintype.sum_bool] at hp
  calc
    energyMoment β (twoLevelEnergy κ) swapIntensity =
        (gibbsProbability β (twoLevelEnergy κ) true +
          gibbsProbability β (twoLevelEnergy κ) false) * κ ^ 2 := by
      simp only [energyMoment, Fintype.sum_prod_type, Fintype.sum_bool, gibbsWeight,
        swapIntensity, gap, twoLevelEnergy]
      norm_num only [Bool.true_eq_false, Bool.false_eq_true, ite_true, ite_false,
        mul_zero, mul_one, zero_mul, add_zero, zero_add]
      ring
    _ = κ ^ 2 := by rw [hp, one_mul]

/-- Exact saturation for the swap transition between two Boltzmann levels. -/
theorem twoLevel_exact_overlap (β κ : ℝ) :
    gibbsOverlap β (twoLevelEnergy κ) swapIntensity = (Real.cosh (β * κ / 2))⁻¹ := by
  rw [gibbsOverlap_spectral]
  have hp := sum_gibbsProbability β (twoLevelEnergy κ)
  simp only [Fintype.sum_bool] at hp
  simp only [Fintype.sum_prod_type, Fintype.sum_bool, gibbsWeight,
    swapIntensity, twoLevelEnergy, gap]
  norm_num only [Bool.true_eq_false, Bool.false_eq_true, ite_true, ite_false,
    mul_zero, mul_one, zero_div, add_zero, zero_add]
  have h1 : β / 2 * (κ / 2 - -κ / 2) = β * κ / 2 := by ring
  have h2 : β / 2 * (-κ / 2 - κ / 2) = -(β * κ / 2) := by ring
  rw [h1, h2, Real.cosh_neg]
  have hc : Real.cosh (β * κ / 2) ≠ 0 := ne_of_gt (Real.cosh_pos _)
  field_simp [hc]
  linarith

omit [Nonempty ι] in
theorem zero_intensity (β : ℝ) (E : ι → ℝ) :
    symmetricMass β E (fun _ => 0) = 0 ∧
    energyMoment β E (fun _ => 0) = 0 ∧
    gibbsOverlap β E (fun _ => 0) = 0 := by
  simp [symmetricMass, energyMoment, gibbsOverlap, gibbsWeight]

theorem symmetricMass_eq_zero_iff (β : ℝ) (E : ι → ℝ) (d : ι × ι → ℝ)
    (hd : ∀ ij, 0 ≤ d ij) :
    symmetricMass β E d = 0 ↔ ∀ ij, d ij = 0 := by
  constructor
  · intro hR ij
    by_contra hn
    have hp : 0 < d ij := lt_of_le_of_ne (hd ij) (Ne.symm hn)
    have h := symmetricMass_pos_of_pos β E d hd ⟨ij, hp⟩
    linarith
  · intro hz
    simp [symmetricMass, gibbsWeight, hz]

end ThermalOverlap
