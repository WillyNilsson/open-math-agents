/- Finite certificates for the five-option best–worst model.
   Verified with core Lean 4.6.1. All proofs use kernel reduction. -/
import Lean

set_option maxRecDepth 1000000
set_option maxHeartbeats 0

namespace BestWorst
abbrev Ranking := List Nat
def labels := [0, 1, 2, 3, 4]
def insertEverywhere (x : Nat) : Ranking → List Ranking
  | [] => [[x]]
  | y :: ys => (x :: y :: ys) :: (insertEverywhere x ys).map (y :: ·)
def perms : Ranking → List Ranking
  | [] => [[]]
  | x :: xs => (perms xs).bind (insertEverywhere x)
def rankings := perms labels

def submenus : Ranking → List Ranking
  | [] => [[]]
  | x :: xs => let m := submenus xs; m ++ m.map (x :: ·)
def menus := (submenus labels).filter (fun s => s.length >= 2)
def cells := (menus.bind (fun s =>
  s.bind (fun b => (s.filter (fun w => w != b)).map (fun w => (s,b,w)))))

def restrictRanking (r s : Ranking) := r.filter (fun x => s.contains x)
def shows (r s : Ranking) (b w : Nat) : Bool :=
  let t := restrictRanking r s
  t.head? == some b && t.getLast? == some w

def adjacent (a b : Nat) : Bool := (a+1)%5 == b || (b+1)%5 == a
def edge (r : Ranking) :=
  match r.head?, r.getLast? with
  | some a, some b => adjacent a b
  | _, _ => false

/-- All 20 symmetries with multiplicity (orbit sizes may be 10 or 20). -/
def images (r : Ranking) : List Ranking :=
  labels.bind (fun i => [r, r.reverse].bind (fun t =>
    [t.map (fun x => (i+x)%5), t.map (fun x => (i+5-x)%5)]))

def occurrences (rs : List Ranking) (s : Ranking) (b w : Nat) :=
  (rs.filter (fun r => shows r s b w)).length

def upperTest (r : Ranking) : Bool :=
  let rs := images r
  let a := occurrences rs [0,1,2] 0 1
  let b := occurrences rs [0,1,3] 0 1
  let c := occurrences rs [0,1,2,3] 0 1
  let d := occurrences rs [0,1,2,3] 0 2
  -- 40E ≤ 18 + 2 (20A) − 3 (20B) + 12 (20C) − 4 (20D).
  decide ((if edge r then 40 else 0) + 3*b + 4*d <= 18 + 2*a + 12*c)

/-- The upper inequality holds on every strict ranking, hence on mixtures. -/
theorem all_rankings_satisfy : rankings.all upperTest = true := by decide

def upperWeights : List (Ranking × Nat) :=
  [([0,1,2,3,4],3), ([0,1,3,2,4],10), ([0,1,4,2,3],7),
   ([0,2,3,1,4],8), ([0,2,4,1,3],2)]

def weightedOrbits := upperWeights.map (fun pair => (images pair.1,pair.2))

/-- The endpoint population has total weight 600. -/
theorem endpoint_weight :
    (weightedOrbits.map (fun pair => pair.1.length*pair.2)).foldl Nat.add 0 = 600 := by decide

def endpointTest (cell : Ranking × Nat × Nat) : Bool :=
  let (s,b,w) := cell
  let c := (weightedOrbits.map (fun pair => occurrences pair.1 s b w * pair.2)).foldl Nat.add 0
  if s.length = 5 then c == (if adjacent b w then 42 else 18)
  else c*s.length*(s.length-1) == 600

/-- All 140 proper observations are uniform. The full menu has weights 42/600
    on each of ten directed edges and 18/600 on each of ten directed diagonals. -/
theorem endpoint_cells : cells.all endpointTest = true := by decide

def firstFour : List Ranking :=
  [[0,1,2,3,4], [0,2,1,4,3], [1,2,4,3,0], [2,1,3,4,0]]
def secondFour : List Ranking :=
  [[0,1,2,4,3], [0,2,1,3,4], [1,2,3,4,0], [2,1,4,3,0]]

theorem menu_and_ranking_counts :
    rankings.length = 120 ∧ menus.length = 26 ∧ cells.length = 160 := by decide

theorem distinct_ranking_supports :
    firstFour.length = 4 ∧ secondFour.length = 4 ∧
    firstFour.eraseDups.length = 4 ∧ secondFour.eraseDups.length = 4 ∧
    firstFour.all (fun r => rankings.contains r && !secondFour.contains r) = true ∧
    secondFour.all (fun r => rankings.contains r) = true := by decide

/-- The two four-type populations agree in every observable cell. -/
theorem four_against_four : cells.all (fun cell =>
  let (s,b,w) := cell
  occurrences firstFour s b w == occurrences secondFour s b w) = true := by decide

end BestWorst
