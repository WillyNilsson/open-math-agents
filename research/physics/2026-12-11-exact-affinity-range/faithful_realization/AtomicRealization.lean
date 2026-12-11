import FaithfulFourth

/-! Actual faithful commuting-state realization of finite positive atomic log-gap laws.
Direction: Willy Nilsson. Mathematics and formalization: ChatGPT. -/

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace FaithfulRealization
noncomputable section
open FaithfulAffinity ThermalMatrix

/-- The two signed logarithmic gaps belonging to one atom. -/
def atomGap (x : ℝ) (b : Bool) : ℝ := if b then -x else x

/-- Each atom's two strictly positive probabilities, with total mass `p`. -/
def atomProb (p x : ℝ) (b : Bool) : ℝ :=
  p * Real.exp (atomGap x b / 2) / (2 * Real.cosh (x/2))

lemma atomGap_not (x : ℝ) (b : Bool) : atomGap x (!b) = -atomGap x b := by
  cases b <;> simp [atomGap]

lemma atomGap_sq (x : ℝ) (b : Bool) : (atomGap x b)^2 = x^2 := by
  cases b <;> simp [atomGap]

lemma atomProb_pos {p : ℝ} (hp : 0 < p) (x : ℝ) (b : Bool) :
    0 < atomProb p x b :=
  div_pos (mul_pos hp (Real.exp_pos _)) (mul_pos (by norm_num) (Real.cosh_pos _))

lemma atomProb_pair_sum (p x : ℝ) : atomProb p x false + atomProb p x true = p := by
  have hd : 2 * Real.cosh (x/2) ≠ 0 := ne_of_gt (mul_pos (by norm_num) (Real.cosh_pos _))
  have he : Real.exp (x/2) + Real.exp ((-x)/2) = 2 * Real.cosh (x/2) := by
    rw [Real.cosh_eq]
    simp only [neg_div]
    ring
  change p * Real.exp (x/2) / (2 * Real.cosh (x/2)) +
    p * Real.exp ((-x)/2) / (2 * Real.cosh (x/2)) = p
  rw [← add_div,← mul_add,he,mul_div_cancel_right₀ _ hd]

lemma atomProb_sum_swap (p x : ℝ) (b : Bool) :
    atomProb p x b + atomProb p x (!b) = p := by
  cases b
  · exact atomProb_pair_sum p x
  · simpa only [Bool.not_true,add_comm] using atomProb_pair_sum p x

