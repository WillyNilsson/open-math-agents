/-
Copyright 2026 Willy Nilsson. Original code: Apache-2.0.
Project direction: Willy Nilsson. Mathematics and formalization: ChatGPT.
-/

import FiniteSpectrum

noncomputable section
open Real Set MeasureTheory
open scoped BigOperators
namespace SpectralCounting
variable {ι : Type*} [Fintype ι]

/-- Finite exponential Markov bound on the actual inclusive energy count. -/
theorem countAtMost_le_partition (E : ι → ℝ) {a : ℝ} (ha : 0 ≤ a) (x : ℝ) :
    countAtMost E x ≤ exp (a * x) * ∑ i, exp (-a * E i) := by
  have hsum : countAtMost E x * exp (-a * x) ≤ ∑ i, exp (-a * E i) := by
    unfold countAtMost
    rw [Finset.sum_mul]
    apply Finset.sum_le_sum
    intro i hi
    by_cases h : E i ≤ x
    · simp only [h, ite_true, one_mul]
      apply exp_le_exp.mpr
      nlinarith
    · simp only [h, ite_false, zero_mul]
      exact (exp_pos _).le
  have hm := mul_le_mul_of_nonneg_left hsum (exp_pos (a * x)).le
  have he : exp (a * x) * exp (-a * x) = 1 := by
    rw [← exp_add]
    rw [show a * x + -a * x = 0 by ring, exp_zero]
  calc
    countAtMost E x = exp (a * x) * (countAtMost E x * exp (-a * x)) := by
      rw [mul_left_comm, he, mul_one]
    _ ≤ exp (a * x) * ∑ i, exp (-a * E i) := hm

/-- Entropy determines a pointwise spectral counting envelope. -/
theorem countAtMost_le_renyi [Nonempty ι]
    (p : ι → ℝ) (hp : ∀ i, 0 < p i)
    {a : ℝ} (ha : 0 ≤ a) (ha1 : a ≠ 1) (x : ℝ) :
    countAtMost (spectralEnergy p) x ≤ exp (a * x + (1 - a) * renyiEntropy p a) := by
  have h := countAtMost_le_partition (spectralEnergy p) ha x
  rw [← partition_eq_exp_energy p hp] at h
  have he : (1 - a) * renyiEntropy p a = log (∑ i, (p i) ^ a) := by
    unfold renyiEntropy
    field_simp
  simpa only [exp_add, he, exp_log (partition_pos p hp a)] using h

