import QuadratureStrengthening

/-! Concrete real Majorana fields on the finite Jordan-Wigner qubit space.
A complex coefficient vector encodes the two real coefficients per site. -/

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.MajoranaCompletion
noncomputable section
open PC3084.SpinTransfer PC3084.SpinNorms PC3084.CollectiveDensity

def majoranaField (n : ℕ) (u : Fin n → ℂ) : Op n :=
  linearAnnihilator n u + (linearAnnihilator n u)ᴴ

def realPairing (n : ℕ) (u v : Fin n → ℂ) : ℝ :=
  ∑ j, (star (u j) * v j).re

theorem majoranaField_isHermitian (n : ℕ) (u : Fin n → ℂ) :
    (majoranaField n u).IsHermitian := by
  change (majoranaField n u)ᴴ = majoranaField n u
  simp [majoranaField, Matrix.conjTranspose_add, add_comm]

theorem majoranaField_norm (n : ℕ) (u : Fin n → ℂ)
    (hu : ∑ j, ‖u j‖ ^ 2 = 1) : ‖majoranaField n u‖ = 1 := by
  have hcar : linearAnnihilator n u * (linearAnnihilator n u)ᴴ +
      (linearAnnihilator n u)ᴴ * linearAnnihilator n u = 1 := by
    rw [linearAnnihilator_car, hu, Complex.ofReal_one, one_smul]
  simpa [majoranaField] using
    pair_quadrature_norm _ (linearAnnihilator_sq_zero n u) hcar 1 1 rfl

lemma linearAnnihilator_anti_pair (n : ℕ) (u v : Fin n → ℂ) :
    linearAnnihilator n u * linearAnnihilator n v +
      linearAnnihilator n v * linearAnnihilator n u = 0 := by
  change linearAnnihilator n u * (∑ j, v j • annihilator n j) +
    (∑ j, v j • annihilator n j) * linearAnnihilator n u = 0
  simp only [Finset.mul_sum, Finset.sum_mul, mul_smul_comm, smul_mul_assoc,
    ← Finset.sum_add_distrib, ← smul_add, linearAnnihilator_anti,
    smul_zero, Finset.sum_const_zero]

lemma linearAnnihilator_mixed_pair (n : ℕ) (u v : Fin n → ℂ) :
    linearAnnihilator n u * (linearAnnihilator n v)ᴴ +
      (linearAnnihilator n v)ᴴ * linearAnnihilator n u =
      (∑ j, star (v j) * u j) • 1 := by
  rw [linearAnnihilator_star]
  simp only [Finset.mul_sum, Finset.sum_mul, mul_smul_comm, smul_mul_assoc,
    ← Finset.sum_add_distrib, ← smul_add, linearAnnihilator_mixed,
    smul_smul, ← Finset.sum_smul]

lemma mixed_pair_real (n : ℕ) (u v : Fin n → ℂ) :
    (∑ j, star (v j) * u j) + (∑ j, star (u j) * v j) =
      ((2 * realPairing n u v : ℝ) : ℂ) := by
  rw [← Finset.sum_add_distrib]
  have hterm (j : Fin n) : star (v j) * u j + star (u j) * v j =
      ((2 * (star (u j) * v j).re : ℝ) : ℂ) := by
    have hs : star (star (u j) * v j) = star (v j) * u j := by simp [mul_comm]
    rw [← hs, add_comm]
    exact Complex.add_conj _
  simp_rw [hterm]
  rw [← Complex.ofReal_sum, ← Finset.mul_sum]
  rfl

/-- The full real CAR, derived from the explicit frozen Jordan-Wigner matrices. -/
theorem majoranaField_car (n : ℕ) (u v : Fin n → ℂ) :
    majoranaField n u * majoranaField n v +
      majoranaField n v * majoranaField n u =
      ((2 * realPairing n u v : ℝ) : ℂ) • 1 := by
  have hstar : (linearAnnihilator n u)ᴴ * (linearAnnihilator n v)ᴴ +
      (linearAnnihilator n v)ᴴ * (linearAnnihilator n u)ᴴ = 0 := by
    simpa only [Matrix.conjTranspose_add, Matrix.conjTranspose_mul,
      Matrix.conjTranspose_zero] using
      congrArg Matrix.conjTranspose (linearAnnihilator_anti_pair n v u)
  calc
    _ = (linearAnnihilator n u * linearAnnihilator n v +
          linearAnnihilator n v * linearAnnihilator n u) +
        (linearAnnihilator n u * (linearAnnihilator n v)ᴴ +
          (linearAnnihilator n v)ᴴ * linearAnnihilator n u) +
        (linearAnnihilator n v * (linearAnnihilator n u)ᴴ +
          (linearAnnihilator n u)ᴴ * linearAnnihilator n v) +
        ((linearAnnihilator n u)ᴴ * (linearAnnihilator n v)ᴴ +
          (linearAnnihilator n v)ᴴ * (linearAnnihilator n u)ᴴ) := by
      unfold majoranaField
      noncomm_ring
    _ = _ := by
      rw [linearAnnihilator_anti_pair, linearAnnihilator_mixed_pair,
        linearAnnihilator_mixed_pair, hstar, zero_add, add_zero,
        ← add_smul, mixed_pair_real]

