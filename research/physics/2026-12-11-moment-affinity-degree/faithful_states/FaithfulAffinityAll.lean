import ThermalUnitaryBound
import Mathlib.Analysis.SpecialFunctions.ContinuousFunctionalCalculus.ExpLog.Basic
import Mathlib.LinearAlgebra.Matrix.Permutation
import Mathlib.Tactic

/-! ## FaithfulLog -/

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace FaithfulAffinity
noncomputable section
variable {ι : Type*} [Fintype ι] [DecidableEq ι]

lemma log_isHermitian (ρ : Matrix ι ι ℂ) : (CFC.log ρ).IsHermitian := by
  exact IsSelfAdjoint.log

lemma exp_log (ρ : Matrix ι ι ℂ) (hρ : ρ.PosDef) :
    NormedSpace.exp (CFC.log ρ) = ρ := CFC.exp_log ρ hρ.isStrictlyPositive

open scoped Matrix.Norms.Operator in
lemma exp_add_self (A : Matrix ι ι ℂ) :
    NormedSpace.exp (A+A) = NormedSpace.exp A * NormedSpace.exp A :=
  NormedSpace.exp_add_of_commute (Commute.refl A)

lemma exp_half_log_eq_sqrt (ρ : Matrix ι ι ℂ) (hρ : ρ.PosDef) :
    NormedSpace.exp ((1/2 : ℝ) • CFC.log ρ) = CFC.sqrt ρ := by
  symm
  apply CFC.sqrt_unique
  · rw [← exp_add_self]
    have heq : (1/2 : ℝ) • CFC.log ρ + (1/2 : ℝ) • CFC.log ρ = CFC.log ρ := by module
    rw [heq,exp_log ρ hρ]
  · apply IsSelfAdjoint.exp_nonneg
    exact (isSelfAdjoint_iff.mpr (star_trivial (1/2 : ℝ))).smul (IsSelfAdjoint.log (a := ρ))

/-- The Hermitian difference of the actual CFC matrix logarithms. -/
def logDifference (ρ σ : Matrix ι ι ℂ) : Matrix ι ι ℂ := CFC.log ρ-CFC.log σ

lemma logDifference_isHermitian (ρ σ : Matrix ι ι ℂ) :
    (logDifference ρ σ).IsHermitian := (log_isHermitian ρ).sub (log_isHermitian σ)

/-- The symmetric second logarithmic moment, evaluated using actual matrices. -/
def logMoment (ρ σ : Matrix ι ι ℂ) : ℝ :=
  ((ρ+σ) * (logDifference ρ σ * logDifference ρ σ)).trace.re / 2

/-- Actual quantum affinity. -/
def affinity (ρ σ : Matrix ι ι ℂ) : ℝ := (CFC.sqrt ρ * CFC.sqrt σ).trace.re

end
end FaithfulAffinity

/-! ## FaithfulBlock -/

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace FaithfulAffinity
noncomputable section
variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- The direct sum, with the original index first and a two-point block index second. -/
def twoBlock (A B : Matrix ι ι ℂ) : Matrix (ι × Bool) (ι × Bool) ℂ :=
  Matrix.blockDiagonal (fun b : Bool => cond b B A)

omit [DecidableEq ι] in
lemma twoBlock_mul (A B C D : Matrix ι ι ℂ) :
    twoBlock A B * twoBlock C D = twoBlock (A*C) (B*D) := by
  unfold twoBlock
  rw [← Matrix.blockDiagonal_mul]
  congr 1
  funext b
  cases b <;> rfl

omit [Fintype ι] [DecidableEq ι] in
lemma twoBlock_add (A B C D : Matrix ι ι ℂ) :
    twoBlock A B + twoBlock C D = twoBlock (A+C) (B+D) := by
  unfold twoBlock
  rw [← Matrix.blockDiagonal_add]
  congr 1
  funext b
  cases b <;> rfl

omit [Fintype ι] [DecidableEq ι] in
lemma twoBlock_sub (A B C D : Matrix ι ι ℂ) :
    twoBlock A B - twoBlock C D = twoBlock (A-C) (B-D) := by
  unfold twoBlock
  rw [← Matrix.blockDiagonal_sub]
  congr 1
  funext b
  cases b <;> rfl

