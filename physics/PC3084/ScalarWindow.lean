import TransferWindow
import TransferIndex
import Mathlib.Analysis.SpecialFunctions.Pow.Asymptotics
import Mathlib.Analysis.SpecificLimits.Basic

/-!
# A complete scalar exponential window

This file assembles the explicit sine-power function into the quantitative window
conditions. It does not show that `Family.correlator` of the official Hamiltonian
model equals this function. That quantum-model bridge remains unformalized.
-/

open Filter Set
open scoped Topology

namespace PC3084.ScalarWindow

noncomputable section

def cost : ℝ := Real.log 2 + Real.pi / 2
def chain (m : ℕ) : ℕ := TransferIndex.oddRound (Real.log ((m : ℝ) + 2) / cost)
def size (m : ℕ) : ℝ := (chain m : ℝ)
def center (m : ℕ) : ℝ := size m * Real.pi / 16
def width (m : ℕ) : ℝ := (size m) ^ (1 / 4 : ℝ) / 4
def left (m : ℕ) : ℝ := center m - width m
def right (m : ℕ) : ℝ := center m + width m
def prefactor (m : ℕ) : ℝ := 4 * Real.exp (-cost * size m)
def response (m : ℕ) (t : ℝ) : ℝ := 4 * Real.sin (4 * t / size m) ^ (2 * chain m)

lemma cost_pos : 0 < cost := by
  have hl : 0 < Real.log 2 := Real.log_pos (by norm_num)
  dsimp [cost]
  linarith [Real.pi_pos]

lemma chain_pos (m : ℕ) : 0 < chain m := TransferIndex.oddRound_positive _

lemma size_pos (m : ℕ) : 0 < size m := Nat.cast_pos.mpr (chain_pos m)

lemma width_nonneg (m : ℕ) : 0 ≤ width m := by
  unfold width
  exact div_nonneg (Real.rpow_nonneg (size_pos m).le _) (by norm_num)

lemma size_tendsto : Tendsto size atTop atTop :=
  TransferIndex.odd_log_index_tendsto cost_pos

lemma chain_tendsto : Tendsto chain atTop atTop :=
  tendsto_natCast_atTop_iff.mp size_tendsto

lemma width_tendsto : Tendsto width atTop atTop := by
  exact ((tendsto_rpow_atTop (by norm_num : (0 : ℝ) < 1 / 4)).comp size_tendsto).atTop_div_const
    (by norm_num : (0 : ℝ) < 4)

lemma width_ratio (m : ℕ) : width m / size m = (size m) ^ (-(3 / 4 : ℝ)) / 4 := by
  have hp := size_pos m
  have hr := Real.rpow_sub_one hp.ne' (1 / 4 : ℝ)
  norm_num at hr
  dsimp [width]
  rw [hr]
  ring

lemma width_square_ratio (m : ℕ) : width m ^ 2 / size m = (size m) ^ (-(1 / 2 : ℝ)) / 16 := by
  have hp := size_pos m
  have hsq : ((size m) ^ (1 / 4 : ℝ)) ^ 2 = (size m) ^ (1 / 2 : ℝ) := by
    have h := Real.rpow_mul_natCast hp.le (1 / 4 : ℝ) 2
    norm_num at h
    exact h.symm
  have hr := Real.rpow_sub_one hp.ne' (1 / 2 : ℝ)
  norm_num at hr
  dsimp [width]
  rw [div_pow, hsq, hr]
  ring

lemma width_ratio_tendsto : Tendsto (fun m ↦ width m / size m) atTop (𝓝 0) := by
  have h := ((tendsto_rpow_neg_atTop (by norm_num : (0 : ℝ) < 3 / 4)).comp size_tendsto).div_const 4
  simpa only [zero_div, width_ratio, Function.comp_def] using h

lemma width_square_ratio_tendsto : Tendsto (fun m ↦ width m ^ 2 / size m) atTop (𝓝 0) := by
  have h := ((tendsto_rpow_neg_atTop (by norm_num : (0 : ℝ) < 1 / 2)).comp size_tendsto).div_const 16
  simpa only [zero_div, width_square_ratio, Function.comp_def] using h

theorem prefactor_bounds (m : ℕ) :
    (4 * Real.exp (-cost)) / ((m : ℝ) + 2) ≤ prefactor m ∧
      prefactor m ≤ (4 * Real.exp cost) / ((m : ℝ) + 2) := by
  exact TransferIndex.inverse_size_prefactor ((m : ℝ) + 2) cost
    (by have := Nat.cast_nonneg (α := ℝ) m; linarith) cost_pos

theorem window_length_tendsto : Tendsto (fun m ↦ right m - left m) atTop atTop := by
  have h := width_tendsto.const_mul_atTop (by norm_num : (0 : ℝ) < 2)
  convert h using 1
  ext m
  dsimp [right, left]
  ring

