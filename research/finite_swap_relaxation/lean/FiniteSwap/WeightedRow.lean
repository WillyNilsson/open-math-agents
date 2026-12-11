import Mathlib

/-!
# A weighted row maximum principle for finite real matrices

This module proves the finite-dimensional spectral step used in the
finite-swap comparison argument. The matrix, weights and eigenvector are
actual finite objects. Nonnegative off-diagonal entries and the weighted
row inequality are explicit hypotheses. No spectral conclusion is assumed.

The separate identification of the empty-set dual matrix with the full
stochastic generator is outside this module's formalized scope.

Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

open scoped BigOperators

namespace FiniteSwap

/-- At a positive weighted maximum of a real eigenvector, a nonnegative
off-diagonal row bounds its eigenvalue. The diagonal needs no sign condition. -/
theorem eigenvalue_le_of_positive_weighted_max
    {ι : Type*} [Fintype ι]
    (M : Matrix ι ι ℝ) (w x : ι → ℝ) (lam delta : ℝ) (i : ι)
    (hw : ∀ j, 0 < w j)
    (hoff : ∀ j, j ≠ i → 0 ≤ M i j)
    (hrow : (∑ j, M i j * w j) ≤ -delta * w i)
    (heig : (∑ j, M i j * x j) = lam * x i)
    (hxi : 0 < x i)
    (hmax : ∀ j, x j ≤ (x i / w i) * w j) :
    lam ≤ -delta := by
  classical
  let t : ℝ := x i / w i
  have ht : 0 < t := div_pos hxi (hw i)
  have hti : t * w i = x i := div_mul_cancel₀ _ (ne_of_gt (hw i))
  have hsum : (∑ j, M i j * x j) ≤ ∑ j, M i j * (t * w j) := by
    apply Finset.sum_le_sum
    intro j hj
    by_cases hji : j = i
    · subst j
      simp only [hti, le_refl]
    · exact mul_le_mul_of_nonneg_left (hmax j) (hoff j hji)
  have hfactor : (∑ j, M i j * (t * w j)) = t * ∑ j, M i j * w j := by
    rw [Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro j hj
    ring
  have hproduct : lam * x i ≤ (-delta) * x i := by
    calc
      lam * x i = ∑ j, M i j * x j := heig.symm
      _ ≤ ∑ j, M i j * (t * w j) := hsum
      _ = t * ∑ j, M i j * w j := hfactor
      _ ≤ t * (-delta * w i) := mul_le_mul_of_nonneg_left hrow ht.le
      _ = (-delta) * x i := by rw [← hti]; ring
  exact (mul_le_mul_right hxi).mp hproduct

/-- A weighted Gershgorin-type bound for every nonzero real eigenvector.
Only off-diagonal entries are required to be nonnegative. -/
theorem weighted_row_eigenvalue_le
    {ι : Type*} [Fintype ι]
    (M : Matrix ι ι ℝ) (w x : ι → ℝ) (lam delta : ℝ)
    (hw : ∀ i, 0 < w i)
    (hoff : ∀ i j, j ≠ i → 0 ≤ M i j)
    (hrow : ∀ i, (∑ j, M i j * w j) ≤ -delta * w i)
    (heig : ∀ i, (∑ j, M i j * x j) = lam * x i)
    (hne : ∃ k, x k ≠ 0) :
    lam ≤ -delta := by
  classical
  obtain ⟨k, hk⟩ := hne
  have huniv : (Finset.univ : Finset ι).Nonempty := ⟨k, Finset.mem_univ k⟩
  obtain ⟨i, hi, hmax⟩ := Finset.exists_max_image
    (Finset.univ : Finset ι) (fun j => |x j| / w j) huniv
  have hbound : ∀ j, |x j| ≤ (|x i| / w i) * w j := by
    intro j
    exact (div_le_iff₀ (hw j)).mp (hmax j (Finset.mem_univ j))
  have hin : x i ≠ 0 := by
    intro hzero
    have hpos : 0 < |x k| / w k := div_pos (abs_pos.mpr hk) (hw k)
    have hle := hmax k (Finset.mem_univ k)
    simp only [hzero, abs_zero, zero_div] at hle
    linarith
  by_cases hipos : 0 < x i
  · apply eigenvalue_le_of_positive_weighted_max M w x lam delta i hw
      (hoff i) (hrow i) (heig i) hipos
    intro j
    exact (le_abs_self (x j)).trans (by simpa only [abs_of_pos hipos] using hbound j)
  · have hineg : x i < 0 := by
      rcases lt_or_eq_of_le (le_of_not_gt hipos) with hlt | heq
      · exact hlt
      · exact False.elim (hin heq)
    have hneg_eig : (∑ j, M i j * (-x j)) = lam * (-x i) := by
      simp only [mul_neg, Finset.sum_neg_distrib, heig i]
    apply eigenvalue_le_of_positive_weighted_max M w (fun j => -x j)
      lam delta i hw (hoff i) (hrow i) hneg_eig (neg_pos.mpr hineg)
    intro j
    calc
      -x j ≤ |x j| := by simpa only [abs_neg] using le_abs_self (-x j)
      _ ≤ ((-x i) / w i) * w j := by simpa only [abs_of_neg hineg] using hbound j

/-- Matrix-vector formulation of the weighted real-eigenvalue theorem. -/
theorem weighted_row_mulVec_eigenvalue_le
    {ι : Type*} [Fintype ι]
    (M : Matrix ι ι ℝ) (w x : ι → ℝ) (lam delta : ℝ)
    (hw : ∀ i, 0 < w i)
    (hoff : ∀ i j, j ≠ i → 0 ≤ M i j)
    (hrow : ∀ i, (∑ j, M i j * w j) ≤ -delta * w i)
    (heig : M.mulVec x = lam • x)
    (hne : x ≠ 0) :
    lam ≤ -delta := by
  apply weighted_row_eigenvalue_le M w x lam delta hw hoff hrow
  · intro i
    simpa [Matrix.mulVec, dotProduct] using congrFun heig i
  · by_contra h
    push_neg at h
    exact hne (funext h)

/-- The square-root weighted contraction constant, with s = sqrt(1-c). -/
def dualDelta (s : ℝ) : ℝ := (1 - s)^2 / (1 + s^2)

/-- The cut-edge weighted row identity, including its nonzero-s condition. -/
theorem dual_cut_row_identity (s : ℝ) (hs : s ≠ 0) :
    (1 / (1 + s^2)) * s + (s^2 / (1 + s^2)) / s
      - (1 / (1 + s^2) + s^2 / (1 + s^2)) = -dualDelta s := by
  have hd : 1 + s^2 ≠ 0 := ne_of_gt (by positivity : 0 < 1 + s^2)
  unfold dualDelta
  field_simp [hs, hd]
  <;> ring

/-- The reservoir weighted row identity. -/
theorem dual_reservoir_row_identity (s : ℝ) (hs : s ≠ 0) :
    (s^2 / (1 + s^2)) / s - 1 / (1 + s^2)
      = (s - 1) / (1 + s^2) := by
  have hd : 1 + s^2 ≠ 0 := ne_of_gt (by positivity : 0 < 1 + s^2)
  field_simp [hs, hd]
  <;> ring

/-- The reservoir row is at least as contracting as one cut-edge row. -/
theorem dual_reservoir_row_le (s : ℝ) (hs0 : 0 ≤ s) (hs1 : s ≤ 1) :
    (s - 1) / (1 + s^2) ≤ -dualDelta s := by
  have hd : 0 < 1 + s^2 := by positivity
  have hnum : s - 1 ≤ -(1 - s)^2 := by
    nlinarith [mul_nonneg hs0 (sub_nonneg.mpr hs1)]
  unfold dualDelta
  rw [← neg_div]
  exact div_le_div_of_nonneg_right hnum hd.le

/-- Strict positivity of the row contraction at nondegenerate density. -/
theorem dual_delta_pos (s : ℝ) (hs : s < 1) : 0 < dualDelta s := by
  have h : 0 < 1 - s := sub_pos.mpr hs
  unfold dualDelta
  positivity

end FiniteSwap
