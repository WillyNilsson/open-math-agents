import FiniteSwap.FullEastFlow
import FiniteSwap.OperatorConvexity

/-!
# Monotonicity and convexity of the actual full-East count IAT in swap rate

These are parameter inequalities for the genuine configuration-flow integral.
The affine energy dependence is proved from the original transition rules.
Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators InnerProductSpace
open MeasureTheory

theorem configuration_east_energy_affine_rate (N : ℕ) (c e₁ e₂ a : ℝ)
    (f : BinaryConfiguration (N + 1) → ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => f eta * -configurationEastGenerator N c (a * e₁ + (1 - a) * e₂) f eta) =
    a * configurationExpectation (N + 1) c
      (fun eta => f eta * -configurationEastGenerator N c e₁ f eta) +
    (1 - a) * configurationExpectation (N + 1) c
      (fun eta => f eta * -configurationEastGenerator N c e₂ f eta) := by
  rw [configuration_east_dirichlet, configuration_east_dirichlet,
    configuration_east_dirichlet, configuration_reservoir_dirichlet,
    configuration_reservoir_dirichlet, configuration_reservoir_dirichlet]
  ring

theorem configuration_east_energy_mono_rate (N : ℕ) (c e₁ e₂ : ℝ)
    (hc : 0 ≤ c) (hc1 : c ≤ 1) (he : e₁ ≤ e₂)
    (f : BinaryConfiguration (N + 1) → ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => f eta * -configurationEastGenerator N c e₁ f eta) ≤
    configurationExpectation (N + 1) c
      (fun eta => f eta * -configurationEastGenerator N c e₂ f eta) := by
  rw [configuration_east_dirichlet, configuration_east_dirichlet,
    configuration_reservoir_dirichlet, configuration_reservoir_dirichlet]
  apply add_le_add_left
  apply add_le_add_right
  apply mul_le_mul_of_nonneg_right (div_le_div_of_nonneg_right he (by norm_num))
  apply Finset.sum_nonneg
  intro i _
  exact configuration_expectation_nonneg (N + 1) c hc hc1 _ (fun eta => sq_nonneg _)

theorem configuration_east_symmetric_affine_rate (N : ℕ) (c e₁ e₂ a : ℝ)
    (hc : 0 < c) (hc1 : c < 1)
    (v : EuclideanSpace ℝ (BinaryConfiguration (N + 1))) :
    inner ℝ v (configurationEastSymmetricOperator N c (a * e₁ + (1 - a) * e₂) v) =
      a * inner ℝ v (configurationEastSymmetricOperator N c e₁ v) +
      (1 - a) * inner ℝ v (configurationEastSymmetricOperator N c e₂ v) := by
  unfold configurationEastSymmetricOperator
  rw [conjugatedWeightedOperator_pairing _ _ (configuration_weight_pos _ c hc hc1),
    conjugatedWeightedOperator_pairing _ _ (configuration_weight_pos _ c hc hc1),
    conjugatedWeightedOperator_pairing _ _ (configuration_weight_pos _ c hc hc1)]
  rw [configuration_weighted_pairing, configuration_weighted_pairing,
    configuration_weighted_pairing]
  exact configuration_east_energy_affine_rate N c e₁ e₂ a _

