import FiniteSwap.ConfigurationCountProjection

/-!
# Geometric lower bound for the actual full-East count integral

The harmonic count trial is evaluated under the actual product law and
the actual full East-plus-exchange Dirichlet form. Its covariance equals
its energy. The already proved full-model Poisson existence and spectral
integral formula then give the stronger all-size IAT lower bound.

Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators InnerProductSpace
open MeasureTheory

def configurationHarmonicCount (N : ℕ) : BinaryConfiguration (N + 1) → ℝ :=
  configurationCountLift (harmonicPotential (N + 1))

theorem configuration_harmonic_count_covariance (N : ℕ) (c : ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => centeredConfigurationCount (N + 1) c eta *
        configurationHarmonicCount N eta) =
      ((N + 1 : ℕ) : ℝ) * (1-c) * (1-(1-c)^(N+1)) := by
  have hf : (fun eta => centeredConfigurationCount (N + 1) c eta *
      configurationHarmonicCount N eta) =
      configurationCountLift
        (fun k => ((k : ℝ) - ((N+1 : ℕ) : ℝ) * c) * harmonicPotential (N+1) k) := by
    funext eta
    simp only [centeredConfigurationCount, configurationHarmonicCount,
      configurationCountLift, configuration_nat_count_cast]
  rw [hf, configuration_count_pushforward, binomial_harmonic_poisson_quadratic]

theorem configuration_harmonic_count_energy (N : ℕ) (c epsilon : ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => configurationHarmonicCount N eta *
        -configurationEastGenerator N c epsilon (configurationHarmonicCount N) eta) =
      ((N + 1 : ℕ) : ℝ) * (1-c) * (1-(1-c)^(N+1)) := by
  unfold configurationHarmonicCount
  rw [configuration_east_count_lift_energy]
  have hf : (fun k : ℕ => ((k : ℝ)+1) *
      (harmonicPotential (N+1) (k+1)-harmonicPotential (N+1) k)^2) =
      (fun k : ℕ => (((N+1 : ℕ) : ℝ))^2 * (1 / ((k : ℝ)+1))) := by
    funext k
    rw [harmonicPotential_forward]
    have hk : (k : ℝ)+1 ≠ 0 := by positivity
    field_simp [hk]
    <;> ring
  rw [hf, binomialExpectation_mul_const]
  calc
    _ = ((N+1 : ℕ) : ℝ) * (1-c) *
        (((N+1 : ℕ) : ℝ) * c *
          binomialExpectation N c (fun k => 1 / ((k : ℝ)+1))) := by ring
    _ = _ := by rw [binomial_reciprocal_moment]

/-- The harmonic count witness has equal source covariance and full-model
energy, independently of the adjacent exchange rate. -/
theorem configuration_harmonic_count_trial_identity (N : ℕ) (c epsilon : ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => centeredConfigurationCount (N + 1) c eta *
        configurationHarmonicCount N eta) =
    configurationExpectation (N + 1) c
      (fun eta => configurationHarmonicCount N eta *
        -configurationEastGenerator N c epsilon (configurationHarmonicCount N) eta) := by
  rw [configuration_harmonic_count_covariance, configuration_harmonic_count_energy]

theorem one_sub_pow_mul_linear_le_one (N : ℕ) (c : ℝ) (hc1 : c ≤ 1) :
    (1-c)^N * (1+(N : ℝ)*c) ≤ 1 := by
  have hq : 0 ≤ 1-c := sub_nonneg.mpr hc1
  induction N with
  | zero => simp
  | succ N ih =>
      have hstep : (1-c) * (1+((N : ℝ)+1)*c) ≤ 1+(N : ℝ)*c := by
        have hsq := mul_nonneg (show (0 : ℝ) ≤ (N : ℝ)+1 by positivity) (sq_nonneg c)
        nlinarith
      calc
        _ = (1-c)^N * ((1-c) * (1+((N : ℝ)+1)*c)) := by
          rw [pow_succ]
          push_cast
          ring
        _ ≤ (1-c)^N * (1+(N : ℝ)*c) :=
          mul_le_mul_of_nonneg_left hstep (pow_nonneg hq N)
        _ ≤ 1 := ih

