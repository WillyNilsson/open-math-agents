import Std

/-! Best and worst menu observations for a strict ranking formed by concatenating
three block orders. The menu can be any Boolean predicate. The routing decision
is invariant when any block is permuted. -/
namespace BestWorstChoice.MenuEndpoints

variable {δ : Type u}

/-- First and last alternatives visible in a menu. Both are absent on the empty menu. -/
def ends (visible : List δ) : Option δ × Option δ := (visible.head?, visible.getLast?)

inductive Route where
  | empty | aa | bb | cc | ab | bc | ca
  deriving DecidableEq

/-- The letters name the endpoint blocks; `ca` uses the edge C-A, with best in A. -/
def route (a b c : List δ) : Route :=
  if a.isEmpty then
    if b.isEmpty then (if c.isEmpty then .empty else .cc)
    else (if c.isEmpty then .bb else .bc)
  else if c.isEmpty then (if b.isEmpty then .aa else .ab) else .ca

def readRoute (r : Route) (a b c : List δ) : Option δ × Option δ :=
  match r with
  | .empty => (none,none)
  | .aa => ends a
  | .bb => ends b
  | .cc => ends c
  | .ab => (a.head?, b.getLast?)
  | .bc => (b.head?, c.getLast?)
  | .ca => (a.head?, c.getLast?)

/-- The first and last entries after concatenation come from the first and last
    occupied blocks. In particular, the A-C outcome ignores every B-order. -/
theorem endpoints (a b c : List δ) :
    ends (a ++ b ++ c) = readRoute (route a b c) a b c := by
  cases a <;> cases b <;> cases c <;>
    simp [ends, readRoute, route, List.getLast?_cons]

private theorem perm_empty (m : δ → Bool) {xs ys : List δ} (h : xs.Perm ys) :
    (xs.filter m).isEmpty = (ys.filter m).isEmpty := by
  have hl := (h.filter m).length_eq
  cases ha : xs.filter m <;> cases hb : ys.filter m <;> simp_all

/-- A fixed ordered partition determines one route, independently of the three
    within-block orders. `m` selects the alternatives present in the menu. -/
theorem fixed_route (m : δ → Bool) {a b c a' b' c' : List δ}
    (ha : a.Perm a') (hb : b.Perm b') (hc : c.Perm c') :
    route (a.filter m) (b.filter m) (c.filter m) =
      route (a'.filter m) (b'.filter m) (c'.filter m) := by
  simp only [route, perm_empty m ha, perm_empty m hb, perm_empty m hc]

/-- The three pair tables for a single observed menu. A one-block term is paid
    on its outgoing edge exactly once. The zero alternatives case is included. -/
def ab (pay : Option δ × Option δ → Nat) (r : Route) (a b : List δ) : Nat :=
  match r with
  | .empty => pay (none,none)
  | .aa => pay (ends a)
  | .ab => pay (a.head?, b.getLast?)
  | _ => 0

def bc (pay : Option δ × Option δ → Nat) (r : Route) (b c : List δ) : Nat :=
  match r with
  | .bb => pay (ends b)
  | .bc => pay (b.head?, c.getLast?)
  | _ => 0

def ca (pay : Option δ × Option δ → Nat) (r : Route) (c a : List δ) : Nat :=
  match r with
  | .cc => pay (ends c)
  | .ca => pay (a.head?, c.getLast?)
  | _ => 0

/-- The score of an actual concatenated order equals the sum of three pair
    tables whose routing was computed before the within-block orders were chosen. -/
theorem menu_score (m : δ → Bool) (pay : Option δ × Option δ → Nat)
    {a b c a' b' c' : List δ} (ha : a.Perm a') (hb : b.Perm b') (hc : c.Perm c') :
    let r := route (a.filter m) (b.filter m) (c.filter m)
    pay (ends ((a' ++ b' ++ c').filter m)) =
      ab pay r (a'.filter m) (b'.filter m) + bc pay r (b'.filter m) (c'.filter m) +
        ca pay r (c'.filter m) (a'.filter m) := by
  dsimp only
  simp only [List.filter_append, endpoints, ← fixed_route m ha hb hc]
  cases route (a.filter m) (b.filter m) (c.filter m) <;> simp [ab, bc, ca, readRoute]

#print axioms endpoints
#print axioms fixed_route
#print axioms menu_score
/-- One observed menu with an arbitrary nonnegative weight for each response. -/
structure Query (δ : Type u) where
  visible : δ → Bool
  pay : Option δ × Option δ → Nat

/-- Summing over all menus preserves the factorization into exactly the three
    pair tables for the block, even when a menu meets all three blocks. -/
theorem all_menu_scores (qs : List (Query δ)) {a b c a' b' c' : List δ}
    (ha : a.Perm a') (hb : b.Perm b') (hc : c.Perm c') :
    let r := fun (q : Query δ) => route (a.filter q.visible) (b.filter q.visible) (c.filter q.visible)
    (qs.map (fun q => q.pay (ends ((a' ++ b' ++ c').filter q.visible)))).sum =
      (qs.map (fun q => ab q.pay (r q) (a'.filter q.visible) (b'.filter q.visible))).sum +
      (qs.map (fun q => bc q.pay (r q) (b'.filter q.visible) (c'.filter q.visible))).sum +
      (qs.map (fun q => ca q.pay (r q) (c'.filter q.visible) (a'.filter q.visible))).sum := by
  dsimp only
  induction qs with
  | nil => rfl
  | cons q qs ih =>
    simp only [List.map_cons, List.sum_cons]
    have one := menu_score q.visible q.pay ha hb hc
    dsimp only at one
    omega

#print axioms all_menu_scores

end BestWorstChoice.MenuEndpoints
