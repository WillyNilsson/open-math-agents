import Std.Tactic

/-! Exact classification in the full product of deterministic menu choices.

The menus are indexed by `Fin n`. For each menu, `A i` is its set of feasible
answers (an arbitrary type). A subject specifies one feasible answer per menu.
The type assignment can be any function into any type of categories.

Source: P. J. Healy and G. Leo, Which experiments test a model?, Journal of
Economic Theory 235 (2026), 106191, final section. -/

namespace ChoiceExperiments

variable {n : Nat} {A : Fin n → Type u} {T : Type v}
abbrev Rule (A : Fin n → Type u) := (i : Fin n) → A i

/-- The answers on the shown menus uniquely determine the subject's type. -/
def Classifies (shown : Fin n → Prop) (kind : Rule A → T) : Prop :=
  ∀ f g, (∀ i, shown i → f i = g i) → kind f = kind g

/-- A menu labels a boundary edge if changing only this menu can change type. -/
def BoundaryMenu (kind : Rule A → T) (i : Fin n) : Prop :=
  ∃ f g, (∀ j, j ≠ i → f j = g j) ∧ kind f ≠ kind g

/-- Healy and Leo's classification criterion for unrestricted deterministic
choice. Boundary menus themselves therefore form the unique least experiment. -/
theorem classifies_iff_observes_boundary (shown : Fin n → Prop) (kind : Rule A → T) :
    Classifies shown kind ↔ ∀ i, BoundaryMenu kind i → shown i := by
  classical
  constructor
  · intro h i hi
    obtain ⟨f, g, outside, different⟩ := hi
    apply Classical.byContradiction
    intro hidden
    apply different
    apply h f g
    intro j hj
    apply outside j
    intro eq
    exact hidden (eq ▸ hj)
  · intro hit f g agree
    let mix (k : Nat) : Rule A := fun j => if j.val < k then g j else f j
    have walk : ∀ k : Nat, k ≤ n → kind f = kind (mix k) := by
      intro k
      induction k with
      | zero =>
        intro _
        have start : mix 0 = f := by funext j; simp [mix]
        rw [start]
      | succ k ih =>
        intro limit
        let i : Fin n := ⟨k, by omega⟩
        have outside : ∀ j, j ≠ i → mix k j = mix (k+1) j := by
          intro j hj
          have ne : j.val ≠ k := fun e => hj (Fin.ext e)
          by_cases before : j.val < k
          · simp [mix, before, show j.val < k+1 by omega]
          · simp [mix, before, show ¬ j.val < k+1 by omega]
        apply (ih (by omega)).trans
        apply Classical.byContradiction
        intro diff
        have observed : shown i := hit i ⟨mix k, mix (k+1), outside, diff⟩
        apply diff
        apply congrArg kind
        funext j
        by_cases same : j = i
        · subst j
          simpa [mix, i] using agree i observed
        · exact outside j same
    have finish : mix n = g := by funext j; simp [mix, j.isLt]
    simpa [finish] using walk n (Nat.le_refl n)

/-- The least menu set is itself sufficient, including when it is empty. -/
theorem boundary_itself_classifies (kind : Rule A → T) :
    Classifies (BoundaryMenu kind) kind :=
  (classifies_iff_observes_boundary _ _).mpr (fun _ h => h)

#print axioms classifies_iff_observes_boundary
#print axioms boundary_itself_classifies
end ChoiceExperiments
