import StaticClosure

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.LocalStatic
noncomputable section
open PC3084.SpinTransfer PC3084.InteractingWitness PC3084.LocalWitness

local instance sixDecidableStaticProperties : DecidableEq (Qubits 6) := qubitsDecidableEq 6

def coupling : Fin 5 → ℝ := ![Real.sqrt 5/3, 2*Real.sqrt 2/3, 1,
  2*Real.sqrt 2/3, Real.sqrt 5/3]

lemma staticHamiltonian_eq_sum :
    staticHamiltonian = ∑ p, (coupling p : ℂ) • pulse p := by
  simp [staticHamiltonian, coupling, Fin.sum_univ_succ]
  module

lemma coupling_nonneg (p : Fin 5) : 0 ≤ coupling p := by
  fin_cases p <;> norm_num [coupling] <;> positivity

lemma coupling_le_one (p : Fin 5) : coupling p ≤ 1 := by
  have h5 : Real.sqrt (5:ℝ) ≤ 3 := (Real.sqrt_le_iff).2 ⟨by norm_num, by norm_num⟩
  have h2 : Real.sqrt (2:ℝ) ≤ 3/2 := (Real.sqrt_le_iff).2 ⟨by norm_num, by norm_num⟩
  fin_cases p <;> norm_num [coupling] <;> linarith

/-- Every local interaction has norm at most one. -/
theorem local_term_norm (p : Fin 5) : ‖(coupling p : ℂ) • pulse p‖ ≤ 1 := by
  rw [norm_smul, pulse_norm, mul_one, Complex.norm_real, Real.norm_eq_abs,
    abs_of_nonneg (coupling_nonneg p)]
  exact coupling_le_one p

theorem staticHamiltonian_isHermitian : staticHamiltonian.IsHermitian := by
  change staticHamiltonianᴴ = staticHamiltonian
  rw [staticHamiltonian_eq_sum, Matrix.conjTranspose_sum]
  apply Finset.sum_congr rfl
  intro p _
  rw [Matrix.conjTranspose_smul, pulse_star]
  simp only [Complex.star_def, Complex.conj_ofReal]

theorem staticHamiltonian_parity : Commute staticHamiltonian (parity 6) := by
  change staticHamiltonian * parity 6 = parity 6 * staticHamiltonian
  rw [staticHamiltonian_eq_sum]
  simp only [Matrix.sum_mul, Matrix.mul_sum, smul_mul_assoc, mul_smul_comm]
  apply Finset.sum_congr rfl
  intro p _
  rw [(pulse_parity_preserved p).eq]

end
end PC3084.LocalStatic
