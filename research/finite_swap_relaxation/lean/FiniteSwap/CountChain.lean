import Mathlib

/-!
# Exact finite count-chain and killed-walk Poisson identities

The definitions below use the rates and clock convention of the research
package.  The principal theorem is `finite_count_poisson`: it evaluates the
actual finite-state birth--death generator on the harmonic-number potential,
including both boundary states, for every positive natural size.

The killed-walk theorem likewise evaluates a defined operator on its explicit
quadratic lifetime profile.  These statements do not assume an IAT formula,
an eigenvalue estimate, or the desired Poisson equation as a hypothesis.

Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators

def countBirth (N : ℕ) (c : ℝ) (k : ℕ) : ℝ :=
  c * ((N : ℝ) - (k : ℝ)) * ((k : ℝ) + 1) / (N : ℝ)

def countDeath (N : ℕ) (c : ℝ) (k : ℕ) : ℝ :=
  (1 - c) * (k : ℝ) ^ 2 / (N : ℝ)

/-- The extended formula is independent of values outside `0,...,N`, because
the corresponding boundary rates vanish. -/
def countGenerator (N : ℕ) (c : ℝ) (u : ℕ → ℝ) (k : ℕ) : ℝ :=
  countBirth N c k * (u (k + 1) - u k) +
  countDeath N c k * (u (k - 1) - u k)

/-- The same generator defined directly on its finite state space. -/
def finiteCountGenerator (N : ℕ) (c : ℝ)
    (u : Fin (N + 1) → ℝ) (k : Fin (N + 1)) : ℝ :=
  (if h : k.val < N then
    countBirth N c k.val * (u ⟨k.val + 1, by omega⟩ - u k)
   else 0) +
  (if h : 0 < k.val then
    countDeath N c k.val * (u ⟨k.val - 1, by omega⟩ - u k)
   else 0)

def harmonicPotential (N k : ℕ) : ℝ :=
  (N : ℝ) * ∑ j ∈ Finset.range k, 1 / ((j : ℝ) + 1)

theorem countBirth_upper (N : ℕ) (c : ℝ) : countBirth N c N = 0 := by
  simp [countBirth]

theorem countDeath_zero (N : ℕ) (c : ℝ) : countDeath N c 0 = 0 := by
  simp [countDeath]

theorem countBirth_nonneg (N k : ℕ) (c : ℝ)
    (hc : 0 ≤ c) (hk : k ≤ N) : 0 ≤ countBirth N c k := by
  unfold countBirth
  have hcast : (k : ℝ) ≤ (N : ℝ) := by exact_mod_cast hk
  apply div_nonneg
  · exact mul_nonneg (mul_nonneg hc (sub_nonneg.mpr hcast)) (by positivity)
  · positivity

theorem countDeath_nonneg (N k : ℕ) (c : ℝ)
    (hc : c ≤ 1) : 0 ≤ countDeath N c k := by
  unfold countDeath
  exact div_nonneg (mul_nonneg (sub_nonneg.mpr hc) (sq_nonneg _)) (by positivity)

theorem finiteCountGenerator_lift (N : ℕ) (c : ℝ)
    (u : ℕ → ℝ) (k : Fin (N + 1)) :
    finiteCountGenerator N c (fun j => u j.val) k =
      countGenerator N c u k.val := by
  have hk : k.val ≤ N := by omega
  unfold finiteCountGenerator countGenerator
  apply congrArg₂ (fun x y : ℝ => x + y)
  · by_cases h : k.val < N
    · simp [h]
    · have heq : k.val = N := by omega
      simp [h, heq, countBirth]
  · by_cases h : 0 < k.val
    · simp [h]
    · have heq : k.val = 0 := by omega
      simp [h, heq, countDeath]

theorem harmonicPotential_forward (N k : ℕ) :
    harmonicPotential N (k + 1) - harmonicPotential N k =
      (N : ℝ) / ((k : ℝ) + 1) := by
  unfold harmonicPotential
  rw [Finset.sum_range_succ]
  ring

theorem harmonicPotential_backward (N k : ℕ) :
    harmonicPotential N k - harmonicPotential N (k + 1) =
      -(N : ℝ) / ((k : ℝ) + 1) := by
  simpa only [neg_sub, neg_div] using
    congrArg (fun x : ℝ => -x) (harmonicPotential_forward N k)

