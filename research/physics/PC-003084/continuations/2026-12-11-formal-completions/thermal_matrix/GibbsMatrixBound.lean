import UnitaryThermalMatrix
import ThermalGibbs

/-! Actual finite Gibbs matrix exponentials and the thermal commutator-moment
inequality. No eigenbasis formula or transition-weight identity is assumed. -/

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace ThermalMatrix
noncomputable section
open PC3084.TraceBound ThermalOverlap

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

def matrixPartition (β : ℝ) (H : Matrix ι ι ℂ) : ℝ :=
  (NormedSpace.exp (((-β : ℝ) : ℂ) • H)).trace.re

def matrixGibbsDensity (β : ℝ) (H : Matrix ι ι ℂ) : Matrix ι ι ℂ :=
  (((matrixPartition β H)⁻¹ : ℝ) : ℂ) • NormedSpace.exp (((-β : ℝ) : ℂ) • H)

def matrixHalfGibbs (β : ℝ) (H : Matrix ι ι ℂ) : Matrix ι ι ℂ :=
  (((Real.sqrt (matrixPartition β H))⁻¹ : ℝ) : ℂ) •
    NormedSpace.exp (((-β / 2 : ℝ) : ℂ) • H)

theorem matrixPartition_diagonal (β : ℝ) (E : ι → ℝ) :
    matrixPartition β (realDiagonal E) = ThermalOverlap.partition β E := by
  unfold matrixPartition
  rw [realDiagonal_real_smul, exp_realDiagonal, trace_realDiagonal]
  rfl

theorem matrixGibbsDensity_diagonal (β : ℝ) (E : ι → ℝ) :
    matrixGibbsDensity β (realDiagonal E) = realDiagonal (gibbsProbability β E) := by
  unfold matrixGibbsDensity
  rw [matrixPartition_diagonal, realDiagonal_real_smul, exp_realDiagonal,
    realDiagonal_real_smul]
  congr 1
  funext i
  simp [gibbsProbability, div_eq_mul_inv, mul_comm]

theorem matrixHalfGibbs_diagonal (β : ℝ) (E : ι → ℝ) :
    matrixHalfGibbs β (realDiagonal E) = diagonalHalf (gibbsProbability β E) := by
  unfold matrixHalfGibbs
  rw [matrixPartition_diagonal, realDiagonal_real_smul, exp_realDiagonal,
    realDiagonal_real_smul]
  unfold diagonalHalf
  congr 1
  funext i
  rw [gibbsProbability, Real.sqrt_div (Real.exp_pos _).le, ThermalOverlap.sqrt_exp]
  rw [div_eq_mul_inv, mul_comm]
  congr 1
  congr 1
  ring

theorem matrixPartition_conjugate (U : Matrix.unitaryGroup ι ℂ) (β : ℝ)
    (H : Matrix ι ι ℂ) : matrixPartition β (conjugate U H) = matrixPartition β H := by
  unfold matrixPartition
  rw [← map_smul, exp_conjugate, trace_conjugate]

theorem matrixGibbsDensity_conjugate (U : Matrix.unitaryGroup ι ℂ) (β : ℝ)
    (H : Matrix ι ι ℂ) :
    matrixGibbsDensity β (conjugate U H) = conjugate U (matrixGibbsDensity β H) := by
  simp only [matrixGibbsDensity, matrixPartition_conjugate, ← map_smul, exp_conjugate]

theorem matrixHalfGibbs_conjugate (U : Matrix.unitaryGroup ι ℂ) (β : ℝ)
    (H : Matrix ι ι ℂ) :
    matrixHalfGibbs β (conjugate U H) = conjugate U (matrixHalfGibbs β H) := by
  simp only [matrixHalfGibbs, matrixPartition_conjugate, ← map_smul, exp_conjugate]

theorem matrixPartition_spectral (β : ℝ) (H : Matrix ι ι ℂ) (hH : H.IsHermitian) :
    matrixPartition β H = ThermalOverlap.partition β hH.eigenvalues := by
  have hs : H = conjugate hH.eigenvectorUnitary (realDiagonal hH.eigenvalues) :=
    hH.spectral_theorem
  calc
    _ = matrixPartition β (conjugate hH.eigenvectorUnitary (realDiagonal hH.eigenvalues)) :=
      congrArg (matrixPartition β) hs
    _ = _ := by rw [matrixPartition_conjugate, matrixPartition_diagonal]

