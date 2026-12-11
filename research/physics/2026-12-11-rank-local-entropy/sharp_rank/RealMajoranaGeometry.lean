import OrthogonalSource

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.SharpRank
noncomputable section
open PC3084.SpinTransfer PC3084.MajoranaCompletion PC3084.CollectiveDensity

abbrev Coord (n : ℕ) := Fin n × Fin 2
abbrev Vec (n : ℕ) := Coord n → ℝ

def dot {n : ℕ} (x y : Vec n) : ℝ := ∑ a, x a * y a

def gamma (n : ℕ) (x : Vec n) : Op n :=
  majoranaField n (encodeCoordinates n x)

lemma dot_comm {n : ℕ} (x y : Vec n) : dot x y = dot y x := by
  simp [dot, mul_comm]
lemma dot_add_left {n : ℕ} (x y z : Vec n) : dot (x + y) z = dot x z + dot y z := by
  simp [dot, add_mul, Finset.sum_add_distrib]
lemma dot_add_right {n : ℕ} (x y z : Vec n) : dot x (y + z) = dot x y + dot x z := by
  simp [dot, mul_add, Finset.sum_add_distrib]
lemma dot_sub_left {n : ℕ} (x y z : Vec n) : dot (x - y) z = dot x z - dot y z := by
  simp [dot, sub_mul, Finset.sum_sub_distrib]
lemma dot_sub_right {n : ℕ} (x y z : Vec n) : dot x (y - z) = dot x y - dot x z := by
  simp [dot, mul_sub, Finset.sum_sub_distrib]
lemma dot_smul_left {n : ℕ} (c : ℝ) (x y : Vec n) : dot (c • x) y = c * dot x y := by
  simp [dot, mul_assoc, Finset.mul_sum]
lemma dot_smul_right {n : ℕ} (c : ℝ) (x y : Vec n) : dot x (c • y) = c * dot x y := by
  rw [dot_comm, dot_smul_left, dot_comm y x]
lemma dot_self_nonneg {n : ℕ} (x : Vec n) : 0 ≤ dot x x := by
  exact Finset.sum_nonneg fun a _ ↦ mul_self_nonneg _
lemma dot_self_eq_sum_sq {n : ℕ} (x : Vec n) : dot x x = ∑ a, x a ^ 2 := by
  simp [dot, sq]
lemma dot_sum_left {n k : ℕ} (x : Fin k → Vec n) (y : Vec n) :
    dot (∑ r, x r) y = ∑ r, dot (x r) y := by
  simp only [dot, Finset.sum_apply, Finset.sum_mul]
  rw [Finset.sum_comm]
lemma dot_sum_right {n k : ℕ} (x : Vec n) (y : Fin k → Vec n) :
    dot x (∑ r, y r) = ∑ r, dot x (y r) := by
  simp only [dot, Finset.sum_apply, Finset.mul_sum]
  rw [Finset.sum_comm]

lemma encode_add (n : ℕ) (x y : Vec n) :
    encodeCoordinates n (x + y) = encodeCoordinates n x + encodeCoordinates n y := by
  funext j
  simp [encodeCoordinates]
  ring
lemma encode_smul (n : ℕ) (c : ℝ) (x : Vec n) :
    encodeCoordinates n (c • x) = (c : ℂ) • encodeCoordinates n x := by
  funext j
  simp [encodeCoordinates]
  ring
lemma linearAnnihilator_add (n : ℕ) (u v : Fin n → ℂ) :
    linearAnnihilator n (u + v) = linearAnnihilator n u + linearAnnihilator n v := by
  simp [linearAnnihilator, add_smul, Finset.sum_add_distrib]
lemma linearAnnihilator_smul (n : ℕ) (c : ℂ) (u : Fin n → ℂ) :
    linearAnnihilator n (c • u) = c • linearAnnihilator n u := by
  simp [linearAnnihilator, smul_smul, Finset.smul_sum]
