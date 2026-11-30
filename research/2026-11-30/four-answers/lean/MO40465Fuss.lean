import MO8558
import Mathlib.RingTheory.PowerSeries.Inverse
import Mathlib.Tactic

/-!
# The Fuss–Catalan branch for the path-matrix construction

This file imports the general Lagrange inversion lemma compiled from MO8558.lean.
For every m=s+1, the binomial counts equal the rational expression in the
uniquely determined solution of Y=1+X*Y^m.
-/
namespace MO40465
open PowerSeries Function
open scoped PowerSeries
variable {R : Type*} [Field R] [CharZero R]

private noncomputable def step (m : ℕ) (P : R⟦X⟧) := 1+X*P^m

omit [CharZero R] in
private lemma step_gain (m : ℕ) (P Q : R⟦X⟧) (n : ℕ)
    (h : X^n ∣ P-Q) : X^(n+1) ∣ step (R:=R) m P-step (R:=R) m Q := by
  obtain ⟨v,hv⟩ := h.trans (sub_dvd_pow_sub_pow P Q m)
  refine ⟨v,?_⟩
  calc
    _ = X*(P^m-Q^m) := by dsimp [step]; ring
    _ = _ := by rw [hv,pow_succ]; ring
omit [CharZero R] in
private theorem iter_agree (m : ℕ) (P Q : R⟦X⟧) (n : ℕ) :
    X^n ∣ (step (R:=R) m)^[n] P - (step (R:=R) m)^[n] Q := by
  induction n with
  | zero => simp
  | succ n ih =>
    simpa only [iterate_succ_apply'] using step_gain m _ _ n ih

/-- The kth coefficient is stable after k+1 iterations. -/
noncomputable def fuss (m : ℕ) : R⟦X⟧ :=
  mk fun k => coeff k ((step (R:=R) m)^[k+1] 0)

omit [CharZero R] in
private theorem stable_coeff (m : ℕ) (k n : ℕ) (hk : k < n) :
    coeff k (fuss (R:=R) m) = coeff k ((step (R:=R) m)^[n] 0) := by
  obtain ⟨j,hj⟩ := Nat.exists_eq_add_of_le hk
  rw [fuss, coeff_mk, hj, Function.iterate_add_apply (step (R:=R) m) (k+1) j 0]
  have hd := (X_pow_dvd_iff.mp (iter_agree (R:=R) m 0 ((step (R:=R) m)^[j] 0) (k+1))) k (by omega)
  simpa [sub_eq_zero] using hd

omit [CharZero R] in
private theorem fixed (m : ℕ) : step (R:=R) m (fuss (R:=R) m) = fuss (R:=R) m := by
  ext n
  have hd : X^n ∣ fuss (R:=R) m - (step (R:=R) m)^[n] 0 := by
    apply X_pow_dvd_iff.mpr
    intro k hk
    simpa [sub_eq_zero] using stable_coeff (R:=R) m k n hk
  have he := X_pow_dvd_iff.mp (step_gain m _ _ n hd) n (by omega)
  rw [map_sub, sub_eq_zero, ← Function.iterate_succ_apply' (step (R:=R) m) n 0] at he
  exact he.trans (stable_coeff (R:=R) m n (n+1) (by omega)).symm

omit [CharZero R] in
theorem fuss_unique (m : ℕ) (P : R⟦X⟧) (h : step (R:=R) m P = P) :
    P = fuss (R:=R) m := by
  ext k
  have hd := X_pow_dvd_iff.mp (iter_agree (R:=R) m P 0 (k+1)) k (by omega)
  rw [map_sub, sub_eq_zero, iterate_fixed h] at hd
  exact hd.trans (stable_coeff (R:=R) m k (k+1) (by omega)).symm


omit [CharZero R] in
theorem fuss_equation (m : ℕ) : fuss (R:=R) m = 1+X*(fuss (R:=R) m)^m := (fixed m).symm

omit [CharZero R] in
private lemma binpow_coeff (N k : ℕ) :
    coeff k ((1+X:R⟦X⟧)^N) = (N.choose k : R) := by
  have eqn : (1+X:R⟦X⟧)^N = (((1:Polynomial R)+Polynomial.X)^N).toPowerSeries := by simp
  rw [eqn,Polynomial.coeff_coe,Polynomial.coeff_one_add_X_pow]

private lemma lagrange_fuss (m k : ℕ) :
    (k+1:R) * coeff (k+1) (fuss (R:=R) m) = ((m*(k+1)).choose k : R) := by
  let U := fuss (R:=R) m - 1
  have h : U = X*(1+U)^m := by
    dsimp [U]
    have he := fuss_equation (R:=R) m
    rw [show 1 + (fuss (R:=R) m-1) = fuss (R:=R) m by ring]
    linear_combination he
  have h0 : constantCoeff U = 0 := by nth_rw 1 [h]; simp
  have hu : HasSubst U := HasSubst.of_constantCoeff_zero h0
  have hi : U = X*subst U ((1+X:R⟦X⟧)^m) := by
    rw [subst_pow hu,subst_add hu,subst_X hu]
    simpa [← coe_substAlgHom hu] using h
  have hl := ShiftedCircularMoments.lagrange_coeff U _ hu hi k
  rw [← pow_mul,binpow_coeff] at hl
  simpa [U,coeff_one] using hl

/-- The power series with the block-language binomial counts as coefficients. -/
noncomputable def counts (m : ℕ) : R⟦X⟧ := mk (fun n => ((m*n).choose n : R))

theorem fuss_count_coeff (s n : ℕ) :
    (1+(s:R)*n)*coeff n (fuss (s+1)) = (((s+1)*n).choose n : R) := by
  cases n with
  | zero =>
    have h := congrArg (coeff 0) (fuss_equation (R:=R) (s+1))
    simpa [coeff_zero_eq_constantCoeff_apply] using h
  | succ k =>
    have hl := lagrange_fuss (R:=R) (s+1) k
    let N := (s+1)*(k+1)
    have hk : k ≤ N := by dsimp [N]; nlinarith
    have hc := Nat.choose_succ_right_eq N k
    have hc' := congrArg (fun n : ℕ => (n:R)) hc
    push_cast [Nat.cast_sub hk] at hc'
    change ((N.choose (k+1):ℕ):R)*((k:R)+1) =
      ((N.choose k:ℕ):R)*((N:R)-k) at hc'
    apply mul_right_cancel₀ (show (k:R)+1 ≠ 0 by exact_mod_cast Nat.succ_ne_zero k)
    rw [show (k.succ:R) = (k:R)+1 by push_cast; ring]
    change (1+s*((k:R)+1))*coeff (k+1) (fuss (s+1))*((k:R)+1) =
      ((N.choose (k+1):ℕ):R)*((k:R)+1)
    rw [hc',show (N:R)-k = 1+s*((k:R)+1) by dsimp [N]; push_cast; ring]
    linear_combination (1+s*((k:R)+1))*hl

theorem counts_derivative (s : ℕ) :
    counts (R:=R) (s+1) = fuss (s+1)+C (s:R)*(X*derivative R (fuss (s+1))) := by
  ext n
  rw [counts,coeff_mk,map_add,coeff_C_mul]
  have hc := fuss_count_coeff (R:=R) s n
  cases n with
  | zero => simpa [coeff_zero_eq_constantCoeff_apply] using hc.symm
  | succ k =>
    rw [show coeff (k+1) (X * derivative R (fuss (s+1))) =
        coeff k (derivative R (fuss (s+1))) by
          simpa only [pow_one] using coeff_X_pow_mul (derivative R (fuss (s+1))) 1 k,
        coeff_derivative]
    push_cast at *
    linear_combination -hc

/-- The polynomial form of B = C/(m−(m−1)C), genuine equality of formal series. -/
theorem counts_rational (s : ℕ) :
    counts (R:=R) (s+1) * (C ((s:R)+1)-C (s:R)*fuss (s+1)) = fuss (s+1) := by
  let Y := fuss (R:=R) (s+1)
  let D := derivative R Y
  let T := X * Y^s
  let a := C (s:R)
  have hY : Y = 1 + T*Y := by
    simpa only [T,Y,pow_succ,mul_assoc] using fuss_equation (R:=R) (s+1)
  have hd := congrArg (derivative R) (fuss_equation (R:=R) (s+1))
  have hD : D = Y^(s+1) + (a+1)*T*D := by
    dsimp [D,T,Y,a]
    simp at hd ⊢
    linear_combination hd
  have hfactor : (a+1)-a*Y = Y*(1-(a+1)*T) := by
    linear_combination -(a+1)*hY
  have hr : D * ((a+1)-a*Y) = Y*Y^(s+1) := by
    rw [hfactor]
    linear_combination Y*hD
  rw [counts_derivative, map_add,map_one]
  change (Y+a*(X*D))*((a+1)-a*Y) = Y
  have hh : X*Y^(s+1) = Y-1 := by
    dsimp [T] at hY
    rw [pow_succ]
    linear_combination -hY
  linear_combination a*X*hr + a*Y*hh

/-- The denominator in the rational expression is invertible at the formal origin. -/
theorem counts_denominator_unit (s : ℕ) :
    IsUnit (C ((s:R)+1)-C (s:R)*fuss (s+1)) := by
  apply isUnit_iff_constantCoeff.mpr
  have hc := congrArg constantCoeff (fuss_equation (R:=R) (s+1))
  simp at hc
  simp [hc]
#print axioms counts_rational
#print axioms fuss_count_coeff
end MO40465
