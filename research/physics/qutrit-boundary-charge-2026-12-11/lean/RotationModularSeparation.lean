import Mathlib
import Mathlib.Tactic.NoncommRing

/-! Exact modular arithmetic and gauge identities for the fixed alphabet.
The physical Clifford realization and the LPS spectral gap are separate. -/
namespace PhysicsResearch.FixedAlphabet
open Matrix
open scoped BigOperators

local instance : Fact (Nat.Prime 13) := ⟨by decide⟩

abbrev M3 := Matrix (Fin 3) (Fin 3) (ZMod 13)

def rx : M3 := !![5,0,0; 0,-3,-4; 0,4,-3]
def ry : M3 := !![-3,0,4; 0,5,0; -4,0,-3]
def rz : M3 := !![-3,-4,0; 4,-3,0; 0,0,5]
def generators : Fin 8 → M3 :=
  ![(5:ZMod 13) • 1, (5:ZMod 13) • 1, rx, rxᵀ, ry, ryᵀ, rz, rzᵀ]

theorem generator_orthogonal (j : Fin 8) :
    generators j * (generators j)ᵀ = (25:ZMod 13) • (1:M3) := by
  fin_cases j <;> decide

def rotationNumerator : List (Fin 8) → M3
  | [] => 1
  | a::w => generators a * rotationNumerator w

theorem numerator_orthogonal (w : List (Fin 8)) :
    rotationNumerator w * (rotationNumerator w)ᵀ =
      ((25:ZMod 13)^w.length) • (1:M3) := by
  induction w with
  | nil => simp [rotationNumerator]
  | cons a w ih =>
    rw [rotationNumerator,Matrix.transpose_mul]
    calc
      _ = generators a * (rotationNumerator w * (rotationNumerator w)ᵀ) *
            (generators a)ᵀ := by noncomm_ring
      _ = ((25:ZMod 13)^w.length) • (generators a * (generators a)ᵀ) := by
        rw [ih,mul_smul_comm,mul_one,smul_mul_assoc]
      _ = _ := by
        rw [generator_orthogonal,smul_smul,List.length_cons,pow_succ]

def baseForm : M3 := !![0,1,0;1,0,0;0,0,0]

/-- Numerator of 13 h^T C h, reduced modulo 13. -/
def shiftedForm : M3 := !![0,5,-12;5,0,0;-12,0,0]

theorem shiftedForm_entry : shiftedForm 0 1 = (5:ZMod 13) := by decide

theorem mod_conjugate_nonzero (A : M3) (c : ZMod 13) (hc : c ≠ 0)
    (hA : A*Aᵀ = c • (1:M3)) : Aᵀ*shiftedForm*A ≠ 0 := by
  intro hz
  have he : A*(Aᵀ*shiftedForm*A)*Aᵀ = (c*c) • shiftedForm := by
    calc
      _ = (A*Aᵀ)*shiftedForm*(A*Aᵀ) := by noncomm_ring
      _ = _ := by
        rw [hA,smul_mul_assoc,one_mul,mul_smul_comm,mul_one,smul_smul]
  rw [hz,mul_zero,zero_mul] at he
  have hentry := congrArg (fun M : M3 => M 0 1) he.symm
  have hzero : (c*c)*(5:ZMod 13)=0 := by
    simpa [Matrix.smul_apply,smul_eq_mul,shiftedForm_entry] using hentry
  exact (mul_ne_zero (mul_ne_zero hc hc) (by decide : (5:ZMod 13) ≠ 0)) hzero

theorem every_rotation_shifted_nonzero (w : List (Fin 8)) :
    (rotationNumerator w)ᵀ * shiftedForm * rotationNumerator w ≠ 0 :=
  mod_conjugate_nonzero _ _ (pow_ne_zero _ (by decide)) (numerator_orthogonal w)

theorem exact_modular_support_separation (v w : List (Fin 8)) :
    (13:ZMod 13) • ((rotationNumerator v)ᵀ * baseForm * rotationNumerator v) ≠
      (rotationNumerator w)ᵀ * shiftedForm * rotationNumerator w := by
  have h13 : (13:ZMod 13)=0 := by decide
  rw [h13,zero_smul]
  exact Ne.symm (every_rotation_shifted_nonzero w)

/-- Gauge recursion makes the transformed edge depend on the local link
matrix alone, rather than the cumulative rotation. -/
theorem local_gauge_edge (D R S : Matrix (Fin 3) (Fin 3) ℝ)
    (hD : Dᵀ=D) (hD2 : D*D=1) (hR : Rᵀ*R=1) :
    (D*R*D*S)ᵀ*D*R = Sᵀ*D := by
  simp only [Matrix.transpose_mul,hD]
  calc
    _ = Sᵀ*D*Rᵀ*(D*D)*R := by noncomm_ring
    _ = Sᵀ*D*(Rᵀ*R) := by rw [hD2,mul_one]; noncomm_ring
    _ = _ := by rw [hR,mul_one]

end PhysicsResearch.FixedAlphabet
