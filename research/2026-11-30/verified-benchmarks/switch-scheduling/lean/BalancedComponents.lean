import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.Data.Quot
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Data.Real.Basic

/-! Two observations of a common list of weighted terms. For a permutation schedule,
each term selects one cell from each of the two specified lines. Label the term
by the pair of selected cells. Parallel edges are allowed. -/
noncomputable section
open Classical
namespace ScheduleBound

variable {L R E : Type} (a : E → L) (b : E → R)

/-- One elementary relation for every term. Quotienting generates all the
symmetric, reflexive, and transitive identifications, i.e. components. -/
def edge (x y : L ⊕ R) : Prop :=
  ∃ e, x = Sum.inl (a e) ∧ y = Sum.inr (b e)

abbrev Component := Quot (edge a b)
abbrev component (v : L ⊕ R) : Component a b := Quot.mk _ v

theorem ends (e : E) : component a b (Sum.inl (a e)) = component a b (Sum.inr (b e)) :=
  Quot.sound ⟨e,rfl,rfl⟩

/-- Record a potential difference per edge and a reference potential per component. -/
def measurements : ((L ⊕ R) → ℚ) →ₗ[ℚ] ((E → ℚ) × (Component a b → ℚ)) where
  toFun f := (fun e => f (Sum.inl (a e)) - f (Sum.inr (b e)), fun c => f c.out)
  map_add' f g := by
    apply Prod.ext
    · funext e; simp; ring
    · rfl
  map_smul' c f := by
    apply Prod.ext
    · funext e; simp; ring
    · rfl

theorem measurements_injective : Function.Injective (measurements a b) := by
  intro f g h
  let d : (L ⊕ R) → ℚ := fun v => f v - g v
  have along : ∀ v w, edge a b v w → d v = d w := by
    rintro _ _ ⟨e,rfl,rfl⟩
    have he := congrArg (fun z : (E → ℚ) × (Component a b → ℚ) => z.1 e) h
    change f (.inl (a e)) - f (.inr (b e)) = g (.inl (a e)) - g (.inr (b e)) at he
    change f _ - g _ = f _ - g _
    linarith
  let p : Component a b → ℚ := Quot.lift d along
  funext v
  have same := congrArg p (Quot.out_eq (component a b v))
  have hz := congrArg (fun z : (E → ℚ) × (Component a b → ℚ) => z.2 (component a b v)) h
  change f (component a b v).out = g (component a b v).out at hz
  change f _ - g _ = f v - g v at same
  linarith

/-- An arbitrary (possibly repeated) list of edges needs at least V-C terms. -/
theorem edge_count [Fintype L] [Fintype R] [Fintype E] :
    Fintype.card L + Fintype.card R ≤ Fintype.card E + Nat.card (Component a b) := by
  classical
  let _ := Fintype.ofFinite (Component a b)
  have h := LinearMap.finrank_le_finrank_of_injective (measurements_injective a b)
  simpa only [Module.finrank_prod, Module.finrank_pi, Fintype.card_sum, Nat.card_eq_fintype_card] using h

/-- Both lines assign exactly the same mass to every component, with arbitrary
real-valued term weights. This formula reads each line after grouping its terms. -/
theorem balanced [Fintype E] (w : E → ℝ) (c : Component a b) :
    ∑ e, (if component a b (Sum.inl (a e)) = c then w e else 0) =
    ∑ e, (if component a b (Sum.inr (b e)) = c then w e else 0) := by
  classical
  simp_rw [ends a b]

/-- The displayed cell margins are formed by adding the weights of the terms in
that cell. Summing such margins over one component agrees with summing its terms. -/
theorem regroup {S C T : Type} [Fintype S] [Fintype T] [DecidableEq S] [DecidableEq C]
    (cell : T → S) (cls : S → C) (w : T → ℝ) (c : C) :
    (∑ s, if cls s = c then (∑ t, if cell t = s then w t else 0) else 0) =
    (∑ t, if cls (cell t) = c then w t else 0) := by
  classical
  have move (s : S) :
      (if cls s = c then (∑ t, if cell t = s then w t else 0) else 0) =
      ∑ t, if cls s = c then (if cell t = s then w t else 0) else 0 := by
    by_cases hs : cls s = c <;> simp [hs]
  simp_rw [move]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro t _
  calc
    _ = ∑ s, if cell t = s then (if cls (cell t) = c then w t else 0) else 0 := by
      apply Finset.sum_congr rfl
      intro s _
      by_cases hs : cell t = s
      · subst s; simp
      · simp [hs]
    _ = _ := by simp

/-- The cost-cover argument used by direct and branch-leaf certificates.
If every part of a finite partition costs at least one scaled unit,
the sum of the vertex charges bounds the number of parts. -/
theorem component_charge {V C : Type} [Fintype V] [Fintype C] [DecidableEq C]
    (cls : V → C) (cost : V → ℕ) (den : ℕ)
    (per : ∀ c, den ≤ ∑ v, if cls v = c then cost v else 0) :
    Fintype.card C * den ≤ ∑ v, cost v := by
  calc
    _ = ∑ _c : C, den := by simp
    _ ≤ ∑ c : C, ∑ v, if cls v = c then cost v else 0 :=
      Finset.sum_le_sum (fun c _ => per c)
    _ = _ := by rw [Finset.sum_comm]; simp

end ScheduleBound
#print axioms ScheduleBound.edge_count
#print axioms ScheduleBound.balanced

#print axioms ScheduleBound.component_charge

#print axioms ScheduleBound.regroup
