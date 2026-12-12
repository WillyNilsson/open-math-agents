import FiniteSwap.OperatorComparison

/-!
# Fast-rate limits from an exchange residual corrector

For a finite symmetric nonnegative exchange operator `B`, suppose that the
full operator `H` dominates `epsilon • B`, that `B h = 0`, and that the
trial residual is `B w`. The actual correlation integral differs from
`inner f h` by a nonnegative amount at most `inner w (B w) / epsilon`.
Consequently the fixed-size fast-rate limit follows directly by squeezing.
Neither a positive exchange gap nor invertibility is assumed.

Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators InnerProductSpace Topology
open MeasureTheory Filter

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

theorem operator_real_smul_symmetric (B : E →ₗ[ℝ] E)
    (hB : B.IsSymmetric) (epsilon : ℝ) :
    (epsilon • B).IsSymmetric := by
  intro x y
  change ⟪epsilon • B x, y⟫_ℝ = ⟪x, epsilon • B y⟫_ℝ
  rw [real_inner_smul_left, real_inner_smul_right, hB x y]

/-- A conserved trial vector is orthogonal to every exchange residual. -/
theorem operator_residual_trial_identity (H B : E →ₗ[ℝ] E)
    (hB : B.IsSymmetric) (f h w : E)
    (hker : B h = 0) (hres : H h = f - B w) :
    ⟪f, h⟫_ℝ = ⟪h, H h⟫_ℝ := by
  have hzero : ⟪h, B w⟫_ℝ = 0 := by
    rw [← hB h w, hker, inner_zero_left]
  rw [hres, inner_sub_right, hzero, sub_zero]
  exact real_inner_comm _ _

/-- The excess Poisson pairing is exactly the pairing of the residual
with the difference between the true and trial solutions. -/
theorem operator_poisson_residual_pairing (H : E →ₗ[ℝ] E)
    (hH : H.IsSymmetric) (f u h r : E)
    (hu : H u = f) (hres : H h = f - r)
    (htrial : ⟪f, h⟫_ℝ = ⟪h, H h⟫_ℝ) :
    ⟪r, u - h⟫_ℝ = ⟪f, u⟫_ℝ - ⟪f, h⟫_ℝ := by
  have hr : r = f - H h := by rw [hres]; abel
  have hcross : ⟪H h, u⟫_ℝ = ⟪f, h⟫_ℝ := by
    rw [hH h u, hu]
    exact real_inner_comm _ _
  have hhh : ⟪H h, h⟫_ℝ = ⟪f, h⟫_ℝ := by
    calc
      _ = ⟪h, H h⟫_ℝ := real_inner_comm _ _
      _ = _ := htrial.symm
  rw [hr, inner_sub_left, inner_sub_right, inner_sub_right, hcross, hhh]
  ring

variable [FiniteDimensional ℝ E]

/-- A positive exchange rate and an exchange-range residual already
provide an actual full-operator Poisson solution. -/
theorem operator_poisson_exists_of_exchange_residual
    (H B : E →ₗ[ℝ] E) (hH : H.IsSymmetric) (hB : B.IsSymmetric)
    (hBpos : ∀ x : E, 0 ≤ ⟪x, B x⟫_ℝ) (epsilon : ℝ) (he : 0 < epsilon)
    (hdom : ∀ x : E, epsilon * ⟪x, B x⟫_ℝ ≤ ⟪x, H x⟫_ℝ)
    (f h w : E) (hres : H h = f - B w) :
    ∃ u : E, H u = f := by
  have hscaled : (epsilon • B) (epsilon⁻¹ • w) = B w := by
    simp only [LinearMap.smul_apply, map_smul, smul_smul]
    rw [inv_mul_cancel₀ (ne_of_gt he), one_smul]
  have hscaledpos : ∀ x : E, 0 ≤ ⟪x, (epsilon • B) x⟫_ℝ := by
    intro x
    simpa only [LinearMap.smul_apply, real_inner_smul_right] using
      mul_nonneg he.le (hBpos x)
  have hscaleddom : ∀ x : E, ⟪x, (epsilon • B) x⟫_ℝ ≤ ⟪x, H x⟫_ℝ := by
    simpa only [LinearMap.smul_apply, real_inner_smul_right] using hdom
  obtain ⟨v, hv⟩ := operator_poisson_exists_of_energy_le (epsilon • B) H
    (operator_real_smul_symmetric B hB epsilon) hH hscaledpos hscaleddom
    (B w) (epsilon⁻¹ • w) hscaled
  refine ⟨h + v, ?_⟩
  rw [map_add, hres, hv]
  abel

