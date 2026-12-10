import PerfectTransfer
import Mathlib.Algebra.Ring.Parity

/-! # Exact phase and squared-amplitude identities at the engineered endpoint -/

namespace PC3084.EndpointScalar

noncomputable section

/-- The already-derived endpoint amplitude, with angle shown explicitly. -/
def amplitude (n : ℕ) (θ : ℝ) : ℂ :=
  (-Complex.I) ^ n * (Real.sin θ : ℂ) ^ n

/-- Its modulus squared is exactly the scalar sine-power profile. -/
theorem amplitude_normSq (n : ℕ) (θ : ℝ) :
    Complex.normSq (amplitude n θ) = Real.sin θ ^ (2 * n) := by
  simp only [amplitude, map_mul, map_pow, Complex.normSq_neg, Complex.normSq_I,
    one_pow, one_mul, Complex.normSq_ofReal, ← pow_two, ← pow_mul]

/-- Odd active path length makes the endpoint transfer purely imaginary. -/
theorem amplitude_star_of_odd {n : ℕ} (hn : Odd n) (θ : ℝ) :
    star (amplitude n θ) = -amplitude n θ := by
  simp only [amplitude, star_mul, star_pow, star_neg, Complex.star_def,
    Complex.conj_I, neg_neg, Complex.conj_ofReal, hn.neg_pow]
  ring

/-- The odd-chain commutator contributes exactly four times the sine-power profile. -/
theorem odd_commutator_normSq {n : ℕ} (hn : Odd n) (θ : ℝ) :
    Complex.normSq (star (amplitude n θ) - amplitude n θ) =
      4 * Real.sin θ ^ (2 * n) := by
  rw [amplitude_star_of_odd hn]
  have he (z : ℂ) : -z - z = -2 * z := by ring
  rw [he, Complex.normSq_mul, amplitude_normSq]
  norm_num

end
end PC3084.EndpointScalar

#print axioms PC3084.EndpointScalar.amplitude_normSq
#print axioms PC3084.EndpointScalar.amplitude_star_of_odd
#print axioms PC3084.EndpointScalar.odd_commutator_normSq
