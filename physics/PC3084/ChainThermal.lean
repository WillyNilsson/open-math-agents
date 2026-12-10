import JordanWigner
import DynamicsBridge
import GibbsThermal
import Mathlib.Tactic.Linarith

/-!
# Exact thermal endpoint response of concrete quadratic qubit chains

This module joins the concrete Jordan–Wigner algebra, exact exponential
dynamics and Gibbs normalization. The coefficient matrix is explicit input;
its particular engineered endpoint amplitude is a separate calculation.
-/

open scoped BigOperators
open PC3084.QubitTensor PC3084.JordanWigner
open NormedSpace

namespace PC3084.ChainThermal

noncomputable section

variable {ι : Type*} [Fintype ι] [LinearOrder ι]

def evolution (H A : Operator ι) (t : ℝ) : Operator ι :=
  exp (((t : ℂ) * Complex.I) • H) * A *
    exp ((-((t : ℂ) * Complex.I)) • H)

def commutator (H A B : Operator ι) (t : ℝ) : Operator ι :=
  evolution H A t * B - B * evolution H A t

def correlator (H A B : Operator ι) (T t : ℝ) : ℝ :=
  let D := commutator H A B t
  (((GibbsThermal.halfGibbs H T * D.conjTranspose *
      GibbsThermal.halfGibbs H T * D).trace) / GibbsThermal.partition H T).re

def propagator (K : Matrix ι ι ℂ) (t : ℝ) : Matrix ι ι ℂ :=
  exp ((-((t : ℂ) * Complex.I)) • K)

theorem initial_probe (j : ι) (hj : ∀ i, j ≤ i) :
    annihilate j + (annihilate j).conjTranspose = onSite j X := by
  rw [annihilate_conjTranspose, annihilate, create, ← string_add, lower_add_raise]
  unfold string onSite
  congr 2
  funext i
  simp [prefixFactors, not_lt_of_ge (hj i)]

/-- Matrix exponentiation preserves the active block, including arbitrary
spectators after its last site. -/
theorem propagator_zero_after (K : Matrix ι ι ℂ) (p : ι)
    (hK : ∀ i j, K i j ≠ 0 → i ≤ p ∧ j ≤ p)
    (t : ℝ) {i j : ι} (hi : i ≤ p) (hj : p < j) :
    propagator K t i j = 0 := by
  let P : Matrix ι ι ℂ := Matrix.diagonal (fun k ↦ if k ≤ p then 1 else 0)
  have hPK : Commute P K := by
    change P * K = K * P
    ext a b
    simp only [P, Matrix.diagonal_mul, Matrix.mul_diagonal]
    by_cases ha : a ≤ p
    · by_cases hb : b ≤ p
      · simp [ha, hb]
      · have hz : K a b = 0 := by
          by_contra hn
          exact hb (hK a b hn).2
        simp [ha, hb, hz]
    · have hz : K a b = 0 := by
        by_contra hn
        exact ha (hK a b hn).1
      simp [ha, hz]
  have hPU := (hPK.smul_right (-((t : ℂ) * Complex.I))).exp_right
  have he := congrArg (fun M : Matrix ι ι ℂ ↦ M i j) hPU.eq
  simpa only [propagator, P, Matrix.diagonal_mul, Matrix.mul_diagonal,
    ite_eq_left hi, ite_eq_right (not_le_of_gt hj), one_mul, mul_zero] using he

theorem initial_probe_evolution (K : Matrix ι ι ℂ) (hK : K.IsHermitian)
    (j : ι) (hj : ∀ i, j ≤ i) (t : ℝ) :
    evolution (quadratic K) (onSite j X) t =
      probe (fun k ↦ propagator K t j k) := by
  have h := Dynamics.heisenberg_probe_of_negative_commutator_closure
    (quadratic K) K annihilate (quadratic_isHermitian hK)
    (quadratic_commutator_closure K) t j
  rw [initial_probe j hj] at h
  simpa only [evolution, probe, propagator, annihilate_conjTranspose] using h

/-- Exact concrete endpoint commutator, with every operator identity proved. -/
theorem endpoint_commutator (K : Matrix ι ι ℂ) (hK : K.IsHermitian)
    (j p : ι) (hj : ∀ i, j ≤ i)
    (hsupport : ∀ i k, K i k ≠ 0 → i ≤ p ∧ k ≤ p) (t : ℝ) :
    commutator (quadratic K) (onSite j X) (onSite p X) t =
      (star (propagator K t j p) - propagator K t j p) • parity p := by
  unfold commutator
  rw [initial_probe_evolution K hK j hj t]
  exact probe_endpoint_commutator _ p
    (fun k hk ↦ propagator_zero_after K p hsupport t (hj p) hk)

/-- The actual Gibbs-normalized thermal response of the explicit qubit
operators is determined by one single-particle transfer amplitude. -/
theorem exact_endpoint_correlator (K : Matrix ι ι ℂ) (hK : K.IsHermitian)
    (j p : ι) (hj : ∀ i, j ≤ i)
    (hsupport : ∀ i k, K i k ≠ 0 → i ≤ p ∧ k ≤ p) (T t : ℝ) :
    correlator (quadratic K) (onSite j X) (onSite p X) T t =
      Complex.normSq (star (propagator K t j p) - propagator K t j p) := by
  unfold correlator
  apply GibbsThermal.normalized_correlator_of_commutator
    (quadratic K) _ (parity p) T _
    (quadratic_isHermitian hK) (parity_unitary p)
    (quadratic_commutes_parity K p hsupport)
  exact endpoint_commutator K hK j p hj hsupport t

theorem imaginary_endpoint_correlator (K : Matrix ι ι ℂ) (hK : K.IsHermitian)
    (j p : ι) (hj : ∀ i, j ≤ i)
    (hsupport : ∀ i k, K i k ≠ 0 → i ≤ p ∧ k ≤ p) (T t : ℝ)
    (himag : star (propagator K t j p) = -propagator K t j p) :
    correlator (quadratic K) (onSite j X) (onSite p X) T t =
      4 * Complex.normSq (propagator K t j p) := by
  rw [exact_endpoint_correlator K hK j p hj hsupport T t, himag]
  have he (z : ℂ) : -z - z = -2 * z := by ring
  rw [he, Complex.normSq_mul]
  norm_num

end
end PC3084.ChainThermal

#print axioms PC3084.ChainThermal.propagator_zero_after
#print axioms PC3084.ChainThermal.initial_probe_evolution
#print axioms PC3084.ChainThermal.endpoint_commutator
#print axioms PC3084.ChainThermal.exact_endpoint_correlator
#print axioms PC3084.ChainThermal.imaginary_endpoint_correlator
