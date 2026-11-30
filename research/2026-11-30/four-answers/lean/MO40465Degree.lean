import Mathlib.RingTheory.Polynomial.Eisenstein.Criterion
import Mathlib.RingTheory.Polynomial.GaussLemma
import Mathlib.Algebra.Polynomial.Bivariate
import Mathlib.Tactic

namespace MO40465
open Polynomial
variable {K : Type*} [Field K]

/-- For coefficient variable U and outer variable X, (1+U^m)X^d-U. -/
noncomputable def cover (K : Type*) [Field K] (m d : ℕ) : Polynomial (Polynomial K) :=
  C (1 + X^m) * X^d - C X

private lemma leading_ne (hm : 0 < m) : (1 + X^m : Polynomial K) ≠ 0 := by
  intro h
  have h0 := congrArg (fun p : Polynomial K => p.coeff 0) h
  simp [coeff_X_pow, Ne.symm (Nat.ne_of_gt hm)] at h0

private lemma cover_coeff (m d j : ℕ) :
    (cover K m d).coeff j =
      (if j=d then 1 + X^m else 0) - (if j=0 then X else 0) := by
  rw [cover, C_mul_X_pow_eq_monomial, coeff_sub, coeff_monomial, coeff_C]
  simp only [eq_comm]

theorem cover_irred {m d : ℕ} (hm : 0 < m) (hd : 0 < d) :
    Irreducible (cover K m d) := by
  classical
  have hh : (C X : Polynomial (Polynomial K)).degree <
      (C (1 + X^m : Polynomial K) * X^d).degree := by
    rw [degree_C X_ne_zero,degree_C_mul_X_pow _ (leading_ne hm)]
    exact WithBot.coe_pos.mpr hd
  have hdeg : (cover K m d).degree = d := by
    rw [cover,degree_sub_eq_left_of_degree_lt hh,degree_C_mul_X_pow _ (leading_ne hm)]
  apply irreducible_of_eisenstein_criterion (P := Ideal.span {X})
      ((Ideal.span_singleton_prime X_ne_zero).mpr prime_X)
  · rw [cover,leadingCoeff_sub_of_degree_lt hh, leadingCoeff_C_mul_X_pow,
      Ideal.mem_span_singleton, X_dvd_iff]
    simp [coeff_X_pow, Ne.symm hm.ne']
  · intro j hj
    have hje : j ≠ d := by
      rintro rfl
      rw [hdeg] at hj
      exact lt_irrefl _ hj
    rw [cover_coeff, if_neg hje, zero_sub,Ideal.mem_span_singleton]
    by_cases h : j = 0 <;> simp [h]
  · rw [hdeg]
    exact WithBot.coe_pos.mpr hd
  · rw [cover_coeff, if_neg hd.ne, if_pos rfl, zero_sub, Ideal.span_singleton_pow,
      Ideal.mem_span_singleton, dvd_neg, X_pow_dvd_iff]
    intro h
    simpa using h 1 (by omega)
  · rw [isPrimitive_iff_isUnit_of_C_dvd]
    intro p hp
    rw [C_dvd_iff_dvd_coeff] at hp
    have h0 := hp 0
    have ht := hp d
    simp [cover_coeff, hd.ne, hd.ne'] at h0 ht
    apply isUnit_iff_dvd_one.mpr
    simpa using dvd_sub ht (h0.trans (dvd_pow_self X hm.ne'))

noncomputable def dualCover (K : Type*) [Field K] (m d : ℕ) : Polynomial (Polynomial K) :=
  C (X^d) * (1 + X^m) - X

private lemma cover_swap (m d : ℕ) : Bivariate.swap (cover K m d) = dualCover K m d := by
  simp only [cover, dualCover, map_add, map_pow, map_mul, map_sub, map_one,
    Bivariate.swap_Y, Bivariate.swap_X, mul_comm]

private lemma dualCover_primitive (m d : ℕ) (hm : 2 ≤ m) : (dualCover K m d).IsPrimitive := by
  rw [isPrimitive_iff_isUnit_of_C_dvd]
  intro q hq
  have h1 := (C_dvd_iff_dvd_coeff q _).mp hq 1
  rw [dualCover, mul_add, mul_one, C_mul_X_pow_eq_monomial, coeff_sub, coeff_add,
    coeff_C, coeff_monomial] at h1
  simpa [show m ≠ 1 by omega, show 1 ≠ m by omega, isUnit_iff_dvd_one] using h1

/-- The degree-m defining polynomial is irreducible over K(x), for any field K. -/
theorem dualCover_irreducible {m d : ℕ} (hm : 2 ≤ m) (hd : 0 < d) :
    Irreducible ((dualCover K m d).map (algebraMap (Polynomial K)
      (FractionRing (Polynomial K)))) := by
  apply (dualCover_primitive m d hm).irreducible_iff_irreducible_map_fraction_map.mp
  rw [← cover_swap]
  exact (cover_irred (by omega) hd).map Bivariate.swap

end MO40465
#print axioms MO40465.dualCover_irreducible
