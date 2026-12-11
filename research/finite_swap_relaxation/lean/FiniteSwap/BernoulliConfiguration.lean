import FiniteSwap.Configuration

/-!
# Bernoulli product averages of actual configuration observables

The expectation is defined recursively by independently adjoining one
Bernoulli(c) bit.  The proofs below evaluate the means, covariances, and
the normalized Poisson quadratic form of the full-configuration reservoir
potential.  They do not define an integrated autocorrelation by a formula.

Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators

/-- Explicit product Bernoulli expectation on the complete binary state
space. Its algebraic extension is defined for all real `c`. -/
def configurationExpectation : (N : ℕ) → ℝ →
    (BinaryConfiguration N → ℝ) → ℝ
  | 0, _, f => f Fin.elim0
  | N + 1, c, f =>
      (1 - c) * configurationExpectation N c (fun eta => f (Fin.cons false eta)) +
        c * configurationExpectation N c (fun eta => f (Fin.cons true eta))

theorem configuration_expectation_const (N : ℕ) (c a : ℝ) :
    configurationExpectation N c (fun _ => a) = a := by
  induction N with
  | zero => rfl
  | succ N ih =>
      simp only [configurationExpectation, ih]
      ring

theorem configuration_expectation_add (N : ℕ) (c : ℝ) :
    ∀ f g : BinaryConfiguration N → ℝ,
      configurationExpectation N c (fun eta => f eta + g eta) =
        configurationExpectation N c f + configurationExpectation N c g := by
  induction N with
  | zero => intros; rfl
  | succ N ih =>
      intro f g
      simp only [configurationExpectation, ih]
      ring

theorem configuration_expectation_smul (N : ℕ) (c a : ℝ) :
    ∀ f : BinaryConfiguration N → ℝ,
      configurationExpectation N c (fun eta => a * f eta) =
        a * configurationExpectation N c f := by
  induction N with
  | zero => intros; rfl
  | succ N ih =>
      intro f
      simp only [configurationExpectation, ih]
      ring

theorem configuration_expectation_affine_product (N : ℕ) (c a b : ℝ)
    (f g : BinaryConfiguration N → ℝ) :
    configurationExpectation N c (fun eta => (a + f eta) * (b + g eta)) =
      a * b + a * configurationExpectation N c g +
        b * configurationExpectation N c f +
        configurationExpectation N c (fun eta => f eta * g eta) := by
  have h : (fun eta => (a + f eta) * (b + g eta)) =
      (fun eta => ((a * b + a * g eta) + b * f eta) + f eta * g eta) := by
    funext eta
    ring
  rw [h]
  simp only [configuration_expectation_add, configuration_expectation_const,
    configuration_expectation_smul]

theorem configuration_linear_cons (N : ℕ) (c : ℝ)
    (t : Fin (N + 1) → ℝ) (b : Bool) (eta : BinaryConfiguration N) :
    configurationLinear c t (Fin.cons b eta) =
      t 0 * (binaryValue b - c) +
        configurationLinear c (fun i => t i.succ) eta := by
  simp [configurationLinear, Fin.sum_univ_succ]

theorem configuration_expectation_linear (N : ℕ) (c : ℝ) :
    ∀ t : Fin N → ℝ,
      configurationExpectation N c (configurationLinear c t) = 0 := by
  induction N with
  | zero =>
      intro t
      simp [configurationExpectation, configurationLinear]
  | succ N ih =>
      intro t
      simp only [configurationExpectation]
      simp_rw [configuration_linear_cons]
      simp only [configuration_expectation_add, configuration_expectation_const, ih]
      simp only [binaryValue, Bool.false_eq_true, ite_false, ite_true]
      ring

/-- Exact covariance of arbitrary centered linear configuration observables. -/
theorem configuration_expectation_linear_product (N : ℕ) (c : ℝ) :
    ∀ s t : Fin N → ℝ,
      configurationExpectation N c
        (fun eta => configurationLinear c s eta * configurationLinear c t eta) =
        c * (1 - c) * ∑ i, s i * t i := by
  induction N with
  | zero =>
      intro s t
      simp [configurationExpectation, configurationLinear]
  | succ N ih =>
      intro s t
      simp only [configurationExpectation]
      simp_rw [configuration_linear_cons]
      rw [configuration_expectation_affine_product,
        configuration_expectation_affine_product]
      simp only [configuration_expectation_linear, mul_zero, add_zero, ih]
      rw [Fin.sum_univ_succ]
      simp only [binaryValue, Bool.false_eq_true, ite_false, ite_true]
      ring

