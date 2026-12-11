import TraceBound
import Mathlib.Tactic

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.ExactDistance
noncomputable section
open PC3084.TraceBound
variable {ι : Type*} [Fintype ι] [DecidableEq ι] [Nonempty ι]

omit [Nonempty ι] in
lemma trace_eq_zero_of_anticommute (C Z : Matrix ι ι ℂ)
    (hZ : Z * Z = 1) (hCZ : Z * C = -(C * Z)) : C.trace = 0 := by
  have h : (Z * C * Z).trace = C.trace := by
    rw [Matrix.trace_mul_comm, ← mul_assoc, hZ, one_mul]
  have heq : Z * C * Z = -C := by
    rw [hCZ, neg_mul, mul_assoc, hZ, mul_one]
  rw [heq, Matrix.trace_neg] at h
  have hz : (2 : ℂ) * C.trace = 0 := by linear_combination -h
  exact (mul_eq_zero.mp hz).resolve_left (by norm_num)

omit [Nonempty ι] in
lemma trace_inner_zero_of_commute (A B Z : Matrix ι ι ℂ)
    (hA : Aᴴ = A) (hZ : Z * Z = 1) (hAZ : A * Z = -(Z * A))
    (hBZ : B * Z = Z * B) : (Aᴴ * B).trace = 0 := by
  rw [hA]
  apply trace_eq_zero_of_anticommute (A * B) Z hZ
  have hZA : Z * A = -(A * Z) := by rw [hAZ]; simp
  calc
    Z * (A * B) = (Z * A) * B := by rw [mul_assoc]
    _ = -(A * (Z * B)) := by rw [hZA]; noncomm_ring
    _ = -((A * B) * Z) := by rw [← hBZ, mul_assoc]

omit [Nonempty ι] in
lemma hsSq_le_card_mul_norm_sq (A : Matrix ι ι ℂ) :
    hsSq A ≤ (Fintype.card ι : ℝ) * ‖A‖ ^ 2 := by
  have h := hsSq_mul_le A (1 : Matrix ι ι ℂ)
  simpa [hsSq, Matrix.trace_one, mul_comm] using h

omit [DecidableEq ι] [Nonempty ι] in
lemma hsSq_sub_of_trace_zero (A B : Matrix ι ι ℂ)
    (hAB : (Aᴴ * B).trace = 0) : hsSq (A-B) = hsSq A + hsSq B := by
  have hBA : (Bᴴ * A).trace = 0 := by
    have h := congrArg star hAB
    rw [← Matrix.trace_conjTranspose, Matrix.conjTranspose_mul,
      Matrix.conjTranspose_conjTranspose, star_zero] at h
    exact h
  simp only [hsSq, Matrix.conjTranspose_sub, sub_mul, mul_sub,
    Matrix.trace_sub, Complex.sub_re, hAB, hBA, Complex.zero_re]
  ring

lemma one_le_distance_of_trace_zero (A B : Matrix ι ι ℂ)
    (hA : Aᴴ * A = 1) (hAB : (Aᴴ * B).trace = 0) : 1 ≤ ‖A - B‖ := by
  have hc : (0 : ℝ) < Fintype.card ι := by exact_mod_cast Fintype.card_pos
  have h := hsSq_le_card_mul_norm_sq (A-B)
  rw [hsSq_sub_of_trace_zero A B hAB] at h
  have ha : hsSq A = Fintype.card ι := by simp [hsSq, hA]
  rw [ha] at h
  have hb := hsSq_nonneg B
  have hsq : 1 ≤ ‖A-B‖ ^ 2 := (mul_le_mul_iff_left₀ hc).mp (by nlinarith)
  have hn := norm_nonneg (A-B)
  nlinarith

lemma sqrt_two_le_distance_of_trace_zero (A B : Matrix ι ι ℂ)
    (hA : Aᴴ * A = 1) (hB : Bᴴ * B = 1)
    (hAB : (Aᴴ * B).trace = 0) : Real.sqrt 2 ≤ ‖A-B‖ := by
  have hc : (0 : ℝ) < Fintype.card ι := by exact_mod_cast Fintype.card_pos
  have h := hsSq_le_card_mul_norm_sq (A-B)
  rw [hsSq_sub_of_trace_zero A B hAB] at h
  have ha : hsSq A = Fintype.card ι := by simp [hsSq, hA]
  have hb : hsSq B = Fintype.card ι := by simp [hsSq, hB]
  rw [ha,hb] at h
  have hsq : 2 ≤ ‖A-B‖ ^ 2 := (mul_le_mul_iff_left₀ hc).mp (by nlinarith)
  have hn := norm_nonneg (A-B)
  have hs := Real.sq_sqrt (show (0:ℝ) ≤ 2 by norm_num)
  have hp := Real.sqrt_nonneg (2:ℝ)
  nlinarith

lemma distance_eq_sqrt_two_of_anticommute (A B : Matrix ι ι ℂ)
    (hA : Aᴴ = A) (hB : Bᴴ = B) (hAA : A * A = 1) (hBB : B * B = 1)
    (hAB : A * B = -(B * A)) : ‖A-B‖ = Real.sqrt 2 := by
  have heq : (A-B)ᴴ * (A-B) = (2:ℂ) • (1 : Matrix ι ι ℂ) := by
    rw [Matrix.conjTranspose_sub, hA, hB, sub_mul, mul_sub, mul_sub, hAA, hBB, hAB]
    module
  have h := congrArg norm heq
  rw [Matrix.l2_opNorm_conjTranspose_mul_self, norm_smul, norm_one, mul_one] at h
  norm_num at h
  have hn := norm_nonneg (A-B)
  have hs := Real.sq_sqrt (show (0:ℝ) ≤ 2 by norm_num)
  have hp := Real.sqrt_nonneg (2:ℝ)
  nlinarith

end
end PC3084.ExactDistance
