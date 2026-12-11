import FaithfulAffinityAll
import Mathlib.Analysis.CStarAlgebra.Hom

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace CenteredAffinity
noncomputable section
open FaithfulAffinity ThermalMatrix

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- The literal duplicate-block embedding of complex matrix algebras. -/
def duplicateHom : Matrix ι ι ℂ →⋆ₐ[ℂ] Matrix (ι × Bool) (ι × Bool) ℂ where
  toFun A := twoBlock A A
  map_one' := twoBlock_one
  map_zero' := by ext ⟨i,b⟩ ⟨j,c⟩; cases b <;> cases c <;> simp [twoBlock,Matrix.blockDiagonal]
  map_add' A B := (twoBlock_add A A B B).symm
  map_mul' A B := (twoBlock_mul A A B B).symm
  commutes' z := by
    simp only [Algebra.algebraMap_eq_smul_one]
    rw [← twoBlock_smul,twoBlock_one]
  map_star' A := (twoBlock_star A A).symm

lemma duplicateHom_injective : Function.Injective (duplicateHom (ι := ι)) := by
  intro A B h
  ext i j
  have hentry := congrArg (fun M : Matrix (ι × Bool) (ι × Bool) ℂ => M (i,false) (j,false)) h
  simpa [duplicateHom,twoBlock,Matrix.blockDiagonal] using hentry

lemma norm_twoBlock_self (A : Matrix ι ι ℂ) : ‖twoBlock A A‖ = ‖A‖ :=
  NonUnitalStarAlgHom.norm_map duplicateHom duplicateHom_injective A

set_option backward.isDefEq.respectTransparency false in
attribute [-instance] Matrix.SpecialLinearGroup.hasCoeToGeneralLinearGroup in
open scoped Matrix.Norms.Operator in
lemma exp_complex_identity (z : ℂ) :
    NormedSpace.exp (z • (1 : Matrix ι ι ℂ)) = Complex.exp z • 1 := by
  have h := NormedSpace.algebraMap_exp_comm (𝔸 := Matrix ι ι ℂ) z
  simpa only [Algebra.algebraMap_eq_smul_one,← Complex.exp_eq_exp_ℂ] using h.symm

lemma exp_real_identity (r : ℝ) :
    NormedSpace.exp ((r:ℂ) • (1 : Matrix ι ι ℂ)) = (Real.exp r:ℂ) • 1 := by
  simpa only [← Complex.ofReal_exp] using exp_complex_identity (ι := ι) (r:ℂ)

set_option backward.isDefEq.respectTransparency false in
attribute [-instance] Matrix.SpecialLinearGroup.hasCoeToGeneralLinearGroup in
open scoped Matrix.Norms.Operator in
lemma exp_add_real_identity (A : Matrix ι ι ℂ) (r : ℝ) :
    NormedSpace.exp (A+(r:ℂ) • 1) = (Real.exp r:ℂ) • NormedSpace.exp A := by
  have hc : Commute A ((r:ℂ) • (1 : Matrix ι ι ℂ)) := (Commute.one_right A).smul_right (r:ℂ)
  have he : NormedSpace.exp (A+(r:ℂ) • 1) =
      NormedSpace.exp A * NormedSpace.exp ((r:ℂ) • (1 : Matrix ι ι ℂ)) :=
    NormedSpace.exp_add_of_commute hc
  rw [he,exp_real_identity,mul_smul_comm,mul_one]

/-- The actual logarithmic difference centered by a real scalar matrix. -/
def centeredLog (ρ σ : Matrix ι ι ℂ) (c : ℝ) : Matrix ι ι ℂ :=
  logDifference ρ σ - (c:ℂ) • 1

lemma centeredLog_isHermitian (ρ σ : Matrix ι ι ℂ) (c : ℝ) :
    (centeredLog ρ σ c).IsHermitian := by
  apply (logDifference_isHermitian ρ σ).sub
  exact (Matrix.isHermitian_one).smul (by simp [IsSelfAdjoint])

/-- The actual weighted two-block Hamiltonian. -/
def weightedLogHamiltonian (ρ σ : Matrix ι ι ℂ) (c : ℝ) :
    Matrix (ι × Bool) (ι × Bool) ℂ :=
  twoBlock (-CFC.log ρ + ((c/2:ℝ):ℂ) • 1) (-CFC.log σ + ((-c/2:ℝ):ℂ) • 1)

lemma weightedLogHamiltonian_isHermitian (ρ σ : Matrix ι ι ℂ) (c : ℝ) :
    (weightedLogHamiltonian ρ σ c).IsHermitian := by
  apply twoBlock_isHermitian
  · exact (log_isHermitian ρ).neg.add ((Matrix.isHermitian_one).smul (by simp [IsSelfAdjoint]))
  · exact (log_isHermitian σ).neg.add ((Matrix.isHermitian_one).smul (by simp [IsSelfAdjoint]))

lemma weightedLogHamiltonian_exp (ρ σ : Matrix ι ι ℂ) (c : ℝ)
    (hρ : ρ.PosDef) (hσ : σ.PosDef) :
    NormedSpace.exp (((-1:ℝ):ℂ) • weightedLogHamiltonian ρ σ c) =
      twoBlock ((Real.exp (-c/2):ℂ) • ρ) ((Real.exp (c/2):ℂ) • σ) := by
  have hneg : -weightedLogHamiltonian ρ σ c =
      twoBlock (CFC.log ρ + ((-c/2:ℝ):ℂ) • 1) (CFC.log σ + ((c/2:ℝ):ℂ) • 1) := by
    rw [weightedLogHamiltonian,twoBlock_neg]
    congr 1 <;> module
  simp only [Complex.ofReal_neg,Complex.ofReal_one,neg_one_smul]
  rw [hneg,twoBlock_exp,exp_add_real_identity,exp_add_real_identity,
    exp_log ρ hρ,exp_log σ hσ]