theorem microscopic_cutoff : ∀ᶠ m in atTop, 1 ≤ left m ∧ left m ≤ right m := by
  have hsmall : ∀ᶠ m in atTop, width m / size m < Real.pi / 32 :=
    (tendsto_order.1 width_ratio_tendsto).2 _ (by positivity)
  have hlarge : ∀ᶠ m in atTop, 1 ≤ size m * (Real.pi / 32) :=
    (size_tendsto.atTop_mul_const (by positivity : 0 < Real.pi / 32)).eventually
      (eventually_ge_atTop 1)
  filter_upwards [hsmall, hlarge] with m hs hl
  have hw := (div_lt_iff₀ (size_pos m)).mp hs
  have hw0 := width_nonneg m
  dsimp [left, right, center]
  constructor <;> nlinarith

lemma phase_bound : ∀ᶠ m in atTop, |(4 : ℝ)| * width m / size m ≤ Real.pi / 12 := by
  have hlim : Tendsto (fun m ↦ 4 * width m / size m) atTop (𝓝 0) := by
    simpa only [mul_zero, mul_div_assoc] using width_ratio_tendsto.const_mul 4
  have hsmall := (tendsto_order.1 hlim).2 (Real.pi / 12) (by positivity)
  filter_upwards [hsmall] with m hm
  norm_num only [abs_of_pos (by norm_num : (0 : ℝ) < 4)]
  exact hm.le

lemma center_amplitude (m : ℕ) :
    prefactor m * Real.exp (8 * center m) = 4 * (1 / 2 : ℝ) ^ chain m := by
  unfold prefactor
  rw [mul_assoc, ← Real.exp_add]
  have heq : -cost * size m + 8 * center m = size m * (-Real.log 2) := by
    dsimp [cost, center]
    ring
  rw [heq]
  dsimp [size]
  rw [Real.exp_nat_mul, Real.exp_neg, Real.exp_log (by norm_num : (0 : ℝ) < 2)]
  norm_num

lemma reference_identity (m : ℕ) (s : ℝ) :
    prefactor m * Real.exp (8 * (center m + s)) =
      4 * ((1 / 2 : ℝ) ^ chain m * Real.exp (8 * s)) := by
  rw [mul_add, Real.exp_add, ← mul_assoc, center_amplitude]
  ring

lemma angle_identity (m : ℕ) (s : ℝ) :
    4 * (center m + s) / size m = Real.pi / 4 + 4 * s / size m := by
  have hn := (size_pos m).ne'
  dsimp [center]
  field_simp
  ring

lemma offset_bound {m : ℕ} {t : ℝ} (ht : t ∈ Icc (left m) (right m)) :
    |t - center m| ≤ width m := by
  dsimp [left, right] at ht
  exact abs_le.mpr ⟨by linarith [ht.1], by linarith [ht.2]⟩

theorem relative_fit :
    ∀ ε > 0, ∀ᶠ m in atTop, ∀ t ∈ Icc (left m) (right m),
      |response m t - prefactor m * Real.exp (8 * t)| ≤
        ε * (prefactor m * Real.exp (8 * t)) := by
  have hfit := TransferWindow.sin_power_uniform_relative_limit chain width 4
    (Filter.Eventually.of_forall chain_pos) (Filter.Eventually.of_forall width_nonneg)
    phase_bound width_square_ratio_tendsto
  intro ε hε
  filter_upwards [hfit ε hε] with m hm
  intro t ht
  have hu := offset_bound ht
  have h := hm (t - center m) hu
  have hbase : 0 < (1 / 2 : ℝ) ^ chain m * Real.exp (8 * (t - center m)) := by positivity
  norm_num only [show (2 : ℝ) * 4 = 8 by norm_num] at h
  rw [div_sub_one hbase.ne', abs_div, abs_of_pos hbase] at h
  have he := (div_le_iff₀ hbase).mp h
  have href := reference_identity m (t - center m)
  have hang := angle_identity m (t - center m)
  have htime : center m + (t - center m) = t := by ring
  rw [htime] at href hang
  rw [href, response, hang]
  rw [← mul_sub, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 4)]
  dsimp only [size]
  nlinarith

lemma geometric_base : 0 ≤ Real.sin (Real.pi / 3) ∧ Real.sin (Real.pi / 3) < 1 := by
  constructor
  · exact (Real.sin_pos_of_pos_of_lt_pi (by positivity) (by linarith [Real.pi_pos])).le
  · have h := Real.sin_lt_sin_of_lt_of_le_pi_div_two
      (x := Real.pi / 3) (y := Real.pi / 2)
      (by linarith [Real.pi_pos]) le_rfl (by linarith [Real.pi_pos])
    simpa only [Real.sin_pi_div_two] using h

