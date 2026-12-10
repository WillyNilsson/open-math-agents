import JordanWigner
import DynamicsBridge
import Mathlib.Analysis.SpecialFunctions.Exponential
import Mathlib.Analysis.Complex.Trigonometric

/-!
# Exact transfer amplitude for a product of Pauli-X evolutions

This module derives the single-qubit exponential by explicit diagonalization,
then exponentiates a sum of commuting single-site generators in the concrete
computational product basis. No transfer-amplitude identity is assumed.
-/

open scoped BigOperators Matrix
open NormedSpace PC3084.QubitTensor

namespace PC3084.PerfectTransfer

noncomputable section

private def hadamard : Local := !![1, 1; 1, -1]

private def hadamardUnit : Localˣ where
  val := hadamard
  inv := (1 / 2 : ℂ) • hadamard
  val_inv := by
    ext i j
    fin_cases i <;> fin_cases j <;>
      norm_num [hadamard, Matrix.mul_apply, Fin.sum_univ_two, Matrix.one_apply]
  inv_val := by
    ext i j
    fin_cases i <;> fin_cases j <;>
      norm_num [hadamard, Matrix.mul_apply, Fin.sum_univ_two, Matrix.one_apply]

private theorem pauliX_diagonalize (z : ℂ) :
    z • JordanWigner.X = (hadamardUnit : Local) *
      Matrix.diagonal ![z, -z] * (↑hadamardUnit⁻¹ : Local) := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [hadamardUnit, hadamard, JordanWigner.X, Matrix.mul_apply,
      Fin.sum_univ_two, Matrix.vecMul_diagonal] <;> ring

/-- The Pauli-X exponential, derived by explicit two-dimensional diagonalization. -/
theorem exp_pauliX (z : ℂ) :
    exp (z • JordanWigner.X) =
      !![(Complex.exp z + Complex.exp (-z)) / 2, (Complex.exp z - Complex.exp (-z)) / 2;
         (Complex.exp z - Complex.exp (-z)) / 2, (Complex.exp z + Complex.exp (-z)) / 2] := by
  rw [pauliX_diagonalize, Matrix.exp_units_conj, Matrix.exp_diagonal]
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [hadamardUnit, hadamard, Matrix.mul_apply, Fin.sum_univ_two,
      Matrix.vecMul_diagonal, Pi.exp_def, ← Complex.exp_eq_exp_ℂ] <;> ring

/-- Unitary Pauli-X exponential at a real angle, in trigonometric form. -/
theorem exp_neg_I_pauliX (θ : ℝ) :
    exp ((-((θ : ℂ) * Complex.I)) • JordanWigner.X) =
      !![(Real.cos θ : ℂ), -Complex.I * (Real.sin θ : ℂ);
         -Complex.I * (Real.sin θ : ℂ), (Real.cos θ : ℂ)] := by
  rw [exp_pauliX]
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [← neg_mul, Complex.exp_mul_I, Complex.cos_neg, Complex.sin_neg,
      ← Complex.ofReal_cos, ← Complex.ofReal_sin] <;> ring

section TensorEvolution

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

open scoped Matrix.Norms.Operator

/-- The concrete single-site embedding is a unital ring homomorphism. -/
def onSiteHom (i : ι) : Local →+* Operator ι where
  toFun := onSite i
  map_one' := onSite_one i
  map_mul' A B := (onSite_mul i A B).symm
  map_zero' := onSite_zero i
  map_add' A B := onSite_add i A B

theorem continuous_onSite (i : ι) : Continuous (onSite i) := by
  apply continuous_matrix
  intro x y
  by_cases h : ∀ j, j ≠ i → x j = y j
  · simp only [onSite_apply, ite_eq_left h]
    exact continuous_apply_apply (x i) (y i)
  · simp only [onSite_apply, ite_eq_right h]
    exact continuous_const

/-- Exponentiation commutes with the concrete single-site embedding. -/
theorem exp_onSite (i : ι) (A : Local) : exp (onSite i A) = onSite i (exp A) := by
  exact (map_exp (onSiteHom i) (continuous_onSite i) A).symm