lemma gamma_add (n : ℕ) (x y : Vec n) : gamma n (x + y) = gamma n x + gamma n y := by
  simp only [gamma, encode_add, majoranaField, linearAnnihilator_add, Matrix.conjTranspose_add]
  abel
lemma gamma_smul (n : ℕ) (c : ℝ) (x : Vec n) :
    gamma n (c • x) = (c : ℂ) • gamma n x := by
  unfold gamma
  rw [encode_smul]
  unfold majoranaField
  rw [linearAnnihilator_smul, Matrix.conjTranspose_smul]
  simp [smul_add]
lemma gamma_zero (n : ℕ) : gamma n 0 = 0 := by
  simpa using gamma_smul n 0 (0 : Vec n)
lemma gamma_neg (n : ℕ) (x : Vec n) : gamma n (-x) = -gamma n x := by
  simpa using gamma_smul n (-1) x
lemma gamma_sub (n : ℕ) (x y : Vec n) : gamma n (x - y) = gamma n x - gamma n y := by
  rw [sub_eq_add_neg, gamma_add, gamma_neg, sub_eq_add_neg]
lemma gamma_sum (n k : ℕ) (x : Fin k → Vec n) :
    gamma n (∑ r, x r) = ∑ r, gamma n (x r) := by
  have h (s : Finset (Fin k)) : gamma n (∑ r ∈ s, x r) = ∑ r ∈ s, gamma n (x r) := by
    induction s using Finset.induction_on with
    | empty => simp [gamma_zero]
    | @insert a s ha ih => simp [ha, gamma_add, ih]
  simpa using h Finset.univ
lemma gamma_isHermitian (n : ℕ) (x : Vec n) : (gamma n x).IsHermitian :=
  majoranaField_isHermitian n _
lemma gamma_car (n : ℕ) (x y : Vec n) :
    gamma n x * gamma n y + gamma n y * gamma n x =
      ((2 * dot x y : ℝ) : ℂ) • 1 := by
  simpa only [gamma, dot, encodeCoordinates_realPairing] using
    majoranaField_car n (encodeCoordinates n x) (encodeCoordinates n y)
lemma gamma_sq (n : ℕ) (x : Vec n) :
    gamma n x * gamma n x = (dot x x : ℂ) • 1 := by
  have h := gamma_car n x x
  have ht : (2 : ℂ) • (gamma n x * gamma n x) = (2 : ℂ) • ((dot x x : ℂ) • 1) := by
    rw [two_smul]
    simpa only [Complex.ofReal_mul, Complex.ofReal_ofNat, smul_smul] using h
  exact (smul_right_injective (M := Op n) (by norm_num : (2 : ℂ) ≠ 0)) ht
lemma gamma_norm_sq (n : ℕ) (x : Vec n) : ‖gamma n x‖ ^ 2 = dot x x := by
  have hs : (gamma n x)ᴴ * gamma n x = (dot x x : ℂ) • 1 := by
    rw [(gamma_isHermitian n x).eq, gamma_sq]
  have hn := congrArg norm hs
  rw [Matrix.l2_opNorm_conjTranspose_mul_self, norm_smul, norm_one,
    mul_one, Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (dot_self_nonneg x)] at hn
  simpa [sq] using hn
lemma gamma_norm_one (n : ℕ) (x : Vec n) (hx : dot x x = 1) : ‖gamma n x‖ = 1 := by
  have h := gamma_norm_sq n x
  rw [hx] at h
  nlinarith [norm_nonneg (gamma n x)]
lemma gamma_sq_one (n : ℕ) (x : Vec n) (hx : dot x x = 1) : gamma n x * gamma n x = 1 := by
  simp [gamma_sq, hx]
lemma gamma_anticommute (n : ℕ) (x y : Vec n) (hxy : dot x y = 0) :
    gamma n x * gamma n y = -(gamma n y * gamma n x) := by
  have h := gamma_car n x y
  simp only [hxy, mul_zero, Complex.ofReal_zero, zero_smul] at h
  exact eq_neg_of_add_eq_zero_left h