omit [Fintype ι] [DecidableEq ι] in
lemma twoBlock_neg (A B : Matrix ι ι ℂ) :
    -(twoBlock A B) = twoBlock (-A) (-B) := by
  unfold twoBlock
  rw [← Matrix.blockDiagonal_neg]
  congr 1
  funext b
  cases b <;> rfl

omit [Fintype ι] [DecidableEq ι] in
lemma twoBlock_smul (c : ℂ) (A B : Matrix ι ι ℂ) :
    c • twoBlock A B = twoBlock (c • A) (c • B) := by
  unfold twoBlock
  rw [← Matrix.blockDiagonal_smul]
  congr 1
  funext b
  cases b <;> rfl

omit [Fintype ι] [DecidableEq ι] in
lemma twoBlock_star (A B : Matrix ι ι ℂ) :
    (twoBlock A B)ᴴ = twoBlock Aᴴ Bᴴ := by
  unfold twoBlock
  rw [Matrix.blockDiagonal_conjTranspose]
  congr 1
  funext b
  cases b <;> rfl

omit [Fintype ι] in
lemma twoBlock_one : twoBlock (1 : Matrix ι ι ℂ) 1 = 1 := by
  unfold twoBlock
  convert Matrix.blockDiagonal_one (m := ι) (o := Bool) (α := ℂ) using 1
  congr 1
  funext b
  cases b <;> rfl

omit [DecidableEq ι] in
lemma twoBlock_trace (A B : Matrix ι ι ℂ) :
    (twoBlock A B).trace = A.trace+B.trace := by
  simp [twoBlock, Matrix.trace_blockDiagonal, add_comm]

omit [Fintype ι] [DecidableEq ι] in
lemma twoBlock_isHermitian (A B : Matrix ι ι ℂ)
    (hA : A.IsHermitian) (hB : B.IsHermitian) : (twoBlock A B).IsHermitian := by
  change (twoBlock A B)ᴴ = twoBlock A B
  rw [twoBlock_star,hA.eq,hB.eq]

set_option backward.isDefEq.respectTransparency false in
attribute [-instance] Matrix.SpecialLinearGroup.hasCoeToGeneralLinearGroup in
open scoped Matrix.Norms.Operator in
lemma twoBlock_exp (A B : Matrix ι ι ℂ) :
    NormedSpace.exp (twoBlock A B) = twoBlock (NormedSpace.exp A) (NormedSpace.exp B) := by
  unfold twoBlock
  rw [Matrix.exp_blockDiagonal]
  congr 1
  funext b
  calc
    _ = NormedSpace.exp (cond b B A) :=
      NormedSpace.map_exp (Pi.evalRingHom (fun _ : Bool => Matrix ι ι ℂ) b)
        (continuous_apply b) (fun b : Bool => cond b B A)
    _ = _ := by cases b <;> rfl

/-- Interchanges the two copies of the original Hilbert space. -/
def flipPair : Equiv.Perm (ι × Bool) where
  toFun x := (x.1, !x.2)
  invFun x := (x.1, !x.2)
  left_inv := by rintro ⟨i,b⟩; simp
  right_inv := by rintro ⟨i,b⟩; simp

omit [Fintype ι] [DecidableEq ι] in
lemma flipPair_inv : (flipPair (ι := ι))⁻¹ = flipPair := rfl

omit [Fintype ι] [DecidableEq ι] in
lemma flipPair_mul_self : (flipPair (ι := ι)) * flipPair = 1 := by
  ext ⟨i,b⟩ <;> simp [flipPair]

/-- The actual matrix of the swap unitary. -/
def swapMatrix : Matrix (ι × Bool) (ι × Bool) ℂ := (flipPair (ι := ι)).permMatrix ℂ

omit [Fintype ι] in
lemma swapMatrix_star : (swapMatrix (ι := ι))ᴴ = swapMatrix := by
  rw [swapMatrix, Matrix.conjTranspose_permMatrix, flipPair_inv]

lemma swapMatrix_sq : (swapMatrix (ι := ι)) * swapMatrix = 1 := by
  rw [swapMatrix, ← Matrix.permMatrix_mul, flipPair_mul_self, Matrix.permMatrix_one]

def swapUnitary : Matrix.unitaryGroup (ι × Bool) ℂ :=
  ⟨swapMatrix, Matrix.mem_unitaryGroup_iff'.2 (by
    change (swapMatrix (ι := ι))ᴴ * swapMatrix = 1
    rw [swapMatrix_star,swapMatrix_sq])⟩

