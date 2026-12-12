import FiniteSwap.SpectralPoisson

/-!
# Poisson existence and correlation comparison from energy domination

A positive semidefinite reference operator need not be invertible. If its
quadratic form is dominated by that of another finite symmetric operator,
the reference range is contained in the larger operator's range. Thus each
reference Poisson source has an actual Poisson solution for the new operator,
and the new time-integrated correlation is no larger.

Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators InnerProductSpace
open MeasureTheory

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E]

theorem spectralFlow_correlation_nonneg (H : E →ₗ[ℝ] E)
    (hH : H.IsSymmetric) (f : E) (t : ℝ) :
    0 ≤ ⟪f, spectralFlow H hH t f⟫_ℝ := by
  rw [spectralFlow_correlation]
  apply Finset.sum_nonneg
  intro i hi
  exact mul_nonneg (sq_nonneg _) (Real.exp_pos _).le

theorem spectral_integral_nonneg (H : E →ₗ[ℝ] E)
    (hH : H.IsSymmetric) (f : E) :
    0 ≤ (∫ t : ℝ in Set.Ioi 0, ⟪f, spectralFlow H hH t f⟫_ℝ) := by
  exact integral_nonneg (fun t => spectralFlow_correlation_nonneg H hH f t)

/-- A zero quadratic value of a finite symmetric nonnegative operator
implies that the vector lies in its actual kernel. -/
theorem operator_eq_zero_of_energy_zero (A : E →ₗ[ℝ] E)
    (hA : A.IsSymmetric) (hpos : ∀ x : E, 0 ≤ ⟪x, A x⟫_ℝ)
    (x : E) (hz : ⟪x, A x⟫_ℝ = 0) : A x = 0 := by
  let b := hA.eigenvectorBasis (n := Module.finrank ℝ E) rfl
  let lam := hA.eigenvalues (n := Module.finrank ℝ E) rfl
  have hsum : (∑ i : Fin (Module.finrank ℝ E), lam i * (b.repr x i)^2) = 0 := by
    calc
      _ = ⟪x, A x⟫_ℝ := by
        rw [orthonormal_pairing_coordinates b]
        apply Finset.sum_congr rfl
        intro i hi
        rw [hA.eigenvectorBasis_apply_self_apply rfl]
        change lam i * (b.repr x i)^2 = b.repr x i * (lam i * b.repr x i)
        ring
      _ = 0 := hz
  have hterms : ∀ i : Fin (Module.finrank ℝ E),
      lam i * (b.repr x i)^2 = 0 := by
    intro i
    exact (Finset.sum_eq_zero_iff_of_nonneg
      (fun j hj => mul_nonneg (spectral_eigenvalue_nonneg A hA hpos j)
        (sq_nonneg (b.repr x j)))).mp hsum i (Finset.mem_univ i)
  apply b.repr.injective
  rw [map_zero]
  ext i
  rw [hA.eigenvectorBasis_apply_self_apply rfl]
  change lam i * b.repr x i = 0
  rcases mul_eq_zero.mp (hterms i) with hzero | hcoord
  · simp [hzero]
  · have hc : b.repr x i = 0 := sq_eq_zero_iff.mp hcoord
    simp [hc]

theorem operator_nonneg_of_energy_le (A B : E →ₗ[ℝ] E)
    (hApos : ∀ x : E, 0 ≤ ⟪x, A x⟫_ℝ)
    (hdom : ∀ x : E, ⟪x, A x⟫_ℝ ≤ ⟪x, B x⟫_ℝ) :
    ∀ x : E, 0 ≤ ⟪x, B x⟫_ℝ := fun x => (hApos x).trans (hdom x)

/-- Domination reverses the inclusion of kernels, even when both operators
have nontrivial constant or conserved modes. -/
theorem operator_kernel_le_of_energy_le (A B : E →ₗ[ℝ] E)
    (hA : A.IsSymmetric) (hApos : ∀ x : E, 0 ≤ ⟪x, A x⟫_ℝ)
    (hdom : ∀ x : E, ⟪x, A x⟫_ℝ ≤ ⟪x, B x⟫_ℝ) :
    B.ker ≤ A.ker := by
  intro x hx
  change B x = 0 at hx
  change A x = 0
  apply operator_eq_zero_of_energy_zero A hA hApos x
  apply le_antisymm
  · simpa only [hx, inner_zero_right] using hdom x
  · exact hApos x