theorem countGenerator_sub_const (N k : ℕ) (c a : ℝ) (u : ℕ → ℝ) :
    countGenerator N c (fun j => u j - a) k = countGenerator N c u k := by
  unfold countGenerator
  ring

/-- The complete Poisson identity on every allowed natural state. -/
theorem count_poisson_identity (N k : ℕ) (c : ℝ)
    (hN : 0 < N) (hk : k ≤ N) :
    countGenerator N c (harmonicPotential N) k =
      (N : ℝ) * c - (k : ℝ) := by
  have hNr : (N : ℝ) ≠ 0 := by exact_mod_cast (Nat.ne_of_gt hN)
  cases k with
  | zero =>
      simp only [countGenerator, Nat.zero_add, Nat.zero_sub,
        countDeath_zero, zero_mul, add_zero, Nat.cast_zero, sub_zero]
      rw [show harmonicPotential N 1 - harmonicPotential N 0 = (N : ℝ) by
        simpa using harmonicPotential_forward N 0]
      unfold countBirth
      simp only [Nat.cast_zero, sub_zero, zero_add, mul_one]
      field_simp [hNr]
      <;> ring
  | succ k =>
      simp only [countGenerator, Nat.succ_eq_add_one, Nat.add_sub_cancel]
      rw [harmonicPotential_forward N (k + 1), harmonicPotential_backward N k]
      unfold countBirth countDeath
      push_cast
      have hk1 : (k : ℝ) + 1 ≠ 0 := by positivity
      have hk2 : (k : ℝ) + 1 + 1 ≠ 0 := by positivity
      field_simp [hNr, hk1, hk2]
      <;> ring

/-- The actual finite-state count generator, including states zero and N. -/
theorem finite_count_poisson (N : ℕ) (c : ℝ) (hN : 0 < N)
    (k : Fin (N + 1)) :
    finiteCountGenerator N c (fun j => harmonicPotential N j.val) k =
      (N : ℝ) * c - (k.val : ℝ) := by
  rw [finiteCountGenerator_lift]
  exact count_poisson_identity N k.val c hN (by omega)

/-- Any constant centering has the same generator image. -/
theorem centered_count_poisson (N k : ℕ) (c a : ℝ)
    (hN : 0 < N) (hk : k ≤ N) :
    countGenerator N c (fun j => harmonicPotential N j - a) k =
      (N : ℝ) * c - (k : ℝ) := by
  rw [countGenerator_sub_const]
  exact count_poisson_identity N k c hN hk

/-- This is the finite geometric expression occurring in the IAT formula.
The identification with an integrated autocorrelation is not assumed here. -/
def rapidSwapGeometric (N : ℕ) (c : ℝ) : ℝ :=
  ∑ j ∈ Finset.range N, (1 - c) ^ j

theorem rapidSwapGeometric_telescope (N : ℕ) (c : ℝ) :
    c * rapidSwapGeometric N c = 1 - (1 - c) ^ N := by
  induction N with
  | zero => simp [rapidSwapGeometric]
  | succ N ih =>
      simp only [rapidSwapGeometric, Finset.sum_range_succ] at *
      rw [mul_add, ih, pow_succ]
      ring

theorem rapidSwapGeometric_closed (N : ℕ) (c : ℝ) (hc : c ≠ 0) :
    rapidSwapGeometric N c = (1 - (1 - c) ^ N) / c := by
  apply (eq_div_iff hc).mpr
  simpa [mul_comm] using rapidSwapGeometric_telescope N c

/-! ## The one-particle killed walk in the fixed-size dilute limit

The index is zero based: `j=0` is the reservoir site. The profile equals
`N + j*(2*N-j-1)/(2*epsilon)`, the same as the one-based formula in the note.
-/

def killedLifetime (N : ℕ) (epsilon : ℝ) (j : ℕ) : ℝ :=
  (N : ℝ) + (j : ℝ) * (2 * (N : ℝ) - (j : ℝ) - 1) / (2 * epsilon)

/-- Minus the rate-epsilon reflected walk generator, with killing rate one
at the left endpoint. -/
def killedWalkOperator (N : ℕ) (epsilon : ℝ) (u : ℕ → ℝ) (j : ℕ) : ℝ :=
  (if j = 0 then u j else epsilon * (u j - u (j - 1))) +
  (if j + 1 < N then epsilon * (u j - u (j + 1)) else 0)

