import TransferWindow
import TransferIndex
import Mathlib.Analysis.Real.Pi.Bounds

/-! Phase-dependent logarithmic indices with the same fixed microscopic scale. -/

namespace PC3084.Next.PhaseIndex

open PC3084.TransferWindow
open Filter
open scoped Topology

noncomputable section

def rate (θ : ℝ) : ℝ := 8 * cot θ
def cost (θ : ℝ) : ℝ := 2 * (θ * cot θ - Real.log (Real.sin θ))
def chain (θ : ℝ) (m : ℕ) : ℕ :=
  TransferIndex.oddRound (Real.log ((m : ℝ) + 2) / cost θ)
def size (θ : ℝ) (m : ℕ) : ℝ := (chain θ m : ℝ)

lemma sin_pos {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) :
    0 < Real.sin θ :=
  Real.sin_pos_of_pos_of_lt_pi hθ (by linarith [Real.pi_pos])

lemma cos_ge_sin {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) :
    Real.sin θ ≤ Real.cos θ := by
  have hs := Real.sin_le_sin_of_le_of_le_pi_div_two
    (x := θ) (y := Real.pi / 4) (by linarith [Real.pi_pos])
    (by linarith [Real.pi_pos]) hhi
  have hc := Real.cos_le_cos_of_nonneg_of_le_pi hθ.le
    (show Real.pi / 4 ≤ Real.pi by linarith [Real.pi_pos]) hhi
  rw [Real.sin_pi_div_four] at hs
  rw [Real.cos_pi_div_four] at hc
  exact hs.trans hc

lemma cos_pos {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) :
    0 < Real.cos θ := (sin_pos hθ hhi).trans_le (cos_ge_sin hθ hhi)

lemma cot_ge_one {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) :
    1 ≤ cot θ := by
  exact (le_div_iff₀ (sin_pos hθ hhi)).2 (by simpa using cos_ge_sin hθ hhi)

lemma rate_pos {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) :
    0 < rate θ := by
  have := cot_ge_one hθ hhi
  unfold rate
  linarith

/-- A crude uniform lower bound sufficient for fitting every finite system. -/
lemma two_le_cost {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) :
    2 ≤ cost θ := by
  have hs := sin_pos hθ hhi
  have hcs := cos_ge_sin hθ hhi
  have hc := cos_pos hθ hhi
  have hsθ := Real.sin_le hθ.le
  have hlog := Real.log_le_sub_one_of_pos hs
  have hθcot : Real.cos θ ≤ θ * cot θ := by
    unfold cot
    rw [← mul_div_assoc]
    apply (le_div_iff₀ hs).2
    nlinarith
  unfold cost
  linarith

lemma cost_pos {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) :
    0 < cost θ := by linarith [two_le_cost hθ hhi]

lemma chain_pos (θ : ℝ) (m : ℕ) : 0 < chain θ m :=
  TransferIndex.oddRound_positive _

lemma size_pos (θ : ℝ) (m : ℕ) : 0 < size θ m :=
  Nat.cast_pos.mpr (chain_pos θ m)

lemma chain_zero {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) :
    chain θ 0 = 1 := by
  unfold chain TransferIndex.oddRound
  norm_num only [Nat.cast_zero, zero_add]
  have hfloor : ⌊(Real.log 2 / cost θ) / 2⌋₊ = 0 := by
    apply Nat.floor_eq_zero.mpr
    apply (div_lt_iff₀ (by norm_num : (0 : ℝ) < 2)).mpr
    apply (div_lt_iff₀ (cost_pos hθ hhi)).mpr
    have hl := Real.log_le_sub_one_of_pos (by norm_num : (0 : ℝ) < 2)
    nlinarith [two_le_cost hθ hhi]
  rw [hfloor]

theorem chain_le_available_edges {θ : ℝ} (hθ : 0 < θ)
    (hhi : θ ≤ Real.pi / 4) (m : ℕ) : chain θ m ≤ m + 1 := by
  by_cases hm : m = 0
  · subst m
    simp [chain_zero hθ hhi]
  · have hmR : (1 : ℝ) ≤ m := by exact_mod_cast Nat.one_le_iff_ne_zero.mpr hm
    have hlog : 0 ≤ Real.log ((m : ℝ) + 2) := Real.log_nonneg (by linarith)
    have he := (abs_le.mp (TransferIndex.oddRound_error
      (div_nonneg hlog (cost_pos hθ hhi).le))).2
    have hd : Real.log ((m : ℝ) + 2) / cost θ ≤ Real.log ((m : ℝ) + 2) / 2 :=
      div_le_div_of_nonneg_left hlog (by norm_num) (two_le_cost hθ hhi)
    have hl := Real.log_le_sub_one_of_pos (show (0 : ℝ) < (m : ℝ) + 2 by positivity)
    have hbound : (chain θ m : ℝ) ≤ (m : ℝ) + 1 := by
      unfold chain
      linarith
    exact_mod_cast hbound

def endpoint (θ : ℝ) (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) (m : ℕ) : Fin (m + 2) :=
  ⟨chain θ m, by have := chain_le_available_edges hθ hhi m; omega⟩

theorem endpoint_ne_zero (θ : ℝ) (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) (m : ℕ) :
    endpoint θ hθ hhi m ≠ 0 := by
  intro h
  have he := congrArg Fin.val h
  have hp := chain_pos θ m
  simp only [endpoint, Fin.val_zero] at he
  omega

lemma size_tendsto {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) :
    Tendsto (size θ) atTop atTop :=
  TransferIndex.odd_log_index_tendsto (cost_pos hθ hhi)

end
end PC3084.Next.PhaseIndex

#print axioms PC3084.Next.PhaseIndex.two_le_cost
#print axioms PC3084.Next.PhaseIndex.chain_le_available_edges
