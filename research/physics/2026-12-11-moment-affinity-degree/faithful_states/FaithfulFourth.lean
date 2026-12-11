import FaithfulAffinityAll
import FourthMomentMatrix

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace FaithfulAffinity
noncomputable section
open ThermalMatrix
variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- The ordered second modular logarithmic difference. -/
def orderedLogSecond (ρ σ : Matrix ι ι ℂ) : Matrix ι ι ℂ :=
  CFC.log ρ * logDifference ρ σ - logDifference ρ σ * CFC.log σ

lemma orderedLogSecond_expanded (ρ σ : Matrix ι ι ℂ) :
    orderedLogSecond ρ σ = CFC.log ρ * CFC.log ρ -
      (2 : ℂ) • (CFC.log ρ * CFC.log σ) + CFC.log σ * CFC.log σ := by
  unfold orderedLogSecond logDifference
  rw [two_smul ℂ]
  noncomm_ring

lemma orderedLogSecond_star (ρ σ : Matrix ι ι ℂ) :
    (orderedLogSecond ρ σ)ᴴ = logDifference ρ σ * CFC.log ρ -
      CFC.log σ * logDifference ρ σ := by
  simp only [orderedLogSecond,Matrix.conjTranspose_sub,Matrix.conjTranspose_mul,
    (logDifference_isHermitian ρ σ).eq,(log_isHermitian ρ).eq,(log_isHermitian σ).eq]

/-- The fourth modular moment; the ordered products cannot be replaced by L^4
when the two states do not commute. -/
def logFourthMoment (ρ σ : Matrix ι ι ℂ) : ℝ :=
  ((ρ * (orderedLogSecond ρ σ * (orderedLogSecond ρ σ)ᴴ)).trace.re +
    (σ * ((orderedLogSecond ρ σ)ᴴ * orderedLogSecond ρ σ)).trace.re)/2

lemma twoBlock_commutator_offDiagonal (A B X Y : Matrix ι ι ℂ) :
    twoBlock A B * (twoBlock X Y * swapMatrix) -
      (twoBlock X Y * swapMatrix) * twoBlock A B =
        twoBlock (A*X-X*B) (B*Y-Y*A) * swapMatrix := by
  rw [← mul_assoc,twoBlock_mul,mul_assoc (twoBlock X Y),swap_twoBlock,
    ← mul_assoc,twoBlock_mul,← sub_mul,twoBlock_sub]

lemma logHamiltonian_double_commutator (ρ σ : Matrix ι ι ℂ) :
    commutator (logHamiltonian ρ σ) (commutator (logHamiltonian ρ σ) swapMatrix) =
      twoBlock (orderedLogSecond ρ σ) (orderedLogSecond ρ σ)ᴴ * swapMatrix := by
  unfold ThermalMatrix.commutator
  rw [logHamiltonian_commutator]
  unfold logHamiltonian
  rw [twoBlock_commutator_offDiagonal,orderedLogSecond_star]
  congr 2
  · simp only [neg_mul_neg,orderedLogSecond]
  · simp only [neg_mul,mul_neg]
    abel

lemma twoBlock_offDiagonal_star (A B : Matrix ι ι ℂ) :
    (twoBlock A B * swapMatrix)ᴴ = twoBlock Bᴴ Aᴴ * swapMatrix := by
  rw [Matrix.conjTranspose_mul,swapMatrix_star,twoBlock_star,swap_twoBlock]

lemma twoBlock_offDiagonal_sq (A B : Matrix ι ι ℂ) :
    (twoBlock A B * swapMatrix) * (twoBlock A B * swapMatrix) =
      twoBlock (A*B) (B*A) := by
  calc
    _ = twoBlock A B * (swapMatrix * twoBlock A B * swapMatrix) := by
      simp only [mul_assoc]
    _ = _ := by rw [swap_twoBlock_swap,twoBlock_mul]

