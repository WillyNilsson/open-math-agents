import LocalSeparation

open Matrix Kronecker
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.LocalWitness
noncomputable section
open PC3084.SpinTransfer PC3084.SpinDynamics PC3084.ParityGibbs
open PC3084.InteractingWitness PC3084.MajoranaCompletion
open PC3084.ResponseStability

local instance sixDecidableThermal : DecidableEq (Qubits 6) := qubitsDecidableEq 6

/-- Arbitrary zero-field, nearest-neighbor Ising preparation Hamiltonian. -/
def isingPreparation (w : Fin 5 → ℝ) : Op 6 :=
  ∑ e, (w e : ℂ) • (onSite 6 e.castSucc pauliZ * onSite 6 e.succ pauliZ)

lemma zz_star (i j : Fin 6) :
    (onSite 6 i pauliZ * onSite 6 j pauliZ)ᴴ =
      onSite 6 i pauliZ * onSite 6 j pauliZ := by
  rw [Matrix.conjTranspose_mul, density_star, density_star, (densities_commute 6 j i).eq]

theorem isingPreparation_isHermitian (w : Fin 5 → ℝ) : (isingPreparation w).IsHermitian := by
  change (isingPreparation w)ᴴ = isingPreparation w
  unfold isingPreparation
  rw [Matrix.conjTranspose_sum]
  apply Finset.sum_congr rfl
  intro e _
  rw [Matrix.conjTranspose_smul, zz_star]
  simp only [Complex.star_def, Complex.conj_ofReal]

lemma output_commutes_zz (i j : Fin 6) :
    Commute output (onSite 6 i pauliZ * onSite 6 j pauliZ) := by
  change output * (onSite 6 i pauliZ * onSite 6 j pauliZ) =
    (onSite 6 i pauliZ * onSite 6 j pauliZ) * output
  calc
    _ = (output * onSite 6 i pauliZ) * onSite 6 j pauliZ := by rw [mul_assoc]
    _ = -(onSite 6 i pauliZ * (output * onSite 6 j pauliZ)) := by
      rw [output_anti]; noncomm_ring
    _ = _ := by rw [output_anti]; noncomm_ring

lemma channel_commutes_zz (i j k : Fin 6) :
    Commute (output * onSite 6 k pauliZ) (onSite 6 i pauliZ * onSite 6 j pauliZ) :=
  (output_commutes_zz i j).mul_left
    ((densities_commute 6 k i).mul_right (densities_commute 6 k j))

lemma channel_commutes_ising (w : Fin 5 → ℝ) (j : Fin 6) :
    Commute (output * onSite 6 j pauliZ) (isingPreparation w) := by
  change (output * onSite 6 j pauliZ) * isingPreparation w =
    isingPreparation w * (output * onSite 6 j pauliZ)
  unfold isingPreparation
  simp only [Matrix.mul_sum, Matrix.sum_mul, mul_smul_comm, smul_mul_assoc]
  apply Finset.sum_congr rfl
  intro e _
  rw [(channel_commutes_zz e.castSucc e.succ j).eq]

/-- Every channel has response four in the actual Ising Gibbs preparation,
at every positive temperature and arbitrary real edge couplings. -/
theorem local_thermal_channel (w : Fin 5 → ℝ) (T : ℝ) (hT : 0 < T) (j : Fin 6) :
    sourceDensityResponse 6 output (gibbsDensity (isingPreparation w) T) j = 4 := by
  unfold sourceDensityResponse
  rw [output_commutator, density_response_unitary _ _ _
    (gibbsDensity_posSemidef _ T (isingPreparation_isHermitian w) hT)
    (gibbsDensity_trace _ T (isingPreparation_isHermitian w) hT)
    (output_channel_unitary j)
    (gibbsDensity_commute _ _ T (isingPreparation_isHermitian w) (channel_commutes_ising w j))]
  norm_num [Complex.normSq]

theorem local_thermal_collective (w : Fin 5 → ℝ) (T : ℝ) (hT : 0 < T) :
    (∑ j, sourceDensityResponse 6 output (gibbsDensity (isingPreparation w) T) j) = 24 := by
  norm_num [local_thermal_channel w T hT]

/-- The state in the thermal response theorem is the normalized matrix exponential. -/
theorem preparation_density_eq_exp (w : Fin 5 → ℝ) (T : ℝ) (hT : 0 < T) :
    gibbsDensity (isingPreparation w) T =
      ((partition (isingPreparation w) T).re)⁻¹ •
      NormedSpace.exp ((-(T : ℂ)⁻¹) • isingPreparation w) :=
  gibbsDensity_eq_exp _ T (isingPreparation_isHermitian w) hT

end
end PC3084.LocalWitness
