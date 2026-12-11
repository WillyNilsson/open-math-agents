import Mathlib

/-!
# A genuine time-integral / Poisson bridge for finite symmetric dynamics

The flow is constructed from the spectral theorem for the actual operator.
It has the identity initial condition, semigroup law, and derivative -H.
For a nonnegative operator and f = H u, its correlation is integrable and
the integral is exactly the Poisson pairing. Zero modes are handled directly.

Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators InnerProductSpace
open MeasureTheory

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E]

def spectralFlow (H : E →ₗ[ℝ] E) (hH : H.IsSymmetric) (t : ℝ) (x : E) : E :=
  (hH.eigenvectorBasis rfl).repr.symm
    (WithLp.toLp 2 (fun i : Fin (Module.finrank ℝ E) =>
      Real.exp (-(hH.eigenvalues rfl i) * t) * (hH.eigenvectorBasis rfl).repr x i))

theorem spectralFlow_coordinate (H : E →ₗ[ℝ] E) (hH : H.IsSymmetric)
    (t : ℝ) (x : E) (i : Fin (Module.finrank ℝ E)) :
    (hH.eigenvectorBasis rfl).repr (spectralFlow H hH t x) i =
      Real.exp (-(hH.eigenvalues rfl i) * t) * (hH.eigenvectorBasis rfl).repr x i := by
  simp [spectralFlow]

theorem spectralFlow_zero (H : E →ₗ[ℝ] E) (hH : H.IsSymmetric) (x : E) :
    spectralFlow H hH 0 x = x := by
  apply (hH.eigenvectorBasis rfl).repr.injective
  ext i
  simp [spectralFlow_coordinate]

theorem spectralFlow_semigroup (H : E →ₗ[ℝ] E) (hH : H.IsSymmetric)
    (s t : ℝ) (x : E) :
    spectralFlow H hH (s + t) x = spectralFlow H hH s (spectralFlow H hH t x) := by
  apply (hH.eigenvectorBasis rfl).repr.injective
  ext i
  simp only [spectralFlow_coordinate, mul_add, Real.exp_add]
  ring

theorem spectralFlow_sum (H : E →ₗ[ℝ] E) (hH : H.IsSymmetric) (t : ℝ) (x : E) :
    spectralFlow H hH t x =
      ∑ i : Fin (Module.finrank ℝ E),
        (Real.exp (-(hH.eigenvalues rfl i) * t) *
          (hH.eigenvectorBasis rfl).repr x i) • hH.eigenvectorBasis rfl i := by
  unfold spectralFlow
  exact ((hH.eigenvectorBasis rfl).sum_repr_symm _).symm

/-- The spectral construction is a solution of the original operator ODE. -/
theorem spectralFlow_hasDerivAt (H : E →ₗ[ℝ] E) (hH : H.IsSymmetric)
    (x : E) (t : ℝ) :
    HasDerivAt (fun s => spectralFlow H hH s x) (-H (spectralFlow H hH t x)) t := by
  let b := hH.eigenvectorBasis (n := Module.finrank ℝ E) rfl
  let lam := hH.eigenvalues (n := Module.finrank ℝ E) rfl
  have hd : ∀ i : Fin (Module.finrank ℝ E),
      HasDerivAt (fun s : ℝ => (Real.exp (-(lam i) * s) * b.repr x i) • b i)
        ((Real.exp (-(lam i) * t) * (-(lam i)) * b.repr x i) • b i) t := by
    intro i
    simpa only [id_eq, mul_one] using
      ((((hasDerivAt_id t).const_mul (-(lam i))).exp.mul_const (b.repr x i)).smul_const (b i))
  have hs := HasDerivAt.fun_sum (u := (Finset.univ : Finset (Fin (Module.finrank ℝ E))))
    (fun i hi => hd i)
  have hv : (∑ i : Fin (Module.finrank ℝ E),
      (Real.exp (-(lam i) * t) * (-(lam i)) * b.repr x i) • b i) =
      -H (spectralFlow H hH t x) := by
    rw [spectralFlow_sum, map_sum]
    simp_rw [map_smul, hH.apply_eigenvectorBasis rfl, smul_smul]
    rw [← Finset.sum_neg_distrib]
    apply Finset.sum_congr rfl
    intro i hi
    change (Real.exp (-(lam i) * t) * (-(lam i)) * b.repr x i) • b i =
      -((Real.exp (-(lam i) * t) * b.repr x i * lam i) • b i)
    rw [← neg_smul]
    congr 1
    ring
  rw [hv] at hs
  simpa only [← spectralFlow_sum, b, lam] using hs

theorem orthonormal_pairing_coordinates {ι : Type*} [Fintype ι]
    (b : OrthonormalBasis ι ℝ E) (x y : E) :
    ⟪x, y⟫_ℝ = ∑ i, b.repr x i * b.repr y i := by
  rw [← b.sum_inner_mul_inner x y]
  apply Finset.sum_congr rfl
  intro i hi
  rw [b.repr_apply_apply, b.repr_apply_apply, real_inner_comm x (b i)]

