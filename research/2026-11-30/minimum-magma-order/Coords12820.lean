import Mathlib.GroupTheory.Perm.Cycle.Basic
import Mathlib.Dynamics.PeriodicPts.Lemmas
import Mathlib.Data.ZMod.Basic

namespace Minimum12820
open Function
noncomputable section
universe u
theorem cyclicCoords {V : Type u} [Finite V] (p : Equiv.Perm V) (r : ℕ) [NeZero r]
    (period : ∀ x : V, minimalPeriod p x = r) :
    ∃ (I : Type u) (_ : Fintype I) (f : I × ZMod r ≃ V),
      ∀ i t, f (i,t+1) = p (f (i,t)) := by
  classical
  let S := Equiv.Perm.SameCycle.setoid p
  let I := Quotient S
  let c : V → I := Quotient.mk S
  let f : I × ZMod r → V := fun z => (p ^ z.2.val) z.1.out
  have classEq (i : I) (t : ZMod r) : c (f (i,t)) = i := by
    calc
      c (f (i,t)) = c i.out := Quotient.sound Equiv.Perm.SameCycle.rfl.pow_left
      _ = i := Quotient.out_eq _
  have modEq (x : V) (n : ℕ) : (p ^ (n % r)) x = (p ^ n) x := by
    simp only [Equiv.Perm.coe_pow]
    rw [← period x]
    exact iterate_mod_minimalPeriod_eq
  have bij : Bijective f := by
    constructor
    · rintro ⟨i,a⟩ ⟨j,b⟩ h
      have he : i=j := (classEq i a).symm.trans ((congrArg c h).trans (classEq j b))
      subst j
      have hh : p^[a.val] i.out = p^[b.val] i.out := by simpa only [f, Equiv.Perm.coe_pow] using h
      have hlt (v : ZMod r) : v.val < minimalPeriod p i.out := by rw [period]; exact ZMod.val_lt _
      have eqval := (le_of_lt_minimalPeriod_of_iterate_eq (hlt a) hh).antisymm
        (le_of_lt_minimalPeriod_of_iterate_eq (hlt b) hh.symm)
      have : a=b := by simpa only [ZMod.natCast_zmod_val] using congrArg (fun k : ℕ => (k : ZMod r)) eqval
      simp [this]
    · intro x
      let i := c x
      have same : p.SameCycle i.out x := Quotient.exact (Quotient.out_eq i)
      obtain ⟨n, hn⟩ := same.exists_nat_pow_eq
      refine ⟨(i,(n : ZMod r)), ?_⟩
      simpa only [f, ZMod.val_natCast, modEq] using hn
  have : Finite I := Quotient.finite _
  refine ⟨I, Fintype.ofFinite _, Equiv.ofBijective f bij, ?_⟩
  intro i t
  change (p ^ (t + 1).val) i.out = p ((p ^ t.val) i.out)
  have hval : (t+1).val = (t.val+1)%r := by
    rw [← ZMod.val_natCast, Nat.cast_add, Nat.cast_one, ZMod.natCast_zmod_val]
  rw [hval, modEq, pow_succ']
  rfl

end
end Minimum12820
