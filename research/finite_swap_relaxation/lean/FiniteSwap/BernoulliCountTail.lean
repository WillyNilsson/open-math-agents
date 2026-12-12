import FiniteSwap.BernoulliConfiguration

/-!
# A count-tail bound under the actual finite Bernoulli product law

The expectation is the recursively defined `configurationExpectation`.
The probability estimate below is derived by adjoining independent bits;
no probability estimate or independence identity is supplied as a hypothesis.

Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators

/-- Number of occupied bits; its definition is independent of every dynamic generator. -/
def bernoulliOccupiedCount {N : ℕ} (eta : BinaryConfiguration N) : ℕ :=
  ∑ i, if eta i then 1 else 0

theorem bernoulli_probability_count_cons (N : ℕ) (b : Bool)
    (eta : BinaryConfiguration N) :
    bernoulliOccupiedCount (Fin.cons b eta) =
      bernoulliOccupiedCount eta + (if b then 1 else 0) := by
  unfold bernoulliOccupiedCount
  rw [Fin.sum_univ_succ]
  simp only [Fin.cons_zero, Fin.cons_succ]
  exact Nat.add_comm _ _

theorem bernoulli_probability_expectation_mono (N : ℕ) (c : ℝ)
    (hc : 0 ≤ c) (hc1 : c ≤ 1) :
    ∀ (f g : BinaryConfiguration N → ℝ), (∀ eta, f eta ≤ g eta) →
      configurationExpectation N c f ≤ configurationExpectation N c g := by
  induction N with
  | zero => intro f g hfg; exact hfg Fin.elim0
  | succ N ih =>
      intro f g hfg
      simp only [configurationExpectation]
      exact add_le_add
        (mul_le_mul_of_nonneg_left
          (ih _ _ (fun eta => hfg (Fin.cons false eta))) (sub_nonneg.mpr hc1))
        (mul_le_mul_of_nonneg_left
          (ih _ _ (fun eta => hfg (Fin.cons true eta))) hc)

/-- Indicator of at least `k` occupied sites in the actual finite product space. -/
def bernoulliCountTailIndicator {N : ℕ} (k : ℕ)
    (eta : BinaryConfiguration N) : ℝ :=
  if k ≤ bernoulliOccupiedCount eta then 1 else 0

theorem bernoulli_probability_count_tail_recursion (N k : ℕ) (c : ℝ) :
    configurationExpectation (N + 1) c (bernoulliCountTailIndicator (k + 1)) =
      (1 - c) * configurationExpectation N c (bernoulliCountTailIndicator (k + 1)) +
        c * configurationExpectation N c (bernoulliCountTailIndicator k) := by
  unfold bernoulliCountTailIndicator
  simp only [configurationExpectation]
  simp_rw [bernoulli_probability_count_cons]
  simp

/-- The occupied-subset union bound, proved directly under the actual
finite Bernoulli law. This remains valid when `k > N`. -/
theorem bernoulli_probability_count_tail_le (N k : ℕ) (c : ℝ)
    (hc : 0 ≤ c) (hc1 : c ≤ 1) :
    configurationExpectation N c (bernoulliCountTailIndicator k) ≤
      (N.choose k : ℝ) * c ^ k := by
  induction N generalizing k with
  | zero =>
      cases k <;>
        simp [configurationExpectation, bernoulliCountTailIndicator,
          bernoulliOccupiedCount]
  | succ N ih =>
      cases k with
      | zero =>
          unfold bernoulliCountTailIndicator
          simp [configuration_expectation_const]
      | succ k =>
          rw [bernoulli_probability_count_tail_recursion]
          have hnon : 0 ≤ (N.choose (k + 1) : ℝ) * c ^ (k + 1) :=
            mul_nonneg (Nat.cast_nonneg _) (pow_nonneg hc _)
          have hdrop :
              (1 - c) * ((N.choose (k + 1) : ℝ) * c ^ (k + 1)) ≤
                (N.choose (k + 1) : ℝ) * c ^ (k + 1) := by
            nlinarith [mul_nonneg hc hnon]
          calc
            _ ≤ (1 - c) * ((N.choose (k + 1) : ℝ) * c ^ (k + 1)) +
                c * ((N.choose k : ℝ) * c ^ k) :=
              add_le_add (mul_le_mul_of_nonneg_left (ih (k + 1)) (sub_nonneg.mpr hc1))
                (mul_le_mul_of_nonneg_left (ih k) hc)
            _ ≤ (N.choose (k + 1) : ℝ) * c ^ (k + 1) +
                c * ((N.choose k : ℝ) * c ^ k) := add_le_add hdrop le_rfl
            _ = ((N + 1).choose (k + 1) : ℝ) * c ^ (k + 1) := by
              rw [Nat.choose_succ_succ']
              push_cast
              ring

/-- Occupied coordinates, used to push a product sample into an integer window. -/
def bernoulliOccupiedCoordinates {N : ℕ}
    (eta : BinaryConfiguration N) : Finset (Fin N) :=
  Finset.univ.filter (fun i => eta i = true)

theorem bernoulli_probability_occupied_card {N : ℕ} (eta : BinaryConfiguration N) :
    (bernoulliOccupiedCoordinates eta).card = bernoulliOccupiedCount eta := by
  simp [bernoulliOccupiedCoordinates, bernoulliOccupiedCount]

end FiniteSwap
