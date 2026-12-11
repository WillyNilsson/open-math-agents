import RankReflection

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.SharpRank
noncomputable section
open PC3084.SpinTransfer PC3084.MajoranaCompletion

lemma gamma_split (n k : ℕ) (u : Fin k → Vec n) (x : Vec n) :
    gamma n x = gamma n (proj u x) + gamma n (x - proj u x) := by
  rw [← gamma_add]
  congr 1
  module
lemma gamma_reflected_split (n k : ℕ) (u : Fin k → Vec n) (x : Vec n) :
    gamma n (x - (2 : ℝ) • proj u x) = gamma n (x - proj u x) - gamma n (proj u x) := by
  rw [← gamma_sub]
  congr 1
  module

/-- The entire change of a bilinear target is exactly its cross-projection part. -/
theorem bilinear_conjugation_difference (n k : ℕ) (u : Fin k → Vec n)
    (hu : Orthonormal u) (x y : Vec n) :
    product n k u * (gamma n x * gamma n y) * (product n k u)ᴴ -
      gamma n x * gamma n y =
      (-2 : ℂ) • (gamma n (proj u x) * gamma n (y - proj u y) -
          gamma n (proj u y) * gamma n (x - proj u x)) := by
  rw [product_conjugates_bilinear n k u hu, gamma_reflected_split, gamma_reflected_split]
  have ha : gamma n (x - proj u x) * gamma n (proj u y) =
      -(gamma n (proj u y) * gamma n (x - proj u x)) := by
    apply gamma_anticommute
    rw [dot_comm]
    exact proj_cross_orthogonal u hu y x
  conv_lhs => rhs; rw [gamma_split n k u x, gamma_split n k u y]
  calc
    _ = (-2 : ℂ) • (gamma n (proj u x) * gamma n (y - proj u y) +
          gamma n (x - proj u x) * gamma n (proj u y)) := by
      rw [neg_smul, two_smul]
      noncomm_ring
    _ = _ := by rw [ha]; module

lemma comm_norm_le_conjugation_difference (n k : ℕ) (u : Fin k → Vec n)
    (hu : Orthonormal u) (B : Op n) :
    ‖comm (product n k u) B‖ ≤ ‖product n k u * B * (product n k u)ᴴ - B‖ := by
  have heq : comm (product n k u) B =
      (product n k u * B * (product n k u)ᴴ - B) * product n k u := by
    rw [sub_mul, mul_assoc (product n k u * B), product_star_mul n k u hu]
    simp [PC3084.SpinTransfer.comm]
  rw [heq]
  calc
    _ ≤ ‖product n k u * B * (product n k u)ᴴ - B‖ * ‖product n k u‖ := norm_mul_le _ _
    _ ≤ ‖product n k u * B * (product n k u)ᴴ - B‖ * 1 :=
      mul_le_mul_of_nonneg_left (product_norm_le n k u hu) (norm_nonneg _)
    _ = _ := mul_one _

theorem bilinear_comm_norm_bound (n k : ℕ) (u : Fin k → Vec n)
    (hu : Orthonormal u) (x y : Vec n) :
    ‖comm (product n k u) (gamma n x * gamma n y)‖ ≤
      2 * (‖gamma n (proj u x)‖ * ‖gamma n (y - proj u y)‖ +
           ‖gamma n (proj u y)‖ * ‖gamma n (x - proj u x)‖) := by
  calc
    _ ≤ ‖product n k u * (gamma n x * gamma n y) * (product n k u)ᴴ -
        gamma n x * gamma n y‖ := comm_norm_le_conjugation_difference n k u hu _
    _ = 2 * ‖gamma n (proj u x) * gamma n (y - proj u y) -
        gamma n (proj u y) * gamma n (x - proj u x)‖ := by
      rw [bilinear_conjugation_difference n k u hu, norm_smul]
      norm_num
    _ ≤ 2 * (‖gamma n (proj u x) * gamma n (y - proj u y)‖ +
        ‖gamma n (proj u y) * gamma n (x - proj u x)‖) := by
      exact mul_le_mul_of_nonneg_left (norm_sub_le _ _) (by norm_num)
    _ ≤ _ := by
      exact mul_le_mul_of_nonneg_left (add_le_add (norm_mul_le _ _) (norm_mul_le _ _)) (by norm_num)