/-- The kernel inclusion becomes a range inclusion by finite-dimensional
symmetry. No strict spectral gap or irreducibility premise is required. -/
theorem operator_range_le_of_energy_le (A B : E →ₗ[ℝ] E)
    (hA : A.IsSymmetric) (hB : B.IsSymmetric)
    (hApos : ∀ x : E, 0 ≤ ⟪x, A x⟫_ℝ)
    (hdom : ∀ x : E, ⟪x, A x⟫_ℝ ≤ ⟪x, B x⟫_ℝ) :
    A.range ≤ B.range := by
  have hker := operator_kernel_le_of_energy_le A B hA hApos hdom
  have hr := Submodule.orthogonal_le hker
  simpa only [LinearMap.orthogonal_ker, hA.adjoint_eq, hB.adjoint_eq] using hr

/-- Every actual reference Poisson source has an actual solution for the
dominating operator. This supplies existence rather than assuming it. -/
theorem operator_poisson_exists_of_energy_le (A B : E →ₗ[ℝ] E)
    (hA : A.IsSymmetric) (hB : B.IsSymmetric)
    (hApos : ∀ x : E, 0 ≤ ⟪x, A x⟫_ℝ)
    (hdom : ∀ x : E, ⟪x, A x⟫_ℝ ≤ ⟪x, B x⟫_ℝ)
    (f u₀ : E) (hu₀ : A u₀ = f) : ∃ u : E, B u = f := by
  have hf : f ∈ A.range := ⟨u₀, hu₀⟩
  exact operator_range_le_of_energy_le A B hA hB hApos hdom hf

/-- The completed-square comparison for actual Poisson solutions. -/
theorem operator_poisson_pairing_le (A B : E →ₗ[ℝ] E)
    (hA : A.IsSymmetric) (hApos : ∀ x : E, 0 ≤ ⟪x, A x⟫_ℝ)
    (hdom : ∀ x : E, ⟪x, A x⟫_ℝ ≤ ⟪x, B x⟫_ℝ)
    (f u₀ u : E) (hu₀ : A u₀ = f) (hu : B u = f) :
    ⟪f, u⟫_ℝ ≤ ⟪f, u₀⟫_ℝ := by
  have hcross : ⟪u₀, A u⟫_ℝ = ⟪f, u⟫_ℝ := by
    rw [← hA u₀ u, hu₀]
  have hnonneg := hApos (u₀ - u)
  simp only [map_sub, inner_sub_left, inner_sub_right] at hnonneg
  rw [hu₀, hcross, real_inner_comm f u₀, real_inner_comm f u] at hnonneg
  have hmono := hdom u
  rw [hu, real_inner_comm f u] at hmono
  linarith

/-- The Poisson pairing dominates every trial-vector variational value. -/
theorem operator_poisson_variational_le (H : E →ₗ[ℝ] E)
    (hH : H.IsSymmetric) (hpos : ∀ x : E, 0 ≤ ⟪x, H x⟫_ℝ)
    (f u v : E) (hu : H u = f) :
    2 * ⟪f, v⟫_ℝ - ⟪v, H v⟫_ℝ ≤ ⟪f, u⟫_ℝ := by
  have hcross : ⟪u, H v⟫_ℝ = ⟪f, v⟫_ℝ := by
    rw [← hH u v, hu]
  have hnonneg := hpos (u - v)
  simp only [map_sub, inner_sub_left, inner_sub_right] at hnonneg
  rw [hu, hcross, real_inner_comm f u, real_inner_comm f v] at hnonneg
  linarith

/-- A one-dimensional variational trial gives the useful count-energy lower
bound, while retaining the actual operator and Poisson solution. -/
theorem operator_poisson_pairing_lower (H : E →ₗ[ℝ] E)
    (hH : H.IsSymmetric) (hpos : ∀ x : E, 0 ≤ ⟪x, H x⟫_ℝ)
    (f u : E) (hu : H u = f) (he : 0 < ⟪f, H f⟫_ℝ) :
    ⟪f, f⟫_ℝ ^ 2 / ⟪f, H f⟫_ℝ ≤ ⟪f, u⟫_ℝ := by
  let t := ⟪f, f⟫_ℝ / ⟪f, H f⟫_ℝ
  calc
    _ = 2 * ⟪f, t • f⟫_ℝ - ⟪t • f, H (t • f)⟫_ℝ := by
      dsimp [t]
      simp only [map_smul, real_inner_smul_left, real_inner_smul_right]
      field_simp [ne_of_gt he]
      <;> ring
    _ ≤ _ := operator_poisson_variational_le H hH hpos f u (t • f) hu

