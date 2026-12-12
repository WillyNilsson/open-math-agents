import FiniteSwap.FullEastGeometricLower

/-!
# Actual finite-model dilute limit and density supremum

The actual reservoir Poisson potential supplies a full-East variational
trial. Its additional facilitated energy is exactly linear in density after
variance normalization. This proves an explicit dilute error bound, the
zero-density limit, and the density supremum without a density-monotonicity
assumption. Research and formalization: ChatGPT. Direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators InnerProductSpace Topology
open MeasureTheory Filter

def configurationDensityEnvelope (N : ℕ) (epsilon : ℝ) : ℝ :=
  ((N : ℝ) + 1) + (N : ℝ) * (2 * ((N : ℝ) + 1) - 1) / (6 * epsilon)

def configurationDiluteSlope (N : ℕ) (epsilon : ℝ) : ℝ :=
  (∑ i : Fin N, (killedLifetime (N + 1) epsilon i.succ.val)^2) / ((N : ℝ) + 1)

theorem configuration_dilute_slope_nonneg (N : ℕ) (epsilon : ℝ) :
    0 ≤ configurationDiluteSlope N epsilon := by
  unfold configurationDiluteSlope
  positivity

theorem configuration_linear_difference {N : ℕ} (c : ℝ)
    (t : Fin N → ℝ) (i : Fin N) (eta : BinaryConfiguration N) :
    configurationDifference i (configurationLinear c t) eta = t i := by
  have ht := configuration_linear_update c t eta i true
  have hf := configuration_linear_update c t eta i false
  unfold configurationDifference
  cases hbit : eta i <;> simp [binaryValue, hbit] at ht hf <;> linarith

theorem configuration_east_linear_added_energy (N : ℕ) (c epsilon : ℝ)
    (t : Fin (N + 1) → ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => configurationLinear c t eta *
        -configurationEastGenerator N c epsilon (configurationLinear c t) eta) =
    configurationExpectation (N + 1) c
      (fun eta => configurationLinear c t eta *
        -configurationReservoirGenerator N c epsilon (configurationLinear c t) eta) +
      c^2 * (1-c) * ∑ i : Fin N, (t i.succ)^2 := by
  rw [configuration_east_dirichlet]
  simp_rw [configuration_linear_difference]
  have he : ∀ i : Fin N,
      configurationExpectation (N + 1) c
        (fun eta => binaryValue (eta i.castSucc) * (t i.succ)^2) = c * (t i.succ)^2 := by
    intro i
    rw [show (fun eta : BinaryConfiguration (N + 1) =>
        binaryValue (eta i.castSucc) * (t i.succ)^2) =
        (fun eta => (t i.succ)^2 * binaryValue (eta i.castSucc)) by funext eta; ring]
    rw [configuration_expectation_smul, configuration_expectation_bit]
    ring
  simp_rw [he]
  rw [← Finset.mul_sum]
  ring

