import PhaseAnalytic
import PhaseIndex
import Mathlib.Analysis.SpecialFunctions.Pow.Asymptotics
import Mathlib.Analysis.SpecificLimits.Basic

/-! Complete phase-dependent windows at unchanged microscopic coupling scale. -/

open Filter Set
open scoped Topology
open PC3084.TransferWindow PC3084.Next.PhaseIndex

namespace PC3084.Next.PhaseWindow

noncomputable section

def center (θ : ℝ) (m : ℕ) : ℝ := size θ m * θ / 4
def width (θ : ℝ) (m : ℕ) : ℝ := (size θ m) ^ (1 / 4 : ℝ) / 4
def left (θ : ℝ) (m : ℕ) : ℝ := center θ m - width θ m
def right (θ : ℝ) (m : ℕ) : ℝ := center θ m + width θ m
def prefactor (θ : ℝ) (m : ℕ) : ℝ := 4 * Real.exp (-cost θ * size θ m)
def response (θ : ℝ) (m : ℕ) (t : ℝ) : ℝ :=
  4 * Real.sin (4 * t / size θ m) ^ (2 * chain θ m)

lemma width_nonneg (θ : ℝ) (m : ℕ) : 0 ≤ width θ m := by
  unfold width
  exact div_nonneg (Real.rpow_nonneg (size_pos θ m).le _) (by norm_num)

lemma chain_tendsto {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) :
    Tendsto (chain θ) atTop atTop :=
  tendsto_natCast_atTop_iff.mp (size_tendsto hθ hhi)

lemma width_tendsto {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) :
    Tendsto (width θ) atTop atTop := by
  exact ((tendsto_rpow_atTop (by norm_num : (0 : ℝ) < 1 / 4)).comp
    (size_tendsto hθ hhi)).atTop_div_const (by norm_num : (0 : ℝ) < 4)

lemma width_ratio (θ : ℝ) (m : ℕ) :
    width θ m / size θ m = (size θ m) ^ (-(3 / 4 : ℝ)) / 4 := by
  have hr := Real.rpow_sub_one (size_pos θ m).ne' (1 / 4 : ℝ)
  norm_num at hr
  dsimp [width]
  rw [hr]
  ring

lemma width_square_ratio (θ : ℝ) (m : ℕ) :
    width θ m ^ 2 / size θ m = (size θ m) ^ (-(1 / 2 : ℝ)) / 16 := by
  have hp := size_pos θ m
  have hsq : ((size θ m) ^ (1 / 4 : ℝ)) ^ 2 = (size θ m) ^ (1 / 2 : ℝ) := by
    have h := Real.rpow_mul_natCast hp.le (1 / 4 : ℝ) 2
    norm_num at h
    exact h.symm
  have hr := Real.rpow_sub_one hp.ne' (1 / 2 : ℝ)
  norm_num at hr
  dsimp [width]
  rw [div_pow, hsq, hr]
  ring

lemma width_ratio_tendsto {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) :
    Tendsto (fun m ↦ width θ m / size θ m) atTop (𝓝 0) := by
  have h := ((tendsto_rpow_neg_atTop (by norm_num : (0 : ℝ) < 3 / 4)).comp
    (size_tendsto hθ hhi)).div_const 4
  simpa only [zero_div, width_ratio, Function.comp_def] using h

lemma width_square_ratio_tendsto {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) :
    Tendsto (fun m ↦ width θ m ^ 2 / size θ m) atTop (𝓝 0) := by
  have h := ((tendsto_rpow_neg_atTop (by norm_num : (0 : ℝ) < 1 / 2)).comp
    (size_tendsto hθ hhi)).div_const 16
  simpa only [zero_div, width_square_ratio, Function.comp_def] using h

