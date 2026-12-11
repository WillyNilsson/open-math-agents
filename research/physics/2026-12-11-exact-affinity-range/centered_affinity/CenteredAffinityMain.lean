import CenteredAffinity

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace CenteredAffinity
noncomputable section
open FaithfulAffinity ThermalMatrix

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

lemma scalar_weight_product (c : ℝ) :
    (Real.exp (-c/4):ℂ) * (Real.exp (c/4):ℂ) = 1 := by
  rw [← Complex.ofReal_mul,← Real.exp_add]
  have h : -c/4+c/4=0 := by ring
  rw [h,Real.exp_zero,Complex.ofReal_one]

lemma weighted_swap_product (A B : Matrix ι ι ℂ) (c : ℝ) :
    let X := twoBlock ((Real.exp (-c/4):ℂ) • A) ((Real.exp (c/4):ℂ) • B)
    X * swapMatrix * X * swapMatrix = twoBlock (A*B) (B*A) := by
  dsimp only
  calc
    _ = twoBlock ((Real.exp (-c/4):ℂ) • A) ((Real.exp (c/4):ℂ) • B) *
        (swapMatrix * twoBlock ((Real.exp (-c/4):ℂ) • A)
          ((Real.exp (c/4):ℂ) • B) * swapMatrix) := by simp only [mul_assoc]
    _ = _ := by
      rw [swap_twoBlock_swap,twoBlock_mul]
      simp only [smul_mul_assoc,mul_smul_comm,smul_smul]
      have h := scalar_weight_product c
      have hr : (Real.exp (c/4):ℂ) * (Real.exp (-c/4):ℂ) = 1 := by rw [mul_comm,h]
      rw [h,hr,one_smul,one_smul]

lemma inverse_sqrt_square (z : ℝ) (hz : 0 ≤ z) :
    (((Real.sqrt z)⁻¹:ℝ):ℂ) * (((Real.sqrt z)⁻¹:ℝ):ℂ) = ((z⁻¹:ℝ):ℂ) := by
  rw [← pow_two,← Complex.ofReal_pow,inv_pow,Real.sq_sqrt hz]

/-- The literal weighted swap overlap is affinity divided by cosh(c/2). -/
theorem weightedLogHamiltonian_overlap (ρ σ : Matrix ι ι ℂ) (c : ℝ)
    (hρ : ρ.PosDef) (hσ : σ.PosDef) (htrρ : ρ.trace=1) (htrσ : σ.trace=1) :
    regularizedTrace (matrixHalfGibbs 1 (weightedLogHamiltonian ρ σ c)) swapMatrix =
      affinity ρ σ / Real.cosh (c/2) := by
  unfold regularizedTrace
  rw [weightedLogHamiltonian_halfGibbs ρ σ c hρ hσ htrρ htrσ,swapMatrix_star]
  simp only [smul_mul_assoc,mul_smul_comm,smul_smul]
  rw [weighted_swap_product]
  rw [inverse_sqrt_square _ (by positivity),Matrix.trace_smul,twoBlock_trace,
    Matrix.trace_mul_comm (CFC.sqrt σ) (CFC.sqrt ρ)]
  unfold affinity
  simp only [smul_eq_mul,Complex.mul_re,Complex.add_re,Complex.ofReal_re,Complex.ofReal_im,
    zero_mul,sub_zero]
  field_simp
  ring

variable [Nonempty ι]

/-- The any-center bound for actual faithful finite density matrices. -/
theorem faithful_affinity_centered_norm_bound_nonempty (ρ σ : Matrix ι ι ℂ) (c : ℝ)
    (hρ : ρ.PosDef) (hσ : σ.PosDef) (htrρ : ρ.trace=1) (htrσ : σ.trace=1) :
    Real.cosh (c/2) * (Real.cosh (‖centeredLog ρ σ c‖/2))⁻¹ ≤ affinity ρ σ := by
  have h := matrix_unitary_norm_lower 1 (weightedLogHamiltonian ρ σ c)
    (weightedLogHamiltonian_isHermitian ρ σ c) swapUnitary
  change (Real.cosh ((|1|/2) * ‖weightedLogHamiltonian ρ σ c * swapMatrix -
      swapMatrix * weightedLogHamiltonian ρ σ c‖))⁻¹ ≤
    regularizedTrace (matrixHalfGibbs 1 (weightedLogHamiltonian ρ σ c)) swapMatrix at h
  rw [weightedLogHamiltonian_commutator_norm,
    weightedLogHamiltonian_overlap ρ σ c hρ hσ htrρ htrσ] at h
  have h' := (le_div_iff₀ (Real.cosh_pos (c/2))).mp h
  simpa only [abs_one,one_div,div_eq_mul_inv,mul_comm,one_mul] using h'

omit [Nonempty ι] in
/-- No common eigenbasis, assumed block identities, or centering hypothesis is required. -/
theorem faithful_affinity_centered_norm_bound (ρ σ : Matrix ι ι ℂ) (c : ℝ)
    (hρ : ρ.PosDef) (hσ : σ.PosDef) (htrρ : ρ.trace=1) (htrσ : σ.trace=1) :
    Real.cosh (c/2) * (Real.cosh (‖centeredLog ρ σ c‖/2))⁻¹ ≤ affinity ρ σ := by
  cases isEmpty_or_nonempty ι with
  | inl h =>
    let : IsEmpty ι := h
    have hz := Matrix.trace_eq_zero_of_isEmpty ρ
    rw [htrρ] at hz
    exact (one_ne_zero hz).elim
  | inr h =>
    let : Nonempty ι := h
    exact faithful_affinity_centered_norm_bound_nonempty ρ σ c hρ hσ htrρ htrσ

omit [Nonempty ι] in
theorem faithful_affinity_centered_sech_bound (ρ σ : Matrix ι ι ℂ) (c : ℝ)
    (hρ : ρ.PosDef) (hσ : σ.PosDef) (htrρ : ρ.trace=1) (htrσ : σ.trace=1) :
    (Real.cosh (‖centeredLog ρ σ c‖/2))⁻¹ ≤ affinity ρ σ := by
  have h := faithful_affinity_centered_norm_bound ρ σ c hρ hσ htrρ htrσ
  have hcosh := Real.one_le_cosh (c/2)
  have hpos : 0 ≤ (Real.cosh (‖centeredLog ρ σ c‖/2))⁻¹ := by positivity
  nlinarith

end
end CenteredAffinity
