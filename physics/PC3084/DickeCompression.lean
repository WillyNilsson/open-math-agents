import PerfectTransfer
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity

/-!
# Weight-layer compression of the qubit hypercube

This module constructs the rectangular matrix of normalized Hamming-weight
layers and proves its intertwining relation with a weighted tridiagonal matrix.
The combinatorial compression is proved from the concrete qubit tensor entries.
-/

open scoped BigOperators
open PC3084.QubitTensor PC3084.JordanWigner

namespace PC3084.DickeCompression

noncomputable section

variable {n : ℕ}

def ones (x : Configuration (Fin n)) : Finset (Fin n) :=
  Finset.univ.filter (fun i ↦ x i = 1)

def weight (x : Configuration (Fin n)) : ℕ := (ones x).card

theorem weight_le (x : Configuration (Fin n)) : weight x ≤ n := by
  simpa [weight, ones] using Finset.card_filter_le (Finset.univ : Finset (Fin n))
    (fun i ↦ x i = 1)

def layer (x : Configuration (Fin n)) : Fin (n + 1) := ⟨weight x, Nat.lt_succ_of_le (weight_le x)⟩

def bitFlip (a : Qubit) : Qubit := if a = 0 then 1 else 0

def flip (x : Configuration (Fin n)) (i : Fin n) : Configuration (Fin n) :=
  Function.update x i (bitFlip (x i))

theorem bit_zero_or_one (a : Qubit) : a = 0 ∨ a = 1 := by
  fin_cases a <;> simp

theorem pauli_X_apply (a b : Qubit) : X a b = if b = bitFlip a then 1 else 0 := by
  fin_cases a <;> fin_cases b <;> norm_num [X, bitFlip]

theorem onSite_X_apply (i : Fin n) (x y : Configuration (Fin n)) :
    onSite i X x y = if y = flip x i then 1 else 0 := by
  by_cases hy : y = flip x i
  · subst y
    have hg : ∀ j, j ≠ i → x j = flip x i j := by
      intro j hj
      simp [flip, Function.update_of_ne hj]
    rw [onSite_apply, ite_eq_left hg, ite_eq_left rfl, pauli_X_apply]
    simp [flip]
  · by_cases hg : ∀ j, j ≠ i → x j = y j
    · have hbit : y i ≠ bitFlip (x i) := by
        intro he
        apply hy
        funext j
        by_cases hji : j = i
        · subst j
          simpa [flip] using he
        · simpa [flip, Function.update_of_ne hji] using (hg j hji).symm
      rw [onSite_apply, ite_eq_left hg, ite_eq_right hy, pauli_X_apply, ite_eq_right hbit]
    · rw [onSite_apply, ite_eq_right hg, ite_eq_right hy]

theorem onSite_X_mul_apply {κ : Type*} [Fintype κ]
    (R : Matrix (Configuration (Fin n)) κ ℂ) (i : Fin n)
    (x : Configuration (Fin n)) (k : κ) :
    (onSite i X * R) x k = R (flip x i) k := by
  simp [Matrix.mul_apply, onSite_X_apply, ite_mul]

theorem hypercube_mul_apply {κ : Type*} [Fintype κ]
    (R : Matrix (Configuration (Fin n)) κ ℂ) (x : Configuration (Fin n)) (k : κ) :
    (PerfectTransfer.hypercube (Fin n) * R) x k = ∑ i : Fin n, R (flip x i) k := by
  simp only [PerfectTransfer.hypercube, Matrix.sum_mul, Matrix.sum_apply, onSite_X_mul_apply]

theorem ones_flip_zero (x : Configuration (Fin n)) (i : Fin n) (hi : x i = 0) :
    ones (flip x i) = insert i (ones x) := by
  ext j
  simp only [ones, Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_insert]
  by_cases hj : j = i
  · subst j
    simp [flip, bitFlip, hi]
  · simp [flip, hj]