lemma swap_twoBlock_swap (A B : Matrix ι ι ℂ) :
    swapMatrix * twoBlock A B * swapMatrix = twoBlock B A := by
  unfold swapMatrix Equiv.Perm.permMatrix
  rw [PEquiv.toMatrix_toPEquiv_mul, PEquiv.mul_toMatrix_toPEquiv]
  ext ⟨i,b⟩ ⟨j,c⟩
  cases b <;> cases c <;> simp [twoBlock,Matrix.blockDiagonal,flipPair,Matrix.submatrix]

lemma swap_twoBlock (A B : Matrix ι ι ℂ) :
    swapMatrix * twoBlock A B = twoBlock B A * swapMatrix := by
  have h := congrArg (fun X => X * swapMatrix) (swap_twoBlock_swap A B)
  simpa only [mul_assoc, swapMatrix_sq, mul_one] using h

end
end FaithfulAffinity

/-! ## FaithfulMoment -/

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace FaithfulAffinity
noncomputable section
open ThermalMatrix PC3084.TraceBound
variable {ι : Type*} [Fintype ι] [DecidableEq ι]

lemma hsSq_sqrt (ρ : Matrix ι ι ℂ) (hρ : ρ.PosSemidef) :
    hsSq (CFC.sqrt ρ) = ρ.trace.re := by
  unfold hsSq
  rw [(CFC.sqrt_nonneg ρ).posSemidef.isHermitian.eq,
    CFC.sqrt_mul_sqrt_self ρ hρ.nonneg]

lemma traceResponse_nonneg (ρ D : Matrix ι ι ℂ) (hρ : ρ.PosSemidef) :
    0 ≤ traceResponse ρ D := by
  rw [← symmetricResponse_sqrt ρ D hρ]
  exact symmetricResponse_nonneg _ _

lemma traceResponse_le_norm_sq (ρ D : Matrix ι ι ℂ) (hρ : ρ.PosSemidef)
    (htr : ρ.trace = 1) : traceResponse ρ D ≤ ‖D‖^2 := by
  rw [← symmetricResponse_sqrt ρ D hρ]
  have h := symmetricResponse_le_norm_mul (CFC.sqrt ρ) D
  simpa only [hsSq_sqrt ρ hρ,htr,Complex.one_re,mul_one] using h

lemma traceResponse_hermitian (ρ L : Matrix ι ι ℂ) (hL : L.IsHermitian) :
    traceResponse ρ L = (ρ * (L*L)).trace.re := by
  unfold traceResponse
  rw [hL.eq,mul_add,Matrix.trace_add,Complex.add_re]
  ring

lemma logMoment_eq_average_responses (ρ σ : Matrix ι ι ℂ) :
    logMoment ρ σ =
      (traceResponse ρ (logDifference ρ σ) + traceResponse σ (logDifference ρ σ))/2 := by
  rw [traceResponse_hermitian _ _ (logDifference_isHermitian ρ σ),
    traceResponse_hermitian _ _ (logDifference_isHermitian ρ σ)]
  simp only [logMoment,add_mul,Matrix.trace_add,Complex.add_re]

lemma logMoment_nonneg (ρ σ : Matrix ι ι ℂ) (hρ : ρ.PosSemidef) (hσ : σ.PosSemidef) :
    0 ≤ logMoment ρ σ := by
  rw [logMoment_eq_average_responses]
  exact div_nonneg (add_nonneg (traceResponse_nonneg _ _ hρ)
    (traceResponse_nonneg _ _ hσ)) (by norm_num)

/-- The actual logarithmic second moment is bounded by the squared operator norm. -/
theorem logMoment_le_norm_sq (ρ σ : Matrix ι ι ℂ) (hρ : ρ.PosSemidef)
    (hσ : σ.PosSemidef) (htrρ : ρ.trace=1) (htrσ : σ.trace=1) :
    logMoment ρ σ ≤ ‖logDifference ρ σ‖^2 := by
  rw [logMoment_eq_average_responses]
  have h1 := traceResponse_le_norm_sq ρ (logDifference ρ σ) hρ htrρ
  have h2 := traceResponse_le_norm_sq σ (logDifference ρ σ) hσ htrσ
  linarith

