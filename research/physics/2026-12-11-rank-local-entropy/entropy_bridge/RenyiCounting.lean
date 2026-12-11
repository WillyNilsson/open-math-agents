/-
Copyright 2026 Willy Nilsson. Original code: Apache-2.0.
Project direction: Willy Nilsson. Mathematics and formalization: ChatGPT.
-/

import SpectralCounting

noncomputable section
open Real Set MeasureTheory
open scoped BigOperators

namespace SpectralCounting
variable {ι : Type*} [Fintype ι]

/-- The order-a Rényi entropy in natural logarithm units. -/
def renyiEntropy (p : ι → ℝ) (a : ℝ) : ℝ :=
  log (∑ i, (p i) ^ a) / (1 - a)

/-- Entanglement energies of strictly positive weights. -/
def spectralEnergy (p : ι → ℝ) (i : ι) : ℝ := -log (p i)

lemma probability_le_one (p : ι → ℝ) (hp : ∀ i, 0 ≤ p i)
    (hnorm : ∑ i, p i = 1) (i : ι) : p i ≤ 1 := by
  have h := Finset.single_le_sum (fun j (_ : j ∈ Finset.univ) => hp j) (Finset.mem_univ i)
  simpa only [hnorm] using h

lemma spectralEnergy_nonneg (p : ι → ℝ) (hp : ∀ i, 0 < p i)
    (hnorm : ∑ i, p i = 1) : ∀ i, 0 ≤ spectralEnergy p i := by
  intro i
  exact neg_nonneg.mpr (log_nonpos (hp i).le (probability_le_one p (fun j => (hp j).le) hnorm i))

lemma partition_eq_exp_energy (p : ι → ℝ) (hp : ∀ i, 0 < p i) (a : ℝ) :
    (∑ i, (p i) ^ a) = ∑ i, exp (-a * spectralEnergy p i) := by
  apply Finset.sum_congr rfl
  intro i hi
  rw [rpow_def_of_pos (hp i)]
  congr 1
  simp [spectralEnergy]
  ring

lemma partition_pos [Nonempty ι] (p : ι → ℝ) (hp : ∀ i, 0 < p i) (a : ℝ) :
    0 < ∑ i, (p i) ^ a := by
  apply Finset.sum_pos
  · intro i hi
    exact rpow_pos_of_pos (hp i) a
  · exact Finset.univ_nonempty

/-- Exact square-root counting bound before the a <= 1/2 simplification. -/
theorem renyi_le_of_sqrt_count_exact [Nonempty ι]
    (p : ι → ℝ) (hp : ∀ i, 0 < p i) (hnorm : ∑ i, p i = 1)
    {a A B : ℝ} (ha : 0 < a) (ha1 : a < 1)
    (hcount : ∀ x : ℝ, 0 ≤ x →
      countBelow (spectralEnergy p) x ≤ exp (A + B * sqrt x)) :
    renyiEntropy p a ≤ (log 2 + A + B ^ 2 / (2 * a)) / (1 - a) := by
  have hpart : (∑ i, (p i) ^ a) ≤ 2 * exp (A + B ^ 2 / (2 * a)) := by
    rw [partition_eq_exp_energy p hp]
    exact sum_exp_le_of_sqrt_count _ (spectralEnergy_nonneg p hp hnorm) ha hcount
  have hlog := log_le_log (partition_pos p hp a) hpart
  rw [log_mul (by norm_num : (2 : ℝ) ≠ 0) (exp_ne_zero _), log_exp] at hlog
  exact div_le_div_of_nonneg_right (by simpa only [add_assoc] using hlog) (by linarith)

/-- Dimension-independent Rényi bound from a square-root spectral counting bound. -/
theorem renyi_le_of_sqrt_count [Nonempty ι]
    (p : ι → ℝ) (hp : ∀ i, 0 < p i) (hnorm : ∑ i, p i = 1)
    {a A B : ℝ} (ha : 0 < a) (ha2 : a ≤ 1 / 2) (hA : 0 ≤ A)
    (hcount : ∀ x : ℝ, 0 ≤ x →
      countBelow (spectralEnergy p) x ≤ exp (A + B * sqrt x)) :
    renyiEntropy p a ≤ 2 * A + 2 * log 2 + B ^ 2 / a := by
  have hL : 0 ≤ log 2 + A + B ^ 2 / (2 * a) := by positivity
  calc
    renyiEntropy p a ≤ (log 2 + A + B ^ 2 / (2 * a)) / (1 - a) :=
      renyi_le_of_sqrt_count_exact p hp hnorm ha (by linarith) hcount
    _ ≤ (log 2 + A + B ^ 2 / (2 * a)) / (1 / 2) :=
      div_le_div_of_nonneg_left hL (by norm_num) (by linarith)
    _ = 2 * A + 2 * log 2 + B ^ 2 / a := by
      field_simp
      ring