theorem matrixPartition_pos [Nonempty ι] (β : ℝ) (H : Matrix ι ι ℂ) (hH : H.IsHermitian) :
    0 < matrixPartition β H := by
  rw [matrixPartition_spectral β H hH]
  exact ThermalOverlap.partition_pos _ _

theorem matrixGibbsDensity_spectral (β : ℝ) (H : Matrix ι ι ℂ) (hH : H.IsHermitian) :
    matrixGibbsDensity β H = conjugate hH.eigenvectorUnitary
      (realDiagonal (gibbsProbability β hH.eigenvalues)) := by
  have hs : H = conjugate hH.eigenvectorUnitary (realDiagonal hH.eigenvalues) :=
    hH.spectral_theorem
  calc
    _ = matrixGibbsDensity β (conjugate hH.eigenvectorUnitary (realDiagonal hH.eigenvalues)) :=
      congrArg (matrixGibbsDensity β) hs
    _ = _ := by rw [matrixGibbsDensity_conjugate, matrixGibbsDensity_diagonal]

theorem matrixHalfGibbs_spectral (β : ℝ) (H : Matrix ι ι ℂ) (hH : H.IsHermitian) :
    matrixHalfGibbs β H = conjugate hH.eigenvectorUnitary
      (diagonalHalf (gibbsProbability β hH.eigenvalues)) := by
  have hs : H = conjugate hH.eigenvectorUnitary (realDiagonal hH.eigenvalues) :=
    hH.spectral_theorem
  calc
    _ = matrixHalfGibbs β (conjugate hH.eigenvectorUnitary (realDiagonal hH.eigenvalues)) :=
      congrArg (matrixHalfGibbs β) hs
    _ = _ := by rw [matrixHalfGibbs_conjugate, matrixHalfGibbs_diagonal]

variable [Nonempty ι]

theorem matrixGibbsDensity_posSemidef (β : ℝ) (H : Matrix ι ι ℂ) (hH : H.IsHermitian) :
    (matrixGibbsDensity β H).PosSemidef := by
  rw [matrixGibbsDensity_spectral β H hH]
  apply conjugate_posSemidef
  exact realDiagonal_posSemidef _ (fun i ↦ (gibbsProbability_pos β hH.eigenvalues i).le)

theorem matrixGibbsDensity_trace_one (β : ℝ) (H : Matrix ι ι ℂ) (hH : H.IsHermitian) :
    (matrixGibbsDensity β H).trace = 1 := by
  rw [matrixGibbsDensity_spectral β H hH, trace_conjugate, trace_realDiagonal,
    sum_gibbsProbability]
  rfl

theorem matrixHalfGibbs_eq_sqrt (β : ℝ) (H : Matrix ι ι ℂ) (hH : H.IsHermitian) :
    CFC.sqrt (matrixGibbsDensity β H) = matrixHalfGibbs β H := by
  apply CFC.sqrt_unique
  · rw [matrixHalfGibbs_spectral β H hH, ← map_mul,
      diagonalHalf_mul_self _ (fun i ↦ (gibbsProbability_pos β hH.eigenvalues i).le),
      ← matrixGibbsDensity_spectral β H hH]
  · rw [matrixHalfGibbs_spectral β H hH]
    exact (conjugate_posSemidef _ _ (realDiagonal_posSemidef
      (fun i ↦ Real.sqrt (gibbsProbability β hH.eigenvalues i))
      (fun i ↦ Real.sqrt_nonneg (gibbsProbability β hH.eigenvalues i)))).nonneg

theorem diagonal_symmetricResponse (β : ℝ) (E : ι → ℝ) (D : Matrix ι ι ℂ) :
    symmetricResponse (matrixHalfGibbs β (realDiagonal E)) D =
      symmetricMass β E (intensity D) := by
  rw [matrixHalfGibbs_diagonal, symmetricResponse_diagonalHalf _
    (fun i ↦ (gibbsProbability_pos β E i).le)]
  rfl

