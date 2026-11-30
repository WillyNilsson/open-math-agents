import Repair297Exact
set_option autoImplicit false
namespace Repair297

private def FiniteTree {a : Type} (z : a) (p : a → a → a) (s : a) : Prop :=
  ∀ X : a → Prop, (X z ∧ ∀ x y, X x ∧ X y → X (p x y)) → X s

theorem proposed_repair (a : Type) (z : a) (p : a → a → a) (l r : a → a) (t : a) :
    Statement a z p l r t := by
  rintro ⟨lz,rz,lp,rp,_⟩ s hs b _ u ⟨c,v,eq,walk⟩
  change FiniteTree z p u
  have e : u = v := by simpa only [rp] using congrArg r eq
  have zeroTree : FiniteTree z p z := fun _ rules => rules.1
  have pairTree {x y : a} (hx : FiniteTree z p x) (hy : FiniteTree z p y) :
      FiniteTree z p (p x y) := fun X rules => rules.2 x y ⟨hx X rules,hy X rules⟩
  have projections {x : a} (hx : FiniteTree z p x) :
      FiniteTree z p (l x) ∧ FiniteTree z p (r x) := by
    have h := hx (fun v => FiniteTree z p v ∧ FiniteTree z p (l v) ∧ FiniteTree z p (r v)) (by
      constructor
      · simpa only [lz, rz] using And.intro zeroTree (And.intro zeroTree zeroTree)
      · rintro i j ⟨hi,hj⟩
        exact ⟨pairTree hi.1 hj.1, by simpa only [lp] using hi.1, by simpa only [rp] using hj.1⟩)
    exact h.2
  have hv := walk (fun k => FiniteTree z p (r k)) (by
    constructor
    · simpa only [rp] using (show FiniteTree z p s from hs)
    · intro i w hw
      have hproj := projections (x := w) (by simpa only [rp] using hw)
      simpa only [rp] using hproj)
  rw [e]
  simpa only [rp] using hv

#print axioms proposed_repair
end Repair297
