import FiniteSwap.ConfigurationExchangeKernel
import FiniteSwap.CountHarmonicOrthogonality
import FiniteSwap.FastRateLimit

/-!
# Actual finite East-model fast-exchange limit

The exchange kernel is proved to consist of count observables. The harmonic
residual is proved orthogonal to that kernel and hence has an actual exchange
Poisson corrector. The generic residual bound then supplies both a finite-size
O(1/epsilon) estimate and convergence of the actual normalized correlation.
Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators InnerProductSpace Topology
open MeasureTheory Filter

theorem configuration_exchange_poisson_of_count_orthogonal (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1)
    (r : BinaryConfiguration (N + 1) → ℝ)
    (hr : ∀ h : ℕ → ℝ, weightedPairing (configurationWeight (N + 1) c)
      (configurationCountLift h) r = 0) :
    ∃ w : EuclideanSpace ℝ (BinaryConfiguration (N + 1)),
      configurationExchangeSymmetricOperator N c w =
        weightVector (configurationWeight (N + 1) c) r := by
  let B := configurationExchangeSymmetricOperator N c
  let pi := configurationWeight (N + 1) c
  have ho : weightVector pi r ∈ B.kerᗮ := by
    rw [Submodule.mem_orthogonal]
    intro v hv
    obtain ⟨h, hh⟩ := configuration_exchange_kernel_count_lift N c hc hc1 v hv
    rw [hh, weightVector_inner pi (fun eta => (configuration_weight_pos _ c hc hc1 eta).le)]
    exact hr h
  rw [LinearMap.orthogonal_ker, (configuration_exchange_symmetric N c hc hc1).adjoint_eq] at ho
  exact ho

/-- Existence of an actual exchange corrector for the actual harmonic
full-generator residual follows from proved count-fiber orthogonality. -/
theorem configuration_harmonic_exchange_corrector_exists (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1) :
    ∃ w : EuclideanSpace ℝ (BinaryConfiguration (N + 1)),
      configurationExchangeSymmetricOperator N c w =
        weightVector (configurationWeight (N + 1) c)
          (centeredConfigurationCount (N + 1) c) -
        configurationEastSymmetricOperator N c 0
          (weightVector (configurationWeight (N + 1) c) (configurationHarmonicCount N)) := by
  obtain ⟨w, hw⟩ := configuration_exchange_poisson_of_count_orthogonal N c hc hc1
    (centeredConfigurationCount (N + 1) c -
      configurationEastOperator N c 0 (configurationHarmonicCount N))
    (configuration_harmonic_residual_weighted_orthogonal_count N c 0)
  refine ⟨w, ?_⟩
  rw [hw]
  unfold configurationEastSymmetricOperator
  rw [conjugatedWeightedOperator_weightVector _ _ (configuration_weight_pos _ c hc hc1)]
  exact (weightLinearMap (configurationWeight (N + 1) c)).map_sub _ _

theorem configuration_harmonic_corrector_all_rates (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1)
    (w : EuclideanSpace ℝ (BinaryConfiguration (N + 1)))
    (hw : configurationExchangeSymmetricOperator N c w =
      weightVector (configurationWeight (N + 1) c) (centeredConfigurationCount (N + 1) c) -
      configurationEastSymmetricOperator N c 0
        (weightVector (configurationWeight (N + 1) c) (configurationHarmonicCount N)))
    (epsilon : ℝ) :
    configurationEastSymmetricOperator N c epsilon
      (weightVector (configurationWeight (N + 1) c) (configurationHarmonicCount N)) =
    weightVector (configurationWeight (N + 1) c) (centeredConfigurationCount (N + 1) c) -
      configurationExchangeSymmetricOperator N c w := by
  rw [hw]
  unfold configurationHarmonicCount
  rw [configuration_east_count_lift_rate_independent N c epsilon hc hc1]
  abel

theorem configuration_harmonic_weighted_pairing (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1) :
    inner ℝ
      (weightVector (configurationWeight (N + 1) c) (centeredConfigurationCount (N + 1) c))
      (weightVector (configurationWeight (N + 1) c) (configurationHarmonicCount N)) =
    ((N + 1 : ℕ) : ℝ) * (1-c) * (1-(1-c)^(N+1)) := by
  rw [weightVector_inner _ (fun eta => (configuration_weight_pos _ c hc hc1 eta).le),
    configuration_weighted_pairing]
  exact configuration_harmonic_count_covariance N c

/-- The actual, unnormalized full-model integral converges at fixed size
and density to the explicitly evaluated harmonic count pairing. -/
theorem configuration_east_integral_fast_swap_limit (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1) :
    Tendsto (fun epsilon : ℝ =>
      ∫ t : ℝ in Set.Ioi 0, configurationExpectation (N + 1) c
        (fun eta => centeredConfigurationCount (N + 1) c eta *
          configurationEastFlow N c epsilon hc hc1 t
            (centeredConfigurationCount (N + 1) c) eta))
      atTop (𝓝 (((N + 1 : ℕ) : ℝ) * (1-c) * (1-(1-c)^(N+1)))) := by
  obtain ⟨w, hw⟩ := configuration_harmonic_exchange_corrector_exists N c hc hc1
  have h := spectral_integral_tendsto_of_exchange_residual
    (configurationEastSymmetricOperator N c) (configurationExchangeSymmetricOperator N c)
    (fun epsilon => configuration_east_symmetric N c epsilon hc hc1)
    (configuration_exchange_symmetric N c hc hc1)
    (configuration_exchange_nonneg N c hc hc1)
    (fun epsilon _ => configuration_exchange_energy_domination N c epsilon hc hc1)
    (weightVector (configurationWeight (N + 1) c) (centeredConfigurationCount (N + 1) c))
    (weightVector (configurationWeight (N + 1) c) (configurationHarmonicCount N)) w
    (configuration_exchange_count_lift_zero N c hc hc1 (harmonicPotential (N + 1)))
    (fun epsilon _ => configuration_harmonic_corrector_all_rates N c hc hc1 w hw epsilon)
  rw [configuration_harmonic_weighted_pairing N c hc hc1] at h
  simpa only [configuration_east_flow_pairing] using h

