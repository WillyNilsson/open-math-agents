import SpinTransfer
import Mathlib.Analysis.Normed.Algebra.MatrixExponential
import Mathlib.Analysis.Matrix.Normed
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Exponential
import Mathlib.Tactic.FunProp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp

/-!+# Exact matrix-exponential corner amplitude on the qubit hypercube

The operator is the actual Kronecker sum of Pauli-X matrices. Its exponential
is proved to be the tensor power of the one-qubit exponential. No propagator
or endpoint-amplitude identity is assumed.
-/

open Matrix Kronecker
open scoped Matrix.Norms.Operator

namespace PC3084.OneParticleTransfer

noncomputable section

open PC3084.SpinTransfer

section TensorExponential

variable {α β : Type*} [Fintype α] [DecidableEq α] [Fintype β] [DecidableEq β]

def tensorRightHom : Matrix α α ℂ →+* Matrix (α × β) (α × β) ℂ where
  toFun A := A ⊗ₖ (1 : Matrix β β ℂ)
  map_one' := Matrix.one_kronecker_one
  map_mul' A B := by rw [← Matrix.mul_kronecker_mul, mul_one]
  map_zero' := Matrix.zero_kronecker _
  map_add' A B := Matrix.add_kronecker A B _

def tensorLeftHom : Matrix β β ℂ →+* Matrix (α × β) (α × β) ℂ where
  toFun B := (1 : Matrix α α ℂ) ⊗ₖ B
  map_one' := Matrix.one_kronecker_one
  map_mul' A B := by rw [← Matrix.mul_kronecker_mul, mul_one]
  map_zero' := Matrix.kronecker_zero _
  map_add' A B := Matrix.kronecker_add _ A B

lemma tensorRightHom_continuous : Continuous (tensorRightHom (α := α) (β := β)) := by
  change Continuous (fun A : Matrix α α ℂ => fun (i j : α × β) => A i.1 j.1 *
    (1 : Matrix β β ℂ) i.2 j.2)
  fun_prop

lemma tensorLeftHom_continuous : Continuous (tensorLeftHom (α := α) (β := β)) := by
  change Continuous (fun B : Matrix β β ℂ => fun (i j : α × β) =>
    (1 : Matrix α α ℂ) i.1 j.1 * B i.2 j.2)
  fun_prop

theorem exp_kronecker_one (A : Matrix α α ℂ) :
    NormedSpace.exp (A ⊗ₖ (1 : Matrix β β ℂ)) =
      NormedSpace.exp A ⊗ₖ (1 : Matrix β β ℂ) := by
  exact (NormedSpace.map_exp (tensorRightHom (α := α) (β := β))
    tensorRightHom_continuous A).symm

theorem exp_one_kronecker (B : Matrix β β ℂ) :
    NormedSpace.exp ((1 : Matrix α α ℂ) ⊗ₖ B) =
      (1 : Matrix α α ℂ) ⊗ₖ NormedSpace.exp B := by
  exact (NormedSpace.map_exp (tensorLeftHom (α := α) (β := β))
    tensorLeftHom_continuous B).symm

theorem tensor_factors_commute (A : Matrix α α ℂ) (B : Matrix β β ℂ) :
    Commute (A ⊗ₖ (1 : Matrix β β ℂ)) ((1 : Matrix α α ℂ) ⊗ₖ B) := by
  change (A ⊗ₖ 1) * (1 ⊗ₖ B) = (1 ⊗ₖ B) * (A ⊗ₖ 1)
  rw [← Matrix.mul_kronecker_mul, ← Matrix.mul_kronecker_mul]
  simp

theorem exp_kronecker_sum (A : Matrix α α ℂ) (B : Matrix β β ℂ) :
    NormedSpace.exp (A ⊗ₖ (1 : Matrix β β ℂ) + (1 : Matrix α α ℂ) ⊗ₖ B) =
      NormedSpace.exp A ⊗ₖ NormedSpace.exp B := by
  rw [Matrix.exp_add_of_commute _ _ (tensor_factors_commute A B),
    exp_kronecker_one, exp_one_kronecker, ← Matrix.mul_kronecker_mul]
  simp

end TensorExponential

