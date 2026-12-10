import SpinTransfer
import Mathlib.Data.Fin.Tuple.Basic

/-! Coordinate-preserving identification of recursive qubits with product
configurations. These definitions are independent of the gated task package. -/

open Matrix Kronecker
namespace PC3084.QubitConfiguration
noncomputable section
attribute [local instance] Classical.propDecidable
open PC3084.SpinTransfer

/-- The recursive ordering appends the last qubit at each step. -/
def configEquiv : (n : ℕ) → Qubits n ≃ (Fin n → Fin 2)
  | 0 => Equiv.ofUnique _ _
  | n + 1 => (Equiv.prodCongr (configEquiv n) (Equiv.refl (Fin 2))).trans
      ((Equiv.prodComm _ _).trans (Fin.snocEquiv (fun _ : Fin (n + 1) ↦ Fin 2)))

@[simp] lemma configEquiv_last (n : ℕ) (x : Qubits n) (b : Fin 2) :
    configEquiv (n + 1) (x, b) (Fin.last n) = b := by
  simp [configEquiv]

@[simp] lemma configEquiv_castSucc (n : ℕ) (x : Qubits n) (b : Fin 2) (i : Fin n) :
    configEquiv (n + 1) (x, b) i.castSucc = configEquiv n x i := by
  simp [configEquiv]

def offEqual {n : ℕ} (i : Fin n) (x y : Fin n → Fin 2) : Prop :=
  ∀ j, j ≠ i → x j = y j

lemma offEqual_last_iff (n : ℕ) (x y : Qubits n) (b d : Fin 2) :
    offEqual (Fin.last n) (configEquiv (n + 1) (x, b))
      (configEquiv (n + 1) (y, d)) ↔ x = y := by
  have h : offEqual (Fin.last n) (configEquiv (n + 1) (x, b))
      (configEquiv (n + 1) (y, d)) ↔
      (∀ j, configEquiv n x j = configEquiv n y j) := by
    simp [offEqual, Fin.forall_iff_castSucc, configEquiv]
  rw [h]
  constructor
  · intro h
    exact (configEquiv n).injective (funext h)
  · intro h
    subst y
    intro j
    rfl

lemma offEqual_castSucc_iff (n : ℕ) (i : Fin n) (x y : Qubits n) (b d : Fin 2) :
    offEqual i.castSucc (configEquiv (n + 1) (x, b))
      (configEquiv (n + 1) (y, d)) ↔ offEqual i (configEquiv n x) (configEquiv n y) ∧ b = d := by
  have hne : Fin.last n ≠ i.castSucc := Ne.symm (Fin.castSucc_ne_last i)
  simp [offEqual, Fin.forall_iff_castSucc, configEquiv, hne, and_comm]

/-- The exact matrix entry of a one-site operator in product coordinates. -/
theorem onSite_entry (n : ℕ) (i : Fin n) (A : OneQubit) (x y : Qubits n) :
    onSite n i A x y =
      if offEqual i (configEquiv n x) (configEquiv n y)
      then A (configEquiv n x i) (configEquiv n y i) else 0 := by
  induction n with
  | zero => exact Fin.elim0 i
  | succ n ih =>
      rcases x with ⟨x, b⟩
      rcases y with ⟨y, d⟩
      refine Fin.lastCases ?_ (fun j ↦ ?_) i
      · rw [onSite_last, Matrix.kronecker_apply, offEqual_last_iff,
          configEquiv_last, configEquiv_last]
        by_cases hxy : x = y
        · subst y
          simp [Matrix.one_apply]
        · simp [Matrix.one_apply, hxy]
      · rw [onSite_castSucc, Matrix.kronecker_apply, ih j x y, offEqual_castSucc_iff,
          configEquiv_castSucc, configEquiv_castSucc]
        by_cases hxy : offEqual j (configEquiv n x) (configEquiv n y)
        · by_cases hbd : b = d
          · simp [hxy, hbd, Matrix.one_apply]
          · simp [hxy, hbd, Matrix.one_apply]
        · simp [hxy, Matrix.one_apply]

/-- Independent coordinate formula for a one-site matrix on a product space. -/
def configOnSite (n : ℕ) (i : Fin n) (A : OneQubit) :
    Matrix (Fin n → Fin 2) (Fin n → Fin 2) ℂ := by
  classical
  exact fun x y ↦ if offEqual i x y then A (x i) (y i) else 0

def configOperator (n : ℕ) (A : Op n) :
    Matrix (Fin n → Fin 2) (Fin n → Fin 2) ℂ :=
  Matrix.reindex (configEquiv n) (configEquiv n) A

theorem configOperator_onSite (n : ℕ) (i : Fin n) (A : OneQubit) :
    configOperator n (onSite n i A) = configOnSite n i A := by
  ext x y
  simpa [configOperator, configOnSite, Matrix.reindex_apply] using
    onSite_entry n i A ((configEquiv n).symm x) ((configEquiv n).symm y)

end
end PC3084.QubitConfiguration
