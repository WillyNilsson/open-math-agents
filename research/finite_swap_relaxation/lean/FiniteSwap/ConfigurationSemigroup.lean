import FiniteSwap.ConfigurationEnergy
import FiniteSwap.WeightedLinear
import FiniteSwap.SpectralPoisson

/-!
# Actual reservoir/exchange semigroup and its integrated count correlation

The product weights, generator, symmetric conjugation, and flow are derived
from the actual finite binary configuration model.  The final correlation
quantity is a genuine improper time integral.

Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators InnerProductSpace
open MeasureTheory

/-- Singleton mass under the explicitly defined Bernoulli product law. -/
def configurationWeight (N : ℕ) (c : ℝ) (eta : BinaryConfiguration N) : ℝ := by
  classical
  exact configurationExpectation N c (fun xi => if xi = eta then 1 else 0)

theorem configuration_expectation_eq_weighted_sum (N : ℕ) (c : ℝ)
    (f : BinaryConfiguration N → ℝ) :
    configurationExpectation N c f = ∑ eta, configurationWeight N c eta * f eta := by
  classical
  have h : f = (fun eta => ∑ xi : BinaryConfiguration N,
      f xi * (if eta = xi then 1 else 0)) := by
    funext eta
    simp
  calc
    _ = configurationExpectation N c (fun eta => ∑ xi : BinaryConfiguration N,
        f xi * (if eta = xi then 1 else 0)) := congrArg (configurationExpectation N c) h
    _ = ∑ xi : BinaryConfiguration N,
        f xi * configurationExpectation N c (fun eta => if eta = xi then 1 else 0) := by
      rw [configuration_expectation_sum]
      simp only [configuration_expectation_smul]
    _ = _ := by
      apply Finset.sum_congr rfl
      intro xi _
      unfold configurationWeight
      ring

