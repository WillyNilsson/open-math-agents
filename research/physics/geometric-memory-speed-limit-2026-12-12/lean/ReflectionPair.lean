import Mathlib

/-! Actual two-dimensional principal-angle block identities. The
geometric research note proves how an SVD assembles these blocks for
two arbitrary equal-rank projections. -/
namespace PhysicsResearch.ReflectionPair
noncomputable section
open Matrix
open scoped BigOperators

def first : Matrix (Fin 2) (Fin 2) ℝ := !![1,0;0,0]

def tilted (x : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  !![(Real.cos x)^2,Real.cos x*Real.sin x;
     Real.cos x*Real.sin x,(Real.sin x)^2]

def reflection (P : Matrix (Fin 2) (Fin 2) ℝ) :
    Matrix (Fin 2) (Fin 2) ℝ := (2:ℝ) • P-1

theorem first_square : first*first=first := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [first,Matrix.mul_apply,Fin.sum_univ_two]

theorem tilted_square (x : ℝ) : tilted x*tilted x=tilted x := by
  ext i j
  have h := Real.sin_sq_add_cos_sq x
  fin_cases i <;> fin_cases j <;>
    simp [tilted,Matrix.mul_apply,Fin.sum_univ_two] <;>
    nlinarith only [h,congrArg (fun y:ℝ => y*(Real.cos x)^2) h,
      congrArg (fun y:ℝ => y*(Real.sin x)^2) h,
      congrArg (fun y:ℝ => y*(Real.cos x*Real.sin x)) h]

theorem difference_square (x : ℝ) :
    (first-tilted x)*(first-tilted x) =
      ((Real.sin x)^2) • (1:Matrix (Fin 2) (Fin 2) ℝ) := by
  ext i j
  have h := Real.sin_sq_add_cos_sq x
  fin_cases i <;> fin_cases j <;>
    simp [first,tilted,Matrix.mul_apply,Fin.sum_univ_two,Matrix.one_apply] <;>
    nlinarith only [h,congrArg (fun y:ℝ => y*(Real.cos x)^2) h,
      congrArg (fun y:ℝ => y*(Real.sin x)^2) h,
      congrArg (fun y:ℝ => y*(Real.cos x*Real.sin x)) h]

theorem product_reflections (x : ℝ) :
    reflection (tilted x)*reflection first =
      !![Real.cos (2*x),-Real.sin (2*x);
         Real.sin (2*x),Real.cos (2*x)] := by
  ext i j
  have h := Real.sin_sq_add_cos_sq x
  fin_cases i <;> fin_cases j <;>
    simp [reflection,tilted,first,Matrix.mul_apply,Fin.sum_univ_two,Matrix.one_apply,
      Real.cos_two_mul,Real.sin_two_mul] <;> nlinarith only [h]

end
end PhysicsResearch.ReflectionPair