lemma atomProb_log {p : ℝ} (hp : 0 < p) (x : ℝ) (b : Bool) :
    Real.log (atomProb p x b) = Real.log p + atomGap x b / 2 -
      Real.log (2 * Real.cosh (x/2)) := by
  unfold atomProb
  rw [Real.log_div (mul_ne_zero hp.ne' (Real.exp_ne_zero _))
    (ne_of_gt (mul_pos (by norm_num) (Real.cosh_pos _))),
    Real.log_mul hp.ne' (Real.exp_ne_zero _),Real.log_exp]

lemma atomProb_log_difference {p : ℝ} (hp : 0 < p) (x : ℝ) (b : Bool) :
    Real.log (atomProb p x b) - Real.log (atomProb p x (!b)) = atomGap x b := by
  rw [atomProb_log hp,atomProb_log hp,atomGap_not]
  ring

lemma atomProb_mul_swap (p x : ℝ) (b : Bool) :
    atomProb p x b * atomProb p x (!b) = (p / (2 * Real.cosh (x/2)))^2 := by
  have he : Real.exp (atomGap x b /2) * Real.exp (atomGap x (!b) /2) = 1 := by
    rw [← Real.exp_add,atomGap_not,neg_div,add_neg_cancel,Real.exp_zero]
  unfold atomProb
  calc
    _ = (p / (2 * Real.cosh (x/2)))^2 *
        (Real.exp (atomGap x b /2) * Real.exp (atomGap x (!b) /2)) := by ring
    _ = _ := by rw [he,mul_one]

lemma atomProb_sqrt_mul_swap {p : ℝ} (hp : 0 < p) (x : ℝ) (b : Bool) :
    Real.sqrt (atomProb p x b) * Real.sqrt (atomProb p x (!b)) =
      p / (2 * Real.cosh (x/2)) := by
  rw [← Real.sqrt_mul (atomProb_pos hp x b).le,atomProb_mul_swap,
    Real.sqrt_sq_eq_abs,abs_of_pos (div_pos hp (mul_pos (by norm_num) (Real.cosh_pos _)))]

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

omit [Fintype ι] in
lemma realDiagonal_isHermitian (v : ι → ℝ) : (realDiagonal v).IsHermitian := by
  apply Matrix.isHermitian_diagonal_of_self_adjoint
  ext i
  simp

omit [Fintype ι] in
lemma realDiagonal_posDef (v : ι → ℝ) (hv : ∀ i, 0 < v i) :
    (realDiagonal v).PosDef := by
  apply Matrix.PosDef.diagonal
  intro i
  exact_mod_cast hv i

lemma realDiagonal_mul (u v : ι → ℝ) :
    realDiagonal u * realDiagonal v = realDiagonal (fun i => u i * v i) := by
  unfold realDiagonal
  rw [Matrix.diagonal_mul_diagonal]
  congr 1
  funext i
  exact (Complex.ofReal_mul _ _).symm

omit [Fintype ι] in
lemma realDiagonal_add (u v : ι → ℝ) :
    realDiagonal u + realDiagonal v = realDiagonal (fun i => u i + v i) := by
  unfold realDiagonal
  rw [Matrix.diagonal_add]
  congr 1
  funext i
  exact (Complex.ofReal_add _ _).symm

omit [Fintype ι] in
lemma realDiagonal_sub (u v : ι → ℝ) :
    realDiagonal u - realDiagonal v = realDiagonal (fun i => u i - v i) := by
  unfold realDiagonal
  rw [Matrix.diagonal_sub]
  congr 1
  funext i
  exact (Complex.ofReal_sub _ _).symm

/-- Actual matrix CFC logarithm of a positive real diagonal matrix. -/
lemma log_realDiagonal (v : ι → ℝ) (hv : ∀ i, 0 < v i) :
    CFC.log (realDiagonal v) = realDiagonal (fun i => Real.log (v i)) := by
  have he : NormedSpace.exp (realDiagonal (fun i => Real.log (v i))) = realDiagonal v := by
    rw [exp_realDiagonal]
    congr 1
    funext i
    exact Real.exp_log (hv i)
  rw [← he]
  exact CFC.log_exp (realDiagonal (fun i => Real.log (v i)))
    (realDiagonal_isHermitian _).isSelfAdjoint

/-- The actual density of the atomic realization. -/
def atomicRho (p x : ι → ℝ) : Matrix (ι × Bool) (ι × Bool) ℂ :=
  realDiagonal (fun ib => atomProb (p ib.1) (x ib.1) ib.2)

/-- The density obtained by swapping each atom's binary pair. -/
def atomicSigma (p x : ι → ℝ) : Matrix (ι × Bool) (ι × Bool) ℂ :=
  realDiagonal (fun ib => atomProb (p ib.1) (x ib.1) (!ib.2))

omit [Fintype ι] in
lemma atomicRho_posDef (p x : ι → ℝ) (hp : ∀ i, 0 < p i) : (atomicRho p x).PosDef :=
  realDiagonal_posDef _ (fun ib => atomProb_pos (hp ib.1) _ _)

omit [Fintype ι] in
lemma atomicSigma_posDef (p x : ι → ℝ) (hp : ∀ i, 0 < p i) : (atomicSigma p x).PosDef :=
  realDiagonal_posDef _ (fun ib => atomProb_pos (hp ib.1) _ _)

lemma atomicRho_log (p x : ι → ℝ) (hp : ∀ i, 0 < p i) :
    CFC.log (atomicRho p x) =
      realDiagonal (fun ib : ι × Bool => Real.log (atomProb (p ib.1) (x ib.1) ib.2)) :=
  log_realDiagonal _ (fun ib => atomProb_pos (hp ib.1) (x ib.1) ib.2)

lemma atomicSigma_log (p x : ι → ℝ) (hp : ∀ i, 0 < p i) :
    CFC.log (atomicSigma p x) =
      realDiagonal (fun ib : ι × Bool => Real.log (atomProb (p ib.1) (x ib.1) (!ib.2))) :=
  log_realDiagonal _ (fun ib => atomProb_pos (hp ib.1) (x ib.1) (!ib.2))

lemma atomicRho_trace (p x : ι → ℝ) : (atomicRho p x).trace = ((∑ i, p i : ℝ) : ℂ) := by
  rw [atomicRho,trace_realDiagonal]
  congr 1
  rw [Fintype.sum_prod_type]
  apply Finset.sum_congr rfl
  intro i _
  simpa only [Fintype.sum_bool,add_comm] using atomProb_pair_sum (p i) (x i)

lemma atomicSigma_trace (p x : ι → ℝ) : (atomicSigma p x).trace = ((∑ i, p i : ℝ) : ℂ) := by
  rw [atomicSigma,trace_realDiagonal]
  congr 1
  rw [Fintype.sum_prod_type]
  apply Finset.sum_congr rfl
  intro i _
  simpa only [Fintype.sum_bool,Bool.not_true,Bool.not_false] using atomProb_pair_sum (p i) (x i)

lemma atomic_commute (p x : ι → ℝ) : Commute (atomicRho p x) (atomicSigma p x) := by
  change atomicRho p x * atomicSigma p x = atomicSigma p x * atomicRho p x
  rw [atomicRho,atomicSigma,realDiagonal_mul,realDiagonal_mul]
  congr 1
  funext ib
  ring

omit [Fintype ι] in
lemma atomic_sum (p x : ι → ℝ) :
    atomicRho p x + atomicSigma p x = realDiagonal (fun ib : ι × Bool => p ib.1) := by
  rw [atomicRho,atomicSigma,realDiagonal_add]
  congr 1
  funext ib
  exact atomProb_sum_swap _ _ _

lemma atomic_logDifference (p x : ι → ℝ) (hp : ∀ i, 0 < p i) :
    logDifference (atomicRho p x) (atomicSigma p x) =
      realDiagonal (fun ib : ι × Bool => atomGap (x ib.1) ib.2) := by
  unfold logDifference
  rw [atomicRho_log p x hp,atomicSigma_log p x hp,realDiagonal_sub]
  congr 1
  funext ib
  exact atomProb_log_difference (hp ib.1) _ _

end
end FaithfulRealization
