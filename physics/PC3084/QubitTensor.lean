import Mathlib.Data.Matrix.Basic
import Mathlib.LinearAlgebra.Matrix.ConjTranspose
import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.BigOperators.GroupWithZero.Finset
import Mathlib.Basic.Complex.Basic
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
# Concrete tensor matrices on qubit configurations

The basis `ι → Fin 2`, for `ι = Fin N`, is definitionally the official
PC-003084 configuration basis with constant local dimension two.
-/

open scoped BigOperators

namespace PC3084.QubitTensor

noncomputable section

abbrev Qubit := Fin 2
abbrev Local := Matrix Qubit Qubit ℂ
abbrev Configuration (ι : Type*) := ι → Qubit
abbrev Operator (ι : Type*) := Matrix (Configuration ι) (Configuration ι) ℂ

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- The tensor product written directly in the computational product basis. -/
def tensor (A : ι → Local) : Operator ι := fun x y ↦ ∏ i, A i (x i) (y i)

omit [DecidableEq ι] in
@[simp] theorem tensor_one : tensor (fun _ : ι ↦ (1 : Local)) = 1 := by
  ext x y
  simp only [tensor, Matrix.one_apply]
  rw [Fintype.prod_ite_zero]
  simp only [Finset.prod_const_one]
  congr 1
  exact propext funext_iff.symm

theorem tensor_mul (A B : ι → Local) :
    tensor A * tensor B = tensor (fun i ↦ A i * B i) := by
  ext x y
  simp only [tensor, Matrix.mul_apply, ← Finset.prod_mul_distrib]
  exact (Fintype.prod_sum (fun i (z : Qubit) ↦ A i (x i) z * B i z (y i))).symm

omit [DecidableEq ι] in
theorem tensor_conjTranspose (A : ι → Local) :
    (tensor A).conjTranspose = tensor (fun i ↦ (A i).conjTranspose) := by
  ext x y
  simp [tensor, Matrix.conjTranspose_apply]

theorem tensor_update_apply (A : ι → Local) (j : ι) (B : Local)
    (x y : Configuration ι) :
    tensor (Function.update A j B) x y =
      B (x j) (y j) * ∏ i ∈ Finset.univ.erase j, A i (x i) (y i) := by
  unfold tensor
  rw [← Finset.mul_prod_erase Finset.univ _ (Finset.mem_univ j)]
  simp only [Function.update_self]
  congr 1
  apply Finset.prod_congr rfl
  intro i hi
  rw [Function.update_of_ne (Finset.ne_of_mem_erase hi)]

theorem tensor_update_add (A : ι → Local) (j : ι) (B C : Local) :
    tensor (Function.update A j (B + C)) =
      tensor (Function.update A j B) + tensor (Function.update A j C) := by
  ext x y
  simp [tensor_update_apply, add_mul]

theorem tensor_update_sub (A : ι → Local) (j : ι) (B C : Local) :
    tensor (Function.update A j (B - C)) =
      tensor (Function.update A j B) - tensor (Function.update A j C) := by
  ext x y
  simp [tensor_update_apply, sub_mul]

theorem tensor_update_neg (A : ι → Local) (j : ι) (B : Local) :
    tensor (Function.update A j (-B)) = -tensor (Function.update A j B) := by
  ext x y
  simp [tensor_update_apply]

theorem tensor_update_smul (A : ι → Local) (j : ι) (z : ℂ) (B : Local) :
    tensor (Function.update A j (z • B)) = z • tensor (Function.update A j B) := by
  ext x y
  simp [tensor_update_apply, mul_assoc]

/-- A single-site operator, with identities on the other sites. -/
def onSite (j : ι) (A : Local) : Operator ι :=
  tensor (Function.update (fun _ ↦ 1) j A)

theorem onSite_apply (j : ι) (A : Local) (x y : Configuration ι) :
    onSite j A x y = if ∀ i, i ≠ j → x i = y i then A (x j) (y j) else 0 := by
  rw [onSite, tensor_update_apply]
  simp only [Matrix.one_apply]
  rw [Finset.prod_ite_zero]
  simp only [Finset.prod_const_one]
  by_cases h : ∀ i, i ≠ j → x i = y i <;> simp [h]

