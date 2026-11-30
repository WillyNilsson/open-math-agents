import JudgeProblem
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Data.Rat.Cast.Order

namespace submission

-- The rational model was given by Bruno Le Floch on 9 November 2025.
-- Splitting at zero and at x gives the same operation with disjoint branches.
def f (x y : ℚ) : ℚ :=
  if x ≤ 0 then y - x else
  if y ≤ 0 then y - x / 2 else
  if y ≤ x then (y - x) / 2 else y - x

def b (x : ℚ) : ℚ := if x ≤ 0 then -x else -x / 2
def q (x : ℚ) : ℚ := if x ≤ 0 then -2 * x else -x

set_option maxHeartbeats 5000000 in
theorem two (x y : ℚ) : f y (f x y) = b x := by
  unfold f b
  repeat' first | linarith | split

set_option maxHeartbeats 10000000 in
theorem three (x y : ℚ) : f y (f x (f x y)) = q x := by
  unfold f q
  repeat' first | linarith | split

theorem cancel (x : ℚ) : b (q x) = x := by
  unfold b q
  repeat' first | linarith | split


theorem diag (z : ℚ) : f z z = 0 := by
  unfold f
  repeat' first | linarith | split

theorem atZero (z : ℚ) : f z 0 = b z := by
  unfold f b
  repeat' first | linarith | split

/-- Coordinate on the rational number line. -/
structure Point where
  value : ℚ

def model : Magma Point := ⟨fun x y => ⟨f x.value y.value⟩⟩

theorem holds : @EquationLHS Point model := by
  intro x y z
  suffices h : x.value = (f (f y.value (f x.value (f x.value y.value))) (f z.value z.value)) by
    cases x
    exact congrArg Point.mk h
  rw [diag, three, atZero, cancel]

theorem fails : ¬@EquationRHS Point model := by
  intro h
  have bad := congrArg Point.value (h ⟨0⟩ ⟨1⟩ ⟨0⟩)
  change (0 : ℚ) = (f 1 (f 0 (f 0 (f 1 (f 0 0))))) at bad
  norm_num [f] at bad

end submission

open submission in
def submission : Goal := ⟨Point, model, holds, fails⟩
