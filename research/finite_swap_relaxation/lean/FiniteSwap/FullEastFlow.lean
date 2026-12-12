import FiniteSwap.FullEastCountEnergy
import FiniteSwap.OperatorComparison

/-!
# Actual full East-plus-swaps flow and integrated count correlation

The full transition generator is connected to its original-coordinate flow.
Reservoir energy domination supplies actual Poisson existence and correlation
integrability. The final bounds concern the genuine improper count integral.

Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators InnerProductSpace
open MeasureTheory

/-- The configuration-coordinate flow obtained from the spectral theorem
for the square-root conjugate of the actual generator. -/
def configurationEastFlow (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (t : ℝ)
    (f : BinaryConfiguration (N + 1) → ℝ) : BinaryConfiguration (N + 1) → ℝ :=
  unweightVector (configurationWeight (N + 1) c)
    (spectralFlow (configurationEastSymmetricOperator N c epsilon)
      (configuration_east_symmetric N c epsilon hc hc1) t
      (weightVector (configurationWeight (N + 1) c) f))

theorem configuration_east_flow_zero (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (f : BinaryConfiguration (N + 1) → ℝ) :
    configurationEastFlow N c epsilon hc hc1 0 f = f := by
  unfold configurationEastFlow
  rw [spectralFlow_zero, unweight_weightVector _ (configuration_weight_pos _ c hc hc1)]

theorem configuration_east_flow_semigroup (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (s t : ℝ)
    (f : BinaryConfiguration (N + 1) → ℝ) :
    configurationEastFlow N c epsilon hc hc1 (s + t) f =
      configurationEastFlow N c epsilon hc hc1 s
        (configurationEastFlow N c epsilon hc hc1 t f) := by
  unfold configurationEastFlow
  rw [spectralFlow_semigroup, weight_unweightVector _ (configuration_weight_pos _ c hc hc1)]

/-- The physical-coordinate flow solves the ODE for the actual specified
East facilitated-flip and adjacent-exchange transition generator. -/
theorem configuration_east_flow_hasDerivAt (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (f : BinaryConfiguration (N + 1) → ℝ) (t : ℝ) :
    HasDerivAt (fun s => configurationEastFlow N c epsilon hc hc1 s f)
      (configurationEastGenerator N c epsilon
        (configurationEastFlow N c epsilon hc hc1 t f)) t := by
  let pi := configurationWeight (N + 1) c
  let H := configurationEastSymmetricOperator N c epsilon
  let hH := configuration_east_symmetric N c epsilon hc hc1
  let v := spectralFlow H hH t (weightVector pi f)
  have hd := (unweightLinearMap pi).toContinuousLinearMap.hasFDerivAt.comp_hasDerivAt t
    (spectralFlow_hasDerivAt H hH (weightVector pi f) t)
  change HasDerivAt (fun s => unweightVector pi (spectralFlow H hH s (weightVector pi f)))
    (unweightVector pi (-H v)) t at hd
  have hv : unweightVector pi (-H v) =
      configurationEastGenerator N c epsilon (unweightVector pi v) := by
    funext eta
    change -(Real.sqrt (pi eta) *
      -configurationEastGenerator N c epsilon (unweightVector pi v) eta) /
        Real.sqrt (pi eta) =
      configurationEastGenerator N c epsilon (unweightVector pi v) eta
    have hs : Real.sqrt (pi eta) ≠ 0 :=
      ne_of_gt (Real.sqrt_pos.mpr (configuration_weight_pos (N + 1) c hc hc1 eta))
    field_simp [hs]
    <;> ring
  rw [hv] at hd
  exact hd

theorem configuration_east_flow_pairing (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (t : ℝ)
    (f g : BinaryConfiguration (N + 1) → ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => f eta * configurationEastFlow N c epsilon hc hc1 t g eta) =
      inner ℝ (weightVector (configurationWeight (N + 1) c) f)
        (spectralFlow (configurationEastSymmetricOperator N c epsilon)
          (configuration_east_symmetric N c epsilon hc hc1) t
          (weightVector (configurationWeight (N + 1) c) g)) := by
  rw [← configuration_weighted_pairing]
  rw [← weightVector_inner (configurationWeight (N + 1) c)
    (fun eta => (configuration_weight_pos (N + 1) c hc hc1 eta).le)]
  unfold configurationEastFlow
  rw [weight_unweightVector _ (configuration_weight_pos _ c hc hc1)]


/-- A solution of the actual full-configuration Poisson equation exists;
its existence follows from the proved reservoir form comparison. -/
theorem configuration_east_poisson_exists (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (he : 0 < epsilon) :
    ∃ u : BinaryConfiguration (N + 1) → ℝ,
      configurationEastOperator N c epsilon u = centeredConfigurationCount (N + 1) c := by
  let pi := configurationWeight (N + 1) c
  obtain ⟨v, hv⟩ := operator_poisson_exists_of_energy_le
    (configurationReservoirSymmetricOperator N c epsilon)
    (configurationEastSymmetricOperator N c epsilon)
    (configuration_reservoir_symmetric N c epsilon hc hc1)
    (configuration_east_symmetric N c epsilon hc hc1)
    (configuration_reservoir_symmetric_nonneg N c epsilon hc hc1 he.le)
    (configuration_east_symmetric_energy_domination N c epsilon hc hc1)
    (weightVector pi (centeredConfigurationCount (N + 1) c))
    (weightVector pi (configurationReservoirPotential N c epsilon))
    (configuration_reservoir_symmetric_poisson N c epsilon hc hc1 (ne_of_gt he))
  refine ⟨unweightVector pi v, ?_⟩
  have h := congrArg (unweightVector pi) hv
  change unweightVector pi
    (weightVector pi (configurationEastOperator N c epsilon (unweightVector pi v))) =
    unweightVector pi (weightVector pi (centeredConfigurationCount (N + 1) c)) at h
  simpa only [unweight_weightVector pi (configuration_weight_pos _ c hc hc1)] using h

theorem configuration_east_correlation_integrable (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (he : 0 < epsilon) :
    IntegrableOn (fun t : ℝ => configurationExpectation (N + 1) c
      (fun eta => centeredConfigurationCount (N + 1) c eta *
        configurationEastFlow N c epsilon hc hc1 t
          (centeredConfigurationCount (N + 1) c) eta)) (Set.Ioi 0) := by
  simp_rw [configuration_east_flow_pairing]
  exact spectral_correlation_integrable_of_energy_le
    (configurationReservoirSymmetricOperator N c epsilon)
    (configurationEastSymmetricOperator N c epsilon)
    (configuration_reservoir_symmetric N c epsilon hc hc1)
    (configuration_east_symmetric N c epsilon hc hc1)
    (configuration_reservoir_symmetric_nonneg N c epsilon hc hc1 he.le)
    (configuration_east_symmetric_energy_domination N c epsilon hc hc1)
    _ _ (configuration_reservoir_symmetric_poisson N c epsilon hc hc1 (ne_of_gt he))

/-- Normalized actual improper correlation for the full East generator. -/
def configurationEastIAT (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) : ℝ :=
  (∫ t : ℝ in Set.Ioi 0, configurationExpectation (N + 1) c
    (fun eta => centeredConfigurationCount (N + 1) c eta *
      configurationEastFlow N c epsilon hc hc1 t
        (centeredConfigurationCount (N + 1) c) eta)) /
  configurationExpectation (N + 1) c
    (fun eta => (centeredConfigurationCount (N + 1) c eta)^2)

theorem configuration_east_iat_le_reservoir (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (he : 0 < epsilon) :
    configurationEastIAT N c epsilon hc hc1 ≤
      configurationReservoirIAT N c epsilon hc hc1 := by
  unfold configurationEastIAT configurationReservoirIAT
  apply div_le_div_of_nonneg_right
  · simp_rw [configuration_east_flow_pairing, configuration_reservoir_flow_pairing]
    exact spectral_integral_mono_of_energy_le
      (configurationReservoirSymmetricOperator N c epsilon)
      (configurationEastSymmetricOperator N c epsilon)
      (configuration_reservoir_symmetric N c epsilon hc hc1)
      (configuration_east_symmetric N c epsilon hc hc1)
      (configuration_reservoir_symmetric_nonneg N c epsilon hc hc1 he.le)
      (configuration_east_symmetric_energy_domination N c epsilon hc hc1)
      _ _ (configuration_reservoir_symmetric_poisson N c epsilon hc hc1 (ne_of_gt he))
  · exact configuration_expectation_nonneg (N + 1) c hc.le hc1.le _
      (fun eta => sq_nonneg _)

/-- End-to-end reservoir bound for the full physical East-plus-swaps IAT. -/
theorem configuration_east_iat_upper (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (he : 0 < epsilon) :
    configurationEastIAT N c epsilon hc hc1 ≤
      ((N : ℝ) + 1) + (N : ℝ) * (2 * ((N : ℝ) + 1) - 1) / (6 * epsilon) := by
  have h := configuration_east_iat_le_reservoir N c epsilon hc hc1 he
  rw [configuration_reservoir_iat_exact N c epsilon hc hc1 he] at h
  exact h

theorem configuration_centered_count_variance_pos (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1) :
    0 < configurationExpectation (N + 1) c
      (fun eta => (centeredConfigurationCount (N + 1) c eta)^2) := by
  unfold centeredConfigurationCount
  rw [configuration_count_variance]
  exact mul_pos (mul_pos (by positivity) hc) (sub_pos.mpr hc1)

theorem configuration_centered_count_vector_norm (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1) :
    inner ℝ (weightVector (configurationWeight (N + 1) c)
      (centeredConfigurationCount (N + 1) c))
      (weightVector (configurationWeight (N + 1) c)
        (centeredConfigurationCount (N + 1) c)) =
      ((N : ℝ) + 1) * c * (1 - c) := by
  rw [weightVector_inner _ (fun eta => (configuration_weight_pos _ c hc hc1 eta).le),
    configuration_weighted_pairing]
  simp only [← pow_two]
  unfold centeredConfigurationCount
  rw [configuration_count_variance]
  norm_num

/-- The exact count energy supplies the all-size lower bound for the
actual full-East improper correlation integral. -/
theorem configuration_east_iat_lower (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (he : 0 < epsilon) :
    ((N : ℝ) + 1) / (1 + (N : ℝ) * c) ≤
      configurationEastIAT N c epsilon hc hc1 := by
  let pi := configurationWeight (N + 1) c
  let f := weightVector pi (centeredConfigurationCount (N + 1) c)
  let H := configurationEastSymmetricOperator N c epsilon
  let hH := configuration_east_symmetric N c epsilon hc hc1
  obtain ⟨u, hu⟩ := configuration_east_poisson_exists N c epsilon hc hc1 he
  have hu' : H (weightVector pi u) = f :=
    conjugatedWeightedOperator_poisson pi (configurationEastOperator N c epsilon)
      (configuration_weight_pos _ c hc hc1) _ u hu
  have hnorm : inner ℝ f f = ((N : ℝ) + 1) * c * (1 - c) :=
    configuration_centered_count_vector_norm N c hc hc1
  have henergy : inner ℝ f (H f) = c * (1 - c) * (1 + (N : ℝ) * c) :=
    configuration_east_symmetric_count_energy N c epsilon hc hc1
  have hq : 0 < 1 - c := sub_pos.mpr hc1
  have hd : 0 < 1 + (N : ℝ) * c := by positivity
  have hn : 0 < (N : ℝ) + 1 := by positivity
  have hv : 0 < ((N : ℝ) + 1) * c * (1 - c) := mul_pos (mul_pos hn hc) hq
  have hpos : 0 < inner ℝ f (H f) := by rw [henergy]; positivity
  have h := spectral_integral_lower_of_poisson H hH
    (configuration_east_symmetric_nonneg N c epsilon hc hc1 he.le)
    f (weightVector pi u) hu' hpos
  rw [hnorm, henergy] at h
  unfold configurationEastIAT
  simp_rw [configuration_east_flow_pairing]
  have hvar : configurationExpectation (N + 1) c
      (fun eta => (centeredConfigurationCount (N + 1) c eta)^2) =
      ((N : ℝ) + 1) * c * (1 - c) := by
    unfold centeredConfigurationCount
    rw [configuration_count_variance]
    norm_num
  rw [hvar]
  apply (le_div_iff₀ hv).mpr
  calc
    _ = (((N : ℝ) + 1) * c * (1 - c)) ^ 2 /
        (c * (1 - c) * (1 + (N : ℝ) * c)) := by
      field_simp [ne_of_gt hc, ne_of_gt hq, ne_of_gt hd]
      <;> ring
    _ ≤ _ := h

/-- A two-sided statement with the actual generator, original-coordinate
semigroup, and normalized improper integral all connected in Lean. N+1
is the physical number of sites. -/
theorem configuration_east_iat_bounds (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (he : 0 < epsilon) :
    ((N : ℝ) + 1) / (1 + (N : ℝ) * c) ≤
      configurationEastIAT N c epsilon hc hc1 ∧
    configurationEastIAT N c epsilon hc hc1 ≤
      ((N : ℝ) + 1) + (N : ℝ) * (2 * ((N : ℝ) + 1) - 1) / (6 * epsilon) :=
  ⟨configuration_east_iat_lower N c epsilon hc hc1 he,
    configuration_east_iat_upper N c epsilon hc hc1 he⟩

end FiniteSwap
