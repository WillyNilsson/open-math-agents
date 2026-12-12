import QutritRoute
import Mathlib

/-! The highest binary residue of a redundant ternary digit list has
exactly one representation. This is the rare transition used in the
physical memory-time tradeoff. -/
namespace PhysicsResearch.QutritRoute

theorem maximal_residue_unique (xs : List ℕ) (hv : bounded 2 xs)
    (hr : chargeDigits xs % (2^xs.length) = 2^xs.length-1) :
    xs = List.replicate xs.length 1 := by
  induction xs with
  | nil => rfl
  | cons a xs ih =>
    let m : ℕ := 2^xs.length
    have hm : 0 < m := by dsimp [m]; positivity
    have ha : a ≤ 2 := hv.1
    have htail : bounded 2 xs := hv.2
    have hres : (a+2*chargeDigits xs)%(2*m)=2*m-1 := by
      simpa only [chargeDigits,List.length_cons,pow_succ,m,mul_comm (2:ℕ)] using hr
    let q := (a+2*chargeDigits xs)/(2*m)
    have hdiv : 2*m-1+2*(m*q)=a+2*chargeDigits xs := by
      have hh := Nat.mod_add_div (a+2*chargeDigits xs) (2*m)
      rw [hres] at hh
      change 2*m-1+(2*m)*q=a+2*chargeDigits xs at hh
      simpa only [mul_assoc] using hh
    have ha1 : a=1 := by omega
    have hq : chargeDigits xs=m-1+m*q := by omega
    have hmod : chargeDigits xs % m = m-1 := by
      rw [hq]
      have hlt : m - 1 < m := by omega
      simp [Nat.add_mod, Nat.mul_mod, Nat.mod_eq_of_lt hlt]
    have hmod' : chargeDigits xs % (2^xs.length) = 2^xs.length-1 := by
      simpa only [m] using hmod
    have hxs := ih htail hmod'
    change a :: xs = List.replicate (xs.length+1) 1
    rw [ha1,List.replicate_succ]
    exact congrArg (List.cons 1) hxs

theorem all_one_charge (n : ℕ) :
    chargeDigits (List.replicate n 1)=2^n-1 := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [List.replicate_succ,chargeDigits,ih,pow_succ]
    have h : 0 < (2:ℕ)^n := by positivity
    omega

theorem maximal_residue_iff (xs : List ℕ) (hv : bounded 2 xs) :
    chargeDigits xs % (2^xs.length) = 2^xs.length-1 ↔
      xs=List.replicate xs.length 1 := by
  constructor
  · exact maximal_residue_unique xs hv
  · intro h
    have he := congrArg chargeDigits h
    rw [all_one_charge] at he
    rw [he,Nat.mod_eq_of_lt]
    have hp : 0 < (2:ℕ)^xs.length := by positivity
    omega

/-- The ordinary modular wrap occurs precisely at the largest residue. -/
theorem successor_residue_wrap (M r : ℕ) (hM : 0 < M) (hr : r < M) :
    (((r+1)%M : ℕ) : ℤ)-(r:ℤ)-1 =
      if r=M-1 then -(M:ℤ) else 0 := by
  by_cases he : r=M-1
  · have hh : r+1=M := by omega
    rw [if_pos he,hh,Nat.mod_self]
    omega
  · have hh : r+1<M := by omega
    rw [if_neg he,Nat.mod_eq_of_lt hh]
    push_cast
    ring

end PhysicsResearch.QutritRoute
