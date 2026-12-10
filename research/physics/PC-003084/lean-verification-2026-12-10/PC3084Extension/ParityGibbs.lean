import Mathlib.Analysis.Normed.Algebra.MatrixExponential
import Mathlib.LinearAlgebra.Matrix.PosDef
import Mathlib.Analysis.Complex.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity

/-!+# Exact thermal normalization for a commuting unitary channel

This file works with arbitrary nonempty finite-dimensional complex matrices.
It uses the actual matrix exponentials in the normalized half-density Gibbs
correlator. No partition-function identity or normalization is assumed.
-/

open Matrix
open scoped ComplexOrder

namespace PC3084.ParityGibbs

noncomputable section

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

def halfGibbs (H : Matrix ι ι ℂ) (T : ℝ) : Matrix ι ι ℂ :=
  NormedSpace.exp ((-(2 * (T : ℂ))⁻¹) • H)

def partition (H : Matrix ι ι ℂ) (T : ℝ) : ℂ :=
  (NormedSpace.exp ((-(T : ℂ)⁻¹) • H)).trace

/-- The exact trace expression used in the thermal correlator. -/
def normalizedGibbsTrace (H D : Matrix ι ι ℂ) (T : ℝ) : ℝ :=
  (((halfGibbs H T * D.conjTranspose * halfGibbs H T * D).trace) /
    partition H T).re

theorem halfGibbs_isHermitian (H : Matrix ι ι ℂ) (T : ℝ)
    (hH : H.IsHermitian) : (halfGibbs H T).IsHermitian := by
  apply Matrix.IsHermitian.exp
  exact hH.smul (by simp [isSelfAdjoint_iff])

theorem halfGibbs_mul_self (H : Matrix ι ι ℂ) (T : ℝ) (hT : 0 < T) :
    halfGibbs H T * halfGibbs H T =
      NormedSpace.exp ((-(T : ℂ)⁻¹) • H) := by
  unfold halfGibbs
  rw [← Matrix.exp_add_of_commute _ _ (Commute.refl _), ← add_smul]
  congr 2
  have hTc : (T : ℂ) ≠ 0 := by exact_mod_cast ne_of_gt hT
  field_simp
  ring

theorem halfGibbs_commutes (H P : Matrix ι ι ℂ) (T : ℝ)
    (hPH : Commute P H) : Commute P (halfGibbs H T) := by
  exact (hPH.smul_right (-(2 * (T : ℂ))⁻¹)).exp_right

theorem partition_eq_trace_square (H : Matrix ι ι ℂ) (T : ℝ) (hT : 0 < T) :
    partition H T = (halfGibbs H T * halfGibbs H T).trace := by
  rw [halfGibbs_mul_self H T hT]
  rfl

theorem partition_ne_zero [Nonempty ι] (H : Matrix ι ι ℂ) (T : ℝ)
    (hH : H.IsHermitian) (hT : 0 < T) : partition H T ≠ 0 := by
  rw [partition_eq_trace_square H T hT]
  have hK := halfGibbs_isHermitian H T hH
  have hK0 : halfGibbs H T ≠ 0 := (Matrix.isUnit_exp _).ne_zero
  have ht : ((halfGibbs H T)ᴴ * halfGibbs H T).trace ≠ 0 := by
    exact fun h => hK0 (Matrix.trace_conjTranspose_mul_self_eq_zero_iff.mp h)
  simpa only [hK.eq] using ht

theorem partition_re_pos [Nonempty ι] (H : Matrix ι ι ℂ) (T : ℝ)
    (hH : H.IsHermitian) (hT : 0 < T) : 0 < (partition H T).re := by
  have hnonneg : (0 : ℂ) ≤ partition H T := by
    rw [partition_eq_trace_square H T hT]
    have h := (Matrix.posSemidef_conjTranspose_mul_self (halfGibbs H T)).trace_nonneg
    simpa only [(halfGibbs_isHermitian H T hH).eq] using h
  have hpos : (0 : ℂ) < partition H T :=
    lt_of_le_of_ne hnonneg (Ne.symm (partition_ne_zero H T hH hT))
  exact (RCLike.pos_iff.mp hpos).1

