import FiniteSwap.ConfigurationLocalEnergy

/-!
# Density derivatives of the actual finite Bernoulli product law

The observable is fixed while the density varies. The derivative below is
proved from the recursive independent-bit expectation; the covariance and
coordinate-influence formulas are conclusions, not assumptions. The
multiplied covariance formula holds even at density zero or one.

Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators

/-- Algebraic derivative obtained by differentiating each independent bit. -/
def configurationDensityDerivative : (N : ℕ) → ℝ →
    (BinaryConfiguration N → ℝ) → ℝ
  | 0, _, _ => 0
  | N + 1, c, f =>
      -configurationExpectation N c (fun eta => f (Fin.cons false eta)) +
      (1 - c) * configurationDensityDerivative N c (fun eta => f (Fin.cons false eta)) +
      configurationExpectation N c (fun eta => f (Fin.cons true eta)) +
      c * configurationDensityDerivative N c (fun eta => f (Fin.cons true eta))

theorem configuration_expectation_hasDerivAt (N : ℕ)
    (f : BinaryConfiguration N → ℝ) (c : ℝ) :
    HasDerivAt (fun d => configurationExpectation N d f)
      (configurationDensityDerivative N c f) c := by
  induction N generalizing f with
  | zero =>
      exact hasDerivAt_const c (f Fin.elim0)
  | succ N ih =>
      have hfalse := ih (fun eta => f (Fin.cons false eta))
      have htrue := ih (fun eta => f (Fin.cons true eta))
      have h := (((hasDerivAt_const c (1 : ℝ)).sub (hasDerivAt_id c)).mul hfalse).add
        ((hasDerivAt_id c).mul htrue)
      convert h using 1 <;> simp only [configurationExpectation,
        configurationDensityDerivative] <;> ring

theorem configuration_expectation_differentiable (N : ℕ)
    (f : BinaryConfiguration N → ℝ) :
    Differentiable ℝ (fun c => configurationExpectation N c f) := by
  intro c
  exact (configuration_expectation_hasDerivAt N f c).differentiableAt

theorem configuration_expectation_deriv (N : ℕ)
    (f : BinaryConfiguration N → ℝ) (c : ℝ) :
    deriv (fun d => configurationExpectation N d f) c =
      configurationDensityDerivative N c f :=
  (configuration_expectation_hasDerivAt N f c).deriv

theorem configuration_count_cons (N : ℕ) (b : Bool)
    (eta : BinaryConfiguration N) :
    configurationCount (Fin.cons b eta) = binaryValue b + configurationCount eta := by
  simp [configurationCount, Fin.sum_univ_succ]

theorem configuration_centered_count_cons (N : ℕ) (c : ℝ) (b : Bool)
    (eta : BinaryConfiguration N) :
    configurationCount (Fin.cons b eta) - ((N + 1 : ℕ) : ℝ) * c =
      (binaryValue b - c) + (configurationCount eta - (N : ℝ) * c) := by
  rw [configuration_count_cons]
  push_cast
  ring

theorem configuration_centered_product_cons (N : ℕ) (c : ℝ) (b : Bool)
    (f : BinaryConfiguration (N + 1) → ℝ) :
    configurationExpectation N c (fun eta =>
      (configurationCount (Fin.cons b eta) - ((N + 1 : ℕ) : ℝ) * c) *
        f (Fin.cons b eta)) =
      (binaryValue b - c) * configurationExpectation N c (fun eta => f (Fin.cons b eta)) +
      configurationExpectation N c (fun eta =>
        (configurationCount eta - (N : ℝ) * c) * f (Fin.cons b eta)) := by
  simp_rw [configuration_centered_count_cons, add_mul]
  rw [configuration_expectation_add, configuration_expectation_smul]

/-- Density differentiation is exactly covariance with the total count,
including the endpoint densities in its multiplied form. -/
theorem configuration_density_derivative_covariance (N : ℕ) (c : ℝ) :
    ∀ f : BinaryConfiguration N → ℝ,
      c * (1 - c) * configurationDensityDerivative N c f =
        configurationExpectation N c (fun eta =>
          (configurationCount eta - (N : ℝ) * c) * f eta) := by
  induction N with
  | zero =>
      intro f
      simp [configurationDensityDerivative, configurationExpectation, configurationCount]
  | succ N ih =>
      intro f
      rw [configurationDensityDerivative, configurationExpectation,
        configuration_centered_product_cons, configuration_centered_product_cons]
      rw [← ih, ← ih]
      simp only [binaryValue, Bool.false_eq_true, ite_false, ite_true]
      ring

theorem configuration_deriv_covariance (N : ℕ) (c : ℝ)
    (f : BinaryConfiguration N → ℝ) :
    c * (1 - c) * deriv (fun d => configurationExpectation N d f) c =
      configurationExpectation N c (fun eta =>
        (configurationCount eta - (N : ℝ) * c) * f eta) := by
  rw [configuration_expectation_deriv, configuration_density_derivative_covariance]