/-- Quantitative residual comparison, before identifying the pairing with
the actual improper time integral. -/
theorem operator_poisson_exchange_residual_bounds
    (H B : E →ₗ[ℝ] E) (hH : H.IsSymmetric) (hB : B.IsSymmetric)
    (hBpos : ∀ x : E, 0 ≤ ⟪x, B x⟫_ℝ) (epsilon : ℝ) (he : 0 < epsilon)
    (hdom : ∀ x : E, epsilon * ⟪x, B x⟫_ℝ ≤ ⟪x, H x⟫_ℝ)
    (f u h w : E) (hu : H u = f)
    (hker : B h = 0) (hres : H h = f - B w) :
    0 ≤ ⟪f, u⟫_ℝ - ⟪f, h⟫_ℝ ∧
      ⟪f, u⟫_ℝ - ⟪f, h⟫_ℝ ≤ ⟪w, B w⟫_ℝ / epsilon := by
  have hHpos : ∀ x : E, 0 ≤ ⟪x, H x⟫_ℝ :=
    fun x => (mul_nonneg he.le (hBpos x)).trans (hdom x)
  have htrial := operator_residual_trial_identity H B hB f h w hker hres
  have hpair := operator_poisson_residual_pairing H hH f u h (B w) hu hres htrial
  have hv : H (u - h) = B w := by
    rw [map_sub, hu, hres]
    abel
  have hscaled : (epsilon • B) (epsilon⁻¹ • w) = B w := by
    simp only [LinearMap.smul_apply, map_smul, smul_smul]
    rw [inv_mul_cancel₀ (ne_of_gt he), one_smul]
  have hscaledpos : ∀ x : E, 0 ≤ ⟪x, (epsilon • B) x⟫_ℝ := by
    intro x
    simpa only [LinearMap.smul_apply, real_inner_smul_right] using
      mul_nonneg he.le (hBpos x)
  have hscaleddom : ∀ x : E, ⟪x, (epsilon • B) x⟫_ℝ ≤ ⟪x, H x⟫_ℝ := by
    simpa only [LinearMap.smul_apply, real_inner_smul_right] using hdom
  constructor
  · have hlower := operator_poisson_variational_le H hH hHpos f u h hu
    rw [← htrial] at hlower
    linarith
  · have hupper := operator_poisson_pairing_le (epsilon • B) H
      (operator_real_smul_symmetric B hB epsilon) hscaledpos hscaleddom
      (B w) (epsilon⁻¹ • w) (u - h) hscaled hv
    rw [hpair, real_inner_smul_right] at hupper
    have hcomm : ⟪B w, w⟫_ℝ = ⟪w, B w⟫_ℝ := real_inner_comm _ _
    rw [hcomm] at hupper
    simpa only [div_eq_mul_inv, mul_comm] using hupper

/-- The full spectral correlation is integrable under the residual
conditions; its value is therefore an actual correlation integral. -/
theorem spectral_correlation_integrable_of_exchange_residual
    (H B : E →ₗ[ℝ] E) (hH : H.IsSymmetric) (hB : B.IsSymmetric)
    (hBpos : ∀ x : E, 0 ≤ ⟪x, B x⟫_ℝ) (epsilon : ℝ) (he : 0 < epsilon)
    (hdom : ∀ x : E, epsilon * ⟪x, B x⟫_ℝ ≤ ⟪x, H x⟫_ℝ)
    (f h w : E) (hres : H h = f - B w) :
    IntegrableOn (fun t : ℝ => ⟪f, spectralFlow H hH t f⟫_ℝ) (Set.Ioi 0) := by
  obtain ⟨u, hu⟩ := operator_poisson_exists_of_exchange_residual
    H B hH hB hBpos epsilon he hdom f h w hres
  rw [← hu]
  exact spectral_poisson_correlation_integrable H hH
    (fun x => (mul_nonneg he.le (hBpos x)).trans (hdom x)) u

