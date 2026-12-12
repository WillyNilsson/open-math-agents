import FiniteSwap.ConfigurationReversible

/-!
# Positive product inner product and exact configuration Dirichlet form

These are identities for the actual reservoir/exchange transitions and
the explicit product expectation.  They supply positivity and reversibility
inputs for a subsequent analytic semigroup bridge.

Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators

theorem configuration_expectation_pos (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1) :
    ∀ f : BinaryConfiguration N → ℝ, (∀ eta, 0 ≤ f eta) →
      (∃ eta, 0 < f eta) → 0 < configurationExpectation N c f := by
  induction N with
  | zero =>
      intro f _ hex
      rcases hex with ⟨eta, heta⟩
      have heq : eta = Fin.elim0 := by
        funext i
        exact Fin.elim0 i
      subst eta
      exact heta
  | succ N ih =>
      intro f hf hex
      rcases hex with ⟨eta, heta⟩
      have hfalse := configuration_expectation_nonneg N c hc.le hc1.le
        (fun xi => f (Fin.cons false xi)) (fun xi => hf (Fin.cons false xi))
      have htrue := configuration_expectation_nonneg N c hc.le hc1.le
        (fun xi => f (Fin.cons true xi)) (fun xi => hf (Fin.cons true xi))
      have hcons : Fin.cons (eta 0) (Fin.tail eta) = eta := Fin.cons_self_tail eta
      cases hbit : eta 0 with
      | false =>
          simp only [hbit] at hcons
          have htail : 0 < f (Fin.cons false (Fin.tail eta)) := by
            rw [hcons]
            exact heta
          have hp := ih (fun xi => f (Fin.cons false xi))
            (fun xi => hf (Fin.cons false xi)) ⟨Fin.tail eta, htail⟩
          exact add_pos_of_pos_of_nonneg (mul_pos (sub_pos.mpr hc1) hp)
            (mul_nonneg hc.le htrue)
      | true =>
          simp only [hbit] at hcons
          have htail : 0 < f (Fin.cons true (Fin.tail eta)) := by
            rw [hcons]
            exact heta
          have hp := ih (fun xi => f (Fin.cons true xi))
            (fun xi => hf (Fin.cons true xi)) ⟨Fin.tail eta, htail⟩
          exact add_pos_of_nonneg_of_pos (mul_nonneg (sub_nonneg.mpr hc1.le) hfalse)
            (mul_pos hc hp)

