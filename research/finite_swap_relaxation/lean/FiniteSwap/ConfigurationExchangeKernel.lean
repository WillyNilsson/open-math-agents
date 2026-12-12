import FiniteSwap.ConfigurationCountFibers
import FiniteSwap.FullEastRateComparison

/-!
# Actual exchange operator and its count-function kernel

The operator is the rate-one minus rate-zero full generator conjugate.
Its energy is derived from the actual adjacent clocks. Positivity of the
product law identifies its zero modes with the actual count observables.
Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators InnerProductSpace

def configurationExchangeSymmetricOperator (N : ℕ) (c : ℝ) :
    EuclideanSpace ℝ (BinaryConfiguration (N + 1)) →ₗ[ℝ]
      EuclideanSpace ℝ (BinaryConfiguration (N + 1)) :=
  configurationEastSymmetricOperator N c 1 - configurationEastSymmetricOperator N c 0

theorem configuration_exchange_symmetric (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1) :
    (configurationExchangeSymmetricOperator N c).IsSymmetric := by
  intro v w
  simp only [configurationExchangeSymmetricOperator, LinearMap.sub_apply,
    inner_sub_left, inner_sub_right]
  rw [configuration_east_symmetric N c 1 hc hc1 v w,
    configuration_east_symmetric N c 0 hc hc1 v w]

theorem configuration_exchange_energy (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1)
    (v : EuclideanSpace ℝ (BinaryConfiguration (N + 1))) :
    inner ℝ v (configurationExchangeSymmetricOperator N c v) =
      (1 / 2 : ℝ) * ∑ i : Fin N, configurationExpectation (N + 1) c
        (fun eta =>
          (unweightVector (configurationWeight (N + 1) c) v
              (configurationSwap eta i.castSucc i.succ) -
            unweightVector (configurationWeight (N + 1) c) v eta)^2) := by
  simp only [configurationExchangeSymmetricOperator, LinearMap.sub_apply, inner_sub_right]
  unfold configurationEastSymmetricOperator
  rw [conjugatedWeightedOperator_pairing _ _ (configuration_weight_pos _ c hc hc1),
    conjugatedWeightedOperator_pairing _ _ (configuration_weight_pos _ c hc hc1),
    configuration_weighted_pairing, configuration_weighted_pairing]
  simp only [configurationEastOperator, LinearMap.coe_mk, AddHom.coe_mk]
  rw [configuration_east_dirichlet, configuration_east_dirichlet,
    configuration_reservoir_dirichlet, configuration_reservoir_dirichlet]
  ring

theorem configuration_exchange_nonneg (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1)
    (v : EuclideanSpace ℝ (BinaryConfiguration (N + 1))) :
    0 ≤ inner ℝ v (configurationExchangeSymmetricOperator N c v) := by
  rw [configuration_exchange_energy N c hc hc1]
  apply mul_nonneg (by norm_num)
  apply Finset.sum_nonneg
  intro i _
  exact configuration_expectation_nonneg (N + 1) c hc.le hc1.le _
    (fun eta => sq_nonneg _)

theorem configuration_exchange_kernel_adjacent_invariant (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1)
    (v : EuclideanSpace ℝ (BinaryConfiguration (N + 1)))
    (hv : configurationExchangeSymmetricOperator N c v = 0) :
    ∀ (eta : BinaryConfiguration (N + 1)) (i : Fin N),
      unweightVector (configurationWeight (N + 1) c) v
        (configurationSwap eta i.castSucc i.succ) =
      unweightVector (configurationWeight (N + 1) c) v eta := by
  let u := unweightVector (configurationWeight (N + 1) c) v
  have henergy := configuration_exchange_energy N c hc hc1 v
  rw [hv, inner_zero_right] at henergy
  have hsum : (∑ i : Fin N, configurationExpectation (N + 1) c
      (fun eta => (u (configurationSwap eta i.castSucc i.succ) - u eta)^2)) = 0 := by
    change 0 = (1 / 2 : ℝ) * _ at henergy
    linarith
  have hnonneg : ∀ i : Fin N, 0 ≤ configurationExpectation (N + 1) c
      (fun eta => (u (configurationSwap eta i.castSucc i.succ) - u eta)^2) := by
    intro i
    exact configuration_expectation_nonneg (N + 1) c hc.le hc1.le _
      (fun eta => sq_nonneg _)
  intro eta i
  have hi := (Finset.sum_eq_zero_iff_of_nonneg (fun j _ => hnonneg j)).mp hsum i
    (Finset.mem_univ i)
  have hz := (configuration_expectation_square_eq_zero_iff (N + 1) c hc hc1
    (fun xi => u (configurationSwap xi i.castSucc i.succ) - u xi)).mp hi
  have hpoint := congrFun hz eta
  exact sub_eq_zero.mp hpoint