theorem configuration_east_reservoir_trial_energy (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (he : epsilon ≠ 0) :
    inner ℝ
      (weightVector (configurationWeight (N + 1) c) (configurationReservoirPotential N c epsilon))
      (configurationEastSymmetricOperator N c epsilon
        (weightVector (configurationWeight (N + 1) c) (configurationReservoirPotential N c epsilon))) =
    inner ℝ
      (weightVector (configurationWeight (N + 1) c) (centeredConfigurationCount (N + 1) c))
      (weightVector (configurationWeight (N + 1) c) (configurationReservoirPotential N c epsilon)) +
    c^2 * (1-c) * ∑ i : Fin N, (killedLifetime (N + 1) epsilon i.succ.val)^2 := by
  unfold configurationEastSymmetricOperator
  rw [conjugatedWeightedOperator_pairing _ _ (configuration_weight_pos _ c hc hc1),
    unweight_weightVector _ (configuration_weight_pos _ c hc hc1),
    configuration_weighted_pairing,
    weightVector_inner _ (fun eta => (configuration_weight_pos _ c hc hc1 eta).le),
    configuration_weighted_pairing]
  change configurationExpectation (N + 1) c
      (fun eta => configurationReservoirPotential N c epsilon eta *
        -configurationEastGenerator N c epsilon (configurationReservoirPotential N c epsilon) eta) = _
  unfold configurationReservoirPotential
  rw [configuration_east_linear_added_energy]
  congr 1
  congr 1
  funext eta
  have hp := configuration_reservoir_poisson N c epsilon he eta
  change -configurationReservoirGenerator N c epsilon
    (configurationLinear c (fun i => killedLifetime (N + 1) epsilon i.val)) eta =
    configurationCount eta - ((N : ℝ) + 1)*c at hp
  rw [hp]
  simp only [centeredConfigurationCount, Nat.cast_add, Nat.cast_one]
  ring

theorem configuration_reservoir_trial_normalized_pairing (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (he : epsilon ≠ 0) :
    inner ℝ
      (weightVector (configurationWeight (N + 1) c) (centeredConfigurationCount (N + 1) c))
      (weightVector (configurationWeight (N + 1) c) (configurationReservoirPotential N c epsilon)) /
      (((N : ℝ)+1)*c*(1-c)) = configurationDensityEnvelope N epsilon := by
  rw [weightVector_inner _ (fun eta => (configuration_weight_pos _ c hc hc1 eta).le),
    configuration_weighted_pairing]
  have h := configuration_reservoir_poisson_value N c epsilon hc hc1 he
  unfold configurationReservoirPoissonValue at h
  rw [configuration_count_variance] at h
  simpa only [centeredConfigurationCount, configurationDensityEnvelope,
    Nat.cast_add, Nat.cast_one] using h

/-- The actual IAT lies within an explicit linear-density error of the
reservoir expression, at every physical density and every positive rate. -/
theorem configuration_east_iat_dilute_bounds (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (he : 0 < epsilon) :
    configurationDensityEnvelope N epsilon - c * configurationDiluteSlope N epsilon ≤
      configurationEastIAT N c epsilon hc hc1 ∧
    configurationEastIAT N c epsilon hc hc1 ≤ configurationDensityEnvelope N epsilon := by
  refine ⟨?_, configuration_east_iat_upper N c epsilon hc hc1 he⟩
  let pi := configurationWeight (N + 1) c
  let f := weightVector pi (centeredConfigurationCount (N + 1) c)
  let v := weightVector pi (configurationReservoirPotential N c epsilon)
  let H := configurationEastSymmetricOperator N c epsilon
  let hH := configuration_east_symmetric N c epsilon hc hc1
  let V : ℝ := ((N : ℝ)+1)*c*(1-c)
  have hV : 0 < V := by dsimp [V]; positivity
  obtain ⟨u, hu⟩ := configuration_east_poisson_exists N c epsilon hc hc1 he
  have hu' : H (weightVector pi u) = f :=
    conjugatedWeightedOperator_poisson pi (configurationEastOperator N c epsilon)
      (configuration_weight_pos _ c hc hc1) _ u hu
  have ht := operator_poisson_variational_le H hH
    (configuration_east_symmetric_nonneg N c epsilon hc hc1 he.le)
    f (weightVector pi u) v hu'
  have henergy : inner ℝ v (H v) = inner ℝ f v +
      c^2 * (1-c) * ∑ i : Fin N, (killedLifetime (N + 1) epsilon i.succ.val)^2 :=
    configuration_east_reservoir_trial_energy N c epsilon hc hc1 (ne_of_gt he)
  rw [henergy] at ht
  have hI : inner ℝ f v -
      c^2 * (1-c) * ∑ i : Fin N, (killedLifetime (N + 1) epsilon i.succ.val)^2 ≤
      ∫ t : ℝ in Set.Ioi 0, inner ℝ f (spectralFlow H hH t f) := by
    rw [spectral_poisson_integral_of_solution H hH
      (configuration_east_symmetric_nonneg N c epsilon hc hc1 he.le)
      f (weightVector pi u) hu']
    linarith
  have hnorm := div_le_div_of_nonneg_right hI hV.le
  have hcov : inner ℝ f v / V = configurationDensityEnvelope N epsilon :=
    configuration_reservoir_trial_normalized_pairing N c epsilon hc hc1 (ne_of_gt he)
  have hcorr : (c^2*(1-c) * ∑ i : Fin N,
      (killedLifetime (N+1) epsilon i.succ.val)^2) / V =
      c * configurationDiluteSlope N epsilon := by
    dsimp [V, configurationDiluteSlope]
    have hn : (N : ℝ)+1 ≠ 0 := by positivity
    have hq : 1-c ≠ 0 := ne_of_gt (sub_pos.mpr hc1)
    field_simp [hn, hq, ne_of_gt hc]
  rw [sub_div, hcov, hcorr] at hnorm
  unfold configurationEastIAT
  simp_rw [configuration_east_flow_pairing]
  have hvar : configurationExpectation (N+1) c
      (fun eta => (centeredConfigurationCount (N+1) c eta)^2) = V := by
    unfold centeredConfigurationCount
    rw [configuration_count_variance]
    simp [V]
  rw [hvar]
  exact hnorm


/-- A total real function used solely to express the one-sided dilute
limit. On the physical open interval it is exactly the actual model IAT. -/
def configurationEastIATByDensity (N : ℕ) (epsilon c : ℝ) : ℝ :=
  if h : 0 < c ∧ c < 1 then configurationEastIAT N c epsilon h.1 h.2 else 0

theorem configuration_east_iat_by_density_eq (N : ℕ) (epsilon c : ℝ)
    (hc : 0 < c) (hc1 : c < 1) :
    configurationEastIATByDensity N epsilon c = configurationEastIAT N c epsilon hc hc1 := by
  simp [configurationEastIATByDensity, hc, hc1]

/-- The actual fixed-size dilute limit at every positive exchange rate. -/
theorem configuration_east_iat_dilute_limit (N : ℕ) (epsilon : ℝ)
    (he : 0 < epsilon) :
    Tendsto (configurationEastIATByDensity N epsilon) (𝓝[>] (0 : ℝ))
      (𝓝 (configurationDensityEnvelope N epsilon)) := by
  have hid : Tendsto (fun c : ℝ => c) (𝓝[>] (0 : ℝ)) (𝓝 0) :=
    tendsto_nhdsWithin_of_tendsto_nhds tendsto_id
  have hlo : Tendsto (fun c : ℝ => configurationDensityEnvelope N epsilon -
      c * configurationDiluteSlope N epsilon) (𝓝[>] (0 : ℝ))
      (𝓝 (configurationDensityEnvelope N epsilon)) := by
    simpa using tendsto_const_nhds.sub (hid.mul_const (configurationDiluteSlope N epsilon))
  have hunit : ∀ᶠ c : ℝ in 𝓝[>] (0 : ℝ), 0 < c ∧ c < 1 := by
    filter_upwards [self_mem_nhdsWithin,
      (gt_mem_nhds (show (0 : ℝ) < 1 by norm_num)).filter_mono nhdsWithin_le_nhds]
      with c hc hc1
    exact ⟨hc, hc1⟩
  apply tendsto_of_tendsto_of_tendsto_of_le_of_le' hlo tendsto_const_nhds
  · filter_upwards [hunit] with c hc
    rw [configuration_east_iat_by_density_eq N epsilon c hc.1 hc.2]
    exact (configuration_east_iat_dilute_bounds N c epsilon hc.1 hc.2 he).1
  · filter_upwards [hunit] with c hc
    rw [configuration_east_iat_by_density_eq N epsilon c hc.1 hc.2]
    exact (configuration_east_iat_dilute_bounds N c epsilon hc.1 hc.2 he).2

/-- All actual IAT values as the physical density varies, with size and
exchange rate held fixed. -/
def configurationEastDensityValues (N : ℕ) (epsilon : ℝ) : Set ℝ :=
  {x | ∃ c : ℝ, ∃ hc : 0 < c, ∃ hc1 : c < 1,
    x = configurationEastIAT N c epsilon hc hc1}

theorem configuration_east_density_values_nonempty (N : ℕ) (epsilon : ℝ) :
    (configurationEastDensityValues N epsilon).Nonempty := by
  exact ⟨configurationEastIAT N (1/2) epsilon (by norm_num) (by norm_num),
    1/2, by norm_num, by norm_num, rfl⟩

/-- The reservoir expression is the least upper bound over every physical
density. No monotonicity of the IAT in density is assumed. -/
theorem configuration_east_density_envelope_isLUB (N : ℕ) (epsilon : ℝ)
    (he : 0 < epsilon) :
    IsLUB (configurationEastDensityValues N epsilon)
      (configurationDensityEnvelope N epsilon) := by
  constructor
  · rintro x ⟨c, hc, hc1, rfl⟩
    exact configuration_east_iat_upper N c epsilon hc hc1 he
  · intro y hy
    apply le_of_forall_pos_le_add
    intro d hd
    let D := configurationDiluteSlope N epsilon
    let c : ℝ := min (1/2) (d / (2*(D+1)))
    have hD : 0 ≤ D := configuration_dilute_slope_nonneg N epsilon
    have hden : 0 < 2*(D+1) := by positivity
    have hc : 0 < c := lt_min (by norm_num) (div_pos hd hden)
    have hc1 : c < 1 := lt_of_le_of_lt (min_le_left _ _) (by norm_num)
    have hmul : c * (2*(D+1)) ≤ d :=
      (le_div_iff₀ hden).mp (min_le_right (1/2) (d/(2*(D+1))))
    have hcd : c*D ≤ d := by nlinarith [mul_nonneg hc.le hD]
    have hu : configurationEastIAT N c epsilon hc hc1 ≤ y :=
      hy ⟨c, hc, hc1, rfl⟩
    have hl := (configuration_east_iat_dilute_bounds N c epsilon hc hc1 he).1
    change configurationDensityEnvelope N epsilon - c*D ≤ _ at hl
    linarith

/-- Exact density supremum of the actual finite-model integrated
correlation, at every positive exchange rate. -/
theorem configuration_east_density_supremum (N : ℕ) (epsilon : ℝ)
    (he : 0 < epsilon) :
    sSup (configurationEastDensityValues N epsilon) =
      ((N : ℝ)+1) + (N : ℝ)*(2*((N : ℝ)+1)-1)/(6*epsilon) :=
  (configuration_east_density_envelope_isLUB N epsilon he).csSup_eq
    (configuration_east_density_values_nonempty N epsilon)

end FiniteSwap