/-- Positive definiteness of the actual product expectation on every
finite configuration space at a nondegenerate density. -/
theorem configuration_expectation_square_eq_zero_iff (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (f : BinaryConfiguration N → ℝ) :
    configurationExpectation N c (fun eta => (f eta) ^ 2) = 0 ↔
      f = fun _ => 0 := by
  constructor
  · intro hz
    by_contra hne
    have hex : ∃ eta, f eta ≠ 0 := by
      by_contra h
      apply hne
      funext eta
      by_contra hvalue
      exact h ⟨eta, hvalue⟩
    have hpos : ∃ eta, 0 < (f eta)^2 := by
      rcases hex with ⟨eta, heta⟩
      exact ⟨eta, sq_pos_of_ne_zero heta⟩
    have hp := configuration_expectation_pos N c hc hc1 (fun eta => (f eta)^2)
      (fun eta => sq_nonneg _) hpos
    linarith
  · intro h
    subst f
    simp [configuration_expectation_const]

/-- The reservoir energy is exactly a conditional Bernoulli variance. -/
theorem configuration_heatBath_dirichlet (N : ℕ) (c : ℝ)
    (f : BinaryConfiguration (N + 1) → ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => f eta * -configurationHeatBath c 0 f eta) =
      c * (1 - c) * configurationExpectation N c
        (fun eta => (f (Fin.cons true eta) - f (Fin.cons false eta))^2) := by
  have hpoint :
      (fun eta : BinaryConfiguration N =>
        (1 - c) * (f (Fin.cons false eta) *
          -configurationHeatBath c 0 f (Fin.cons false eta)) +
        c * (f (Fin.cons true eta) *
          -configurationHeatBath c 0 f (Fin.cons true eta))) =
      (fun eta => c * (1 - c) *
        (f (Fin.cons true eta) - f (Fin.cons false eta))^2) := by
    funext eta
    simp only [configurationHeatBath, configuration_update_head]
    ring
  have h := congrArg (configurationExpectation N c) hpoint
  simpa only [configurationExpectation, configuration_expectation_add,
    configuration_expectation_smul] using h

theorem configuration_adjacent_dirichlet (N : ℕ) (c : ℝ) (i : Fin N)
    (f : BinaryConfiguration (N + 1) → ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => f eta * (f eta - f (configurationSwap eta i.castSucc i.succ))) =
      (1 / 2 : ℝ) * configurationExpectation (N + 1) c
        (fun eta => (f (configurationSwap eta i.castSucc i.succ) - f eta)^2) := by
  have hsquare :
      (fun eta => (f (configurationSwap eta i.castSucc i.succ) - f eta)^2) =
      (fun eta => ((f (configurationSwap eta i.castSucc i.succ))^2 -
        2 * (f eta * f (configurationSwap eta i.castSucc i.succ))) + (f eta)^2) := by
    funext eta
    ring
  have hprod :
      (fun eta => f eta * (f eta - f (configurationSwap eta i.castSucc i.succ))) =
      (fun eta => (f eta)^2 - f eta * f (configurationSwap eta i.castSucc i.succ)) := by
    funext eta
    ring
  rw [hprod, hsquare, configuration_expectation_add,
    configuration_expectation_sub, configuration_expectation_sub,
    configuration_expectation_smul]
  rw [configuration_expectation_adjacent_swap N c i (fun eta => (f eta)^2)]
  ring

/-- Exact Dirichlet form of the actual full-configuration reservoir plus
adjacent swaps, with all constants and clocks retained. -/
theorem configuration_reservoir_dirichlet (N : ℕ) (c epsilon : ℝ)
    (f : BinaryConfiguration (N + 1) → ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => f eta * -configurationReservoirGenerator N c epsilon f eta) =
      c * (1 - c) * configurationExpectation N c
        (fun eta => (f (Fin.cons true eta) - f (Fin.cons false eta))^2) +
      (epsilon / 2) * ∑ i : Fin N, configurationExpectation (N + 1) c
        (fun eta => (f (configurationSwap eta i.castSucc i.succ) - f eta)^2) := by
  have hpoint :
      (fun eta => f eta * -configurationReservoirGenerator N c epsilon f eta) =
      (fun eta => f eta * -configurationHeatBath c 0 f eta +
        ∑ i : Fin N, f eta *
          -(epsilon * (f (configurationSwap eta i.castSucc i.succ) - f eta))) := by
    funext eta
    simp only [configurationReservoirGenerator, neg_add,
      ← Finset.sum_neg_distrib, mul_add, Finset.mul_sum]
  rw [hpoint, configuration_expectation_add, configuration_expectation_sum,
    configuration_heatBath_dirichlet]
  congr 1
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro i _
  calc
    _ = epsilon * configurationExpectation (N + 1) c
        (fun eta => f eta * (f eta - f (configurationSwap eta i.castSucc i.succ))) := by
      rw [← configuration_expectation_smul]
      congr 1
      funext eta
      ring
    _ = _ := by
      rw [configuration_adjacent_dirichlet]
      ring

/-- Positivity is derived from the exact transition energy. -/
theorem configuration_reservoir_energy_nonneg (N : ℕ) (c epsilon : ℝ)
    (hc : 0 ≤ c) (hc1 : c ≤ 1) (he : 0 ≤ epsilon)
    (f : BinaryConfiguration (N + 1) → ℝ) :
    0 ≤ configurationExpectation (N + 1) c
      (fun eta => f eta * -configurationReservoirGenerator N c epsilon f eta) := by
  rw [configuration_reservoir_dirichlet]
  apply add_nonneg
  · exact mul_nonneg (mul_nonneg hc (sub_nonneg.mpr hc1))
      (configuration_expectation_nonneg N c hc hc1 _ (fun eta => sq_nonneg _))
  · apply mul_nonneg (div_nonneg he (by norm_num))
    apply Finset.sum_nonneg
    intro i _
    exact configuration_expectation_nonneg (N + 1) c hc hc1 _ (fun eta => sq_nonneg _)

end FiniteSwap