/-- Algebraic cancellation of a unitary channel that commutes with the density factor. -/
theorem unitary_channel_matrix_identity
    (K P : Matrix ι ι ℂ) (z : ℂ)
    (hP : P.conjTranspose * P = 1) (hPK : Commute P K) :
    K * (z • P).conjTranspose * K * (z • P) =
      (Complex.normSq z : ℂ) • (K * K) := by
  rw [Matrix.conjTranspose_smul]
  simp only [Matrix.mul_smul, Matrix.smul_mul, smul_smul]
  have hmat : K * P.conjTranspose * K * P = K * K := by
    calc
      K * P.conjTranspose * K * P = K * P.conjTranspose * (K * P) := by
        simp only [mul_assoc]
      _ = K * P.conjTranspose * (P * K) := by rw [hPK.eq]
      _ = K * (P.conjTranspose * P) * K := by simp only [mul_assoc]
      _ = K * K := by rw [hP, mul_one]
  rw [hmat]
  congr 1
  simpa only [Complex.star_def, mul_comm] using
    (Complex.normSq_eq_conj_mul_self (z := z)).symm

/-- A commuting unitary channel has exactly its squared scalar amplitude as
the normalized thermal correlator, for every positive temperature. -/
theorem normalizedGibbsTrace_smul_unitary [Nonempty ι]
    (H P : Matrix ι ι ℂ) (T : ℝ) (z : ℂ)
    (hH : H.IsHermitian) (hT : 0 < T)
    (hP : P.conjTranspose * P = 1) (hPH : Commute P H) :
    normalizedGibbsTrace H (z • P) T = Complex.normSq z := by
  unfold normalizedGibbsTrace
  rw [unitary_channel_matrix_identity _ _ _ hP (halfGibbs_commutes H P T hPH),
    Matrix.trace_smul, ← partition_eq_trace_square H T hT]
  simp only [smul_eq_mul, mul_div_cancel_right₀ _ (partition_ne_zero H T hH hT),
    Complex.ofReal_re]

/-- The same theorem with the complete exponential/trace expression exposed,
so it can be matched directly to a concrete thermal-correlator definition. -/
theorem exact_half_density_trace [Nonempty ι]
    (H P D : Matrix ι ι ℂ) (T : ℝ) (z : ℂ)
    (hH : H.IsHermitian) (hT : 0 < T)
    (hP : P.conjTranspose * P = 1) (hPH : Commute P H) (hD : D = z • P) :
    (((NormedSpace.exp ((-(2 * (T : ℂ))⁻¹) • H) * D.conjTranspose *
        NormedSpace.exp ((-(2 * (T : ℂ))⁻¹) • H) * D).trace) /
      (NormedSpace.exp ((-(T : ℂ)⁻¹) • H)).trace).re = Complex.normSq z := by
  subst D
  exact normalizedGibbsTrace_smul_unitary H P T z hH hT hP hPH

/-- The factor four in a commutator channel with scalar amplitude `2 i a` is
derived from the actual normalized Gibbs trace. -/
theorem normalizedGibbsTrace_imaginary_amplitude [Nonempty ι]
    (H P : Matrix ι ι ℂ) (T a : ℝ)
    (hH : H.IsHermitian) (hT : 0 < T)
    (hP : P.conjTranspose * P = 1) (hPH : Commute P H) :
    normalizedGibbsTrace H ((2 * (a : ℂ) * Complex.I) • P) T = 4 * a ^ 2 := by
  rw [normalizedGibbsTrace_smul_unitary H P T _ hH hT hP hPH]
  simp [Complex.normSq_mul, Complex.normSq_ofReal]
  ring

/-- If an independently derived commutator channel has the sine-power
amplitude, its exact Gibbs correlator is the profile used in TransferWindow.
The operator identity is an explicit hypothesis of this corollary. -/
theorem normalizedGibbsTrace_sine_power [Nonempty ι]
    (H P D : Matrix ι ι ℂ) (T θ : ℝ) (n : ℕ)
    (hH : H.IsHermitian) (hT : 0 < T)
    (hP : P.conjTranspose * P = 1) (hPH : Commute P H)
    (hD : D = (2 * ((Real.sin θ ^ n : ℝ) : ℂ) * Complex.I) • P) :
    normalizedGibbsTrace H D T = 4 * Real.sin θ ^ (2 * n) := by
  rw [hD, normalizedGibbsTrace_imaginary_amplitude H P T _ hH hT hP hPH]
  rw [← pow_mul]
  congr 2
  omega

#print axioms halfGibbs_isHermitian
#print axioms halfGibbs_mul_self
#print axioms halfGibbs_commutes
#print axioms partition_eq_trace_square
#print axioms partition_ne_zero
#print axioms partition_re_pos
#print axioms unitary_channel_matrix_identity
#print axioms normalizedGibbsTrace_smul_unitary
#print axioms exact_half_density_trace
#print axioms normalizedGibbsTrace_imaginary_amplitude
#print axioms normalizedGibbsTrace_sine_power

end
end PC3084.ParityGibbs
