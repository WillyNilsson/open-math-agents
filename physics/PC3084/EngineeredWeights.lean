import ChainMatrix
import PerfectTransfer
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Algebra.Ring.Parity

/-!
# Bounded engineered chain couplings and scalar endpoint consequences

Natural-number subtraction makes the couplings identically zero outside the
active edges `k < n`, including in a larger chain with spectator sites.
-/

open scoped BigOperators
open PC3084.QubitTensor

namespace PC3084.EngineeredWeights

noncomputable section

/-- The unscaled square-root coupling. Its value is zero for `n ≤ k`. -/
def edgeWeight (n k : ℕ) : ℝ := Real.sqrt (((k + 1) * (n - k) : ℕ) : ℝ)

/-- The physical coupling, with the time scale normalized by `4/n`. -/
def coupling (n k : ℕ) : ℝ := 4 * edgeWeight n k / (n : ℝ)

/-- Couplings on N edges, of which only the first n can be active. -/
def weights {N : ℕ} (n : ℕ) : Fin N → ℝ := fun k => coupling n k.val

@[simp] theorem edgeWeight_zero_of_le {n k : ℕ} (h : n ≤ k) : edgeWeight n k = 0 := by
  simp [edgeWeight, Nat.sub_eq_zero_of_le h]

@[simp] theorem coupling_zero_of_le {n k : ℕ} (h : n ≤ k) : coupling n k = 0 := by
  simp [coupling, edgeWeight_zero_of_le h]

theorem coupling_nonneg (n k : ℕ) : 0 ≤ coupling n k := by
  unfold coupling edgeWeight
  positivity

theorem edgeWeight_le {n k : ℕ} (hk : k < n) : edgeWeight n k ≤ (n : ℝ) := by
  have ha : ((k + 1 : ℕ) : ℝ) ≤ (n : ℝ) := by exact_mod_cast hk
  have hb : ((n - k : ℕ) : ℝ) ≤ (n : ℝ) := by exact_mod_cast Nat.sub_le n k
  have hprod : (((k + 1) * (n - k) : ℕ) : ℝ) ≤ (n : ℝ) ^ 2 := by
    simpa only [Nat.cast_mul, pow_two] using
      mul_le_mul ha hb (by positivity : (0 : ℝ) ≤ ((n - k : ℕ) : ℝ))
        (by positivity : (0 : ℝ) ≤ (n : ℝ))
  exact Real.sqrt_le_iff.mpr ⟨by positivity, hprod⟩

/-- Uniform microscopic coupling bound, also valid for n=0. -/
theorem coupling_le_four (n k : ℕ) : coupling n k ≤ 4 := by
  by_cases hk : k < n
  · have hn : (0 : ℝ) < (n : ℝ) := by exact_mod_cast (Nat.zero_le k).trans_lt hk
    apply (div_le_iff₀ hn).mpr
    have hs := edgeWeight_le hk
    nlinarith
  · simp [coupling_zero_of_le (Nat.le_of_not_gt hk)]

theorem abs_coupling_le_four (n k : ℕ) : |coupling n k| ≤ 4 := by
  rw [abs_of_nonneg (coupling_nonneg n k)]
  exact coupling_le_four n k

theorem weights_bound {N : ℕ} (n : ℕ) (k : Fin N) : |weights n k| ≤ 4 :=
  abs_coupling_le_four n k.val

theorem weights_nonzero_before {N : ℕ} (n : ℕ) (k : Fin N)
    (h : weights n k ≠ 0) : k.val < n := by
  by_contra hn
  exact h (coupling_zero_of_le (Nat.le_of_not_gt hn))

/-- Every nonzero edge ends at or before the active endpoint. -/
theorem weights_support_endpoint {N n : ℕ} (hn : n ≤ N) (k : Fin N)
    (h : weights n k ≠ 0) : k.succ ≤ (⟨n, Nat.lt_succ_of_le hn⟩ : Fin (N + 1)) := by
  exact Nat.succ_le_of_lt (weights_nonzero_before n k h)