theorem killedLifetime_forward (N j : ℕ) (epsilon : ℝ) (he : epsilon ≠ 0) :
    killedLifetime N epsilon (j + 1) - killedLifetime N epsilon j =
      ((N : ℝ) - (j : ℝ) - 1) / epsilon := by
  unfold killedLifetime
  push_cast
  field_simp [he]
  <;> ring

/-- Every state, including both endpoints and the one-site chain, satisfies
the unit-forcing lifetime Poisson equation. -/
theorem killedWalk_poisson (N j : ℕ) (epsilon : ℝ)
    (hN : 0 < N) (hj : j < N) (he : epsilon ≠ 0) :
    killedWalkOperator N epsilon (killedLifetime N epsilon) j = 1 := by
  cases j with
  | zero =>
      unfold killedWalkOperator
      simp only [Nat.zero_add, ite_true]
      by_cases h : 1 < N
      · rw [if_pos h]
        have hf := killedLifetime_forward N 0 epsilon he
        have hz : killedLifetime N epsilon 0 = (N : ℝ) := by
          simp [killedLifetime]
        rw [hz] at hf ⊢
        have hd : (N : ℝ) - killedLifetime N epsilon 1 =
            -((N : ℝ) - 1) / epsilon := by
          simpa only [Nat.zero_add, Nat.cast_zero, sub_zero, neg_sub, neg_div] using
            congrArg (fun x : ℝ => -x) hf
        rw [hd]
        simp only [ite_true]
        field_simp [he]
        <;> ring
      · have hn : N = 1 := by omega
        subst N
        simp [killedLifetime]
  | succ j =>
      unfold killedWalkOperator
      simp only [Nat.succ_ne_zero, ite_false, Nat.succ_eq_add_one,
        Nat.add_sub_cancel]
      rw [killedLifetime_forward N j epsilon he]
      by_cases h : j + 1 + 1 < N
      · rw [if_pos h]
        have hf := killedLifetime_forward N (j + 1) epsilon he
        have hd : killedLifetime N epsilon (j + 1) -
            killedLifetime N epsilon (j + 1 + 1) =
              -((N : ℝ) - ((j + 1 : ℕ) : ℝ) - 1) / epsilon := by
          simpa only [neg_sub, neg_div] using congrArg (fun x : ℝ => -x) hf
        rw [hd]
        push_cast
        field_simp [he]
        <;> ring
      · rw [if_neg h]
        have hn : N = j + 1 + 1 := by omega
        subst N
        push_cast
        field_simp [he]
        <;> ring

theorem real_sum_range_id (N : ℕ) :
    (∑ j ∈ Finset.range N, (j : ℝ)) = (N : ℝ) * ((N : ℝ) - 1) / 2 := by
  induction N with
  | zero => simp
  | succ N ih =>
      rw [Finset.sum_range_succ, ih]
      push_cast
      ring

theorem real_sum_range_sq (N : ℕ) :
    (∑ j ∈ Finset.range N, (j : ℝ) ^ 2) =
      (N : ℝ) * ((N : ℝ) - 1) * (2 * (N : ℝ) - 1) / 6 := by
  induction N with
  | zero => simp
  | succ N ih =>
      rw [Finset.sum_range_succ, ih]
      push_cast
      ring

/-- Exact uniform starting-site mean of the killed-walk Poisson profile. -/
theorem killedLifetime_mean (N : ℕ) (epsilon : ℝ)
    (hN : 0 < N) (he : epsilon ≠ 0) :
    (∑ j ∈ Finset.range N, killedLifetime N epsilon j) / (N : ℝ) =
      (N : ℝ) + ((N : ℝ) - 1) * (2 * (N : ℝ) - 1) / (6 * epsilon) := by
  have hNr : (N : ℝ) ≠ 0 := by exact_mod_cast (Nat.ne_of_gt hN)
  have hterm : ∀ j : ℕ, killedLifetime N epsilon j =
      (N : ℝ) + (2 * (N : ℝ) - 1) / (2 * epsilon) * (j : ℝ) -
        (1 / (2 * epsilon)) * (j : ℝ) ^ 2 := by
    intro j
    unfold killedLifetime
    ring
  simp_rw [hterm]
  rw [Finset.sum_sub_distrib, Finset.sum_add_distrib]
  rw [← Finset.mul_sum, ← Finset.mul_sum]
  rw [real_sum_range_id, real_sum_range_sq]
  simp only [Finset.sum_const, Finset.card_range, nsmul_eq_mul]
  field_simp [hNr, he]
  <;> ring

end FiniteSwap
