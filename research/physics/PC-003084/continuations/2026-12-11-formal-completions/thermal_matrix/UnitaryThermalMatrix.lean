import DiagonalThermalMatrix
import Mathlib.Tactic.FunProp

/-! Unitary invariance of all three concrete matrix quantities. -/

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace ThermalMatrix
noncomputable section
open PC3084.TraceBound Unitary

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

def conjugate (U : Matrix.unitaryGroup ι ℂ) :
    Matrix ι ι ℂ ≃⋆ₐ[ℂ] Matrix ι ι ℂ :=
  Unitary.conjStarAlgAut ℂ (Matrix ι ι ℂ) U

theorem trace_conjugate (U : Matrix.unitaryGroup ι ℂ) (A : Matrix ι ι ℂ) :
    (conjugate U A).trace = A.trace := by
  rw [conjugate, Unitary.conjStarAlgAut_apply, Matrix.trace_mul_cycle,
    Unitary.coe_star_mul_self, one_mul]

theorem hsSq_conjugate (U : Matrix.unitaryGroup ι ℂ) (A : Matrix ι ι ℂ) :
    hsSq (conjugate U A) = hsSq A := by
  unfold hsSq
  change (star (conjugate U A) * conjugate U A).trace.re = (star A * A).trace.re
  rw [← map_star, ← map_mul, trace_conjugate]

theorem regularizedTrace_conjugate (U : Matrix.unitaryGroup ι ℂ) (K D : Matrix ι ι ℂ) :
    regularizedTrace (conjugate U K) (conjugate U D) = regularizedTrace K D := by
  unfold regularizedTrace
  change (conjugate U K * star (conjugate U D) * conjugate U K * conjugate U D).trace.re =
    (K * star D * K * D).trace.re
  rw [← map_star, ← map_mul, ← map_mul, ← map_mul, trace_conjugate]

theorem symmetricResponse_conjugate (U : Matrix.unitaryGroup ι ℂ) (K D : Matrix ι ι ℂ) :
    symmetricResponse (conjugate U K) (conjugate U D) = symmetricResponse K D := by
  unfold symmetricResponse
  rw [← map_mul, ← map_mul, hsSq_conjugate, hsSq_conjugate]

theorem commutator_conjugate (U : Matrix.unitaryGroup ι ℂ) (H D : Matrix ι ι ℂ) :
    commutator (conjugate U H) (conjugate U D) = conjugate U (commutator H D) := by
  simp only [commutator, map_sub, map_mul]

theorem commutatorMoment_conjugate (U : Matrix.unitaryGroup ι ℂ) (K H D : Matrix ι ι ℂ) :
    commutatorMoment (conjugate U K) (conjugate U H) (conjugate U D) =
      commutatorMoment K H D := by
  unfold commutatorMoment
  rw [commutator_conjugate, symmetricResponse_conjugate]

theorem conjugate_continuous (U : Matrix.unitaryGroup ι ℂ) : Continuous (conjugate U) := by
  change Continuous (fun A : Matrix ι ι ℂ ↦ (U : Matrix ι ι ℂ) * A * (star U : Matrix ι ι ℂ))
  fun_prop

open scoped Matrix.Norms.Operator in
theorem exp_conjugate (U : Matrix.unitaryGroup ι ℂ) (A : Matrix ι ι ℂ) :
    NormedSpace.exp (conjugate U A) = conjugate U (NormedSpace.exp A) :=
  (NormedSpace.map_exp (conjugate U) (conjugate_continuous U) A).symm

theorem conjugate_posSemidef (U : Matrix.unitaryGroup ι ℂ) (A : Matrix ι ι ℂ)
    (hA : A.PosSemidef) : (conjugate U A).PosSemidef := by
  simpa only [conjugate, Unitary.conjStarAlgAut_apply, Matrix.star_eq_conjTranspose] using
    hA.mul_mul_conjTranspose_same (U : Matrix ι ι ℂ)

end
end ThermalMatrix
