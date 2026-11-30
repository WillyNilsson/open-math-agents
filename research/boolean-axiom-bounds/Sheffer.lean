/- Two finite countermodels for C12 and C15 of McCune et al. (2002).
   Wolfram reported the negative C12 result in 2002; Quantavane reports C15. Core Lean 4.6.1. -/
import Lean
namespace Sheffer

private def checkBelow : Nat → (Nat → Bool) → Bool
  | 0, _ => true
  | n+1, p => checkBelow n p && p n

private theorem ofCheckBelow {n j : Nat} {p : Nat → Bool} (h : checkBelow n p = true)
    (hj : j < n) : p j = true := by
  induction n with
  | zero => exact (Nat.not_lt_zero j hj).elim
  | succ n ih =>
    have hp : checkBelow n p = true ∧ p n = true :=
      Eq.mp (Bool.and_eq_true _ _) h
    exact if hnj : j = n then hnj.symm ▸ hp.2
      else ih hp.1 (Nat.lt_of_le_of_ne (Nat.le_of_lt_succ hj) hnj)

private theorem checkThree {n : Nat} {p : Nat → Nat → Nat → Bool}
    (h : checkBelow n (fun x => checkBelow n (fun y => checkBelow n (p x y))) = true)
    (x y z : Fin n) : p x.val y.val z.val = true :=
  ofCheckBelow (ofCheckBelow (ofCheckBelow h x.isLt) y.isLt) z.isLt

/-- Coefficients in F₂[t] / (t⁴+t³+t²+t+1), encoded in four bits. -/
def timesT (x : Nat) : Nat :=
  let shifted := (2 * x) % 16
  if x < 8 then shifted else Nat.xor shifted 15

def s12 (x y : Nat) := Nat.xor (timesT x) (Nat.xor y (timesT y)) % 16

def c12 {α : Type} (s : α → α → α) (x y z : α) :=
  s (s (s (s y x) z) z) (s x (s z y))

/-- Coefficients in F₃[b] / (b²+b−1), encoded as u+3*v for field element u+v*b. -/
def s15 (x y : Nat) :=
  let u := x % 3
  let v := x / 3
  let r := y % 3
  let s := y / 3
  (((u+2*v+s) % 3) + 3*((2*v+2*u+r+2*s) % 3)) % 9

def c15 {α : Type} (s : α → α → α) (x y z : α) :=
  s (s (s y (s z x)) y) (s x (s y z))

set_option maxRecDepth 25000
set_option maxHeartbeats 30000000

private theorem all12 (x y z : Fin 16) : c12 s12 x.val y.val z.val = x.val := by
  have h := checkThree (n := 16) (p := fun a b c => decide (c12 s12 a b c = a)) (by decide) x y z
  exact of_decide_eq_true h

private theorem all15 (x y z : Fin 9) : c15 s15 x.val y.val z.val = x.val := by
  have h := checkThree (n := 9) (p := fun a b c => decide (c15 s15 a b c = a)) (by decide) x y z
  exact of_decide_eq_true h

private def op12 (x y : Fin 16) : Fin 16 := ⟨s12 x.val y.val, Nat.mod_lt _ (by decide)⟩
private def op15 (x y : Fin 9) : Fin 9 := ⟨s15 x.val y.val, Nat.mod_lt _ (by decide)⟩

theorem C12countermodel : ∃ s : Fin 16 → Fin 16 → Fin 16,
    (∀ x y z, c12 s x y z = x) ∧ s 0 1 ≠ s 1 0 := by
  refine ⟨op12, ?_, by decide⟩
  intro x y z
  apply Fin.eq_of_val_eq
  exact all12 x y z

theorem C15countermodel : ∃ s : Fin 9 → Fin 9 → Fin 9,
    (∀ x y z, c15 s x y z = x) ∧ s 0 1 ≠ s 1 0 := by
  refine ⟨op15, ?_, by decide⟩
  intro x y z
  apply Fin.eq_of_val_eq
  exact all15 x y z

#print axioms C12countermodel
#print axioms C15countermodel
end Sheffer
