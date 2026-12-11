import FiniteDegreeBound

/-! Real orthogonal transformations of the explicit Majorana coordinate system.
This module verifies the observable and response algebra. It does not assert
that a specified Hamiltonian evolution solves a time-dependent matrix ODE. -/

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.MajoranaCompletion
noncomputable section
open PC3084.SpinTransfer PC3084.CollectiveDensity

abbrev MajoranaCoordinates (n : ℕ) := Fin n × Fin 2

/-- Real coordinates correspond to c+c† and i(c†-c) at each site. -/
def encodeCoordinates (n : ℕ) (r : MajoranaCoordinates n → ℝ) : Fin n → ℂ :=
  fun j ↦ (r (j, 0) : ℂ) - (r (j, 1) : ℂ) * Complex.I

lemma encodeCoordinates_norm_sq (n : ℕ) (r : MajoranaCoordinates n → ℝ) (j : Fin n) :
    ‖encodeCoordinates n r j‖ ^ 2 = r (j, 0) ^ 2 + r (j, 1) ^ 2 := by
  rw [← Complex.normSq_eq_norm_sq]
  simp [encodeCoordinates, Complex.normSq, sq]

theorem encodeCoordinates_norm_sum (n : ℕ) (r : MajoranaCoordinates n → ℝ) :
    ∑ j, ‖encodeCoordinates n r j‖ ^ 2 = ∑ a, r a ^ 2 := by
  simp only [encodeCoordinates_norm_sq, Fintype.sum_prod_type, Fin.sum_univ_two]

theorem encodeCoordinates_realPairing (n : ℕ) (r s : MajoranaCoordinates n → ℝ) :
    realPairing n (encodeCoordinates n r) (encodeCoordinates n s) = ∑ a, r a * s a := by
  have hterm (j : Fin n) :
      (star (encodeCoordinates n r j) * encodeCoordinates n s j).re =
        r (j, 0) * s (j, 0) + r (j, 1) * s (j, 1) := by
    simp [encodeCoordinates, Complex.mul_re]
  simp only [realPairing, hterm, Fintype.sum_prod_type, Fin.sum_univ_two]

theorem orthogonal_row_normalized (n : ℕ)
    (R : Matrix (MajoranaCoordinates n) (MajoranaCoordinates n) ℝ)
    (hR : R * Rᵀ = 1) (a : MajoranaCoordinates n) :
    ∑ j, ‖encodeCoordinates n (R a) j‖ ^ 2 = 1 := by
  rw [encodeCoordinates_norm_sum]
  have h := congrArg (fun M : Matrix (MajoranaCoordinates n) (MajoranaCoordinates n) ℝ ↦ M a a) hR
  simpa only [Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply_eq, sq] using h

theorem orthogonal_rows_realPairing (n : ℕ)
    (R : Matrix (MajoranaCoordinates n) (MajoranaCoordinates n) ℝ)
    (hR : R * Rᵀ = 1) (a b : MajoranaCoordinates n) (hab : a ≠ b) :
    realPairing n (encodeCoordinates n (R a)) (encodeCoordinates n (R b)) = 0 := by
  rw [encodeCoordinates_realPairing]
  have h := congrArg (fun M : Matrix (MajoranaCoordinates n) (MajoranaCoordinates n) ℝ ↦ M a b) hR
  simpa only [Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply_ne hab] using h

def rotatedSource (n : ℕ)
    (R : Matrix (MajoranaCoordinates n) (MajoranaCoordinates n) ℝ)
    (a b : MajoranaCoordinates n) : Op n :=
  majoranaBilinear n (encodeCoordinates n (R a)) (encodeCoordinates n (R b))

/-- Any real orthogonal Majorana rotation, any distinct source coordinate pair,
and every density matrix on the concrete qubit Fock space. -/
theorem orthogonal_source_all_state_bound (n : ℕ)
    (R : Matrix (MajoranaCoordinates n) (MajoranaCoordinates n) ℝ)
    (hR : R * Rᵀ = 1) (a b : MajoranaCoordinates n) (hab : a ≠ b)
    (ρ : Op n) (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) :
    (rotatedSource n R a b).IsHermitian ∧
      rotatedSource n R a b * rotatedSource n R a b = 1 ∧
      (∑ j, sourceDensityResponse n (rotatedSource n R a b) ρ j) ≤ 16 :=
  orthonormal_bilinear_observable_and_bound n _ _
    (orthogonal_row_normalized n R hR a) (orthogonal_row_normalized n R hR b)
    (orthogonal_rows_realPairing n R hR a b hab) ρ hρ htrace

