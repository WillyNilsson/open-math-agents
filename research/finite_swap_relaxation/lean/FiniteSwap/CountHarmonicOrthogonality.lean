import FiniteSwap.FullEastGeometricLower

/-!
# Orthogonality of the harmonic count residual

Polarization of the exact count-trial energy identifies the full East
Dirichlet form on two arbitrary count observables. The harmonic forward
difference and the binomial Stein identity then prove that its Poisson
residual is orthogonal to every count function under the actual product
law. No conditional expectation or averaged-generator identity is assumed.

Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators InnerProductSpace

/-- Polarization identifies the actual full-generator cross form for any
two count-only observables. The exchange part vanishes identically. -/
theorem configuration_east_count_lift_bilinear (N : ℕ) (c epsilon : ℝ)
    (h g : ℕ → ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => configurationCountLift h eta *
        -configurationEastGenerator N c epsilon (configurationCountLift g) eta) =
      c * (1-c) * binomialExpectation N c
        (fun k => ((k : ℝ)+1) * (h (k+1)-h k) * (g (k+1)-g k)) := by
  have hs := configuration_east_count_lift_energy N c epsilon
    (fun k => h k + g k)
  have hh := configuration_east_count_lift_energy N c epsilon h
  have hg := configuration_east_count_lift_energy N c epsilon g
  have hlift : (configurationCountLift (N := N+1) (fun k => h k + g k)) =
      (fun eta => configurationCountLift h eta + configurationCountLift g eta) := rfl
  rw [hlift] at hs
  simp_rw [configuration_east_add, neg_add, mul_add, add_mul,
    configuration_expectation_add] at hs
  rw [configuration_east_negative_symmetric N c epsilon
    (configurationCountLift g) (configurationCountLift h)] at hs
  have hexpand : (fun k : ℕ => (k : ℝ) *
      (h (k+1)+g (k+1)-(h k+g k))^2 +
      1 * (h (k+1)+g (k+1)-(h k+g k))^2) =
      (fun k : ℕ => ((k : ℝ)+1) * (h (k+1)-h k)^2 +
        2 * (((k : ℝ)+1) * (h (k+1)-h k) * (g (k+1)-g k)) +
        ((k : ℝ)+1) * (g (k+1)-g k)^2) := by
    funext k
    ring
  rw [hexpand, binomialExpectation_add, binomialExpectation_add,
    binomialExpectation_mul_const] at hs
  nlinarith [hh, hg]

/-- The actual centered-count covariance against any count observable is
the binomial Stein expression obtained from the proved pushforward law. -/
theorem configuration_centered_count_lift_pairing (N : ℕ) (c : ℝ)
    (h : ℕ → ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => configurationCountLift h eta *
        centeredConfigurationCount (N+1) c eta) =
      ((N+1 : ℕ) : ℝ) * c * (1-c) *
        binomialExpectation N c (fun k => h (k+1)-h k) := by
  have hf : (fun eta => configurationCountLift h eta *
      centeredConfigurationCount (N+1) c eta) =
      configurationCountLift
        (fun k => ((k : ℝ) - ((N+1 : ℕ) : ℝ) * c) * h k) := by
    funext eta
    simp only [centeredConfigurationCount, configurationCountLift,
      configuration_nat_count_cast]
    ring
  rw [hf, configuration_count_pushforward, binomial_centered_stein]

/-- Every count observable annihilates the actual harmonic Poisson
residual. This is a bilinear statement, stronger than equality of the
single harmonic covariance and energy. -/
theorem configuration_east_harmonic_count_pairing (N : ℕ) (c epsilon : ℝ)
    (h : ℕ → ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => configurationCountLift h eta *
        -configurationEastGenerator N c epsilon (configurationHarmonicCount N) eta) =
    configurationExpectation (N + 1) c
      (fun eta => configurationCountLift h eta *
        centeredConfigurationCount (N+1) c eta) := by
  unfold configurationHarmonicCount
  rw [configuration_east_count_lift_bilinear, configuration_centered_count_lift_pairing]
  have hf : (fun k : ℕ => ((k : ℝ)+1) * (h (k+1)-h k) *
      (harmonicPotential (N+1) (k+1)-harmonicPotential (N+1) k)) =
      (fun k : ℕ => ((N+1 : ℕ) : ℝ) * (h (k+1)-h k)) := by
    funext k
    rw [harmonicPotential_forward]
    have hk : (k : ℝ)+1 ≠ 0 := by positivity
    field_simp [hk]
  rw [hf, binomialExpectation_mul_const]
  ring

theorem configuration_harmonic_residual_orthogonal_count
    (N : ℕ) (c epsilon : ℝ) (h : ℕ → ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => configurationCountLift h eta *
        (centeredConfigurationCount (N+1) c eta -
          configurationEastOperator N c epsilon (configurationHarmonicCount N) eta)) = 0 := by
  change configurationExpectation (N + 1) c
    (fun eta => configurationCountLift h eta *
      (centeredConfigurationCount (N+1) c eta -
        -configurationEastGenerator N c epsilon (configurationHarmonicCount N) eta)) = 0
  simp only [mul_sub, configuration_expectation_sub]
  rw [configuration_east_harmonic_count_pairing]
  ring

theorem configuration_harmonic_residual_weighted_orthogonal_count
    (N : ℕ) (c epsilon : ℝ) (h : ℕ → ℝ) :
    weightedPairing (configurationWeight (N+1) c) (configurationCountLift h)
      (centeredConfigurationCount (N+1) c -
        configurationEastOperator N c epsilon (configurationHarmonicCount N)) = 0 := by
  rw [configuration_weighted_pairing]
  exact configuration_harmonic_residual_orthogonal_count N c epsilon h

end FiniteSwap