lemma geometric_bound (m : ℕ)
    (hm : |(4 : ℝ)| * width m / size m ≤ Real.pi / 12)
    {t : ℝ} (ht : t ∈ Icc (left m) (right m)) :
    |response m t| ≤ 4 * (Real.sin (Real.pi / 3) ^ 2) ^ chain m := by
  have hu := offset_bound ht
  have hsmall : |4 * (t - center m) / size m| ≤ Real.pi / 12 := by
    rw [abs_div, abs_mul, abs_of_pos (size_pos m)]
    exact (div_le_div_of_nonneg_right
      (mul_le_mul_of_nonneg_left hu (abs_nonneg (4 : ℝ))) (size_pos m).le).trans hm
  have ha := TransferWindow.angle_mem_of_small_shift hsmall
  have hang := angle_identity m (t - center m)
  have htime : center m + (t - center m) = t := by ring
  rw [htime] at hang
  rw [← hang] at ha
  have hs0 : 0 ≤ Real.sin (4 * t / size m) := by
    have := TransferWindow.sin_lower ha
    linarith
  have hsle : Real.sin (4 * t / size m) ≤ Real.sin (Real.pi / 3) := by
    apply Real.sin_le_sin_of_le_of_le_pi_div_two
    · have h := ha.1
      linarith [Real.pi_pos]
    · linarith [Real.pi_pos]
    · exact ha.2
  have hp := pow_le_pow_left₀ hs0 hsle (2 * chain m)
  have hr0 : 0 ≤ response m t := mul_nonneg (by norm_num) (pow_nonneg hs0 _)
  rw [abs_of_nonneg hr0, response]
  calc
    4 * Real.sin (4 * t / size m) ^ (2 * chain m) ≤
        4 * Real.sin (Real.pi / 3) ^ (2 * chain m) := by linarith
    _ = 4 * (Real.sin (Real.pi / 3) ^ 2) ^ chain m := by rw [pow_mul]

theorem uniformly_small :
    ∀ ε > 0, ∀ᶠ m in atTop, ∀ t ∈ Icc (left m) (right m), |response m t| ≤ ε := by
  have hq0 : 0 ≤ Real.sin (Real.pi / 3) ^ 2 := sq_nonneg _
  have hqlt : Real.sin (Real.pi / 3) ^ 2 < 1 := by
    obtain ⟨hl, hr⟩ := geometric_base
    nlinarith
  have hlim : Tendsto (fun m ↦ 4 * (Real.sin (Real.pi / 3) ^ 2) ^ chain m) atTop (𝓝 0) := by
    have h := ((tendsto_pow_atTop_nhds_zero_of_lt_one hq0 hqlt).comp chain_tendsto).const_mul 4
    simpa only [mul_zero, Function.comp_def] using h
  intro ε hε
  have hsmall := (tendsto_order.1 hlim).2 ε hε
  filter_upwards [phase_bound, hsmall] with m hm hs
  intro t ht
  exact (geometric_bound m hm ht).trans hs.le

/-- The scalar profile satisfies every quantitative condition in the registered
early-window predicate, with explicit prefactor and endpoints. This theorem does
not identify that scalar profile with a Hamiltonian family's correlator. -/
theorem complete_scalar_window :
    (0 : ℝ) < 8 ∧
    (∃ c₁ c₂ : ℝ, 0 < c₁ ∧ 0 < c₂ ∧
      ∀ᶠ (m : ℕ) in atTop, c₁ / ((m : ℝ) + 2) ≤ prefactor m ∧
        prefactor m ≤ c₂ / ((m : ℝ) + 2)) ∧
    (∃ t₀ : ℝ, 0 < t₀ ∧ ∀ᶠ m in atTop, t₀ ≤ left m ∧ left m ≤ right m) ∧
    Tendsto (fun m ↦ right m - left m) atTop atTop ∧
    (∀ ε > 0, ∀ᶠ m in atTop, ∀ t ∈ Icc (left m) (right m),
      |response m t - prefactor m * Real.exp (8 * t)| ≤
        ε * (prefactor m * Real.exp (8 * t)) ∧ |response m t| ≤ ε) := by
  refine ⟨by norm_num, ?_, ?_, window_length_tendsto, ?_⟩
  · refine ⟨4 * Real.exp (-cost), 4 * Real.exp cost, by positivity, by positivity, ?_⟩
    exact Filter.Eventually.of_forall prefactor_bounds
  · exact ⟨1, by norm_num, microscopic_cutoff⟩
  · intro ε hε
    filter_upwards [relative_fit ε hε, uniformly_small ε hε] with m hf hs
    intro t ht
    exact ⟨hf t ht, hs t ht⟩

end

end PC3084.ScalarWindow

#print axioms PC3084.ScalarWindow.complete_scalar_window
