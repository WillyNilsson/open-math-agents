import FiniteSwap.ConfigurationEnergy

/-!
# Product-law energy of a locally constrained resampling clock

The constraint may depend on all coordinates except the resampled one.
The bilinear and Dirichlet identities are derived from the explicit
Bernoulli product expectation, for every target coordinate.

Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators

def configurationDifference {N : ℕ} (i : Fin N)
    (f : BinaryConfiguration N → ℝ) (eta : BinaryConfiguration N) : ℝ :=
  f (Function.update eta i true) - f (Function.update eta i false)

theorem configuration_update_cons_succ (N : ℕ) (b d : Bool)
    (eta : BinaryConfiguration N) (i : Fin N) :
    Function.update (Fin.cons b eta : BinaryConfiguration (N + 1)) i.succ d =
      (Fin.cons b (Function.update eta i d) : BinaryConfiguration (N + 1)) := by
  funext k
  refine Fin.cases ?_ (fun j => ?_) k
  · simp [Function.update_apply, Ne.symm (Fin.succ_ne_zero i)]
  · simp [Function.update_apply]

theorem configuration_heatBath_cons_succ (N : ℕ) (c : ℝ)
    (b : Bool) (i : Fin N) (f : BinaryConfiguration (N + 1) → ℝ)
    (eta : BinaryConfiguration N) :
    configurationHeatBath c i.succ f (Fin.cons b eta) =
      configurationHeatBath c i (fun xi => f (Fin.cons b xi)) eta := by
  simp only [configurationHeatBath, configuration_update_cons_succ]

theorem configuration_difference_cons_succ (N : ℕ)
    (b : Bool) (i : Fin N) (f : BinaryConfiguration (N + 1) → ℝ)
    (eta : BinaryConfiguration N) :
    configurationDifference i.succ f (Fin.cons b eta) =
      configurationDifference i (fun xi => f (Fin.cons b xi)) eta := by
  simp only [configurationDifference, configuration_update_cons_succ]

theorem configuration_heatBath_add {N : ℕ} (c : ℝ) (i : Fin N)
    (f g : BinaryConfiguration N → ℝ) (eta : BinaryConfiguration N) :
    configurationHeatBath c i (fun xi => f xi + g xi) eta =
      configurationHeatBath c i f eta + configurationHeatBath c i g eta := by
  unfold configurationHeatBath
  ring

theorem configuration_heatBath_smul {N : ℕ} (c a : ℝ) (i : Fin N)
    (f : BinaryConfiguration N → ℝ) (eta : BinaryConfiguration N) :
    configurationHeatBath c i (fun xi => a * f xi) eta =
      a * configurationHeatBath c i f eta := by
  unfold configurationHeatBath
  ring

/-- Exact constrained heat-bath bilinear identity. The constraint's
invariance under resampling is the sole algebraic constraint hypothesis. -/
theorem configuration_weighted_heatBath_bilinear (N : ℕ) (c : ℝ) :
    ∀ (i : Fin N) (w f g : BinaryConfiguration N → ℝ),
      (∀ eta b, w (Function.update eta i b) = w eta) →
      configurationExpectation N c
        (fun eta => w eta * f eta * -configurationHeatBath c i g eta) =
      c * (1 - c) * configurationExpectation N c
        (fun eta => w eta * configurationDifference i f eta *
          configurationDifference i g eta) := by
  induction N with
  | zero =>
      intro i
      exact Fin.elim0 i
  | succ N ih =>
      intro i
      refine Fin.cases ?_ (fun j => ?_) i
      · intro w f g hw
        rw [← configuration_expectation_smul]
        apply configuration_expectation_head_congr
        intro eta
        have hwt : w (Fin.cons true eta) = w (Fin.cons false eta) := by
          simpa only [configuration_update_head] using hw (Fin.cons false eta) true
        simp only [configurationDifference, configurationHeatBath,
          configuration_update_head]
        rw [hwt]
        ring
      · intro w f g hw
        have hwf : ∀ eta b,
            w (Fin.cons false (Function.update eta j b)) = w (Fin.cons false eta) := by
          intro eta b
          simpa only [configuration_update_cons_succ] using hw (Fin.cons false eta) b
        have hwt : ∀ eta b,
            w (Fin.cons true (Function.update eta j b)) = w (Fin.cons true eta) := by
          intro eta b
          simpa only [configuration_update_cons_succ] using hw (Fin.cons true eta) b
        simp only [configurationExpectation, configuration_heatBath_cons_succ,
          configuration_difference_cons_succ]
        rw [ih j (fun eta => w (Fin.cons false eta))
          (fun eta => f (Fin.cons false eta)) (fun eta => g (Fin.cons false eta)) hwf,
          ih j (fun eta => w (Fin.cons true eta))
          (fun eta => f (Fin.cons true eta)) (fun eta => g (Fin.cons true eta)) hwt]
        ring