lemma weightedLogHamiltonian_half_exp (ρ σ : Matrix ι ι ℂ) (c : ℝ)
    (hρ : ρ.PosDef) (hσ : σ.PosDef) :
    NormedSpace.exp (((-1/2:ℝ):ℂ) • weightedLogHamiltonian ρ σ c) =
      twoBlock ((Real.exp (-c/4):ℂ) • CFC.sqrt ρ)
        ((Real.exp (c/4):ℂ) • CFC.sqrt σ) := by
  have hs (A : Matrix ι ι ℂ) (r : ℝ) :
      (((-1/2:ℝ):ℂ) • (-A+(r:ℂ) • 1)) =
        (1/2:ℝ) • A+((-r/2:ℝ):ℂ) • 1 := by
    ext i j
    simp [Complex.real_smul]
    ring
  rw [weightedLogHamiltonian,twoBlock_smul,hs,hs,twoBlock_exp,
    exp_add_real_identity,exp_add_real_identity,
    exp_half_log_eq_sqrt ρ hρ,exp_half_log_eq_sqrt σ hσ]
  rw [show -(c/2)/2=-c/4 by ring,show -(-c/2)/2=c/4 by ring]

lemma weightedLogHamiltonian_partition (ρ σ : Matrix ι ι ℂ) (c : ℝ)
    (hρ : ρ.PosDef) (hσ : σ.PosDef) (htrρ : ρ.trace=1) (htrσ : σ.trace=1) :
    matrixPartition 1 (weightedLogHamiltonian ρ σ c) = 2*Real.cosh (c/2) := by
  unfold matrixPartition
  rw [weightedLogHamiltonian_exp ρ σ c hρ hσ,twoBlock_trace]
  simp only [Matrix.trace_smul,htrρ,htrσ,smul_eq_mul,mul_one,Complex.add_re,Complex.ofReal_re]
  rw [Real.cosh_eq]
  rw [show -(c/2)=-c/2 by ring]
  ring

theorem weightedLogHamiltonian_halfGibbs (ρ σ : Matrix ι ι ℂ) (c : ℝ)
    (hρ : ρ.PosDef) (hσ : σ.PosDef) (htrρ : ρ.trace=1) (htrσ : σ.trace=1) :
    matrixHalfGibbs 1 (weightedLogHamiltonian ρ σ c) =
      (((Real.sqrt (2*Real.cosh (c/2)))⁻¹:ℝ):ℂ) •
        twoBlock ((Real.exp (-c/4):ℂ) • CFC.sqrt ρ)
          ((Real.exp (c/4):ℂ) • CFC.sqrt σ) := by
  unfold matrixHalfGibbs
  rw [weightedLogHamiltonian_partition ρ σ c hρ hσ htrρ htrσ,
    weightedLogHamiltonian_half_exp ρ σ c hρ hσ]

lemma weightedLogHamiltonian_commutator (ρ σ : Matrix ι ι ℂ) (c : ℝ) :
    weightedLogHamiltonian ρ σ c * swapMatrix - swapMatrix * weightedLogHamiltonian ρ σ c =
      twoBlock (-(centeredLog ρ σ c)) (centeredLog ρ σ c) * swapMatrix := by
  unfold weightedLogHamiltonian
  rw [swap_twoBlock,← sub_mul,twoBlock_sub]
  congr 2 <;> unfold centeredLog logDifference <;> module

lemma weighted_commutator_star_mul (ρ σ : Matrix ι ι ℂ) (c : ℝ) :
    let C := weightedLogHamiltonian ρ σ c * swapMatrix - swapMatrix * weightedLogHamiltonian ρ σ c
    Cᴴ*C = twoBlock (centeredLog ρ σ c * centeredLog ρ σ c)
      (centeredLog ρ σ c * centeredLog ρ σ c) := by
  dsimp only
  rw [weightedLogHamiltonian_commutator,Matrix.conjTranspose_mul,swapMatrix_star,twoBlock_star,
    Matrix.conjTranspose_neg,(centeredLog_isHermitian ρ σ c).eq]
  rw [mul_assoc,← mul_assoc (twoBlock _ _),twoBlock_mul,neg_mul_neg,
    ← mul_assoc,swap_twoBlock_swap]

lemma weightedLogHamiltonian_commutator_norm (ρ σ : Matrix ι ι ℂ) (c : ℝ) :
    ‖weightedLogHamiltonian ρ σ c * swapMatrix - swapMatrix * weightedLogHamiltonian ρ σ c‖ =
      ‖centeredLog ρ σ c‖ := by
  have h := congrArg norm (weighted_commutator_star_mul ρ σ c)
  have hs : ‖centeredLog ρ σ c * centeredLog ρ σ c‖ =
      ‖centeredLog ρ σ c‖ * ‖centeredLog ρ σ c‖ := by
    simpa only [(centeredLog_isHermitian ρ σ c).eq] using
      Matrix.l2_opNorm_conjTranspose_mul_self (centeredLog ρ σ c)
  rw [Matrix.l2_opNorm_conjTranspose_mul_self,norm_twoBlock_self,hs] at h
  nlinarith [norm_nonneg (weightedLogHamiltonian ρ σ c * swapMatrix - swapMatrix * weightedLogHamiltonian ρ σ c),
    norm_nonneg (centeredLog ρ σ c)]

end
end CenteredAffinity
