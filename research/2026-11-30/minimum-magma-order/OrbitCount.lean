import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Sigma
import Mathlib.Data.ZMod.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Abel
import Mathlib.Tactic.Ring

namespace Minimum12820
open scoped BigOperators

def orbitStep {I : Type*} {r : ℕ} (u : ZMod r) : Option (I × ZMod r) → Option (I × ZMod r)
  | none => none
  | some (i,t) => some (i,t+u)

private def phase2 {I : Type*} {r : ℕ} : Option (I × ZMod r) → ZMod r
  | none => 0
  | some (_, t) => t + t

private theorem step_add {I : Type*} {r : ℕ} (a b : ZMod r) (x : Option (I × ZMod r)) :
    orbitStep (a+b) x = orbitStep b (orbitStep a x) := by
  rcases x with _ | ⟨i,t⟩
  · rfl
  · simp [orbitStep, add_assoc]

private theorem autAll {I : Type*} {r : ℕ} [NeZero r]
    (op : Option (I × ZMod r) → Option (I × ZMod r) → Option (I × ZMod r))
    (aut : ∀ x y, op (orbitStep 1 x) (orbitStep 1 y) = orbitStep 1 (op x y))
    (u : ZMod r) (x y) :
    op (orbitStep u x) (orbitStep u y) = orbitStep u (op x y) := by
  have base (v : Option (I × ZMod r)) : orbitStep 0 v = v := by
    rcases v with _ | ⟨i,t⟩ <;> simp [orbitStep]
  have alln (k : ℕ) : op (orbitStep (k : ZMod r) x) (orbitStep (k : ZMod r) y) =
      orbitStep (k : ZMod r) (op x y) := by
    induction k with
    | zero => simp [base]
    | succ k ih => simp only [Nat.cast_succ, step_add, aut, ih]
  simpa only [ZMod.natCast_zmod_val] using alln u.val

private theorem double_sum {r : ℕ} [NeZero r] : ∑ t : ZMod r, (t+t) = 0 := by
  have h : (∑ t : ZMod r, -t) = ∑ t : ZMod r, t :=
    Equiv.sum_comp (Equiv.neg (ZMod r)) id
  rw [Finset.sum_neg_distrib] at h
  rw [Finset.sum_add_distrib, ← add_eq_zero_iff_neg_eq.mpr h]

theorem uniformOrbitCount {I : Type*} [Fintype I] {r : ℕ} [NeZero r]
    (op : Option (I × ZMod r) → Option (I × ZMod r) → Option (I × ZMod r))
    (linj : ∀ x, Function.Injective (op x))
    (rinj : ∀ y, Function.Injective (fun x => op x y))
    (sq : ∀ x, op x x = none)
    (leftE : ∀ x, op none x = x)
    (rightE : ∀ x, op x none = orbitStep 1 x)
    (aut : ∀ x y, op (orbitStep 1 x) (orbitStep 1 y) = orbitStep 1 (op x y)) :
    r ∣ 2 * Fintype.card I := by
  classical
  let w := @phase2 I r
  have total : (∑ x : Option (I × ZMod r), w x) = 0 := by
    rw [Fintype.sum_option, Fintype.sum_prod_type]
    simp [w, phase2, double_sum]
  have permSum (f : Option (I × ZMod r) → Option (I × ZMod r)) (hf : Function.Injective f) :
      (∑ x, w (f x)) = 0 :=
    ((Equiv.ofBijective f ⟨hf,Finite.injective_iff_surjective.mp hf⟩).sum_comp w).trans total
  let P := fun (i j : I) (t : ZMod r) => w (op (some (i,0)) (some (j,t)))
  let Q := fun (i j : I) (t : ZMod r) => w (op (some (i,t)) (some (j,0)))
  have row (i : I) : 2 + ∑ j, ∑ t, P i j t = 0 := by
    have h := permSum _ (linj (some (i,0)))
    rw [Fintype.sum_option, Fintype.sum_prod_type, rightE] at h
    simpa [w, phase2, orbitStep, P, one_add_one_eq_two] using h
  have col (j : I) : ∑ i, ∑ t, Q i j t = 0 := by
    have h := permSum _ (rinj (some (j,0)))
    rw [Fintype.sum_option, Fintype.sum_prod_type] at h
    simpa [leftE, w, phase2, Q] using h
  have diff (i j : I) (t : ZMod r) : P i j t = Q i j (-t) + (t+t) := by
    have h := autAll op aut t (some (i,-t)) (some (j,0))
    simp only [orbitStep, neg_add_cancel, zero_add] at h
    cases e : op (some (i,-t)) (some (j,0)) with
    | none =>
      have eq := linj (some (i,-t)) (e.trans (sq _).symm)
      have z : t = 0 := by simpa using (congrArg Prod.snd (Option.some.inj eq)).symm
      subst t
      simp [P, Q]
    | some a =>
      obtain ⟨l,v⟩ := a
      simp only [P, Q, h, e, w, phase2]
      abel
  have each (i j : I) : ∑ t, P i j t = ∑ t, Q i j t := by
    simp only [diff]
    rw [Finset.sum_add_distrib, double_sum, add_zero]
    exact Equiv.sum_comp (Equiv.neg (ZMod r)) (Q i j)
  have allQ : (∑ i, ∑ j, ∑ t, Q i j t) = 0 := by
    rw [Finset.sum_comm]
    simp [col]
  have allP : (∑ i, ∑ j, ∑ t, P i j t) = 0 := by simp only [each,allQ]
  have h : (∑ i, (2 + ∑ j, ∑ t, P i j t)) = 0 := by simp [row]
  rw [Finset.sum_add_distrib, allP, add_zero] at h
  apply (ZMod.natCast_eq_zero_iff _ _).mp
  simpa [nsmul_eq_mul, mul_comm] using h

end Minimum12820
