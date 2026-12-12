import FiniteSwap.ConfigurationLocalEnergy
import FiniteSwap.ConfigurationSemigroup

/-!
# Actual full East-plus-adjacent-exchange model and reservoir comparison

The full generator retains all earlier reservoir/exchange transitions and
adds each physical interior Bernoulli clock multiplied by the actual left
neighbor occupation. Product-law reversibility and the exact nonnegative
added Dirichlet form are proved from these transition definitions.

Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators InnerProductSpace

/-- Interior facilitated flips; the fixed excited boundary reservoir is
already included in `configurationReservoirGenerator`. -/
def configurationEastInteriorGenerator (N : ℕ) (c : ℝ)
    (f : BinaryConfiguration (N + 1) → ℝ)
    (eta : BinaryConfiguration (N + 1)) : ℝ :=
  ∑ i : Fin N, binaryValue (eta i.castSucc) * configurationHeatBath c i.succ f eta

/-- Full East chain with unchanged Bernoulli flip clocks and adjacent
exchanges at rate epsilon. The number of physical sites is N+1. -/
def configurationEastGenerator (N : ℕ) (c epsilon : ℝ)
    (f : BinaryConfiguration (N + 1) → ℝ)
    (eta : BinaryConfiguration (N + 1)) : ℝ :=
  configurationReservoirGenerator N c epsilon f eta +
    configurationEastInteriorGenerator N c f eta

