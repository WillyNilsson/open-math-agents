import FiniteSwap.BernoulliConfiguration

/-!
# Actual reservoir/exchange reversibility under the Bernoulli product law

The operator and product expectation are the actual finite-configuration
definitions.  Their adjoint identity is proved from resampling and swap
symmetry, not imposed as an assumption.

Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators

theorem configuration_expectation_sub (N : ℕ) (c : ℝ) :
    ∀ f g : BinaryConfiguration N → ℝ,
      configurationExpectation N c (fun eta => f eta - g eta) =
        configurationExpectation N c f - configurationExpectation N c g := by
  induction N with
  | zero => intros; rfl
  | succ N ih =>
      intro f g
      simp only [configurationExpectation, ih]
      ring

theorem configuration_expectation_sum {ι : Type*} (N : ℕ) (c : ℝ)
    (s : Finset ι) (f : ι → BinaryConfiguration N → ℝ) :
    configurationExpectation N c (fun eta => ∑ i ∈ s, f i eta) =
      ∑ i ∈ s, configurationExpectation N c (f i) := by
  classical
  induction s using Finset.induction_on with
  | empty => simp [configuration_expectation_const]
  | @insert a s ha ih =>
      simp only [Finset.sum_insert ha, configuration_expectation_add, ih]

theorem configuration_expectation_nonneg (N : ℕ) (c : ℝ)
    (hc : 0 ≤ c) (hc1 : c ≤ 1) :
    ∀ f : BinaryConfiguration N → ℝ, (∀ eta, 0 ≤ f eta) →
      0 ≤ configurationExpectation N c f := by
  induction N with
  | zero =>
      intro f hf
      exact hf Fin.elim0
  | succ N ih =>
      intro f hf
      exact add_nonneg
        (mul_nonneg (sub_nonneg.mpr hc1) (ih _ (fun eta => hf (Fin.cons false eta))))
        (mul_nonneg hc (ih _ (fun eta => hf (Fin.cons true eta))))

theorem configuration_expectation_head_congr (N : ℕ) (c : ℝ)
    (f g : BinaryConfiguration (N + 1) → ℝ)
    (h : ∀ eta : BinaryConfiguration N,
      (1 - c) * f (Fin.cons false eta) + c * f (Fin.cons true eta) =
        (1 - c) * g (Fin.cons false eta) + c * g (Fin.cons true eta)) :
    configurationExpectation (N + 1) c f = configurationExpectation (N + 1) c g := by
  have heq :
      (fun eta => (1 - c) * f (Fin.cons false eta) + c * f (Fin.cons true eta)) =
      (fun eta => (1 - c) * g (Fin.cons false eta) + c * g (Fin.cons true eta)) :=
    funext h
  have he := congrArg (configurationExpectation N c) heq
  simpa only [configurationExpectation, configuration_expectation_add,
    configuration_expectation_smul] using he

theorem configuration_update_head (N : ℕ) (b d : Bool)
    (eta : BinaryConfiguration N) :
    Function.update (Fin.cons b eta) (0 : Fin (N + 1)) d =
      (Fin.cons d eta : BinaryConfiguration (N + 1)) := by
  funext k
  refine Fin.cases ?_ (fun j => ?_) k
  · simp
  · simp [Function.update_apply]

theorem configuration_swap_cons_succ (N : ℕ) (b : Bool)
    (eta : BinaryConfiguration N) (i j : Fin N) :
    configurationSwap (Fin.cons b eta) i.succ j.succ =
      Fin.cons b (configurationSwap eta i j) := by
  funext k
  refine Fin.cases ?_ (fun k => ?_) k
  · simp [configurationSwap, Function.update_apply,
      Ne.symm (Fin.succ_ne_zero i), Ne.symm (Fin.succ_ne_zero j)]
  · simp [configurationSwap, Function.update_apply]

theorem configuration_swap_head (N : ℕ) (b d : Bool)
    (eta : BinaryConfiguration N) :
    configurationSwap (Fin.cons b (Fin.cons d eta))
      (0 : Fin (N + 1 + 1)) (Fin.succ (0 : Fin (N + 1))) =
      Fin.cons d (Fin.cons b eta) := by
  funext k
  refine Fin.cases ?_ (fun k => ?_) k
  · simp [configurationSwap, Function.update_apply]
  · refine Fin.cases ?_ (fun k => ?_) k
    · simp [configurationSwap, Function.update_apply]
    · have hne : k.succ.succ ≠ (1 : Fin (N + 1 + 1)) := by
        intro h
        have hv := congrArg Fin.val h
        simp only [Fin.val_succ, Fin.val_one] at hv
        omega
      simp [configurationSwap, Function.update_apply, hne]

theorem configuration_swap_involutive {N : ℕ} (eta : BinaryConfiguration N)
    (i j : Fin N) (hij : i ≠ j) :
    configurationSwap (configurationSwap eta i j) i j = eta := by
  funext k
  by_cases hki : k = i
  · subst k
    simp [configurationSwap, Function.update_apply, hij, hij.symm]
  · by_cases hkj : k = j
    · subst k
      simp [configurationSwap, Function.update_apply, hij, hij.symm]
    · simp [configurationSwap, Function.update_apply, hki, hkj]

