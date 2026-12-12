import FiniteSwap.CountChain

/-!
# Binomial equilibrium and the exact count Poisson quadratic form

The expectation is the actual finite sum with binomial weights.  Bernoulli
convolution, positivity, normalization, detailed balance, Stein identities,
the variance, and the harmonic-potential quadratic form are proved below.
The identification with a time-integrated covariance is a separate theorem.

Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators

def binomialWeight (N : ℕ) (c : ℝ) (k : ℕ) : ℝ :=
  (N.choose k : ℝ) * c ^ k * (1 - c) ^ (N - k)

def binomialExpectation (N : ℕ) (c : ℝ) (f : ℕ → ℝ) : ℝ :=
  ∑ k ∈ Finset.range (N + 1), binomialWeight N c k * f k

theorem binomialWeight_nonneg (N k : ℕ) (c : ℝ)
    (hc : 0 ≤ c) (hc1 : c ≤ 1) : 0 ≤ binomialWeight N c k := by
  unfold binomialWeight
  exact mul_nonneg (mul_nonneg (by positivity) (pow_nonneg hc _))
    (pow_nonneg (sub_nonneg.mpr hc1) _)

theorem binomialWeight_pos (N k : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (hk : k ≤ N) : 0 < binomialWeight N c k := by
  unfold binomialWeight
  exact mul_pos (mul_pos (by exact_mod_cast Nat.choose_pos hk) (pow_pos hc _))
    (pow_pos (sub_pos.mpr hc1) _)

theorem binomialWeight_sum (N : ℕ) (c : ℝ) :
    (∑ k ∈ Finset.range (N + 1), binomialWeight N c k) = 1 := by
  calc
    _ = ∑ k ∈ Finset.range (N + 1),
        c ^ k * (1 - c) ^ (N - k) * (N.choose k : ℝ) := by
      apply Finset.sum_congr rfl
      intro k hk
      unfold binomialWeight
      ring
    _ = (c + (1 - c)) ^ N := (add_pow c (1 - c) N).symm
    _ = 1 := by simp

theorem binomialExpectation_zero (c : ℝ) (f : ℕ → ℝ) :
    binomialExpectation 0 c f = f 0 := by
  simp [binomialExpectation, binomialWeight]

theorem binomialExpectation_const (N : ℕ) (c a : ℝ) :
    binomialExpectation N c (fun _ => a) = a := by
  unfold binomialExpectation
  rw [← Finset.sum_mul, binomialWeight_sum]
  ring

theorem binomialExpectation_add (N : ℕ) (c : ℝ) (f g : ℕ → ℝ) :
    binomialExpectation N c (fun k => f k + g k) =
      binomialExpectation N c f + binomialExpectation N c g := by
  simp [binomialExpectation, mul_add, Finset.sum_add_distrib]

theorem binomialExpectation_sub (N : ℕ) (c : ℝ) (f g : ℕ → ℝ) :
    binomialExpectation N c (fun k => f k - g k) =
      binomialExpectation N c f - binomialExpectation N c g := by
  simp [binomialExpectation, mul_sub, Finset.sum_sub_distrib]

theorem binomialExpectation_mul_const (N : ℕ) (c a : ℝ) (f : ℕ → ℝ) :
    binomialExpectation N c (fun k => a * f k) =
      a * binomialExpectation N c f := by
  unfold binomialExpectation
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro k hk
  ring

theorem binomialExpectation_congr (N : ℕ) (c : ℝ) (f g : ℕ → ℝ)
    (hfg : ∀ k, k ≤ N → f k = g k) :
    binomialExpectation N c f = binomialExpectation N c g := by
  apply Finset.sum_congr rfl
  intro k hk
  rw [hfg k (by simpa only [Finset.mem_range, Nat.lt_succ_iff] using hk)]

theorem binomialExpectation_nonneg (N : ℕ) (c : ℝ) (f : ℕ → ℝ)
    (hc : 0 ≤ c) (hc1 : c ≤ 1) (hf : ∀ k, k ≤ N → 0 ≤ f k) :
    0 ≤ binomialExpectation N c f := by
  apply Finset.sum_nonneg
  intro k hk
  exact mul_nonneg (binomialWeight_nonneg N k c hc hc1)
    (hf k (by simpa only [Finset.mem_range, Nat.lt_succ_iff] using hk))

/-- Bernoulli convolution is proved from the explicit binomial sum. -/
theorem binomialExpectation_succ (N : ℕ) (c : ℝ) (f : ℕ → ℝ) :
    binomialExpectation (N + 1) c f =
      (1 - c) * binomialExpectation N c f +
        c * binomialExpectation N c (fun k => f (k + 1)) := by
  unfold binomialExpectation binomialWeight
  calc
    _ = ∑ k ∈ Finset.range (N + 2),
        ((N + 1).choose k : ℝ) * (c ^ k * (1 - c) ^ (N + 1 - k) * f k) := by
      apply Finset.sum_congr rfl
      intro k hk
      ring
    _ = (∑ k ∈ Finset.range (N + 1),
        (N.choose k : ℝ) * (c ^ k * (1 - c) ^ (N + 1 - k) * f k)) +
        ∑ k ∈ Finset.range (N + 1),
        (N.choose k : ℝ) * (c ^ (k + 1) * (1 - c) ^ (N - k) * f (k + 1)) := by
      exact Finset.sum_choose_succ_mul
        (fun i j => c ^ i * (1 - c) ^ j * f i) N
    _ = _ := by
      rw [Finset.mul_sum, Finset.mul_sum]
      congr 1
      · apply Finset.sum_congr rfl
        intro k hk
        have hle : k ≤ N := by simpa only [Finset.mem_range, Nat.lt_succ_iff] using hk
        have hsub : N + 1 - k = (N - k) + 1 := by omega
        rw [hsub, pow_succ]
        ring
      · apply Finset.sum_congr rfl
        intro k hk
        rw [pow_succ]
        ring

theorem binomial_zero_mass (N : ℕ) (c : ℝ) :
    binomialExpectation N c (fun k => if k = 0 then 1 else 0) = (1 - c) ^ N := by
  simp [binomialExpectation, binomialWeight, mul_ite]

theorem binomial_positive_mass (N : ℕ) (c : ℝ) :
    binomialExpectation N c (fun k => if k = 0 then 0 else 1) = 1 - (1 - c) ^ N := by
  have hfun : (fun k : ℕ => if k = 0 then (0 : ℝ) else 1) =
      (fun k => 1 - (if k = 0 then (1 : ℝ) else 0)) := by
    funext k
    by_cases hk : k = 0 <;> simp [hk]
  rw [hfun, binomialExpectation_sub, binomialExpectation_const, binomial_zero_mass]

/-- The first-moment Stein identity holds for every test function. -/
theorem binomial_first_moment_stein (N : ℕ) (c : ℝ) (f : ℕ → ℝ) :
    binomialExpectation (N + 1) c (fun k => (k : ℝ) * f k) =
      ((N + 1 : ℕ) : ℝ) * c * binomialExpectation N c (fun k => f (k + 1)) := by
  induction N generalizing f with
  | zero =>
      rw [binomialExpectation_succ]
      simp [binomialExpectation_zero]
  | succ N ih =>
      have hfun : (fun k : ℕ => ((k + 1 : ℕ) : ℝ) * f (k + 1)) =
          (fun k : ℕ => (k : ℝ) * f (k + 1) + f (k + 1)) := by
        funext k
        push_cast
        ring
      have hshift : binomialExpectation (N + 1) c
          (fun k => ((k + 1 : ℕ) : ℝ) * f (k + 1)) =
          ((N + 1 : ℕ) : ℝ) * c *
            binomialExpectation N c (fun k => f (k + 1 + 1)) +
            binomialExpectation (N + 1) c (fun k => f (k + 1)) := by
        rw [hfun, binomialExpectation_add, ih (fun k => f (k + 1))]
      rw [binomialExpectation_succ, ih f, hshift]
      rw [binomialExpectation_succ N c (fun k => f (k + 1))]
      push_cast
      ring

theorem binomial_count_mean (N : ℕ) (c : ℝ) :
    binomialExpectation N c (fun k => (k : ℝ)) = (N : ℝ) * c := by
  cases N with
  | zero => simp [binomialExpectation_zero]
  | succ N =>
      simpa only [mul_one, binomialExpectation_const] using
        binomial_first_moment_stein N c (fun _ => 1)

/-- The centered Stein identity for the actual binomial equilibrium law. -/
theorem binomial_centered_stein (N : ℕ) (c : ℝ) (f : ℕ → ℝ) :
    binomialExpectation (N + 1) c
      (fun k => ((k : ℝ) - ((N + 1 : ℕ) : ℝ) * c) * f k) =
      ((N + 1 : ℕ) : ℝ) * c * (1 - c) *
        binomialExpectation N c (fun k => f (k + 1) - f k) := by
  have hfun : (fun k : ℕ => ((k : ℝ) - ((N + 1 : ℕ) : ℝ) * c) * f k) =
      (fun k : ℕ => (k : ℝ) * f k - (((N + 1 : ℕ) : ℝ) * c) * f k) := by
    funext k
    ring
  rw [hfun, binomialExpectation_sub, binomialExpectation_mul_const]
  rw [binomial_first_moment_stein, binomialExpectation_succ N c f]
  rw [binomialExpectation_sub]
  ring

theorem binomial_count_centered (N : ℕ) (c : ℝ) :
    binomialExpectation N c (fun k => (k : ℝ) - (N : ℝ) * c) = 0 := by
  rw [binomialExpectation_sub, binomial_count_mean, binomialExpectation_const]
  ring

theorem binomial_count_variance (N : ℕ) (c : ℝ) :
    binomialExpectation N c (fun k => ((k : ℝ) - (N : ℝ) * c) ^ 2) =
      (N : ℝ) * c * (1 - c) := by
  cases N with
  | zero => simp [binomialExpectation_zero]
  | succ N =>
      have h := binomial_centered_stein N c
        (fun k => (k : ℝ) - ((N + 1 : ℕ) : ℝ) * c)
      have hfun : (fun k : ℕ =>
          (((k + 1 : ℕ) : ℝ) - ((N + 1 : ℕ) : ℝ) * c) -
            ((k : ℝ) - ((N + 1 : ℕ) : ℝ) * c)) = (fun _ => (1 : ℝ)) := by
        funext k
        push_cast
        ring
      rw [hfun, binomialExpectation_const, mul_one] at h
      simpa only [pow_two] using h

theorem binomial_reciprocal_moment (N : ℕ) (c : ℝ) :
    ((N + 1 : ℕ) : ℝ) * c *
      binomialExpectation N c (fun k => 1 / ((k : ℝ) + 1)) =
      1 - (1 - c) ^ (N + 1) := by
  have h := binomial_first_moment_stein N c (fun k => 1 / (k : ℝ))
  have hfun : (fun k : ℕ => (k : ℝ) * (1 / (k : ℝ))) =
      (fun k => if k = 0 then 0 else 1) := by
    funext k
    by_cases hk : k = 0
    · simp [hk]
    · have hkr : (k : ℝ) ≠ 0 := by exact_mod_cast hk
      simp [hk, hkr]
  rw [hfun, binomial_positive_mass] at h
  simpa only [Nat.cast_add, Nat.cast_one] using h.symm

/-- The exact equilibrium quadratic form of the known count Poisson solution. -/
theorem binomial_harmonic_poisson_quadratic (N : ℕ) (c : ℝ) :
    binomialExpectation N c
      (fun k => ((k : ℝ) - (N : ℝ) * c) * harmonicPotential N k) =
      (N : ℝ) * (1 - c) * (1 - (1 - c) ^ N) := by
  cases N with
  | zero => simp [binomialExpectation_zero]
  | succ N =>
      rw [binomial_centered_stein]
      simp_rw [harmonicPotential_forward]
      have hfun : (fun k : ℕ => ((N + 1 : ℕ) : ℝ) / ((k : ℝ) + 1)) =
          (fun k : ℕ => ((N + 1 : ℕ) : ℝ) * (1 / ((k : ℝ) + 1))) := by
        funext k
        ring
      rw [hfun, binomialExpectation_mul_const]
      calc
        _ = ((N + 1 : ℕ) : ℝ) * (1 - c) *
            (((N + 1 : ℕ) : ℝ) * c *
              binomialExpectation N c (fun k => 1 / ((k : ℝ) + 1))) := by ring
        _ = _ := by rw [binomial_reciprocal_moment]

/-- The normalized Poisson quadratic form equals the rapid-swap expression.
This theorem does not define or assume a time-integrated autocorrelation. -/
theorem binomial_normalized_poisson_quadratic (N : ℕ) (c : ℝ)
    (hN : 0 < N) (hc : c ≠ 0) (hq : 1 - c ≠ 0) :
    binomialExpectation N c
      (fun k => ((k : ℝ) - (N : ℝ) * c) * harmonicPotential N k) /
        ((N : ℝ) * c * (1 - c)) = rapidSwapGeometric N c := by
  rw [binomial_harmonic_poisson_quadratic, rapidSwapGeometric_closed N c hc]
  have hNr : (N : ℝ) ≠ 0 := by exact_mod_cast (Nat.ne_of_gt hN)
  field_simp [hNr, hc, hq]

/-- Detailed balance for the actual count birth and death rates. -/
theorem binomial_count_detailed_balance (N k : ℕ) (c : ℝ) (hk : k < N) :
    binomialWeight N c k * countBirth N c k =
      binomialWeight N c (k + 1) * countDeath N c (k + 1) := by
  have hchoose : (N.choose (k + 1) : ℝ) * ((k : ℝ) + 1) =
      (N.choose k : ℝ) * ((N - k : ℕ) : ℝ) := by
    exact_mod_cast Nat.choose_succ_right_eq N k
  rw [Nat.cast_sub (Nat.le_of_lt hk)] at hchoose
  have hsub : N - k = (N - (k + 1)) + 1 := by omega
  unfold binomialWeight countBirth countDeath
  rw [hsub, pow_succ, pow_succ]
  push_cast
  calc
    _ = ((N.choose k : ℝ) * ((N : ℝ) - (k : ℝ))) *
        (c ^ k * (1 - c) ^ (N - (k + 1)) * (1 - c) * c * ((k : ℝ) + 1) /
          (N : ℝ)) := by ring
    _ = _ := by rw [← hchoose]; ring

/-- The explicitly weighted binomial law is stationary for the count generator. -/
theorem binomial_count_stationary (N : ℕ) (c : ℝ) (u : ℕ → ℝ) :
    binomialExpectation N c (countGenerator N c u) = 0 := by
  have hsum : binomialExpectation N c (countGenerator N c u) =
      (∑ k ∈ Finset.range (N + 1),
        (binomialWeight N c k * countBirth N c k) * (u (k + 1) - u k)) +
      (∑ k ∈ Finset.range (N + 1),
        (binomialWeight N c k * countDeath N c k) * (u (k - 1) - u k)) := by
    unfold binomialExpectation countGenerator
    simp only [mul_add, ← mul_assoc, Finset.sum_add_distrib]
  rw [hsum, Finset.sum_range_succ, Finset.sum_range_succ']
  simp only [countBirth_upper, countDeath_zero, Nat.zero_sub,
    Nat.add_sub_cancel, mul_zero, zero_mul, add_zero]
  rw [← Finset.sum_add_distrib]
  apply Finset.sum_eq_zero
  intro k hk
  rw [← binomial_count_detailed_balance N k c (Finset.mem_range.mp hk)]
  ring

/-- The physical count variance is strictly positive, so normalization is valid. -/
theorem binomial_count_variance_pos (N : ℕ) (c : ℝ)
    (hN : 0 < N) (hc : 0 < c) (hc1 : c < 1) :
    0 < binomialExpectation N c (fun k => ((k : ℝ) - (N : ℝ) * c) ^ 2) := by
  rw [binomial_count_variance]
  exact mul_pos (mul_pos (by exact_mod_cast hN) hc) (sub_pos.mpr hc1)

/-- Full finite equilibrium Poisson algebra: the actual generator equation and
the actual variance-normalized binomial quadratic form, for all positive sizes. -/
theorem binomial_count_poisson_certificate (N : ℕ) (c : ℝ)
    (hN : 0 < N) (hc : 0 < c) (hc1 : c < 1) :
    (∀ k : Fin (N + 1),
      finiteCountGenerator N c (fun j => harmonicPotential N j.val) k =
        (N : ℝ) * c - (k.val : ℝ)) ∧
    (binomialExpectation N c
      (fun k => ((k : ℝ) - (N : ℝ) * c) * harmonicPotential N k) /
        binomialExpectation N c (fun k => ((k : ℝ) - (N : ℝ) * c) ^ 2) =
      rapidSwapGeometric N c) := by
  constructor
  · intro k
    exact finite_count_poisson N c hN k
  · rw [binomial_count_variance]
    exact binomial_normalized_poisson_quadratic N c hN
      (ne_of_gt hc) (ne_of_gt (sub_pos.mpr hc1))

end FiniteSwap