/-- The new geometric expression is at least the previous count-energy
lower bound throughout the physical density range. -/
theorem count_energy_lower_le_geometric (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1) :
    ((N : ℝ)+1)/(1+(N : ℝ)*c) ≤ (1-(1-c)^(N+1))/c := by
  have hq : 0 ≤ 1-c := sub_nonneg.mpr hc1.le
  have hp : (1-c)^(N+1) * (1+(N : ℝ)*c) ≤ 1-c := by
    calc
      _ = (1-c) * ((1-c)^N * (1+(N : ℝ)*c)) := by rw [pow_succ]; ring
      _ ≤ (1-c) * 1 := mul_le_mul_of_nonneg_left
        (one_sub_pow_mul_linear_le_one N c hc1.le) hq
      _ = 1-c := mul_one _
  have hd : 0 < 1+(N : ℝ)*c := by positivity
  apply (div_le_div_iff₀ hd hc).mpr
  nlinarith

/-- The actual full-model improper integral dominates the exact averaged
count expression. All premises are physical parameter restrictions. -/
theorem configuration_east_iat_geometric_lower (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (he : 0 < epsilon) :
    (1-(1-c)^(N+1)) / c ≤ configurationEastIAT N c epsilon hc hc1 := by
  let pi := configurationWeight (N+1) c
  let f := weightVector pi (centeredConfigurationCount (N+1) c)
  let v := weightVector pi (configurationHarmonicCount N)
  let H := configurationEastSymmetricOperator N c epsilon
  let hH := configuration_east_symmetric N c epsilon hc hc1
  obtain ⟨u, hu⟩ := configuration_east_poisson_exists N c epsilon hc hc1 he
  have hu' : H (weightVector pi u) = f :=
    conjugatedWeightedOperator_poisson pi (configurationEastOperator N c epsilon)
      (configuration_weight_pos _ c hc hc1) _ u hu
  have hp : inner ℝ f v =
      ((N+1 : ℕ) : ℝ) * (1-c) * (1-(1-c)^(N+1)) := by
    rw [weightVector_inner pi (fun eta => (configuration_weight_pos _ c hc hc1 eta).le),
      configuration_weighted_pairing]
    exact configuration_harmonic_count_covariance N c
  have hv : inner ℝ v (H v) =
      ((N+1 : ℕ) : ℝ) * (1-c) * (1-(1-c)^(N+1)) := by
    unfold H v configurationEastSymmetricOperator
    rw [conjugatedWeightedOperator_pairing _ _ (configuration_weight_pos _ c hc hc1),
      unweight_weightVector _ (configuration_weight_pos _ c hc hc1),
      configuration_weighted_pairing]
    exact configuration_harmonic_count_energy N c epsilon
  have htrial := operator_poisson_variational_le H hH
    (configuration_east_symmetric_nonneg N c epsilon hc hc1 he.le)
    f (weightVector pi u) v hu'
  rw [hp, hv] at htrial
  have hI : ((N+1 : ℕ) : ℝ) * (1-c) * (1-(1-c)^(N+1)) ≤
      (∫ t : ℝ in Set.Ioi 0, inner ℝ f (spectralFlow H hH t f)) := by
    rw [spectral_poisson_integral_of_solution H hH
      (configuration_east_symmetric_nonneg N c epsilon hc hc1 he.le)
      f (weightVector pi u) hu']
    linarith
  unfold configurationEastIAT
  simp_rw [configuration_east_flow_pairing]
  have hvar : configurationExpectation (N+1) c
      (fun eta => (centeredConfigurationCount (N+1) c eta)^2) =
      ((N+1 : ℕ) : ℝ) * c * (1-c) := by
    unfold centeredConfigurationCount
    exact configuration_count_variance (N+1) c
  rw [hvar]
  have hq : 0 < 1-c := sub_pos.mpr hc1
  have hpos : 0 < ((N+1 : ℕ) : ℝ) * c * (1-c) := by positivity
  apply (le_div_iff₀ hpos).mpr
  calc
    _ = ((N+1 : ℕ) : ℝ) * (1-c) * (1-(1-c)^(N+1)) := by
      field_simp [ne_of_gt hc]
      <;> ring
    _ ≤ _ := hI

/-- The stronger completed full-model bracket. -/
theorem configuration_east_iat_geometric_bounds (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (he : 0 < epsilon) :
    (1-(1-c)^(N+1)) / c ≤ configurationEastIAT N c epsilon hc hc1 ∧
    configurationEastIAT N c epsilon hc hc1 ≤
      ((N : ℝ)+1) + (N : ℝ) * (2*((N : ℝ)+1)-1)/(6*epsilon) :=
  ⟨configuration_east_iat_geometric_lower N c epsilon hc hc1 he,
    configuration_east_iat_upper N c epsilon hc hc1 he⟩

end FiniteSwap