theorem configuration_weight_pos (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (eta : BinaryConfiguration N) :
    0 < configurationWeight N c eta := by
  classical
  unfold configurationWeight
  apply configuration_expectation_pos N c hc hc1
  · intro xi
    split_ifs <;> norm_num
  · exact ⟨eta, by simp⟩

theorem configuration_weight_total (N : ℕ) (c : ℝ) :
    (∑ eta : BinaryConfiguration N, configurationWeight N c eta) = 1 := by
  have h := configuration_expectation_eq_weighted_sum N c (fun _ => 1)
  simpa only [configuration_expectation_const, mul_one] using h.symm

theorem configuration_weighted_pairing (N : ℕ) (c : ℝ)
    (f g : BinaryConfiguration N → ℝ) :
    weightedPairing (configurationWeight N c) f g =
      configurationExpectation N c (fun eta => f eta * g eta) := by
  rw [configuration_expectation_eq_weighted_sum]
  unfold weightedPairing
  apply Finset.sum_congr rfl
  intro eta _
  ring

theorem configuration_reservoir_add (N : ℕ) (c epsilon : ℝ)
    (f g : BinaryConfiguration (N + 1) → ℝ)
    (eta : BinaryConfiguration (N + 1)) :
    configurationReservoirGenerator N c epsilon (fun xi => f xi + g xi) eta =
      configurationReservoirGenerator N c epsilon f eta +
        configurationReservoirGenerator N c epsilon g eta := by
  have hs : (∑ i : Fin N, epsilon *
      ((f (configurationSwap eta i.castSucc i.succ) +
        g (configurationSwap eta i.castSucc i.succ)) - (f eta + g eta))) =
      (∑ i : Fin N, epsilon * (f (configurationSwap eta i.castSucc i.succ) - f eta)) +
      (∑ i : Fin N, epsilon * (g (configurationSwap eta i.castSucc i.succ) - g eta)) := by
    rw [← Finset.sum_add_distrib]
    apply Finset.sum_congr rfl
    intro i _
    ring
  unfold configurationReservoirGenerator configurationHeatBath
  rw [hs]
  ring

theorem configuration_reservoir_smul (N : ℕ) (c epsilon a : ℝ)
    (f : BinaryConfiguration (N + 1) → ℝ)
    (eta : BinaryConfiguration (N + 1)) :
    configurationReservoirGenerator N c epsilon (fun xi => a * f xi) eta =
      a * configurationReservoirGenerator N c epsilon f eta := by
  have hs : (∑ i : Fin N, epsilon *
      (a * f (configurationSwap eta i.castSucc i.succ) - a * f eta)) =
      a * (∑ i : Fin N, epsilon * (f (configurationSwap eta i.castSucc i.succ) - f eta)) := by
    rw [Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro i _
    ring
  unfold configurationReservoirGenerator configurationHeatBath
  rw [hs]
  ring

/-- Minus the actual reservoir/exchange generator, as a linear map on all
real observables on the full configuration space. -/
def configurationReservoirOperator (N : ℕ) (c epsilon : ℝ) :
    (BinaryConfiguration (N + 1) → ℝ) →ₗ[ℝ] (BinaryConfiguration (N + 1) → ℝ) where
  toFun f eta := -configurationReservoirGenerator N c epsilon f eta
  map_add' f g := by
    funext eta
    change -configurationReservoirGenerator N c epsilon (fun xi => f xi + g xi) eta =
      -configurationReservoirGenerator N c epsilon f eta +
        -configurationReservoirGenerator N c epsilon g eta
    rw [configuration_reservoir_add]
    ring
  map_smul' a f := by
    funext eta
    change -configurationReservoirGenerator N c epsilon (fun xi => a * f xi) eta =
      a * -configurationReservoirGenerator N c epsilon f eta
    rw [configuration_reservoir_smul]
    ring

def centeredConfigurationCount (N : ℕ) (c : ℝ) : BinaryConfiguration N → ℝ :=
  fun eta => configurationCount eta - (N : ℝ) * c

theorem configuration_reservoir_operator_self (N : ℕ) (c epsilon : ℝ)
    (f g : BinaryConfiguration (N + 1) → ℝ) :
    weightedPairing (configurationWeight (N + 1) c)
      (configurationReservoirOperator N c epsilon f) g =
    weightedPairing (configurationWeight (N + 1) c)
      f (configurationReservoirOperator N c epsilon g) := by
  rw [configuration_weighted_pairing, configuration_weighted_pairing]
  change configurationExpectation (N + 1) c
    (fun eta => -configurationReservoirGenerator N c epsilon f eta * g eta) =
    configurationExpectation (N + 1) c
    (fun eta => f eta * -configurationReservoirGenerator N c epsilon g eta)
  have hleft := configuration_expectation_smul (N + 1) c (-1)
    (fun eta => configurationReservoirGenerator N c epsilon f eta * g eta)
  have hright := configuration_expectation_smul (N + 1) c (-1)
    (fun eta => f eta * configurationReservoirGenerator N c epsilon g eta)
  simp only [neg_one_mul, ← neg_mul] at hleft
  simp only [neg_one_mul, ← mul_neg] at hright
  rw [hleft, hright, configuration_reservoir_reversible]

theorem configuration_reservoir_operator_nonneg (N : ℕ) (c epsilon : ℝ)
    (hc : 0 ≤ c) (hc1 : c ≤ 1) (he : 0 ≤ epsilon)
    (f : BinaryConfiguration (N + 1) → ℝ) :
    0 ≤ weightedPairing (configurationWeight (N + 1) c)
      f (configurationReservoirOperator N c epsilon f) := by
  rw [configuration_weighted_pairing]
  exact configuration_reservoir_energy_nonneg N c epsilon hc hc1 he f

theorem configuration_reservoir_operator_poisson (N : ℕ) (c epsilon : ℝ)
    (he : epsilon ≠ 0) :
    configurationReservoirOperator N c epsilon (configurationReservoirPotential N c epsilon) =
      centeredConfigurationCount (N + 1) c := by
  funext eta
  simpa only [configurationReservoirOperator, LinearMap.coe_mk, AddHom.coe_mk,
    centeredConfigurationCount, Nat.cast_add, Nat.cast_one] using
      configuration_reservoir_poisson N c epsilon he eta

def configurationReservoirSymmetricOperator (N : ℕ) (c epsilon : ℝ) :
    EuclideanSpace ℝ (BinaryConfiguration (N + 1)) →ₗ[ℝ]
      EuclideanSpace ℝ (BinaryConfiguration (N + 1)) :=
  conjugatedWeightedOperator (configurationWeight (N + 1) c)
    (configurationReservoirOperator N c epsilon)

theorem configuration_reservoir_symmetric (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) :
    (configurationReservoirSymmetricOperator N c epsilon).IsSymmetric :=
  conjugatedWeightedOperator_isSymmetric _ _
    (configuration_weight_pos (N + 1) c hc hc1)
    (configuration_reservoir_operator_self N c epsilon)

theorem configuration_reservoir_symmetric_nonneg (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (he : 0 ≤ epsilon)
    (v : EuclideanSpace ℝ (BinaryConfiguration (N + 1))) :
    0 ≤ inner ℝ v (configurationReservoirSymmetricOperator N c epsilon v) :=
  conjugatedWeightedOperator_nonneg _ _
    (configuration_weight_pos (N + 1) c hc hc1)
    (configuration_reservoir_operator_nonneg N c epsilon hc.le hc1.le he) v

theorem configuration_reservoir_symmetric_poisson (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (he : epsilon ≠ 0) :
    configurationReservoirSymmetricOperator N c epsilon
      (weightVector (configurationWeight (N + 1) c) (configurationReservoirPotential N c epsilon)) =
      weightVector (configurationWeight (N + 1) c) (centeredConfigurationCount (N + 1) c) :=
  conjugatedWeightedOperator_poisson _ _
    (configuration_weight_pos (N + 1) c hc hc1) _ _
    (configuration_reservoir_operator_poisson N c epsilon he)

/-- The configuration-coordinate flow obtained from the spectral theorem
for the square-root conjugate of the actual generator. -/
def configurationReservoirFlow (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (t : ℝ)
    (f : BinaryConfiguration (N + 1) → ℝ) : BinaryConfiguration (N + 1) → ℝ :=
  unweightVector (configurationWeight (N + 1) c)
    (spectralFlow (configurationReservoirSymmetricOperator N c epsilon)
      (configuration_reservoir_symmetric N c epsilon hc hc1) t
      (weightVector (configurationWeight (N + 1) c) f))

theorem configuration_reservoir_flow_zero (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (f : BinaryConfiguration (N + 1) → ℝ) :
    configurationReservoirFlow N c epsilon hc hc1 0 f = f := by
  unfold configurationReservoirFlow
  rw [spectralFlow_zero, unweight_weightVector _ (configuration_weight_pos _ c hc hc1)]

theorem configuration_reservoir_flow_semigroup (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (s t : ℝ)
    (f : BinaryConfiguration (N + 1) → ℝ) :
    configurationReservoirFlow N c epsilon hc hc1 (s + t) f =
      configurationReservoirFlow N c epsilon hc hc1 s
        (configurationReservoirFlow N c epsilon hc hc1 t f) := by
  unfold configurationReservoirFlow
  rw [spectralFlow_semigroup, weight_unweightVector _ (configuration_weight_pos _ c hc hc1)]

/-- The physical-coordinate flow solves the ODE for the actual specified
reservoir and adjacent-exchange transition generator. -/
theorem configuration_reservoir_flow_hasDerivAt (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (f : BinaryConfiguration (N + 1) → ℝ) (t : ℝ) :
    HasDerivAt (fun s => configurationReservoirFlow N c epsilon hc hc1 s f)
      (configurationReservoirGenerator N c epsilon
        (configurationReservoirFlow N c epsilon hc hc1 t f)) t := by
  let pi := configurationWeight (N + 1) c
  let H := configurationReservoirSymmetricOperator N c epsilon
  let hH := configuration_reservoir_symmetric N c epsilon hc hc1
  let v := spectralFlow H hH t (weightVector pi f)
  have hd := (unweightLinearMap pi).toContinuousLinearMap.hasFDerivAt.comp_hasDerivAt t
    (spectralFlow_hasDerivAt H hH (weightVector pi f) t)
  change HasDerivAt (fun s => unweightVector pi (spectralFlow H hH s (weightVector pi f)))
    (unweightVector pi (-H v)) t at hd
  have hv : unweightVector pi (-H v) =
      configurationReservoirGenerator N c epsilon (unweightVector pi v) := by
    funext eta
    change -(Real.sqrt (pi eta) *
      -configurationReservoirGenerator N c epsilon (unweightVector pi v) eta) /
        Real.sqrt (pi eta) =
      configurationReservoirGenerator N c epsilon (unweightVector pi v) eta
    have hs : Real.sqrt (pi eta) ≠ 0 :=
      ne_of_gt (Real.sqrt_pos.mpr (configuration_weight_pos (N + 1) c hc hc1 eta))
    field_simp [hs]
    <;> ring
  rw [hv] at hd
  exact hd

theorem configuration_reservoir_flow_pairing (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (t : ℝ)
    (f g : BinaryConfiguration (N + 1) → ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => f eta * configurationReservoirFlow N c epsilon hc hc1 t g eta) =
      inner ℝ (weightVector (configurationWeight (N + 1) c) f)
        (spectralFlow (configurationReservoirSymmetricOperator N c epsilon)
          (configuration_reservoir_symmetric N c epsilon hc hc1) t
          (weightVector (configurationWeight (N + 1) c) g)) := by
  rw [← configuration_weighted_pairing]
  rw [← weightVector_inner (configurationWeight (N + 1) c)
    (fun eta => (configuration_weight_pos (N + 1) c hc hc1 eta).le)]
  unfold configurationReservoirFlow
  rw [weight_unweightVector _ (configuration_weight_pos _ c hc hc1)]

/-- Integrability is established before evaluating the improper integral. -/
theorem configuration_reservoir_correlation_integrable (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (he : 0 < epsilon) :
    IntegrableOn (fun t : ℝ => configurationExpectation (N + 1) c
      (fun eta => centeredConfigurationCount (N + 1) c eta *
        configurationReservoirFlow N c epsilon hc hc1 t
          (centeredConfigurationCount (N + 1) c) eta)) (Set.Ioi 0) := by
  have h := spectral_poisson_correlation_integrable
    (configurationReservoirSymmetricOperator N c epsilon)
    (configuration_reservoir_symmetric N c epsilon hc hc1)
    (configuration_reservoir_symmetric_nonneg N c epsilon hc hc1 he.le)
    (weightVector (configurationWeight (N + 1) c) (configurationReservoirPotential N c epsilon))
  simp only [configuration_reservoir_symmetric_poisson N c epsilon hc hc1 (ne_of_gt he)] at h
  simpa only [configuration_reservoir_flow_pairing] using h

/-- Genuine time-integrated covariance for the actual configuration flow. -/
theorem configuration_reservoir_correlation_integral (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (he : 0 < epsilon) :
    (∫ t : ℝ in Set.Ioi 0, configurationExpectation (N + 1) c
      (fun eta => centeredConfigurationCount (N + 1) c eta *
        configurationReservoirFlow N c epsilon hc hc1 t
          (centeredConfigurationCount (N + 1) c) eta)) =
      configurationExpectation (N + 1) c
        (fun eta => centeredConfigurationCount (N + 1) c eta *
          configurationReservoirPotential N c epsilon eta) := by
  simp_rw [configuration_reservoir_flow_pairing]
  rw [spectral_poisson_integral_of_solution
    (configurationReservoirSymmetricOperator N c epsilon)
    (configuration_reservoir_symmetric N c epsilon hc hc1)
    (configuration_reservoir_symmetric_nonneg N c epsilon hc hc1 he.le)
    (weightVector (configurationWeight (N + 1) c) (centeredConfigurationCount (N + 1) c))
    (weightVector (configurationWeight (N + 1) c) (configurationReservoirPotential N c epsilon))
    (configuration_reservoir_symmetric_poisson N c epsilon hc hc1 (ne_of_gt he))]
  rw [weightVector_inner _ (fun eta => (configuration_weight_pos _ c hc hc1 eta).le),
    configuration_weighted_pairing]

/-- Normalized improper correlation integral, defined from the actual
configuration flow rather than from a claimed closed-form answer. -/
def configurationReservoirIAT (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) : ℝ :=
  (∫ t : ℝ in Set.Ioi 0, configurationExpectation (N + 1) c
    (fun eta => centeredConfigurationCount (N + 1) c eta *
      configurationReservoirFlow N c epsilon hc hc1 t
        (centeredConfigurationCount (N + 1) c) eta)) /
  configurationExpectation (N + 1) c
    (fun eta => (centeredConfigurationCount (N + 1) c eta)^2)

/-- End-to-end exact normalized time-integrated count correlation for the
actual finite binary reservoir-plus-adjacent-swaps generator. -/
theorem configuration_reservoir_iat_exact (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (he : 0 < epsilon) :
    configurationReservoirIAT N c epsilon hc hc1 =
      ((N : ℝ) + 1) + (N : ℝ) * (2 * ((N : ℝ) + 1) - 1) /
        (6 * epsilon) := by
  unfold configurationReservoirIAT
  rw [configuration_reservoir_correlation_integral N c epsilon hc hc1 he]
  change configurationReservoirPoissonValue N c epsilon = _
  exact configuration_reservoir_poisson_value N c epsilon hc hc1 (ne_of_gt he)

end FiniteSwap
