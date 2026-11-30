import Init

namespace MarketSplit

abbrev Row := List Nat × Nat

/-- The sum assigned to the selected side of one market. -/
noncomputable def selectedTotal : List Nat → List Bool → Nat :=
  List.rec (fun _ => 0) (fun a _ tailTotal => fun x => match x with
    | [] => 0
    | b :: bs => (if b then a else 0) + tailTotal bs)

/-- Every row has the specified width, its stored right side is half the total
    rounded down, and the allocation attains that right side exactly. -/
def satisfiesRows (n : Nat) (x : List Bool) : List Row → Prop :=
  List.rec True (fun row _ rest =>
    row.1.length = n ∧ row.1.sum / 2 = row.2 ∧ selectedTotal row.1 x = row.2 ∧ rest)

/-- A feasible allocation chooses a Boolean for every column. The same choices
    must satisfy all the rows of this named numerical instance. -/
def Feasible (m n : Nat) (rows : List Row) : Prop :=
  ∃ x : List Bool, x.length = n ∧ rows.length = m ∧ satisfiesRows n x rows

end MarketSplit
