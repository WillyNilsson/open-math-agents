import Algebra12820
import Coords12820
import Mathlib.Logic.Equiv.Option
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Option

namespace Minimum12820
open Function
universe u v
noncomputable section

def Data.restrict {A : Type u} (D : Data A) (p : A → Prop)
    (he : p D.e) (ho : ∀ x y, p x → p y → p (D.op x y))
    (hb : ∀ x, p (D.B x) ↔ p x) : Data {x // p x} where
  op x y := ⟨D.op x.val y.val, ho _ _ x.2 y.2⟩
  e := ⟨D.e,he⟩
  B := D.B.subtypePerm hb
  leftInj _ := fun _ _ h => Subtype.ext (D.leftInj _ (congrArg Subtype.val h))
  rightInj _ := fun _ _ h => Subtype.ext (D.rightInj _ (congrArg Subtype.val h))
  sq x := Subtype.ext (D.sq x)
  leftE x := Subtype.ext (D.leftE x)
  rightE x := Subtype.ext (D.rightE x)
  fixedE := Subtype.ext D.fixedE
  aut x y := Subtype.ext (D.aut x y)
  cyc x y := Subtype.ext (D.cyc x y)
  diag x := Subtype.ext (D.diag x)

def Data.transport {A : Type u} {H : Type v} (D : Data A) (f : H ≃ A) : Data H where
  op x y := f.symm (D.op (f x) (f y))
  e := f.symm D.e
  B := (f.trans D.B).trans f.symm
  leftInj x := fun y z h => f.injective (D.leftInj (f x) (f.symm.injective h))
  rightInj y := fun x z h => f.injective (D.rightInj (f y) (f.symm.injective h))
  sq x := by simp [D.sq]
  leftE x := by simp [D.leftE]
  rightE x := by simp [D.rightE]
  fixedE := by simp [D.fixedE]
  aut x y := by simp [D.aut]
  cyc x y := by simp [D.cyc]
  diag x := by simp [D.diag]

/-- Pass to the submagma fixed by the shortest nonidentity cycle length and
give all its nonidentity elements coordinates (cycle, phase). -/
theorem uniformModel {A : Type u} [Fintype A] [Nontrivial A] (D : Data A) :
    ∃ (r : ℕ) (_ : NeZero r) (I : Type u) (_ : Fintype I) (_ : Nonempty I)
      (W : Data (Option (I × ZMod r))),
      5 ≤ r ∧ 1 + Fintype.card I * r ≤ Fintype.card A ∧
      W.e = none ∧ (∀ i t, W.B (some (i,t)) = some (i,t+1)) := by
  classical
  let pred (n : ℕ) := ∃ x : A, x ≠ D.e ∧ minimalPeriod D.B x = n
  obtain ⟨v,hv⟩ := exists_ne D.e
  have ex : ∃ n, pred n := ⟨_,v,hv,rfl⟩
  let r := Nat.find ex
  obtain ⟨x,hx,heq⟩ := Nat.find_spec ex
  change minimalPeriod D.B x = r at heq
  have hpos : 0 < r := heq ▸ minimalPeriod_pos_of_mem_periodicPts (D.B.injective.mem_periodicPts x)
  let : NeZero r := ⟨hpos.ne'⟩
  have hr : 5 ≤ r := periodLarge D hx hpos (heq ▸ iterate_minimalPeriod (f := (⇑D.B)) (x := x))
  let p (a : A) := (⇑D.B)^[r] a = a
  have he : p D.e := (show IsFixedPt D.B D.e from D.fixedE).iterate r
  have ho (a b : A) (ha : p a) (hb : p b) : p (D.op a b) := by
    have map (k : ℕ) : (⇑D.B)^[k] (D.op a b) = D.op ((⇑D.B)^[k] a) ((⇑D.B)^[k] b) := by
      induction k with
      | zero => rfl
      | succ k ih => simpa only [iterate_succ_apply',ih] using D.aut ((⇑D.B)^[k] a) ((⇑D.B)^[k] b)
    exact (map r).trans (congrArg₂ D.op ha hb)
  have hb (a : A) : p (D.B a) ↔ p a := by
    change (⇑D.B)^[r] (D.B a) = D.B a ↔ _
    rw [(Function.Commute.refl (⇑D.B)).iterate_left r a]
    exact D.B.injective.eq_iff
  let H := {a : A // p a}
  let G : Data H := D.restrict p he ho hb
  let V := {a : H // a ≠ G.e}
  have hb' (a : H) : G.B a ≠ G.e ↔ a ≠ G.e := by rw [← G.fixedE,G.B.injective.ne_iff]; rw [G.fixedE]
  let g : Equiv.Perm V := G.B.subtypePerm hb'
  let inc (a : V) : A := a.val.val
  have inj : Injective inc := fun _ _ h => Subtype.ext (Subtype.ext h)
  have comm : Semiconj inc g D.B := fun _ => rfl
  have perEq (a : V) : minimalPeriod g a = r := by
    have iffper (k : ℕ) : IsPeriodicPt g k a ↔ IsPeriodicPt D.B k (inc a) := by
      change (⇑g)^[k] a = a ↔ (⇑D.B)^[k] (inc a) = inc a
      rw [← (comm.iterate_right k a)]
      exact inj.eq_iff.symm
    have ha : IsPeriodicPt g r a := (iffper _).2 a.val.property
    have hm : minimalPeriod g a = minimalPeriod D.B (inc a) := by
      apply Nat.dvd_antisymm
      · exact ((iffper _).2 (isPeriodicPt_minimalPeriod _ _)).minimalPeriod_dvd
      · exact ((iffper _).1 (isPeriodicPt_minimalPeriod _ _)).minimalPeriod_dvd
    apply le_antisymm (Nat.le_of_dvd hpos ha.minimalPeriod_dvd)
    rw [hm]
    exact Nat.find_min' ex ⟨inc a, fun h => a.2 (Subtype.ext h), rfl⟩
  have xfix : p x := by change (⇑D.B)^[r] x = x; rw [← heq]; exact iterate_minimalPeriod (f := (⇑D.B)) (x := x)
  have v0 : V := ⟨⟨x,xfix⟩, fun h => hx (congrArg Subtype.val h)⟩
  obtain ⟨I,inst,f,fstep⟩ := cyclicCoords g r perEq
  let : Fintype I := inst
  let q : Option (I × ZMod r) ≃ H := (Equiv.optionCongr f).trans (Equiv.optionSubtypeNe G.e)
  let W := G.transport q
  have hcard : Fintype.card (Option (I × ZMod r)) ≤ Fintype.card A :=
    Fintype.card_le_of_injective (fun a => (q a).val) (Subtype.val_injective.comp q.injective)
  refine ⟨r,inferInstance,I,inst,⟨(f.symm v0).1⟩,W,hr,?_,?_,?_⟩
  · simpa [Fintype.card_option,Fintype.card_prod,ZMod.card,Nat.add_comm] using hcard
  · apply q.injective
    change q (q.symm G.e) = q none
    rw [q.apply_symm_apply]; rfl
  · intro i t
    apply q.injective
    change q (q.symm (G.B (q (some (i,t))))) = q (some (i,t+1))
    rw [q.apply_symm_apply]
    exact (congrArg Subtype.val (fstep i t)).symm

end
end Minimum12820