/-- Converse counting theorem valid for singular finite probability spectra. -/
theorem countPositive_le_renyi
    (p : ι → ℝ) (hp : ∀ i, 0 ≤ p i) (hnorm : ∑ i, p i = 1)
    {a : ℝ} (ha : 0 < a) (ha1 : a ≠ 1) (x : ℝ) :
    countPositive p x ≤ exp (a * x + (1 - a) * renyiEntropy p a) := by
  have : Nonempty {i // 0 < p i} := positive_support_nonempty p hp hnorm
  rw [countPositive_eq_support, ← renyiEntropy_positive_support p hp ha]
  exact countAtMost_le_renyi _ (fun i => i.property) ha.le ha1 x

/-- A concrete admissible index gives a square-root Legendre envelope. -/
lemma exists_index_sqrt_envelope {D x : ℝ} (hD : 0 < D) (hx : 0 ≤ x) :
    ∃ a : ℝ, 0 < a ∧ a ≤ 1 / 2 ∧
      a * x + D / a ≤ 2 * D + 2 * sqrt D * sqrt x := by
  let u := sqrt D
  let v := sqrt x
  have hu : 0 < u := sqrt_pos.mpr hD
  have hv : 0 ≤ v := sqrt_nonneg x
  have hu2 : u ^ 2 = D := sq_sqrt hD.le
  have hv2 : v ^ 2 = x := sq_sqrt hx
  have hd : 0 < 2 * u + v := by positivity
  let a := u / (2 * u + v)
  have ha : 0 < a := div_pos hu hd
  have ha2 : a ≤ 1 / 2 := by
    apply (div_le_iff₀ hd).mpr
    linarith
  have hax : a * x ≤ u * v := by
    dsimp [a]
    rw [div_mul_eq_mul_div]
    apply (div_le_iff₀ hd).mpr
    rw [← hv2]
    nlinarith [mul_nonneg (sq_nonneg u) hv]
  have hDa : D / a = 2 * D + u * v := by
    dsimp [a]
    rw [← hu2]
    field_simp
  refine ⟨a, ha, ha2, ?_⟩
  rw [hDa]
  dsimp [u, v] at hax ⊢
  linarith

/-- A uniform inverse-index entropy law implies square-root spectral counting. -/
theorem sqrt_count_of_uniform_renyi
    (p : ι → ℝ) (hp : ∀ i, 0 ≤ p i) (hnorm : ∑ i, p i = 1)
    {C D : ℝ} (hC : 0 ≤ C) (hD : 0 < D)
    (hentropy : ∀ a : ℝ, 0 < a → a ≤ 1 / 2 → renyiEntropy p a ≤ C + D / a)
    {x : ℝ} (hx : 0 ≤ x) :
    countPositive p x ≤ exp (C + 2 * D + 2 * sqrt D * sqrt x) := by
  obtain ⟨a, ha, ha2, hopt⟩ := exists_index_sqrt_envelope hD hx
  have hfactor : 0 ≤ 1 - a := by linarith
  have hbound : 0 ≤ C + D / a := by positivity
  have hmul := mul_le_mul_of_nonneg_left (hentropy a ha ha2) hfactor
  have hsmall : (1 - a) * (C + D / a) ≤ C + D / a := by
    nlinarith [mul_nonneg ha.le hbound]
  calc
    countPositive p x ≤ exp (a * x + (1 - a) * renyiEntropy p a) :=
      countPositive_le_renyi p hp hnorm ha (by linarith) x
    _ ≤ exp (a * x + (C + D / a)) := by
      apply exp_le_exp.mpr
      linarith
    _ ≤ exp (C + 2 * D + 2 * sqrt D * sqrt x) := by
      apply exp_le_exp.mpr
      linarith

/-- Uniform equivalence for arbitrary families of finite, possibly singular spectra.
The finite index type may depend on the family parameter. -/
theorem uniform_sqrt_counting_iff_inverse_index_entropy
    {κ : Type*} {V : κ → Type*} [∀ k, Fintype (V k)]
    (p : ∀ k, V k → ℝ) (hp : ∀ k i, 0 ≤ p k i)
    (hnorm : ∀ k, ∑ i, p k i = 1) :
    (∃ A B : ℝ, 0 ≤ A ∧ 0 ≤ B ∧ ∀ k x, 0 ≤ x →
      countPositive (p k) x ≤ exp (A + B * sqrt x)) ↔
    (∃ C D : ℝ, 0 ≤ C ∧ 0 < D ∧ ∀ k a, 0 < a → a ≤ 1 / 2 →
      renyiEntropy (p k) a ≤ C + D / a) := by
  constructor
  · rintro ⟨A, B, hA, hB, hcount⟩
    refine ⟨2 * A + 2 * log 2, B ^ 2 + 1, by positivity, by positivity, ?_⟩
    intro k a ha ha2
    have h := finite_spectrum_renyi_sqrt (p k) (hp k) (hnorm k) ha ha2 hA (hcount k)
    have hquot : B ^ 2 / a ≤ (B ^ 2 + 1) / a :=
      div_le_div_of_nonneg_right (by linarith) ha.le
    linarith
  · rintro ⟨C, D, hC, hD, hentropy⟩
    refine ⟨C + 2 * D, 2 * sqrt D, by positivity, by positivity, ?_⟩
    intro k x hx
    exact sqrt_count_of_uniform_renyi (p k) (hp k) (hnorm k) hC hD (hentropy k) hx

end SpectralCounting
