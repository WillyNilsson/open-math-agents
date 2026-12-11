import OrthogonalSource
import Mathlib.Tactic.FunProp

/-! Actual constant even-quadratic Majorana Hamiltonians and their matrix
exponentials. Time-dependent Hamiltonian ODEs are outside this module. -/

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.MajoranaCompletion
noncomputable section
open PC3084.SpinTransfer PC3084.SpinDynamics
open PC3084.CollectiveDensity

def basisMajorana (n : ℕ) (a : MajoranaCoordinates n) : Op n :=
  majoranaField n (encodeCoordinates n (coordinateBasis n a))

lemma coordinateBasis_realPairing (n : ℕ) (a b : MajoranaCoordinates n) :
    realPairing n (encodeCoordinates n (coordinateBasis n a))
      (encodeCoordinates n (coordinateBasis n b)) = if a = b then 1 else 0 := by
  rw [encodeCoordinates_realPairing, Finset.sum_eq_single a]
  · simp [coordinateBasis]
  · intro c _ hca
    simp [coordinateBasis, hca]
  · simp

lemma basisMajorana_isHermitian (n : ℕ) (a : MajoranaCoordinates n) :
    (basisMajorana n a).IsHermitian := majoranaField_isHermitian n _

lemma basisMajorana_car (n : ℕ) (a b : MajoranaCoordinates n) :
    basisMajorana n a * basisMajorana n b + basisMajorana n b * basisMajorana n a =
      if a = b then (2 : ℂ) • 1 else 0 := by
  rw [basisMajorana, basisMajorana, majoranaField_car, coordinateBasis_realPairing]
  by_cases hab : a = b <;> simp [hab]

lemma basisMajorana_quadratic_comm (n : ℕ) (a b c : MajoranaCoordinates n) :
    comm (basisMajorana n a * basisMajorana n b) (basisMajorana n c) =
      (if b = c then (2 : ℂ) • basisMajorana n a else 0) -
      (if a = c then (2 : ℂ) • basisMajorana n b else 0) := by
  calc
    _ = basisMajorana n a * (basisMajorana n b * basisMajorana n c +
          basisMajorana n c * basisMajorana n b) -
        (basisMajorana n a * basisMajorana n c + basisMajorana n c * basisMajorana n a) *
          basisMajorana n b := by unfold PC3084.SpinTransfer.comm; noncomm_ring
    _ = _ := by
      rw [basisMajorana_car, basisMajorana_car]
      by_cases hbc : b = c <;> by_cases hac : a = c <;> simp [hbc, hac]

def majoranaHamiltonian (n : ℕ)
    (M : Matrix (MajoranaCoordinates n) (MajoranaCoordinates n) ℝ) : Op n :=
  ∑ a, ∑ b, ((Complex.I / 4) * (M a b : ℂ)) • (basisMajorana n a * basisMajorana n b)

lemma skew_entry (n : ℕ)
    (M : Matrix (MajoranaCoordinates n) (MajoranaCoordinates n) ℝ)
    (hM : Mᵀ = -M) (a b : MajoranaCoordinates n) : M b a = -M a b :=
  congrArg (fun A : Matrix (MajoranaCoordinates n) (MajoranaCoordinates n) ℝ ↦ A a b) hM

theorem majoranaHamiltonian_isHermitian (n : ℕ)
    (M : Matrix (MajoranaCoordinates n) (MajoranaCoordinates n) ℝ)
    (hM : Mᵀ = -M) : (majoranaHamiltonian n M).IsHermitian := by
  change (majoranaHamiltonian n M)ᴴ = majoranaHamiltonian n M
  simp only [majoranaHamiltonian, Matrix.conjTranspose_sum, Matrix.conjTranspose_smul,
    Matrix.conjTranspose_mul, (basisMajorana_isHermitian n _).eq]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro a _
  apply Finset.sum_congr rfl
  intro b _
  rw [skew_entry n M hM a b]
  congr 1
  simp
  ring