lemma sqrt_logMoment_le_norm (ρ σ : Matrix ι ι ℂ) (hρ : ρ.PosSemidef)
    (hσ : σ.PosSemidef) (htrρ : ρ.trace=1) (htrσ : σ.trace=1) :
    Real.sqrt (logMoment ρ σ) ≤ ‖logDifference ρ σ‖ := by
  exact Real.sqrt_le_iff.mpr ⟨norm_nonneg _,logMoment_le_norm_sq ρ σ hρ hσ htrρ htrσ⟩

/-- The moment lower bound is at least as strong as the operator-norm bound. -/
theorem moment_sech_ge_norm_sech (ρ σ : Matrix ι ι ℂ) (hρ : ρ.PosSemidef)
    (hσ : σ.PosSemidef) (htrρ : ρ.trace=1) (htrσ : σ.trace=1) :
    (Real.cosh (‖logDifference ρ σ‖/2))⁻¹ ≤
      (Real.cosh (Real.sqrt (logMoment ρ σ)/2))⁻¹ := by
  have hcosh : Real.cosh (Real.sqrt (logMoment ρ σ)/2) ≤
      Real.cosh (‖logDifference ρ σ‖/2) := by
    apply Real.cosh_le_cosh.mpr
    rw [abs_of_nonneg (div_nonneg (Real.sqrt_nonneg _) (by norm_num)),
      abs_of_nonneg (div_nonneg (norm_nonneg _) (by norm_num))]
    exact div_le_div_of_nonneg_right (sqrt_logMoment_le_norm ρ σ hρ hσ htrρ htrσ)
      (by norm_num)
  exact inv_anti₀ (Real.cosh_pos _) hcosh

end
end FaithfulAffinity

/-! ## FaithfulGibbs -/

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace FaithfulAffinity
noncomputable section
open ThermalMatrix
variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- The block Hamiltonian used to apply the already checked Gibbs moment theorem. -/
def logHamiltonian (ρ σ : Matrix ι ι ℂ) : Matrix (ι × Bool) (ι × Bool) ℂ :=
  twoBlock (-CFC.log ρ) (-CFC.log σ)

lemma logHamiltonian_isHermitian (ρ σ : Matrix ι ι ℂ) :
    (logHamiltonian ρ σ).IsHermitian :=
  twoBlock_isHermitian _ _ (log_isHermitian ρ).neg (log_isHermitian σ).neg

lemma logHamiltonian_exp (ρ σ : Matrix ι ι ℂ) (hρ : ρ.PosDef) (hσ : σ.PosDef) :
    NormedSpace.exp (((-1 : ℝ) : ℂ) • logHamiltonian ρ σ) = twoBlock ρ σ := by
  simp only [Complex.ofReal_neg, Complex.ofReal_one, neg_one_smul,
    logHamiltonian,twoBlock_neg,neg_neg,twoBlock_exp,exp_log ρ hρ,exp_log σ hσ]

lemma logHamiltonian_half_exp (ρ σ : Matrix ι ι ℂ) (hρ : ρ.PosDef) (hσ : σ.PosDef) :
    NormedSpace.exp (((-1/2 : ℝ) : ℂ) • logHamiltonian ρ σ) =
      twoBlock (CFC.sqrt ρ) (CFC.sqrt σ) := by
  have hs (X : Matrix ι ι ℂ) :
      (((-1/2 : ℝ) : ℂ) • (-X)) = (1/2 : ℝ) • X := by
    ext i j
    simp [Complex.real_smul]; ring
  rw [logHamiltonian,twoBlock_smul,hs,hs,twoBlock_exp,
    exp_half_log_eq_sqrt ρ hρ,exp_half_log_eq_sqrt σ hσ]

lemma logHamiltonian_partition (ρ σ : Matrix ι ι ℂ) (hρ : ρ.PosDef) (hσ : σ.PosDef)
    (htrρ : ρ.trace=1) (htrσ : σ.trace=1) : matrixPartition 1 (logHamiltonian ρ σ) = 2 := by
  unfold matrixPartition
  rw [logHamiltonian_exp ρ σ hρ hσ,twoBlock_trace,htrρ,htrσ]
  norm_num

/-- The Gibbs density is exactly the normalized direct sum of the two states. -/
theorem logHamiltonian_gibbs (ρ σ : Matrix ι ι ℂ) (hρ : ρ.PosDef) (hσ : σ.PosDef)
    (htrρ : ρ.trace=1) (htrσ : σ.trace=1) :
    matrixGibbsDensity 1 (logHamiltonian ρ σ) = (1/2 : ℂ) • twoBlock ρ σ := by
  unfold matrixGibbsDensity
  rw [logHamiltonian_partition ρ σ hρ hσ htrρ htrσ,logHamiltonian_exp ρ σ hρ hσ]
  norm_num