theorem ones_flip_one (x : Configuration (Fin n)) (i : Fin n) (hi : x i = 1) :
    ones (flip x i) = (ones x).erase i := by
  ext j
  simp only [ones, Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_erase]
  by_cases hj : j = i
  · subst j
    simp [flip, bitFlip, hi]
  · simp [flip, hj]

theorem weight_flip_zero (x : Configuration (Fin n)) (i : Fin n) (hi : x i = 0) :
    weight (flip x i) = weight x + 1 := by
  rw [weight, ones_flip_zero x i hi, Finset.card_insert_of_notMem]
  · rfl
  · simp [ones, hi]

theorem weight_flip_one (x : Configuration (Fin n)) (i : Fin n) (hi : x i = 1) :
    weight (flip x i) = weight x - 1 := by
  rw [weight, ones_flip_one x i hi, Finset.card_erase_of_mem]
  · rfl
  · simp [ones, hi]

theorem zeros_card (x : Configuration (Fin n)) :
    (Finset.univ.filter (fun i ↦ x i = 0)).card = n - weight x := by
  have heq : Finset.univ.filter (fun i ↦ ¬x i = 0) = ones x := by
    ext i
    rcases bit_zero_or_one (x i) with h | h <;> simp [ones, h]
  have h := Finset.card_filter_add_card_filter_not (s := Finset.univ) (p := fun i ↦ x i = 0)
  rw [heq] at h
  simp only [Finset.card_univ, Fintype.card_fin] at h
  unfold weight
  omega

/-- A weight-layer function sees n-w upward and w downward cube neighbors. -/
theorem neighbor_weight_sum (x : Configuration (Fin n)) (f : ℕ → ℂ) :
    (∑ i : Fin n, f (weight (flip x i))) =
      ((n - weight x : ℕ) : ℂ) * f (weight x + 1) +
      (weight x : ℂ) * f (weight x - 1) := by
  have heq : ∀ i, f (weight (flip x i)) =
      if x i = 0 then f (weight x + 1) else f (weight x - 1) := by
    intro i
    rcases bit_zero_or_one (x i) with h | h
    · simp [h, weight_flip_zero x i h]
    · simp [h, weight_flip_one x i h]
  simp_rw [heq]
  rw [Finset.sum_ite]
  have hnot : Finset.univ.filter (fun i ↦ ¬x i = 0) = ones x := by
    ext i
    rcases bit_zero_or_one (x i) with h | h <;> simp [ones, h]
  simp only [Finset.sum_const, nsmul_eq_mul, zeros_card, hnot]
  rfl

theorem weight_eq_n_iff (x : Configuration (Fin n)) : weight x = n ↔ x = fun _ ↦ 1 := by
  have h : (Finset.univ.filter (fun i ↦ x i = 1)).card = Finset.univ.card ↔
      ∀ i ∈ (Finset.univ : Finset (Fin n)), x i = 1 := Finset.card_filter_eq_iff
  simpa [weight, ones, funext_iff] using h

def coefficient (n k : ℕ) : ℝ := 1 / Real.sqrt (n.choose k : ℝ)

def compression (n : ℕ) : Matrix (Configuration (Fin n)) (Fin (n + 1)) ℂ :=
  fun x k ↦ if layer x = k then (coefficient n k.val : ℂ) else 0

def edgeWeight (n k : ℕ) : ℝ := Real.sqrt (((k + 1) * (n - k) : ℕ) : ℝ)

def pathMatrix (n : ℕ) : Matrix (Fin (n + 1)) (Fin (n + 1)) ℂ :=
  fun a b ↦ if a.val + 1 = b.val then (edgeWeight n a.val : ℂ)
    else if b.val + 1 = a.val then (edgeWeight n b.val : ℂ) else 0

theorem compression_apply (x : Configuration (Fin n)) (k : Fin (n + 1)) :
    compression n x k = if weight x = k.val then (coefficient n k.val : ℂ) else 0 := by
  simp only [compression, layer, Fin.ext_iff]

