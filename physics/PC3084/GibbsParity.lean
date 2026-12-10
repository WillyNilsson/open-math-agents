import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.LinearAlgebra.Matrix.ConjTranspose
import Mathlib.Basic.Complex.Basic
import Mathlib.Tactic.NoncommRing

/-!
# Gibbs trace of a scalar times a conserved unitary

This matrix-algebra lemma is the final thermal trace calculation in the
engineered-transfer construction. It assumes the already computed commutator is
a scalar times a unitary commuting with the Gibbs numerator. It does not construct
that Hamiltonian or prove the official counterexample target.
-/

namespace PC3084.GibbsParity

open scoped ComplexConjugate

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

theorem conserved_unitary_trace (K P : Matrix ι ι ℂ) (z : ℂ)
    (hP : P.conjTranspose * P = 1) (hKP : K * P = P * K) :
    (K * (z • P).conjTranspose * K * (z • P)).trace =
      (Complex.normSq z : ℂ) * (K * K).trace := by
  have hmatrix : K * P.conjTranspose * K * P = K * K := by
    calc
      K * P.conjTranspose * K * P = K * (P.conjTranspose * (K * P)) := by
        noncomm_ring
      _ = K * (P.conjTranspose * (P * K)) := by rw [hKP]
      _ = K * ((P.conjTranspose * P) * K) := by noncomm_ring
      _ = K * K := by rw [hP, one_mul]
  have hscale :
      K * (z • P).conjTranspose * K * (z • P) =
        (star z * z) • (K * P.conjTranspose * K * P) := by
    simp only [Matrix.conjTranspose_smul, Matrix.mul_smul, Matrix.smul_mul, smul_smul]
    rw [mul_comm z (star z)]
  rw [hscale, hmatrix, Matrix.trace_smul]
  simp only [smul_eq_mul, Complex.star_def, Complex.normSq_eq_conj_mul_self]

/-- Division by the Gibbs partition function cancels exactly once it has been
identified as `trace (K*K)`. The real part is exactly the squared scalar magnitude. -/
theorem conserved_unitary_correlator (K P : Matrix ι ι ℂ) (z : ℂ)
    (hP : P.conjTranspose * P = 1) (hKP : K * P = P * K)
    (hZ : (K * K).trace ≠ 0) :
    (((K * (z • P).conjTranspose * K * (z • P)).trace) / (K * K).trace).re =
      Complex.normSq z := by
  rw [conserved_unitary_trace K P z hP hKP, mul_div_cancel_right₀ _ hZ]
  exact Complex.ofReal_re _

end PC3084.GibbsParity

#print axioms PC3084.GibbsParity.conserved_unitary_trace
#print axioms PC3084.GibbsParity.conserved_unitary_correlator
