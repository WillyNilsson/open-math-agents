import FaithfulFourth

/-! Actual finite faithful states have a normalized nonnegative squared-gap law.
All three identities are obtained from the already verified Gibbs/swap matrix bridge.
Direction: Willy Nilsson. Mathematics and formalization: ChatGPT.
-/

noncomputable section
open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace FaithfulRange
open FaithfulAffinity ThermalMatrix ThermalOverlap

variable {ι : Type*} [Fintype ι] [DecidableEq ι] [Nonempty ι]

theorem faithful_spectral_law (ρ σ : Matrix ι ι ℂ)
    (hρ : ρ.PosDef) (hσ : σ.PosDef) (htrρ : ρ.trace = 1) (htrσ : σ.trace = 1) :
    ∃ (w y : (ι × Bool) × (ι × Bool) → ℝ),
      (∀ i, 0 ≤ w i) ∧ (∀ i, 0 ≤ y i) ∧
      (∑ i, w i) = 1 ∧
      (∑ i, w i * y i) = logMoment ρ σ ∧
      (∑ i, w i * y i ^ 2) = logFourthMoment ρ σ ∧
      (∑ i, w i * (Real.cosh (Real.sqrt (y i) / 2))⁻¹) = affinity ρ σ := by
  let H := logHamiltonian ρ σ
  let hH : H.IsHermitian := logHamiltonian_isHermitian ρ σ
  let E := hH.eigenvalues
  let d := intensity (energyBasisProbe H hH swapMatrix)
  let w := gibbsWeight 1 E d
  let y := fun ij => gap E ij ^ 2
  obtain ⟨hR, hQ, hV⟩ := matrix_spectral_responses 1 H hH swapMatrix
  have hW := matrix_spectral_fourthMoment 1 H hH swapMatrix
  have hR1 : symmetricResponse (matrixHalfGibbs 1 H) swapMatrix = 1 :=
    matrix_unitary_response_one 1 H hH swapUnitary
  refine ⟨w, y, (fun i => gibbsWeight_nonneg 1 E d (intensity_nonneg _) i),
    (fun i => sq_nonneg _), ?_, ?_, ?_, ?_⟩
  · exact hR.symm.trans hR1
  · exact hV.symm.trans (logHamiltonian_moment ρ σ hρ hσ htrρ htrσ)
  · have hs : (∑ i, w i * y i ^ 2) = fourthEnergyMoment 1 E d := by
      simp only [w, y, fourthEnergyMoment, ← pow_mul]
    rw [hs, ← hW]
    exact logHamiltonian_fourthMoment ρ σ hρ hσ htrρ htrσ
  · have hs : (∑ i, w i * (Real.cosh (Real.sqrt (y i) / 2))⁻¹) =
        gibbsOverlap 1 E d := by
      rw [gibbsOverlap_spectral]
      apply Finset.sum_congr rfl
      intro i _
      have hc : Real.cosh (Real.sqrt (y i) / 2) =
          Real.cosh ((1 / 2 : ℝ) * gap E i) := by
        dsimp only [y]
        rw [Real.sqrt_sq_eq_abs]
        have ha : |gap E i| / 2 = |gap E i / 2| := by
          simp only [abs_div, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
        rw [ha, Real.cosh_abs]
        congr 1
        ring
      rw [hc]
      rfl
    rw [hs, ← hQ]
    exact logHamiltonian_overlap ρ σ hρ hσ htrρ htrσ

end FaithfulRange
