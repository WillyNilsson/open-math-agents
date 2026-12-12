import Mathlib
import Mathlib.Tactic.NoncommRing

/-! Exact linear isolation of one crossing interaction and actual
qutrit parity/phase identities. The tensor-product Hamiltonian
identification is established in the written report. -/
namespace PhysicsResearch.LocalRefocusing
noncomputable section

variable {E : Type*} [AddCommGroup E] [Module ℝ E]

/-- Difference of two local conjugations, after averaging out the
preceding edge, isolates the desired edge. -/
theorem crossing_isolation (A B : E →ₗ[ℝ] E) (C L R : E)
    (hAC : A C = -C) (hBC : B C = C)
    (hBL : B L = -L) (hAR : A R = R)
    (hAB : A (B R) = B R) :
    (1/4:ℝ) • ((C+L+R)+B (C+L+R)-A (C+L+R)-A (B (C+L+R))) = C := by
  simp only [map_add,hBC,hBL,hAC,hAR,map_neg,hAB]
  module

theorem parity_average (A : E →ₗ[ℝ] E) (C T : E)
    (hC : A C = -C) (hT : A T=T) :
    (1/2:ℝ) • ((C+T)+A (C+T))=T := by
  simp only [map_add,hC,hT]
  module

/-- A boundary-only average cannot reverse a nonzero component that
is fixed under every allowed instantaneous boundary conjugation. -/
theorem invariant_average_obstruction (F : E →ₗ[ℝ] E)
    (H : E) (hH : F H≠0)
    {ι : Type*} [Fintype ι] (A : ι → E) (w : ι → ℝ)
    (hA : ∀ i,F (A i)=F H) (hw : ∑ i,w i=1) :
    (∑ i,w i • A i)≠-H := by
  intro he
  have hh := congrArg F he
  simp only [map_sum,map_smul,map_neg,hA,← Finset.sum_smul,hw,one_smul] at hh
  have hz : (2:ℝ) • F H=0 := by
    calc
      _ = F H+F H := two_smul ℝ _
      _ = -F H+F H := congrArg (fun y=>y+F H) hh
      _ = 0 := neg_add_cancel _
  exact hH ((smul_eq_zero.mp hz).resolve_left (by norm_num))

open Matrix

def shift3 : Matrix (Fin 3) (Fin 3) ℂ := !![0,0,0;1,0,0;0,1,0]
def lowerTop3 : Matrix (Fin 3) (Fin 3) ℂ := !![0,0,1;0,0,0;0,0,0]
def parity3 : Matrix (Fin 3) (Fin 3) ℂ := !![1,0,0;0,-1,0;0,0,1]
def quarter3 : Matrix (Fin 3) (Fin 3) ℂ := !![1,0,0;0,Complex.I,0;0,0,-1]

theorem parity_shift : parity3*shift3*parity3ᴴ = -shift3 := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [parity3,shift3,Matrix.mul_apply,Matrix.conjTranspose_apply,Fin.sum_univ_three]

theorem parity_top : parity3*lowerTop3*parity3ᴴ = lowerTop3 := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [parity3,lowerTop3,Matrix.mul_apply,Matrix.conjTranspose_apply,Fin.sum_univ_three]

theorem quarter_top : quarter3*lowerTop3*quarter3ᴴ = -lowerTop3 := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [quarter3,lowerTop3,Matrix.mul_apply,Matrix.conjTranspose_apply,Fin.sum_univ_three]

end
end PhysicsResearch.LocalRefocusing