theorem prefactor_bounds {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) (m : ℕ) :
    (4 * Real.exp (-cost θ)) / ((m : ℝ) + 2) ≤ prefactor θ m ∧
      prefactor θ m ≤ (4 * Real.exp (cost θ)) / ((m : ℝ) + 2) := by
  exact TransferIndex.inverse_size_prefactor ((m : ℝ) + 2) (cost θ)
    (by have := Nat.cast_nonneg (α := ℝ) m; linarith) (cost_pos hθ hhi)

theorem window_length_tendsto {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) :
    Tendsto (fun m ↦ right θ m - left θ m) atTop atTop := by
  have h := (width_tendsto hθ hhi).const_mul_atTop (by norm_num : (0 : ℝ) < 2)
  convert h using 1
  ext m
  dsimp [right, left]
  ring

theorem microscopic_cutoff {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) :
    ∀ᶠ m in atTop, 1 ≤ left θ m ∧ left θ m ≤ right θ m := by
  have hsmall : ∀ᶠ m in atTop, width θ m / size θ m < θ / 8 :=
    (tendsto_order.1 (width_ratio_tendsto hθ hhi)).2 _ (by positivity)
  have hlarge : ∀ᶠ m in atTop, 1 ≤ size θ m * (θ / 8) :=
    ((size_tendsto hθ hhi).atTop_mul_const (by positivity : 0 < θ / 8)).eventually
      (eventually_ge_atTop 1)
  filter_upwards [hsmall, hlarge] with m hs hl
  have hw := (div_lt_iff₀ (size_pos θ m)).mp hs
  have hw0 := width_nonneg θ m
  dsimp [left, right, center]
  constructor <;> nlinarith

lemma phase_bound {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) :
    ∀ᶠ m in atTop, |(4 : ℝ)| * width θ m / size θ m ≤ θ / 2 := by
  have hlim : Tendsto (fun m ↦ 4 * width θ m / size θ m) atTop (𝓝 0) := by
    simpa only [mul_zero, mul_div_assoc] using (width_ratio_tendsto hθ hhi).const_mul 4
  have hsmall := (tendsto_order.1 hlim).2 (θ / 2) (by positivity)
  filter_upwards [hsmall] with m hm
  norm_num only [abs_of_pos (by norm_num : (0 : ℝ) < 4)]
  exact hm.le

lemma center_amplitude {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) (m : ℕ) :
    prefactor θ m * Real.exp (rate θ * center θ m) =
      4 * Real.sin θ ^ (2 * chain θ m) := by
  unfold prefactor
  rw [mul_assoc, ← Real.exp_add]
  have heq : -cost θ * size θ m + rate θ * center θ m =
      2 * size θ m * Real.log (Real.sin θ) := by
    dsimp [cost, rate, center]
    ring
  rw [heq]
  have hcast : 2 * size θ m = ((2 * chain θ m : ℕ) : ℝ) := by
    simp [size]
  rw [hcast, Real.exp_nat_mul, Real.exp_log (PhaseIndex.sin_pos hθ hhi)]

lemma reference_identity {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) (m : ℕ) (s : ℝ) :
    prefactor θ m * Real.exp (rate θ * (center θ m + s)) =
      4 * (Real.sin θ ^ (2 * chain θ m) * Real.exp (rate θ * s)) := by
  rw [mul_add, Real.exp_add, ← mul_assoc, center_amplitude hθ hhi]
  ring

lemma angle_identity (θ : ℝ) (m : ℕ) (s : ℝ) :
    4 * (center θ m + s) / size θ m = θ + 4 * s / size θ m := by
  have hn := (size_pos θ m).ne'
  dsimp [center]
  field_simp

lemma offset_bound {θ : ℝ} {m : ℕ} {t : ℝ}
    (ht : t ∈ Icc (left θ m) (right θ m)) : |t - center θ m| ≤ width θ m := by
  dsimp [left, right] at ht
  exact abs_le.mpr ⟨by linarith [ht.1], by linarith [ht.2]⟩

