import SpinFiveTransfer
import StaticClosure

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.LocalStatic
noncomputable section
open PC3084.SpinTransfer PC3084.SpinDynamics
open PC3084.InteractingWitness PC3084.LocalWitness

local instance sixDecidableStaticEvolution : DecidableEq (Qubits 6) := qubitsDecidableEq 6

def rawAction : Fin 6 → Op 6 := ![
  (-2*Complex.I*(Real.sqrt 5:ℂ)/3) • stage 1,
  (2*Complex.I*(Real.sqrt 5:ℂ)/3) • stage 0 + (-4*Complex.I*(Real.sqrt 2:ℂ)/3) • stage 2,
  (4*Complex.I*(Real.sqrt 2:ℂ)/3) • stage 1 + (-2*Complex.I) • stage 3,
  (2*Complex.I) • stage 2 + (-4*Complex.I*(Real.sqrt 2:ℂ)/3) • stage 4,
  (4*Complex.I*(Real.sqrt 2:ℂ)/3) • stage 3 + (-2*Complex.I*(Real.sqrt 5:ℂ)/3) • stage 5,
  (2*Complex.I*(Real.sqrt 5:ℂ)/3) • stage 4]

theorem static_stage_action (r : Fin 6) : comm staticHamiltonian (stage r) = rawAction r := by
  unfold staticHamiltonian
  rw [PC3084.LocalStatic.comm_add_left, PC3084.LocalStatic.comm_add_left,
    PC3084.LocalStatic.comm_add_left, PC3084.LocalStatic.comm_add_left]
  rw [PC3084.LocalStatic.comm_smul_left, PC3084.LocalStatic.comm_smul_left,
    PC3084.LocalStatic.comm_smul_left, PC3084.LocalStatic.comm_smul_left]
  rw [pulse_stage_commutator, pulse_stage_commutator, pulse_stage_commutator,
    pulse_stage_commutator, pulse_stage_commutator]
  fin_cases r <;> norm_num [rawAction] <;> module

def scaleFactor : Fin 6 → ℂ := ![
  1, -Complex.I*(Real.sqrt 5:ℂ), -((Real.sqrt 5:ℂ)*(Real.sqrt 2:ℂ)),
  Complex.I*(Real.sqrt 5:ℂ)*(Real.sqrt 2:ℂ), (Real.sqrt 5:ℂ), -Complex.I]

lemma scaledStage_factor (r : Fin 6) : scaledStage r = scaleFactor r • stage r := by
  fin_cases r <;> simp [scaledStage, scaleFactor]

lemma scaled_action (r : Fin 6) :
    comm staticHamiltonian (scaledStage r) = scaleFactor r • rawAction r := by
  rw [scaledStage_factor, PC3084.LocalStatic.comm_smul_right, static_stage_action]

/-- The actual adjoint action is the integer-weight spin-5/2 chain. -/
theorem static_scaled_closure (r : Fin 6) :
    comm staticHamiltonian (scaledStage r) =
      (2/3 : ℂ) • ∑ j, integerChain r j • scaledStage j := by
  calc
    _ = scaleFactor r • rawAction r := scaled_action r
    _ = _ := by
      fin_cases r <;> norm_num [scaleFactor, rawAction, integerChain,
        scaledStage, Fin.sum_univ_succ]
      all_goals
        match_scalars
        all_goals try simp only [Complex.coe_algebraMap]
        all_goals ring_nf
        all_goals try simp only [sqrt_five_sq, sqrt_two_sq, Complex.I_sq]
        all_goals ring

lemma static_closed_commutator (r : Fin 6) :
    staticHamiltonian * scaledStage r - scaledStage r * staticHamiltonian =
      -(∑ j, (((-2/3 : ℂ) • integerChain) r j) • scaledStage j) := by
  change comm staticHamiltonian (scaledStage r) = _
  rw [static_scaled_closure]
  simp only [Matrix.smul_apply, smul_eq_mul, mul_smul, ← Finset.smul_sum]
  module

/-- Exact transfer under one time-independent nearest-neighbor Hamiltonian. -/
theorem static_exact_transfer :
    timeEvolution staticHamiltonian (onSite 6 5 pauliZ) (3*Real.pi/4) = output := by
  have h := heisenberg_of_closed_commutator staticHamiltonian
    ((-2/3 : ℂ) • integerChain) scaledStage static_closed_commutator
    ((((3*Real.pi/4 : ℝ) : ℂ) * Complex.I)) 0
  have hscalar : (-((((3*Real.pi/4 : ℝ) : ℂ) * Complex.I))) * (-2/3 : ℂ) =
      (((Real.pi/2 : ℝ) : ℂ) * Complex.I) := by push_cast; ring
  rw [smul_smul, hscalar] at h
  simp only [integerChain_perfect_transfer] at h
  have hs : scaledStage 0 = onSite 6 5 pauliZ := by
    simpa [scaledStage, stage] using (site5 pauliZ).symm
  rw [hs] at h
  change timeEvolution staticHamiltonian (onSite 6 5 pauliZ) (3*Real.pi/4) = _ at h
  simpa [scaledStage, stage, exact_output, ite_smul, smul_smul, Complex.I_mul_I] using h

end
end PC3084.LocalStatic
