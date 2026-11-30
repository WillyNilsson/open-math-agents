import OMAStatements.S_mo_8558
import Mathlib.RingTheory.PowerSeries.Derivative
import Mathlib.RingTheory.PowerSeries.WellKnown
import Mathlib.Tactic.Ring
import Mathlib.Tactic.LinearCombination

/-!
# Moments of the squared singular-value limit for a scalar-shifted iid matrix

With U equal to X times the ordinary moment series, equation (3.1) of Bourgade,
Yau and Yin, *Local Circular Law for Random Matrices*, gives the polynomial
identity assumed by `shifted_circular_moments`. The theorem proves the binomial
formula for every moment over a characteristic-zero field. The random-matrix
identification itself is the analytic input, established in the cited paper.
-/
namespace ShiftedCircularMoments
open PowerSeries
open scoped PowerSeries

variable {R : Type*} [Field R] [CharZero R]

omit [CharZero R] in
private lemma coeff_X_mul_succ (P : R⟦X⟧) (n : ℕ) :
    coeff (n+1) (X*P) = coeff n P := by
  simpa only [pow_one] using coeff_X_pow_mul P 1 n

omit [CharZero R] in
private lemma split_series (P : R⟦X⟧) :
    ∃ Q : R⟦X⟧, P = X*Q + C (coeff 0 P) := by
  refine ⟨mk (fun n => coeff (n+1) P), ?_⟩
  ext n
  cases n with
  | zero => simp [coeff_zero_eq_constantCoeff_apply]
  | succ n => simp

omit [CharZero R] in
private lemma logDerivativeCoeff (Φ : R⟦X⟧) (n k : ℕ) :
    (n+1 : R) * coeff k (Φ^n * derivative R Φ) =
      (k+1 : R) * coeff (k+1) (Φ^(n+1)) := by
  have h := coeff_derivative (Φ ^ (n+1)) k
  rw [derivative_pow, Nat.add_one_sub_one] at h
  rw [show ((n+1 : ℕ) : R⟦X⟧) = C (n+1 : R) by simp, mul_assoc, coeff_C_mul] at h
  simpa only [mul_comm] using h

private noncomputable def residueCoeff (Φ P : R⟦X⟧) : ℕ → R
  | 0 => coeff 0 P
  | n+1 => coeff (n+1) (P*Φ^(n+1)) - coeff n (P*(Φ^n*derivative R Φ))

private lemma residue_shift (Φ Q : R⟦X⟧) (c : R) (n : ℕ) :
    residueCoeff Φ (X*Q + C c) (n+1) = residueCoeff Φ (Q*Φ) n := by
  have hc := logDerivativeCoeff Φ n n
  have heq : coeff n (Φ^n * derivative R Φ) = coeff (n+1) (Φ^(n+1)) := by
    exact mul_left_cancel₀ (by exact_mod_cast (Nat.succ_ne_zero n)) hc
  simp only [residueCoeff, add_mul, map_add, coeff_C_mul, mul_assoc, heq, coeff_X_mul_succ]
  cases n with
  | zero => simp [coeff_zero_eq_constantCoeff_apply]
  | succ n =>
    simp only [coeff_X_mul_succ]
    rw [show Φ^(n+1+1) = Φ * Φ^(n+1) by ring,
        show Φ^(n+1) * derivative R Φ = Φ * (Φ^n * derivative R Φ) by ring]
    ring

