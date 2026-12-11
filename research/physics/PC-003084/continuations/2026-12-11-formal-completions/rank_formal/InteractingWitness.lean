import QuenchAlgebra
import StaticQuadraticDynamics
import Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Commute

/-!
A concrete even-parity interacting quench with collective response 24 in
six modes, exceeding the already proved quadratic bound 16.
The construction and the finite-temperature statement are derived from
actual matrices and exponentials; no dynamical or trace identity is assumed.
-/

open Matrix Kronecker
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.InteractingWitness
noncomputable section
open PC3084.SpinTransfer PC3084.SpinDynamics PC3084.ParityGibbs
open PC3084.MajoranaCompletion

def allX : (n : ℕ) → Op n
  | 0 => 1
  | n+1 => allX n ⊗ₖ pauliX

lemma allX_star (n : ℕ) : (allX n)ᴴ = allX n := by
  induction n with
  | zero => simp [allX]
  | succ n ih => simp only [allX, Matrix.conjTranspose_kronecker, ih, pauliX_star]

lemma allX_sq (n : ℕ) : allX n * allX n = 1 := by
  induction n with
  | zero => simp [allX]
  | succ n ih =>
      change (allX n ⊗ₖ pauliX) * (allX n ⊗ₖ pauliX) = 1
      rw [← Matrix.mul_kronecker_mul, ih, pauliX_sq, Matrix.one_kronecker_one]

lemma pauliX_pauliZ_anti : pauliX * pauliZ = -(pauliZ * pauliX) := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [pauliX, pauliZ, Matrix.mul_apply, Fin.sum_univ_two]

lemma allX_density_anti (n : ℕ) (j : Fin n) :
    allX n * onSite n j pauliZ = -(onSite n j pauliZ * allX n) := by
  induction n with
  | zero => exact Fin.elim0 j
  | succ n ih =>
      refine Fin.lastCases ?_ (fun j => ?_) j
      · simp only [allX, onSite_last, ← Matrix.mul_kronecker_mul, mul_one, one_mul,
          pauliX_pauliZ_anti, tensor_neg_right]
      · simp only [allX, onSite_castSucc, ← Matrix.mul_kronecker_mul, mul_one, one_mul,
          ih j, tensor_neg_left]

lemma density_star (n : ℕ) (j : Fin n) : (onSite n j pauliZ)ᴴ = onSite n j pauliZ := by
  rw [onSite_star, pauliZ_star]

lemma density_sq (n : ℕ) (j : Fin n) : onSite n j pauliZ * onSite n j pauliZ = 1 := by
  rw [← onSite_mul, pauliZ_sq, onSite_one]

lemma densities_commute (n : ℕ) (i j : Fin n) :
    Commute (onSite n i pauliZ) (onSite n j pauliZ) := by
  by_cases hij : i = j
  · subst j; exact Commute.refl _
  · exact onSite_commutes_of_ne n i j hij _ _

lemma density_parity_commute (n : ℕ) (j : Fin n) :
    Commute (onSite n j pauliZ) (parity n) := by
  change onSite n j pauliZ * parity n = parity n * onSite n j pauliZ
  induction n with
  | zero => exact Fin.elim0 j
  | succ n ih =>
      refine Fin.lastCases ?_ (fun j => ?_) j
      · simp only [parity, onSite_last, ← Matrix.mul_kronecker_mul, mul_one, one_mul]
      · simp only [parity, onSite_castSucc, ← Matrix.mul_kronecker_mul, mul_one,
          one_mul, ih j]

lemma allX_parity_sign (n : ℕ) :
    allX n * parity n = ((-1 : ℂ)^n) • (parity n * allX n) := by
  induction n with
  | zero => simp [allX, parity]
  | succ n ih =>
      simp only [allX, parity, ← Matrix.mul_kronecker_mul, ih, pauliX_pauliZ_anti,
        Matrix.smul_kronecker, tensor_neg_right, pow_succ, mul_smul, neg_one_smul]

def quenchHamiltonian (n : ℕ) (i : Fin n) : Op n :=
  Complex.I • (allX n * onSite n i pauliZ)

def pauliY : OneQubit := !![0, -Complex.I; Complex.I, 0]