theorem spectralFlow_correlation (H : E →ₗ[ℝ] E) (hH : H.IsSymmetric)
    (f : E) (t : ℝ) :
    ⟪f, spectralFlow H hH t f⟫_ℝ =
      ∑ i : Fin (Module.finrank ℝ E),
        ((hH.eigenvectorBasis rfl).repr f i)^2 *
          Real.exp (-(hH.eigenvalues rfl i) * t) := by
  rw [orthonormal_pairing_coordinates (hH.eigenvectorBasis rfl)]
  apply Finset.sum_congr rfl
  intro i hi
  rw [spectralFlow_coordinate]
  ring

theorem spectral_eigenvalue_nonneg (H : E →ₗ[ℝ] E) (hH : H.IsSymmetric)
    (hpos : ∀ x : E, 0 ≤ ⟪x, H x⟫_ℝ) (i : Fin (Module.finrank ℝ E)) :
    0 ≤ hH.eigenvalues rfl i := by
  apply eigenvalue_nonneg_of_nonneg (hH.hasEigenvalue_eigenvalues rfl i)
  simpa only [RCLike.re_to_real] using hpos

theorem poisson_mode_integrable (lam a : ℝ) (hlam : 0 ≤ lam) :
    IntegrableOn (fun t : ℝ => (lam * a)^2 * Real.exp (-lam * t)) (Set.Ioi 0) := by
  by_cases hz : lam = 0
  · simp [hz]
  · have hp : 0 < lam := lt_of_le_of_ne hlam (Ne.symm hz)
    exact (integrableOn_exp_mul_Ioi (neg_neg_of_pos hp) 0).const_mul ((lam * a)^2)

theorem poisson_mode_integral (lam a : ℝ) (hlam : 0 ≤ lam) :
    (∫ t : ℝ in Set.Ioi 0, (lam * a)^2 * Real.exp (-lam * t)) = lam * a^2 := by
  by_cases hz : lam = 0
  · simp [hz]
  · have hp : 0 < lam := lt_of_le_of_ne hlam (Ne.symm hz)
    rw [integral_const_mul, integral_exp_mul_Ioi (neg_neg_of_pos hp) 0]
    simp only [mul_zero, Real.exp_zero]
    field_simp [hz]
    <;> ring

/-- A nonnegative symmetric finite operator has an integrable correlation
for every observable in its range, including when its kernel is nontrivial. -/
theorem spectral_poisson_correlation_integrable
    (H : E →ₗ[ℝ] E) (hH : H.IsSymmetric)
    (hpos : ∀ x : E, 0 ≤ ⟪x, H x⟫_ℝ) (u : E) :
    IntegrableOn (fun t : ℝ => ⟪H u, spectralFlow H hH t (H u)⟫_ℝ) (Set.Ioi 0) := by
  simp_rw [spectralFlow_correlation, hH.eigenvectorBasis_apply_self_apply rfl]
  exact integrable_finsetSum Finset.univ (fun i hi =>
    poisson_mode_integrable (hH.eigenvalues rfl i)
      ((hH.eigenvectorBasis rfl).repr u i) (spectral_eigenvalue_nonneg H hH hpos i))

/-- The actual improper correlation integral equals the Poisson pairing. -/
theorem spectral_poisson_integral
    (H : E →ₗ[ℝ] E) (hH : H.IsSymmetric)
    (hpos : ∀ x : E, 0 ≤ ⟪x, H x⟫_ℝ) (u : E) :
    (∫ t : ℝ in Set.Ioi 0, ⟪H u, spectralFlow H hH t (H u)⟫_ℝ) = ⟪H u, u⟫_ℝ := by
  simp_rw [spectralFlow_correlation, hH.eigenvectorBasis_apply_self_apply rfl]
  change (∫ t : ℝ in Set.Ioi 0,
    ∑ i : Fin (Module.finrank ℝ E),
      (hH.eigenvalues rfl i * (hH.eigenvectorBasis rfl).repr u i)^2 *
        Real.exp (-(hH.eigenvalues rfl i) * t)) = ⟪H u, u⟫_ℝ
  rw [integral_finsetSum Finset.univ (fun i hi =>
    poisson_mode_integrable (hH.eigenvalues rfl i)
      ((hH.eigenvectorBasis rfl).repr u i) (spectral_eigenvalue_nonneg H hH hpos i))]
  simp_rw [poisson_mode_integral _ _ (spectral_eigenvalue_nonneg H hH hpos _)]
  rw [orthonormal_pairing_coordinates (hH.eigenvectorBasis rfl)]
  apply Finset.sum_congr rfl
  intro i hi
  rw [hH.eigenvectorBasis_apply_self_apply rfl]
  change hH.eigenvalues rfl i * ((hH.eigenvectorBasis rfl).repr u i)^2 =
    (hH.eigenvalues rfl i * (hH.eigenvectorBasis rfl).repr u i) *
      (hH.eigenvectorBasis rfl).repr u i
  ring

theorem spectral_poisson_integral_of_solution
    (H : E →ₗ[ℝ] E) (hH : H.IsSymmetric)
    (hpos : ∀ x : E, 0 ≤ ⟪x, H x⟫_ℝ) (f u : E) (hu : H u = f) :
    (∫ t : ℝ in Set.Ioi 0, ⟪f, spectralFlow H hH t f⟫_ℝ) = ⟪f, u⟫_ℝ := by
  rw [← hu]
  exact spectral_poisson_integral H hH hpos u

end FiniteSwap