theorem configuration_deriv_eq_covariance_div (N : ℕ) (c : ℝ)
    (f : BinaryConfiguration N → ℝ) (hc : 0 < c) (hc1 : c < 1) :
    deriv (fun d => configurationExpectation N d f) c =
      configurationExpectation N c (fun eta =>
        (configurationCount eta - (N : ℝ) * c) * f eta) / (c * (1 - c)) := by
  apply (eq_div_iff (mul_ne_zero (ne_of_gt hc) (ne_of_gt (sub_pos.mpr hc1)))).2
  rw [mul_comm]
  exact configuration_deriv_covariance N c f

theorem configuration_density_derivative_influences (N : ℕ) (c : ℝ) :
    ∀ f : BinaryConfiguration N → ℝ,
      configurationDensityDerivative N c f =
        ∑ i : Fin N, configurationExpectation N c (configurationDifference i f) := by
  induction N with
  | zero =>
      intro f
      simp [configurationDensityDerivative]
  | succ N ih =>
      intro f
      rw [configurationDensityDerivative, Fin.sum_univ_succ]
      have hhead : configurationExpectation (N + 1) c (configurationDifference 0 f) =
          configurationExpectation N c (fun eta => f (Fin.cons true eta)) -
            configurationExpectation N c (fun eta => f (Fin.cons false eta)) := by
        simp only [configurationExpectation, configurationDifference,
          configuration_update_head, configuration_expectation_sub]
        ring
      rw [hhead, ih, ih]
      simp only [configurationExpectation, configuration_difference_cons_succ]
      rw [Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum]
      ring

theorem configuration_deriv_influences (N : ℕ) (c : ℝ)
    (f : BinaryConfiguration N → ℝ) :
    deriv (fun d => configurationExpectation N d f) c =
      ∑ i : Fin N, configurationExpectation N c (configurationDifference i f) := by
  rw [configuration_expectation_deriv, configuration_density_derivative_influences]

theorem configuration_abs_expectation_le (N : ℕ) (c : ℝ)
    (hc : 0 ≤ c) (hc1 : c ≤ 1) :
    ∀ f : BinaryConfiguration N → ℝ,
      |configurationExpectation N c f| ≤
        configurationExpectation N c (fun eta => |f eta|) := by
  induction N with
  | zero => intro f; exact le_rfl
  | succ N ih =>
      intro f
      simp only [configurationExpectation]
      calc
        _ ≤ |(1 - c) * configurationExpectation N c (fun eta => f (Fin.cons false eta))| +
            |c * configurationExpectation N c (fun eta => f (Fin.cons true eta))| :=
          abs_add_le _ _
        _ = (1 - c) * |configurationExpectation N c (fun eta => f (Fin.cons false eta))| +
            c * |configurationExpectation N c (fun eta => f (Fin.cons true eta))| := by
          rw [abs_mul, abs_mul, abs_of_nonneg hc, abs_of_nonneg (sub_nonneg.mpr hc1)]
        _ ≤ _ := add_le_add
          (mul_le_mul_of_nonneg_left (ih _) (sub_nonneg.mpr hc1))
          (mul_le_mul_of_nonneg_left (ih _) hc)

/-- Absolute influence bound for any fixed observable, with no
monotonicity requirement on that observable or on its pivotal event. -/
theorem configuration_abs_deriv_le_influences (N : ℕ) (c : ℝ)
    (hc : 0 ≤ c) (hc1 : c ≤ 1) (f : BinaryConfiguration N → ℝ) :
    |deriv (fun d => configurationExpectation N d f) c| ≤
      ∑ i : Fin N, configurationExpectation N c
        (fun eta => |configurationDifference i f eta|) := by
  rw [configuration_deriv_influences]
  calc
    _ ≤ ∑ i : Fin N, |configurationExpectation N c (configurationDifference i f)| :=
      Finset.abs_sum_le_sum_abs _ _
    _ ≤ _ := Finset.sum_le_sum (fun i _ => configuration_abs_expectation_le N c hc hc1 _)

theorem configuration_abs_count_covariance_le_influences (N : ℕ) (c : ℝ)
    (hc : 0 ≤ c) (hc1 : c ≤ 1) (f : BinaryConfiguration N → ℝ) :
    |configurationExpectation N c (fun eta =>
        (configurationCount eta - (N : ℝ) * c) * f eta)| ≤
      c * (1 - c) * ∑ i : Fin N, configurationExpectation N c
        (fun eta => |configurationDifference i f eta|) := by
  rw [← configuration_deriv_covariance, abs_mul,
    abs_of_nonneg (mul_nonneg hc (sub_nonneg.mpr hc1))]
  exact mul_le_mul_of_nonneg_left
    (configuration_abs_deriv_le_influences N c hc hc1 f)
    (mul_nonneg hc (sub_nonneg.mpr hc1))

end FiniteSwap
