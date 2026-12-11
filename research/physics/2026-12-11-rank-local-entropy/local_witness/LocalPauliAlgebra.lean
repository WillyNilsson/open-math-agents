import ResponseStability

open Matrix Kronecker
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.LocalWitness
noncomputable section
open PC3084.SpinTransfer PC3084.SpinDynamics PC3084.ParityGibbs
open PC3084.InteractingWitness PC3084.MajoranaCompletion

local instance sixDecidable : DecidableEq (Qubits 6) := qubitsDecidableEq 6

def word6 (A B C D E F : OneQubit) : Op 6 :=
  ((((((1 : Op 0) ⊗ₖ A) ⊗ₖ B) ⊗ₖ C) ⊗ₖ D) ⊗ₖ E) ⊗ₖ F

lemma pauliY_star : pauliYᴴ = pauliY := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [pauliY]

lemma pauliY_sq : pauliY * pauliY = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [pauliY, Matrix.mul_apply, Fin.sum_univ_two]

lemma pauliXY : pauliX * pauliY = Complex.I • pauliZ := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [pauliX, pauliY, pauliZ, Matrix.mul_apply, Fin.sum_univ_two]

lemma pauliYX : pauliY * pauliX = -Complex.I • pauliZ := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [pauliX, pauliY, pauliZ, Matrix.mul_apply, Fin.sum_univ_two]

lemma pauliYZ : pauliY * pauliZ = Complex.I • pauliX := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [pauliX, pauliY, pauliZ, Matrix.mul_apply, Fin.sum_univ_two]

lemma pauliZY : pauliZ * pauliY = -Complex.I • pauliX := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [pauliX, pauliY, pauliZ, Matrix.mul_apply, Fin.sum_univ_two]

lemma pauliXZ : pauliX * pauliZ = -Complex.I • pauliY := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [pauliX, pauliY, pauliZ, Matrix.mul_apply, Fin.sum_univ_two]

lemma pauliZX : pauliZ * pauliX = Complex.I • pauliY := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [pauliX, pauliY, pauliZ, Matrix.mul_apply, Fin.sum_univ_two]

lemma site0 (A : OneQubit) : onSite 6 0 A = word6 A 1 1 1 1 1 := by
  change onSite 6 ((((((Fin.last 0).castSucc).castSucc).castSucc).castSucc).castSucc) A = _
  simp only [onSite_castSucc, onSite_last, word6]
lemma site1 (A : OneQubit) : onSite 6 1 A = word6 1 A 1 1 1 1 := by
  change onSite 6 (((((Fin.last 1).castSucc).castSucc).castSucc).castSucc) A = _
  simp only [onSite_castSucc, onSite_last, word6, Matrix.one_kronecker_one]
lemma site2 (A : OneQubit) : onSite 6 2 A = word6 1 1 A 1 1 1 := by
  change onSite 6 ((((Fin.last 2).castSucc).castSucc).castSucc) A = _
  simp only [onSite_castSucc, onSite_last, word6, Matrix.one_kronecker_one]
lemma site3 (A : OneQubit) : onSite 6 3 A = word6 1 1 1 A 1 1 := by
  change onSite 6 (((Fin.last 3).castSucc).castSucc) A = _
  simp only [onSite_castSucc, onSite_last, word6, Matrix.one_kronecker_one]
lemma site4 (A : OneQubit) : onSite 6 4 A = word6 1 1 1 1 A 1 := by
  change onSite 6 ((Fin.last 4).castSucc) A = _
  simp only [onSite_castSucc, onSite_last, word6, Matrix.one_kronecker_one]
lemma site5 (A : OneQubit) : onSite 6 5 A = word6 1 1 1 1 1 A := by
  change onSite 6 (Fin.last 5) A = _
  simp only [onSite_last, word6, Matrix.one_kronecker_one]

end
end PC3084.LocalWitness