def pairWeight (n k : ℕ) (u : Fin k → Vec n) (j : Fin n) : ℝ :=
  dot (proj u (coordinateBasis n (j, 0))) (proj u (coordinateBasis n (j, 0))) +
  dot (proj u (coordinateBasis n (j, 1))) (proj u (coordinateBasis n (j, 1)))

lemma pairWeight_nonneg (n k : ℕ) (u : Fin k → Vec n) (j : Fin n) :
    0 ≤ pairWeight n k u j := add_nonneg (dot_self_nonneg _) (dot_self_nonneg _)

lemma pairWeight_le_two (n k : ℕ) (u : Fin k → Vec n) (hu : Orthonormal u) (j : Fin n) :
    pairWeight n k u j ≤ 2 := by
  have h0 := proj_pythagoras u hu (coordinateBasis n (j, 0))
  have h1 := proj_pythagoras u hu (coordinateBasis n (j, 1))
  rw [dot_basis_self] at h0 h1
  unfold pairWeight
  nlinarith [dot_self_nonneg (coordinateBasis n (j, 0) - proj u (coordinateBasis n (j, 0))),
    dot_self_nonneg (coordinateBasis n (j, 1) - proj u (coordinateBasis n (j, 1)))]

/-- Pointwise finite-rank improvement for the actual on-site Pauli-Z target. -/
theorem density_comm_sq_le_pairWeight (n k : ℕ) (u : Fin k → Vec n)
    (hu : Orthonormal u) (j : Fin n) :
    ‖comm (product n k u) (onSite n j pauliZ)‖ ^ 2 ≤
      4 * pairWeight n k u j * (2 - pairWeight n k u j) := by
  let x := coordinateBasis n (j, 0)
  let y := coordinateBasis n (j, 1)
  have ht : onSite n j pauliZ = Complex.I • (gamma n x * gamma n y) :=
    (coordinate_pair_is_onSite_Z n j).symm
  have hn := bilinear_comm_norm_bound n k u hu x y
  have hphase : ‖comm (product n k u) (onSite n j pauliZ)‖ =
      ‖comm (product n k u) (gamma n x * gamma n y)‖ := by
    rw [ht]
    have heq (A B : Op n) : comm A (Complex.I • B) = Complex.I • comm A B := by
      simp [PC3084.SpinTransfer.comm, smul_sub]
    rw [heq, norm_smul, Complex.norm_I, one_mul]
  rw [hphase]
  have hsq := (sq_le_sq₀ (norm_nonneg _) (by positivity)).2 hn
  have hc : (‖gamma n (proj u x)‖ * ‖gamma n (y - proj u y)‖ +
      ‖gamma n (proj u y)‖ * ‖gamma n (x - proj u x)‖)^2 ≤
      (‖gamma n (proj u x)‖^2 + ‖gamma n (proj u y)‖^2) *
      (‖gamma n (y - proj u y)‖^2 + ‖gamma n (x - proj u x)‖^2) := by
    nlinarith [sq_nonneg (‖gamma n (proj u x)‖ * ‖gamma n (x - proj u x)‖ -
      ‖gamma n (proj u y)‖ * ‖gamma n (y - proj u y)‖)]
  have hx := proj_pythagoras u hu x
  have hy := proj_pythagoras u hu y
  have hxx : dot x x = 1 := dot_basis_self n _
  have hyy : dot y y = 1 := dot_basis_self n _
  rw [hxx] at hx
  rw [hyy] at hy
  have hp : ‖gamma n (proj u x)‖^2 + ‖gamma n (proj u y)‖^2 = pairWeight n k u j := by
    simp only [gamma_norm_sq]
    rfl
  have hq : ‖gamma n (y - proj u y)‖^2 + ‖gamma n (x - proj u x)‖^2 =
      2 - pairWeight n k u j := by
    simp only [gamma_norm_sq]
    change _ = 2 - (dot (proj u x) (proj u x) + dot (proj u y) (proj u y))
    linarith
  rw [hp, hq] at hc
  nlinarith

