import Mathlib
import Mathlib.Tactic.NoncommRing

/-! Actual finite matrices: a conditional phase on an exceptional
unobserved basis state affects a local gate only on that state.
No trace-norm inequality is assumed as a theorem here. -/
namespace PhysicsResearch.RareGate
open Matrix
open scoped BigOperators
noncomputable section

variable {α E : Type*} [Fintype α] [DecidableEq α] [Fintype E] [DecidableEq E]

def liftGate (G : Matrix α α ℂ) : Matrix (α × E) (α × E) ℂ :=
  fun i j => if i.2=j.2 then G i.1 j.1 else 0

def conditionalPhase (e : E) (z : α → ℂ) (i : α × E) : ℂ :=
  if i.2=e then z i.1 else 1

def conditionalUnitary (e : E) (z : α → ℂ) :
    Matrix (α × E) (α × E) ℂ :=
  Matrix.diagonal (conditionalPhase e z)

theorem conditional_conjugate_entry (G : Matrix α α ℂ) (e : E) (z : α → ℂ)
    (i j : α × E) :
    (conditionalUnitary e z * liftGate (E:=E) G *
      (conditionalUnitary e z)ᴴ) i j =
      conditionalPhase e z i * (liftGate (E:=E) G) i j *
        star (conditionalPhase e z j) := by
  unfold conditionalUnitary
  have he : (Matrix.diagonal (conditionalPhase e z))ᴴ =
      Matrix.diagonal (fun i => star (conditionalPhase e z i)) := by
    ext a b
    by_cases h : a=b
    · subst b; simp [Matrix.conjTranspose_apply,Matrix.diagonal_apply]
    · simp [Matrix.conjTranspose_apply,Matrix.diagonal_apply,h,Ne.symm h]
  rw [he,Matrix.mul_diagonal,Matrix.diagonal_mul] <;> rfl

/-- The actual matrix difference has all entries zero outside a single
environment block, not just small individual entries. -/
theorem conditional_gate_support (G : Matrix α α ℂ) (e : E) (z : α → ℂ)
    (i j : α × E) (h : i.2 ≠ e ∨ j.2 ≠ e) :
    (conditionalUnitary e z * liftGate (E:=E) G *
      (conditionalUnitary e z)ᴴ - liftGate (E:=E) G) i j = 0 := by
  rw [Matrix.sub_apply,conditional_conjugate_entry]
  by_cases hij : i.2=j.2
  · have hi : i.2 ≠ e := by
      rcases h with hi|hj
      · exact hi
      · simpa only [hij] using hj
    have hj : j.2 ≠ e := by simpa only [hij] using hi
    simp [conditionalPhase,hi,hj]
  · simp [liftGate,hij]

theorem conditional_gate_zero_row (G : Matrix α α ℂ) (e : E) (z : α → ℂ)
    (i : α × E) (hi : i.2 ≠ e) :
    ∀ j, (conditionalUnitary e z * liftGate (E:=E) G *
      (conditionalUnitary e z)ᴴ - liftGate (E:=E) G) i j = 0 :=
  fun j => conditional_gate_support G e z i j (Or.inl hi)

/-- A finite matrix trace supported on a small set of diagonal entries
has the corresponding dimension-sensitive bound. -/
theorem supported_trace_bound {ι : Type*} [Fintype ι] [DecidableEq ι]
    (A : Matrix ι ι ℂ) (S : Finset ι) (c : ℝ)
    (hzero : ∀ i, i∉S → A i i=0)
    (hbound : ∀ i∈S, ‖A i i‖≤c) :
    ‖A.trace‖ ≤ (S.card:ℝ)*c := by
  unfold Matrix.trace
  simp only [Matrix.diag_apply]
  have hs : (∑ i : ι, A i i)=∑ i∈S,A i i := by
    symm
    apply Finset.sum_subset (Finset.subset_univ S)
    intro i _ hi
    exact hzero i hi
  rw [hs]
  calc
    _ ≤ ∑ i∈S, ‖A i i‖ := norm_sum_le _ _
    _ ≤ ∑ _i∈S, c := Finset.sum_le_sum hbound
    _ = _ := by simp

end
end PhysicsResearch.RareGate