def hadamardUnit : OneQubitˣ where
  val := !![1, 1; 1, -1]
  inv := (1 / 2 : ℂ) • !![1, 1; 1, -1]
  val_inv := by
    ext i j
    fin_cases i <;> fin_cases j <;>
      norm_num [Matrix.mul_apply, Fin.sum_univ_two]
  inv_val := by
    ext i j
    fin_cases i <;> fin_cases j <;>
      norm_num [Matrix.mul_apply, Fin.sum_univ_two]

lemma pauliX_diagonalization (z : ℂ) :
    z • pauliX = (hadamardUnit : OneQubit) * Matrix.diagonal ![z, -z] *
      (↑hadamardUnit⁻¹ : OneQubit) := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [hadamardUnit, pauliX, Matrix.mul_apply, Matrix.vecMul, dotProduct, Fin.sum_univ_two] <;> ring

theorem exp_pauliX_corner (z : ℂ) :
    NormedSpace.exp (z • pauliX) 0 1 =
      (Complex.exp z - Complex.exp (-z)) / 2 := by
  rw [pauliX_diagonalization, Matrix.exp_units_conj, Matrix.exp_diagonal]
  simp [hadamardUnit, Matrix.mul_apply, Matrix.vecMul, dotProduct, Fin.sum_univ_two, Pi.coe_exp,
    ← Complex.exp_eq_exp_ℂ]
  ring

theorem exp_pauliX_rotation_corner (θ : ℝ) :
    NormedSpace.exp ((-(θ : ℂ) * Complex.I) • pauliX) 0 1 =
      -Complex.I * (Real.sin θ : ℂ) := by
  rw [exp_pauliX_corner]
  rw [show - (-(θ : ℂ) * Complex.I) = (θ : ℂ) * Complex.I by ring]
  rw [Complex.exp_mul_I, Complex.exp_mul_I, Complex.cos_neg, Complex.sin_neg]
  rw [← Complex.ofReal_cos, ← Complex.ofReal_sin]
  ring

def sumCopies : (n : ℕ) → OneQubit → Op n
  | 0, _ => 0
  | n + 1, A => sumCopies n A ⊗ₖ (1 : OneQubit) + (1 : Op n) ⊗ₖ A

def tensorPower : (n : ℕ) → OneQubit → Op n
  | 0, _ => 1
  | n + 1, U => tensorPower n U ⊗ₖ U

def zeroVertex : (n : ℕ) → Qubits n
  | 0 => PUnit.unit
  | n + 1 => (zeroVertex n, 0)

def oneVertex : (n : ℕ) → Qubits n
  | 0 => PUnit.unit
  | n + 1 => (oneVertex n, 1)

theorem exp_sumCopies (n : ℕ) (A : OneQubit) :
    NormedSpace.exp (sumCopies n A) = tensorPower n (NormedSpace.exp A) := by
  induction n with
  | zero => simp [sumCopies, tensorPower]
  | succ n ih =>
      change NormedSpace.exp (sumCopies n A ⊗ₖ (1 : OneQubit) + (1 : Op n) ⊗ₖ A) = _
      rw [exp_kronecker_sum, ih]
      rfl

theorem tensorPower_corner (n : ℕ) (U : OneQubit) :
    tensorPower n U (zeroVertex n) (oneVertex n) = U 0 1 ^ n := by
  induction n with
  | zero => simp [tensorPower]
  | succ n ih =>
      simpa only [tensorPower, zeroVertex, oneVertex, Matrix.kronecker_apply,
        pow_succ] using congrArg (fun z : ℂ => z * U 0 1) ih

theorem sumCopies_smul (n : ℕ) (z : ℂ) (A : OneQubit) :
    sumCopies n (z • A) = z • sumCopies n A := by
  induction n with
  | zero => simp [sumCopies]
  | succ n ih =>
      simp only [sumCopies, ih, Matrix.smul_kronecker, Matrix.kronecker_smul, smul_add]

/-- Exact opposite-corner amplitude for the actual hypercube Hamiltonian. -/
theorem hypercube_rotation_corner (n : ℕ) (θ : ℝ) :
    NormedSpace.exp ((-(θ : ℂ) * Complex.I) • sumCopies n pauliX)
      (zeroVertex n) (oneVertex n) =
      (-Complex.I) ^ n * (Real.sin θ : ℂ) ^ n := by
  rw [← sumCopies_smul, exp_sumCopies, tensorPower_corner, exp_pauliX_rotation_corner,
    mul_pow]