/-- Exact two-thirds counting bound before the a <= 1/2 simplification. -/
theorem renyi_le_of_twoThirds_count_exact [Nonempty ι]
    (p : ι → ℝ) (hp : ∀ i, 0 < p i) (hnorm : ∑ i, p i = 1)
    {a A B : ℝ} (ha : 0 < a) (ha1 : a < 1) (hB : 0 ≤ B)
    (hcount : ∀ x : ℝ, 0 ≤ x →
      countBelow (spectralEnergy p) x ≤ exp (A + B * x ^ (2 / 3 : ℝ))) :
    renyiEntropy p a ≤ (log 2 + A + 16 * B ^ 3 / (27 * a ^ 2)) / (1 - a) := by
  have hpart : (∑ i, (p i) ^ a) ≤ 2 * exp (A + 16 * B ^ 3 / (27 * a ^ 2)) := by
    rw [partition_eq_exp_energy p hp]
    exact sum_exp_le_of_twoThirds_count _ (spectralEnergy_nonneg p hp hnorm) ha hB hcount
  have hlog := log_le_log (partition_pos p hp a) hpart
  rw [log_mul (by norm_num : (2 : ℝ) ≠ 0) (exp_ne_zero _), log_exp] at hlog
  exact div_le_div_of_nonneg_right (by simpa only [add_assoc] using hlog) (by linarith)

/-- Dimension-independent inverse-square Rényi bound from two-thirds counting. -/
theorem renyi_le_of_twoThirds_count [Nonempty ι]
    (p : ι → ℝ) (hp : ∀ i, 0 < p i) (hnorm : ∑ i, p i = 1)
    {a A B : ℝ} (ha : 0 < a) (ha2 : a ≤ 1 / 2) (hA : 0 ≤ A) (hB : 0 ≤ B)
    (hcount : ∀ x : ℝ, 0 ≤ x →
      countBelow (spectralEnergy p) x ≤ exp (A + B * x ^ (2 / 3 : ℝ))) :
    renyiEntropy p a ≤ 2 * A + 2 * log 2 + 32 * B ^ 3 / (27 * a ^ 2) := by
  have hL : 0 ≤ log 2 + A + 16 * B ^ 3 / (27 * a ^ 2) := by positivity
  calc
    renyiEntropy p a ≤ (log 2 + A + 16 * B ^ 3 / (27 * a ^ 2)) / (1 - a) :=
      renyi_le_of_twoThirds_count_exact p hp hnorm ha (by linarith) hB hcount
    _ ≤ (log 2 + A + 16 * B ^ 3 / (27 * a ^ 2)) / (1 / 2) :=
      div_le_div_of_nonneg_left hL (by norm_num) (by linarith)
    _ = 2 * A + 2 * log 2 + 32 * B ^ 3 / (27 * a ^ 2) := by
      field_simp
      ring

/-- Square-root theorem stated with the usual inclusive counting function. -/
theorem renyi_le_of_inclusive_sqrt_count [Nonempty ι]
    (p : ι → ℝ) (hp : ∀ i, 0 < p i) (hnorm : ∑ i, p i = 1)
    {a A B : ℝ} (ha : 0 < a) (ha2 : a ≤ 1 / 2) (hA : 0 ≤ A)
    (hcount : ∀ x : ℝ, 0 ≤ x →
      countAtMost (spectralEnergy p) x ≤ exp (A + B * sqrt x)) :
    renyiEntropy p a ≤ 2 * A + 2 * log 2 + B ^ 2 / a := by
  apply renyi_le_of_sqrt_count p hp hnorm ha ha2 hA
  intro x hx
  exact (countBelow_le_countAtMost _ x).trans (hcount x hx)

/-- Two-thirds theorem stated with the usual inclusive counting function. -/
theorem renyi_le_of_inclusive_twoThirds_count [Nonempty ι]
    (p : ι → ℝ) (hp : ∀ i, 0 < p i) (hnorm : ∑ i, p i = 1)
    {a A B : ℝ} (ha : 0 < a) (ha2 : a ≤ 1 / 2) (hA : 0 ≤ A) (hB : 0 ≤ B)
    (hcount : ∀ x : ℝ, 0 ≤ x →
      countAtMost (spectralEnergy p) x ≤ exp (A + B * x ^ (2 / 3 : ℝ))) :
    renyiEntropy p a ≤ 2 * A + 2 * log 2 + 32 * B ^ 3 / (27 * a ^ 2) := by
  apply renyi_le_of_twoThirds_count p hp hnorm ha ha2 hA hB
  intro x hx
  exact (countBelow_le_countAtMost _ x).trans (hcount x hx)

end SpectralCounting