theorem relative_fit {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) :
    ∀ ε > 0, ∀ᶠ m in atTop, ∀ t ∈ Icc (left θ m) (right θ m),
      |response θ m t - prefactor θ m * Real.exp (rate θ * t)| ≤
        ε * (prefactor θ m * Real.exp (rate θ * t)) := by
  have hfit := PhaseAnalytic.sin_power_uniform_relative_limit θ 4 hθ hhi (chain θ) (width θ)
    (Filter.Eventually.of_forall (chain_pos θ)) (Filter.Eventually.of_forall (width_nonneg θ))
    (phase_bound hθ hhi) (width_square_ratio_tendsto hθ hhi)
  intro ε hε
  filter_upwards [hfit ε hε] with m hm
  intro t ht
  have hu := offset_bound ht
  have h := hm (t - center θ m) hu
  norm_num only [show (2 : ℝ) * 4 = 8 by norm_num] at h
  have hbase : 0 < Real.sin θ ^ (2 * chain θ m) *
      Real.exp (rate θ * (t - center θ m)) := by
    exact mul_pos (pow_pos (PhaseIndex.sin_pos hθ hhi) _) (Real.exp_pos _)
  change |Real.sin (θ + 4 * (t - center θ m) / size θ m) ^ (2 * chain θ m) /
    (Real.sin θ ^ (2 * chain θ m) * Real.exp (rate θ * (t - center θ m))) - 1| ≤ ε at h
  rw [div_sub_one hbase.ne', abs_div, abs_of_pos hbase] at h
  have he := (div_le_iff₀ hbase).mp h
  have href := reference_identity hθ hhi m (t - center θ m)
  have hang := angle_identity θ m (t - center θ m)
  have htime : center θ m + (t - center θ m) = t := by ring
  rw [htime] at href hang
  rw [href, response, hang]
  rw [← mul_sub, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 4)]
  nlinarith

lemma geometric_base {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) :
    0 ≤ Real.sin (3 * θ / 2) ∧ Real.sin (3 * θ / 2) < 1 := by
  have hl : 0 < 3 * θ / 2 := by positivity
  have hu : 3 * θ / 2 < Real.pi / 2 := by linarith [Real.pi_pos]
  constructor
  · exact (Real.sin_pos_of_pos_of_lt_pi hl (by linarith [Real.pi_pos])).le
  · have h := Real.sin_lt_sin_of_lt_of_le_pi_div_two
      (x := 3 * θ / 2) (y := Real.pi / 2) (by linarith [Real.pi_pos]) le_rfl hu
    simpa only [Real.sin_pi_div_two] using h

lemma geometric_bound {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) (m : ℕ)
    (hm : |(4 : ℝ)| * width θ m / size θ m ≤ θ / 2)
    {t : ℝ} (ht : t ∈ Icc (left θ m) (right θ m)) :
    |response θ m t| ≤ 4 * (Real.sin (3 * θ / 2) ^ 2) ^ chain θ m := by
  have hu := offset_bound ht
  have hsmall : |4 * (t - center θ m) / size θ m| ≤ θ / 2 := by
    rw [abs_div, abs_mul, abs_of_pos (size_pos θ m)]
    exact (div_le_div_of_nonneg_right
      (mul_le_mul_of_nonneg_left hu (abs_nonneg (4 : ℝ))) (size_pos θ m).le).trans hm
  obtain ⟨hlo, hhiShift⟩ := abs_le.mp hsmall
  have hang := angle_identity θ m (t - center θ m)
  have htime : center θ m + (t - center θ m) = t := by ring
  rw [htime] at hang
  have ha0 : 0 < 4 * t / size θ m := by rw [hang]; linarith
  have hau : 4 * t / size θ m ≤ 3 * θ / 2 := by rw [hang]; linarith
  have hs0 : 0 ≤ Real.sin (4 * t / size θ m) :=
    (Real.sin_pos_of_pos_of_lt_pi ha0 (by linarith [Real.pi_pos])).le
  have hsle : Real.sin (4 * t / size θ m) ≤ Real.sin (3 * θ / 2) := by
    apply Real.sin_le_sin_of_le_of_le_pi_div_two
    · linarith [Real.pi_pos]
    · linarith [Real.pi_pos]
    · exact hau
  have hp := pow_le_pow_left₀ hs0 hsle (2 * chain θ m)
  have hr0 : 0 ≤ response θ m t := mul_nonneg (by norm_num) (pow_nonneg hs0 _)
  rw [abs_of_nonneg hr0, response]
  calc
    4 * Real.sin (4 * t / size θ m) ^ (2 * chain θ m) ≤
        4 * Real.sin (3 * θ / 2) ^ (2 * chain θ m) := by linarith
    _ = 4 * (Real.sin (3 * θ / 2) ^ 2) ^ chain θ m := by rw [pow_mul]

