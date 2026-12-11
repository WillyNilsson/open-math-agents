import LocalProtocol

open Matrix Kronecker
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.LocalWitness
noncomputable section
open PC3084.SpinTransfer PC3084.SpinDynamics PC3084.ParityGibbs
open PC3084.InteractingWitness PC3084.MajoranaCompletion
open PC3084.ResponseStability

local instance sixDecidableSeparation : DecidableEq (Qubits 6) := qubitsDecidableEq 6

theorem pulse_parity_preserved (p : Fin 5) : Commute (pulse p) (parity 6) := by
  change pulse p * parity 6 = parity 6 * pulse p
  rw [pulse_words]
  fin_cases p <;>
    simp [word6, parity, ← Matrix.mul_kronecker_mul, pauliXZ, pauliZX, pauliZ_sq,
      Matrix.smul_kronecker, Matrix.kronecker_smul, smul_smul,
      tensor_neg_left, tensor_neg_right, Complex.I_mul_I]

lemma output_eq_stage : output = stage 5 := exact_output

lemma output_star : outputᴴ = output := by rw [output_eq_stage]; exact stage_star _
lemma output_sq : output * output = 1 := by rw [output_eq_stage]; exact stage_sq _

theorem output_norm : ‖output‖ = 1 :=
  PC3084.SpinNorms.hermitian_involution_norm _ output_star output_sq

lemma output_anti (j : Fin 6) :
    output * onSite 6 j pauliZ = -(onSite 6 j pauliZ * output) := by
  rw [exact_output]
  fin_cases j <;>
    simp [site0, site1, site2, site3, site4, site5, word6,
      ← Matrix.mul_kronecker_mul, pauliXZ, pauliZX, pauliYZ, pauliZY,
      Matrix.smul_kronecker, Matrix.kronecker_smul, tensor_neg_left, tensor_neg_right]

/-- The maximally mixed six-qubit density. -/
def mixed : Op 6 := (1/64 : ℝ) • 1

lemma mixed_positive : mixed.PosSemidef := by
  exact Matrix.PosSemidef.smul Matrix.PosSemidef.one (by norm_num : (0:ℝ) ≤ 1/64)

lemma mixed_trace : mixed.trace = 1 := by
  simp [mixed, Matrix.trace_smul, Matrix.trace_one, Qubits]

lemma mixed_commute (P : Op 6) : Commute P mixed := by
  change P * ((1/64 : ℝ) • 1) = ((1/64 : ℝ) • 1) * P
  simp

lemma output_channel_unitary (j : Fin 6) :
    (output * onSite 6 j pauliZ)ᴴ * (output * onSite 6 j pauliZ) = 1 := by
  rw [Matrix.conjTranspose_mul, density_star, output_star]
  calc
    _ = onSite 6 j pauliZ * (output * output) * onSite 6 j pauliZ := by noncomm_ring
    _ = 1 := by rw [output_sq, mul_one, density_sq]

lemma output_commutator (j : Fin 6) :
    comm output (onSite 6 j pauliZ) = (2 : ℂ) • (output * onSite 6 j pauliZ) := by
  have hr : onSite 6 j pauliZ * output = -(output * onSite 6 j pauliZ) := by
    rw [output_anti]; simp
  unfold PC3084.SpinTransfer.comm
  rw [hr]
  module

/-- Every local Z probe has exact regularized squared-commutator response four. -/
theorem local_channel_response (j : Fin 6) : sourceDensityResponse 6 output mixed j = 4 := by
  unfold sourceDensityResponse
  rw [output_commutator, density_response_unitary _ _ _ mixed_positive mixed_trace
    (output_channel_unitary j) (mixed_commute _)]
  norm_num [Complex.normSq]

theorem local_collective_response : (∑ j, sourceDensityResponse 6 output mixed j) = 24 := by
  norm_num [local_channel_response]

/-- A nearest-neighbor two-body driven evolution exceeds the quadratic orbit budget. -/
theorem local_not_orthogonal_bilinear
    (R : Matrix (MajoranaCoordinates 6) (MajoranaCoordinates 6) ℝ)
    (hR : R * Rᵀ = 1) (a b : MajoranaCoordinates 6) (hab : a ≠ b) :
    output ≠ rotatedSource 6 R a b := by
  intro heq
  have hb := (orthogonal_source_all_state_bound 6 R hR a b hab mixed mixed_positive mixed_trace).2.2
  rw [← heq, local_collective_response] at hb
  norm_num at hb

theorem local_not_static_quadratic
    (M : Matrix (MajoranaCoordinates 6) (MajoranaCoordinates 6) ℝ)
    (hM : Mᵀ = -M) (t : ℝ) (i : Fin 6) :
    output ≠ timeEvolution (majoranaHamiltonian 6 M) (onSite 6 i pauliZ) t := by
  intro heq
  have hb := static_quadratic_all_state_bound 6 M hM t i mixed mixed_positive mixed_trace
  rw [← heq, local_collective_response] at hb
  norm_num at hb

/-- Positive operator-norm distance from every rotated normalized Majorana bilinear. -/
theorem local_distance_from_orthogonal_bilinear
    (R : Matrix (MajoranaCoordinates 6) (MajoranaCoordinates 6) ℝ)
    (hR : R * Rᵀ = 1) (a b : MajoranaCoordinates 6) (hab : a ≠ b) :
    sixModeGap ≤ ‖output - rotatedSource 6 R a b‖ := by
  let B : Fin 6 → Op 6 := fun j => onSite 6 j pauliZ
  have hB (j : Fin 6) : ‖B j‖ ≤ 1 :=
    (PC3084.SpinNorms.hermitian_involution_norm _ (density_star _ _) (density_sq _ _)).le
  have hX : response mixed output B = 24 := local_collective_response
  have hY : response mixed (rotatedSource 6 R a b) B ≤ 16 :=
    (orthogonal_source_all_state_bound 6 R hR a b hab mixed mixed_positive mixed_trace).2.2
  have hd := distance_lower_bound mixed output (rotatedSource 6 R a b) B
    mixed_positive mixed_trace hB (by norm_num) 16 hY
  rw [hX] at hd
  have hs : (0 : ℝ) ≤ Real.sqrt 24 - 4 := by
    have h := (Real.lt_sqrt (show (0:ℝ) ≤ 4 by norm_num)).2 (show (4:ℝ)^2 < 24 by norm_num)
    linarith
  have h16 : Real.sqrt (16:ℝ) = 4 := by
    rw [show (16:ℝ) = 4^2 by norm_num, Real.sqrt_sq (by norm_num)]
  simpa only [h16, max_eq_right hs, Fintype.card_fin, Nat.cast_ofNat, sixModeGap] using hd

end
end PC3084.LocalWitness