theorem configuration_east_interior_bilinear (N : ℕ) (c : ℝ)
    (f g : BinaryConfiguration (N + 1) → ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => f eta * -configurationEastInteriorGenerator N c g eta) =
    c * (1 - c) * ∑ i : Fin N, configurationExpectation (N + 1) c
      (fun eta => binaryValue (eta i.castSucc) *
        configurationDifference i.succ f eta * configurationDifference i.succ g eta) := by
  have hpoint : (fun eta => f eta * -configurationEastInteriorGenerator N c g eta) =
      (fun eta => ∑ i : Fin N, binaryValue (eta i.castSucc) * f eta *
        -configurationHeatBath c i.succ g eta) := by
    funext eta
    simp only [configurationEastInteriorGenerator, ← Finset.sum_neg_distrib,
      Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro i _
    ring
  rw [hpoint, configuration_expectation_sum, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro i _
  exact configuration_weighted_heatBath_bilinear (N + 1) c i.succ
    (fun eta => binaryValue (eta i.castSucc)) f g
    (configuration_east_constraint_invariant N i)

theorem configuration_east_bilinear (N : ℕ) (c epsilon : ℝ)
    (f g : BinaryConfiguration (N + 1) → ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => f eta * -configurationEastGenerator N c epsilon g eta) =
    configurationExpectation (N + 1) c
      (fun eta => f eta * -configurationReservoirGenerator N c epsilon g eta) +
    c * (1 - c) * ∑ i : Fin N, configurationExpectation (N + 1) c
      (fun eta => binaryValue (eta i.castSucc) *
        configurationDifference i.succ f eta * configurationDifference i.succ g eta) := by
  simp only [configurationEastGenerator, neg_add, mul_add, configuration_expectation_add]
  rw [configuration_east_interior_bilinear]

theorem configuration_east_negative_symmetric (N : ℕ) (c epsilon : ℝ)
    (f g : BinaryConfiguration (N + 1) → ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => f eta * -configurationEastGenerator N c epsilon g eta) =
    configurationExpectation (N + 1) c
      (fun eta => g eta * -configurationEastGenerator N c epsilon f eta) := by
  rw [configuration_east_bilinear, configuration_east_bilinear]
  have hr := configuration_reservoir_operator_self N c epsilon g f
  rw [configuration_weighted_pairing, configuration_weighted_pairing] at hr
  change configurationExpectation (N + 1) c
    (fun eta => -configurationReservoirGenerator N c epsilon g eta * f eta) =
    configurationExpectation (N + 1) c
    (fun eta => g eta * -configurationReservoirGenerator N c epsilon f eta) at hr
  have hrf : (fun eta => f eta * -configurationReservoirGenerator N c epsilon g eta) =
      (fun eta => -configurationReservoirGenerator N c epsilon g eta * f eta) := by
    funext eta
    ring
  rw [hrf, hr]
  congr 1
  congr 1
  apply Finset.sum_congr rfl
  intro i _
  congr 1
  funext eta
  ring

theorem configuration_east_dirichlet (N : ℕ) (c epsilon : ℝ)
    (f : BinaryConfiguration (N + 1) → ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => f eta * -configurationEastGenerator N c epsilon f eta) =
    configurationExpectation (N + 1) c
      (fun eta => f eta * -configurationReservoirGenerator N c epsilon f eta) +
    c * (1 - c) * ∑ i : Fin N, configurationExpectation (N + 1) c
      (fun eta => binaryValue (eta i.castSucc) *
        (configurationDifference i.succ f eta)^2) := by
  simpa only [pow_two, mul_assoc] using configuration_east_bilinear N c epsilon f f

/-- Every added physical East clock contributes a nonnegative variance. -/
theorem configuration_east_energy_domination (N : ℕ) (c epsilon : ℝ)
    (hc : 0 ≤ c) (hc1 : c ≤ 1) (f : BinaryConfiguration (N + 1) → ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => f eta * -configurationReservoirGenerator N c epsilon f eta) ≤
    configurationExpectation (N + 1) c
      (fun eta => f eta * -configurationEastGenerator N c epsilon f eta) := by
  rw [configuration_east_dirichlet]
  apply le_add_of_nonneg_right
  apply mul_nonneg (mul_nonneg hc (sub_nonneg.mpr hc1))
  apply Finset.sum_nonneg
  intro i _
  exact configuration_expectation_nonneg (N + 1) c hc hc1 _
    (fun eta => mul_nonneg (binaryValue_nonneg _) (sq_nonneg _))

theorem configuration_east_energy_nonneg (N : ℕ) (c epsilon : ℝ)
    (hc : 0 ≤ c) (hc1 : c ≤ 1) (he : 0 ≤ epsilon)
    (f : BinaryConfiguration (N + 1) → ℝ) :
    0 ≤ configurationExpectation (N + 1) c
      (fun eta => f eta * -configurationEastGenerator N c epsilon f eta) :=
  (configuration_reservoir_energy_nonneg N c epsilon hc hc1 he f).trans
    (configuration_east_energy_domination N c epsilon hc hc1 f)

theorem configuration_east_add (N : ℕ) (c epsilon : ℝ)
    (f g : BinaryConfiguration (N + 1) → ℝ)
    (eta : BinaryConfiguration (N + 1)) :
    configurationEastGenerator N c epsilon (fun xi => f xi + g xi) eta =
      configurationEastGenerator N c epsilon f eta +
        configurationEastGenerator N c epsilon g eta := by
  simp only [configurationEastGenerator, configurationEastInteriorGenerator,
    configuration_reservoir_add, configuration_heatBath_add,
    mul_add, Finset.sum_add_distrib]
  ring

theorem configuration_east_smul (N : ℕ) (c epsilon a : ℝ)
    (f : BinaryConfiguration (N + 1) → ℝ)
    (eta : BinaryConfiguration (N + 1)) :
    configurationEastGenerator N c epsilon (fun xi => a * f xi) eta =
      a * configurationEastGenerator N c epsilon f eta := by
  simp only [configurationEastGenerator, configurationEastInteriorGenerator,
    configuration_reservoir_smul, configuration_heatBath_smul, mul_add,
    Finset.mul_sum]
  congr 1
  apply Finset.sum_congr rfl
  intro i _
  ring

theorem configuration_east_const (N : ℕ) (c epsilon a : ℝ)
    (eta : BinaryConfiguration (N + 1)) :
    configurationEastGenerator N c epsilon (fun _ => a) eta = 0 := by
  simp [configurationEastGenerator, configurationEastInteriorGenerator,
    configuration_reservoir_const, configurationHeatBath]

/-- Minus the actual full physical generator. -/
def configurationEastOperator (N : ℕ) (c epsilon : ℝ) :
    (BinaryConfiguration (N + 1) → ℝ) →ₗ[ℝ] (BinaryConfiguration (N + 1) → ℝ) where
  toFun f eta := -configurationEastGenerator N c epsilon f eta
  map_add' f g := by
    funext eta
    change -configurationEastGenerator N c epsilon (fun xi => f xi + g xi) eta =
      -configurationEastGenerator N c epsilon f eta +
        -configurationEastGenerator N c epsilon g eta
    rw [configuration_east_add]
    ring
  map_smul' a f := by
    funext eta
    change -configurationEastGenerator N c epsilon (fun xi => a * f xi) eta =
      a * -configurationEastGenerator N c epsilon f eta
    rw [configuration_east_smul]
    ring

theorem configuration_east_operator_self (N : ℕ) (c epsilon : ℝ)
    (f g : BinaryConfiguration (N + 1) → ℝ) :
    weightedPairing (configurationWeight (N + 1) c)
      (configurationEastOperator N c epsilon f) g =
    weightedPairing (configurationWeight (N + 1) c)
      f (configurationEastOperator N c epsilon g) := by
  rw [configuration_weighted_pairing, configuration_weighted_pairing]
  change configurationExpectation (N + 1) c
    (fun eta => -configurationEastGenerator N c epsilon f eta * g eta) =
    configurationExpectation (N + 1) c
    (fun eta => f eta * -configurationEastGenerator N c epsilon g eta)
  have hleft : (fun eta => -configurationEastGenerator N c epsilon f eta * g eta) =
      (fun eta => g eta * -configurationEastGenerator N c epsilon f eta) := by
    funext eta
    ring
  rw [hleft]
  exact configuration_east_negative_symmetric N c epsilon g f

theorem configuration_east_operator_nonneg (N : ℕ) (c epsilon : ℝ)
    (hc : 0 ≤ c) (hc1 : c ≤ 1) (he : 0 ≤ epsilon)
    (f : BinaryConfiguration (N + 1) → ℝ) :
    0 ≤ weightedPairing (configurationWeight (N + 1) c)
      f (configurationEastOperator N c epsilon f) := by
  rw [configuration_weighted_pairing]
  exact configuration_east_energy_nonneg N c epsilon hc hc1 he f

theorem configuration_east_stationary (N : ℕ) (c epsilon : ℝ)
    (f : BinaryConfiguration (N + 1) → ℝ) :
    configurationExpectation (N + 1) c
      (configurationEastGenerator N c epsilon f) = 0 := by
  have h := configuration_east_negative_symmetric N c epsilon (fun _ => 1) f
  simp only [one_mul, configuration_east_const, neg_zero, mul_zero,
    configuration_expectation_const] at h
  have hn := configuration_expectation_smul (N + 1) c (-1)
    (configurationEastGenerator N c epsilon f)
  simp only [neg_one_mul] at hn
  rw [hn] at h
  exact neg_eq_zero.mp h

def configurationEastSymmetricOperator (N : ℕ) (c epsilon : ℝ) :
    EuclideanSpace ℝ (BinaryConfiguration (N + 1)) →ₗ[ℝ]
      EuclideanSpace ℝ (BinaryConfiguration (N + 1)) :=
  conjugatedWeightedOperator (configurationWeight (N + 1) c)
    (configurationEastOperator N c epsilon)

theorem configuration_east_symmetric (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) :
    (configurationEastSymmetricOperator N c epsilon).IsSymmetric :=
  conjugatedWeightedOperator_isSymmetric _ _
    (configuration_weight_pos (N + 1) c hc hc1)
    (configuration_east_operator_self N c epsilon)

theorem configuration_east_symmetric_nonneg (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (he : 0 ≤ epsilon)
    (v : EuclideanSpace ℝ (BinaryConfiguration (N + 1))) :
    0 ≤ inner ℝ v (configurationEastSymmetricOperator N c epsilon v) :=
  conjugatedWeightedOperator_nonneg _ _
    (configuration_weight_pos (N + 1) c hc hc1)
    (configuration_east_operator_nonneg N c epsilon hc.le hc1.le he) v

/-- Quadratic-form order for the actual conjugated configuration operators. -/
theorem configuration_east_symmetric_energy_domination (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1)
    (v : EuclideanSpace ℝ (BinaryConfiguration (N + 1))) :
    inner ℝ v (configurationReservoirSymmetricOperator N c epsilon v) ≤
      inner ℝ v (configurationEastSymmetricOperator N c epsilon v) := by
  unfold configurationReservoirSymmetricOperator configurationEastSymmetricOperator
  rw [conjugatedWeightedOperator_pairing _ _ (configuration_weight_pos _ c hc hc1),
    conjugatedWeightedOperator_pairing _ _ (configuration_weight_pos _ c hc hc1)]
  rw [configuration_weighted_pairing, configuration_weighted_pairing]
  exact configuration_east_energy_domination N c epsilon hc.le hc1.le _

end FiniteSwap
