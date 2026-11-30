import SparseLocal
import Mathlib.Tactic.FinCases
import Mathlib.Data.Finite.Prod

/-! A fully specified state space of all strict linear rankings. Canonical
four-item restrictions are computed from the six comparison bits by a
finite kernel-checked decision table. -/
noncomputable section
namespace BestWorstChoice.RankingIdentification

open Finset
open FourKernel (Index Item Menu)
open SparseLocal (Quad LocalItem earlier push)

structure Strict {I : Type*} (r : I → I → Bool) : Prop where
  diagonal : ∀ a, r a a = false
  opposite : ∀ a b, a ≠ b → r b a = !r a b
  transitive : ∀ a b c, r a b = true → r b c = true → r a c = true

abbrev Order (I : Type*) := {r : I → I → Bool // Strict r}

noncomputable instance orderFintype {I : Type*} [Fintype I] : Fintype (Order I) :=
  Fintype.ofFinite _

private def six (v w x y z t : Bool) (i j : Item) : Bool :=
  match i.val, j.val with
  | 0,1 => v | 0,2 => w | 0,3 => x | 1,2 => y | 1,3 => z | 2,3 => t
  | 1,0 => !v | 2,0 => !w | 3,0 => !x | 2,1 => !y | 3,1 => !z | 3,2 => !t
  | _,_ => false

private def packed (v w x y z t : Bool) : Nat :=
  v.toNat + 2*w.toNat + 4*x.toNat + 8*y.toNat + 16*z.toNat + 32*t.toNat
private def witness (v w x y z t : Bool) : Index :=
  ([23, 22, 0, 19, 0, 0, 0, 5, 21, 0, 20, 18, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 11, 0, 10, 0, 0, 0, 7, 1, 17, 16, 0, 0, 0, 13, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 15, 0, 0, 0, 14, 12, 0, 2, 9, 0, 0, 0, 8, 0, 6, 0] : List Index).getD (packed v w x y z t) 0

set_option maxRecDepth 25000 in
set_option maxHeartbeats 5000000 in
private theorem four_decision : ∀ v w x y z t : Bool,
    (∀ i j k : Item, six v w x y z t i j = true → six v w x y z t j k = true →
      six v w x y z t i k = true) →
    ∀ i j : Item, earlier i j (witness v w x y z t) = six v w x y z t i j := by decide

private def indexOf (L : Item → Item → Bool) : Index :=
  witness (L 0 1) (L 0 2) (L 0 3) (L 1 2) (L 1 3) (L 2 3)

private theorem indexOf_correct (L : Item → Item → Bool) (hL : Strict L) (i j : Item) :
    earlier i j (indexOf L) = L i j := by
  have reads : six (L 0 1) (L 0 2) (L 0 3) (L 1 2) (L 1 3) (L 2 3) = L := by
    funext a b
    fin_cases a <;> fin_cases b <;>
      first | rfl | exact (hL.diagonal _).symm | exact (hL.opposite _ _ (by decide)).symm
  have ht : ∀ i j k : Item,
      six (L 0 1) (L 0 2) (L 0 3) (L 1 2) (L 1 3) (L 2 3) i j = true →
      six (L 0 1) (L 0 2) (L 0 3) (L 1 2) (L 1 3) (L 2 3) j k = true →
      six (L 0 1) (L 0 2) (L 0 3) (L 1 2) (L 1 3) (L 2 3) i k = true := by
    rw [reads]; exact hL.transitive
  simpa only [indexOf,reads] using four_decision _ _ _ _ _ _ ht i j

variable {I : Type*} [Fintype I] [DecidableEq I]

/-- Any labeling of each four-element set by Fin 4 suffices. This choice
makes the public observation model depend only on the item type. -/
def name (U : Quad I) : LocalItem U ≃ Item :=
  Fintype.equivFinOfCardEq (by simpa using U.property)

def localComparison (U : Quad I) (r : Order I) (i j : Item) : Bool :=
  r.val ((name U).symm i).val ((name U).symm j).val

omit [Fintype I] [DecidableEq I] in
private theorem localStrict (U : Quad I) (r : Order I) : Strict (localComparison U r) := by
  refine ⟨fun i => r.property.diagonal _, ?_, fun i j k => r.property.transitive _ _ _⟩
  intro i j hij
  apply r.property.opposite
  intro h
  exact hij ((name U).symm.injective (Subtype.ext h))

def restrictOrder (U : Quad I) (r : Order I) : Index := indexOf (localComparison U r)

omit [Fintype I] [DecidableEq I] in
theorem restrictOrder_comparison (U : Quad I) (a b : LocalItem U) (r : Order I) :
    r.val a.val b.val = earlier (name U a) (name U b) (restrictOrder U r) := by
  rw [restrictOrder,indexOf_correct _ (localStrict U r)]
  simp [localComparison]

/-- Literal observed probability of one best/worst outcome in a menu on
a named four-item set; mask bits select the available alternatives. -/
def report (w : Order I → ℝ) (U : Quad I) (menu : Menu) (a b : Item) : ℝ :=
  FourKernel.weight (push (restrictOrder U) w) menu a b

/-- For every finite set of at least four alternatives, all the best/worst
reports from four-item sets and their submenus identify any distribution
of support size at most three against every nonnegative competitor. -/
theorem identify_rankings (hn : 4 ≤ Fintype.card I) (p q : Order I → ℝ)
    (hp : ∀ r, 0 ≤ p r) (mass : (∑ r, p r) = ∑ r, q r)
    (S : Finset (Order I)) (hS : S.card ≤ 3)
    (support_q : ∀ r, r ∉ S → q r = 0)
    (reports_agree : ∀ (U : Quad I) (m : Menu) (a b : Item), a ≠ b →
      report p U m a b = report q U m a b) : p = q := by
  apply SparseLocal.identify_from_four_item_reports hn (fun a b r => r.val a b)
    _ name restrictOrder restrictOrder_comparison p q hp mass S hS support_q reports_agree
  intro r s hrs
  by_contra! h
  exact hrs (Subtype.ext (funext (fun a => funext (fun b => h a b))))

end BestWorstChoice.RankingIdentification

#print axioms BestWorstChoice.RankingIdentification.restrictOrder_comparison
#print axioms BestWorstChoice.RankingIdentification.identify_rankings
