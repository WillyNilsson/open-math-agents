import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Algebra.Order.Floor.Semiring
import Mathlib.Order.Filter.AtTopBot.Field
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.NormNum

/-!
# Integer indexing and the inverse-system-size prefactor

These are arithmetic and asymptotic lemmas for the transfer construction. They do
not define a physical Hamiltonian or prove the official challenge target.
-/

open Filter
open scoped Topology

namespace PC3084.TransferIndex

noncomputable section

def oddRound (x : ℝ) : ℕ := 2 * ⌊x / 2⌋₊ + 1

theorem oddRound_positive (x : ℝ) : 0 < oddRound x := by
  exact Nat.zero_lt_succ _

theorem oddRound_odd (x : ℝ) : Odd (oddRound x) := by
  exact ⟨⌊x / 2⌋₊, rfl⟩

theorem oddRound_error {x : ℝ} (hx : 0 ≤ x) :
    |(oddRound x : ℝ) - x| ≤ 1 := by
  have h₁ := Nat.floor_le (show 0 ≤ x / 2 by positivity)
  have h₂ := Nat.lt_floor_add_one (x / 2)
  simp only [oddRound, Nat.cast_add, Nat.cast_mul, Nat.cast_ofNat]
  exact abs_le.mpr ⟨by linarith, by linarith⟩

/-- Rounding to an odd chain length changes the inverse-N prefactor only by
fixed multiplicative factors `exp(±c)`. -/
theorem inverse_size_prefactor (N c : ℝ) (hN : 1 ≤ N) (hc : 0 < c) :
    4 * Real.exp (-c) / N ≤ 4 * Real.exp (-c * (oddRound (Real.log N / c) : ℝ)) ∧
    4 * Real.exp (-c * (oddRound (Real.log N / c) : ℝ)) ≤ 4 * Real.exp c / N := by
  have hNpos : 0 < N := by linarith
  have hl := Real.log_nonneg hN
  have he := oddRound_error (show 0 ≤ Real.log N / c from div_nonneg hl hc.le)
  obtain ⟨hel, her⟩ := abs_le.mp he
  have hcancel : c * (Real.log N / c) = Real.log N := by field_simp
  have hlo : -c - Real.log N ≤ -c * (oddRound (Real.log N / c) : ℝ) := by
    have := mul_le_mul_of_nonneg_left her hc.le
    nlinarith
  have hhi : -c * (oddRound (Real.log N / c) : ℝ) ≤ c - Real.log N := by
    have := mul_le_mul_of_nonneg_left hel hc.le
    nlinarith
  have helo := Real.exp_le_exp.mpr hlo
  have hehi := Real.exp_le_exp.mpr hhi
  rw [Real.exp_sub, Real.exp_log hNpos] at helo hehi
  constructor
  · simpa only [mul_div_assoc] using
      mul_le_mul_of_nonneg_left helo (by norm_num : (0 : ℝ) ≤ 4)
  · simpa only [mul_div_assoc] using
      mul_le_mul_of_nonneg_left hehi (by norm_num : (0 : ℝ) ≤ 4)

theorem oddRound_tendsto :
    Tendsto (fun x : ℝ ↦ (oddRound x : ℝ)) atTop atTop := by
  apply tendsto_atTop.2
  intro b
  filter_upwards [eventually_ge_atTop (max 0 (b + 1))] with x hx
  have hx0 : 0 ≤ x := (le_max_left _ _).trans hx
  have hxb : b + 1 ≤ x := (le_max_right _ _).trans hx
  have he := (abs_le.mp (oddRound_error hx0)).1
  linarith

/-- The actual index used for the experiment with `N=m+2` diverges. -/
theorem odd_log_index_tendsto {c : ℝ} (hc : 0 < c) :
    Tendsto (fun m : ℕ ↦ (oddRound (Real.log ((m : ℝ) + 2) / c) : ℝ))
      atTop atTop := by
  have hN : Tendsto (fun m : ℕ ↦ (m : ℝ) + 2) atTop atTop :=
    tendsto_atTop_mono (fun m ↦ by linarith : ∀ m : ℕ, (m : ℝ) ≤ (m : ℝ) + 2)
      tendsto_natCast_atTop_atTop
  exact oddRound_tendsto.comp ((Real.tendsto_log_atTop.comp hN).atTop_div_const hc)

end

end PC3084.TransferIndex

#print axioms PC3084.TransferIndex.oddRound_error
#print axioms PC3084.TransferIndex.inverse_size_prefactor
#print axioms PC3084.TransferIndex.oddRound_tendsto
#print axioms PC3084.TransferIndex.odd_log_index_tendsto