/-- A finite sum of independent single-site generators exponentiates factorwise. -/
theorem exp_sum_onSite_finset (s : Finset ι) (A : ι → Local) :
    exp (∑ i ∈ s, onSite i (A i)) =
      tensor (fun i => if i ∈ s then exp (A i) else 1) := by
  induction s using Finset.induction_on with
  | empty => simp
  | @insert j s hj ih =>
    have hcomm : Commute (onSite j (A j)) (∑ i ∈ s, onSite i (A i)) := by
      apply Commute.sum_right
      intro k hk
      apply onSite_commute_of_ne
      intro hjk
      subst k
      exact hj hk
    rw [Finset.sum_insert hj, Matrix.exp_add_of_commute _ _ hcomm, exp_onSite,
      ih, onSite_mul_tensor]
    congr 1
    funext k
    by_cases hkj : k = j
    · subst k
      simp [hj]
    · simp [hkj]

/-- Exact factorization in the computational product basis, for arbitrary local generators. -/
theorem exp_sum_onSite (A : ι → Local) :
    exp (∑ i, onSite i (A i)) = tensor (fun i => exp (A i)) := by
  simpa only [Finset.mem_univ, ite_true] using exp_sum_onSite_finset Finset.univ A

/-- The unscaled hypercube adjacency operator: a Pauli X on each tensor factor. -/
def hypercube (ι : Type*) [Fintype ι] [DecidableEq ι] : Operator ι :=
  ∑ i, onSite i JordanWigner.X

/-- Complete transfer amplitude between antipodal computational states of the hypercube. -/
theorem hypercube_endpoint_amplitude (θ : ℝ) :
    exp ((-((θ : ℂ) * Complex.I)) • hypercube ι)
        (fun _ => 0) (fun _ => 1) =
      (-Complex.I) ^ Fintype.card ι * (Real.sin θ : ℂ) ^ Fintype.card ι := by
  have hsum : (-((θ : ℂ) * Complex.I)) • hypercube ι =
      ∑ i : ι, onSite i ((-((θ : ℂ) * Complex.I)) • JordanWigner.X) := by
    simp only [hypercube, Finset.smul_sum, onSite_smul]
  rw [hsum, exp_sum_onSite]
  change (∏ _ : ι, exp ((-((θ : ℂ) * Complex.I)) • JordanWigner.X) 0 1) = _
  rw [exp_neg_I_pauliX]
  change (∏ _ : ι, (-Complex.I) * (Real.sin θ : ℂ)) = _
  simp only [Finset.prod_const, Finset.card_univ, mul_pow]

/-- The scaling used by the intended weighted path: angle `4t/n` on each factor. -/
theorem scaled_hypercube_endpoint_amplitude (n : ℕ) (t : ℝ) :
    exp ((-((t : ℂ) * Complex.I)) •
        ((4 / (n : ℂ)) • hypercube (Fin n)))
        (fun _ => 0) (fun _ => 1) =
      (-Complex.I) ^ n * (Real.sin (4 * t / n) : ℂ) ^ n := by
  have hcoeff : (-((t : ℂ) * Complex.I)) * (4 / (n : ℂ)) =
      -(((4 * t / n : ℝ) : ℂ) * Complex.I) := by
    push_cast
    ring
  rw [smul_smul, hcoeff]
  simpa only [Fintype.card_fin] using hypercube_endpoint_amplitude (ι := Fin n) (4 * t / n)

end TensorEvolution

section RectangularIntertwining

variable {m n : Type*} [Fintype m] [DecidableEq m] [Fintype n] [DecidableEq n]

open scoped Matrix.Norms.Operator

/-- A rectangular generator intertwiner also intertwines every power. -/
theorem pow_intertwining (A : Matrix m m ℂ) (B : Matrix n n ℂ)
    (R : Matrix m n ℂ) (h : A * R = R * B) (k : ℕ) :
    A ^ k * R = R * B ^ k := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [pow_succ', pow_succ', Matrix.mul_assoc, ih, ← Matrix.mul_assoc, h,
      Matrix.mul_assoc]