omit [Nonempty ι] in
theorem diagonal_regularizedTrace (β : ℝ) (E : ι → ℝ) (D : Matrix ι ι ℂ) :
    regularizedTrace (matrixHalfGibbs β (realDiagonal E)) D =
      gibbsOverlap β E (intensity D) := by
  rw [matrixHalfGibbs_diagonal, regularized_diagonalHalf]
  rfl

theorem diagonal_commutatorMoment (β : ℝ) (E : ι → ℝ) (D : Matrix ι ι ℂ) :
    commutatorMoment (matrixHalfGibbs β (realDiagonal E)) (realDiagonal E) D =
      energyMoment β E (intensity D) := by
  rw [matrixHalfGibbs_diagonal, commutatorMoment_diagonal _ _
    (fun i ↦ (gibbsProbability_pos β E i).le)]
  rfl

theorem diagonal_gibbs_moment_lower (β : ℝ) (E : ι → ℝ) (D : Matrix ι ι ℂ)
    (hR : 0 < symmetricResponse (matrixHalfGibbs β (realDiagonal E)) D) :
    symmetricResponse (matrixHalfGibbs β (realDiagonal E)) D /
        Real.cosh ((|β| / 2) * Real.sqrt
          (commutatorMoment (matrixHalfGibbs β (realDiagonal E)) (realDiagonal E) D /
            symmetricResponse (matrixHalfGibbs β (realDiagonal E)) D)) ≤
      regularizedTrace (matrixHalfGibbs β (realDiagonal E)) D := by
  rw [diagonal_symmetricResponse] at hR
  rw [diagonal_symmetricResponse, diagonal_commutatorMoment, diagonal_regularizedTrace]
  exact gibbsOverlap_moment_lower β E (intensity D) (intensity_nonneg D) hR

theorem diagonal_gibbs_upper (β : ℝ) (E : ι → ℝ) (D : Matrix ι ι ℂ) :
    regularizedTrace (matrixHalfGibbs β (realDiagonal E)) D ≤
      symmetricResponse (matrixHalfGibbs β (realDiagonal E)) D := by
  rw [diagonal_regularizedTrace, diagonal_symmetricResponse]
  exact gibbsOverlap_upper β E (intensity D) (intensity_nonneg D)

def energyBasisProbe (H : Matrix ι ι ℂ) (hH : H.IsHermitian) (D : Matrix ι ι ℂ) :
    Matrix ι ι ℂ := (conjugate hH.eigenvectorUnitary).symm D

/-- All three energy-basis identities are derived for the actual Gibbs matrices. -/
theorem matrix_spectral_responses (β : ℝ) (H : Matrix ι ι ℂ) (hH : H.IsHermitian)
    (D : Matrix ι ι ℂ) :
    symmetricResponse (matrixHalfGibbs β H) D =
        symmetricMass β hH.eigenvalues (intensity (energyBasisProbe H hH D)) ∧
      regularizedTrace (matrixHalfGibbs β H) D =
        gibbsOverlap β hH.eigenvalues (intensity (energyBasisProbe H hH D)) ∧
      commutatorMoment (matrixHalfGibbs β H) H D =
        energyMoment β hH.eigenvalues (intensity (energyBasisProbe H hH D)) := by
  let U := hH.eigenvectorUnitary
  let E := hH.eigenvalues
  let A := energyBasisProbe H hH D
  have hD : conjugate U A = D := (conjugate U).apply_symm_apply D
  have hH' : H = conjugate U (realDiagonal E) := hH.spectral_theorem
  have hK : matrixHalfGibbs β H = conjugate U (matrixHalfGibbs β (realDiagonal E)) := by
    rw [matrixHalfGibbs_diagonal]
    exact matrixHalfGibbs_spectral β H hH
  have hR : symmetricResponse (matrixHalfGibbs β H) D =
      symmetricResponse (matrixHalfGibbs β (realDiagonal E)) A := by
    rw [hK, ← hD, symmetricResponse_conjugate]
  have hQ : regularizedTrace (matrixHalfGibbs β H) D =
      regularizedTrace (matrixHalfGibbs β (realDiagonal E)) A := by
    rw [hK, ← hD, regularizedTrace_conjugate]
  have hV : commutatorMoment (matrixHalfGibbs β H) H D =
      commutatorMoment (matrixHalfGibbs β (realDiagonal E)) (realDiagonal E) A := by
    rw [hK, hH', ← hD, commutatorMoment_conjugate]
  exact ⟨hR.trans (diagonal_symmetricResponse β E A),
    hQ.trans (diagonal_regularizedTrace β E A), hV.trans (diagonal_commutatorMoment β E A)⟩

omit [Nonempty ι] [DecidableEq ι] in
theorem symmetricResponse_nonneg (K D : Matrix ι ι ℂ) : 0 ≤ symmetricResponse K D :=
  div_nonneg (add_nonneg (hsSq_nonneg _) (hsSq_nonneg _)) (by norm_num)

theorem matrix_regularizedTrace_nonneg (β : ℝ) (H : Matrix ι ι ℂ) (hH : H.IsHermitian)
    (D : Matrix ι ι ℂ) : 0 ≤ regularizedTrace (matrixHalfGibbs β H) D := by
  rw [(matrix_spectral_responses β H hH D).2.1]
  unfold gibbsOverlap
  apply Finset.sum_nonneg
  intro ij _
  exact mul_nonneg (mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)) (intensity_nonneg _ _)

