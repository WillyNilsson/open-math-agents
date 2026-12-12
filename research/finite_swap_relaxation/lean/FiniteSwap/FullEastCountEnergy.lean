import FiniteSwap.FullEast

/-!
# Exact full-East energy of the centered total count

Adjacent swaps preserve the count. Every Bernoulli coordinate difference
of the count is one, and the mean of each interior facilitating bit is c.
Consequently the exact energy is c(1-c)(1+N c) on N+1 physical sites.

Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators InnerProductSpace

theorem configuration_expectation_bit (N : ℕ) (c : ℝ) (i : Fin N) :
    configurationExpectation N c (fun eta => binaryValue (eta i)) = c := by
  have hpoint : (fun eta : BinaryConfiguration N => binaryValue (eta i) - c) =
      configurationLinear c (fun j => if j = i then 1 else 0) := by
    funext eta
    simp [configurationLinear]
  have h := configuration_expectation_linear N c (fun j => if j = i then 1 else 0)
  rw [← hpoint, configuration_expectation_sub, configuration_expectation_const] at h
  linarith

theorem configuration_count_update {N : ℕ} (eta : BinaryConfiguration N)
    (i : Fin N) (b : Bool) :
    configurationCount (Function.update eta i b) - configurationCount eta =
      binaryValue b - binaryValue (eta i) := by
  simpa only [configurationLinear, configurationCount, sub_zero, one_mul] using
    configuration_linear_update 0 (fun _ => 1) eta i b

theorem configuration_centered_count_difference (N : ℕ) (c : ℝ)
    (i : Fin N) (eta : BinaryConfiguration N) :
    configurationDifference i (centeredConfigurationCount N c) eta = 1 := by
  have ht := configuration_count_update eta i true
  have hf := configuration_count_update eta i false
  norm_num [binaryValue] at ht hf
  unfold configurationDifference centeredConfigurationCount
  linarith

theorem configuration_centered_count_head_difference (N : ℕ) (c : ℝ)
    (eta : BinaryConfiguration N) :
    centeredConfigurationCount (N + 1) c (Fin.cons true eta) -
      centeredConfigurationCount (N + 1) c (Fin.cons false eta) = 1 := by
  have h := configuration_centered_count_difference (N + 1) c 0 (Fin.cons false eta)
  simpa only [configurationDifference, configuration_update_head] using h

theorem configuration_count_adjacent_swap (N : ℕ)
    (eta : BinaryConfiguration (N + 1)) (i : Fin N) :
    configurationCount (configurationSwap eta i.castSucc i.succ) = configurationCount eta := by
  have hne : i.castSucc ≠ i.succ := by
    intro h
    have hv := congrArg Fin.val h
    simp only [Fin.val_castSucc, Fin.val_succ] at hv
    omega
  have h := configuration_linear_swap 0 (fun _ => 1) eta i.castSucc i.succ hne
  simp only [configurationLinear, configurationCount, sub_zero, one_mul,
    sub_self, zero_mul] at h
  change configurationCount (configurationSwap eta i.castSucc i.succ) -
    configurationCount eta = 0 at h
  exact sub_eq_zero.mp h

theorem configuration_centered_count_adjacent_swap (N : ℕ) (c : ℝ)
    (eta : BinaryConfiguration (N + 1)) (i : Fin N) :
    centeredConfigurationCount (N + 1) c (configurationSwap eta i.castSucc i.succ) =
      centeredConfigurationCount (N + 1) c eta := by
  unfold centeredConfigurationCount
  rw [configuration_count_adjacent_swap]

theorem configuration_reservoir_count_energy (N : ℕ) (c epsilon : ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => centeredConfigurationCount (N + 1) c eta *
        -configurationReservoirGenerator N c epsilon
          (centeredConfigurationCount (N + 1) c) eta) = c * (1 - c) := by
  rw [configuration_reservoir_dirichlet]
  simp only [configuration_centered_count_head_difference, one_pow,
    configuration_centered_count_adjacent_swap, sub_self, zero_pow (by decide : 2 ≠ 0),
    configuration_expectation_const, Finset.sum_const_zero, mul_zero, add_zero, mul_one]

/-- Exact energy for the original full-East generator, at every size and
with the exchange contribution proved to vanish for the count observable. -/
theorem configuration_east_count_energy (N : ℕ) (c epsilon : ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => centeredConfigurationCount (N + 1) c eta *
        -configurationEastGenerator N c epsilon
          (centeredConfigurationCount (N + 1) c) eta) =
      c * (1 - c) * (1 + (N : ℝ) * c) := by
  rw [configuration_east_dirichlet, configuration_reservoir_count_energy]
  simp only [configuration_centered_count_difference, one_pow, mul_one,
    configuration_expectation_bit, Finset.sum_const, Finset.card_univ,
    Fintype.card_fin, nsmul_eq_mul]
  ring

theorem configuration_east_symmetric_count_energy (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) :
    inner ℝ
      (weightVector (configurationWeight (N + 1) c) (centeredConfigurationCount (N + 1) c))
      (configurationEastSymmetricOperator N c epsilon
        (weightVector (configurationWeight (N + 1) c) (centeredConfigurationCount (N + 1) c))) =
      c * (1 - c) * (1 + (N : ℝ) * c) := by
  unfold configurationEastSymmetricOperator
  rw [conjugatedWeightedOperator_pairing _ _ (configuration_weight_pos _ c hc hc1),
    unweight_weightVector _ (configuration_weight_pos _ c hc hc1),
    configuration_weighted_pairing]
  exact configuration_east_count_energy N c epsilon

end FiniteSwap
