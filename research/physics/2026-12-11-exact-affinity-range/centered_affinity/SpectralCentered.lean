import GibbsCentered

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace CenteredAffinity
noncomputable section
open FaithfulAffinity ThermalMatrix

variable {ι : Type*} [Fintype ι] [DecidableEq ι] [Nonempty ι]

/-- Actual least eigenvalue, with no supplied spectral endpoint. -/
def spectralMin (A : Matrix ι ι ℂ) (hA : A.IsHermitian) : ℝ :=
  Finset.univ.inf' Finset.univ_nonempty hA.eigenvalues

/-- Actual greatest eigenvalue, with no supplied spectral endpoint. -/
def spectralMax (A : Matrix ι ι ℂ) (hA : A.IsHermitian) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty hA.eigenvalues

def spectralCenter (A : Matrix ι ι ℂ) (hA : A.IsHermitian) : ℝ :=
  (spectralMax A hA + spectralMin A hA)/2

def spectralWidth (A : Matrix ι ι ℂ) (hA : A.IsHermitian) : ℝ :=
  spectralMax A hA - spectralMin A hA

lemma spectralMin_le_eigenvalue (A : Matrix ι ι ℂ) (hA : A.IsHermitian) (i : ι) :
    spectralMin A hA ≤ hA.eigenvalues i := Finset.inf'_le _ (Finset.mem_univ i)

lemma eigenvalue_le_spectralMax (A : Matrix ι ι ℂ) (hA : A.IsHermitian) (i : ι) :
    hA.eigenvalues i ≤ spectralMax A hA := Finset.le_sup' _ (Finset.mem_univ i)

lemma spectralMin_le_spectralMax (A : Matrix ι ι ℂ) (hA : A.IsHermitian) :
    spectralMin A hA ≤ spectralMax A hA :=
  (spectralMin_le_eigenvalue A hA (Classical.arbitrary ι)).trans
    (eigenvalue_le_spectralMax A hA (Classical.arbitrary ι))

lemma spectralWidth_nonneg (A : Matrix ι ι ℂ) (hA : A.IsHermitian) :
    0 ≤ spectralWidth A hA := sub_nonneg.mpr (spectralMin_le_spectralMax A hA)

lemma spectrum_bounds (A : Matrix ι ι ℂ) (hA : A.IsHermitian) (x : ℝ)
    (hx : x ∈ spectrum ℝ A) : spectralMin A hA ≤ x ∧ x ≤ spectralMax A hA := by
  rw [hA.spectrum_real_eq_range_eigenvalues] at hx
  rcases hx with ⟨i,rfl⟩
  exact ⟨spectralMin_le_eigenvalue A hA i,eigenvalue_le_spectralMax A hA i⟩

lemma spectralMax_mem_spectrum (A : Matrix ι ι ℂ) (hA : A.IsHermitian) :
    spectralMax A hA ∈ spectrum ℝ A := by
  rw [hA.spectrum_real_eq_range_eigenvalues]
  obtain ⟨i,_,hi⟩ := Finset.exists_mem_eq_sup' (Finset.univ_nonempty (α := ι)) hA.eigenvalues
  exact ⟨i,hi.symm⟩

