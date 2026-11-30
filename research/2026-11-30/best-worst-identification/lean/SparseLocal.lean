import Sparse
import FourKernel
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Algebra.BigOperators.Ring.Finset

/-! Identifiability from literal four-item best/worst reports. A local chart
specifies the names of the four items and the index of the induced strict
order in FourKernel's verified list. If these charts preserve comparisons
of the full ranking, no population can mimic one supported on three ranks.
The item universe and the full rank type are arbitrary finite types. -/
noncomputable section
namespace BestWorstChoice.SparseLocal

open Finset SparseChoice
open FourKernel (Item Index Menu)

variable {α : Type*} [Fintype α]

/-- The mass of each local ranking, summing over all full rankings inducing it. -/
def push {β : Type*} [DecidableEq β] (ρ : α → β) (w : α → ℝ) (y : β) : ℝ :=
  ∑ x, if ρ x = y then w x else 0

theorem push_nonnegative {β : Type*} [DecidableEq β] (ρ : α → β) {w : α → ℝ}
    (hw : ∀ x, 0 ≤ w x) (y : β) : 0 ≤ push ρ w y := by
  exact Finset.sum_nonneg fun x _ => by split <;> simp [*]

private theorem push_expect {β : Type*} [Fintype β] [DecidableEq β]
    (ρ : α → β) (w : α → ℝ) (g : β → ℝ) :
    expect (push ρ w) g = expect w (fun x => g (ρ x)) := by
  classical
  unfold expect push
  simp_rw [Finset.sum_mul]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro x hx
  simp [ite_mul]

/-- Image support can only shrink under a restriction. The input weights
here may be signed; positivity is used for the competitor in the next lemma. -/
private theorem small_push (ρ : α → Index) (q : α → ℝ) (S : Finset α)
    (hS : S.card ≤ 3) (hq : ∀ z, z ∉ S → q z = 0) :
    (FourKernel.support (push ρ q)).card ≤ 11 := by
  classical
  have sub : FourKernel.support (push ρ q) ⊆ S.image ρ := by
    intro i hi
    by_contra hn
    have hzero : ∀ x, (if ρ x = i then q x else 0) = 0 := by
      intro x
      split
      next eq => exact hq x (fun hx => hn (Finset.mem_image.mpr ⟨x,hx,eq⟩))
      next => rfl
    have hpush : push ρ q i = 0 := by simp [push,hzero]
    exact (Finset.mem_filter.mp hi).2 hpush
  have hc := (Finset.card_le_card sub).trans (Finset.card_image_le (f := ρ))
  omega

/-- The observation matrix here is the actual best/worst response of each
of the 24 strict four-item orders on each of the 16 menu masks. -/
theorem local_law (ρ : α → Index) (p q : α → ℝ) (hp : ∀ x, 0 ≤ p x)
    (S : Finset α) (hS : S.card ≤ 3) (hq : ∀ z, z ∉ S → q z = 0)
    (obs : ∀ (m : Menu) (a b : Item), a ≠ b →
      FourKernel.weight (push ρ p) m a b = FourKernel.weight (push ρ q) m a b) :
    push ρ p = push ρ q :=
  (FourKernel.identify_eleven _ _ (small_push ρ q S hS hq)
    (push_nonnegative ρ hp) (fun m a b hab => (obs m a b hab).symm)).symm

/-- Comparison of the two named items within a literal four-item order. -/
def earlier (a b : Item) (r : Index) : Bool :=
  decide ((FourKernel.rank r).idxOf a < (FourKernel.rank r).idxOf b)

