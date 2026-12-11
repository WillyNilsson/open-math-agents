import QutritRoute
import Mathlib

/-! Actual directed qutrit routes have an exact integer grading, used
to extract one diagonal insertion and no backward moves from the
infinite-temperature noncommutative witness. -/
namespace PhysicsResearch.QutritRoute
open scoped BigOperators

theorem digit_move_balance {xs ys : List ℕ} (h : DigitMove xs ys) :
    (xs.sum=ys.sum+1 ∧ chargeDigits xs=chargeDigits ys) ∨
    (xs.sum=ys.sum+2 ∧ chargeDigits xs=chargeDigits ys+2^xs.length) := by
  induction h with
  | carry a xs ha =>
    left
    simp [chargeDigits]
    omega
  | discharge => right; decide
  | tail a h ih =>
    rcases ih with ⟨hs,hc⟩|⟨hs,hc⟩
    · left
      simp only [List.sum_cons,chargeDigits]
      omega
    · right
      simp only [List.sum_cons,chargeDigits,List.length_cons,pow_succ]
      omega

def potential (s : State) : ℤ :=
  (2:ℤ)^s.2.length * (2*(s.1:ℤ)+(s.2.sum:ℤ)) -
    ((s.1:ℤ)+(chargeDigits s.2:ℤ))

theorem directed_potential_drop {s t : State} (h : Move s t) :
    potential s-potential t=(2:ℤ)^s.2.length := by
  cases h with
  | transfer a xs ha =>
    simp [potential,chargeDigits]
    <;> push_cast <;> ring
  | bulk u h =>
    have hl := digit_move_length h
    rcases digit_move_balance h with ⟨hs,hc⟩|⟨hs,hc⟩
    · simp only [potential,Prod.fst,Prod.snd]
      rw [← hl,hs,hc]
      push_cast
      ring
    · simp only [potential,Prod.fst,Prod.snd]
      rw [← hl,hs,hc]
      push_cast
      ring

theorem source_potential_raise (xs : List ℕ) :
    potential (1,xs)-potential (0,xs)=2*(2:ℤ)^xs.length-1 := by
  simp [potential]
  <;> ring

/-- At the first permitted source order, the selected homogeneous
polynomial has 2M Hamiltonian factors. A closed term must use exactly
2M-1 forward factors and one diagonal factor. -/
theorem exact_single_diagonal_count (M f b d : ℕ) (hM : 0<M)
    (hnet : (f:ℤ)-(b:ℤ)=2*(M:ℤ)-1)
    (hcount : f+b+d=2*M) :
    f=2*M-1 ∧ b=0 ∧ d=1 := by omega

/-- The same count for the actual integer grading relation of a closed
word, rather than a pre-cancelled number of net moves. -/
theorem closed_potential_count (M f b d : ℕ) (hM : 0<M)
    (hclosed : (M:ℤ)*(2*(M:ℤ)-1)+(b:ℤ)*(M:ℤ)=(f:ℤ)*(M:ℤ))
    (hcount : f+b+d=2*M) :
    f=2*M-1 ∧ b=0 ∧ d=1 := by
  have hm : (M:ℤ)≠0 := by exact_mod_cast (Nat.ne_of_gt hM)
  have he : (M:ℤ)*((f:ℤ)-(b:ℤ)-(2*(M:ℤ)-1))=0 := by
    linear_combination -hclosed
  have hz := (mul_eq_zero.mp he).resolve_left hm
  apply exact_single_diagonal_count M f b d hM _ hcount
  omega

end PhysicsResearch.QutritRoute
