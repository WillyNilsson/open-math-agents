import LocalPauliAlgebra

open Matrix Kronecker
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.LocalWitness
noncomputable section
open PC3084.SpinTransfer PC3084.SpinDynamics PC3084.ParityGibbs
open PC3084.InteractingWitness PC3084.MajoranaCompletion

local instance sixDecidableProtocol : DecidableEq (Qubits 6) := qubitsDecidableEq 6

/-- Five two-site generators on successive adjacent edges, read from right to left. -/
def pulse : Fin 5 → Op 6 := ![
  onSite 6 4 pauliX * onSite 6 5 pauliX,
  onSite 6 3 pauliZ * onSite 6 4 pauliZ,
  onSite 6 2 pauliX * onSite 6 3 pauliX,
  onSite 6 1 pauliZ * onSite 6 2 pauliZ,
  onSite 6 0 pauliX * onSite 6 1 pauliX]

/-- Exact Pauli observables after successive quarter-turn conjugations. -/
def stage : Fin 6 → Op 6 := ![
  word6 1 1 1 1 1 pauliZ,
  word6 1 1 1 1 pauliX pauliY,
  -word6 1 1 1 pauliZ pauliY pauliY,
  -word6 1 1 pauliX pauliY pauliY pauliY,
  word6 1 pauliZ pauliY pauliY pauliY pauliY,
  word6 pauliX pauliY pauliY pauliY pauliY pauliY]

lemma pulse_words : pulse = ![
  word6 1 1 1 1 pauliX pauliX,
  word6 1 1 1 pauliZ pauliZ 1,
  word6 1 1 pauliX pauliX 1 1,
  word6 1 pauliZ pauliZ 1 1 1,
  word6 pauliX pauliX 1 1 1 1] := by
  funext p
  fin_cases p <;>
    simp [pulse, site0, site1, site2, site3, site4, site5, word6,
      ← Matrix.mul_kronecker_mul]

/-- Each generator is exactly a product of operators on neighboring sites. -/
theorem pulse_nearest_neighbor (p : Fin 5) :
    ∃ (e : Fin 5) (A : OneQubit), (A = pauliX ∨ A = pauliZ) ∧
      pulse p = onSite 6 e.castSucc A * onSite 6 e.succ A := by
  fin_cases p
  · exact ⟨4, pauliX, Or.inl rfl, rfl⟩
  · exact ⟨3, pauliZ, Or.inr rfl, rfl⟩
  · exact ⟨2, pauliX, Or.inl rfl, rfl⟩
  · exact ⟨1, pauliZ, Or.inr rfl, rfl⟩
  · exact ⟨0, pauliX, Or.inl rfl, rfl⟩

lemma pulse_star (p : Fin 5) : (pulse p)ᴴ = pulse p := by
  rw [pulse_words]
  fin_cases p <;>
    simp [word6, Matrix.conjTranspose_kronecker, pauliX_star, pauliZ_star]

lemma pulse_sq (p : Fin 5) : pulse p * pulse p = 1 := by
  rw [pulse_words]
  fin_cases p <;>
    simp [word6, ← Matrix.mul_kronecker_mul, pauliX_sq, pauliZ_sq]

theorem pulse_norm (p : Fin 5) : ‖pulse p‖ = 1 :=
  PC3084.SpinNorms.hermitian_involution_norm _ (pulse_star p) (pulse_sq p)

lemma stage_star (j : Fin 6) : (stage j)ᴴ = stage j := by
  fin_cases j <;>
    simp [stage, word6, Matrix.conjTranspose_kronecker,
      pauliX_star, pauliY_star, pauliZ_star]

lemma stage_sq (j : Fin 6) : stage j * stage j = 1 := by
  fin_cases j <;>
    simp [stage, word6, ← Matrix.mul_kronecker_mul,
      pauliX_sq, pauliY_sq, pauliZ_sq]

lemma pulse_stage_product (p : Fin 5) :
    pulse p * stage p.castSucc = -Complex.I • stage p.succ := by
  rw [pulse_words]
  fin_cases p <;>
    simp [stage, word6, ← Matrix.mul_kronecker_mul, pauliXZ, pauliZX,
      Matrix.smul_kronecker, Matrix.kronecker_smul, tensor_neg_left, tensor_neg_right]

lemma quarter_rotation_of_product {ι : Type*} [Fintype ι] [DecidableEq ι]
    (H A B : Matrix ι ι ℂ) (hH : Hᴴ = H) (hA : Aᴴ = A) (hB : Bᴴ = B)
    (hsq : H * H = 1) (hp : H * A = -Complex.I • B) :
    timeEvolution H A (Real.pi / 4) = B := by
  have hrev : A * H = Complex.I • B := by
    have h := congrArg Matrix.conjTranspose hp
    simpa [Matrix.conjTranspose_mul, Matrix.conjTranspose_smul, hH, hA, hB,
      Complex.star_def] using h
  have ha : H * A = -(A * H) := by rw [hp, hrev]; simp
  rw [timeEvolution_involution H A hsq ha]
  have ht : 2 * (Real.pi / 4) = Real.pi / 2 := by ring
  rw [ht, Real.cos_pi_div_two, Real.sin_pi_div_two, hp]
  simp [smul_smul, Complex.I_mul_I]

/-- The displayed Pauli stages are derived from actual matrix exponentials. -/
theorem exact_pulse (p : Fin 5) :
    timeEvolution (pulse p) (stage p.castSucc) (Real.pi / 4) = stage p.succ :=
  quarter_rotation_of_product _ _ _ (pulse_star p) (stage_star _) (stage_star _)
    (pulse_sq p) (pulse_stage_product p)

/-- Sequential exact Heisenberg conjugations. -/
def output : Op 6 :=
  timeEvolution (pulse 4)
    (timeEvolution (pulse 3)
      (timeEvolution (pulse 2)
        (timeEvolution (pulse 1)
          (timeEvolution (pulse 0) (onSite 6 5 pauliZ) (Real.pi/4))
          (Real.pi/4))
        (Real.pi/4))
      (Real.pi/4))
    (Real.pi/4)

theorem exact_output : output = word6 pauliX pauliY pauliY pauliY pauliY pauliY := by
  have hs : onSite 6 5 pauliZ = stage 0 := by simpa [stage] using site5 pauliZ
  have h0 : timeEvolution (pulse 0) (stage 0) (Real.pi/4) = stage 1 := by
    simpa using exact_pulse (0 : Fin 5)
  have h1 : timeEvolution (pulse 1) (stage 1) (Real.pi/4) = stage 2 := by
    simpa using exact_pulse (1 : Fin 5)
  have h2 : timeEvolution (pulse 2) (stage 2) (Real.pi/4) = stage 3 := by
    simpa using exact_pulse (2 : Fin 5)
  have h3 : timeEvolution (pulse 3) (stage 3) (Real.pi/4) = stage 4 := by
    simpa using exact_pulse (3 : Fin 5)
  have h4 : timeEvolution (pulse 4) (stage 4) (Real.pi/4) = stage 5 := by
    simpa using exact_pulse (4 : Fin 5)
  unfold output
  rw [hs, h0, h1, h2, h3, h4]
  rfl

end
end PC3084.LocalWitness
