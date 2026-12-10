import GibbsParity
import Mathlib.Analysis.Normed.Algebra.MatrixExponential
import Mathlib.LinearAlgebra.Matrix.PosDef
import Mathlib.Analysis.Complex.Order
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum

/-!
# Actual finite-dimensional Gibbs normalization

This module closes the thermal exponential and partition-function bridge.
It uses the exact half-temperature/full-temperature coefficients in the official
PC-003084 correlator. The physical commutator identity remains an explicit input.
-/

open scoped ComplexConjugate ComplexOrder

namespace PC3084.GibbsThermal

noncomputable section

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

def halfGibbs (H : Matrix ι ι ℂ) (T : ℝ) : Matrix ι ι ℂ :=
  NormedSpace.exp ((-(2 * (T : ℂ))⁻¹) • H)

def fullGibbs (H : Matrix ι ι ℂ) (T : ℝ) : Matrix ι ι ℂ :=
  NormedSpace.exp ((-(T : ℂ)⁻¹) • H)

def partition (H : Matrix ι ι ℂ) (T : ℝ) : ℂ := (fullGibbs H T).trace

lemma twice_half_coefficient (T : ℝ) :
    (-(2 * (T : ℂ))⁻¹) + (-(2 * (T : ℂ))⁻¹) = -(T : ℂ)⁻¹ := by
  by_cases hT : T = 0
  · simp [hT]
  · have hTc : (T : ℂ) ≠ 0 := Complex.ofReal_ne_zero.mpr hT
    field_simp
    ring

theorem halfGibbs_mul_self (H : Matrix ι ι ℂ) (T : ℝ) :
    halfGibbs H T * halfGibbs H T = fullGibbs H T := by
  unfold halfGibbs fullGibbs
  rw [← Matrix.exp_add_of_commute _ _ (Commute.refl _), ← add_smul,
    twice_half_coefficient]

theorem commute_halfGibbs {H P : Matrix ι ι ℂ} (hHP : Commute H P) (T : ℝ) :
    Commute (halfGibbs H T) P := by
  exact (hHP.smul_left (-(2 * (T : ℂ))⁻¹)).exp_left

theorem halfGibbs_isHermitian {H : Matrix ι ι ℂ} (hH : H.IsHermitian) (T : ℝ) :
    (halfGibbs H T).IsHermitian := by
  apply Matrix.IsHermitian.exp
  apply hH.smul
  show star (-(2 * (T : ℂ))⁻¹) = -(2 * (T : ℂ))⁻¹
  simp

theorem fullGibbs_posDef {H : Matrix ι ι ℂ} (hH : H.IsHermitian) (T : ℝ) :
    (fullGibbs H T).PosDef := by
  rw [← halfGibbs_mul_self]
  have hK := halfGibbs_isHermitian hH T
  have hunit : IsUnit (halfGibbs H T) := Matrix.isUnit_exp _
  have hinj : Function.Injective (halfGibbs H T).mulVec :=
    Matrix.mulVec_injective_of_isUnit hunit
  have hpos := Matrix.PosDef.conjTranspose_mul_self (halfGibbs H T) hinj
  simpa only [hK.eq] using hpos

theorem partition_pos [Nonempty ι] {H : Matrix ι ι ℂ}
    (hH : H.IsHermitian) (T : ℝ) : 0 < (partition H T).re := by
  exact (Complex.pos_iff.mp (fullGibbs_posDef hH T).trace_pos).1

theorem partition_ne_zero [Nonempty ι] {H : Matrix ι ι ℂ}
    (hH : H.IsHermitian) (T : ℝ) : partition H T ≠ 0 := by
  intro hz
  have hpos := partition_pos hH T
  rw [hz] at hpos
  exact (lt_irrefl 0) hpos

theorem partition_im_eq_zero [Nonempty ι] {H : Matrix ι ι ℂ}
    (hH : H.IsHermitian) (T : ℝ) : (partition H T).im = 0 := by
  exact (Complex.pos_iff.mp (fullGibbs_posDef hH T).trace_pos).2.symm

theorem conserved_unitary_gibbs_correlator [Nonempty ι]
    (H P : Matrix ι ι ℂ) (T : ℝ) (z : ℂ)
    (hH : H.IsHermitian) (hP : P.conjTranspose * P = 1) (hHP : Commute H P) :
    (((halfGibbs H T * (z • P).conjTranspose * halfGibbs H T * (z • P)).trace) /
      partition H T).re = Complex.normSq z := by
  have hKP := (commute_halfGibbs hHP T).eq
  have hZ : (halfGibbs H T * halfGibbs H T).trace ≠ 0 := by
    rw [halfGibbs_mul_self]
    exact partition_ne_zero hH T
  have h := GibbsParity.conserved_unitary_correlator (halfGibbs H T) P z hP hKP hZ
  rw [halfGibbs_mul_self] at h
  exact h

/-- Exact official normalization, with the physical commutator supplied as `D`.
Only its scalar-times-conserved-unitary identity is assumed; positivity of the
partition function and commutation of the Gibbs factors are proved above. -/
theorem normalized_correlator_of_commutator [Nonempty ι]
    (H D P : Matrix ι ι ℂ) (T : ℝ) (z : ℂ)
    (hH : H.IsHermitian) (hP : P.conjTranspose * P = 1)
    (hHP : Commute H P) (hD : D = z • P) :
    (((NormedSpace.exp ((-(2 * (T : ℂ))⁻¹) • H) * D.conjTranspose *
        NormedSpace.exp ((-(2 * (T : ℂ))⁻¹) • H) * D).trace) /
      (NormedSpace.exp ((-(T : ℂ)⁻¹) • H)).trace).re = Complex.normSq z := by
  rw [hD]
  exact conserved_unitary_gibbs_correlator H P T z hH hP hHP

end

end PC3084.GibbsThermal

#print axioms PC3084.GibbsThermal.halfGibbs_mul_self
#print axioms PC3084.GibbsThermal.commute_halfGibbs
#print axioms PC3084.GibbsThermal.partition_pos
#print axioms PC3084.GibbsThermal.conserved_unitary_gibbs_correlator
#print axioms PC3084.GibbsThermal.normalized_correlator_of_commutator
