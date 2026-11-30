import Std.Tactic

/-! Shortest paths through response tables on any finite list of menus.
Each menu supplies its own type of admissible reports. Edges change precisely
one answer. The distance and interval theorems include empty menu families. -/
namespace MenuPaths

universe u

def Grid : List (Type u) → Type u
  | [] => PUnit
  | a :: as => a × Grid as

noncomputable def mismatch {A : Type u} (x y : A) : Nat := by
  classical exact if x = y then 0 else 1

noncomputable def dist : {as : List (Type u)} → Grid as → Grid as → Nat
  | [], _, _ => 0
  | _ :: _, x, y => mismatch x.1 y.1 + dist x.2 y.2

def Between : {as : List (Type u)} → Grid as → Grid as → Grid as → Prop
  | [], _, _, _ => True
  | _ :: _, x, z, y => (z.1 = x.1 ∨ z.1 = y.1) ∧ Between x.2 z.2 y.2

private theorem mtriangle {A : Type u} (a b c : A) :
    mismatch a c ≤ mismatch a b + mismatch b c := by
  classical
  unfold mismatch
  split <;> split <;> split <;> simp_all

private theorem mequality {A : Type u} (a b c : A) :
    mismatch a c = mismatch a b + mismatch b c ↔ b = a ∨ b = c := by
  classical
  unfold mismatch
  split <;> split <;> split <;> simp_all [eq_comm]

theorem dist_self {as : List (Type u)} (x : Grid as) : dist x x = 0 := by
  induction as with
  | nil => rfl
  | cons a as ih => simp [dist, mismatch, ih]

theorem triangle {as : List (Type u)} (x z y : Grid as) : dist x y ≤ dist x z + dist z y := by
  induction as with
  | nil => exact Nat.zero_le _
  | cons a as ih =>
    have h₁ := mtriangle x.1 z.1 y.1
    have h₂ := ih x.2 z.2 y.2
    simp only [dist]
    omega

theorem between_iff_add {as : List (Type u)} (x z y : Grid as) :
    Between x z y ↔ dist x y = dist x z + dist z y := by
  induction as with
  | nil => simp [Between, dist]
  | cons a as ih =>
    simp only [Between, dist, ← mequality, ih]
    have h₁ := mtriangle x.1 z.1 y.1
    have h₂ := triangle x.2 z.2 y.2
    omega

/-- A graph walk of exactly the indicated length. -/
inductive Walk {as : List (Type u)} : Grid as → Grid as → Nat → Prop where
  | stay (x) : Walk x x 0
  | step : Walk x y k → dist y z = 1 → Walk x z (k+1)

private theorem liftWalk {as : List (Type u)} {x y : Grid as} {k : Nat}
    {A : Type u} (a : A) (w : Walk x y k) :
    Walk (as := A :: as) (a,x) (a,y) k := by
  induction w with
  | stay => exact Walk.stay _
  | step _ h ih => exact Walk.step ih (by simpa [dist, mismatch] using h)

/-- Updating differing reports one at a time attains the Hamming lower bound. -/
theorem shortest_exists {as : List (Type u)} (x y : Grid as) : Walk x y (dist x y) := by
  induction as with
  | nil => cases x; cases y; exact Walk.stay _
  | cons a as ih =>
    obtain ⟨u,p⟩ := x; obtain ⟨v,q⟩ := y
    have w := liftWalk u (ih p q)
    by_cases h : u = v
    · subst v; simpa [dist, mismatch] using w
    · have step : dist (as := a :: as) (u,q) (v,q) = 1 := by simp [dist, mismatch, h, dist_self]
      simpa [dist, mismatch, h, Nat.add_comm] using Walk.step w step

theorem distance_le_length {as : List (Type u)} {x y : Grid as} {k : Nat}
    (w : Walk x y k) : dist x y ≤ k := by
  induction w with
  | stay => simp [dist_self]
  | @step y k z _ h ih =>
    have ht := triangle x y z
    omega

/-- Two successive walks via z together attain the least possible length. -/
def OnShortest {as : List (Type u)} (x z y : Grid as) : Prop :=
  ∃ i j, Walk x z i ∧ Walk z y j ∧ ∀ k, Walk x y k → i + j ≤ k

/-- A table is on an ambient shortest path precisely when every report agrees
with at least one endpoint report on its own menu. -/
theorem onShortest_iff_between {as : List (Type u)} (x z y : Grid as) :
    OnShortest x z y ↔ Between x z y := by
  rw [between_iff_add]
  constructor
  · rintro ⟨i,j,wx,wy,minimal⟩
    have h₁ := distance_le_length wx
    have h₂ := distance_le_length wy
    have hm := minimal _ (shortest_exists x y)
    have ht := triangle x z y
    omega
  · intro h
    exact ⟨_,_,shortest_exists x z,shortest_exists z y, fun k w => h ▸ distance_le_length w⟩

#print axioms onShortest_iff_between
end MenuPaths
