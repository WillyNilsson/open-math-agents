import FaithfulSpectralLaw
import AffinityStrict

/-! Necessary and endpoint conditions for actual faithful quantum states.
Direction: Willy Nilsson. Mathematics and formalization: ChatGPT.
-/

noncomputable section
open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace FaithfulRange
open FaithfulAffinity ThermalAffinityRange
variable {ι : Type*} [Fintype ι] [DecidableEq ι] [Nonempty ι]

theorem faithful_affinity_strict_lower (ρ σ : Matrix ι ι ℂ)
    (hρ : ρ.PosDef) (hσ : σ.PosDef) (htrρ : ρ.trace = 1) (htrσ : σ.trace = 1)
    (hvar : (logMoment ρ σ)^2 < logFourthMoment ρ σ) :
    affinityFactor (logMoment ρ σ) < affinity ρ σ := by
  obtain ⟨w,y,hw,hy,hW,hM,hJ,hA⟩ := faithful_spectral_law ρ σ hρ hσ htrρ htrσ
  have h := finite_affinity_lower_strict Finset.univ w y
    (fun i _ => hw i) (fun i _ => hy i) hW (by rwa [hM,hJ])
  change affinityFactor (∑ i, w i * y i) <
    (∑ i, w i * (Real.cosh (Real.sqrt (y i) / 2))⁻¹) at h
  rwa [hM,hA] at h

theorem faithful_affinity_zero_variance (ρ σ : Matrix ι ι ℂ)
    (hρ : ρ.PosDef) (hσ : σ.PosDef) (htrρ : ρ.trace = 1) (htrσ : σ.trace = 1)
    (hvar : logFourthMoment ρ σ = (logMoment ρ σ)^2) :
    affinity ρ σ = affinityFactor (logMoment ρ σ) := by
  obtain ⟨w,y,hw,hy,hW,hM,hJ,hA⟩ := faithful_spectral_law ρ σ hρ hσ htrρ htrσ
  have h := finite_affinity_eq_of_zero_variance Finset.univ w y
    (fun i _ => hw i) hW (by rwa [hM,hJ])
  change (∑ i, w i * (Real.cosh (Real.sqrt (y i) / 2))⁻¹) =
    affinityFactor (∑ i, w i * y i) at h
  rwa [hM,hA] at h

theorem faithful_affinity_zero_mean (ρ σ : Matrix ι ι ℂ)
    (hρ : ρ.PosDef) (hσ : σ.PosDef) (htrρ : ρ.trace = 1) (htrσ : σ.trace = 1)
    (hzero : logMoment ρ σ = 0) :
    logFourthMoment ρ σ = 0 ∧ affinity ρ σ = 1 := by
  obtain ⟨w,y,hw,hy,hW,hM,hJ,hA⟩ := faithful_spectral_law ρ σ hρ hσ htrρ htrσ
  have h := finite_affinity_zero_mean Finset.univ w y
    (fun i _ => hw i) (fun i _ => hy i) hW (hM.trans hzero)
  change (∑ i, w i * y i^2) = 0 ∧
    (∑ i, w i * (Real.cosh (Real.sqrt (y i) / 2))⁻¹) = 1 at h
  rwa [hJ,hA] at h

theorem faithful_affinity_upper (ρ σ : Matrix ι ι ℂ)
    (hρ : ρ.PosDef) (hσ : σ.PosDef) (htrρ : ρ.trace = 1) (htrσ : σ.trace = 1) :
    affinity ρ σ ≤ upperAffinity (logMoment ρ σ) (logFourthMoment ρ σ) :=
  faithful_affinity_fourthMoment_upper ρ σ hρ hσ htrρ htrσ

/-- Complete necessary moment/affinity classification, including all endpoint cases. -/
theorem faithful_affinity_data_cases (ρ σ : Matrix ι ι ℂ)
    (hρ : ρ.PosDef) (hσ : σ.PosDef) (htrρ : ρ.trace = 1) (htrσ : σ.trace = 1) :
    (logMoment ρ σ = 0 ∧ logFourthMoment ρ σ = 0 ∧ affinity ρ σ = 1) ∨
    (0 < logMoment ρ σ ∧ logFourthMoment ρ σ = (logMoment ρ σ)^2 ∧
      affinity ρ σ = affinityFactor (logMoment ρ σ)) ∨
    (0 < logMoment ρ σ ∧ (logMoment ρ σ)^2 < logFourthMoment ρ σ ∧
      affinityFactor (logMoment ρ σ) < affinity ρ σ ∧
      affinity ρ σ ≤ upperAffinity (logMoment ρ σ) (logFourthMoment ρ σ)) := by
  by_cases hM : logMoment ρ σ = 0
  · exact Or.inl ⟨hM, faithful_affinity_zero_mean ρ σ hρ hσ htrρ htrσ hM⟩
  · have hpos : 0 < logMoment ρ σ := lt_of_le_of_ne
      (logMoment_nonneg ρ σ hρ.posSemidef hσ.posSemidef) (Ne.symm hM)
    by_cases hJ : logFourthMoment ρ σ = (logMoment ρ σ)^2
    · exact Or.inr (Or.inl ⟨hpos,hJ,
        faithful_affinity_zero_variance ρ σ hρ hσ htrρ htrσ hJ⟩)
    · have hlt : (logMoment ρ σ)^2 < logFourthMoment ρ σ :=
        lt_of_le_of_ne (logMoment_sq_le_fourthMoment ρ σ hρ hσ htrρ htrσ) (Ne.symm hJ)
      exact Or.inr (Or.inr ⟨hpos,hlt,
        faithful_affinity_strict_lower ρ σ hρ hσ htrρ htrσ hlt,
        faithful_affinity_upper ρ σ hρ hσ htrρ htrσ⟩)

end FaithfulRange
