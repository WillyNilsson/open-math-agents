import FourKernel

/-! Any single four-item menu is indispensable, even for recovery of
mixtures of only two strict rankings. The outside alternatives have any
fixed order below the four distinguished items. An arbitrary observed
menu selects a four-bit mask and an arbitrary sublist of this suffix. -/
namespace BestWorstChoice.EssentialMenu
open FourKernel (Item Index Menu)

/-- Unordered equality of two observations, retaining multiplicities. -/
def Same {α : Type*} (a b c d : α) : Prop :=
  (a = c ∧ b = d) ∨ (a = d ∧ b = c)

instance {α : Type*} [DecidableEq α] (a b c d : α) : Decidable (Same a b c d) := by
  unfold Same
  infer_instance

private theorem map_same {α β : Type*} {a b c d : α} (f : α → β) (h : Same a b c d) :
    Same (f a) (f b) (f c) (f d) := by
  rcases h with ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩
  · exact Or.inl ⟨rfl,rfl⟩
  · exact Or.inr ⟨rfl,rfl⟩

def core (r : Index) (m : Menu) : List Item :=
  (FourKernel.rank r).filter fun i => m.val.testBit i.val

def ends {α : Type*} (xs : List α) : Option α × Option α := (xs.head?,xs.getLast?)

/-- The two populations have equal weights on rows (0,7) and (1,6).
These are respectively ABCD,BADC and ABDC,BACD. -/
private theorem names :
    FourKernel.rank 0 = [0,1,2,3] ∧ FourKernel.rank 7 = [1,0,3,2] ∧
    FourKernel.rank 1 = [0,1,3,2] ∧ FourKernel.rank 6 = [1,0,2,3] := by decide

private theorem heads : ∀ m : Menu,
    Same (core 0 m).head? (core 7 m).head? (core 1 m).head? (core 6 m).head? := by decide

private theorem proper : ∀ m : Menu, m ≠ 15 →
    Same (ends (core 0 m)) (ends (core 7 m)) (ends (core 1 m)) (ends (core 6 m)) := by decide

/-- Reports are the first and last available alternatives in the literal
strict order. The menu retains the indicated core items and precisely
the listed outside alternatives, in their common original order. -/
def report {E : Type*} (r : Index) (m : Menu) (outside : List E) :
    Option (Item ⊕ E) × Option (Item ⊕ E) :=
  ends ((core r m).map Sum.inl ++ outside.map Sum.inr)

private theorem no_outside {E : Type*} (r : Index) (m : Menu) :
    report r m ([] : List E) =
    ((ends (core r m)).1.map Sum.inl,(ends (core r m)).2.map Sum.inl) := by
  simp [report,ends,List.head?_map,List.getLast?_map]

private theorem with_outside {E : Type*} (r : Index) (m : Menu) (x : E) (xs : List E) :
    report r m (x :: xs) =
    (((core r m).head?.map Sum.inl).or (some (Sum.inr x)),
     ((x :: xs).map (Sum.inr : E → Item ⊕ E)).getLast?) := by
  simp only [report,ends,List.map_cons,List.head?_append,List.head?_map,
    List.head?_cons,List.getLast?_append_cons]

/-- All other menus, including every strict superset of the distinguished
four, return identical best/worst outcome multisets for the two mixtures. -/
theorem indistinguishable_away {E : Type*} (m : Menu) (outside : List E)
    (h : m ≠ 15 ∨ outside ≠ []) :
    Same (report 0 m outside) (report 7 m outside) (report 1 m outside) (report 6 m outside) := by
  cases outside with
  | nil =>
    have hm : m ≠ 15 := h.resolve_right (fun hn => hn rfl)
    simpa only [no_outside] using
      map_same (fun z : Option Item × Option Item =>
        (z.1.map (Sum.inl : Item → Item ⊕ E), z.2.map (Sum.inl : Item → Item ⊕ E))) (proper m hm)
  | cons x xs =>
    simpa only [with_outside] using
      map_same (fun z : Option Item => ((z.map (Sum.inl : Item → Item ⊕ E)).or (some (Sum.inr x)),
        ((x :: xs).map (Sum.inr : E → Item ⊕ E)).getLast?)) (heads m)

/-- Twice the observed probability of a given best/worst event. -/
def twiceMass {α : Type*} [DecidableEq α] (event a b : α) : Nat :=
  (if a = event then 1 else 0) + (if b = event then 1 else 0)

theorem identical_counts_away {E : Type*} [DecidableEq E] (m : Menu) (outside : List E)
    (h : m ≠ 15 ∨ outside ≠ []) (event : Option (Item ⊕ E) × Option (Item ⊕ E)) :
    twiceMass event (report 0 m outside) (report 7 m outside) =
    twiceMass event (report 1 m outside) (report 6 m outside) := by
  rcases indistinguishable_away m outside h with ⟨h0,h7⟩ | ⟨h0,h7⟩
  · rw [h0,h7]
  · simp only [h0,h7,twiceMass,Nat.add_comm]

/-- On the distinguished menu, best A and worst D occurs once in the
first population and never in the second, hence probabilities 1/2 and 0. -/
theorem distinguished_counts {E : Type*} [DecidableEq E] :
    let event := (some (Sum.inl (0 : Item) : Item ⊕ E),some (Sum.inl (3 : Item) : Item ⊕ E))
    twiceMass event (report 0 15 []) (report 7 15 []) = 1 ∧
    twiceMass event (report 1 15 []) (report 6 15 []) = 0 := by
  constructor <;> rfl

end BestWorstChoice.EssentialMenu

#print axioms BestWorstChoice.EssentialMenu.identical_counts_away
#print axioms BestWorstChoice.EssentialMenu.distinguished_counts