omit [Nonempty ι] in
lemma cfc_sub_scalar (A : Matrix ι ι ℂ) (hA : A.IsHermitian) (c : ℝ) :
    cfc (fun x : ℝ => x-c) A = A-(c:ℂ) • 1 := by
  rw [cfc_sub (fun x : ℝ => x) (fun _ : ℝ => c) A,
    cfc_id' ℝ A hA.isSelfAdjoint,cfc_const c A hA.isSelfAdjoint]
  congr 1
  ext i j
  simp [Algebra.algebraMap_eq_smul_one,Complex.real_smul]

/-- The literal operator norm at the actual spectral midpoint is half the width. -/
theorem norm_sub_spectralCenter (A : Matrix ι ι ℂ) (hA : A.IsHermitian) :
    ‖A-(spectralCenter A hA:ℂ) • 1‖ = spectralWidth A hA/2 := by
  have hw : 0 ≤ spectralWidth A hA/2 := div_nonneg (spectralWidth_nonneg A hA) (by norm_num)
  rw [← cfc_sub_scalar A hA]
  apply le_antisymm
  · apply norm_cfc_le hw
    intro x hx
    have hb := spectrum_bounds A hA x hx
    rw [Real.norm_eq_abs,abs_le]
    unfold spectralCenter spectralWidth
    constructor <;> linarith
  · have h := norm_apply_le_norm_cfc (fun x : ℝ => x-spectralCenter A hA) A
      (spectralMax_mem_spectrum A hA) (by fun_prop) hA.isSelfAdjoint
    have heq : spectralMax A hA-spectralCenter A hA = spectralWidth A hA/2 := by
      unfold spectralCenter spectralWidth
      ring
    rw [Real.norm_eq_abs,heq,abs_of_nonneg hw] at h
    exact h

/-- The endpoint-ratio bound uses extrema computed from the actual logarithmic difference. -/
theorem faithful_affinity_spectral_ratio_bound (ρ σ : Matrix ι ι ℂ)
    (hρ : ρ.PosDef) (hσ : σ.PosDef) (htrρ : ρ.trace=1) (htrσ : σ.trace=1) :
    Real.cosh (spectralCenter (logDifference ρ σ) (logDifference_isHermitian ρ σ)/2) *
      (Real.cosh (spectralWidth (logDifference ρ σ) (logDifference_isHermitian ρ σ)/4))⁻¹ ≤
        affinity ρ σ := by
  have h := faithful_affinity_centered_norm_bound ρ σ
    (spectralCenter (logDifference ρ σ) (logDifference_isHermitian ρ σ)) hρ hσ htrρ htrσ
  unfold centeredLog at h
  rw [norm_sub_spectralCenter] at h
  have heq : spectralWidth (logDifference ρ σ) (logDifference_isHermitian ρ σ)/2/2 =
      spectralWidth (logDifference ρ σ) (logDifference_isHermitian ρ σ)/4 := by ring
  rwa [heq] at h

theorem faithful_affinity_spectral_width_bound (ρ σ : Matrix ι ι ℂ)
    (hρ : ρ.PosDef) (hσ : σ.PosDef) (htrρ : ρ.trace=1) (htrσ : σ.trace=1) :
    (Real.cosh (spectralWidth (logDifference ρ σ) (logDifference_isHermitian ρ σ)/4))⁻¹ ≤
      affinity ρ σ := by
  have h := faithful_affinity_centered_sech_bound ρ σ
    (spectralCenter (logDifference ρ σ) (logDifference_isHermitian ρ σ)) hρ hσ htrρ htrσ
  unfold centeredLog at h
  rw [norm_sub_spectralCenter] at h
  have heq : spectralWidth (logDifference ρ σ) (logDifference_isHermitian ρ σ)/2/2 =
      spectralWidth (logDifference ρ σ) (logDifference_isHermitian ρ σ)/4 := by ring
  rwa [heq] at h

/-- Spectral-width perturbation bound for actual Gibbs states, for every real beta. -/
theorem gibbs_spectral_width_bound (β : ℝ) (H K : Matrix ι ι ℂ)
    (hH : H.IsHermitian) (hK : K.IsHermitian) :
    (Real.cosh (|β| * spectralWidth (H-K) (hH.sub hK)/4))⁻¹ ≤
      affinity (matrixGibbsDensity β H) (matrixGibbsDensity β K) := by
  have h := gibbs_centered_norm_bound β (spectralCenter (H-K) (hH.sub hK)) H K hH hK
  rw [norm_sub_spectralCenter] at h
  have heq : |β| * (spectralWidth (H-K) (hH.sub hK)/2)/2 =
      |β| * spectralWidth (H-K) (hH.sub hK)/4 := by ring
  rwa [heq] at h

end
end CenteredAffinity
