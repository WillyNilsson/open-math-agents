import SharpRankBudget

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.SharpRank
noncomputable section
open PC3084.SpinTransfer PC3084.MajoranaCompletion

lemma product_field_sign (n k : ℕ) (u : Fin k → Vec n) (x : Vec n)
    (hx : ∀ r, dot (u r) x = 0) :
    product n k u * gamma n x = (-1 : ℂ)^k • (gamma n x * product n k u) := by
  induction k with
  | zero => simp [product_zero]
  | succ k ih =>
    rw [product_succ]
    calc
      _ = gamma n (u 0) * (product n k (fun r ↦ u r.succ) * gamma n x) := by noncomm_ring
      _ = (-1 : ℂ)^k • ((gamma n (u 0) * gamma n x) * product n k (fun r ↦ u r.succ)) := by
        rw [ih _ (fun r ↦ hx r.succ), mul_smul_comm]
        congr 1
        noncomm_ring
      _ = (-1 : ℂ)^k • (-(gamma n x * product n (k+1) u)) := by
        rw [gamma_anticommute n (u 0) x (hx 0), product_succ]
        congr 1
        noncomm_ring
      _ = _ := by simp [pow_succ, product_succ]

/-- Recursive Clifford phase: each additional field contributes i^k. -/
def parityPhase : ℕ → ℂ
  | 0 => 1
  | k+1 => Complex.I^k * parityPhase k

def paritySource (n k : ℕ) (u : Fin k → Vec n) : Op n :=
  parityPhase k • product n k u

lemma parityPhase_norm (k : ℕ) : ‖parityPhase k‖ = 1 := by
  induction k with
  | zero => simp [parityPhase]
  | succ k ih => simp [parityPhase, norm_pow, ih]
lemma paritySource_zero (n : ℕ) (u : Fin 0 → Vec n) : paritySource n 0 u = 1 := by
  simp [paritySource, parityPhase, product_zero]
lemma paritySource_succ (n k : ℕ) (u : Fin (k+1) → Vec n) :
    paritySource n (k+1) u = Complex.I^k • (gamma n (u 0) *
      paritySource n k (fun r ↦ u r.succ)) := by
  simp only [paritySource, parityPhase, product_succ, mul_smul_comm, smul_smul]

lemma paritySource_field_sign (n k : ℕ) (u : Fin k → Vec n) (x : Vec n)
    (hx : ∀ r, dot (u r) x = 0) :
    paritySource n k u * gamma n x = (-1 : ℂ)^k • (gamma n x * paritySource n k u) := by
  simp only [paritySource, smul_mul_assoc, product_field_sign n k u x hx,
    mul_smul_comm, smul_smul]
  rw [mul_comm]

/-- The selected phase makes the actual product a Hermitian observable at every degree. -/
theorem paritySource_isHermitian (n k : ℕ) (u : Fin k → Vec n)
    (hu : Orthonormal u) : (paritySource n k u).IsHermitian := by
  induction k with
  | zero => simp [paritySource_zero]
  | succ k ih =>
    change (paritySource n (k+1) u)ᴴ = paritySource n (k+1) u
    rw [paritySource_succ, Matrix.conjTranspose_smul, Matrix.conjTranspose_mul,
      (ih _ (orthonormal_tail u hu)).eq, (gamma_isHermitian n (u 0)).eq]
    have hx (r : Fin k) : dot (u r.succ) (u 0) = 0 := by
      rw [dot_comm]
      exact orthonormal_head_tail u hu r
    rw [paritySource_field_sign n k _ _ hx, smul_smul]
    congr 1
    simp only [star_pow, Complex.star_def, Complex.conj_I]
    rw [← mul_pow]
    simp

lemma paritySource_mul_star (n k : ℕ) (u : Fin k → Vec n)
    (hu : Orthonormal u) : paritySource n k u * (paritySource n k u)ᴴ = 1 := by
  simp only [paritySource, Matrix.conjTranspose_smul, smul_mul_assoc, mul_smul_comm,
    smul_smul, product_mul_star n k u hu]
  rw [PC3084.CollectiveDensity.star_mul_eq_norm_sq, parityPhase_norm]
  norm_num

theorem paritySource_sq (n k : ℕ) (u : Fin k → Vec n) (hu : Orthonormal u) :
    paritySource n k u * paritySource n k u = 1 := by
  simpa only [(paritySource_isHermitian n k u hu).eq] using paritySource_mul_star n k u hu

lemma phased_product_comm_norm (n k : ℕ) (u : Fin k → Vec n) (η : ℂ) (hη : ‖η‖ = 1)
    (B : Op n) : ‖comm (η • product n k u) B‖ = ‖comm (product n k u) B‖ := by
  rw [comm_smul_left, norm_smul, hη, one_mul]

