/-
Copyright 2026 Willy Nilsson. Original code: Apache-2.0.
Project direction: Willy Nilsson. Mathematics and formalization: ChatGPT.
-/

import RenyiCounting

noncomputable section
open Real Set MeasureTheory
open scoped BigOperators

namespace SpectralCounting
variable {ι : Type*} [Fintype ι]

/-- Inclusive counting of nonzero weights; zero eigenvalues are omitted. -/
def countPositive (p : ι → ℝ) (x : ℝ) : ℝ :=
  ∑ i, if 0 < p i ∧ -log (p i) ≤ x then 1 else 0

lemma sum_positive_support (p f : ι → ℝ) (hf : ∀ i, ¬ 0 < p i → f i = 0) :
    (∑ i : {i // 0 < p i}, f i) = ∑ i, f i := by
  classical
  rw [← Finset.sum_subtype (Finset.univ.filter (fun i => 0 < p i)) (by simp)]
  apply Finset.sum_subset (Finset.filter_subset _ _)
  intro i hi hnot
  apply hf i
  simpa only [Finset.mem_filter, Finset.mem_univ, true_and] using hnot

lemma countPositive_eq_support (p : ι → ℝ) (x : ℝ) :
    countPositive p x = countAtMost (spectralEnergy (fun i : {i // 0 < p i} => p i)) x := by
  classical
  unfold countAtMost spectralEnergy
  rw [← Finset.sum_subtype (p := fun i => 0 < p i) (Finset.univ.filter (fun i => 0 < p i))
    (by simp) (fun i => if -log (p i) ≤ x then (1 : ℝ) else 0)]
  rw [Finset.sum_filter]
  apply Finset.sum_congr rfl
  intro i hi
  by_cases hp : 0 < p i <;> by_cases he : -log (p i) ≤ x <;>
    simp [hp, he]

lemma positive_support_nonempty (p : ι → ℝ) (hp : ∀ i, 0 ≤ p i)
    (hnorm : ∑ i, p i = 1) : Nonempty {i // 0 < p i} := by
  by_contra h
  have hz : ∀ i, p i = 0 := by
    intro i
    apply le_antisymm _ (hp i)
    by_contra hn
    have hi : 0 < p i := lt_of_not_ge hn
    exact h ⟨⟨i, hi⟩⟩
  have hs : ∑ i, p i = 0 := by simp [hz]
  linarith

lemma sum_positive_support_probability (p : ι → ℝ) (hp : ∀ i, 0 ≤ p i)
    (hnorm : ∑ i, p i = 1) : (∑ i : {i // 0 < p i}, p i) = 1 := by
  rw [sum_positive_support p p]
  · exact hnorm
  · intro i hi
    exact le_antisymm (le_of_not_gt hi) (hp i)

lemma renyiEntropy_positive_support (p : ι → ℝ) (hp : ∀ i, 0 ≤ p i)
    {a : ℝ} (ha : 0 < a) :
    renyiEntropy (fun i : {i // 0 < p i} => p i) a = renyiEntropy p a := by
  unfold renyiEntropy
  rw [sum_positive_support p (fun i => (p i) ^ a)]
  intro i hi
  have hzero : p i = 0 := le_antisymm (le_of_not_gt hi) (hp i)
  rw [hzero, zero_rpow (ne_of_gt ha)]

/-- The square-root theorem for every finite probability vector, allowing zeros. -/
theorem finite_spectrum_renyi_sqrt
    (p : ι → ℝ) (hp : ∀ i, 0 ≤ p i) (hnorm : ∑ i, p i = 1)
    {a A B : ℝ} (ha : 0 < a) (ha2 : a ≤ 1 / 2) (hA : 0 ≤ A)
    (hcount : ∀ x : ℝ, 0 ≤ x → countPositive p x ≤ exp (A + B * sqrt x)) :
    renyiEntropy p a ≤ 2 * A + 2 * log 2 + B ^ 2 / a := by
  have : Nonempty {i // 0 < p i} := positive_support_nonempty p hp hnorm
  rw [← renyiEntropy_positive_support p hp ha]
  apply renyi_le_of_inclusive_sqrt_count (fun i : {i // 0 < p i} => p i)
    (fun i => i.property) (sum_positive_support_probability p hp hnorm) ha ha2 hA
  intro x hx
  rw [← countPositive_eq_support]
  exact hcount x hx

/-- The two-thirds theorem for every finite probability vector, allowing zeros. -/
theorem finite_spectrum_renyi_twoThirds
    (p : ι → ℝ) (hp : ∀ i, 0 ≤ p i) (hnorm : ∑ i, p i = 1)
    {a A B : ℝ} (ha : 0 < a) (ha2 : a ≤ 1 / 2) (hA : 0 ≤ A) (hB : 0 ≤ B)
    (hcount : ∀ x : ℝ, 0 ≤ x → countPositive p x ≤ exp (A + B * x ^ (2 / 3 : ℝ))) :
    renyiEntropy p a ≤ 2 * A + 2 * log 2 + 32 * B ^ 3 / (27 * a ^ 2) := by
  have : Nonempty {i // 0 < p i} := positive_support_nonempty p hp hnorm
  rw [← renyiEntropy_positive_support p hp ha]
  apply renyi_le_of_inclusive_twoThirds_count (fun i : {i // 0 < p i} => p i)
    (fun i => i.property) (sum_positive_support_probability p hp hnorm) ha ha2 hA hB
  intro x hx
  rw [← countPositive_eq_support]
  exact hcount x hx

end SpectralCounting