theorem matrix_gibbs_upper (β : ℝ) (H : Matrix ι ι ℂ) (hH : H.IsHermitian)
    (D : Matrix ι ι ℂ) :
    regularizedTrace (matrixHalfGibbs β H) D ≤ symmetricResponse (matrixHalfGibbs β H) D := by
  obtain ⟨hR, hQ, hV⟩ := matrix_spectral_responses β H hH D
  rw [hR, hQ]
  exact gibbsOverlap_upper _ _ _ (intensity_nonneg _)

theorem matrix_gibbs_moment_lower_of_pos (β : ℝ) (H : Matrix ι ι ℂ) (hH : H.IsHermitian)
    (D : Matrix ι ι ℂ) (hpos : 0 < symmetricResponse (matrixHalfGibbs β H) D) :
    symmetricResponse (matrixHalfGibbs β H) D /
        Real.cosh ((|β| / 2) * Real.sqrt
          (commutatorMoment (matrixHalfGibbs β H) H D /
            symmetricResponse (matrixHalfGibbs β H) D)) ≤
      regularizedTrace (matrixHalfGibbs β H) D := by
  obtain ⟨hR, hQ, hV⟩ := matrix_spectral_responses β H hH D
  rw [hR] at hpos
  rw [hR, hQ, hV]
  exact gibbsOverlap_moment_lower _ _ _ (intensity_nonneg _) hpos

/-- The response-zero case is included: the lower expression then equals zero. -/
theorem matrix_gibbs_moment_lower (β : ℝ) (H : Matrix ι ι ℂ) (hH : H.IsHermitian)
    (D : Matrix ι ι ℂ) :
    symmetricResponse (matrixHalfGibbs β H) D /
        Real.cosh ((|β| / 2) * Real.sqrt
          (commutatorMoment (matrixHalfGibbs β H) H D /
            symmetricResponse (matrixHalfGibbs β H) D)) ≤
      regularizedTrace (matrixHalfGibbs β H) D := by
  by_cases hpos : 0 < symmetricResponse (matrixHalfGibbs β H) D
  · exact matrix_gibbs_moment_lower_of_pos β H hH D hpos
  · have hzero : symmetricResponse (matrixHalfGibbs β H) D = 0 :=
      le_antisymm (le_of_not_gt hpos) (symmetricResponse_nonneg _ _)
    rw [hzero, zero_div]
    exact matrix_regularizedTrace_nonneg β H hH D

