import CutBound
import Mathlib.Data.Nat.Bitwise
import Mathlib.Data.Nat.Find
import Mathlib.Data.Fin.VecNotation
import Mathlib.Data.Fintype.Fin
import Mathlib.Data.List.Range

/-! Exact finite minimax certificate on the public fifteen-qubit qRM incidence.

Incidence source: Lucas Daguerre and Isaac H. Kim, arXiv:2410.07327v3,
Tables IV and V (HTML Tables 4 and 5). Qubit labels are one-based as printed.
All eighteen geometric face terms are counted, including dependent terms.

The endpoint predicate is the specified finite challenge's odd support with
even intersection with all four cells. This module makes no assertion about
a thermodynamic family, a thermal memory lifetime, or a full logical-error
barrier for a differently chosen Hamiltonian.

The only finite computations in the proofs use kernel `decide`.
-/

namespace PC253

abbrev State := Fin (2 ^ 15)

def faceSupports : List (List ℕ) :=
  [[1, 2, 6, 7], [2, 3, 4, 7], [4, 5, 6, 7],
   [1, 6, 8, 13], [1, 2, 8, 9], [2, 3, 9, 10],
   [3, 4, 10, 11], [4, 5, 11, 12], [5, 6, 12, 13],
   [6, 7, 13, 14], [2, 7, 9, 14], [4, 7, 11, 14],
   [8, 12, 13, 15], [8, 9, 10, 15], [10, 11, 12, 15],
   [8, 9, 13, 14], [9, 10, 11, 14], [11, 12, 13, 14]]

def cellSupports : List (List ℕ) :=
  [[1, 2, 6, 7, 8, 9, 13, 14],
   [4, 5, 6, 7, 11, 12, 13, 14],
   [2, 3, 4, 7, 9, 10, 11, 14],
   [8, 9, 10, 11, 12, 13, 14, 15]]

def supportParity (s : State) (support : List ℕ) : Bool :=
  support.foldl (fun parity q ↦ xor parity (s.val.testBit (q - 1))) false

def syndromeHeight (s : State) : ℕ :=
  (faceSupports.map (fun face ↦ if supportParity s face then 1 else 0)).sum