theorem phased_collective_norm_rank_bound (n k : ℕ) (hn : 0 < n)
    (u : Fin k → Vec n) (hu : Orthonormal u) (η : ℂ) (hη : ‖η‖ = 1) :
    ∑ j, ‖comm (η • product n k u) (onSite n j pauliZ)‖^2 ≤
      4 * (k : ℝ) * (2 - (k : ℝ)/(n : ℝ)) := by
  simp only [phased_product_comm_norm n k u η hη]
  exact collective_norm_rank_bound n k hn u hu

theorem phased_all_state_rank_bound (n k : ℕ) (hn : 0 < n)
    (u : Fin k → Vec n) (hu : Orthonormal u) (η : ℂ) (hη : ‖η‖ = 1)
    (ρ : Op n) (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) :
    ∑ j, sourceDensityResponse n (η • product n k u) ρ j ≤
      4 * (k : ℝ) * (2 - (k : ℝ)/(n : ℝ)) := by
  calc
    _ ≤ ∑ j, ‖comm (η • product n k u) (onSite n j pauliZ)‖^2 := by
      exact Finset.sum_le_sum fun j _ ↦
        PC3084.TraceBound.density_regularized_trace_le _ _ hρ (by rw [htrace]; rfl)
    _ ≤ _ := phased_collective_norm_rank_bound n k hn u hu η hη

/-- Complete observable and all-state theorem for every orthonormal parity product. -/
theorem parity_observable_and_rank_bound (n k : ℕ) (hn : 0 < n)
    (u : Fin k → Vec n) (hu : Orthonormal u)
    (ρ : Op n) (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) :
    (paritySource n k u).IsHermitian ∧ paritySource n k u * paritySource n k u = 1 ∧
      (∑ j, sourceDensityResponse n (paritySource n k u) ρ j) ≤
      4 * (k : ℝ) * (2 - (k : ℝ)/(n : ℝ)) := by
  exact ⟨paritySource_isHermitian n k u hu, paritySource_sq n k u hu,
    phased_all_state_rank_bound n k hn u hu _ (parityPhase_norm k) ρ hρ htrace⟩

theorem even_parity_all_state_bound (n r : ℕ) (hn : 0 < n)
    (u : Fin (2*r) → Vec n) (hu : Orthonormal u)
    (ρ : Op n) (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) :
    ∑ j, sourceDensityResponse n (paritySource n (2*r) u) ρ j ≤
      16 * (r : ℝ) * (1 - (r : ℝ)/(n : ℝ)) := by
  have h := (parity_observable_and_rank_bound n (2*r) hn u hu ρ hρ htrace).2.2
  convert h using 1
  push_cast
  ring

lemma orthogonal_rows_family (n k : ℕ) (R : Matrix (Coord n) (Coord n) ℝ)
    (hR : R * Rᵀ = 1) (a : Fin k → Coord n) (ha : Function.Injective a) :
    Orthonormal (fun r ↦ R (a r)) := by
  intro r s
  have h := congrArg (fun M : Matrix (Coord n) (Coord n) ℝ ↦ M (a r) (a s)) hR
  simpa only [dot, Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply,
    ha.eq_iff] using h

/-- Any selected orthonormal frame coming from a real orthogonal Majorana rotation. -/
theorem orthogonal_parity_all_state_bound (n k : ℕ) (hn : 0 < n)
    (R : Matrix (Coord n) (Coord n) ℝ) (hR : R * Rᵀ = 1)
    (a : Fin k → Coord n) (ha : Function.Injective a)
    (ρ : Op n) (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) :
    ∑ j, sourceDensityResponse n (paritySource n k (fun r ↦ R (a r))) ρ j ≤
      4 * (k : ℝ) * (2 - (k : ℝ)/(n : ℝ)) :=
  (parity_observable_and_rank_bound n k hn _ (orthogonal_rows_family n k R hR a ha)
    ρ hρ htrace).2.2

/-- The finite-size improvement for exactly the previously formalized rotatedSource. -/
theorem rotated_bilinear_all_state_bound (n : ℕ) (hn : 0 < n)
    (R : Matrix (Coord n) (Coord n) ℝ) (hR : R * Rᵀ = 1)
    (a b : Coord n) (hab : a ≠ b)
    (ρ : Op n) (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) :
    ∑ j, sourceDensityResponse n (rotatedSource n R a b) ρ j ≤
      16 * (1 - 1/(n : ℝ)) := by
  let sel : Fin 2 → Coord n := ![a,b]
  have hs : Function.Injective sel := by
    intro i j hij
    fin_cases i <;> fin_cases j <;> simp_all [sel]
  have heq : paritySource n 2 (fun r ↦ R (sel r)) = rotatedSource n R a b := by
    simp [paritySource, parityPhase, product, majoranaProduct, rotatedSource,
      majoranaBilinear, sel]
  have h := orthogonal_parity_all_state_bound n 2 hn R hR sel hs ρ hρ htrace
  rw [heq] at h
  convert h using 1
  norm_num
  ring

end
end PC3084.SharpRank