/-- The true Heisenberg generator closes on the concrete Majorana matrices. -/
theorem majoranaHamiltonian_commutator (n : ℕ)
    (M : Matrix (MajoranaCoordinates n) (MajoranaCoordinates n) ℝ)
    (hM : Mᵀ = -M) (c : MajoranaCoordinates n) :
    comm (majoranaHamiltonian n M) (basisMajorana n c) =
      -(∑ b, (Complex.I * (M c b : ℂ)) • basisMajorana n b) := by
  calc
    _ = ∑ a, ∑ b, ((Complex.I / 4) * (M a b : ℂ)) •
        ((if b = c then (2 : ℂ) • basisMajorana n a else 0) -
          (if a = c then (2 : ℂ) • basisMajorana n b else 0)) := by
      simp only [majoranaHamiltonian, comm_sum_left, comm_smul_left,
        basisMajorana_quadratic_comm]
    _ = (∑ a, ((Complex.I / 4) * (M a c : ℂ)) • ((2 : ℂ) • basisMajorana n a)) -
        (∑ b, ((Complex.I / 4) * (M c b : ℂ)) • ((2 : ℂ) • basisMajorana n b)) := by
      simp only [smul_sub, Finset.sum_sub_distrib]
      congr 1
      · apply Finset.sum_congr rfl
        intro a _
        simp [smul_ite]
      · rw [Finset.sum_comm]
        apply Finset.sum_congr rfl
        intro b _
        simp [smul_ite]
    _ = _ := by
      rw [← Finset.sum_sub_distrib, ← Finset.sum_neg_distrib]
      apply Finset.sum_congr rfl
      intro b _
      simp only [smul_smul, ← sub_smul, ← neg_smul]
      congr 1
      rw [skew_entry n M hM c b]
      push_cast
      ring

section Complexification
variable {σ : Type*} [Fintype σ] [DecidableEq σ]

def complexifyMatrix : Matrix σ σ ℝ →+* Matrix σ σ ℂ where
  toFun A := fun i j ↦ (A i j : ℂ)
  map_one' := by
    ext i j
    change ((if i = j then 1 else 0 : ℝ) : ℂ) = if i = j then 1 else 0
    split_ifs <;> rfl
  map_zero' := by ext i j; rfl
  map_add' A B := by
    ext i j
    change ((A i j + B i j : ℝ) : ℂ) = (A i j : ℂ) + (B i j : ℂ)
    simp
  map_mul' A B := by
    ext i j
    change ((∑ k, A i k * B k j : ℝ) : ℂ) = ∑ k, (A i k : ℂ) * (B k j : ℂ)
    simp

lemma complexifyMatrix_continuous : Continuous (complexifyMatrix (σ := σ)) := by
  change Continuous (fun A : Matrix σ σ ℝ ↦ fun (i j : σ) ↦ (A i j : ℂ))
  fun_prop

open scoped Matrix.Norms.Operator in
theorem exp_complexifyMatrix (A : Matrix σ σ ℝ) :
    NormedSpace.exp (complexifyMatrix A) = complexifyMatrix (NormedSpace.exp A) :=
  (NormedSpace.map_exp complexifyMatrix complexifyMatrix_continuous A).symm

end Complexification

def realMajoranaPropagator (n : ℕ)
    (M : Matrix (MajoranaCoordinates n) (MajoranaCoordinates n) ℝ) (t : ℝ) :
    Matrix (MajoranaCoordinates n) (MajoranaCoordinates n) ℝ :=
  NormedSpace.exp (t • M)

theorem realMajoranaPropagator_orthogonal (n : ℕ)
    (M : Matrix (MajoranaCoordinates n) (MajoranaCoordinates n) ℝ)
    (hM : Mᵀ = -M) (t : ℝ) :
    realMajoranaPropagator n M t * (realMajoranaPropagator n M t)ᵀ = 1 := by
  unfold realMajoranaPropagator
  rw [← Matrix.exp_transpose, Matrix.transpose_smul, hM, smul_neg]
  rw [← Matrix.exp_add_of_commute _ _ (Commute.refl (t • M)).neg_right,
    add_neg_cancel, NormedSpace.exp_zero]

lemma basisMajorana_zero (n : ℕ) (j : Fin n) :
    basisMajorana n (j, 0) = annihilator n j + (annihilator n j)ᴴ := by
  simp [basisMajorana, encode_basis_zero, majoranaField, linearAnnihilator_basis]

lemma basisMajorana_one (n : ℕ) (j : Fin n) :
    basisMajorana n (j, 1) = (-Complex.I) • (annihilator n j - (annihilator n j)ᴴ) := by
  simp [basisMajorana, encode_basis_one, majoranaField, linearAnnihilator_basis, smul_sub]

