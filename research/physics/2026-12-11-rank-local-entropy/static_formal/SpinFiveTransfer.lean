import LocalSharpGap
import Mathlib.Analysis.Normed.Algebra.MatrixExponential

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.LocalStatic
noncomputable section

abbrev SixMatrix := Matrix (Fin 6) (Fin 6) ℂ

def krawtchouk : SixMatrix := !![
  1, 1, 1, 1, 1, 1;
  5, 3, 1, -1, -3, -5;
  10, 2, -2, -2, 2, 10;
  10, -2, -2, 2, 2, -10;
  5, -3, 1, 1, -3, 5;
  1, -1, 1, -1, 1, -1]

def integerChain : SixMatrix := !![
  0, 1, 0, 0, 0, 0;
  5, 0, 2, 0, 0, 0;
  0, 4, 0, 3, 0, 0;
  0, 0, 3, 0, 4, 0;
  0, 0, 0, 2, 0, 5;
  0, 0, 0, 0, 1, 0]

lemma krawtchouk_square : krawtchouk * krawtchouk = (32 : ℂ) • 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [krawtchouk, Matrix.mul_apply, Fin.sum_univ_succ]

def krawtchoukUnit : SixMatrixˣ where
  val := krawtchouk
  inv := (1/32 : ℂ) • krawtchouk
  val_inv := by rw [mul_smul_comm, krawtchouk_square, smul_smul]; norm_num
  inv_val := by rw [smul_mul_assoc, krawtchouk_square, smul_smul]; norm_num

lemma integerChain_diagonalization (z : ℂ) :
    z • integerChain = (krawtchoukUnit : SixMatrix) *
      Matrix.diagonal ![5*z,3*z,z,-z,-3*z,-5*z] * (↑krawtchoukUnit⁻¹ : SixMatrix) := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [integerChain, krawtchoukUnit, krawtchouk, Matrix.mul_apply,
      Fin.sum_univ_succ, Matrix.diagonal_apply, Matrix.vecMul, dotProduct] <;> ring

lemma exp_pi_half : Complex.exp (((Real.pi/2 : ℝ) : ℂ) * Complex.I) = Complex.I := by
  rw [Complex.exp_mul_I]
  simp

lemma exp_pi_half_multiple (m : ℤ) :
    Complex.exp ((m : ℂ) * (((Real.pi/2 : ℝ) : ℂ) * Complex.I)) = Complex.I ^ m := by
  rw [Complex.exp_int_mul, exp_pi_half]

/-- Exact opposite-endpoint row of the literal six-dimensional spin-5/2 chain. -/
theorem integerChain_perfect_transfer (j : Fin 6) :
    NormedSpace.exp ((((Real.pi/2 : ℝ) : ℂ) * Complex.I) • integerChain) 0 j =
      if j = 5 then Complex.I else 0 := by
  rw [integerChain_diagonalization, Matrix.exp_units_conj, Matrix.exp_diagonal]
  have h1 := exp_pi_half
  have h3 := Complex.exp_nat_mul ((((Real.pi/2 : ℝ) : ℂ) * Complex.I)) 3
  have h5 := Complex.exp_nat_mul ((((Real.pi/2 : ℝ) : ℂ) * Complex.I)) 5
  norm_num [exp_pi_half, pow_succ, Complex.I_mul_I] at h1 h3 h5
  fin_cases j <;>
    norm_num [krawtchoukUnit, krawtchouk, Matrix.mul_apply, Fin.sum_univ_succ,
      Pi.coe_exp, ← Complex.exp_eq_exp_ℂ, h1, h3, h5, Complex.exp_neg,
      Matrix.vecMul, dotProduct] <;> ring

end
end PC3084.LocalStatic
