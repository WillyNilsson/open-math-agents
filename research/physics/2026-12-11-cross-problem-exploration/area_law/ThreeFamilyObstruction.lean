import Mathlib.Data.ZMod.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic

/-
Exact finite check of the established four-qutrit absolutely maximally entangled
state obtained from the Cleve--Gottesman--Lo three-qutrit secret-sharing code.
The integers below are unnormalized reduced-density-matrix entries; divide by
9 for the normalized state. This file does not formalize von Neumann entropy,
the higher-dimensional area law, or a physical ground-state construction.
-/

namespace CrossProblemExploration.ThreeFamily

abbrev Q := ZMod 3
abbrev Pair := Q × Q
abbrev Quad := Q × Q × Q × Q

def amplitude (x : Quad) : ℕ :=
  if x.2.2.1 = x.1 + x.2.1 ∧ x.2.2.2 = x.1 + 2 * x.2.1 then 1 else 0

def normSq : ℕ :=
  ∑ a : Q, ∑ b : Q, ∑ c : Q, ∑ d : Q, amplitude (a,b,c,d) ^ 2

def gram01 (i j : Pair) : ℕ :=
  ∑ c : Q, ∑ d : Q, amplitude (i.1,i.2,c,d) * amplitude (j.1,j.2,c,d)

def gram02 (i j : Pair) : ℕ :=
  ∑ b : Q, ∑ d : Q, amplitude (i.1,b,i.2,d) * amplitude (j.1,b,j.2,d)

def gram03 (i j : Pair) : ℕ :=
  ∑ b : Q, ∑ c : Q, amplitude (i.1,b,c,i.2) * amplitude (j.1,b,c,j.2)

def gram12 (i j : Pair) : ℕ :=
  ∑ a : Q, ∑ d : Q, amplitude (a,i.1,i.2,d) * amplitude (a,j.1,j.2,d)

def gram13 (i j : Pair) : ℕ :=
  ∑ a : Q, ∑ c : Q, amplitude (a,i.1,c,i.2) * amplitude (a,j.1,c,j.2)

def gram23 (i j : Pair) : ℕ :=
  ∑ a : Q, ∑ b : Q, amplitude (a,b,i.1,i.2) * amplitude (a,b,j.1,j.2)

set_option maxRecDepth 10000
set_option maxHeartbeats 10000000

theorem normalization : normSq = 9 := by decide

theorem marginal01 : ∀ i j : Pair, gram01 i j = if i = j then 1 else 0 := by decide
theorem marginal02 : ∀ i j : Pair, gram02 i j = if i = j then 1 else 0 := by decide
theorem marginal03 : ∀ i j : Pair, gram03 i j = if i = j then 1 else 0 := by decide
theorem marginal12 : ∀ i j : Pair, gram12 i j = if i = j then 1 else 0 := by decide
theorem marginal13 : ∀ i j : Pair, gram13 i j = if i = j then 1 else 0 := by decide
theorem marginal23 : ∀ i j : Pair, gram23 i j = if i = j then 1 else 0 := by decide

/-- Pure-state entropy bookkeeping for three families. This identity is
algebraic; the interpretation of the supplied real numbers as entropies is
proved in the companion written argument. -/
theorem three_family_identity
    (sB s0 s1 s2 s01 s02 s12 : ℝ) :
    (sB + s0 - s12) + (sB + s1 - s02) + (sB + s2 - s01) =
      2 * sB + (s0 + s1 + s2 - sB) - (s01 + s02 + s12 - 2 * sB) := by
  ring

/-- The entropy values furnished by the exact state give zero individual
mutual information and positive exterior entropy for every positive scale. -/
theorem entropy_pattern_obstructs (h : ℝ) (hh : 0 < h) :
    (h + h - 2 * h = 0) ∧
    ¬ (h ≤ ((h + h - 2 * h) + (h + h - 2 * h) + (h + h - 2 * h)) / 2) := by
  constructor <;> linarith

end CrossProblemExploration.ThreeFamily