theorem orthogonal_source_average_bound (n : ℕ)
    (R : Matrix (MajoranaCoordinates n) (MajoranaCoordinates n) ℝ)
    (hR : R * Rᵀ = 1) (a b : MajoranaCoordinates n) (hab : a ≠ b)
    (ρ : Op n) (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) :
    (∑ j, sourceDensityResponse n (rotatedSource n R a b) ρ j) / (n : ℝ) ≤
      16 / (n : ℝ) :=
  div_le_div_of_nonneg_right
    (orthogonal_source_all_state_bound n R hR a b hab ρ hρ htrace).2.2 (Nat.cast_nonneg n)

def coordinateBasis (n : ℕ) (a : MajoranaCoordinates n) : MajoranaCoordinates n → ℝ :=
  fun b ↦ if b = a then 1 else 0

lemma encode_basis_zero (n : ℕ) (j : Fin n) :
    encodeCoordinates n (coordinateBasis n (j, 0)) =
      fun k ↦ if k = j then 1 else 0 := by
  funext k
  by_cases hk : k = j
  · subst k
    simp [encodeCoordinates, coordinateBasis]
  · simp [encodeCoordinates, coordinateBasis, hk]

lemma encode_basis_one (n : ℕ) (j : Fin n) :
    encodeCoordinates n (coordinateBasis n (j, 1)) =
      fun k ↦ if k = j then -Complex.I else 0 := by
  funext k
  by_cases hk : k = j
  · subst k
    simp [encodeCoordinates, coordinateBasis]
  · simp [encodeCoordinates, coordinateBasis, hk]

lemma linearAnnihilator_basis (n : ℕ) (j : Fin n) (z : ℂ) :
    linearAnnihilator n (fun k ↦ if k = j then z else 0) = z • annihilator n j := by
  simp [linearAnnihilator, ite_smul]

/-- The coordinate pair at site j is exactly the physical on-site Pauli-Z,
including the sign convention of the frozen Jordan-Wigner implementation. -/
theorem coordinate_pair_is_onSite_Z (n : ℕ) (j : Fin n) :
    majoranaBilinear n (encodeCoordinates n (coordinateBasis n (j, 0)))
      (encodeCoordinates n (coordinateBasis n (j, 1))) = onSite n j pauliZ := by
  rw [encode_basis_zero, encode_basis_one, ← densityOf_annihilator]
  have hcar : annihilator n j * (annihilator n j)ᴴ +
      (annihilator n j)ᴴ * annihilator n j = 1 := by
    simpa only [creator, ite_true] using mixed_car n j j
  rw [densityOf_factorization _ (annihilator_sq_zero n j) hcar]
  simp only [majoranaBilinear, majoranaField, linearAnnihilator_basis, one_smul,
    Matrix.conjTranspose_smul]
  have hy : (-Complex.I) • annihilator n j + star (-Complex.I) • (annihilator n j)ᴴ =
      (-Complex.I) • (annihilator n j - (annihilator n j)ᴴ) := by simp [smul_sub]
  rw [hy, mul_smul_comm, smul_smul]
  simp

theorem identity_rotation_is_onSite_Z (n : ℕ) (j : Fin n) :
    rotatedSource n 1 (j, 0) (j, 1) = onSite n j pauliZ := by
  have hb (a : MajoranaCoordinates n) :
      (1 : Matrix (MajoranaCoordinates n) (MajoranaCoordinates n) ℝ) a =
        coordinateBasis n a := by
    funext b
    simp [Matrix.one_apply, coordinateBasis, eq_comm]
  simpa only [rotatedSource, hb] using coordinate_pair_is_onSite_Z n j

end
end PC3084.MajoranaCompletion
