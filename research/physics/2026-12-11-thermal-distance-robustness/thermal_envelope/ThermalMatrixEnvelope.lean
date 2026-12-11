import ThermalEnvelope
import ThermalUnitaryBound

/-!
# A two-sided energy-bandwidth envelope for actual Gibbs matrix overlaps

The lower moment bound and the new upper secant bound use the same actual
matrix exponential, canonical positive square root, and energy commutator.
Willy Nilsson directed the research. ChatGPT performed the formalization.
-/

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace ThermalMatrix
noncomputable section
open ThermalOverlap

variable {ι : Type*} [Fintype ι] [DecidableEq ι] [Nonempty ι]

theorem matrix_gibbs_bandwidth_upper (β : ℝ) (H : Matrix ι ι ℂ)
    (hH : H.IsHermitian) (D : Matrix ι ι ℂ) {Ω : ℝ} (hΩ : 0 < Ω)
    (hgap : ∀ i j, |hH.eigenvalues i - hH.eigenvalues j| ≤ Ω) :
    regularizedTrace (matrixHalfGibbs β H) D ≤
      symmetricResponse (matrixHalfGibbs β H) D -
        ((1 - (Real.cosh ((β / 2) * Ω))⁻¹) / Ω ^ 2) *
          commutatorMoment (matrixHalfGibbs β H) H D := by
  obtain ⟨hR, hQ, hV⟩ := matrix_spectral_responses β H hH D
  rw [hR, hQ, hV]
  exact gibbsOverlap_bandwidth_upper β hH.eigenvalues
    (intensity (energyBasisProbe H hH D)) (intensity_nonneg _) hΩ
    (fun ij => hgap ij.1 ij.2)

/-- Both endpoints of the envelope for the literal normalized Gibbs density.
The response-zero case is included. The bandwidth need not be minimal. -/
theorem gibbs_trace_bandwidth_bounds (β : ℝ) (H : Matrix ι ι ℂ)
    (hH : H.IsHermitian) (D : Matrix ι ι ℂ) {Ω : ℝ} (hΩ : 0 < Ω)
    (hgap : ∀ i j, |hH.eigenvalues i - hH.eigenvalues j| ≤ Ω) :
    let ρ := matrixGibbsDensity β H
    let K := CFC.sqrt ρ
    let R := traceResponse ρ D
    let V := traceResponse ρ (H * D - D * H)
    R / Real.cosh ((|β| / 2) * Real.sqrt (V / R)) ≤
        (K * Dᴴ * K * D).trace.re ∧
      (K * Dᴴ * K * D).trace.re ≤
        R - ((1 - (Real.cosh ((β / 2) * Ω))⁻¹) / Ω ^ 2) * V := by
  have hl := (gibbs_trace_moment_bounds β H hH D).1
  have hu := matrix_gibbs_bandwidth_upper β H hH D hΩ hgap
  rw [← matrixHalfGibbs_eq_sqrt β H hH] at hu
  dsimp only at hl ⊢
  refine ⟨hl, ?_⟩
  simpa only [commutatorMoment, commutator, regularizedTrace,
    symmetricResponse_sqrt _ _ (matrixGibbsDensity_posSemidef β H hH)] using hu

theorem gibbs_unitary_bandwidth_upper (β : ℝ) (H : Matrix ι ι ℂ)
    (hH : H.IsHermitian) (U : Matrix.unitaryGroup ι ℂ) {Ω : ℝ} (hΩ : 0 < Ω)
    (hgap : ∀ i j, |hH.eigenvalues i - hH.eigenvalues j| ≤ Ω) :
    regularizedTrace (matrixHalfGibbs β H) (U : Matrix ι ι ℂ) ≤
      1 - ((1 - (Real.cosh ((β / 2) * Ω))⁻¹) / Ω ^ 2) *
        commutatorMoment (matrixHalfGibbs β H) H (U : Matrix ι ι ℂ) := by
  simpa only [matrix_unitary_response_one β H hH U] using
    matrix_gibbs_bandwidth_upper β H hH (U : Matrix ι ι ℂ) hΩ hgap

/-- The generalized skew-information deficit has quantitative lower and upper
bounds in terms of its energy-transfer moment. For Hermitian D this deficit
is the Wigner--Yanase skew information. -/
theorem gibbs_trace_deficit_bounds (β : ℝ) (H : Matrix ι ι ℂ)
    (hH : H.IsHermitian) (D : Matrix ι ι ℂ) {Ω : ℝ} (hΩ : 0 < Ω)
    (hgap : ∀ i j, |hH.eigenvalues i - hH.eigenvalues j| ≤ Ω) :
    let ρ := matrixGibbsDensity β H
    let K := CFC.sqrt ρ
    let R := traceResponse ρ D
    let V := traceResponse ρ (H * D - D * H)
    ((1 - (Real.cosh ((β / 2) * Ω))⁻¹) / Ω ^ 2) * V ≤
        R - (K * Dᴴ * K * D).trace.re ∧
      R - (K * Dᴴ * K * D).trace.re ≤
        R - R / Real.cosh ((|β| / 2) * Real.sqrt (V / R)) := by
  obtain ⟨hl, hu⟩ := gibbs_trace_bandwidth_bounds β H hH D hΩ hgap
  dsimp only at hl hu ⊢
  constructor <;> linarith

/-- An enclosing energy interval supplies the bandwidth hypothesis. -/
theorem gibbs_trace_bandwidth_of_interval (β : ℝ) (H : Matrix ι ι ℂ)
    (hH : H.IsHermitian) (D : Matrix ι ι ℂ) {a b : ℝ} (hab : a < b)
    (hE : ∀ i, a ≤ hH.eigenvalues i ∧ hH.eigenvalues i ≤ b) :
    regularizedTrace (matrixHalfGibbs β H) D ≤
      symmetricResponse (matrixHalfGibbs β H) D -
        ((1 - (Real.cosh ((β / 2) * (b - a)))⁻¹) / (b - a) ^ 2) *
          commutatorMoment (matrixHalfGibbs β H) H D := by
  apply matrix_gibbs_bandwidth_upper β H hH D (sub_pos.mpr hab)
  intro i j
  apply abs_le.mpr
  constructor <;> linarith [(hE i).1, (hE i).2, (hE j).1, (hE j).2]

end
end ThermalMatrix