/-- The actual half-Gibbs exponential has the canonical state square roots as blocks. -/
theorem logHamiltonian_halfGibbs (ρ σ : Matrix ι ι ℂ) (hρ : ρ.PosDef) (hσ : σ.PosDef)
    (htrρ : ρ.trace=1) (htrσ : σ.trace=1) :
    matrixHalfGibbs 1 (logHamiltonian ρ σ) =
      (((Real.sqrt 2)⁻¹ : ℝ) : ℂ) • twoBlock (CFC.sqrt ρ) (CFC.sqrt σ) := by
  unfold matrixHalfGibbs
  rw [logHamiltonian_partition ρ σ hρ hσ htrρ htrσ,
    logHamiltonian_half_exp ρ σ hρ hσ]

lemma logHamiltonian_commutator (ρ σ : Matrix ι ι ℂ) :
    logHamiltonian ρ σ * swapMatrix - swapMatrix * logHamiltonian ρ σ =
      twoBlock (-(logDifference ρ σ)) (logDifference ρ σ) * swapMatrix := by
  unfold logHamiltonian
  rw [swap_twoBlock,← sub_mul,twoBlock_sub]
  congr 2 <;> unfold logDifference <;> abel

lemma commutator_star_mul (ρ σ : Matrix ι ι ℂ) :
    let C := logHamiltonian ρ σ * swapMatrix - swapMatrix * logHamiltonian ρ σ
    Cᴴ * C = twoBlock (logDifference ρ σ * logDifference ρ σ)
      (logDifference ρ σ * logDifference ρ σ) := by
  dsimp only
  rw [logHamiltonian_commutator,Matrix.conjTranspose_mul,swapMatrix_star,twoBlock_star,
    Matrix.conjTranspose_neg,(logDifference_isHermitian ρ σ).eq]
  rw [mul_assoc,← mul_assoc (twoBlock _ _),twoBlock_mul,neg_mul_neg,
    ← mul_assoc,swap_twoBlock_swap]

lemma commutator_mul_star (ρ σ : Matrix ι ι ℂ) :
    let C := logHamiltonian ρ σ * swapMatrix - swapMatrix * logHamiltonian ρ σ
    C * Cᴴ = twoBlock (logDifference ρ σ * logDifference ρ σ)
      (logDifference ρ σ * logDifference ρ σ) := by
  dsimp only
  rw [logHamiltonian_commutator,Matrix.conjTranspose_mul,swapMatrix_star,twoBlock_star,
    Matrix.conjTranspose_neg,(logDifference_isHermitian ρ σ).eq]
  rw [mul_assoc,← mul_assoc swapMatrix,swapMatrix_sq,one_mul,twoBlock_mul,neg_mul_neg]

/-- The block Gibbs commutator moment is the actual symmetric logarithmic moment. -/
theorem logHamiltonian_trace_moment (ρ σ : Matrix ι ι ℂ) (hρ : ρ.PosDef) (hσ : σ.PosDef)
    (htrρ : ρ.trace=1) (htrσ : σ.trace=1) :
    traceResponse (matrixGibbsDensity 1 (logHamiltonian ρ σ))
      (logHamiltonian ρ σ * swapMatrix - swapMatrix * logHamiltonian ρ σ) =
        logMoment ρ σ := by
  simp only [traceResponse,commutator_star_mul,commutator_mul_star,
    logHamiltonian_gibbs ρ σ hρ hσ htrρ htrσ,smul_mul_assoc,mul_add,
    twoBlock_mul,Matrix.trace_smul,Matrix.trace_add,twoBlock_trace]
  unfold logMoment
  simp only [add_mul,Matrix.trace_add,Complex.add_re,smul_eq_mul,Complex.mul_re]
  norm_num
  ring

lemma inv_sqrt_two_sq : ((((Real.sqrt 2)⁻¹ : ℝ) : ℂ)) ^ 2 = 1/2 := by
  rw [← Complex.ofReal_pow, inv_pow, Real.sq_sqrt (by norm_num : (0:ℝ) ≤ 2)]
  norm_num

