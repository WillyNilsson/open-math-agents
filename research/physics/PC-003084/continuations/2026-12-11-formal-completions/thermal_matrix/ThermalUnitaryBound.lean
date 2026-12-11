import GibbsMatrixBound

/-! The operator-norm comparison for arbitrary finite unitary probes. -/

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace ThermalMatrix
noncomputable section
open PC3084.TraceBound

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

theorem symmetricResponse_le_norm_mul (K D : Matrix ι ι ℂ) :
    symmetricResponse K D ≤ ‖D‖ ^ 2 * hsSq K := by
  have hl := hsSq_mul_right_le K D
  have hr := hsSq_mul_le D K
  unfold symmetricResponse
  linarith

theorem traceResponse_unitary (ρ : Matrix ι ι ℂ) (U : Matrix.unitaryGroup ι ℂ) :
    traceResponse ρ (U : Matrix ι ι ℂ) = ρ.trace.re := by
  have hl : (U : Matrix ι ι ℂ)ᴴ * (U : Matrix ι ι ℂ) = 1 :=
    Unitary.coe_star_mul_self U
  have hr : (U : Matrix ι ι ℂ) * (U : Matrix ι ι ℂ)ᴴ = 1 :=
    Unitary.coe_mul_star_self U
  unfold traceResponse
  rw [hl, hr, mul_add, mul_one, Matrix.trace_add, Complex.add_re]
  ring

variable [Nonempty ι]

theorem hsSq_matrixHalfGibbs (β : ℝ) (H : Matrix ι ι ℂ) (hH : H.IsHermitian) :
    hsSq (matrixHalfGibbs β H) = 1 := by
  rw [← matrixHalfGibbs_eq_sqrt β H hH]
  unfold hsSq
  rw [(CFC.sqrt_nonneg (matrixGibbsDensity β H)).posSemidef.isHermitian.eq,
    CFC.sqrt_mul_sqrt_self _ (matrixGibbsDensity_posSemidef β H hH).nonneg,
    matrixGibbsDensity_trace_one β H hH]
  rfl

theorem matrix_symmetricResponse_le_norm (β : ℝ) (H : Matrix ι ι ℂ) (hH : H.IsHermitian)
    (D : Matrix ι ι ℂ) : symmetricResponse (matrixHalfGibbs β H) D ≤ ‖D‖ ^ 2 := by
  simpa only [hsSq_matrixHalfGibbs β H hH, mul_one] using
    symmetricResponse_le_norm_mul (matrixHalfGibbs β H) D

theorem matrix_unitary_response_one (β : ℝ) (H : Matrix ι ι ℂ) (hH : H.IsHermitian)
    (U : Matrix.unitaryGroup ι ℂ) :
    symmetricResponse (matrixHalfGibbs β H) (U : Matrix ι ι ℂ) = 1 := by
  rw [← matrixHalfGibbs_eq_sqrt β H hH,
    symmetricResponse_sqrt _ _ (matrixGibbsDensity_posSemidef β H hH),
    traceResponse_unitary, matrixGibbsDensity_trace_one β H hH]
  rfl

/-- No bandwidth hypothesis is used: the actual commutator operator norm
controls the canonical finite-temperature overlap of every unitary. -/
theorem matrix_unitary_norm_lower (β : ℝ) (H : Matrix ι ι ℂ) (hH : H.IsHermitian)
    (U : Matrix.unitaryGroup ι ℂ) :
    (Real.cosh ((|β| / 2) * ‖H * (U : Matrix ι ι ℂ) - (U : Matrix ι ι ℂ) * H‖))⁻¹ ≤
      regularizedTrace (matrixHalfGibbs β H) (U : Matrix ι ι ℂ) := by
  apply normalized_matrix_overlap_of_moment_le β H hH (U : Matrix ι ι ℂ) _ (norm_nonneg _)
  · exact matrix_unitary_response_one β H hH U
  · exact matrix_symmetricResponse_le_norm β H hH (commutator H (U : Matrix ι ι ℂ))

theorem gibbs_unitary_trace_bounds (β : ℝ) (H : Matrix ι ι ℂ) (hH : H.IsHermitian)
    (U : Matrix.unitaryGroup ι ℂ) :
    let K := CFC.sqrt (matrixGibbsDensity β H)
    (Real.cosh ((|β| / 2) * ‖H * (U : Matrix ι ι ℂ) - (U : Matrix ι ι ℂ) * H‖))⁻¹ ≤
        (K * (U : Matrix ι ι ℂ)ᴴ * K * (U : Matrix ι ι ℂ)).trace.re ∧
      (K * (U : Matrix ι ι ℂ)ᴴ * K * (U : Matrix ι ι ℂ)).trace.re ≤ 1 := by
  dsimp only
  rw [matrixHalfGibbs_eq_sqrt β H hH]
  refine ⟨matrix_unitary_norm_lower β H hH U, ?_⟩
  exact (matrix_gibbs_upper β H hH (U : Matrix ι ι ℂ)).trans_eq
    (matrix_unitary_response_one β H hH U)

end
end ThermalMatrix
