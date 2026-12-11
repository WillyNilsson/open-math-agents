import LocalSeparation

open Matrix Kronecker
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.LocalWitness
noncomputable section
open PC3084.SpinTransfer PC3084.SpinDynamics

local instance sixDecidablePropagator : DecidableEq (Qubits 6) := qubitsDecidableEq 6

/-- Schrödinger propagator for one pulse of duration pi/4. -/
def pulseUnitary (p : Fin 5) : Op 6 :=
  NormedSpace.exp ((-(((Real.pi/4 : ℝ) : ℂ) * Complex.I)) • pulse p)

lemma pulseUnitary_star (p : Fin 5) :
    (pulseUnitary p)ᴴ = NormedSpace.exp ((((Real.pi/4 : ℝ) : ℂ) * Complex.I) • pulse p) := by
  unfold pulseUnitary
  rw [← Matrix.exp_conjTranspose, Matrix.conjTranspose_smul, pulse_star]
  congr 2
  simp

lemma pulseUnitary_unitary (p : Fin 5) : (pulseUnitary p)ᴴ * pulseUnitary p = 1 := by
  rw [pulseUnitary_star]
  exact exp_smul_mul_neg _ _

lemma product_unitary {ι : Type*} [Fintype ι] [DecidableEq ι]
    (U V : Matrix ι ι ℂ) (hU : Uᴴ * U = 1) (hV : Vᴴ * V = 1) :
    (U * V)ᴴ * (U * V) = 1 := by
  rw [Matrix.conjTranspose_mul]
  calc
    _ = Vᴴ * (Uᴴ * U) * V := by noncomm_ring
    _ = 1 := by rw [hU, mul_one, hV]

/-- Chronological Schrödinger pulses are 4,3,2,1,0 (left-to-right edges).
The product convention makes the rightmost pulse act first. -/
def propagator : Op 6 :=
  pulseUnitary 0 * pulseUnitary 1 * pulseUnitary 2 * pulseUnitary 3 * pulseUnitary 4

theorem propagator_unitary : propagatorᴴ * propagator = 1 := by
  unfold propagator
  apply product_unitary
  · apply product_unitary
    · apply product_unitary
      · exact product_unitary _ _ (pulseUnitary_unitary 0) (pulseUnitary_unitary 1)
      · exact pulseUnitary_unitary 2
    · exact pulseUnitary_unitary 3
  · exact pulseUnitary_unitary 4

/-- The output is the actual Heisenberg observable of the pulse product. -/
theorem output_eq_propagator :
    output = propagatorᴴ * onSite 6 5 pauliZ * propagator := by
  simp only [propagator, Matrix.conjTranspose_mul]
  rw [pulseUnitary_star, pulseUnitary_star, pulseUnitary_star, pulseUnitary_star, pulseUnitary_star]
  simp only [output, timeEvolution, pulseUnitary]
  noncomm_ring

lemma pulseUnitary_parity (p : Fin 5) : Commute (pulseUnitary p) (parity 6) :=
  ((pulse_parity_preserved p).smul_left _).exp_left

theorem propagator_parity_preserved : Commute propagator (parity 6) :=
  ((((pulseUnitary_parity 0).mul_left (pulseUnitary_parity 1)).mul_left
    (pulseUnitary_parity 2)).mul_left (pulseUnitary_parity 3)).mul_left (pulseUnitary_parity 4)

/-- Total physical duration, with unit operator-norm strength at every stage. -/
theorem total_duration : (∑ _p : Fin 5, Real.pi/4) = 5 * Real.pi/4 := by
  simp
  ring

end
end PC3084.LocalWitness