theorem compression_mul_apply (x : Configuration (Fin n)) (k : Fin (n + 1)) :
    (compression n * pathMatrix n) x k =
      (coefficient n (weight x) : ℂ) * pathMatrix n (layer x) k := by
  simp only [Matrix.mul_apply, compression, ite_mul, zero_mul, Finset.sum_ite_eq,
    Finset.mem_univ, ite_true]
  rfl

private theorem sqrt_ratio_recurrences (a b C D : ℝ)
    (ha : 0 < a) (hb : 0 < b) (hC : 0 < C) (hD : 0 < D)
    (h : D * a = C * b) :
    b / Real.sqrt D = Real.sqrt (a * b) / Real.sqrt C ∧
    a / Real.sqrt C = Real.sqrt (a * b) / Real.sqrt D := by
  have hCs := (Real.sqrt_pos.mpr hC).ne'
  have hDs := (Real.sqrt_pos.mpr hD).ne'
  have hab : 0 ≤ a * b := (mul_pos ha hb).le
  constructor
  · apply (div_eq_div_iff hDs hCs).mpr
    apply (sq_eq_sq₀ (mul_nonneg hb.le (Real.sqrt_nonneg C))
      (mul_nonneg (Real.sqrt_nonneg (a * b)) (Real.sqrt_nonneg D))).mp
    rw [mul_pow, mul_pow, Real.sq_sqrt hC.le, Real.sq_sqrt hab, Real.sq_sqrt hD.le]
    have hm := congrArg (fun r : ℝ ↦ r * b) h
    nlinarith [hm]
  · apply (div_eq_div_iff hCs hDs).mpr
    apply (sq_eq_sq₀ (mul_nonneg ha.le (Real.sqrt_nonneg D))
      (mul_nonneg (Real.sqrt_nonneg (a * b)) (Real.sqrt_nonneg C))).mp
    rw [mul_pow, mul_pow, Real.sq_sqrt hD.le, Real.sq_sqrt hab, Real.sq_sqrt hC.le]
    have hm := congrArg (fun r : ℝ ↦ r * a) h
    nlinarith [hm]

/-- The two neighboring normalized layer coefficients give the symmetric
square-root edge weight. This is the binomial normalization step. -/
theorem adjacent_coefficient_recursions (n k : ℕ) (hk : k < n) :
    ((n - k : ℕ) : ℝ) * coefficient n (k + 1) = coefficient n k * edgeWeight n k ∧
    ((k + 1 : ℕ) : ℝ) * coefficient n k = coefficient n (k + 1) * edgeWeight n k := by
  have hC : (0 : ℝ) < (n.choose k : ℝ) := by
    exact_mod_cast Nat.choose_pos hk.le
  have hD : (0 : ℝ) < (n.choose (k + 1) : ℝ) := by
    exact_mod_cast Nat.choose_pos (Nat.succ_le_of_lt hk)
  have ha : (0 : ℝ) < ((k + 1 : ℕ) : ℝ) := by positivity
  have hb : (0 : ℝ) < ((n - k : ℕ) : ℝ) := by
    exact_mod_cast Nat.sub_pos_of_lt hk
  have hrec : (n.choose (k + 1) : ℝ) * ((k + 1 : ℕ) : ℝ) =
      (n.choose k : ℝ) * ((n - k : ℕ) : ℝ) := by
    exact_mod_cast Nat.choose_succ_right_eq n k
  have h := sqrt_ratio_recurrences _ _ _ _ ha hb hC hD hrec
  constructor
  · dsimp [coefficient, edgeWeight]
    rw [Nat.cast_mul]
    convert h.1 using 1 <;> ring
  · dsimp [coefficient, edgeWeight]
    rw [Nat.cast_mul]
    convert h.2 using 1 <;> ring