lemma pauliY_eq : Complex.I • (pauliX * pauliZ) = pauliY := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [pauliX, pauliZ, pauliY, Matrix.mul_apply, Fin.sum_univ_two]

/-- At the last source site this is the literal Pauli string X⊗...⊗X⊗Y. -/
theorem quenchHamiltonian_last (n : ℕ) :
    quenchHamiltonian (n+1) (Fin.last n) = allX n ⊗ₖ pauliY := by
  simp only [quenchHamiltonian, allX, onSite_last, ← Matrix.mul_kronecker_mul, mul_one,
    ← Matrix.kronecker_smul, pauliY_eq]

/-- The six-mode Hamiltonian preserves fermion parity. -/
theorem six_mode_parity_preserved :
    Commute (quenchHamiltonian 6 (Fin.last 5)) (parity 6) := by
  have ha : Commute (allX 6) (parity 6) := by
    have h := allX_parity_sign 6
    norm_num at h
    exact h
  exact (ha.mul_left (density_parity_commute 6 (Fin.last 5))).smul_left _

lemma quenchHamiltonian_isHermitian (n : ℕ) (i : Fin n) :
    (quenchHamiltonian n i).IsHermitian := by
  change (quenchHamiltonian n i)ᴴ = quenchHamiltonian n i
  simp only [quenchHamiltonian, Matrix.conjTranspose_smul, Matrix.conjTranspose_mul,
    density_star, allX_star, Complex.star_def, Complex.conj_I]
  rw [allX_density_anti]
  simp

theorem quench_evolution (n : ℕ) (i : Fin n) :
    timeEvolution (quenchHamiltonian n i) (onSite n i pauliZ) (Real.pi / 4) = -allX n :=
  quarter_turn _ _ (allX_sq n) (density_sq n i) (allX_density_anti n i)

lemma allX_density_channel_unitary (n : ℕ) (j : Fin n) :
    (allX n * onSite n j pauliZ)ᴴ * (allX n * onSite n j pauliZ) = 1 := by
  rw [Matrix.conjTranspose_mul, density_star, allX_star]
  calc
    _ = onSite n j pauliZ * (allX n * allX n) * onSite n j pauliZ := by noncomm_ring
    _ = 1 := by rw [allX_sq, mul_one, density_sq]

lemma quenchHamiltonian_sq (n : ℕ) (i : Fin n) :
    quenchHamiltonian n i * quenchHamiltonian n i = 1 := by
  have hu : (quenchHamiltonian n i)ᴴ * quenchHamiltonian n i = 1 := by
    simp only [quenchHamiltonian, Matrix.conjTranspose_smul, smul_mul_assoc,
      mul_smul_comm, smul_smul, allX_density_channel_unitary,
      Complex.star_def, Complex.conj_I, mul_neg, Complex.I_mul_I, neg_neg, one_smul]
  simpa only [(quenchHamiltonian_isHermitian n i).eq] using hu

theorem quenchHamiltonian_norm (n : ℕ) (i : Fin n) : ‖quenchHamiltonian n i‖ = 1 :=
  PC3084.SpinNorms.hermitian_involution_norm _
    (quenchHamiltonian_isHermitian n i).eq (quenchHamiltonian_sq n i)

lemma allX_density_commutator (n : ℕ) (j : Fin n) :
    comm (allX n) (onSite n j pauliZ) = (2 : ℂ) • (allX n * onSite n j pauliZ) := by
  have ha := allX_density_anti n j
  unfold PC3084.SpinTransfer.comm
  have hr : onSite n j pauliZ * allX n = -(allX n * onSite n j pauliZ) := by
    rw [ha]; simp
  rw [hr]
  module

