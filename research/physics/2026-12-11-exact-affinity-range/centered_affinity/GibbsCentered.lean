import CenteredAffinityMain

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace CenteredAffinity
noncomputable section
open FaithfulAffinity ThermalMatrix

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

set_option backward.isDefEq.respectTransparency false in
attribute [-instance] Matrix.SpecialLinearGroup.hasCoeToGeneralLinearGroup in
open scoped Matrix.Norms.Operator in
lemma matrix_exp_isUnit (A : Matrix ι ι ℂ) : IsUnit (NormedSpace.exp A) :=
  NormedSpace.isUnit_exp A

/-- The literal normalized Gibbs logarithm, including the partition function. -/
def gibbsLog (β : ℝ) (H : Matrix ι ι ℂ) : Matrix ι ι ℂ :=
  (((-β:ℝ):ℂ) • H) - (Real.log (matrixPartition β H):ℂ) • 1

lemma gibbsLog_isHermitian (β : ℝ) (H : Matrix ι ι ℂ) (hH : H.IsHermitian) :
    (gibbsLog β H).IsHermitian := by
  apply (hH.smul (by simp [IsSelfAdjoint])).sub
  exact (Matrix.isHermitian_one).smul (by simp [IsSelfAdjoint])

variable [Nonempty ι]

lemma matrixGibbsDensity_eq_exp_gibbsLog (β : ℝ) (H : Matrix ι ι ℂ) (hH : H.IsHermitian) :
    matrixGibbsDensity β H = NormedSpace.exp (gibbsLog β H) := by
  unfold matrixGibbsDensity gibbsLog
  symm
  have h := exp_add_real_identity (((-β:ℝ):ℂ) • H) (-Real.log (matrixPartition β H))
  simpa only [sub_eq_add_neg,Complex.ofReal_neg,neg_smul,
    Real.exp_neg,Real.exp_log (matrixPartition_pos β H hH)] using h

lemma matrixGibbsDensity_log (β : ℝ) (H : Matrix ι ι ℂ) (hH : H.IsHermitian) :
    CFC.log (matrixGibbsDensity β H) = gibbsLog β H := by
  rw [matrixGibbsDensity_eq_exp_gibbsLog β H hH]
  exact CFC.log_exp _ (gibbsLog_isHermitian β H hH).isSelfAdjoint

lemma matrixGibbsDensity_posDef (β : ℝ) (H : Matrix ι ι ℂ) (hH : H.IsHermitian) :
    (matrixGibbsDensity β H).PosDef := by
  rw [matrixGibbsDensity_eq_exp_gibbsLog β H hH]
  exact ((matrix_exp_isUnit (gibbsLog β H)).isStrictlyPositive
    (gibbsLog_isHermitian β H hH).isSelfAdjoint.exp_nonneg).posDef

/-- The scalar normalization shift between the two actual Gibbs logarithms. -/
def normalizationShift (β : ℝ) (H K : Matrix ι ι ℂ) : ℝ :=
  Real.log (matrixPartition β K) - Real.log (matrixPartition β H)

lemma gibbs_centeredLog (β r : ℝ) (H K : Matrix ι ι ℂ)
    (hH : H.IsHermitian) (hK : K.IsHermitian) :
    centeredLog (matrixGibbsDensity β H) (matrixGibbsDensity β K)
      (normalizationShift β H K - β*r) =
        ((-β:ℝ):ℂ) • (H-K-(r:ℂ) • 1) := by
  unfold centeredLog logDifference
  rw [matrixGibbsDensity_log β H hH,matrixGibbsDensity_log β K hK]
  unfold gibbsLog normalizationShift
  simp only [Complex.ofReal_sub,Complex.ofReal_mul,Complex.ofReal_neg]
  module

lemma gibbs_centeredLog_norm (β r : ℝ) (H K : Matrix ι ι ℂ)
    (hH : H.IsHermitian) (hK : K.IsHermitian) :
    ‖centeredLog (matrixGibbsDensity β H) (matrixGibbsDensity β K)
      (normalizationShift β H K - β*r)‖ = |β| * ‖H-K-(r:ℂ) • 1‖ := by
  rw [gibbs_centeredLog β r H K hH hK,norm_smul]
  simp only [Complex.norm_real,Real.norm_eq_abs,abs_neg]

/-- A partition-sensitive comparison for arbitrary actual normalized Gibbs states. -/
theorem gibbs_centered_ratio_bound (β r : ℝ) (H K : Matrix ι ι ℂ)
    (hH : H.IsHermitian) (hK : K.IsHermitian) :
    Real.cosh ((normalizationShift β H K - β*r)/2) *
      (Real.cosh (|β| * ‖H-K-(r:ℂ) • 1‖/2))⁻¹ ≤
        affinity (matrixGibbsDensity β H) (matrixGibbsDensity β K) := by
  have h := faithful_affinity_centered_norm_bound (matrixGibbsDensity β H)
    (matrixGibbsDensity β K) (normalizationShift β H K - β*r)
    (matrixGibbsDensity_posDef β H hH) (matrixGibbsDensity_posDef β K hK)
    (matrixGibbsDensity_trace_one β H hH) (matrixGibbsDensity_trace_one β K hK)
  rwa [gibbs_centeredLog_norm β r H K hH hK] at h

/-- The comparison is invariant under choosing any scalar center for H-K. -/
theorem gibbs_centered_norm_bound (β r : ℝ) (H K : Matrix ι ι ℂ)
    (hH : H.IsHermitian) (hK : K.IsHermitian) :
    (Real.cosh (|β| * ‖H-K-(r:ℂ) • 1‖/2))⁻¹ ≤
      affinity (matrixGibbsDensity β H) (matrixGibbsDensity β K) := by
  have h := faithful_affinity_centered_sech_bound (matrixGibbsDensity β H)
    (matrixGibbsDensity β K) (normalizationShift β H K - β*r)
    (matrixGibbsDensity_posDef β H hH) (matrixGibbsDensity_posDef β K hK)
    (matrixGibbsDensity_trace_one β H hH) (matrixGibbsDensity_trace_one β K hK)
  rwa [gibbs_centeredLog_norm β r H K hH hK] at h

theorem gibbs_difference_norm_bound (β : ℝ) (H K : Matrix ι ι ℂ)
    (hH : H.IsHermitian) (hK : K.IsHermitian) :
    (Real.cosh (|β| * ‖H-K‖/2))⁻¹ ≤
      affinity (matrixGibbsDensity β H) (matrixGibbsDensity β K) := by
  simpa only [Complex.ofReal_zero,zero_smul,sub_zero] using
    gibbs_centered_norm_bound β 0 H K hH hK

end
end CenteredAffinity
