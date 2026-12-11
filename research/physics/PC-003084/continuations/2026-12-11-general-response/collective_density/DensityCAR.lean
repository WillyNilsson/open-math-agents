import SpinDynamics
import SpinNorms
import Mathlib.Analysis.Matrix.Order
import Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Order
import Mathlib.Tactic.NoncommRing

/-! Concrete CAR bounds for the family of local fermion-density probes.
All matrices act on the recursively constructed finite qubit Fock space. -/

open Matrix Kronecker
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.CollectiveDensity
noncomputable section
open PC3084.SpinTransfer PC3084.SpinNorms

def linearAnnihilator (n : ℕ) (u : Fin n → ℂ) : Op n :=
  ∑ j, u j • annihilator n j

def densityOf {α : Type*} [Fintype α] [DecidableEq α]
    (A : Matrix α α ℂ) : Matrix α α ℂ :=
  (2 : ℂ) • (Aᴴ * A) - 1

def densityCommutator {α : Type*} [Fintype α] [DecidableEq α]
    (A C : Matrix α α ℂ) : Matrix α α ℂ :=
  densityOf A * densityOf C - densityOf C * densityOf A

lemma linearAnnihilator_anti (n : ℕ) (u : Fin n → ℂ) (j : Fin n) :
    linearAnnihilator n u * annihilator n j +
      annihilator n j * linearAnnihilator n u = 0 := by
  simp only [linearAnnihilator, Finset.sum_mul, Finset.mul_sum,
    smul_mul_assoc, mul_smul_comm, ← Finset.sum_add_distrib, ← smul_add,
    annihilator_car, smul_zero, Finset.sum_const_zero]

lemma linearAnnihilator_mixed (n : ℕ) (u : Fin n → ℂ) (j : Fin n) :
    linearAnnihilator n u * creator n j +
      creator n j * linearAnnihilator n u = u j • 1 := by
  simp only [linearAnnihilator, Finset.sum_mul, Finset.mul_sum,
    smul_mul_assoc, mul_smul_comm, ← Finset.sum_add_distrib, ← smul_add,
    mixed_car]
  simp

lemma linearAnnihilator_star (n : ℕ) (u : Fin n → ℂ) :
    (linearAnnihilator n u)ᴴ = ∑ j, star (u j) • creator n j := by
  simp [linearAnnihilator, creator, Matrix.conjTranspose_sum]

theorem linearAnnihilator_car (n : ℕ) (u : Fin n → ℂ) :
    linearAnnihilator n u * (linearAnnihilator n u)ᴴ +
      (linearAnnihilator n u)ᴴ * linearAnnihilator n u =
      ((∑ j, ‖u j‖ ^ 2 : ℝ) : ℂ) • 1 := by
  rw [linearAnnihilator_star]
  simp only [Finset.mul_sum, Finset.sum_mul, mul_smul_comm, smul_mul_assoc,
    ← Finset.sum_add_distrib, ← smul_add, linearAnnihilator_mixed, smul_smul]
  simp only [Complex.star_def, ← Complex.normSq_eq_conj_mul_self,
    Complex.normSq_eq_norm_sq, ← Finset.sum_smul, ← Complex.ofReal_sum]

theorem car_contraction {α : Type*} [Fintype α] [DecidableEq α] [Nonempty α]
    (A : Matrix α α ℂ) (hcar : A * Aᴴ + Aᴴ * A = 1) : ‖A‖ ≤ 1 := by
  have hle : Aᴴ * A ≤ 1 := by
    change (1 - Aᴴ * A).PosSemidef
    rw [← hcar, add_sub_cancel_right]
    simpa only [Matrix.conjTranspose_conjTranspose] using
      Matrix.posSemidef_conjTranspose_mul_self Aᴴ
  have hnorm := CStarAlgebra.norm_le_norm_of_le_of_nonneg hle
    (Matrix.posSemidef_conjTranspose_mul_self A).nonneg
  rw [norm_one, Matrix.l2_opNorm_conjTranspose_mul_self] at hnorm
  nlinarith [norm_nonneg A]

theorem linearAnnihilator_norm_le (n : ℕ) (u : Fin n → ℂ)
    (hu : ∑ j, ‖u j‖ ^ 2 = 1) : ‖linearAnnihilator n u‖ ≤ 1 := by
  apply car_contraction
  rw [linearAnnihilator_car, hu, Complex.ofReal_one, one_smul]

theorem annihilator_norm_le (n : ℕ) (j : Fin n) : ‖annihilator n j‖ ≤ 1 := by
  apply car_contraction
  simpa only [creator, ite_true] using mixed_car n j j

section TwoModes
variable {α : Type*} [Fintype α] [DecidableEq α]

lemma occupation_comm_annihilator (A C : Matrix α α ℂ) (z : ℂ)
    (hanti : A * C + C * A = 0) (hmixed : A * Cᴴ + Cᴴ * A = z • 1) :
    (Aᴴ * A) * C - C * (Aᴴ * A) = -(star z • A) := by
  have hstar : C * Aᴴ + Aᴴ * C = star z • 1 := by
    simpa only [Matrix.conjTranspose_add, Matrix.conjTranspose_mul,
      Matrix.conjTranspose_conjTranspose, Matrix.conjTranspose_smul,
      Matrix.conjTranspose_one] using congrArg Matrix.conjTranspose hmixed
  calc
    _ = Aᴴ * (A * C + C * A) - (C * Aᴴ + Aᴴ * C) * A := by noncomm_ring
    _ = -(star z • A) := by rw [hanti, hstar]; simp