lemma allX_channel_commutes_quench (n : ℕ) (i j : Fin n) :
    Commute (allX n * onSite n j pauliZ) (quenchHamiltonian n i) := by
  change (allX n * onSite n j pauliZ) * (Complex.I • (allX n * onSite n i pauliZ)) =
    (Complex.I • (allX n * onSite n i pauliZ)) * (allX n * onSite n j pauliZ)
  simp only [mul_smul_comm, smul_mul_assoc]
  congr 1
  have hz (k : Fin n) : onSite n k pauliZ * allX n = -(allX n * onSite n k pauliZ) := by
    rw [allX_density_anti]; simp
  have hp (j k : Fin n) :
      (allX n * onSite n j pauliZ) * (allX n * onSite n k pauliZ) =
        -(onSite n j pauliZ * onSite n k pauliZ) := by
    calc
      _ = (allX n * (onSite n j pauliZ * allX n)) * onSite n k pauliZ := by noncomm_ring
      _ = _ := by
        rw [hz]
        simp only [mul_neg, neg_mul, ← mul_assoc, allX_sq, one_mul]
  calc
    _ = -(onSite n j pauliZ * onSite n i pauliZ) := hp j i
    _ = -(onSite n i pauliZ * onSite n j pauliZ) := by rw [(densities_commute n j i).eq]
    _ = _ := (hp i j).symm

section GeneralDensity
variable {ι : Type*} [Fintype ι] [DecidableEq ι]

theorem density_response_unitary (ρ P : Matrix ι ι ℂ) (z : ℂ)
    (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1)
    (hP : Pᴴ * P = 1) (hcomm : Commute P ρ) :
    (CFC.sqrt ρ * (z • P)ᴴ * CFC.sqrt ρ * (z • P)).trace.re = Complex.normSq z := by
  have hs : Commute P (CFC.sqrt ρ) := by
    rw [CFC.sqrt_eq_cfc]
    exact (hcomm.symm.cfc_nnreal NNReal.sqrt).symm
  rw [unitary_channel_matrix_identity _ _ _ hP hs,
    CFC.sqrt_mul_sqrt_self ρ hρ.nonneg, Matrix.trace_smul, htrace]
  simp

/-- Canonically normalized Gibbs density, built from its Hermitian half-factor. -/
def gibbsDensity (H : Matrix ι ι ℂ) (T : ℝ) : Matrix ι ι ℂ :=
  ((partition H T).re)⁻¹ • ((halfGibbs H T)ᴴ * halfGibbs H T)

lemma gibbsDensity_posSemidef [Nonempty ι] (H : Matrix ι ι ℂ) (T : ℝ)
    (hH : H.IsHermitian) (hT : 0 < T) : (gibbsDensity H T).PosSemidef := by
  apply (Matrix.posSemidef_conjTranspose_mul_self _).smul
  exact inv_nonneg.mpr (partition_re_pos H T hH hT).le

lemma gibbsDensity_trace [Nonempty ι] (H : Matrix ι ι ℂ) (T : ℝ)
    (hH : H.IsHermitian) (hT : 0 < T) : (gibbsDensity H T).trace = 1 := by
  have hK := halfGibbs_isHermitian H T hH
  have hp := partition_re_pos H T hH hT
  have ht : ((halfGibbs H T)ᴴ * halfGibbs H T).trace = ((partition H T).re : ℂ) := by
    apply Complex.ext
    · rw [hK.eq, ← partition_eq_trace_square H T hT]; rfl
    · have hnon := (Matrix.posSemidef_conjTranspose_mul_self (halfGibbs H T)).trace_nonneg
      simpa using (RCLike.nonneg_iff.mp hnon).2
  simp only [gibbsDensity, Matrix.trace_smul, ht, Complex.real_smul]
  rw [← Complex.ofReal_mul, inv_mul_cancel₀ (ne_of_gt hp)]
  rfl

lemma gibbsDensity_commute (H P : Matrix ι ι ℂ) (T : ℝ)
    (hH : H.IsHermitian) (hPH : Commute P H) : Commute P (gibbsDensity H T) := by
  unfold gibbsDensity
  rw [(halfGibbs_isHermitian H T hH).eq]
  exact ((halfGibbs_commutes H P T hPH).mul_right (halfGibbs_commutes H P T hPH)).smul_right _

/-- The constructed density is exactly the normalized Gibbs exponential. -/
theorem gibbsDensity_eq_exp [Nonempty ι] (H : Matrix ι ι ℂ) (T : ℝ)
    (hH : H.IsHermitian) (hT : 0 < T) :
    gibbsDensity H T = ((partition H T).re)⁻¹ •
      NormedSpace.exp ((-(T : ℂ)⁻¹) • H) := by
  unfold gibbsDensity
  rw [(halfGibbs_isHermitian H T hH).eq, halfGibbs_mul_self H T hT]

end GeneralDensity