theorem uniformly_small {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) :
    ∀ ε > 0, ∀ᶠ m in atTop, ∀ t ∈ Icc (left θ m) (right θ m),
      |response θ m t| ≤ ε := by
  have hq0 : 0 ≤ Real.sin (3 * θ / 2) ^ 2 := sq_nonneg _
  have hqlt : Real.sin (3 * θ / 2) ^ 2 < 1 := by
    obtain ⟨hl, hr⟩ := geometric_base hθ hhi
    nlinarith
  have hlim : Tendsto (fun m ↦ 4 * (Real.sin (3 * θ / 2) ^ 2) ^ chain θ m) atTop (𝓝 0) := by
    have h := ((tendsto_pow_atTop_nhds_zero_of_lt_one hq0 hqlt).comp
      (chain_tendsto hθ hhi)).const_mul 4
    simpa only [mul_zero, Function.comp_def] using h
  intro ε hε
  have hsmall := (tendsto_order.1 hlim).2 ε hε
  filter_upwards [phase_bound hθ hhi, hsmall] with m hm hs
  intro t ht
  exact (geometric_bound hθ hhi m hm ht).trans hs.le

theorem complete_scalar_window {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) :
    0 < rate θ ∧
    (∃ c₁ c₂ : ℝ, 0 < c₁ ∧ 0 < c₂ ∧
      ∀ᶠ (m : ℕ) in atTop, c₁ / ((m : ℝ) + 2) ≤ prefactor θ m ∧
        prefactor θ m ≤ c₂ / ((m : ℝ) + 2)) ∧
    (∃ t₀ : ℝ, 0 < t₀ ∧ ∀ᶠ m in atTop, t₀ ≤ left θ m ∧ left θ m ≤ right θ m) ∧
    Tendsto (fun m ↦ right θ m - left θ m) atTop atTop ∧
    (∀ ε > 0, ∀ᶠ m in atTop, ∀ t ∈ Icc (left θ m) (right θ m),
      |response θ m t - prefactor θ m * Real.exp (rate θ * t)| ≤
        ε * (prefactor θ m * Real.exp (rate θ * t)) ∧ |response θ m t| ≤ ε) := by
  refine ⟨rate_pos hθ hhi, ?_, ?_, window_length_tendsto hθ hhi, ?_⟩
  · refine ⟨4 * Real.exp (-cost θ), 4 * Real.exp (cost θ), by positivity, by positivity, ?_⟩
    exact Filter.Eventually.of_forall (prefactor_bounds hθ hhi)
  · exact ⟨1, by norm_num, microscopic_cutoff hθ hhi⟩
  · intro ε hε
    filter_upwards [relative_fit hθ hhi ε hε, uniformly_small hθ hhi ε hε] with m hf hs
    intro t ht
    exact ⟨hf t ht, hs t ht⟩

end
end PC3084.Next.PhaseWindow

#print axioms PC3084.Next.PhaseWindow.complete_scalar_window