theorem field_coordinates_expansion (n : ℕ) (r : MajoranaCoordinates n → ℝ) :
    (∑ a, (r a : ℂ) • basisMajorana n a) = majoranaField n (encodeCoordinates n r) := by
  simp only [Fintype.sum_prod_type, Fin.sum_univ_two, basisMajorana_zero, basisMajorana_one]
  rw [majoranaField, linearAnnihilator_star]
  unfold linearAnnihilator
  rw [← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro j _
  simp only [creator, encodeCoordinates, smul_add, smul_sub, smul_smul]
  simp [sub_smul, add_smul, mul_smul]
  abel

/-- Actual exponential Heisenberg evolution of every Majorana coordinate,
with a proved real orthogonal matrix exponential. -/
theorem basisMajorana_timeEvolution (n : ℕ)
    (M : Matrix (MajoranaCoordinates n) (MajoranaCoordinates n) ℝ)
    (hM : Mᵀ = -M) (t : ℝ) (a : MajoranaCoordinates n) :
    timeEvolution (majoranaHamiltonian n M) (basisMajorana n a) t =
      majoranaField n (encodeCoordinates n (realMajoranaPropagator n M t a)) := by
  let G : Matrix (MajoranaCoordinates n) (MajoranaCoordinates n) ℂ :=
    fun b c ↦ Complex.I * (M b c : ℂ)
  have hc (b : MajoranaCoordinates n) :
      majoranaHamiltonian n M * basisMajorana n b - basisMajorana n b * majoranaHamiltonian n M =
        -(∑ c, G b c • basisMajorana n c) := majoranaHamiltonian_commutator n M hM b
  have he := heisenberg_of_closed_commutator (majoranaHamiltonian n M) G
    (basisMajorana n) hc ((t : ℂ) * Complex.I) a
  have harg : (-((t : ℂ) * Complex.I)) • G = complexifyMatrix (t • M) := by
    ext b c
    change (-((t : ℂ) * Complex.I)) * (Complex.I * (M b c : ℂ)) = ((t * M b c : ℝ) : ℂ)
    push_cast
    calc
      _ = -((t : ℂ) * (Complex.I * Complex.I) * (M b c : ℂ)) := by ring
      _ = _ := by rw [Complex.I_mul_I]; ring
  rw [harg, exp_complexifyMatrix] at he
  change timeEvolution (majoranaHamiltonian n M) (basisMajorana n a) t = _ at he
  rw [he]
  exact field_coordinates_expansion n (realMajoranaPropagator n M t a)

theorem static_density_evolution (n : ℕ)
    (M : Matrix (MajoranaCoordinates n) (MajoranaCoordinates n) ℝ)
    (hM : Mᵀ = -M) (t : ℝ) (i : Fin n) :
    timeEvolution (majoranaHamiltonian n M) (onSite n i pauliZ) t =
      rotatedSource n (realMajoranaPropagator n M t) (i, 0) (i, 1) := by
  rw [← coordinate_pair_is_onSite_Z]
  change timeEvolution (majoranaHamiltonian n M)
      (Complex.I • (basisMajorana n (i, 0) * basisMajorana n (i, 1))) t = _
  rw [timeEvolution_smul, timeEvolution_mul, basisMajorana_timeEvolution n M hM,
    basisMajorana_timeEvolution n M hM]
  rfl

/-- Constant general even-quadratic Hamiltonians, including pairing: the actual
matrix-exponential density response obeys the all-state collective bound 16. -/
theorem static_quadratic_all_state_bound (n : ℕ)
    (M : Matrix (MajoranaCoordinates n) (MajoranaCoordinates n) ℝ)
    (hM : Mᵀ = -M) (t : ℝ) (i : Fin n)
    (ρ : Op n) (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) :
    ∑ j, sourceDensityResponse n
      (timeEvolution (majoranaHamiltonian n M) (onSite n i pauliZ) t) ρ j ≤ 16 := by
  rw [static_density_evolution n M hM]
  exact (orthogonal_source_all_state_bound n (realMajoranaPropagator n M t)
    (realMajoranaPropagator_orthogonal n M hM t) (i, 0) (i, 1)
    (by simp) ρ hρ htrace).2.2

theorem static_quadratic_average_bound (n : ℕ)
    (M : Matrix (MajoranaCoordinates n) (MajoranaCoordinates n) ℝ)
    (hM : Mᵀ = -M) (t : ℝ) (i : Fin n)
    (ρ : Op n) (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) :
    (∑ j, sourceDensityResponse n
      (timeEvolution (majoranaHamiltonian n M) (onSite n i pauliZ) t) ρ j) / (n : ℝ) ≤
      16 / (n : ℝ) :=
  div_le_div_of_nonneg_right
    (static_quadratic_all_state_bound n M hM t i ρ hρ htrace) (Nat.cast_nonneg n)

end
end PC3084.MajoranaCompletion
