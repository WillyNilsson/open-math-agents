import FiniteSwap.OperatorComparison

/-!
# Convexity of actual Poisson pairings and correlation integrals

The form may have a kernel. The sources are connected to actual Poisson
solutions, and the conclusion concerns the spectral-flow improper integral.
Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped InnerProductSpace
open MeasureTheory

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E]

theorem operator_poisson_pairing_convex (A B C : E →ₗ[ℝ] E)
    (hA : A.IsSymmetric) (hB : B.IsSymmetric)
    (hApos : ∀ x : E, 0 ≤ ⟪x, A x⟫_ℝ)
    (hBpos : ∀ x : E, 0 ≤ ⟪x, B x⟫_ℝ)
    (a : ℝ) (ha : 0 ≤ a) (ha1 : a ≤ 1)
    (hform : ∀ x : E, ⟪x, C x⟫_ℝ =
      a * ⟪x, A x⟫_ℝ + (1 - a) * ⟪x, B x⟫_ℝ)
    (f uA uB uC : E) (huA : A uA = f) (huB : B uB = f)
    (huC : C uC = f) :
    ⟪f, uC⟫_ℝ ≤ a * ⟪f, uA⟫_ℝ + (1 - a) * ⟪f, uB⟫_ℝ := by
  have hleft := operator_poisson_variational_le A hA hApos f uA uC huA
  have hright := operator_poisson_variational_le B hB hBpos f uB uC huB
  have hsum := add_le_add (mul_le_mul_of_nonneg_left hleft ha)
    (mul_le_mul_of_nonneg_left hright (sub_nonneg.mpr ha1))
  have henergy := hform uC
  rw [huC, real_inner_comm uC f] at henergy
  nlinarith

theorem spectral_integral_convex_of_energy (A B C : E →ₗ[ℝ] E)
    (hA : A.IsSymmetric) (hB : B.IsSymmetric) (hC : C.IsSymmetric)
    (hApos : ∀ x : E, 0 ≤ ⟪x, A x⟫_ℝ)
    (hBpos : ∀ x : E, 0 ≤ ⟪x, B x⟫_ℝ)
    (a : ℝ) (ha : 0 ≤ a) (ha1 : a ≤ 1)
    (hform : ∀ x : E, ⟪x, C x⟫_ℝ =
      a * ⟪x, A x⟫_ℝ + (1 - a) * ⟪x, B x⟫_ℝ)
    (f uA uB uC : E) (huA : A uA = f) (huB : B uB = f)
    (huC : C uC = f) :
    (∫ t : ℝ in Set.Ioi 0, ⟪f, spectralFlow C hC t f⟫_ℝ) ≤
      a * (∫ t : ℝ in Set.Ioi 0, ⟪f, spectralFlow A hA t f⟫_ℝ) +
      (1 - a) * (∫ t : ℝ in Set.Ioi 0, ⟪f, spectralFlow B hB t f⟫_ℝ) := by
  have hCpos : ∀ x : E, 0 ≤ ⟪x, C x⟫_ℝ := by
    intro x
    rw [hform]
    exact add_nonneg (mul_nonneg ha (hApos x))
      (mul_nonneg (sub_nonneg.mpr ha1) (hBpos x))
  rw [spectral_poisson_integral_of_solution C hC hCpos f uC huC,
    spectral_poisson_integral_of_solution A hA hApos f uA huA,
    spectral_poisson_integral_of_solution B hB hBpos f uB huB]
  exact operator_poisson_pairing_convex A B C hA hB hApos hBpos a ha ha1
    hform f uA uB uC huA huB huC

end FiniteSwap