theorem configuration_exchange_kernel_count_lift (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1)
    (v : EuclideanSpace ℝ (BinaryConfiguration (N + 1)))
    (hv : configurationExchangeSymmetricOperator N c v = 0) :
    ∃ h : ℕ → ℝ,
      v = weightVector (configurationWeight (N + 1) c) (configurationCountLift h) := by
  obtain ⟨h, hh⟩ := configuration_adjacent_invariant_count_lift N
    (unweightVector (configurationWeight (N + 1) c) v)
    (configuration_exchange_kernel_adjacent_invariant N c hc hc1 v hv)
  refine ⟨h, ?_⟩
  rw [← hh, weight_unweightVector _ (configuration_weight_pos _ c hc hc1)]

theorem configuration_exchange_count_lift_zero (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (h : ℕ → ℝ) :
    configurationExchangeSymmetricOperator N c
      (weightVector (configurationWeight (N + 1) c) (configurationCountLift h)) = 0 := by
  apply operator_eq_zero_of_energy_zero _ (configuration_exchange_symmetric N c hc hc1)
    (configuration_exchange_nonneg N c hc hc1)
  rw [configuration_exchange_energy N c hc hc1]
  simp_rw [unweight_weightVector _ (configuration_weight_pos _ c hc hc1),
    configuration_count_lift_adjacent_swap]
  simp [configuration_expectation_const]

theorem configuration_east_count_lift_rate_independent (N : ℕ) (c e : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (h : ℕ → ℝ) :
    configurationEastSymmetricOperator N c e
      (weightVector (configurationWeight (N + 1) c) (configurationCountLift h)) =
    configurationEastSymmetricOperator N c 0
      (weightVector (configurationWeight (N + 1) c) (configurationCountLift h)) := by
  unfold configurationEastSymmetricOperator
  rw [conjugatedWeightedOperator_weightVector _ _ (configuration_weight_pos _ c hc hc1),
    conjugatedWeightedOperator_weightVector _ _ (configuration_weight_pos _ c hc hc1)]
  congr 1
  funext eta
  change -configurationEastGenerator N c e (configurationCountLift h) eta =
    -configurationEastGenerator N c 0 (configurationCountLift h) eta
  simp [configurationEastGenerator, configurationReservoirGenerator,
    configuration_count_lift_adjacent_swap]

theorem configuration_exchange_energy_domination (N : ℕ) (c e : ℝ)
    (hc : 0 < c) (hc1 : c < 1)
    (v : EuclideanSpace ℝ (BinaryConfiguration (N + 1))) :
    e * inner ℝ v (configurationExchangeSymmetricOperator N c v) ≤
      inner ℝ v (configurationEastSymmetricOperator N c e v) := by
  have ha := configuration_east_symmetric_affine_rate N c 1 0 e hc hc1 v
  have hp := configuration_east_symmetric_nonneg N c 0 hc hc1 (by norm_num) v
  simp only [mul_one, mul_zero, add_zero] at ha
  simp only [configurationExchangeSymmetricOperator, LinearMap.sub_apply, inner_sub_right]
  nlinarith

end FiniteSwap
