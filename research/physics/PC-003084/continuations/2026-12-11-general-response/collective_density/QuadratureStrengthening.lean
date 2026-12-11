import CollectiveDensity

/-! A quadrature factorization improves the collective constant from 64 to 16.
The physical Hamiltonian/state scope is unchanged: number-conserving quadratic
Fock dynamics, and arbitrary density matrices. -/

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.CollectiveDensity
noncomputable section
open PC3084.SpinTransfer

section Quadratures
variable {α : Type*} [Fintype α] [DecidableEq α] [Nonempty α]

lemma star_mul_eq_norm_sq (z : ℂ) : star z * z = ((‖z‖ ^ 2 : ℝ) : ℂ) := by
  simpa only [Complex.star_def, Complex.normSq_eq_norm_sq] using
    (Complex.normSq_eq_conj_mul_self (z := z)).symm

lemma mul_star_eq_norm_sq (z : ℂ) : z * star z = ((‖z‖ ^ 2 : ℝ) : ℂ) := by
  rw [mul_comm, star_mul_eq_norm_sq]

lemma pair_quadrature_norm (C : Matrix α α ℂ) (hCsq : C * C = 0)
    (hcar : C * Cᴴ + Cᴴ * C = 1) (z w : ℂ) (hzw : ‖z‖ = ‖w‖) :
    ‖z • C + w • Cᴴ‖ = ‖z‖ := by
  have hCstar : Cᴴ * Cᴴ = 0 := by
    simpa only [Matrix.conjTranspose_mul, Matrix.conjTranspose_zero] using
      congrArg Matrix.conjTranspose hCsq
  have hs : (z • C + w • Cᴴ)ᴴ * (z • C + w • Cᴴ) =
      ((‖z‖ ^ 2 : ℝ) : ℂ) • (1 : Matrix α α ℂ) := by
    simp only [Matrix.conjTranspose_add, Matrix.conjTranspose_smul,
      Matrix.conjTranspose_conjTranspose, add_mul, mul_add,
      smul_mul_assoc, mul_smul_comm, smul_smul, hCsq, hCstar,
      smul_zero, add_zero, zero_add, mul_star_eq_norm_sq]
    rw [← hzw, ← smul_add, add_comm (Cᴴ * C), hcar]
  have hn := congrArg norm hs
  rw [Matrix.l2_opNorm_conjTranspose_mul_self, norm_smul, norm_one, mul_one,
    Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)] at hn
  exact (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).mp (by simpa only [sq] using hn)

omit [Nonempty α] in
lemma densityOf_factorization (A : Matrix α α ℂ) (hAsq : A * A = 0)
    (hcar : A * Aᴴ + Aᴴ * A = 1) :
    densityOf A = (A + Aᴴ) * (A - Aᴴ) := by
  have hAstar : Aᴴ * Aᴴ = 0 := by
    simpa only [Matrix.conjTranspose_mul, Matrix.conjTranspose_zero] using
      congrArg Matrix.conjTranspose hAsq
  calc
    densityOf A = Aᴴ * A - A * Aᴴ := by
      unfold densityOf
      rw [← hcar, two_smul]
      abel
    _ = (A + Aᴴ) * (A - Aᴴ) := by
      calc
        _ = A * A + (Aᴴ * A - A * Aᴴ) - Aᴴ * Aᴴ := by rw [hAsq, hAstar]; simp
        _ = _ := by noncomm_ring

omit [Nonempty α] in
lemma densityOf_isHermitian (C : Matrix α α ℂ) : (densityOf C).IsHermitian := by
  change (densityOf C)ᴴ = densityOf C
  simp [densityOf, Matrix.conjTranspose_mul]

omit [Nonempty α] in
lemma annihilator_density_comm (A C : Matrix α α ℂ) (z : ℂ)
    (hanti : A * C + C * A = 0) (hmixed : A * Cᴴ + Cᴴ * A = z • 1) :
    A * densityOf C - densityOf C * A = (2 : ℂ) • (z • C) := by
  have hn : A * (Cᴴ * C) - (Cᴴ * C) * A = z • C := by
    calc
      _ = (A * Cᴴ + Cᴴ * A) * C - Cᴴ * (A * C + C * A) := by noncomm_ring
      _ = _ := by rw [hmixed, hanti]; simp
  simp only [densityOf, two_smul]
  calc
    _ = (A * (Cᴴ * C) - (Cᴴ * C) * A) +
        (A * (Cᴴ * C) - (Cᴴ * C) * A) := by noncomm_ring
    _ = _ := by rw [hn]