theorem configuration_weighted_heatBath_symmetric (N : ℕ) (c : ℝ)
    (i : Fin N) (w f g : BinaryConfiguration N → ℝ)
    (hw : ∀ eta b, w (Function.update eta i b) = w eta) :
    configurationExpectation N c
      (fun eta => w eta * f eta * -configurationHeatBath c i g eta) =
    configurationExpectation N c
      (fun eta => w eta * g eta * -configurationHeatBath c i f eta) := by
  rw [configuration_weighted_heatBath_bilinear N c i w f g hw,
    configuration_weighted_heatBath_bilinear N c i w g f hw]
  congr 1
  congr 1
  funext eta
  ring

theorem configuration_weighted_heatBath_dirichlet (N : ℕ) (c : ℝ)
    (i : Fin N) (w f : BinaryConfiguration N → ℝ)
    (hw : ∀ eta b, w (Function.update eta i b) = w eta) :
    configurationExpectation N c
      (fun eta => w eta * f eta * -configurationHeatBath c i f eta) =
    c * (1 - c) * configurationExpectation N c
      (fun eta => w eta * (configurationDifference i f eta)^2) := by
  simpa only [pow_two, mul_assoc] using
    configuration_weighted_heatBath_bilinear N c i w f f hw

theorem configuration_weighted_heatBath_nonneg (N : ℕ) (c : ℝ)
    (hc : 0 ≤ c) (hc1 : c ≤ 1) (i : Fin N)
    (w f : BinaryConfiguration N → ℝ)
    (hw : ∀ eta b, w (Function.update eta i b) = w eta)
    (hwpos : ∀ eta, 0 ≤ w eta) :
    0 ≤ configurationExpectation N c
      (fun eta => w eta * f eta * -configurationHeatBath c i f eta) := by
  rw [configuration_weighted_heatBath_dirichlet N c i w f hw]
  apply mul_nonneg (mul_nonneg hc (sub_nonneg.mpr hc1))
  exact configuration_expectation_nonneg N c hc hc1 _
    (fun eta => mul_nonneg (hwpos eta) (sq_nonneg _))

theorem binaryValue_nonneg (b : Bool) : 0 ≤ binaryValue b := by
  cases b <;> norm_num [binaryValue]

/-- The facilitating left bit is unchanged by resampling the right bit. -/
theorem configuration_east_constraint_invariant (N : ℕ) (i : Fin N)
    (eta : BinaryConfiguration (N + 1)) (b : Bool) :
    binaryValue ((Function.update eta i.succ b) i.castSucc) =
      binaryValue (eta i.castSucc) := by
  have hne : i.castSucc ≠ i.succ := by
    intro h
    have hv := congrArg Fin.val h
    simp only [Fin.val_castSucc, Fin.val_succ] at hv
    omega
  rw [Function.update_of_ne hne]

end FiniteSwap