/-- The swap's actual regularized Gibbs trace is exactly quantum affinity. -/
theorem logHamiltonian_overlap (ρ σ : Matrix ι ι ℂ) (hρ : ρ.PosDef) (hσ : σ.PosDef)
    (htrρ : ρ.trace=1) (htrσ : σ.trace=1) :
    regularizedTrace (matrixHalfGibbs 1 (logHamiltonian ρ σ)) swapMatrix = affinity ρ σ := by
  unfold regularizedTrace
  rw [logHamiltonian_halfGibbs ρ σ hρ hσ htrρ htrσ,swapMatrix_star]
  simp only [smul_mul_assoc,mul_smul_comm,smul_smul]
  have hb : twoBlock (CFC.sqrt ρ) (CFC.sqrt σ) * swapMatrix *
      twoBlock (CFC.sqrt ρ) (CFC.sqrt σ) * swapMatrix =
        twoBlock (CFC.sqrt ρ * CFC.sqrt σ) (CFC.sqrt σ * CFC.sqrt ρ) := by
    calc
      _ = twoBlock (CFC.sqrt ρ) (CFC.sqrt σ) *
          (swapMatrix * twoBlock (CFC.sqrt ρ) (CFC.sqrt σ) * swapMatrix) := by
            simp only [mul_assoc]
      _ = _ := by rw [swap_twoBlock_swap,twoBlock_mul]
  rw [hb]
  have hc : (((Real.sqrt 2)⁻¹ : ℝ) : ℂ) * (((Real.sqrt 2)⁻¹ : ℝ) : ℂ) = 1/2 := by
    simpa only [pow_two] using inv_sqrt_two_sq
  rw [hc,Matrix.trace_smul,twoBlock_trace,
    Matrix.trace_mul_comm (CFC.sqrt σ) (CFC.sqrt ρ)]
  unfold affinity
  simp only [smul_eq_mul,Complex.mul_re,Complex.add_re]
  norm_num
  ring

end
end FaithfulAffinity

/-! ## FaithfulAffinity -/

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace FaithfulAffinity
noncomputable section
open ThermalMatrix
variable {ι : Type*} [Fintype ι] [DecidableEq ι] [Nonempty ι]

lemma logHamiltonian_moment (ρ σ : Matrix ι ι ℂ) (hρ : ρ.PosDef) (hσ : σ.PosDef)
    (htrρ : ρ.trace=1) (htrσ : σ.trace=1) :
    commutatorMoment (matrixHalfGibbs 1 (logHamiltonian ρ σ))
      (logHamiltonian ρ σ) swapMatrix = logMoment ρ σ := by
  unfold commutatorMoment ThermalMatrix.commutator
  rw [← matrixHalfGibbs_eq_sqrt 1 _ (logHamiltonian_isHermitian ρ σ),
    symmetricResponse_sqrt _ _
      (matrixGibbsDensity_posSemidef 1 _ (logHamiltonian_isHermitian ρ σ))]
  exact logHamiltonian_trace_moment ρ σ hρ hσ htrρ htrσ

/-- Quantum affinity of arbitrary faithful finite states obeys the
symmetric logarithmic second-moment bound. -/
theorem faithful_affinity_moment_bound (ρ σ : Matrix ι ι ℂ)
    (hρ : ρ.PosDef) (hσ : σ.PosDef) (htrρ : ρ.trace=1) (htrσ : σ.trace=1) :
    (Real.cosh (Real.sqrt (logMoment ρ σ)/2))⁻¹ ≤ affinity ρ σ := by
  have h := matrix_gibbs_moment_lower 1 (logHamiltonian ρ σ)
    (logHamiltonian_isHermitian ρ σ) swapMatrix
  have hR : symmetricResponse (matrixHalfGibbs 1 (logHamiltonian ρ σ)) swapMatrix = 1 :=
    matrix_unitary_response_one 1 (logHamiltonian ρ σ) (logHamiltonian_isHermitian ρ σ)
      swapUnitary
  rw [hR,logHamiltonian_moment ρ σ hρ hσ htrρ htrσ,
    logHamiltonian_overlap ρ σ hρ hσ htrρ htrσ] at h
  simpa only [abs_one,div_one,one_div,mul_comm,div_eq_mul_inv,one_mul,mul_one,inv_one] using h