@[simp] theorem onSite_one (j : ι) : onSite j 1 = (1 : Operator ι) := by
  unfold onSite
  simpa only [Function.update_eq_self] using (tensor_one (ι := ι))

theorem onSite_mul (j : ι) (A B : Local) :
    onSite j A * onSite j B = onSite j (A * B) := by
  rw [onSite, onSite, tensor_mul, onSite]
  congr 1
  funext i
  by_cases h : i = j <;> simp [h, Function.update_of_ne]

theorem onSite_commute_of_ne {i j : ι} (h : i ≠ j) (A B : Local) :
    Commute (onSite i A) (onSite j B) := by
  change onSite i A * onSite j B = onSite j B * onSite i A
  simp only [onSite, tensor_mul]
  congr 1
  funext k
  by_cases hi : k = i
  · subst k
    simp [h, Function.update_of_ne]
  · by_cases hj : k = j
    · subst k
      simp [hi, Function.update_of_ne]
    · simp [hi, hj, Function.update_of_ne]

theorem tensor_mul_onSite (A : ι → Local) (j : ι) (B : Local) :
    tensor A * onSite j B = tensor (Function.update A j (A j * B)) := by
  rw [onSite, tensor_mul]
  congr 1
  funext i
  by_cases h : i = j <;> simp [h, Function.update_of_ne]

theorem onSite_mul_tensor (A : ι → Local) (j : ι) (B : Local) :
    onSite j B * tensor A = tensor (Function.update A j (B * A j)) := by
  rw [onSite, tensor_mul]
  congr 1
  funext i
  by_cases h : i = j <;> simp [h, Function.update_of_ne]

theorem tensor_commute_onSite (A : ι → Local) (j : ι) (B : Local)
    (h : Commute (A j) B) : Commute (tensor A) (onSite j B) := by
  change tensor A * onSite j B = onSite j B * tensor A
  rw [tensor_mul_onSite, onSite_mul_tensor, h.eq]

theorem onSite_add (j : ι) (A B : Local) :
    onSite j (A + B) = onSite j A + onSite j B :=
  tensor_update_add _ _ _ _

theorem onSite_sub (j : ι) (A B : Local) :
    onSite j (A - B) = onSite j A - onSite j B :=
  tensor_update_sub _ _ _ _

theorem onSite_smul (j : ι) (z : ℂ) (A : Local) :
    onSite j (z • A) = z • onSite j A := tensor_update_smul _ _ _ _

theorem onSite_conjTranspose (j : ι) (A : Local) :
    (onSite j A).conjTranspose = onSite j A.conjTranspose := by
  rw [onSite, tensor_conjTranspose, onSite]
  congr 1
  funext i
  by_cases h : i = j <;> simp [h, Function.update_of_ne]

theorem onSite_zero (j : ι) : onSite j (0 : Local) = 0 := by
  ext x y
  simp [onSite, tensor_update_apply]

/-- One anticommuting tensor factor and commuting factors elsewhere force
anticommutation of the full tensor matrices. -/
theorem tensor_anticommute_at (A B : ι → Local) (j : ι)
    (hj : A j * B j = -(B j * A j))
    (hrest : ∀ i, i ≠ j → A i * B i = B i * A i) :
    tensor A * tensor B = -(tensor B * tensor A) := by
  let f : ι → Local := fun i ↦ B i * A i
  have hleft : (fun i ↦ A i * B i) = Function.update f j (-(f j)) := by
    funext i
    by_cases h : i = j
    · subst i
      simpa only [Function.update_self, f] using hj
    · simpa only [Function.update_of_ne h, f] using hrest i h
  rw [tensor_mul, tensor_mul, hleft, tensor_update_neg, Function.update_eq_self]

end
end PC3084.QubitTensor

#print axioms PC3084.QubitTensor.tensor_mul
#print axioms PC3084.QubitTensor.onSite_apply
#print axioms PC3084.QubitTensor.onSite_commute_of_ne
