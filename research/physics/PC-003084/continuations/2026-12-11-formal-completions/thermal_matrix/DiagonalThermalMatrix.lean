import TraceBound
import Mathlib.Analysis.Matrix.Spectrum
import Mathlib.Analysis.Normed.Algebra.MatrixExponential
import Mathlib.Analysis.SpecialFunctions.Exponential

/-! Concrete matrix identities behind the finite thermal spectral weights. -/

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace ThermalMatrix
noncomputable section
open PC3084.TraceBound

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

def realDiagonal (r : ι → ℝ) : Matrix ι ι ℂ := Matrix.diagonal (fun i ↦ (r i : ℂ))

def diagonalHalf (p : ι → ℝ) : Matrix ι ι ℂ := realDiagonal (fun i ↦ Real.sqrt (p i))

def regularizedTrace (K D : Matrix ι ι ℂ) : ℝ := (K * Dᴴ * K * D).trace.re

def symmetricResponse (K D : Matrix ι ι ℂ) : ℝ := (hsSq (K * D) + hsSq (D * K)) / 2

def commutator (H D : Matrix ι ι ℂ) : Matrix ι ι ℂ := H * D - D * H

def commutatorMoment (K H D : Matrix ι ι ℂ) : ℝ := symmetricResponse K (commutator H D)

def intensity (D : Matrix ι ι ℂ) (ij : ι × ι) : ℝ := ‖D ij.1 ij.2‖ ^ 2

omit [Fintype ι] [DecidableEq ι] in
lemma intensity_nonneg (D : Matrix ι ι ℂ) (ij : ι × ι) : 0 ≤ intensity D ij :=
  sq_nonneg _

lemma scalar_weighted_conj_mul (r s : ℝ) (z : ℂ) :
    ((r : ℂ) * star z * (s : ℂ) * z).re = r * s * ‖z‖ ^ 2 := by
  have h : (r : ℂ) * star z * (s : ℂ) * z = ((r * s : ℝ) : ℂ) * (star z * z) := by
    push_cast
    ring
  rw [h, Complex.mul_re]
  simp only [Complex.ofReal_re, Complex.ofReal_im, zero_mul, sub_zero]
  congr 1
  simpa only [Complex.ofReal_re, Complex.normSq_eq_norm_sq, Complex.star_def] using
    congrArg Complex.re (Complex.normSq_eq_conj_mul_self (z := z)).symm