theorem configuration_east_symmetric_mono_rate (N : ℕ) (c e₁ e₂ : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (he : e₁ ≤ e₂)
    (v : EuclideanSpace ℝ (BinaryConfiguration (N + 1))) :
    inner ℝ v (configurationEastSymmetricOperator N c e₁ v) ≤
      inner ℝ v (configurationEastSymmetricOperator N c e₂ v) := by
  unfold configurationEastSymmetricOperator
  rw [conjugatedWeightedOperator_pairing _ _ (configuration_weight_pos _ c hc hc1),
    conjugatedWeightedOperator_pairing _ _ (configuration_weight_pos _ c hc hc1)]
  rw [configuration_weighted_pairing, configuration_weighted_pairing]
  exact configuration_east_energy_mono_rate N c e₁ e₂ hc.le hc1.le he _

theorem configuration_east_weighted_poisson_exists (N : ℕ) (c e : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (he : 0 < e) :
    ∃ v : EuclideanSpace ℝ (BinaryConfiguration (N + 1)),
      configurationEastSymmetricOperator N c e v =
        weightVector (configurationWeight (N + 1) c) (centeredConfigurationCount (N + 1) c) := by
  obtain ⟨u, hu⟩ := configuration_east_poisson_exists N c e hc hc1 he
  refine ⟨weightVector (configurationWeight (N + 1) c) u, ?_⟩
  exact conjugatedWeightedOperator_poisson _ _ (configuration_weight_pos _ c hc hc1) _ u hu

/-- Increasing the actual exchange rate decreases the actual count IAT. -/
theorem configuration_east_iat_antitone_rate (N : ℕ) (c e₁ e₂ : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (he₁ : 0 < e₁) (he : e₁ ≤ e₂) :
    configurationEastIAT N c e₂ hc hc1 ≤ configurationEastIAT N c e₁ hc hc1 := by
  obtain ⟨u, hu⟩ := configuration_east_weighted_poisson_exists N c e₁ hc hc1 he₁
  unfold configurationEastIAT
  apply div_le_div_of_nonneg_right
  · simp_rw [configuration_east_flow_pairing]
    exact spectral_integral_mono_of_energy_le
      (configurationEastSymmetricOperator N c e₁)
      (configurationEastSymmetricOperator N c e₂)
      (configuration_east_symmetric N c e₁ hc hc1)
      (configuration_east_symmetric N c e₂ hc hc1)
      (configuration_east_symmetric_nonneg N c e₁ hc hc1 he₁.le)
      (configuration_east_symmetric_mono_rate N c e₁ e₂ hc hc1 he)
      _ u hu
  · exact (configuration_centered_count_variance_pos N c hc hc1).le

/-- Convexity in exchange rate is proved for the genuine normalized integral. -/
theorem configuration_east_iat_convex_rate (N : ℕ) (c e₁ e₂ a : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (he₁ : 0 < e₁) (he₂ : 0 < e₂)
    (ha : 0 ≤ a) (ha1 : a ≤ 1) :
    configurationEastIAT N c (a * e₁ + (1 - a) * e₂) hc hc1 ≤
      a * configurationEastIAT N c e₁ hc hc1 +
      (1 - a) * configurationEastIAT N c e₂ hc hc1 := by
  have hem : 0 < a * e₁ + (1 - a) * e₂ := by
    by_cases h : a = 1
    · simpa [h] using he₁
    · have hp : 0 < 1 - a := by
        by_contra hn
        apply h
        linarith
      exact add_pos_of_nonneg_of_pos (mul_nonneg ha he₁.le) (mul_pos hp he₂)
  obtain ⟨u₁, hu₁⟩ := configuration_east_weighted_poisson_exists N c e₁ hc hc1 he₁
  obtain ⟨u₂, hu₂⟩ := configuration_east_weighted_poisson_exists N c e₂ hc hc1 he₂
  obtain ⟨um, hum⟩ := configuration_east_weighted_poisson_exists N c
    (a * e₁ + (1 - a) * e₂) hc hc1 hem
  have h := spectral_integral_convex_of_energy
    (configurationEastSymmetricOperator N c e₁)
    (configurationEastSymmetricOperator N c e₂)
    (configurationEastSymmetricOperator N c (a * e₁ + (1 - a) * e₂))
    (configuration_east_symmetric N c e₁ hc hc1)
    (configuration_east_symmetric N c e₂ hc hc1)
    (configuration_east_symmetric N c (a * e₁ + (1 - a) * e₂) hc hc1)
    (configuration_east_symmetric_nonneg N c e₁ hc hc1 he₁.le)
    (configuration_east_symmetric_nonneg N c e₂ hc hc1 he₂.le)
    a ha ha1 (configuration_east_symmetric_affine_rate N c e₁ e₂ a hc hc1)
    _ u₁ u₂ um hu₁ hu₂ hum
  unfold configurationEastIAT
  simp_rw [configuration_east_flow_pairing]
  have hv := (configuration_centered_count_variance_pos N c hc hc1).le
  have hd := div_le_div_of_nonneg_right h hv
  simpa only [add_div, mul_div_assoc] using hd

end FiniteSwap
