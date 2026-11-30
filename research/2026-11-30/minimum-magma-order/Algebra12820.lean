import Mathlib.Data.Fintype.Card
import Mathlib.Dynamics.PeriodicPts.Lemmas
import Mathlib.GroupTheory.Perm.Cycle.Basic
import Mathlib.Tactic.IntervalCases

namespace Minimum12820
open Function

/-- The structure forced by E12820 on a nonempty finite magma. -/
structure Data (A : Type*) where
  op : A → A → A
  e : A
  B : Equiv.Perm A
  leftInj (x : A) : Injective (op x)
  rightInj (x : A) : Injective (fun a => op a x)
  sq (x : A) : op x x = e
  leftE (x : A) : op e x = x
  rightE (x : A) : op x e = B x
  fixedE : B e = e
  aut (x y : A) : B (op x y) = op (B x) (B y)
  cyc (x y : A) : op y (op x y) = B x
  diag (x : A) : B (op x (B x)) = x

noncomputable def fromLaw {A : Type*} [Finite A] (op : A → A → A) (o : A)
    (law : ∀ x y z, x = op y (op (op x (op x (op z z))) y)) : Data A := by
  let e := op o o
  let P := fun x => op x (op x e)
  have eqn (x y : A) : op y (op (P x) y) = x := (law x y o).symm
  have Linj (y : A) : Injective (op y) :=
    Finite.injective_iff_surjective.mpr fun x => ⟨_, eqn x y⟩
  have Pinj : Injective P := by
    intro x y h
    calc
      x = op o (op (P x) o) := (eqn _ _).symm
      _ = op o (op (P y) o) := by rw [h]
      _ = y := eqn _ _
  have Psur := Finite.injective_iff_surjective.mp Pinj
  have Rinj (y : A) : Injective (fun a => op a y) := by
    intro a b hab
    obtain ⟨i, rfl⟩ := Psur a
    obtain ⟨j, rfl⟩ := Psur b
    have hij : i = j := by simpa only [eqn] using congrArg (op y) hab
    rw [hij]
  have sq (z : A) : op z z = e := by
    apply Linj o; apply Linj o; apply Rinj o; apply Linj o
    exact (law o o z).symm.trans (law o o o)
  let b := Equiv.ofBijective (fun x => op x e) ⟨Rinj e, Finite.injective_iff_surjective.mp (Rinj e)⟩
  have cyc (x y : A) : op y (op x y) = b x := by
    obtain ⟨z, hz⟩ := Psur x
    calc
      op y (op x y) = z := by rw [← hz, eqn]
      _ = op x (op x x) := by rw [← hz]; exact (eqn z (P z)).symm
      _ = b x := by rw [sq]; rfl
  have leftE (x : A) : op e x = x := by
    obtain ⟨z, rfl⟩ := b.surjective x
    exact cyc z e
  have aut (x y : A) : b (op x y) = op (b x) (b y) := by
    calc
      b (op x y) = op (b x) (op (op x y) (b x)) := (cyc _ _).symm
      _ = op (b x) (b y) := by rw [← cyc x y, cyc y (op x y), cyc x y]
  refine ⟨op,e,b,Linj,Rinj,sq,leftE,(fun _ => rfl),?_,aut,cyc,?_⟩
  · exact sq e
  · intro x
    change b (P x) = x
    exact (cyc (P x) o).symm.trans (eqn x o)

theorem fixedOnly {A} (D : Data A) {x : A} (h : D.B x = x) : x = D.e := by
  apply D.leftInj x
  rw [D.sq, D.rightE, h]
  exact ((D.diag x).symm.trans (by rw [h, D.sq, D.fixedE])).symm

theorem periodLarge {A} (D : Data A) {x : A} (hne : x ≠ D.e)
    {k : ℕ} (hk : 0 < k) (h : (⇑D.B)^[k] x = x) : 5 ≤ k := by
  by_contra! hk'
  interval_cases k
  · exact hne (fixedOnly D (by simpa using h))
  · have hh : D.B (D.B x) = x := by simpa only [iterate_succ_apply',iterate_zero_apply] using h
    have key : D.op x (D.B x) = D.B x := D.B.injective ((D.diag x).trans hh.symm)
    have := (D.rightInj (D.B x)) (key.trans (D.leftE _).symm)
    exact hne this
  · have hh : D.B (D.B (D.B x)) = x := by simpa only [iterate_succ_apply',iterate_zero_apply] using h
    have key : D.op x (D.B x) = D.B (D.B x) := D.B.injective ((D.diag x).trans hh.symm)
    have A := D.cyc x (D.B x)
    rw [key, ← D.aut, key, hh] at A
    exact hne (fixedOnly D A.symm)
  · have hh : D.B (D.B (D.B (D.B x))) = x := by simpa only [iterate_succ_apply',iterate_zero_apply] using h
    have key : D.op x (D.B x) = D.B (D.B (D.B x)) := D.B.injective ((D.diag x).trans hh.symm)
    have h₁ := D.cyc x (D.B x)
    rw [key] at h₁
    have h₂ := D.cyc (D.B x) (D.B (D.B (D.B x)))
    rw [h₁] at h₂
    have h₃ := congrArg D.B (congrArg D.B h₁)
    simp only [D.aut, hh] at h₃
    rw [h₂] at h₃
    exact hne (fixedOnly D (D.B.injective (D.B.injective h₃.symm)))

end Minimum12820