abbrev Quad (I : Type*) := {U : Finset I // U.card = 4}
abbrev LocalItem {I : Type*} (U : Quad I) := {x : I // x ∈ U.val}

/-- Any two comparisons use at most four items, regardless of overlaps or
repeated operands. A four-item chart containing every operand always exists. -/
private theorem contains_four {I : Type*} [Fintype I] [DecidableEq I]
    (hn : 4 ≤ Fintype.card I) (a b c d : I) :
    ∃ U : Quad I, a ∈ U.val ∧ b ∈ U.val ∧ c ∈ U.val ∧ d ∈ U.val := by
  let s : Finset I := {a,b,c,d}
  have hs : s.card ≤ 4 := Finset.card_le_four
  obtain ⟨u,hu,_,hcard⟩ := Finset.exists_subsuperset_card_eq
    (Finset.subset_univ s) hs (by simpa using hn)
  exact ⟨⟨u,hcard⟩,hu (by simp [s]),hu (by simp [s]),hu (by simp [s]),hu (by simp [s])⟩

/-- Full linking theorem. The full-state representation is arbitrary.
Its ordered item comparisons separate states, and each named local ranking
reports those same comparisons. Only equality of total mass and equality
of the actual best/worst reports on the four-item charts are observed. -/
theorem identify_from_four_item_reports {I : Type*} [Fintype I] [DecidableEq I]
    (hn : 4 ≤ Fintype.card I)
    (cmp : I → I → α → Bool)
    (separates : ∀ x y : α, x ≠ y → ∃ a b : I, cmp a b x ≠ cmp a b y)
    (name : ∀ U : Quad I, LocalItem U ≃ Item) (ρ : Quad I → α → Index)
    (restriction : ∀ (U : Quad I) (a b : LocalItem U) (x : α),
      cmp a.val b.val x = earlier (name U a) (name U b) (ρ U x))
    (p q : α → ℝ) (hp : ∀ x, 0 ≤ p x) (mass : (∑ x, p x) = ∑ x, q x)
    (S : Finset α) (hS : S.card ≤ 3) (hq : ∀ z, z ∉ S → q z = 0)
    (obs : ∀ (U : Quad I) (m : Menu) (a b : Item), a ≠ b →
      FourKernel.weight (push (ρ U) p) m a b = FourKernel.weight (push (ρ U) q) m a b) :
    p = q := by
  classical
  let F : Set (α → Bool) := {f | ∃ a b : I, f = cmp a b}
  have laws (U : Quad I) : push (ρ U) p = push (ρ U) q :=
    local_law (ρ U) p q hp S hS hq (obs U)
  have paired (a b c d : I) :
      expect p (prodBit (cmp a b) (cmp c d)) = expect q (prodBit (cmp a b) (cmp c d)) := by
    obtain ⟨U,ha,hb,hc,hd⟩ := contains_four hn a b c d
    let A : LocalItem U := ⟨a,ha⟩
    let B : LocalItem U := ⟨b,hb⟩
    let C : LocalItem U := ⟨c,hc⟩
    let D : LocalItem U := ⟨d,hd⟩
    let score : Index → ℝ := prodBit (earlier (name U A) (name U B))
      (earlier (name U C) (name U D))
    have pulled : prodBit (cmp a b) (cmp c d) = fun x => score (ρ U x) := by
      funext x
      change (if cmp a b x then (1 : ℝ) else 0) * (if cmp c d x then (1 : ℝ) else 0) = _
      rw [show cmp a b x = _ from restriction U A B x,
          show cmp c d x = _ from restriction U C D x]
      rfl
    rw [pulled, ←push_expect (ρ U) p score, ←push_expect (ρ U) q score, laws U]
  apply identify_sparse (F := F) hp _ _ S hS hq
  · refine ⟨mass,?_,?_⟩
    · rintro f ⟨a,b,rfl⟩
      have eq : prodBit (cmp a b) (cmp a b) = bit (cmp a b) := by
        funext x
        cases he : cmp a b x <;> simp [prodBit,bit,he]
      simpa [eq] using paired a b a b
    · rintro f ⟨a,b,rfl⟩ g ⟨c,d,rfl⟩
      exact paired a b c d
  · intro x y hxy
    obtain ⟨a,b,hbit⟩ := separates x y hxy
    exact ⟨cmp a b,⟨a,b,rfl⟩,hbit⟩

end BestWorstChoice.SparseLocal

#print axioms BestWorstChoice.SparseLocal.local_law
#print axioms BestWorstChoice.SparseLocal.identify_from_four_item_reports