/-- Rectangular intertwiners are preserved by the norm-convergent exponential series. -/
theorem exp_intertwining (A : Matrix m m ℂ) (B : Matrix n n ℂ)
    (R : Matrix m n ℂ) (h : A * R = R * B) :
    exp A * R = R * exp B := by
  have hA := (exp_series_hasSum_exp' (𝕂 := ℂ) A).map
    (Matrix.addMonoidHomMulRight R) (continuous_id.matrix_mul continuous_const)
  have hB := (exp_series_hasSum_exp' (𝕂 := ℂ) B).map
    (Matrix.addMonoidHomMulLeft R) (continuous_const.matrix_mul continuous_id)
  apply hA.unique
  convert hB using 1
  · ext k
    simp only [Function.comp_apply, Matrix.addMonoidHomMulRight_apply,
      Matrix.addMonoidHomMulLeft_apply, Matrix.smul_mul, Matrix.mul_smul,
      pow_intertwining A B R h]
  · rfl

/-- Arbitrary complex times preserve a rectangular generator intertwiner. -/
theorem exp_smul_intertwining (A : Matrix m m ℂ) (B : Matrix n n ℂ)
    (R : Matrix m n ℂ) (h : A * R = R * B) (z : ℂ) :
    exp (z • A) * R = R * exp (z • B) := by
  apply exp_intertwining
  rw [Matrix.smul_mul, Matrix.mul_smul, h]

/-- Extraction of one endpoint amplitude requires only endpoint rows/columns
of the compression map, not an orthonormal-basis assertion. -/
theorem endpoint_amplitude_of_intertwining
    (A : Matrix m m ℂ) (B : Matrix n n ℂ) (R : Matrix m n ℂ)
    (h : A * R = R * B) (x y : m) (a b : n)
    (hrow : ∀ j, R x j = if j = a then 1 else 0)
    (hcol : ∀ i, R i b = if i = y then 1 else 0)
    (z : ℂ) :
    exp (z • A) x y = exp (z • B) a b := by
  have he := congrArg (fun M : Matrix m n ℂ => M x b)
    (exp_smul_intertwining A B R h z)
  simpa [Matrix.mul_apply, hrow, hcol] using he

end RectangularIntertwining

section CompressedHypercube

variable {κ : Type*} [Fintype κ] [DecidableEq κ]

/-- The product-state amplitude descends along any exact rectangular compression,
including a larger global coefficient matrix with spectator columns. -/
theorem endpoint_amplitude_from_scaled_hypercube
    (n : ℕ) (K : Matrix κ κ ℂ) (R : Matrix (Configuration (Fin n)) κ ℂ)
    (h : ((4 / (n : ℂ)) • hypercube (Fin n)) * R = R * K)
    (a b : κ)
    (hrow : ∀ j, R (fun _ => 0) j = if j = a then 1 else 0)
    (hcol : ∀ x, R x b = if x = (fun _ => 1) then 1 else 0)
    (t : ℝ) :
    exp ((-((t : ℂ) * Complex.I)) • K) a b =
      (-Complex.I) ^ n * (Real.sin (4 * t / n) : ℂ) ^ n := by
  rw [← endpoint_amplitude_of_intertwining
    ((4 / (n : ℂ)) • hypercube (Fin n)) K R h
    (fun _ => 0) (fun _ => 1) a b hrow hcol (-((t : ℂ) * Complex.I))]
  exact scaled_hypercube_endpoint_amplitude n t

/-- Unscaled compression interface for the square-root-weighted path matrix.
The physical `4/n` prefactor is applied only after compression. -/
theorem compressed_hypercube_endpoint_amplitude
    (n : ℕ) (K : Matrix κ κ ℂ) (R : Matrix (Configuration (Fin n)) κ ℂ)
    (h : hypercube (Fin n) * R = R * K)
    (a b : κ)
    (hrow : ∀ j, R (fun _ => 0) j = if j = a then 1 else 0)
    (hcol : ∀ x, R x b = if x = (fun _ => 1) then 1 else 0)
    (t : ℝ) :
    exp ((-((t : ℂ) * Complex.I)) • ((4 / (n : ℂ)) • K)) a b =
      (-Complex.I) ^ n * (Real.sin (4 * t / n) : ℂ) ^ n := by
  apply endpoint_amplitude_from_scaled_hypercube n ((4 / (n : ℂ)) • K) R _
    a b hrow hcol t
  rw [Matrix.smul_mul, Matrix.mul_smul, h]

end CompressedHypercube

#print axioms exp_pauliX
#print axioms exp_neg_I_pauliX
#print axioms exp_onSite
#print axioms exp_sum_onSite
#print axioms hypercube_endpoint_amplitude
#print axioms scaled_hypercube_endpoint_amplitude
#print axioms exp_intertwining
#print axioms exp_smul_intertwining
#print axioms endpoint_amplitude_of_intertwining
#print axioms endpoint_amplitude_from_scaled_hypercube
#print axioms compressed_hypercube_endpoint_amplitude

end
end PC3084.PerfectTransfer
