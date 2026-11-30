import MO8558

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

#print axioms canonical_unique
#print axioms canonical_moments
end ShiftedCircularMoments