lemma double_commutator_star_mul (ρ σ : Matrix ι ι ℂ) :
    let C := commutator (logHamiltonian ρ σ) (commutator (logHamiltonian ρ σ) swapMatrix)
    Cᴴ * C = twoBlock (orderedLogSecond ρ σ * (orderedLogSecond ρ σ)ᴴ)
      ((orderedLogSecond ρ σ)ᴴ * orderedLogSecond ρ σ) := by
  dsimp only
  rw [logHamiltonian_double_commutator,twoBlock_offDiagonal_star,
    Matrix.conjTranspose_conjTranspose,twoBlock_offDiagonal_sq]

lemma double_commutator_mul_star (ρ σ : Matrix ι ι ℂ) :
    let C := commutator (logHamiltonian ρ σ) (commutator (logHamiltonian ρ σ) swapMatrix)
    C * Cᴴ = twoBlock (orderedLogSecond ρ σ * (orderedLogSecond ρ σ)ᴴ)
      ((orderedLogSecond ρ σ)ᴴ * orderedLogSecond ρ σ) := by
  dsimp only
  rw [logHamiltonian_double_commutator,twoBlock_offDiagonal_star,
    Matrix.conjTranspose_conjTranspose,twoBlock_offDiagonal_sq]

/-- The actual double-commutator Gibbs trace is the fourth modular moment. -/
lemma logHamiltonian_trace_fourthMoment (ρ σ : Matrix ι ι ℂ)
    (hρ : ρ.PosDef) (hσ : σ.PosDef) (htrρ : ρ.trace=1) (htrσ : σ.trace=1) :
    traceResponse (matrixGibbsDensity 1 (logHamiltonian ρ σ))
      (commutator (logHamiltonian ρ σ) (commutator (logHamiltonian ρ σ) swapMatrix)) =
        logFourthMoment ρ σ := by
  simp only [traceResponse,double_commutator_star_mul,double_commutator_mul_star,
    logHamiltonian_gibbs ρ σ hρ hσ htrρ htrσ,smul_mul_assoc,mul_add,
    twoBlock_mul,Matrix.trace_smul,Matrix.trace_add,twoBlock_trace]
  unfold logFourthMoment
  simp only [Complex.add_re,smul_eq_mul,Complex.mul_re]
  norm_num
  ring

variable [Nonempty ι]
lemma logHamiltonian_fourthMoment (ρ σ : Matrix ι ι ℂ)
    (hρ : ρ.PosDef) (hσ : σ.PosDef) (htrρ : ρ.trace=1) (htrσ : σ.trace=1) :
    fourthCommutatorMoment (matrixHalfGibbs 1 (logHamiltonian ρ σ))
      (logHamiltonian ρ σ) swapMatrix = logFourthMoment ρ σ := by
  unfold fourthCommutatorMoment commutatorMoment
  rw [← matrixHalfGibbs_eq_sqrt 1 _ (logHamiltonian_isHermitian ρ σ),
    symmetricResponse_sqrt _ _
      (matrixGibbsDensity_posSemidef 1 _ (logHamiltonian_isHermitian ρ σ))]
  exact logHamiltonian_trace_fourthMoment ρ σ hρ hσ htrρ htrσ

/-- A fourth-moment upper bound on the actual affinity of arbitrary faithful states. -/
theorem faithful_affinity_fourthMoment_upper (ρ σ : Matrix ι ι ℂ)
    (hρ : ρ.PosDef) (hσ : σ.PosDef) (htrρ : ρ.trace=1) (htrσ : σ.trace=1) :
    affinity ρ σ ≤ 1 - (logMoment ρ σ)^2 / logFourthMoment ρ σ *
      (1 - (Real.cosh (Real.sqrt (logFourthMoment ρ σ / logMoment ρ σ)/2))⁻¹) := by
  have h := matrix_gibbs_fourthMoment_upper 1 (logHamiltonian ρ σ)
    (logHamiltonian_isHermitian ρ σ) swapMatrix
  have hR : symmetricResponse (matrixHalfGibbs 1 (logHamiltonian ρ σ)) swapMatrix = 1 :=
    matrix_unitary_response_one 1 (logHamiltonian ρ σ) (logHamiltonian_isHermitian ρ σ)
      swapUnitary
  rw [hR,logHamiltonian_moment ρ σ hρ hσ htrρ htrσ,
    logHamiltonian_fourthMoment ρ σ hρ hσ htrρ htrσ,
    logHamiltonian_overlap ρ σ hρ hσ htrρ htrσ] at h
  simpa only [abs_one,one_div,mul_comm,div_eq_mul_inv,one_mul,mul_one,inv_one] using h