/-- The real tridiagonal square-root kernel, extended by zeros to all spectator sites. -/
def kernel (n N : ℕ) : Matrix (Fin (N + 1)) (Fin (N + 1)) ℂ := fun a b =>
  if a.val + 1 = b.val then (edgeWeight n a.val : ℂ)
  else if b.val + 1 = a.val then (edgeWeight n b.val : ℂ)
  else 0

private theorem upper_diagonal_apply {N : ℕ} (f : ℕ → ℝ)
    (a b : Fin (N + 1)) :
    (∑ k : Fin N, Matrix.single k.castSucc k.succ (f k.val : ℂ)) a b =
      if a.val + 1 = b.val then (f a.val : ℂ) else 0 := by
  rw [Matrix.sum_apply]
  by_cases hab : a.val + 1 = b.val
  · let k : Fin N := ⟨a.val, by omega⟩
    have ha : k.castSucc = a := Fin.ext rfl
    have hb : k.succ = b := Fin.ext hab
    rw [ite_eq_left hab]
    calc
      (∑ l : Fin N, Matrix.single l.castSucc l.succ (f l.val : ℂ) a b) =
          Matrix.single k.castSucc k.succ (f k.val : ℂ) a b := by
        apply Fintype.sum_eq_single k
        intro l hl
        have hne : a ≠ l.castSucc := by
          intro hal
          apply hl
          apply Fin.ext
          exact (congrArg Fin.val hal).symm
        simp [Matrix.single_apply, hne, Ne.symm]
      _ = (f a.val : ℂ) := by simp [ha, hb, Matrix.single_apply, k]
  · rw [ite_eq_right hab]
    apply Finset.sum_eq_zero
    intro k hk
    have hne : ¬(k.castSucc = a ∧ k.succ = b) := by
      rintro ⟨rfl, rfl⟩
      exact hab rfl
    simp [Matrix.single_apply, hne, Ne.symm]

/-- Entrywise form of the matrix-unit coefficient construction. -/
theorem coefficient_apply_nat {N : ℕ} (f : ℕ → ℝ) (a b : Fin (N + 1)) :
    ChainMatrix.coefficient (fun k : Fin N => f k.val) a b =
      if a.val + 1 = b.val then (f a.val : ℂ)
      else if b.val + 1 = a.val then (f b.val : ℂ) else 0 := by
  have hu := upper_diagonal_apply f a b
  have hl := upper_diagonal_apply f b a
  simp only [Matrix.sum_apply, Matrix.single_apply] at hu hl
  unfold ChainMatrix.coefficient
  simp only [Matrix.sum_apply, Matrix.add_apply, Finset.sum_add_distrib,
    Matrix.single_apply]
  rw [hu]
  have he : (∑ k : Fin N, if k.succ = a ∧ k.castSucc = b then (f k.val : ℂ) else 0) =
      if b.val + 1 = a.val then (f b.val : ℂ) else 0 := by
    simpa only [and_comm] using hl
  rw [he]
  by_cases hab : a.val + 1 = b.val
  · have hba : ¬b.val + 1 = a.val := by omega
    simp [hab, hba]
  · simp [hab]

/-- The concrete matrix-unit chain is exactly the scaled square-root kernel. -/
theorem coefficient_weights_eq (N n : ℕ) :
    ChainMatrix.coefficient (weights (N := N) n) = (4 / (n : ℂ)) • kernel n N := by
  ext a b
  rw [show weights (N := N) n = (fun k : Fin N => coupling n k.val) from rfl,
    coefficient_apply_nat]
  simp only [kernel, Matrix.smul_apply, smul_eq_mul]
  split_ifs <;> simp only [coupling, Complex.ofReal_div, Complex.ofReal_mul,
    Complex.ofReal_ofNat, Complex.ofReal_natCast, mul_zero] <;> ring

end
end PC3084.EngineeredWeights

#print axioms PC3084.EngineeredWeights.weights_bound
#print axioms PC3084.EngineeredWeights.weights_support_endpoint
#print axioms PC3084.EngineeredWeights.coefficient_apply_nat
#print axioms PC3084.EngineeredWeights.coefficient_weights_eq