/-- The complete finite-rate squeeze from a corrector for the residual. -/
theorem spectral_integral_exchange_residual_bounds
    (H B : E →ₗ[ℝ] E) (hH : H.IsSymmetric) (hB : B.IsSymmetric)
    (hBpos : ∀ x : E, 0 ≤ ⟪x, B x⟫_ℝ) (epsilon : ℝ) (he : 0 < epsilon)
    (hdom : ∀ x : E, epsilon * ⟪x, B x⟫_ℝ ≤ ⟪x, H x⟫_ℝ)
    (f h w : E) (hker : B h = 0) (hres : H h = f - B w) :
    0 ≤ (∫ t : ℝ in Set.Ioi 0, ⟪f, spectralFlow H hH t f⟫_ℝ) - ⟪f, h⟫_ℝ ∧
      (∫ t : ℝ in Set.Ioi 0, ⟪f, spectralFlow H hH t f⟫_ℝ) - ⟪f, h⟫_ℝ ≤
        ⟪w, B w⟫_ℝ / epsilon := by
  obtain ⟨u, hu⟩ := operator_poisson_exists_of_exchange_residual
    H B hH hB hBpos epsilon he hdom f h w hres
  rw [spectral_poisson_integral_of_solution H hH
    (fun x => (mul_nonneg he.le (hBpos x)).trans (hdom x)) f u hu]
  exact operator_poisson_exchange_residual_bounds
    H B hH hB hBpos epsilon he hdom f u h w hu hker hres

/-- A fixed exchange residual corrector gives the fast-rate limit of the
actual integrated spectral correlation. -/
theorem spectral_integral_tendsto_of_exchange_residual
    (H : ℝ → E →ₗ[ℝ] E) (B : E →ₗ[ℝ] E)
    (hH : ∀ epsilon : ℝ, (H epsilon).IsSymmetric) (hB : B.IsSymmetric)
    (hBpos : ∀ x : E, 0 ≤ ⟪x, B x⟫_ℝ)
    (hdom : ∀ epsilon : ℝ, 0 < epsilon →
      ∀ x : E, epsilon * ⟪x, B x⟫_ℝ ≤ ⟪x, H epsilon x⟫_ℝ)
    (f h w : E) (hker : B h = 0)
    (hres : ∀ epsilon : ℝ, 0 < epsilon → H epsilon h = f - B w) :
    Tendsto (fun epsilon : ℝ =>
      ∫ t : ℝ in Set.Ioi 0, ⟪f, spectralFlow (H epsilon) (hH epsilon) t f⟫_ℝ)
      atTop (𝓝 ⟪f, h⟫_ℝ) := by
  have hz : Tendsto (fun epsilon : ℝ => ⟪w, B w⟫_ℝ / epsilon) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop tendsto_id
  have hu : Tendsto (fun epsilon : ℝ => ⟪f, h⟫_ℝ + ⟪w, B w⟫_ℝ / epsilon)
      atTop (𝓝 ⟪f, h⟫_ℝ) := by
    simpa only [add_zero] using tendsto_const_nhds.add hz
  apply tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds hu
  · filter_upwards [eventually_gt_atTop (0 : ℝ)] with epsilon he
    have hb := spectral_integral_exchange_residual_bounds
      (H epsilon) B (hH epsilon) hB hBpos epsilon he (hdom epsilon he)
      f h w hker (hres epsilon he)
    linarith [hb.1]
  · filter_upwards [eventually_gt_atTop (0 : ℝ)] with epsilon he
    have hb := spectral_integral_exchange_residual_bounds
      (H epsilon) B (hH epsilon) hB hBpos epsilon he (hdom epsilon he)
      f h w hker (hres epsilon he)
    linarith [hb.2]

end FiniteSwap