/-- The orthogonal projection determined by the explicitly supplied real orthonormal family. -/
def proj {n k : ℕ} (u : Fin k → Vec n) (x : Vec n) : Vec n :=
  ∑ r, dot (u r) x • u r

def Orthonormal {n k : ℕ} (u : Fin k → Vec n) : Prop :=
  ∀ r s, dot (u r) (u s) = if r = s then 1 else 0

lemma orthonormal_self {n k : ℕ} (u : Fin k → Vec n) (hu : Orthonormal u) (r : Fin k) :
    dot (u r) (u r) = 1 := by simpa using hu r r
lemma dot_proj_right {n k : ℕ} (u : Fin k → Vec n) (x y : Vec n) :
    dot x (proj u y) = ∑ r, dot (u r) y * dot x (u r) := by
  simp [proj, dot_sum_right, dot_smul_right]
lemma dot_proj_left {n k : ℕ} (u : Fin k → Vec n) (x y : Vec n) :
    dot (proj u x) y = ∑ r, dot (u r) x * dot (u r) y := by
  simp [proj, dot_sum_left, dot_smul_left]
lemma proj_selfAdjoint {n k : ℕ} (u : Fin k → Vec n) (x y : Vec n) :
    dot (proj u x) y = dot x (proj u y) := by
  simp only [dot_proj_left, dot_proj_right]
  apply Finset.sum_congr rfl
  intro r _
  rw [dot_comm x (u r), mul_comm]
lemma dot_family_proj {n k : ℕ} (u : Fin k → Vec n) (hu : Orthonormal u)
    (r : Fin k) (x : Vec n) : dot (u r) (proj u x) = dot (u r) x := by
  rw [dot_proj_right]
  unfold Orthonormal at hu
  simp [hu]
lemma proj_idempotent {n k : ℕ} (u : Fin k → Vec n) (hu : Orthonormal u)
    (x : Vec n) : proj u (proj u x) = proj u x := by
  change (∑ r, dot (u r) (proj u x) • u r) = ∑ r, dot (u r) x • u r
  simp only [dot_family_proj u hu]
lemma proj_add {n k : ℕ} (u : Fin k → Vec n) (x y : Vec n) :
    proj u (x + y) = proj u x + proj u y := by
  simp [proj, dot_add_right, add_smul, Finset.sum_add_distrib]
lemma proj_smul {n k : ℕ} (u : Fin k → Vec n) (c : ℝ) (x : Vec n) :
    proj u (c • x) = c • proj u x := by
  simp [proj, dot_smul_right, smul_smul, Finset.smul_sum]
lemma proj_cross_orthogonal {n k : ℕ} (u : Fin k → Vec n) (hu : Orthonormal u)
    (x y : Vec n) : dot (proj u x) (y - proj u y) = 0 := by
  rw [dot_sub_right, proj_selfAdjoint u x (proj u y), proj_idempotent u hu,
    ← proj_selfAdjoint]
  ring
lemma proj_pythagoras {n k : ℕ} (u : Fin k → Vec n) (hu : Orthonormal u)
    (x : Vec n) : dot (proj u x) (proj u x) + dot (x - proj u x) (x - proj u x) = dot x x := by
  have h := proj_cross_orthogonal u hu x x
  simp only [dot_sub_right] at h
  rw [dot_sub_left, dot_sub_right, dot_sub_right, dot_comm x (proj u x)]
  linarith
lemma proj_norm_sq {n k : ℕ} (u : Fin k → Vec n) (hu : Orthonormal u) (x : Vec n) :
    dot (proj u x) (proj u x) = ∑ r, dot (u r) x ^ 2 := by
  rw [dot_proj_left]
  simp [dot_family_proj u hu, sq]

lemma dot_basis_right (n : ℕ) (x : Vec n) (a : Coord n) :
    dot x (coordinateBasis n a) = x a := by
  simp [dot, coordinateBasis]
lemma dot_basis_self (n : ℕ) (a : Coord n) :
    dot (coordinateBasis n a) (coordinateBasis n a) = 1 := by
  simp [dot_basis_right, coordinateBasis]

end
end PC3084.SharpRank