def Endpoint (s : State) : Prop :=
  supportParity s (List.range' 1 15) = true ∧
    cellSupports.all (fun cell ↦ !(supportParity s cell)) = true

instance instDecidableEndpoint (s : State) : Decidable (Endpoint s) :=
  inferInstanceAs (Decidable (_ ∧ _))

/-- Index q:Fin 15 flips paper-labelled qubit q+1. -/
def flip (s : State) (q : Fin 15) : State :=
  ⟨s.val ^^^ 2 ^ q.val,
    Nat.xor_lt_two_pow s.isLt (Nat.pow_lt_pow_right (by decide) q.isLt)⟩

def SingleBitStep (x y : State) : Prop := ∃ q : Fin 15, y = flip x q

def cutState : Fin 5 → State := ![0, 1, 4, 16, 16384]

def InCut (s : State) : Prop := ∃ r : Fin 5, s = cutState r

instance instDecidableInCut (s : State) : Decidable (InCut s) :=
  inferInstanceAs (Decidable (∃ r : Fin 5, s = cutState r))

theorem zero_in_cut : InCut 0 := ⟨0, rfl⟩

theorem cut_has_no_endpoint_certificate : ∀ r : Fin 5, ¬ Endpoint (cutState r) := by
  decide

/-- Only 5*15 local transitions are checked, rather than all finite paths. -/
theorem cut_boundary_certificate : ∀ r : Fin 5, ∀ q : Fin 15,
    InCut (flip (cutState r) q) ∨ 4 ≤ syndromeHeight (flip (cutState r) q) := by
  decide

theorem endpoint_outside_cut (s : State) (hs : Endpoint s) : ¬ InCut s := by
  rintro ⟨r, rfl⟩
  exact cut_has_no_endpoint_certificate r hs

theorem cut_boundary (x y : State) (hx : InCut x) (hxy : SingleBitStep x y)
    (hy : ¬ InCut y) : 4 ≤ syndromeHeight y := by
  obtain ⟨r, rfl⟩ := hx
  obtain ⟨q, rfl⟩ := hxy
  exact (cut_boundary_certificate r q).resolve_left hy

def AdmissiblePath (p : ℕ → State) (length : ℕ) : Prop :=
  p 0 = 0 ∧ Endpoint (p length) ∧
    ∀ k, k < length → SingleBitStep (p k) (p (k + 1))

/-- Every finite single-bit path from the vacuum to any specified endpoint
contains a state with at least four violated geometric face terms. -/
theorem every_path_peak_at_least_four (p : ℕ → State) (length : ℕ)
    (hp : AdmissiblePath p length) :
    ∃ k, k ≤ length ∧ 4 ≤ syndromeHeight (p k) := by
  apply finite_walk_cut_bound InCut SingleBitStep syndromeHeight 4 cut_boundary p length
  · rw [hp.1]
    exact zero_in_cut
  · exact endpoint_outside_cut _ hp.2.1
  · exact hp.2.2

/-- Successive masks for physical flips [1,2,3], then held at the endpoint. -/
def upperPath (k : ℕ) : State :=
  if k = 0 then 0 else if k = 1 then 1 else if k = 2 then 3 else 7

theorem upper_path_step_certificate : ∀ k : Fin 3,
    upperPath (k.val + 1) = flip (upperPath k.val) (k.castLE (by decide)) := by decide

theorem upper_path_heights_certificate : ∀ k : Fin 4,
    syndromeHeight (upperPath k.val) = (![0, 3, 4, 3] : Fin 4 → ℕ) k := by decide

theorem upper_path_height_bound_certificate : ∀ k : Fin 4,
    syndromeHeight (upperPath k.val) ≤ 4 := by decide

theorem upper_path_endpoint : Endpoint (upperPath 3) := by decide

theorem upper_path_admissible : AdmissiblePath upperPath 3 := by
  refine ⟨rfl, upper_path_endpoint, ?_⟩
  intro k hk
  exact ⟨(⟨k, hk⟩ : Fin 3).castLE (by decide), upper_path_step_certificate ⟨k, hk⟩⟩

def ReachesWithin (bound : ℕ) : Prop :=
  ∃ (length : ℕ) (p : ℕ → State), AdmissiblePath p length ∧
    ∀ k, k ≤ length → syndromeHeight (p k) ≤ bound

theorem reaches_within_four : ReachesWithin 4 := by
  refine ⟨3, upperPath, upper_path_admissible, ?_⟩
  intro k hk
  exact upper_path_height_bound_certificate ⟨k, Nat.lt_succ_of_le hk⟩

theorem any_reachable_bound_at_least_four (bound : ℕ) (hb : ReachesWithin bound) :
    4 ≤ bound := by
  obtain ⟨length, p, hp, hheight⟩ := hb
  obtain ⟨k, hk, hfour⟩ := every_path_peak_at_least_four p length hp
  exact Nat.le_trans hfour (hheight k hk)

noncomputable def minimaxBarrier : ℕ := by
  classical
  exact Nat.find (show ∃ bound, ReachesWithin bound from ⟨4, reaches_within_four⟩)

/-- Exact finite certificate result: the minimum possible peak is four. -/
theorem minimaxBarrier_eq_four : minimaxBarrier = 4 := by
  classical
  apply Nat.le_antisymm
  · exact Nat.find_min' (show ∃ bound, ReachesWithin bound from ⟨4, reaches_within_four⟩)
      reaches_within_four
  · exact any_reachable_bound_at_least_four _ (Nat.find_spec
      (show ∃ bound, ReachesWithin bound from ⟨4, reaches_within_four⟩))

end PC253
