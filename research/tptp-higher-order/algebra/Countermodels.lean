import Exact

set_option autoImplicit false

namespace TPS

/-- Finite ordered binary trees, including a distinguished leaf. -/
inductive Tree where
  | zero
  | pair (left right : Tree)
deriving DecidableEq

namespace Tree

def left : Tree → Tree
  | zero => zero
  | pair x _ => x

def right : Tree → Tree
  | zero => zero
  | pair _ y => y

theorem reconstruct (x : Tree) : x ≠ zero ↔ x = pair (left x) (right x) := by
  cases x <;> simp [left, right]

theorem closed_hits_zero (p : Tree → Prop) (x : Tree) :
    p x → (∀ u, p u → p (left u)) → p zero := by
  induction x with
  | zero => exact fun h _ => h
  | pair a b ih _ => exact fun h closed => ih (closed _ h) closed

theorem assumptions :
    left zero = zero ∧ right zero = zero ∧
    (∀ a b, left (pair a b) = a) ∧ (∀ a b, right (pair a b) = b) ∧
    (∀ x, x ≠ zero ↔ x = pair (left x) (right x)) ∧
    (∀ p : Tree → Prop, (∃ t, p t ∧ ∀ u, p u → p (left u)) → p zero) := by
  refine ⟨rfl, rfl, fun _ _ => rfl, fun _ _ => rfl, reconstruct, ?_⟩
  rintro p ⟨x, hx, hc⟩
  exact closed_hits_zero p x hx hc

/-- Every set encoded by the original left-closure formula contains zero. -/
theorem encoded_zero (x : Tree) :
    ∀ p : Tree → Prop, (p x ∧ ∀ u, p u → p (left u)) →
      ∃ v, p v ∧ right v = zero := by
  rintro p ⟨hx, hc⟩
  exact ⟨zero, closed_hits_zero p x hx hc, rfl⟩

def nonzero (x : Tree) : Prop := x ≠ zero

theorem pair_nonzero (a b : Tree) : nonzero (pair a b) := by
  intro h
  cases h

theorem counter288 : ¬ ALG288_5 Tree zero pair left right := by
  intro h
  obtain ⟨x, subset, _⟩ := (h assumptions nonzero zero).mp ⟨zero, pair_nonzero _ _⟩
  exact subset zero (encoded_zero x) rfl

theorem counter289 : ¬ ALG289_5 Tree zero pair left right := by
  intro h
  obtain ⟨x, subset, _⟩ := (h assumptions nonzero zero).mp ⟨zero, pair_nonzero _ _⟩
  exact subset zero (encoded_zero x) rfl

theorem counter291 : ¬ ALG291_5 Tree := by
  intro h
  have equiv := h zero pair left right (fun _ => True) assumptions nonzero zero
  obtain ⟨x, subset, _⟩ := equiv.mp ⟨zero, fun _ _ => True.intro, pair_nonzero _ _⟩
  exact subset zero (encoded_zero x) rfl

theorem counter293 : ¬ ALG293_5 Tree zero pair left right := by
  intro h
  have equiv := h assumptions nonzero zero
  obtain ⟨x, subset, _⟩ := equiv.mp
    ⟨zero, (fun u _ => ⟨zero, pair_nonzero zero u⟩), zero, pair_nonzero _ _⟩
  exact subset zero (encoded_zero x) rfl

end Tree
end TPS

#print axioms TPS.Tree.counter288
#print axioms TPS.Tree.counter289
#print axioms TPS.Tree.counter291
#print axioms TPS.Tree.counter293