theorem spectral_integral_lower_of_poisson (H : E →ₗ[ℝ] E)
    (hH : H.IsSymmetric) (hpos : ∀ x : E, 0 ≤ ⟪x, H x⟫_ℝ)
    (f u : E) (hu : H u = f) (he : 0 < ⟪f, H f⟫_ℝ) :
    ⟪f, f⟫_ℝ ^ 2 / ⟪f, H f⟫_ℝ ≤
      (∫ t : ℝ in Set.Ioi 0, ⟪f, spectralFlow H hH t f⟫_ℝ) := by
  rw [spectral_poisson_integral_of_solution H hH hpos f u hu]
  exact operator_poisson_pairing_lower H hH hpos f u hu he

/-- The new correlation is genuinely integrable because domination gives
a Poisson solution, including in the presence of zero eigenvalues. -/
theorem spectral_correlation_integrable_of_energy_le (A B : E →ₗ[ℝ] E)
    (hA : A.IsSymmetric) (hB : B.IsSymmetric)
    (hApos : ∀ x : E, 0 ≤ ⟪x, A x⟫_ℝ)
    (hdom : ∀ x : E, ⟪x, A x⟫_ℝ ≤ ⟪x, B x⟫_ℝ)
    (f u₀ : E) (hu₀ : A u₀ = f) :
    IntegrableOn (fun t : ℝ => ⟪f, spectralFlow B hB t f⟫_ℝ) (Set.Ioi 0) := by
  obtain ⟨u, hu⟩ := operator_poisson_exists_of_energy_le A B hA hB hApos hdom f u₀ hu₀
  rw [← hu]
  exact spectral_poisson_correlation_integrable B hB
    (operator_nonneg_of_energy_le A B hApos hdom) u

/-- An actual improper correlation integral is bounded by the reference
Poisson pairing; existence and integrability are proved above. -/
theorem spectral_integral_le_poisson_of_energy_le (A B : E →ₗ[ℝ] E)
    (hA : A.IsSymmetric) (hB : B.IsSymmetric)
    (hApos : ∀ x : E, 0 ≤ ⟪x, A x⟫_ℝ)
    (hdom : ∀ x : E, ⟪x, A x⟫_ℝ ≤ ⟪x, B x⟫_ℝ)
    (f u₀ : E) (hu₀ : A u₀ = f) :
    (∫ t : ℝ in Set.Ioi 0, ⟪f, spectralFlow B hB t f⟫_ℝ) ≤ ⟪f, u₀⟫_ℝ := by
  obtain ⟨u, hu⟩ := operator_poisson_exists_of_energy_le A B hA hB hApos hdom f u₀ hu₀
  rw [spectral_poisson_integral_of_solution B hB
    (operator_nonneg_of_energy_le A B hApos hdom) f u hu]
  exact operator_poisson_pairing_le A B hA hApos hdom f u₀ u hu₀ hu

/-- Monotonicity of the actual integrated correlation under quadratic-form
domination, without any invertibility assumption on the full operators. -/
theorem spectral_integral_mono_of_energy_le (A B : E →ₗ[ℝ] E)
    (hA : A.IsSymmetric) (hB : B.IsSymmetric)
    (hApos : ∀ x : E, 0 ≤ ⟪x, A x⟫_ℝ)
    (hdom : ∀ x : E, ⟪x, A x⟫_ℝ ≤ ⟪x, B x⟫_ℝ)
    (f u₀ : E) (hu₀ : A u₀ = f) :
    (∫ t : ℝ in Set.Ioi 0, ⟪f, spectralFlow B hB t f⟫_ℝ) ≤
      (∫ t : ℝ in Set.Ioi 0, ⟪f, spectralFlow A hA t f⟫_ℝ) := by
  rw [spectral_poisson_integral_of_solution A hA hApos f u₀ hu₀]
  exact spectral_integral_le_poisson_of_energy_le A B hA hB hApos hdom f u₀ hu₀

end FiniteSwap