theorem regularized_realDiagonal (r : ι → ℝ) (D : Matrix ι ι ℂ) :
    regularizedTrace (realDiagonal r) D =
      ∑ ij : ι × ι, r ij.1 * r ij.2 * intensity D ij := by
  unfold regularizedTrace
  simp only [Matrix.trace, Matrix.diag]
  have he (i : ι) : ((realDiagonal r * Dᴴ * realDiagonal r) * D) i i =
      ∑ j, ((r i : ℂ) * star (D j i) * (r j : ℂ)) * D j i := by
    rw [Matrix.mul_apply]
    simp only [realDiagonal, Matrix.mul_diagonal, Matrix.diagonal_mul,
      Matrix.conjTranspose_apply]
  change Complex.reCLM (∑ i, ((realDiagonal r * Dᴴ * realDiagonal r) * D) i i) = _
  simp only [he, map_sum]
  rw [Fintype.sum_prod_type, Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro j _
  apply Finset.sum_congr rfl
  intro i _
  change ((r i : ℂ) * star (D j i) * (r j : ℂ) * D j i).re = _
  simpa only [intensity, mul_comm (r j) (r i)] using scalar_weighted_conj_mul (r i) (r j) (D j i)

theorem hsSq_realDiagonal_mul (r : ι → ℝ) (D : Matrix ι ι ℂ) :
    hsSq (realDiagonal r * D) = ∑ ij : ι × ι, r ij.1 ^ 2 * intensity D ij := by
  rw [hsSq_eq_sum, Fintype.sum_prod_type, Finset.sum_comm]
  simp only [realDiagonal, Matrix.diagonal_mul, intensity, norm_mul, mul_pow,
    Complex.norm_real, Real.norm_eq_abs, sq_abs]

theorem hsSq_mul_realDiagonal (r : ι → ℝ) (D : Matrix ι ι ℂ) :
    hsSq (D * realDiagonal r) = ∑ ij : ι × ι, r ij.2 ^ 2 * intensity D ij := by
  rw [hsSq_eq_sum, Fintype.sum_prod_type, Finset.sum_comm]
  simp only [realDiagonal, Matrix.mul_diagonal, intensity, norm_mul, mul_pow,
    Complex.norm_real, Real.norm_eq_abs, sq_abs]
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  ring

theorem regularized_diagonalHalf (p : ι → ℝ) (D : Matrix ι ι ℂ) :
    regularizedTrace (diagonalHalf p) D =
      ∑ ij : ι × ι, Real.sqrt (p ij.1) * Real.sqrt (p ij.2) * intensity D ij :=
  regularized_realDiagonal _ _

theorem symmetricResponse_diagonalHalf (p : ι → ℝ) (hp : ∀ i, 0 ≤ p i)
    (D : Matrix ι ι ℂ) :
    symmetricResponse (diagonalHalf p) D =
      ∑ ij : ι × ι, ((p ij.1 + p ij.2) / 2) * intensity D ij := by
  unfold symmetricResponse diagonalHalf
  rw [hsSq_realDiagonal_mul, hsSq_mul_realDiagonal]
  simp_rw [Real.sq_sqrt (hp _)]
  rw [← Finset.sum_add_distrib, Finset.sum_div]
  apply Finset.sum_congr rfl
  intro ij _
  ring

theorem commutator_realDiagonal_apply (E : ι → ℝ) (D : Matrix ι ι ℂ) (i j : ι) :
    commutator (realDiagonal E) D i j = ((E i - E j : ℝ) : ℂ) * D i j := by
  simp only [commutator, Matrix.sub_apply, realDiagonal, Matrix.diagonal_mul,
    Matrix.mul_diagonal, Complex.ofReal_sub]
  ring

theorem intensity_diagonal_commutator (E : ι → ℝ) (D : Matrix ι ι ℂ) (ij : ι × ι) :
    intensity (commutator (realDiagonal E) D) ij =
      (E ij.1 - E ij.2) ^ 2 * intensity D ij := by
  simp only [intensity, commutator_realDiagonal_apply, norm_mul, mul_pow,
    Complex.norm_real, Real.norm_eq_abs, sq_abs]

theorem commutatorMoment_diagonal (p E : ι → ℝ) (hp : ∀ i, 0 ≤ p i)
    (D : Matrix ι ι ℂ) :
    commutatorMoment (diagonalHalf p) (realDiagonal E) D =
      ∑ ij : ι × ι, (((p ij.1 + p ij.2) / 2) * intensity D ij) *
        (E ij.1 - E ij.2) ^ 2 := by
  unfold commutatorMoment
  rw [symmetricResponse_diagonalHalf p hp]
  apply Finset.sum_congr rfl
  intro ij _
  rw [intensity_diagonal_commutator]
  ring

omit [Fintype ι] in
theorem realDiagonal_posSemidef (p : ι → ℝ) (hp : ∀ i, 0 ≤ p i) :
    (realDiagonal p).PosSemidef := by
  apply Matrix.PosSemidef.diagonal
  intro i
  change (0 : ℂ) ≤ (p i : ℂ)
  exact_mod_cast hp i

theorem diagonalHalf_mul_self (p : ι → ℝ) (hp : ∀ i, 0 ≤ p i) :
    diagonalHalf p * diagonalHalf p = realDiagonal p := by
  unfold diagonalHalf realDiagonal
  rw [Matrix.diagonal_mul_diagonal]
  congr 1
  funext i
  exact_mod_cast Real.mul_self_sqrt (hp i)

theorem sqrt_realDiagonal (p : ι → ℝ) (hp : ∀ i, 0 ≤ p i) :
    CFC.sqrt (realDiagonal p) = diagonalHalf p :=
  CFC.sqrt_unique (diagonalHalf_mul_self p hp)
    (realDiagonal_posSemidef (fun i ↦ Real.sqrt (p i))
      (fun i ↦ Real.sqrt_nonneg (p i))).nonneg

theorem trace_realDiagonal (p : ι → ℝ) :
    (realDiagonal p).trace = ((∑ i, p i : ℝ) : ℂ) := by
  simp [realDiagonal, Matrix.trace_diagonal]

theorem exp_realDiagonal (E : ι → ℝ) :
    NormedSpace.exp (realDiagonal E) = realDiagonal (fun i ↦ Real.exp (E i)) := by
  unfold realDiagonal
  rw [Matrix.exp_diagonal]
  congr 1
  funext i
  rw [Pi.coe_exp, ← Complex.exp_eq_exp_ℂ, ← Complex.ofReal_exp]

omit [Fintype ι] in
theorem realDiagonal_real_smul (r : ℝ) (E : ι → ℝ) :
    (r : ℂ) • realDiagonal E = realDiagonal (fun i ↦ r * E i) := by
  unfold realDiagonal
  rw [← Matrix.diagonal_smul]
  congr 1
  funext i
  simp

end
end ThermalMatrix