theorem configuration_centered_count {N : ℕ} (c : ℝ)
    (eta : BinaryConfiguration N) :
    configurationCount eta - (N : ℝ) * c =
      configurationLinear c (fun _ => 1) eta := by
  simp [configurationCount, configurationLinear, Finset.sum_sub_distrib]

theorem configuration_expectation_count (N : ℕ) (c : ℝ) :
    configurationExpectation N c configurationCount = (N : ℝ) * c := by
  have h : (fun eta : BinaryConfiguration N => configurationCount eta) =
      (fun eta => configurationLinear c (fun _ => 1) eta + (N : ℝ) * c) := by
    funext eta
    rw [← configuration_centered_count]
    ring
  change configurationExpectation N c (fun eta => configurationCount eta) = (N : ℝ) * c
  rw [h, configuration_expectation_add, configuration_expectation_linear,
    configuration_expectation_const]
  simp

theorem configuration_expectation_count_linear (N : ℕ) (c : ℝ)
    (t : Fin N → ℝ) :
    configurationExpectation N c
      (fun eta => (configurationCount eta - (N : ℝ) * c) *
        configurationLinear c t eta) = c * (1 - c) * ∑ i, t i := by
  simp_rw [configuration_centered_count]
  rw [configuration_expectation_linear_product]
  simp

theorem configuration_count_variance (N : ℕ) (c : ℝ) :
    configurationExpectation N c
      (fun eta => (configurationCount eta - (N : ℝ) * c) ^ 2) =
      (N : ℝ) * c * (1 - c) := by
  simp_rw [configuration_centered_count, pow_two]
  rw [configuration_expectation_linear_product]
  simp
  ring

/-- This is explicitly a normalized Poisson quadratic form. Its equality
to a time-integrated covariance is a separate probabilistic theorem. -/
def configurationReservoirPoissonValue (N : ℕ) (c epsilon : ℝ) : ℝ :=
  configurationExpectation (N + 1) c
    (fun eta => (configurationCount eta - ((N + 1 : ℕ) : ℝ) * c) *
      configurationReservoirPotential N c epsilon eta) /
  configurationExpectation (N + 1) c
    (fun eta => (configurationCount eta - ((N + 1 : ℕ) : ℝ) * c) ^ 2)

/-- Actual product-law covariance, actual full-configuration Poisson
solution, and its exact normalization, for every positive chain size. -/
theorem configuration_reservoir_poisson_value (N : ℕ) (c epsilon : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (he : epsilon ≠ 0) :
    configurationReservoirPoissonValue N c epsilon =
      ((N : ℝ) + 1) + (N : ℝ) * (2 * ((N : ℝ) + 1) - 1) /
        (6 * epsilon) := by
  unfold configurationReservoirPoissonValue configurationReservoirPotential
  rw [configuration_expectation_count_linear, configuration_count_variance]
  have hN : (((N + 1 : ℕ) : ℝ)) ≠ 0 := by positivity
  have hcn : c ≠ 0 := ne_of_gt hc
  have hqn : 1 - c ≠ 0 := ne_of_gt (sub_pos.mpr hc1)
  have hcancel :
      (c * (1 - c) * ∑ i : Fin (N + 1), killedLifetime (N + 1) epsilon i.val) /
        (((N + 1 : ℕ) : ℝ) * c * (1 - c)) =
      (∑ i : Fin (N + 1), killedLifetime (N + 1) epsilon i.val) /
        ((N + 1 : ℕ) : ℝ) := by
    field_simp [hN, hcn, hqn]
    <;> ring
  rw [hcancel, Fin.sum_univ_eq_sum_range]
  have hmean := killedLifetime_mean (N + 1) epsilon (by omega) he
  convert hmean using 1 <;> push_cast <;> ring

end FiniteSwap