/-- Arbitrary finite Hermitian H, arbitrary complex D, actual normalized Gibbs
density and its canonical positive square root. All spectral bridges are proved. -/
theorem gibbs_matrix_overlap_bounds (β : ℝ) (H : Matrix ι ι ℂ) (hH : H.IsHermitian)
    (D : Matrix ι ι ℂ) :
    let K := CFC.sqrt (matrixGibbsDensity β H)
    let R := symmetricResponse K D
    let V := commutatorMoment K H D
    R / Real.cosh ((|β| / 2) * Real.sqrt (V / R)) ≤ regularizedTrace K D ∧
      regularizedTrace K D ≤ R := by
  dsimp only
  rw [matrixHalfGibbs_eq_sqrt β H hH]
  exact ⟨matrix_gibbs_moment_lower β H hH D, matrix_gibbs_upper β H hH D⟩

theorem normalized_matrix_overlap_of_moment_le (β : ℝ) (H : Matrix ι ι ℂ)
    (hH : H.IsHermitian) (D : Matrix ι ι ℂ) (κ : ℝ) (hκ : 0 ≤ κ)
    (hR : symmetricResponse (matrixHalfGibbs β H) D = 1)
    (hV : commutatorMoment (matrixHalfGibbs β H) H D ≤ κ ^ 2) :
    (Real.cosh ((|β| / 2) * κ))⁻¹ ≤ regularizedTrace (matrixHalfGibbs β H) D := by
  obtain ⟨hRs, hQs, hVs⟩ := matrix_spectral_responses β H hH D
  rw [hRs] at hR
  rw [hVs] at hV
  rw [hQs]
  exact gibbsOverlap_normalized_of_moment_le _ _ _ (intensity_nonneg _) hR hκ hV

/-- Symmetric ordinary response, written entirely as a density-matrix trace. -/
def traceResponse (ρ D : Matrix ι ι ℂ) : ℝ :=
  (ρ * (Dᴴ * D + D * Dᴴ)).trace.re / 2

omit [Nonempty ι] in
theorem symmetricResponse_eq_trace (K D : Matrix ι ι ℂ) (hK : K.IsHermitian) :
    symmetricResponse K D = traceResponse (K * K) D := by
  have hleft : ((Dᴴ * K) * (K * D)).trace = (K * K * (D * Dᴴ)).trace := by
    calc
      _ = (Dᴴ * (K * K * D)).trace := by simp only [mul_assoc]
      _ = ((K * K * D) * Dᴴ).trace := Matrix.trace_mul_comm _ _
      _ = _ := by simp only [mul_assoc]
  have hright : ((K * Dᴴ) * (D * K)).trace = (K * K * (Dᴴ * D)).trace := by
    calc
      _ = (K * (Dᴴ * D) * K).trace := by simp only [mul_assoc]
      _ = _ := Matrix.trace_mul_cycle _ _ _
  unfold symmetricResponse hsSq traceResponse
  rw [Matrix.conjTranspose_mul, Matrix.conjTranspose_mul, hK.eq, hleft, hright,
    mul_add, Matrix.trace_add, Complex.add_re]
  ring

omit [Nonempty ι] in
theorem symmetricResponse_sqrt (ρ D : Matrix ι ι ℂ) (hρ : ρ.PosSemidef) :
    symmetricResponse (CFC.sqrt ρ) D = traceResponse ρ D := by
  rw [symmetricResponse_eq_trace _ _ (CFC.sqrt_nonneg ρ).posSemidef.isHermitian,
    CFC.sqrt_mul_sqrt_self ρ hρ.nonneg]

/-- The complete density/trace formulation, with actual Gibbs exponential,
canonical square root, and the actual matrix commutator [H,D]. -/
theorem gibbs_trace_moment_bounds (β : ℝ) (H : Matrix ι ι ℂ) (hH : H.IsHermitian)
    (D : Matrix ι ι ℂ) :
    let ρ := matrixGibbsDensity β H
    let K := CFC.sqrt ρ
    let R := traceResponse ρ D
    let V := traceResponse ρ (H * D - D * H)
    R / Real.cosh ((|β| / 2) * Real.sqrt (V / R)) ≤ (K * Dᴴ * K * D).trace.re ∧
      (K * Dᴴ * K * D).trace.re ≤ R := by
  have h := gibbs_matrix_overlap_bounds β H hH D
  dsimp only at h ⊢
  simpa only [commutatorMoment, commutator, regularizedTrace,
    symmetricResponse_sqrt _ _ (matrixGibbsDensity_posSemidef β H hH)] using h

end
end ThermalMatrix