private lemma composition_coeff (U Φ : R⟦X⟧) (hU : HasSubst U)
    (h : U = X * (subst U Φ)) (n : ℕ) (P : R⟦X⟧) :
    coeff n (subst U P) = residueCoeff Φ P n := by
  induction n generalizing P with
  | zero =>
    obtain ⟨Q,hQ⟩ := split_series P
    rw [show coeff 0 (subst U P) = coeff 0 (subst U (X*Q+C (coeff 0 P))) by rw [← hQ], subst_add hU, subst_mul hU, subst_X hU, subst_C]
    change coeff 0 (U * subst U Q + C (coeff 0 P)) = coeff 0 P
    nth_rw 1 [h]
    simp [coeff_zero_eq_constantCoeff_apply]
  | succ n ih =>
    obtain ⟨Q,hQ⟩ := split_series P
    rw [hQ, residue_shift, subst_add hU, subst_mul hU, subst_X hU, subst_C]
    change coeff (n+1) (U * subst U Q + C (coeff 0 P)) = _
    nth_rw 1 [h]
    rw [mul_assoc, map_add, coeff_X_mul_succ, mul_comm (subst U Φ), ← subst_mul hU]
    simp only [coeff_C, Nat.succ_ne_zero, if_false, add_zero]
    exact ih _

/-- Lagrange inversion for a univariate power series satisfying U = X Φ(U). -/
theorem lagrange_coeff (U Φ : R⟦X⟧) (hU : HasSubst U)
    (h : U = X * (subst U Φ)) (k : ℕ) :
    (k+1 : R) * coeff (k+1) U = coeff k (Φ^(k+1)) := by
  have e := composition_coeff U Φ hU h (k+1) X
  rw [subst_X hU, residueCoeff, coeff_X_mul_succ] at e
  cases k with
  | zero => simpa [coeff_zero_eq_constantCoeff_apply] using e
  | succ k =>
    rw [coeff_X_mul_succ] at e
    have hD := logDerivativeCoeff Φ (k+1) k
    push_cast at *
    linear_combination ((k : R)+1+1)*e - hD

open Finset

private noncomputable def geom : R⟦X⟧ := mk 1

private noncomputable def shiftKernel (a : R) : R⟦X⟧ :=
  geom * (C a * X * geom + 1)

omit [CharZero R] in
private lemma kernel_term (a : R) (k j : ℕ) :
    geom^(k+1) * ((C a * X * geom)^j * (1 : R⟦X⟧)^((k+1)-j) * (((k+1).choose j : ℕ) : R⟦X⟧)) =
    C ((a^j) * (((k+1).choose j : ℕ) : R)) * (geom^(k+j+1) * X^j) := by
  rw [map_mul, map_pow]
  simp only [map_natCast, one_pow, mul_one, mul_pow]
  rw [show k+j+1 = k+1+j by omega, pow_add]
  ring