lemma occupation_comm_creator (A C : Matrix α α ℂ) (z : ℂ)
    (hanti : A * C + C * A = 0) (hmixed : A * Cᴴ + Cᴴ * A = z • 1) :
    (Aᴴ * A) * Cᴴ - Cᴴ * (Aᴴ * A) = z • Aᴴ := by
  have h := congrArg Matrix.conjTranspose
    (occupation_comm_annihilator A C z hanti hmixed)
  simp only [Matrix.conjTranspose_sub, Matrix.conjTranspose_mul,
    Matrix.conjTranspose_conjTranspose, Matrix.conjTranspose_neg,
    Matrix.conjTranspose_smul, star_star] at h
  calc
    _ = -(Cᴴ * (Aᴴ * A) - (Aᴴ * A) * Cᴴ) := by noncomm_ring
    _ = z • Aᴴ := by rw [h, neg_neg]

theorem occupation_commutator_identity (A C : Matrix α α ℂ) (z : ℂ)
    (hanti : A * C + C * A = 0) (hmixed : A * Cᴴ + Cᴴ * A = z • 1) :
    (Aᴴ * A) * (Cᴴ * C) - (Cᴴ * C) * (Aᴴ * A) =
      z • (Aᴴ * C) - star z • (Cᴴ * A) := by
  calc
    _ = ((Aᴴ * A) * Cᴴ - Cᴴ * (Aᴴ * A)) * C +
        Cᴴ * ((Aᴴ * A) * C - C * (Aᴴ * A)) := by noncomm_ring
    _ = _ := by
      rw [occupation_comm_creator A C z hanti hmixed,
        occupation_comm_annihilator A C z hanti hmixed]
      simp [sub_eq_add_neg]

theorem densityCommutator_identity (A C : Matrix α α ℂ) (z : ℂ)
    (hanti : A * C + C * A = 0) (hmixed : A * Cᴴ + Cᴴ * A = z • 1) :
    densityCommutator A C =
      (4 : ℂ) • (z • (Aᴴ * C) - star z • (Cᴴ * A)) := by
  have hscale : densityCommutator A C =
      (4 : ℂ) • ((Aᴴ * A) * (Cᴴ * C) - (Cᴴ * C) * (Aᴴ * A)) := by
    unfold densityCommutator densityOf
    rw [show (4 : ℂ) = 2 + 2 by norm_num]
    simp only [add_smul, two_smul]
    noncomm_ring
  rw [hscale, occupation_commutator_identity A C z hanti hmixed]

theorem densityCommutator_norm_le (A C : Matrix α α ℂ) (z : ℂ)
    (hanti : A * C + C * A = 0) (hmixed : A * Cᴴ + Cᴴ * A = z • 1)
    (hA : ‖A‖ ≤ 1) (hC : ‖C‖ ≤ 1) :
    ‖densityCommutator A C‖ ≤ 8 * ‖z‖ := by
  rw [densityCommutator_identity A C z hanti hmixed, norm_smul]
  have hAC : ‖Aᴴ * C‖ ≤ 1 := by
    calc
      _ ≤ ‖Aᴴ‖ * ‖C‖ := norm_mul_le _ _
      _ ≤ 1 * 1 := mul_le_mul (by rwa [Matrix.l2_opNorm_conjTranspose]) hC
        (norm_nonneg _) zero_le_one
      _ = 1 := by norm_num
  have hCA : ‖Cᴴ * A‖ ≤ 1 := by
    calc
      _ ≤ ‖Cᴴ‖ * ‖A‖ := norm_mul_le _ _
      _ ≤ 1 * 1 := mul_le_mul (by rwa [Matrix.l2_opNorm_conjTranspose]) hA
        (norm_nonneg _) zero_le_one
      _ = 1 := by norm_num
  calc
    _ ≤ ‖(4 : ℂ)‖ * (‖z • (Aᴴ * C)‖ + ‖star z • (Cᴴ * A)‖) :=
      mul_le_mul_of_nonneg_left (norm_sub_le _ _) (norm_nonneg _)
    _ = 4 * (‖z‖ * ‖Aᴴ * C‖ + ‖z‖ * ‖Cᴴ * A‖) := by
      simp only [norm_smul, norm_star]; norm_num
    _ ≤ 4 * (‖z‖ * 1 + ‖z‖ * 1) := by gcongr
    _ = 8 * ‖z‖ := by ring

end TwoModes

/-- A dimension-independent bound for the actual finite Fock density operators.
The normalization is on a one-particle coefficient row, not on the conclusion. -/
theorem sum_densityCommutator_norm_sq_le (n : ℕ) (u : Fin n → ℂ)
    (hu : ∑ j, ‖u j‖ ^ 2 = 1) :
    ∑ j, ‖densityCommutator (linearAnnihilator n u) (annihilator n j)‖ ^ 2 ≤ 64 := by
  have hnorm (j : Fin n) :
      ‖densityCommutator (linearAnnihilator n u) (annihilator n j)‖ ≤ 8 * ‖u j‖ :=
    densityCommutator_norm_le _ _ _ (linearAnnihilator_anti n u j)
      (linearAnnihilator_mixed n u j)
      (linearAnnihilator_norm_le n u hu) (annihilator_norm_le n j)
  calc
    _ ≤ ∑ j, 64 * ‖u j‖ ^ 2 := by
      apply Finset.sum_le_sum
      intro j _
      nlinarith [hnorm j, norm_nonneg (densityCommutator (linearAnnihilator n u)
        (annihilator n j)), norm_nonneg (u j)]
    _ = 64 := by rw [← Finset.mul_sum, hu, mul_one]

end
end PC3084.CollectiveDensity
