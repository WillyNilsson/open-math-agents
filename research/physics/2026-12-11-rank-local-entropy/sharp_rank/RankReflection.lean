import RealMajoranaGeometry

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.SharpRank
noncomputable section
open PC3084.SpinTransfer PC3084.MajoranaCompletion

/-- The actual ordered product of the concrete Jordan-Wigner Majorana fields. -/
def product (n k : ℕ) (u : Fin k → Vec n) : Op n :=
  majoranaProduct n k (fun r ↦ encodeCoordinates n (u r))

lemma product_zero (n : ℕ) (u : Fin 0 → Vec n) : product n 0 u = 1 := rfl
lemma product_succ (n k : ℕ) (u : Fin (k+1) → Vec n) :
    product n (k+1) u = gamma n (u 0) * product n k (fun r ↦ u r.succ) := rfl
lemma orthonormal_tail {n k : ℕ} (u : Fin (k+1) → Vec n) (hu : Orthonormal u) :
    Orthonormal (fun r : Fin k ↦ u r.succ) := by
  intro r s
  simpa using hu r.succ s.succ
lemma orthonormal_head_tail {n k : ℕ} (u : Fin (k+1) → Vec n)
    (hu : Orthonormal u) (r : Fin k) : dot (u 0) (u r.succ) = 0 := by
  simpa [Fin.succ_ne_zero, Ne.symm (Fin.succ_ne_zero r)] using hu 0 r.succ
lemma product_norm_le (n k : ℕ) (u : Fin k → Vec n) (hu : Orthonormal u) :
    ‖product n k u‖ ≤ 1 := by
  apply majoranaProduct_norm_le
  intro r
  rw [encodeCoordinates_norm_sum, ← dot_self_eq_sum_sq]
  exact orthonormal_self u hu r
lemma product_mul_star (n k : ℕ) (u : Fin k → Vec n) (hu : Orthonormal u) :
    product n k u * (product n k u)ᴴ = 1 := by
  induction k with
  | zero => simp [product_zero]
  | succ k ih =>
    rw [product_succ, Matrix.conjTranspose_mul, (gamma_isHermitian n (u 0)).eq]
    calc
      _ = gamma n (u 0) * (product n k (fun r ↦ u r.succ) *
          (product n k (fun r ↦ u r.succ))ᴴ) * gamma n (u 0) := by noncomm_ring
      _ = 1 := by
        rw [ih _ (orthonormal_tail u hu), mul_one, gamma_sq_one n (u 0) (orthonormal_self u hu 0)]
lemma product_star_mul (n k : ℕ) (u : Fin k → Vec n) (hu : Orthonormal u) :
    (product n k u)ᴴ * product n k u = 1 := by
  exact mul_eq_one_comm.mp (product_mul_star n k u hu)

lemma gamma_reflection (n : ℕ) (u x : Vec n) (hu : dot u u = 1) :
    gamma n u * gamma n x * gamma n u = gamma n ((2 * dot u x) • u - x) := by
  have h := congrArg (fun M : Op n ↦ M * gamma n u) (gamma_car n u x)
  have heq : gamma n u * gamma n x * gamma n u + gamma n x =
      ((2 * dot u x : ℝ) : ℂ) • gamma n u := by
    simpa only [add_mul, mul_assoc, gamma_sq_one n u hu, mul_one,
      smul_mul_assoc, one_mul] using h
  rw [gamma_sub, gamma_smul]
  exact eq_sub_of_add_eq heq

lemma proj_succ {n k : ℕ} (u : Fin (k+1) → Vec n) (x : Vec n) :
    proj u x = dot (u 0) x • u 0 + proj (fun r : Fin k ↦ u r.succ) x := by
  exact Fin.sum_univ_succ _
lemma dot_head_tail_proj {n k : ℕ} (u : Fin (k+1) → Vec n) (hu : Orthonormal u)
    (x : Vec n) : dot (u 0) (proj (fun r : Fin k ↦ u r.succ) x) = 0 := by
  rw [dot_proj_right]
  simp [orthonormal_head_tail u hu]
lemma reflection_step {n k : ℕ} (u : Fin (k+1) → Vec n) (hu : Orthonormal u)
    (x : Vec n) :
    (2 * dot (u 0) (x - (2 : ℝ) • proj (fun r : Fin k ↦ u r.succ) x)) • u 0 -
      (x - (2 : ℝ) • proj (fun r : Fin k ↦ u r.succ) x) = -(x - (2 : ℝ) • proj u x) := by
  rw [dot_sub_right, dot_smul_right, dot_head_tail_proj u hu, proj_succ]
  module

/-- Exact conjugation by any orthonormal Majorana product. No covariance or
commutator estimate is assumed: the formula follows from the concrete CAR. -/
theorem product_conjugates_field (n k : ℕ) (u : Fin k → Vec n)
    (hu : Orthonormal u) (x : Vec n) :
    product n k u * gamma n x * (product n k u)ᴴ =
      (((-1 : ℝ) ^ k : ℝ) : ℂ) • gamma n (x - (2 : ℝ) • proj u x) := by
  induction k with
  | zero => simp [product_zero, proj]
  | succ k ih =>
    rw [product_succ, Matrix.conjTranspose_mul, (gamma_isHermitian n (u 0)).eq]
    calc
      _ = gamma n (u 0) * (product n k (fun r ↦ u r.succ) * gamma n x *
          (product n k (fun r ↦ u r.succ))ᴴ) * gamma n (u 0) := by noncomm_ring
      _ = (((-1 : ℝ)^k : ℝ) : ℂ) •
          (gamma n (u 0) * gamma n (x - (2 : ℝ) • proj (fun r : Fin k ↦ u r.succ) x) *
          gamma n (u 0)) := by
        rw [ih _ (orthonormal_tail u hu)]
        simp only [mul_smul_comm, smul_mul_assoc]
      _ = (((-1 : ℝ)^k : ℝ) : ℂ) • gamma n (-(x - (2 : ℝ) • proj u x)) := by
        rw [gamma_reflection n _ _ (orthonormal_self u hu 0), reflection_step u hu]
      _ = _ := by
        rw [gamma_neg, pow_succ]
        simp [smul_neg]

lemma product_conjugates_bilinear (n k : ℕ) (u : Fin k → Vec n)
    (hu : Orthonormal u) (x y : Vec n) :
    product n k u * (gamma n x * gamma n y) * (product n k u)ᴴ =
      gamma n (x - (2 : ℝ) • proj u x) * gamma n (y - (2 : ℝ) • proj u y) := by
  have hsplit : product n k u * (gamma n x * gamma n y) * (product n k u)ᴴ =
      (product n k u * gamma n x * (product n k u)ᴴ) *
      (product n k u * gamma n y * (product n k u)ᴴ) := by
    conv_rhs => rw [show (product n k u * gamma n x * (product n k u)ᴴ) *
      (product n k u * gamma n y * (product n k u)ᴴ) =
      product n k u * gamma n x * ((product n k u)ᴴ * product n k u) *
        gamma n y * (product n k u)ᴴ by noncomm_ring]
    rw [product_star_mul n k u hu]
    noncomm_ring
  rw [hsplit, product_conjugates_field n k u hu, product_conjugates_field n k u hu]
  simp only [smul_mul_assoc, mul_smul_comm, smul_smul]
  have hs : (((-1 : ℝ)^k : ℝ) : ℂ) * (((-1 : ℝ)^k : ℝ) : ℂ) = 1 := by
    norm_cast
    rw [← mul_pow]
    norm_num
  rw [hs, one_smul]

end
end PC3084.SharpRank