lemma pairWeight_sum (n k : ℕ) (u : Fin k → Vec n) (hu : Orthonormal u) :
    ∑ j, pairWeight n k u j = k := by
  simp only [pairWeight, proj_norm_sq u hu, dot_basis_right]
  simp_rw [← Finset.sum_add_distrib]
  rw [Finset.sum_comm]
  have hr (r : Fin k) : ∑ j, (u r (j, 0)^2 + u r (j, 1)^2) = 1 := by
    have h := orthonormal_self u hu r
    simpa only [dot, Fintype.sum_prod_type, Fin.sum_univ_two, sq] using h
  simp only [hr, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, mul_one]

/-- Sharp rank dependence for the sum of operator-norm squares, for an actual
ordered product of any number of orthonormal real Majorana fields. -/
theorem collective_norm_rank_bound (n k : ℕ) (hn : 0 < n) (u : Fin k → Vec n)
    (hu : Orthonormal u) :
    ∑ j, ‖comm (product n k u) (onSite n j pauliZ)‖ ^ 2 ≤
      4 * (k : ℝ) * (2 - (k : ℝ)/(n : ℝ)) := by
  have hs := pairWeight_sum n k u hu
  have hc : (∑ j, pairWeight n k u j)^2 ≤
      (n : ℝ) * ∑ j, (pairWeight n k u j)^2 := by
    simpa using (_root_.sq_sum_le_card_mul_sum_sq
      (s := Finset.univ) (f := fun j : Fin n ↦ pairWeight n k u j))
  rw [hs] at hc
  have hnR : (0 : ℝ) < n := by exact_mod_cast hn
  have hl : (k : ℝ)^2 / (n : ℝ) ≤ ∑ j, (pairWeight n k u j)^2 := by
    exact (div_le_iff₀ hnR).2 (by nlinarith)
  calc
    _ ≤ ∑ j, 4 * pairWeight n k u j * (2 - pairWeight n k u j) := by
      exact Finset.sum_le_sum fun j _ ↦ density_comm_sq_le_pairWeight n k u hu j
    _ = 8 * (k : ℝ) - 4 * ∑ j, (pairWeight n k u j)^2 := by
      calc
        _ = ∑ j, (8 * pairWeight n k u j - 4 * (pairWeight n k u j)^2) := by
          apply Finset.sum_congr rfl
          intro j _
          ring
        _ = _ := by rw [Finset.sum_sub_distrib, ← Finset.mul_sum, ← Finset.mul_sum, hs]
    _ ≤ 4 * (k : ℝ) * (2 - (k : ℝ)/(n : ℝ)) := by
      have heq : 4 * (k : ℝ) * (2 - (k : ℝ) / (n : ℝ)) =
          8 * (k : ℝ) - 4 * ((k : ℝ)^2 / (n : ℝ)) := by ring
      rw [heq]
      linarith

/-- The literal half-density regularization in every state, including singular states. -/
theorem all_state_rank_bound (n k : ℕ) (hn : 0 < n) (u : Fin k → Vec n)
    (hu : Orthonormal u) (ρ : Op n) (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) :
    ∑ j, sourceDensityResponse n (product n k u) ρ j ≤
      4 * (k : ℝ) * (2 - (k : ℝ)/(n : ℝ)) := by
  calc
    _ ≤ ∑ j, ‖comm (product n k u) (onSite n j pauliZ)‖ ^ 2 := by
      apply Finset.sum_le_sum
      intro j _
      exact PC3084.TraceBound.density_regularized_trace_le _ _ hρ (by rw [htrace]; rfl)
    _ ≤ _ := collective_norm_rank_bound n k hn u hu

end
end PC3084.SharpRank