/-- The fixed-size fast-exchange limit for the actual full-model count IAT.
All final premises are physical size and density restrictions. -/
theorem configuration_east_iat_fast_swap_limit (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1) :
    Tendsto (fun epsilon : ℝ => configurationEastIAT N c epsilon hc hc1)
      atTop (𝓝 ((1-(1-c)^(N+1))/c)) := by
  have h := (configuration_east_integral_fast_swap_limit N c hc hc1).div_const
    (configurationExpectation (N + 1) c
      (fun eta => (centeredConfigurationCount (N + 1) c eta)^2))
  have hvar : configurationExpectation (N+1) c
      (fun eta => (centeredConfigurationCount (N+1) c eta)^2) =
      ((N+1 : ℕ) : ℝ) * c * (1-c) := by
    unfold centeredConfigurationCount
    exact configuration_count_variance (N+1) c
  have hvalue :
      (((N + 1 : ℕ) : ℝ) * (1-c) * (1-(1-c)^(N+1))) /
        configurationExpectation (N + 1) c
          (fun eta => (centeredConfigurationCount (N + 1) c eta)^2) =
      (1-(1-c)^(N+1))/c := by
    rw [hvar]
    have hn : ((N + 1 : ℕ) : ℝ) ≠ 0 := by positivity
    have hq : 1-c ≠ 0 := ne_of_gt (sub_pos.mpr hc1)
    field_simp [hn, hq, ne_of_gt hc]
  rw [hvalue] at h
  exact h

/-- At each fixed physical size and density there is a finite nonnegative
constant bounding the actual excess IAT by C/epsilon at every positive rate.
The constant is obtained from a proved exchange corrector; no sharp formula
or uniformity in size or density is claimed by this declaration. -/
theorem configuration_east_iat_fast_swap_error_bound (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ epsilon : ℝ, 0 < epsilon →
      0 ≤ configurationEastIAT N c epsilon hc hc1 - (1-(1-c)^(N+1))/c ∧
      configurationEastIAT N c epsilon hc hc1 - (1-(1-c)^(N+1))/c ≤ C/epsilon := by
  obtain ⟨w, hw⟩ := configuration_harmonic_exchange_corrector_exists N c hc hc1
  let pi := configurationWeight (N + 1) c
  let B := configurationExchangeSymmetricOperator N c
  let v : ℝ := ((N + 1 : ℕ) : ℝ) * c * (1-c)
  have hv : 0 < v := by
    dsimp [v]
    exact mul_pos (mul_pos (by positivity) hc) (sub_pos.mpr hc1)
  refine ⟨inner ℝ w (B w) / v, div_nonneg
    (configuration_exchange_nonneg N c hc hc1 w) hv.le, ?_⟩
  intro epsilon he
  have hb := spectral_integral_exchange_residual_bounds
    (configurationEastSymmetricOperator N c epsilon) B
    (configuration_east_symmetric N c epsilon hc hc1)
    (configuration_exchange_symmetric N c hc hc1)
    (configuration_exchange_nonneg N c hc hc1) epsilon he
    (configuration_exchange_energy_domination N c epsilon hc hc1)
    (weightVector pi (centeredConfigurationCount (N + 1) c))
    (weightVector pi (configurationHarmonicCount N)) w
    (configuration_exchange_count_lift_zero N c hc hc1 (harmonicPotential (N + 1)))
    (configuration_harmonic_corrector_all_rates N c hc hc1 w hw epsilon)
  have hp := configuration_harmonic_weighted_pairing N c hc hc1
  have hvar : configurationExpectation (N+1) c
      (fun eta => (centeredConfigurationCount (N+1) c eta)^2) = v := by
    unfold centeredConfigurationCount
    exact configuration_count_variance (N+1) c
  have hvalue :
      (((N + 1 : ℕ) : ℝ) * (1-c) * (1-(1-c)^(N+1))) / v =
      (1-(1-c)^(N+1))/c := by
    dsimp [v]
    have hn : ((N + 1 : ℕ) : ℝ) ≠ 0 := by positivity
    have hq : 1-c ≠ 0 := ne_of_gt (sub_pos.mpr hc1)
    field_simp [hn, hq, ne_of_gt hc]
  have hid : configurationEastIAT N c epsilon hc hc1 - (1-(1-c)^(N+1))/c =
      ((∫ t : ℝ in Set.Ioi 0,
        inner ℝ (weightVector pi (centeredConfigurationCount (N + 1) c))
          (spectralFlow (configurationEastSymmetricOperator N c epsilon)
            (configuration_east_symmetric N c epsilon hc hc1) t
            (weightVector pi (centeredConfigurationCount (N + 1) c)))) -
        inner ℝ (weightVector pi (centeredConfigurationCount (N + 1) c))
          (weightVector pi (configurationHarmonicCount N))) / v := by
    unfold configurationEastIAT
    simp_rw [configuration_east_flow_pairing]
    rw [hvar, hp, ← hvalue, sub_div]
  rw [hid]
  constructor
  · exact div_nonneg hb.1 hv.le
  · have hh := div_le_div_of_nonneg_right hb.2 hv.le
    convert hh using 1 <;> ring

end FiniteSwap
