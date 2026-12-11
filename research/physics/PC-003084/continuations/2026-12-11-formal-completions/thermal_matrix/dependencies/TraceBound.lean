import Mathlib.Analysis.CStarAlgebra.Matrix
import Mathlib.Analysis.Matrix.Order
import Mathlib.LinearAlgebra.Matrix.PosDef
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity

/-!
An arbitrary-state bound for the half-density regularized matrix trace.
All matrix norms in this file are Euclidean operator norms.
-/

open Matrix
open scoped BigOperators ComplexOrder MatrixOrder Matrix.Norms.L2Operator

namespace PC3084.TraceBound

noncomputable section

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

def hsSq (A : Matrix ι ι ℂ) : ℝ := (Aᴴ * A).trace.re

omit [DecidableEq ι] in
lemma hsSq_nonneg (A : Matrix ι ι ℂ) : 0 ≤ hsSq A := by
  exact (RCLike.nonneg_iff.mp (Matrix.posSemidef_conjTranspose_mul_self A).trace_nonneg).1

omit [DecidableEq ι] in
lemma hsSq_eq_sum (A : Matrix ι ι ℂ) :
    hsSq A = ∑ j, ∑ i, ‖A i j‖ ^ 2 := by
  simp only [hsSq, Matrix.trace, Matrix.diag, Matrix.mul_apply,
    Matrix.conjTranspose_apply]
  change Complex.reCLM (∑ i, ∑ j, star (A j i) * A j i) = _
  simp only [map_sum]
  apply Finset.sum_congr rfl
  intro j hj
  apply Finset.sum_congr rfl
  intro i hi
  change (star (A i j) * A i j).re = ‖A i j‖ ^ 2
  simpa only [Complex.ofReal_re, Complex.normSq_eq_norm_sq, Complex.star_def] using
    congrArg Complex.re (Complex.normSq_eq_conj_mul_self (z := A i j)).symm

omit [DecidableEq ι] in
lemma hsSq_conjTranspose (A : Matrix ι ι ℂ) : hsSq Aᴴ = hsSq A := by
  simp only [hsSq, Matrix.conjTranspose_conjTranspose]
  rw [Matrix.trace_mul_comm]

lemma hsSq_mul_le (A B : Matrix ι ι ℂ) :
    hsSq (A * B) ≤ ‖A‖ ^ 2 * hsSq B := by
  rw [hsSq_eq_sum, hsSq_eq_sum, Finset.mul_sum]
  apply Finset.sum_le_sum
  intro j hj
  let x : EuclideanSpace ℂ ι := (EuclideanSpace.equiv ι ℂ).symm (fun i => B i j)
  have hop := Matrix.l2_opNorm_mulVec A x
  have hsq := sq_le_sq₀ (norm_nonneg _) (mul_nonneg (norm_nonneg A) (norm_nonneg x)) |>.2 hop
  rw [mul_pow, EuclideanSpace.norm_sq_eq, EuclideanSpace.norm_sq_eq] at hsq
  exact hsq

lemma hsSq_mul_right_le (A B : Matrix ι ι ℂ) :
    hsSq (A * B) ≤ ‖B‖ ^ 2 * hsSq A := by
  rw [← hsSq_conjTranspose (A * B), Matrix.conjTranspose_mul]
  calc
    hsSq (Bᴴ * Aᴴ) ≤ ‖Bᴴ‖ ^ 2 * hsSq Aᴴ := hsSq_mul_le _ _
    _ = ‖B‖ ^ 2 * hsSq A := by rw [Matrix.l2_opNorm_conjTranspose, hsSq_conjTranspose]

omit [DecidableEq ι] in
lemma re_trace_inner_le (A B : Matrix ι ι ℂ) :
    2 * (Aᴴ * B).trace.re ≤ hsSq A + hsSq B := by
  have hsym : (Bᴴ * A).trace.re = (Aᴴ * B).trace.re := by
    have heq : (Bᴴ * A).trace = star (Aᴴ * B).trace := by
      rw [← Matrix.trace_conjTranspose, Matrix.conjTranspose_mul,
        Matrix.conjTranspose_conjTranspose]
    rw [heq]
    rfl
  have h := hsSq_nonneg (A - B)
  simp only [hsSq, Matrix.conjTranspose_sub, sub_mul, mul_sub,
    Matrix.trace_sub, Complex.sub_re] at h
  rw [hsym] at h
  change 2 * (Aᴴ * B).trace.re ≤ (Aᴴ * A).trace.re + (Bᴴ * B).trace.re
  linarith

/-- No positivity or Gibbs assumption is needed for this upper bound: a Hermitian
half-density factor is sufficient. The Euclidean operator norm is dimension-free. -/
theorem regularized_trace_le (K D : Matrix ι ι ℂ) (hK : K.IsHermitian) :
    (K * Dᴴ * K * D).trace.re ≤ ‖D‖ ^ 2 * (K * K).trace.re := by
  have h := re_trace_inner_le (D * K) (K * D)
  simp only [Matrix.conjTranspose_mul, hK.eq, mul_assoc] at h
  have hleft := hsSq_mul_le D K
  have hright := hsSq_mul_right_le K D
  have hnorm : hsSq K = (K * K).trace.re := by simp only [hsSq, hK.eq]
  rw [hnorm] at hleft hright
  have ht : (K * Dᴴ * K * D).trace.re = (K * (Dᴴ * (K * D))).trace.re := by
    simp only [mul_assoc]
  rw [ht]
  linarith

/-- For `K = sqrt ρ`, the hypothesis is precisely `Tr ρ = 1`. This theorem
also covers singular density matrices and factors with negative eigenvalues. -/
theorem normalized_regularized_trace_le (K D : Matrix ι ι ℂ)
    (hK : K.IsHermitian) (htrace : (K * K).trace.re = 1) :
    (K * Dᴴ * K * D).trace.re ≤ ‖D‖ ^ 2 := by
  simpa only [htrace, mul_one] using regularized_trace_le K D hK

/-- The literal half-density expression for every positive semidefinite density
matrix, including rank-deficient states. No Gaussian or thermal assumption appears. -/
theorem density_regularized_trace_le (ρ D : Matrix ι ι ℂ)
    (hρ : ρ.PosSemidef) (htrace : ρ.trace.re = 1) :
    (CFC.sqrt ρ * Dᴴ * CFC.sqrt ρ * D).trace.re ≤ ‖D‖ ^ 2 := by
  apply normalized_regularized_trace_le
  · exact (CFC.sqrt_nonneg ρ).posSemidef.isHermitian
  · rw [CFC.sqrt_mul_sqrt_self ρ hρ.nonneg]
    exact htrace

end
end PC3084.TraceBound