theorem majoranaField_sq (n : ℕ) (u : Fin n → ℂ)
    (hu : ∑ j, ‖u j‖ ^ 2 = 1) : majoranaField n u * majoranaField n u = 1 := by
  have hpair : realPairing n u u = 1 := by
    simpa only [realPairing, star_mul_eq_norm_sq, Complex.ofReal_re] using hu
  have h := majoranaField_car n u u
  rw [hpair] at h
  norm_num only [mul_one, Complex.ofReal_ofNat] at h
  have htwo : (2 : ℂ) • (majoranaField n u * majoranaField n u) = (2 : ℂ) • 1 := by
    simpa only [two_smul] using h
  exact (smul_right_injective (M := Op n) (by norm_num : (2 : ℂ) ≠ 0)) htwo

def majoranaBilinear (n : ℕ) (u v : Fin n → ℂ) : Op n :=
  Complex.I • (majoranaField n u * majoranaField n v)

theorem majoranaBilinear_isHermitian (n : ℕ) (u v : Fin n → ℂ)
    (huv : realPairing n u v = 0) : (majoranaBilinear n u v).IsHermitian := by
  have hanti : majoranaField n v * majoranaField n u =
      -(majoranaField n u * majoranaField n v) := by
    have h := majoranaField_car n u v
    simp only [huv, mul_zero, Complex.ofReal_zero, zero_smul] at h
    exact eq_neg_of_add_eq_zero_right h
  change (majoranaBilinear n u v)ᴴ = majoranaBilinear n u v
  simp only [majoranaBilinear, Matrix.conjTranspose_smul, Matrix.conjTranspose_mul,
    (majoranaField_isHermitian n u).eq, (majoranaField_isHermitian n v).eq, hanti]
  simp

theorem majoranaBilinear_sq (n : ℕ) (u v : Fin n → ℂ)
    (hu : ∑ j, ‖u j‖ ^ 2 = 1) (hv : ∑ j, ‖v j‖ ^ 2 = 1)
    (huv : realPairing n u v = 0) :
    majoranaBilinear n u v * majoranaBilinear n u v = 1 := by
  have hanti : majoranaField n v * majoranaField n u =
      -(majoranaField n u * majoranaField n v) := by
    have h := majoranaField_car n u v
    simp only [huv, mul_zero, Complex.ofReal_zero, zero_smul] at h
    exact eq_neg_of_add_eq_zero_right h
  have hprod : (majoranaField n u * majoranaField n v) *
      (majoranaField n u * majoranaField n v) = -1 := by
    calc
      _ = majoranaField n u * (majoranaField n v * majoranaField n u) *
          majoranaField n v := by noncomm_ring
      _ = -((majoranaField n u * majoranaField n u) *
          (majoranaField n v * majoranaField n v)) := by rw [hanti]; noncomm_ring
      _ = -1 := by rw [majoranaField_sq n u hu, majoranaField_sq n v hv, mul_one]
  simp only [majoranaBilinear, smul_mul_assoc, mul_smul_comm, smul_smul,
    Complex.I_mul_I, hprod, neg_smul, one_smul, neg_neg]

/-- Exact norm of the commutator with an actual local Pauli-Z target. -/
theorem majoranaField_density_comm_norm (n : ℕ) (u : Fin n → ℂ) (j : Fin n) :
    ‖comm (majoranaField n u) (onSite n j pauliZ)‖ = 2 * ‖u j‖ := by
  rw [← densityOf_annihilator]
  exact (quadrature_density_comm_norms (linearAnnihilator n u) (annihilator n j) (u j)
    (annihilator_sq_zero n j) (by simpa only [creator, ite_true] using mixed_car n j j)
    (linearAnnihilator_anti n u j) (linearAnnihilator_mixed n u j)).1

end
end PC3084.MajoranaCompletion
