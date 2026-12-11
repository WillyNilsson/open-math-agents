import Mathlib
import Mathlib.Tactic.NoncommRing

/-! Actual finite matrix trace charge-selection rule. The expansion of a
word with bounded nonzero Fourier charge is separate from the specific
Hamiltonian. -/
namespace PhysicsResearch.ChargeSelection
open Matrix
open scoped BigOperators
noncomputable section
variable {ι : Type*} [Fintype ι] [DecidableEq ι]

def graded (charge : ι → ℤ) (M : ℕ) (k : ℤ)
    (A : Matrix ι ι ℂ) : Prop :=
  ∀ i j, A i j≠0 → (M:ℤ) ∣ charge i-charge j-k

theorem graded_mul (charge : ι → ℤ) (M : ℕ) (k l : ℤ)
    (A B : Matrix ι ι ℂ)
    (hA : graded charge M k A) (hB : graded charge M l B) :
    graded charge M (k+l) (A*B) := by
  intro i j h
  by_contra hn
  apply h
  rw [Matrix.mul_apply]
  apply Finset.sum_eq_zero
  intro r _
  by_cases ha : A i r=0
  · rw [ha,zero_mul]
  · by_cases hb : B r j=0
    · rw [hb,mul_zero]
    · have hsum := dvd_add (hA i r ha) (hB r j hb)
      have he : charge i-charge r-k+(charge r-charge j-l)=
          charge i-charge j-(k+l) := by ring
      rw [he] at hsum
      exact (hn hsum).elim

theorem graded_one (charge : ι → ℤ) (M : ℕ) :
    graded charge M 0 (1:Matrix ι ι ℂ) := by
  intro i j h
  have he : i=j := by
    by_contra hn
    exact h (by simp [Matrix.one_apply,hn])
  subst j
  simp

theorem graded_trace_zero (charge : ι → ℤ) (M : ℕ) (k : ℤ)
    (A : Matrix ι ι ℂ) (h : graded charge M k A)
    (hk : ¬(M:ℤ) ∣ k) : A.trace=0 := by
  unfold Matrix.trace
  apply Finset.sum_eq_zero
  intro i _
  by_contra hi
  have hh := h i i hi
  simp only [sub_self,zero_sub,dvd_neg] at hh
  exact hk hh

theorem graded_word_trace_zero (charge : ι → ℤ) (M : ℕ)
    (w : List (ℤ × Matrix ι ι ℂ))
    (hw : ∀ a∈w, graded charge M a.1 a.2)
    (hk : ¬(M:ℤ) ∣ (w.map Prod.fst).sum) :
    ((w.map Prod.snd).prod).trace=0 := by
  apply graded_trace_zero charge M (w.map Prod.fst).sum _ _ hk
  clear hk
  induction w with
  | nil => simpa using graded_one (ι:=ι) charge M
  | cons a w ih =>
    have ha := hw a (by simp)
    have ht : ∀ b∈w, graded charge M b.1 b.2 :=
      fun b hb => hw b (List.mem_cons_of_mem _ hb)
    simp only [List.map_cons,List.sum_cons,List.prod_cons]
    exact graded_mul charge M _ _ _ _ ha (ih ht)

end
end PhysicsResearch.ChargeSelection
