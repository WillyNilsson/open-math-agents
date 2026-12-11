import LocalSharpGap

open Matrix Kronecker
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.LocalStatic
noncomputable section
open PC3084.SpinTransfer PC3084.SpinDynamics
open PC3084.InteractingWitness PC3084.LocalWitness

local instance sixDecidableStaticClosure : DecidableEq (Qubits 6) := qubitsDecidableEq 6

/-- The five actual adjacent-edge generators close on six Pauli strings. -/
theorem pulse_stage_commutator (p : Fin 5) (r : Fin 6) :
    comm (pulse p) (stage r) =
      (if r = p.castSucc then (-2 * Complex.I) • stage p.succ else 0) +
      (if r = p.succ then (2 * Complex.I) • stage p.castSucc else 0) := by
  rw [pulse_words]
  fin_cases p <;> fin_cases r <;>
    norm_num [PC3084.SpinTransfer.comm, stage, word6,
      ← Matrix.mul_kronecker_mul, pauliX_sq, pauliY_sq, pauliZ_sq,
      pauliXY, pauliYX, pauliYZ, pauliZY, pauliXZ, pauliZX,
      Matrix.smul_kronecker, Matrix.kronecker_smul, smul_smul,
      tensor_neg_left, tensor_neg_right, Complex.I_mul_I] <;> module

/-- Fixed, bounded, nearest-neighbor two-body Hamiltonian. -/
def staticHamiltonian : Op 6 :=
  ((Real.sqrt 5 : ℂ)/3) • pulse 0 +
  ((2 * Real.sqrt 2 : ℂ)/3) • pulse 1 + pulse 2 +
  ((2 * Real.sqrt 2 : ℂ)/3) • pulse 3 +
  ((Real.sqrt 5 : ℂ)/3) • pulse 4

/-- A phase and binomial-weight change of the exact Pauli basis. -/
def scaledStage : Fin 6 → Op 6 := ![
  stage 0,
  (-Complex.I * (Real.sqrt 5 : ℂ)) • stage 1,
  (-((Real.sqrt 5 : ℂ) * (Real.sqrt 2 : ℂ))) • stage 2,
  (Complex.I * (Real.sqrt 5 : ℂ) * (Real.sqrt 2 : ℂ)) • stage 3,
  (Real.sqrt 5 : ℂ) • stage 4,
  (-Complex.I) • stage 5]

lemma sqrt_five_sq : (Real.sqrt 5 : ℂ)^2 = 5 := by
  norm_cast
  exact Real.sq_sqrt (by norm_num)
lemma sqrt_two_sq : (Real.sqrt 2 : ℂ)^2 = 2 := by
  norm_cast
  exact Real.sq_sqrt (by norm_num)

lemma comm_add_left (A B C : Op 6) : comm (A+B) C = comm A C + comm B C := by
  unfold PC3084.SpinTransfer.comm
  noncomm_ring
lemma comm_smul_left (z : ℂ) (A B : Op 6) : comm (z • A) B = z • comm A B := by
  simp [PC3084.SpinTransfer.comm, smul_sub]
lemma comm_smul_right (z : ℂ) (A B : Op 6) : comm A (z • B) = z • comm A B := by
  simp [PC3084.SpinTransfer.comm, smul_sub]

end
end PC3084.LocalStatic