theorem configuration_expectation_adjacent_swap (N : ℕ) (c : ℝ) :
    ∀ i : Fin N, ∀ f : BinaryConfiguration (N + 1) → ℝ,
      configurationExpectation (N + 1) c
        (fun eta => f (configurationSwap eta i.castSucc i.succ)) =
        configurationExpectation (N + 1) c f := by
  induction N with
  | zero =>
      intro i
      exact Fin.elim0 i
  | succ N ih =>
      intro i
      refine Fin.cases ?_ (fun j => ?_) i
      · intro f
        simp only [configurationExpectation, Fin.castSucc_zero, configuration_swap_head]
        ring
      · intro f
        change (1 - c) * configurationExpectation (N + 1) c
          (fun eta => f (configurationSwap (Fin.cons false eta) j.succ.castSucc j.succ.succ)) +
          c * configurationExpectation (N + 1) c
          (fun eta => f (configurationSwap (Fin.cons true eta) j.succ.castSucc j.succ.succ)) =
          (1 - c) * configurationExpectation (N + 1) c (fun eta => f (Fin.cons false eta)) +
          c * configurationExpectation (N + 1) c (fun eta => f (Fin.cons true eta))
        simp only [Fin.castSucc_succ, configuration_swap_cons_succ]
        rw [ih j (fun eta => f (Fin.cons false eta)),
          ih j (fun eta => f (Fin.cons true eta))]

theorem configuration_heatBath_reversible (N : ℕ) (c : ℝ)
    (f g : BinaryConfiguration (N + 1) → ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => f eta * configurationHeatBath c 0 g eta) =
    configurationExpectation (N + 1) c
      (fun eta => configurationHeatBath c 0 f eta * g eta) := by
  apply configuration_expectation_head_congr
  intro eta
  simp only [configurationHeatBath, configuration_update_head]
  ring

theorem configuration_adjacent_swap_pairing (N : ℕ) (c : ℝ)
    (i : Fin N) (f g : BinaryConfiguration (N + 1) → ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => f eta * g (configurationSwap eta i.castSucc i.succ)) =
    configurationExpectation (N + 1) c
      (fun eta => f (configurationSwap eta i.castSucc i.succ) * g eta) := by
  have hne : i.castSucc ≠ i.succ := by
    intro h
    have hv := congrArg Fin.val h
    simp only [Fin.val_castSucc, Fin.val_succ] at hv
    omega
  have h := configuration_expectation_adjacent_swap N c i
    (fun eta => f (configurationSwap eta i.castSucc i.succ) * g eta)
  simpa only [configuration_swap_involutive _ _ _ hne] using h

theorem configuration_adjacent_delta_reversible (N : ℕ) (c : ℝ)
    (i : Fin N) (f g : BinaryConfiguration (N + 1) → ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => f eta * (g (configurationSwap eta i.castSucc i.succ) - g eta)) =
    configurationExpectation (N + 1) c
      (fun eta => (f (configurationSwap eta i.castSucc i.succ) - f eta) * g eta) := by
  simp only [mul_sub, sub_mul, configuration_expectation_sub]
  rw [configuration_adjacent_swap_pairing]

/-- Self-adjointness of the actual full-configuration generator under its
explicit product Bernoulli law, for all observables. -/
theorem configuration_reservoir_reversible (N : ℕ) (c epsilon : ℝ)
    (f g : BinaryConfiguration (N + 1) → ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => f eta * configurationReservoirGenerator N c epsilon g eta) =
    configurationExpectation (N + 1) c
      (fun eta => configurationReservoirGenerator N c epsilon f eta * g eta) := by
  have hedge (i : Fin N) :
      configurationExpectation (N + 1) c (fun eta => f eta *
        (epsilon * (g (configurationSwap eta i.castSucc i.succ) - g eta))) =
      configurationExpectation (N + 1) c (fun eta =>
        (epsilon * (f (configurationSwap eta i.castSucc i.succ) - f eta)) * g eta) := by
    calc
      _ = epsilon * configurationExpectation (N + 1) c
          (fun eta => f eta * (g (configurationSwap eta i.castSucc i.succ) - g eta)) := by
        rw [← configuration_expectation_smul]
        congr 1
        funext eta
        ring
      _ = epsilon * configurationExpectation (N + 1) c
          (fun eta => (f (configurationSwap eta i.castSucc i.succ) - f eta) * g eta) := by
        rw [configuration_adjacent_delta_reversible]
      _ = _ := by
        rw [← configuration_expectation_smul]
        congr 1
        funext eta
        ring
  simp only [configurationReservoirGenerator, mul_add, add_mul, Finset.mul_sum,
    Finset.sum_mul, configuration_expectation_add, configuration_expectation_sum]
  rw [configuration_heatBath_reversible]
  congr 1
  apply Finset.sum_congr rfl
  intro i _
  exact hedge i

theorem configuration_reservoir_const (N : ℕ) (c epsilon a : ℝ)
    (eta : BinaryConfiguration (N + 1)) :
    configurationReservoirGenerator N c epsilon (fun _ => a) eta = 0 := by
  simp [configurationReservoirGenerator, configurationHeatBath]

/-- The product law is stationary for the actual reservoir-plus-swap
generator on every finite configuration space. -/
theorem configuration_reservoir_stationary (N : ℕ) (c epsilon : ℝ)
    (f : BinaryConfiguration (N + 1) → ℝ) :
    configurationExpectation (N + 1) c
      (configurationReservoirGenerator N c epsilon f) = 0 := by
  have h := configuration_reservoir_reversible N c epsilon (fun _ => 1) f
  simpa only [one_mul, configuration_reservoir_const, zero_mul,
    configuration_expectation_const] using h

end FiniteSwap
