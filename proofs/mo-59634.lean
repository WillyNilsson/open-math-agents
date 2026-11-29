import OMAStatements.S_mo_59634
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Linarith

open MeasureTheory Set OMA.S_mo_59634

namespace OMA.P_mo_59634

def firstCoordinate : Fin 1 ↪ Fin 3 :=
  ⟨fun _ => 0, fun _ _ _ => Subsingleton.elim _ _⟩

theorem diagonal_iff (x : Fin 3 → ℝ) :
    OMA.S_mo_59634.Balanced (id : Fin 3 → Fin 3) x ↔ ∀ i, x i = x 0 := by
  have hh (b : Fin 3) :
      (Finset.univ.filter (fun i : Fin 3 => id i = b)) = {b} := by ext; simp
  simp only [OMA.S_mo_59634.Balanced, hh, Finset.sum_singleton]
  constructor
  · intro h i
    have h₁ := h 1
    have h₂ := h 2
    change x 0 = x 1 at h₁
    change x 1 = x 2 at h₂
    fin_cases i
    · rfl
    · exact h₁.symm
    · exact h₂.symm.trans h₁.symm
  · intro h i
    exact (h _).trans (h _).symm

theorem singletonChart : FreeCoordinates (id : Fin 3 → Fin 3) firstCoordinate := by
  change ∀ y : Fin 1 → ℝ, ∃! x : Fin 3 → ℝ, OMA.S_mo_59634.Balanced (id : Fin 3 → Fin 3) x ∧ ∀ i, x (firstCoordinate i) = y i
  intro y
  refine ⟨fun _ => y 0, ⟨(diagonal_iff _).2 (fun _ => rfl), ?_⟩, ?_⟩
  · intro i
    exact congrArg y (Subsingleton.elim _ _)
  · intro x hx
    funext i
    exact ((diagonal_iff x).1 hx.1 i).trans (hx.2 0)

theorem singletonVolume : partitionVolume (id : Fin 3 → Fin 3) firstCoordinate = 1 := by
  unfold partitionVolume
  have hset : {y : Fin 1 → ℝ | ∃ x : Fin 3 → ℝ, OMA.S_mo_59634.Balanced (id : Fin 3 → Fin 3) x ∧
      (∀ i, x i ∈ Icc 0 1) ∧ ∀ i, x (firstCoordinate i) = y i} =
      Icc (fun _ : Fin 1 => (0 : ℝ)) (fun _ => 1) := by
    ext y
    constructor
    · rintro ⟨x, _, hmem, hval⟩
      exact ⟨fun i => (hval i) ▸ (hmem (firstCoordinate i)).1,
        fun i => (hval i) ▸ (hmem (firstCoordinate i)).2⟩
    · intro h
      refine ⟨fun _ => y 0, (diagonal_iff _).2 (fun _ => rfl), fun _ => ⟨h.1 0, h.2 0⟩, ?_⟩
      intro i
      exact congrArg y (Subsingleton.elim _ _)
  rw [hset]
  change (volume (Icc (fun _ : Fin 1 => (0 : ℝ)) (fun _ => 1))).toReal = 1
  rw [Real.volume_Icc_pi_toReal (fun _ => by norm_num)]
  simp

end OMA.P_mo_59634

open OMA.P_mo_59634

theorem OMA.disproof : ¬ (type_of% @OMA.S_mo_59634.main) := by
  intro h
  have claimed := h 3 3 (by decide) (by decide) id Function.surjective_id firstCoordinate singletonChart
  rw [singletonVolume] at claimed
  norm_num at claimed
  have hp : 0 < Real.pi * 3 := by linarith [Real.pi_pos]
  have hbad := (div_le_iff₀ hp).1 claimed
  linarith [Real.pi_lt_four]
