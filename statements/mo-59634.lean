import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Logic.Equiv.Fin.Rotate
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic

/-!
# Lower bound on the volume of certain polytopes

Formalization of the displayed conjecture in the MathOverflow question posted
by ght on March 26, 2011 and updated on April 4.
Source: https://mathoverflow.net/questions/59634/lower-bound-on-the-volume-of-certain-polytopes
Original question text: ght on MathOverflow, CC BY-SA 3.0.
Formalization: @WillyNilsson.

The predecessor is taken cyclically (position 0 follows position n-1 in
zero-based indexing). The statement quantifies over each valid choice of free
coordinates and uses Lebesgue measure in those coordinates, as in the question.
-/

open MeasureTheory Set

namespace OMA.S_mo_59634

/-- A surjective map from the cyclically ordered positions to the block labels
specifies a partition. The incoming and outgoing sums must agree in each block. -/
def Balanced {n k : ℕ} (block : Fin n → Fin k) (x : Fin n → ℝ) : Prop :=
  ∀ b, ∑ i ∈ Finset.univ.filter (fun i => block i = b), x ((finRotate n).symm i) =
    ∑ i ∈ Finset.univ.filter (fun i => block i = b), x i

/-- Specifying the selected free coordinates gives exactly one balanced vector. -/
def FreeCoordinates {n k : ℕ} (block : Fin n → Fin k)
    (j : Fin (n + 1 - k) ↪ Fin n) : Prop :=
  ∀ y : Fin (n + 1 - k) → ℝ, ∃! x : Fin n → ℝ, Balanced block x ∧ ∀ i, x (j i) = y i

/-- Ordinary Lebesgue volume in the free coordinates, as specified in the question. -/
noncomputable def partitionVolume {n k : ℕ} (block : Fin n → Fin k)
    (j : Fin (n + 1 - k) ↪ Fin n) : ℝ :=
  volume.real {y : Fin (n + 1 - k) → ℝ |
    ∃ x : Fin n → ℝ, Balanced block x ∧ (∀ i, x i ∈ Icc 0 1) ∧ ∀ i, x (j i) = y i}

/-- The displayed conjecture in the 2011 MathOverflow question. -/
theorem main :
  ∀ (n k : ℕ), 0 < n → 0 < k → ∀ block : Fin n → Fin k, Function.Surjective block →
    ∀ j : Fin (n + 1 - k) ↪ Fin n, FreeCoordinates block j →
    (6 * ((k : ℝ) - 1) / (Real.pi * n)) ^ (((k : ℝ) - 1) / 2) ≤ partitionVolume block j := by
  sorry

end OMA.S_mo_59634