/-- The physical scale θ = gt/n in the exact hypercube amplitude. -/
theorem scaled_hypercube_transfer (n : ℕ) (g t : ℝ) :
    NormedSpace.exp ((-(((g * t / (n : ℝ)) : ℝ) : ℂ) * Complex.I) • sumCopies n pauliX)
      (zeroVertex n) (oneVertex n) =
      (-Complex.I) ^ n * (Real.sin (g * t / (n : ℝ)) : ℂ) ^ n :=
  hypercube_rotation_corner n (g * t / (n : ℝ))

theorem sumCopies_isHermitian (n : ℕ) (A : OneQubit) (hA : A.IsHermitian) :
    (sumCopies n A).IsHermitian := by
  induction n with
  | zero => simp [sumCopies, Matrix.IsHermitian]
  | succ n ih =>
      change (sumCopies (n + 1) A).conjTranspose = sumCopies (n + 1) A
      simp only [sumCopies, Matrix.conjTranspose_add, Matrix.conjTranspose_kronecker,
        Matrix.conjTranspose_one, ih.eq, hA.eq]

def hypercubeHamiltonian (n : ℕ) (g : ℝ) : Op n :=
  (((g / (n : ℝ)) : ℝ) : ℂ) • sumCopies n pauliX

theorem hypercubeHamiltonian_isHermitian (n : ℕ) (g : ℝ) :
    (hypercubeHamiltonian n g).IsHermitian := by
  exact (sumCopies_isHermitian n pauliX pauliX_star).smul
    (by simp [isSelfAdjoint_iff])

/-- Exact Schrödinger propagator for the explicitly defined Hermitian
hypercube Hamiltonian with one-qubit coupling g/n. -/
theorem hypercube_evolution_corner (n : ℕ) (g t : ℝ) :
    NormedSpace.exp ((-(t : ℂ) * Complex.I) • hypercubeHamiltonian n g)
      (zeroVertex n) (oneVertex n) =
      (-Complex.I) ^ n * (Real.sin (g * t / (n : ℝ)) : ℂ) ^ n := by
  unfold hypercubeHamiltonian
  rw [smul_smul]
  have hscalar : (-(t : ℂ) * Complex.I) * (((g / (n : ℝ)) : ℝ) : ℂ) =
      -(((g * t / (n : ℝ)) : ℝ) : ℂ) * Complex.I := by
    push_cast
    ring
  rw [hscalar]
  exact hypercube_rotation_corner n (g * t / (n : ℝ))

/-- The exact endpoint transition probability, with no asymptotic approximation. -/
theorem hypercube_transition_probability (n : ℕ) (g t : ℝ) :
    Complex.normSq
      (NormedSpace.exp ((-(t : ℂ) * Complex.I) • hypercubeHamiltonian n g)
        (zeroVertex n) (oneVertex n)) =
      Real.sin (g * t / (n : ℝ)) ^ (2 * n) := by
  rw [hypercube_evolution_corner]
  simp only [Complex.normSq_mul, map_pow, Complex.normSq_neg, Complex.normSq_I,
    one_pow, one_mul, Complex.normSq_ofReal]
  rw [← pow_two, ← pow_mul]

#print axioms tensorRightHom_continuous
#print axioms tensorLeftHom_continuous
#print axioms exp_kronecker_one
#print axioms exp_one_kronecker
#print axioms tensor_factors_commute
#print axioms exp_kronecker_sum
#print axioms pauliX_diagonalization
#print axioms exp_pauliX_corner
#print axioms exp_pauliX_rotation_corner
#print axioms exp_sumCopies
#print axioms tensorPower_corner
#print axioms sumCopies_smul
#print axioms hypercube_rotation_corner
#print axioms scaled_hypercube_transfer
#print axioms sumCopies_isHermitian
#print axioms hypercubeHamiltonian_isHermitian
#print axioms hypercube_evolution_corner
#print axioms hypercube_transition_probability

end
end PC3084.OneParticleTransfer