/-- The response of the reached observable is exactly four at every target,
in the actual positive-temperature Gibbs state of the interacting Hamiltonian. -/
theorem quench_density_response (n : ℕ) (i j : Fin n) (T : ℝ) (hT : 0 < T) :
    sourceDensityResponse n
      (timeEvolution (quenchHamiltonian n i) (onSite n i pauliZ) (Real.pi / 4))
      (gibbsDensity (quenchHamiltonian n i) T) j = 4 := by
  rw [quench_evolution]
  unfold sourceDensityResponse
  have hc : comm (-allX n) (onSite n j pauliZ) =
      (-2 : ℂ) • (allX n * onSite n j pauliZ) := by
    calc
      _ = -comm (allX n) (onSite n j pauliZ) := by
        unfold PC3084.SpinTransfer.comm; noncomm_ring
      _ = _ := by rw [allX_density_commutator]; module
  rw [hc, density_response_unitary _ _ _
    (gibbsDensity_posSemidef _ T (quenchHamiltonian_isHermitian n i) hT)
    (gibbsDensity_trace _ T (quenchHamiltonian_isHermitian n i) hT)
    (allX_density_channel_unitary n j)
    (gibbsDensity_commute _ _ T (quenchHamiltonian_isHermitian n i)
      (allX_channel_commutes_quench n i j))]
  norm_num [Complex.normSq]

theorem quench_collective_response (n : ℕ) (i : Fin n) (T : ℝ) (hT : 0 < T) :
    (∑ j, sourceDensityResponse n
      (timeEvolution (quenchHamiltonian n i) (onSite n i pauliZ) (Real.pi / 4))
      (gibbsDensity (quenchHamiltonian n i) T) j) = 4 * (n : ℝ) := by
  simp [quench_density_response n i _ T hT]
  ring

local instance qubitsSixDecidableEq : DecidableEq (Qubits 6) := qubitsDecidableEq 6

/-- No constant even-quadratic evolution of any local density can equal this
six-mode quench output, at any real time. The comparison uses the same actual
interacting Gibbs state on both sides and the proved universal budget 16. -/
theorem six_mode_not_quadratic (T : ℝ) (hT : 0 < T)
    (M : Matrix (MajoranaCoordinates 6) (MajoranaCoordinates 6) ℝ)
    (hM : Mᵀ = -M) (t : ℝ) (i : Fin 6) :
    timeEvolution (quenchHamiltonian 6 (Fin.last 5))
        (onSite 6 (Fin.last 5) pauliZ) (Real.pi / 4) ≠
      timeEvolution (majoranaHamiltonian 6 M) (onSite 6 i pauliZ) t := by
  intro heq
  have hb := static_quadratic_all_state_bound 6 M hM t i
    (gibbsDensity (quenchHamiltonian 6 (Fin.last 5)) T)
    (gibbsDensity_posSemidef _ T (quenchHamiltonian_isHermitian 6 _) hT)
    (gibbsDensity_trace _ T (quenchHamiltonian_isHermitian 6 _) hT)
  rw [← heq, quench_collective_response _ _ T hT] at hb
  norm_num at hb

/-- The same obstruction holds for every real orthogonal Majorana rotation,
including those not presented as a constant-Hamiltonian exponential. -/
theorem six_mode_not_orthogonal_bilinear (T : ℝ) (hT : 0 < T)
    (R : Matrix (MajoranaCoordinates 6) (MajoranaCoordinates 6) ℝ)
    (hR : R * Rᵀ = 1) (a b : MajoranaCoordinates 6) (hab : a ≠ b) :
    timeEvolution (quenchHamiltonian 6 (Fin.last 5))
        (onSite 6 (Fin.last 5) pauliZ) (Real.pi / 4) ≠ rotatedSource 6 R a b := by
  intro heq
  have hb := (orthogonal_source_all_state_bound 6 R hR a b hab
    (gibbsDensity (quenchHamiltonian 6 (Fin.last 5)) T)
    (gibbsDensity_posSemidef _ T (quenchHamiltonian_isHermitian 6 _) hT)
    (gibbsDensity_trace _ T (quenchHamiltonian_isHermitian 6 _) hT)).2.2
  rw [← heq, quench_collective_response _ _ T hT] at hb
  norm_num at hb

end
end PC3084.InteractingWitness