omit [Nonempty α] in
lemma creator_density_comm (A C : Matrix α α ℂ) (z : ℂ)
    (hanti : A * C + C * A = 0) (hmixed : A * Cᴴ + Cᴴ * A = z • 1) :
    Aᴴ * densityOf C - densityOf C * Aᴴ = -((2 : ℂ) • (star z • Cᴴ)) := by
  have h := congrArg Matrix.conjTranspose (annihilator_density_comm A C z hanti hmixed)
  simp only [Matrix.conjTranspose_sub, Matrix.conjTranspose_mul,
    (densityOf_isHermitian C).eq, Matrix.conjTranspose_smul] at h
  calc
    _ = -(densityOf C * Aᴴ - Aᴴ * densityOf C) := by abel
    _ = _ := by rw [h]; simp

lemma quadrature_density_comm_norms (A C : Matrix α α ℂ) (z : ℂ)
    (hCsq : C * C = 0) (hcar : C * Cᴴ + Cᴴ * C = 1)
    (hanti : A * C + C * A = 0) (hmixed : A * Cᴴ + Cᴴ * A = z • 1) :
    ‖(A + Aᴴ) * densityOf C - densityOf C * (A + Aᴴ)‖ = 2 * ‖z‖ ∧
    ‖(A - Aᴴ) * densityOf C - densityOf C * (A - Aᴴ)‖ = 2 * ‖z‖ := by
  have hplus : (A + Aᴴ) * densityOf C - densityOf C * (A + Aᴴ) =
      (2 : ℂ) • (z • C - star z • Cᴴ) := by
    calc
      _ = (A * densityOf C - densityOf C * A) +
          (Aᴴ * densityOf C - densityOf C * Aᴴ) := by noncomm_ring
      _ = _ := by rw [annihilator_density_comm A C z hanti hmixed,
        creator_density_comm A C z hanti hmixed]; simp [sub_eq_add_neg]
  have hminus : (A - Aᴴ) * densityOf C - densityOf C * (A - Aᴴ) =
      (2 : ℂ) • (z • C + star z • Cᴴ) := by
    calc
      _ = (A * densityOf C - densityOf C * A) -
          (Aᴴ * densityOf C - densityOf C * Aᴴ) := by noncomm_ring
      _ = _ := by rw [annihilator_density_comm A C z hanti hmixed,
        creator_density_comm A C z hanti hmixed]; simp [smul_add]
  have hnplus : ‖z • C + star z • Cᴴ‖ = ‖z‖ :=
    pair_quadrature_norm C hCsq hcar z (star z) (by simp)
  have hnminus : ‖z • C - star z • Cᴴ‖ = ‖z‖ := by
    simpa only [neg_smul, sub_eq_add_neg] using
      pair_quadrature_norm C hCsq hcar z (-star z) (by simp)
  rw [hplus, hminus, norm_smul, norm_smul, hnminus, hnplus]
  norm_num

/-- Quadrature factorization avoids the factor-two loss from a direct triangle
bound on the rank-two density commutator. -/
theorem densityCommutator_norm_le_four (A C : Matrix α α ℂ) (z : ℂ)
    (hAsq : A * A = 0) (hAcar : A * Aᴴ + Aᴴ * A = 1)
    (hCsq : C * C = 0) (hCcar : C * Cᴴ + Cᴴ * C = 1)
    (hanti : A * C + C * A = 0) (hmixed : A * Cᴴ + Cᴴ * A = z • 1) :
    ‖densityCommutator A C‖ ≤ 4 * ‖z‖ := by
  have hAp : ‖A + Aᴴ‖ = 1 := by
    simpa using pair_quadrature_norm A hAsq hAcar 1 1 rfl
  have hAm : ‖A - Aᴴ‖ = 1 := by
    simpa [sub_eq_add_neg] using pair_quadrature_norm A hAsq hAcar 1 (-1) (by simp)
  obtain ⟨hp, hm⟩ := quadrature_density_comm_norms A C z hCsq hCcar hanti hmixed
  have hid : densityCommutator A C =
      (A + Aᴴ) * ((A - Aᴴ) * densityOf C - densityOf C * (A - Aᴴ)) +
      ((A + Aᴴ) * densityOf C - densityOf C * (A + Aᴴ)) * (A - Aᴴ) := by
    unfold densityCommutator
    rw [densityOf_factorization A hAsq hAcar]
    noncomm_ring
  rw [hid]
  calc
    _ ≤ ‖(A + Aᴴ) * ((A - Aᴴ) * densityOf C - densityOf C * (A - Aᴴ))‖ +
        ‖((A + Aᴴ) * densityOf C - densityOf C * (A + Aᴴ)) * (A - Aᴴ)‖ := norm_add_le _ _
    _ ≤ ‖A + Aᴴ‖ * ‖(A - Aᴴ) * densityOf C - densityOf C * (A - Aᴴ)‖ +
        ‖(A + Aᴴ) * densityOf C - densityOf C * (A + Aᴴ)‖ * ‖A - Aᴴ‖ :=
      add_le_add (norm_mul_le _ _) (norm_mul_le _ _)
    _ = 4 * ‖z‖ := by rw [hAp, hAm, hp, hm]; ring