private lemma geom_shift_coeff (k j : ℕ) (hj : j ≤ k) :
    coeff k (geom^(k+j+1) * X^j : R⟦X⟧) = ↑((2*k).choose (k-j)) := by
  rw [coeff_mul_X_pow', if_pos hj, geom, mk_one_pow_eq_mk_choose_add, coeff_mk]
  norm_cast
  rw [show k+j+(k-j) = 2*k by omega]
  apply Nat.choose_symm_of_eq_add
  omega

private theorem shifted_kernel_coefficient (a : R) (k : ℕ) :
    coeff k ((shiftKernel a)^(k+1)) =
      ∑ j ∈ range (k+1), ↑((k+1).choose j) * ↑((2*k).choose (k-j)) * a^j := by
  rw [shiftKernel, mul_pow, add_pow, Finset.mul_sum, map_sum]
  simp_rw [kernel_term, coeff_C_mul]
  rw [sum_range_succ]
  simp only [coeff_mul_X_pow', Nat.not_succ_le_self, if_false, mul_zero, add_zero]
  apply sum_congr rfl
  intro j hj
  have h : j ≤ k := Nat.lt_succ_iff.mp (mem_range.mp hj)
  rw [if_pos h]
  rw [show coeff (k-j) (geom^(k+j+1) : R⟦X⟧) = ↑((2*k).choose (k-j)) by
    simpa [coeff_mul_X_pow', h] using (geom_shift_coeff (R:=R) k j h)]
  ring

/-- All coefficients of the normalized moment series from the shifted circular-law equation. -/
theorem shifted_circular_moments (a : R) (U : R⟦X⟧) (h0 : constantCoeff U = 0)
    (h : U * (1-U)^2 = X * (1+(C a-1)*U)) (k : ℕ) :
    coeff (k+1) U = (∑ j ∈ range (k+1),
      ↑((k+1).choose j) * ↑((2*k).choose (k-j)) * a^j) / (k+1 : R) := by
  have hu : HasSubst U := HasSubst.of_constantCoeff_zero h0
  let G : R⟦X⟧ := subst U (geom (R:=R))
  have hi : G * (1 - U) = 1 := by
    have h' := congrArg (subst U (R:=R)) (mk_one_mul_one_sub_eq_one R)
    rw [subst_mul hu, subst_sub hu, subst_X hu] at h'
    simpa [G, geom, ← coe_substAlgHom hu] using h'
  have hsub : subst U (shiftKernel a) = G*(C a*U*G+1) := by
    unfold shiftKernel
    rw [subst_mul hu, subst_add hu, subst_mul hu, subst_mul hu, subst_X hu, subst_C]
    change G * (C a * U * G + subst U (1:R⟦X⟧)) = _
    simp [← coe_substAlgHom hu]
  have fixpt : U = X * subst U (shiftKernel a) := by
    rw [hsub]
    calc
      U = (U*(1-U)^2) * G^2 := by
        rw [show U*(1-U)^2*G^2 = U*(G*(1-U))^2 by ring, hi]; ring
      _ = X * (G * (C a * U * G + 1)) := by
        rw [h]
        linear_combination X * G * hi
  apply (eq_div_iff (by exact_mod_cast Nat.succ_ne_zero k)).mpr
  rw [mul_comm, lagrange_coeff U _ hu fixpt, shifted_kernel_coefficient]


end ShiftedCircularMoments

/-!
# The canonical formal moment series

The polynomial fixed-point iteration below stabilizes one more coefficient at
every step. Consequently every coefficient is defined by a finite computation.
It constructs the unique normalized branch of the published transform equation
and identifies its coefficients with the binomial moment formula.
-/

namespace ShiftedCircularMoments
open PowerSeries
open scoped PowerSeries
open Function Finset

variable {R : Type*} [Field R] [CharZero R]

private noncomputable def step (a : R) (P : R⟦X⟧) : R⟦X⟧ :=
  1 + X * ((C a - 1)*P + 2*P^2 - X*P^3)

omit [CharZero R] in
private theorem step_gain (a : R) (P Q : R⟦X⟧) (n : ℕ)
    (h : X^n ∣ P-Q) : X^(n+1) ∣ step a P-step a Q := by
  obtain ⟨D, hD⟩ := h
  let B := C a-1 + 2*(P+Q) - X*(P^2+P*Q+Q^2)
  refine ⟨D*B, ?_⟩
  calc
    step a P-step a Q = X*(P-Q)*B := by dsimp [step,B]; ring
    _ = X^(n+1)*(D*B) := by rw [hD, pow_succ]; ring

omit [CharZero R] in
private theorem iter_agree (a : R) (P Q : R⟦X⟧) (n : ℕ) :
    X^n ∣ (step a)^[n] P - (step a)^[n] Q := by
  induction n with
  | zero => simp
  | succ n ih =>
    simpa only [iterate_succ_apply'] using step_gain a _ _ n ih

/-- The kth coefficient is stable after k+1 iterations. -/
noncomputable def canonicalMomentSeries (a : R) : R⟦X⟧ :=
  mk fun k => coeff k ((step a)^[k+1] 0)

omit [CharZero R] in
private theorem stable_coeff (a : R) (k n : ℕ) (hk : k < n) :
    coeff k (canonicalMomentSeries a) = coeff k ((step a)^[n] 0) := by
  obtain ⟨j,hj⟩ := Nat.exists_eq_add_of_le hk
  rw [canonicalMomentSeries, coeff_mk, hj, Function.iterate_add_apply (step a) (k+1) j 0]
  have hd := (X_pow_dvd_iff.mp (iter_agree a 0 ((step a)^[j] 0) (k+1))) k (by omega)
  simpa [sub_eq_zero] using hd

omit [CharZero R] in
private theorem fixed (a : R) : step a (canonicalMomentSeries a) = canonicalMomentSeries a := by
  ext n
  have hd : X^n ∣ canonicalMomentSeries a - (step a)^[n] 0 := by
    apply X_pow_dvd_iff.mpr
    intro k hk
    simpa [sub_eq_zero] using stable_coeff a k n hk
  have he := X_pow_dvd_iff.mp (step_gain a _ _ n hd) n (by omega)
  rw [map_sub, sub_eq_zero, ← Function.iterate_succ_apply' (step a) n 0] at he
  exact he.trans (stable_coeff a n (n+1) (by omega)).symm

omit [CharZero R] in
private theorem unique_fixed (a : R) (P : R⟦X⟧) (h : step a P = P) :
    P = canonicalMomentSeries a := by
  ext k
  have hd := X_pow_dvd_iff.mp (iter_agree a P 0 (k+1)) k (by omega)
  rw [map_sub, sub_eq_zero, iterate_fixed h] at hd
  exact hd.trans (stable_coeff a k (k+1) (by omega)).symm

omit [CharZero R] in
private theorem cubic_iff (a : R) (M : R⟦X⟧) :
    (X*M) * (1-X*M)^2 = X*(1+(C a-1)*(X*M)) ↔ step a M = M := by
  have hx : (X : R⟦X⟧) ≠ 0 := X_ne_zero
  constructor
  · intro h
    apply mul_left_cancel₀ hx
    dsimp [step]
    linear_combination -h
  · intro h
    dsimp [step] at h
    linear_combination - X * h

/-- The unnormalized transform branch is X times the ordinary moment generating series. -/
noncomputable def canonicalBranch (a : R) : R⟦X⟧ := X * canonicalMomentSeries a

omit [CharZero R] in
theorem canonical_satisfies (a : R) :
    constantCoeff (canonicalBranch a) = 0 ∧
    canonicalBranch a * (1-canonicalBranch a)^2 =
      X*(1+(C a-1)*canonicalBranch a) := by
  exact ⟨by simp [canonicalBranch], (cubic_iff a _).mpr (fixed a)⟩

omit [CharZero R] in
theorem canonical_unique (a : R) (U : R⟦X⟧) (h0 : constantCoeff U = 0)
    (h : U*(1-U)^2 = X*(1+(C a-1)*U)) : U = canonicalBranch a := by
  obtain ⟨M, rfl⟩ := X_dvd_iff.mpr h0
  exact congrArg (X * ·) (unique_fixed a M ((cubic_iff a M).mp h))

/-- The normalized branch exists for every shift, and all moments have a finite
binomial expression. This theorem has no formal-series hypothesis. -/
theorem canonical_moments (a : R) (k : ℕ) :
    coeff k (canonicalMomentSeries a) =
      (∑ j ∈ range (k+1), ↑((k+1).choose j) * ↑((2*k).choose (k-j)) * a^j) /
        (k+1 : R) := by
  obtain ⟨h0,h⟩ := canonical_satisfies a
  have he := shifted_circular_moments a (canonicalBranch a) h0 h k
  simpa [canonicalBranch] using he

end ShiftedCircularMoments

open OMA.S_mo_8558 ShiftedCircularMoments PowerSeries MeasureTheory
open scoped PowerSeries

theorem OMA.solution : type_of% @OMA.S_mo_8558.main := by
  intro z
  let a := Complex.normSq z
  constructor
  · exact ⟨canonicalBranch a, canonical_satisfies a,
      fun U hU => canonical_unique a U hU.1 hU.2⟩
  · intro ν hν k
    have hU := hν.2.2
    have h := shifted_circular_moments a (momentTransform ν) hU.1 hU.2 k
    simpa [momentTransform, a] using h