/-- Operator-norm corollary for the actual difference of the two matrix logarithms. -/
theorem faithful_affinity_norm_bound (ρ σ : Matrix ι ι ℂ)
    (hρ : ρ.PosDef) (hσ : σ.PosDef) (htrρ : ρ.trace=1) (htrσ : σ.trace=1) :
    (Real.cosh (‖logDifference ρ σ‖/2))⁻¹ ≤ affinity ρ σ :=
  (moment_sech_ge_norm_sech ρ σ hρ.posSemidef hσ.posSemidef htrρ htrσ).trans
    (faithful_affinity_moment_bound ρ σ hρ hσ htrρ htrσ)

theorem faithful_affinity_le_one (ρ σ : Matrix ι ι ℂ)
    (hρ : ρ.PosDef) (hσ : σ.PosDef) (htrρ : ρ.trace=1) (htrσ : σ.trace=1) :
    affinity ρ σ ≤ 1 := by
  have h := matrix_gibbs_upper 1 (logHamiltonian ρ σ)
    (logHamiltonian_isHermitian ρ σ) swapMatrix
  have hR : symmetricResponse (matrixHalfGibbs 1 (logHamiltonian ρ σ)) swapMatrix = 1 :=
    matrix_unitary_response_one 1 (logHamiltonian ρ σ) (logHamiltonian_isHermitian ρ σ)
      swapUnitary
  rwa [hR,logHamiltonian_overlap ρ σ hρ hσ htrρ htrσ] at h

omit [Nonempty ι] [DecidableEq ι] in
lemma hermitian_product_trace_im_zero (A B : Matrix ι ι ℂ)
    (hA : A.IsHermitian) (hB : B.IsHermitian) : (A*B).trace.im = 0 := by
  have h : star ((A*B).trace) = (A*B).trace := by
    rw [← Matrix.trace_conjTranspose,Matrix.conjTranspose_mul,hA.eq,hB.eq,
      Matrix.trace_mul_comm]
  have hi := congrArg Complex.im h
  change -(A*B).trace.im = (A*B).trace.im at hi
  linarith

omit [Nonempty ι] in
lemma affinity_trace_im_zero (ρ σ : Matrix ι ι ℂ) :
    (CFC.sqrt ρ * CFC.sqrt σ).trace.im = 0 :=
  hermitian_product_trace_im_zero _ _ (CFC.sqrt_nonneg ρ).posSemidef.isHermitian
    (CFC.sqrt_nonneg σ).posSemidef.isHermitian

omit [Nonempty ι] in
lemma logMoment_trace_im_zero (ρ σ : Matrix ι ι ℂ)
    (hρ : ρ.IsHermitian) (hσ : σ.IsHermitian) :
    ((ρ+σ) * (logDifference ρ σ * logDifference ρ σ)).trace.im = 0 := by
  apply hermitian_product_trace_im_zero _ _ (hρ.add hσ)
  simpa only [pow_two] using (logDifference_isHermitian ρ σ).pow 2

omit [Nonempty ι] in
/-- Complete actual-matrix theorem. `CFC.log` is the Hermitian matrix logarithm,
`CFC.sqrt` the canonical positive square root, and the norm is the Hilbert-space
operator norm. There is no common-eigenbasis, commutativity, or Gibbs assumption. -/
theorem faithful_state_affinity (ρ σ : Matrix ι ι ℂ)
    (hρ : ρ.PosDef) (hσ : σ.PosDef) (htrρ : ρ.trace=1) (htrσ : σ.trace=1) :
    let L := CFC.log ρ - CFC.log σ
    let M := ((ρ+σ) * (L*L)).trace.re/2
    (Real.cosh (Real.sqrt M/2))⁻¹ ≤ (CFC.sqrt ρ * CFC.sqrt σ).trace.re ∧
      (Real.cosh (‖L‖/2))⁻¹ ≤ (Real.cosh (Real.sqrt M/2))⁻¹ ∧
      (CFC.sqrt ρ * CFC.sqrt σ).trace.re ≤ 1 := by
  cases isEmpty_or_nonempty ι with
  | inl h =>
    let : IsEmpty ι := h
    have hz := Matrix.trace_eq_zero_of_isEmpty ρ
    rw [htrρ] at hz
    exact (one_ne_zero hz).elim
  | inr h =>
    let : Nonempty ι := h
    exact ⟨faithful_affinity_moment_bound ρ σ hρ hσ htrρ htrσ,
      moment_sech_ge_norm_sech ρ σ hρ.posSemidef hσ.posSemidef htrρ htrσ,
      faithful_affinity_le_one ρ σ hρ hσ htrρ htrσ⟩

end
end FaithfulAffinity