/-- The normalized weight-layer matrix genuinely intertwines the concrete
hypercube operator and the weighted path. No compression identity is assumed. -/
theorem hypercube_compression :
    PerfectTransfer.hypercube (Fin n) * compression n = compression n * pathMatrix n := by
  ext x k
  rw [hypercube_mul_apply, compression_mul_apply]
  have hsum := neighbor_weight_sum x
    (fun q ↦ if q = k.val then (coefficient n k.val : ℂ) else 0)
  simp only [← compression_apply] at hsum
  rw [hsum]
  change ((n - weight x : ℕ) : ℂ) *
      (if weight x + 1 = k.val then (coefficient n k.val : ℂ) else 0) +
      (weight x : ℂ) * (if weight x - 1 = k.val then (coefficient n k.val : ℂ) else 0) =
    (coefficient n (weight x) : ℂ) *
      (if weight x + 1 = k.val then (edgeWeight n (weight x) : ℂ)
        else if k.val + 1 = weight x then (edgeWeight n k.val : ℂ) else 0)
  by_cases hup : weight x + 1 = k.val
  · have hn : weight x < n := by have := k.isLt; omega
    have hp : weight x - 1 ≠ k.val := by omega
    simp only [ite_eq_left hup, ite_eq_right hp, mul_zero, add_zero]
    rw [← hup]
    have hc := congrArg Complex.ofReal (adjacent_coefficient_recursions n (weight x) hn).1
    push_cast at hc
    exact hc
  · by_cases hdown : k.val + 1 = weight x
    · have hk : k.val < n := by have := weight_le x; omega
      have hp : weight x - 1 = k.val := by omega
      simp only [ite_eq_right hup, ite_eq_left hp, ite_eq_left hdown, mul_zero, zero_add]
      rw [← hdown]
      have hc := congrArg Complex.ofReal (adjacent_coefficient_recursions n k.val hk).2
      push_cast at hc
      simpa only [Nat.cast_add, Nat.cast_one] using hc
    · simp only [ite_eq_right hup, ite_eq_right hdown, mul_zero, zero_add]
      by_cases hw : weight x = 0
      · simp [hw]
      · have hp : weight x - 1 ≠ k.val := by omega
        rw [ite_eq_right hp, mul_zero]

theorem compression_zero_row (k : Fin (n + 1)) :
    compression n (fun _ ↦ 0) k = if k = 0 then 1 else 0 := by
  have hl : layer (fun _ : Fin n ↦ 0) = (0 : Fin (n + 1)) := by
    apply Fin.ext
    simp [layer, weight, ones]
  rw [compression, hl]
  by_cases hk : k = 0
  · subst k
    simp [coefficient]
  · simp [hk, Ne.symm hk]

theorem compression_one_column (x : Configuration (Fin n)) :
    compression n x (Fin.last n) = if x = (fun _ ↦ 1) then 1 else 0 := by
  rw [compression_apply]
  simp only [Fin.val_last]
  by_cases hx : x = fun _ ↦ 1
  · have hw := (weight_eq_n_iff x).mpr hx
    rw [ite_eq_left hw, ite_eq_left hx]
    simp [coefficient]
  · have hw : weight x ≠ n := fun h ↦ hx ((weight_eq_n_iff x).mp h)
    simp [hw, hx]

/-- Exact endpoint transfer for the engineered square-root weighted path,
derived from the concrete hypercube and the proved Dicke compression. -/
theorem weighted_path_endpoint_amplitude (n : ℕ) (t : ℝ) :
    NormedSpace.exp ((-((t : ℂ) * Complex.I)) • ((4 / (n : ℂ)) • pathMatrix n))
      0 (Fin.last n) =
      (-Complex.I) ^ n * (Real.sin (4 * t / n) : ℂ) ^ n := by
  exact PerfectTransfer.compressed_hypercube_endpoint_amplitude n (pathMatrix n)
    (compression n) hypercube_compression 0 (Fin.last n)
    compression_zero_row compression_one_column t

end
end PC3084.DickeCompression

#print axioms PC3084.DickeCompression.neighbor_weight_sum
#print axioms PC3084.DickeCompression.adjacent_coefficient_recursions
#print axioms PC3084.DickeCompression.hypercube_compression
#print axioms PC3084.DickeCompression.weighted_path_endpoint_amplitude