lemma logFourthMoment_nonneg (ρ σ : Matrix ι ι ℂ)
    (hρ : ρ.PosDef) (hσ : σ.PosDef) (htrρ : ρ.trace=1) (htrσ : σ.trace=1) :
    0 ≤ logFourthMoment ρ σ := by
  rw [← logHamiltonian_trace_fourthMoment ρ σ hρ hσ htrρ htrσ]
  exact traceResponse_nonneg _ _
    (matrixGibbsDensity_posSemidef 1 _ (logHamiltonian_isHermitian ρ σ))

/-- Actual normalized states satisfy the modular moment feasibility constraint. -/
theorem logMoment_sq_le_fourthMoment (ρ σ : Matrix ι ι ℂ)
    (hρ : ρ.PosDef) (hσ : σ.PosDef) (htrρ : ρ.trace=1) (htrσ : σ.trace=1) :
    (logMoment ρ σ)^2 ≤ logFourthMoment ρ σ := by
  have h := matrix_fourthMoment_feasibility 1 (logHamiltonian ρ σ)
    (logHamiltonian_isHermitian ρ σ) swapMatrix
  have hR : symmetricResponse (matrixHalfGibbs 1 (logHamiltonian ρ σ)) swapMatrix = 1 :=
    matrix_unitary_response_one 1 (logHamiltonian ρ σ) (logHamiltonian_isHermitian ρ σ)
      swapUnitary
  rwa [hR,logHamiltonian_moment ρ σ hρ hσ htrρ htrσ,
    logHamiltonian_fourthMoment ρ σ hρ hσ htrρ htrσ,one_mul] at h

omit [Nonempty ι] in
lemma logFourthMoment_trace_im_zero (ρ σ : Matrix ι ι ℂ)
    (hρ : ρ.IsHermitian) (hσ : σ.IsHermitian) :
    (ρ * (orderedLogSecond ρ σ * (orderedLogSecond ρ σ)ᴴ) +
      σ * ((orderedLogSecond ρ σ)ᴴ * orderedLogSecond ρ σ)).trace.im = 0 := by
  rw [Matrix.trace_add,Complex.add_im,
    hermitian_product_trace_im_zero _ _ hρ (Matrix.isHermitian_mul_conjTranspose_self _),
    hermitian_product_trace_im_zero _ _ hσ (Matrix.isHermitian_conjTranspose_mul_self _)]
  norm_num

omit [Nonempty ι] in
/-- The actual affinity lies in the second/fourth modular-moment interval.
The formula includes vanishing moments using totalized real division. -/
theorem faithful_state_affinity_fourth_bounds (ρ σ : Matrix ι ι ℂ)
    (hρ : ρ.PosDef) (hσ : σ.PosDef) (htrρ : ρ.trace=1) (htrσ : σ.trace=1) :
    (Real.cosh (Real.sqrt (logMoment ρ σ)/2))⁻¹ ≤ affinity ρ σ ∧
      affinity ρ σ ≤ 1 - (logMoment ρ σ)^2 / logFourthMoment ρ σ *
        (1 - (Real.cosh (Real.sqrt (logFourthMoment ρ σ / logMoment ρ σ)/2))⁻¹) := by
  cases isEmpty_or_nonempty ι with
  | inl h =>
    let : IsEmpty ι := h
    have hz := Matrix.trace_eq_zero_of_isEmpty ρ
    rw [htrρ] at hz
    exact (one_ne_zero hz).elim
  | inr h =>
    let : Nonempty ι := h
    exact ⟨faithful_affinity_moment_bound ρ σ hρ hσ htrρ htrσ,
      faithful_affinity_fourthMoment_upper ρ σ hρ hσ htrρ htrσ⟩

end
end FaithfulAffinity
