import ScalarWindow
import Mathlib.Analysis.Real.Pi.Bounds

/-! # The chosen logarithmic active chain fits inside every experiment -/

namespace PC3084.ChainIndexFit

open PC3084.ScalarWindow

theorem two_lt_cost : 2 < cost := by
  have hl := Real.one_sub_inv_le_log_of_pos (by norm_num : (0 : ℝ) < 2)
  norm_num at hl
  unfold cost
  linarith [Real.pi_gt_three]

theorem chain_zero : chain 0 = 1 := by
  unfold chain TransferIndex.oddRound
  norm_num only [Nat.cast_zero, zero_add]
  have hfloor : ⌊(Real.log 2 / cost) / 2⌋₊ = 0 := by
    apply Nat.floor_eq_zero.mpr
    apply (div_lt_iff₀ (by norm_num : (0 : ℝ) < 2)).mpr
    apply (div_lt_iff₀ cost_pos).mpr
    have hl := Real.log_le_sub_one_of_pos (by norm_num : (0 : ℝ) < 2)
    nlinarith [two_lt_cost]
  rw [hfloor]

/-- No exceptional small-system definition is needed for fitting the active
chain: its positive odd separation is at most the available number of edges. -/
theorem chain_le_available_edges (m : ℕ) : chain m ≤ m + 1 := by
  by_cases hm : m = 0
  · subst m
    simp [chain_zero]
  · have hmR : (1 : ℝ) ≤ m := by exact_mod_cast Nat.one_le_iff_ne_zero.mpr hm
    have hlog : 0 ≤ Real.log ((m : ℝ) + 2) := Real.log_nonneg (by linarith)
    have he := (abs_le.mp (TransferIndex.oddRound_error
      (div_nonneg hlog cost_pos.le))).2
    have hd : Real.log ((m : ℝ) + 2) / cost ≤ Real.log ((m : ℝ) + 2) / 2 :=
      div_le_div_of_nonneg_left hlog (by norm_num) two_lt_cost.le
    have hl := Real.log_le_sub_one_of_pos (show (0 : ℝ) < (m : ℝ) + 2 by positivity)
    have hbound : (chain m : ℝ) ≤ (m : ℝ) + 1 := by
      unfold chain
      linarith
    exact_mod_cast hbound

noncomputable def endpoint (m : ℕ) : Fin (m + 2) :=
  ⟨chain m, by have := chain_le_available_edges m; omega⟩

theorem endpoint_ne_zero (m : ℕ) : endpoint m ≠ 0 := by
  intro h
  have he := congrArg Fin.val h
  have hp := chain_pos m
  simp only [endpoint, Fin.val_zero] at he
  omega

end PC3084.ChainIndexFit

#print axioms PC3084.ChainIndexFit.chain_le_available_edges
#print axioms PC3084.ChainIndexFit.endpoint_ne_zero