end Quadratures

lemma annihilator_sq_zero (n : ℕ) (j : Fin n) :
    annihilator n j * annihilator n j = 0 := by
  have h : (2 : ℂ) • (annihilator n j * annihilator n j) = 0 := by
    simpa only [two_smul] using annihilator_car n j j
  exact (smul_eq_zero.mp h).resolve_left (by norm_num)

lemma linearAnnihilator_sq_zero (n : ℕ) (u : Fin n → ℂ) :
    linearAnnihilator n u * linearAnnihilator n u = 0 := by
  have hanti (v : Fin n → ℂ) :
      linearAnnihilator n u * linearAnnihilator n v +
        linearAnnihilator n v * linearAnnihilator n u = 0 := by
    change linearAnnihilator n u * (∑ j, v j • annihilator n j) +
      (∑ j, v j • annihilator n j) * linearAnnihilator n u = 0
    simp only [Finset.mul_sum, Finset.sum_mul, mul_smul_comm, smul_mul_assoc,
      ← Finset.sum_add_distrib, ← smul_add, linearAnnihilator_anti,
      smul_zero, Finset.sum_const_zero]
  have h : (2 : ℂ) • (linearAnnihilator n u * linearAnnihilator n u) = 0 := by
    simpa only [two_smul] using hanti u
  exact (smul_eq_zero.mp h).resolve_left (by norm_num)

theorem physicalDensityCommutator_norm_le_four (n : ℕ)
    (h : Matrix (Fin n) (Fin n) ℂ) (hh : h.IsHermitian) (t : ℝ) (i j : Fin n) :
    ‖physicalDensityCommutator n h t i j‖ ≤
      4 * ‖oneParticlePropagator n h t i j‖ := by
  rw [physicalDensityCommutator_eq n h t hh]
  apply densityCommutator_norm_le_four
  · exact linearAnnihilator_sq_zero n _
  · rw [linearAnnihilator_car, propagator_row_normalized n h t hh i,
      Complex.ofReal_one, one_smul]
  · exact annihilator_sq_zero n j
  · simpa only [creator, ite_true] using mixed_car n j j
  · exact linearAnnihilator_anti n _ j
  · exact linearAnnihilator_mixed n _ j

theorem densityResponse_le_sixteen_transition_probability (n : ℕ)
    (h : Matrix (Fin n) (Fin n) ℂ) (hh : h.IsHermitian) (ρ : Op n)
    (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) (t : ℝ) (i j : Fin n) :
    densityResponse n h ρ t i j ≤ 16 * ‖oneParticlePropagator n h t i j‖ ^ 2 := by
  have htrace' : ρ.trace.re = 1 := by rw [htrace]; rfl
  have ht := PC3084.TraceBound.density_regularized_trace_le ρ
    (physicalDensityCommutator n h t i j) hρ htrace'
  have hn := physicalDensityCommutator_norm_le_four n h hh t i j
  change (CFC.sqrt ρ * (physicalDensityCommutator n h t i j)ᴴ *
    CFC.sqrt ρ * physicalDensityCommutator n h t i j).trace.re ≤ _
  nlinarith [norm_nonneg (physicalDensityCommutator n h t i j),
    norm_nonneg (oneParticlePropagator n h t i j)]

/-- The improved constant 16 for the same actual dynamics and every density matrix. -/
theorem quadratic_density_all_targets_bound_sixteen (n : ℕ)
    (h : Matrix (Fin n) (Fin n) ℂ) (hh : h.IsHermitian) (ρ : Op n)
    (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) (t : ℝ) (i : Fin n) :
    ∑ j, densityResponse n h ρ t i j ≤ 16 := by
  calc
    _ ≤ ∑ j, 16 * ‖oneParticlePropagator n h t i j‖ ^ 2 := by
      apply Finset.sum_le_sum
      intro j _
      exact densityResponse_le_sixteen_transition_probability n h hh ρ hρ htrace t i j
    _ = 16 := by rw [← Finset.mul_sum, propagator_row_normalized n h t hh i, mul_one]

theorem quadratic_density_average_bound_sixteen (n : ℕ)
    (h : Matrix (Fin n) (Fin n) ℂ) (hh : h.IsHermitian) (ρ : Op n)
    (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) (t : ℝ) (i : Fin n) :
    (∑ j, densityResponse n h ρ t i j) / (n : ℝ) ≤ 16 / (n : ℝ) :=
  div_le_div_of_nonneg_right
    (quadratic_density_all_targets_bound_sixteen n h hh ρ hρ htrace t i) (Nat.cast_nonneg n)

end
end PC3084.CollectiveDensity
