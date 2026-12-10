import TransferWindow
import Mathlib.Tactic.GCongr

/-!
# Scalar transfer profile in absolute time

These are scalar estimates only. No Hamiltonian, Gibbs state, or physical
realization is assumed or certified by this file.
-/

open Set Filter
open scoped Topology

namespace PC3084.ScalarWindow

noncomputable section

open PC3084.TransferWindow

def center (n : ℕ) (g : ℝ) : ℝ := Real.pi * (n : ℝ) / (4 * g)

def coefficient : ℝ := Real.log 2 + Real.pi / 2

def prefactor (n : ℕ) : ℝ := 4 * Real.exp (-coefficient * (n : ℝ))

def profile (n : ℕ) (g t : ℝ) : ℝ := 4 * Real.sin (g * t / (n : ℝ)) ^ (2 * n)

lemma prefactor_positive (n : ℕ) : 0 < prefactor n := by
  unfold prefactor
  positivity

/-- A bounded rounding error suffices for the inverse-size prefactor, with
explicit constants. This does not construct the integer sequence. -/
theorem prefactor_bounds_of_rounding (n : ℕ) {N B : ℝ} (hN : 0 < N)
    (hround : |coefficient * (n : ℝ) - Real.log N| ≤ B) :
    4 * Real.exp (-B) / N ≤ prefactor n ∧
      prefactor n ≤ 4 * Real.exp B / N := by
  obtain ⟨hl, hr⟩ := abs_le.mp hround
  have hlo : -B - Real.log N ≤ -coefficient * (n : ℝ) := by linarith
  have hhi : -coefficient * (n : ℝ) ≤ B - Real.log N := by linarith
  have helo := Real.exp_le_exp.mpr hlo
  have hehi := Real.exp_le_exp.mpr hhi
  rw [Real.exp_sub, Real.exp_log hN] at helo hehi
  constructor
  · unfold prefactor
    calc
      4 * Real.exp (-B) / N = 4 * (Real.exp (-B) / N) := by ring
      _ ≤ 4 * Real.exp (-coefficient * (n : ℝ)) := by gcongr
  · unfold prefactor
    calc
      4 * Real.exp (-coefficient * (n : ℝ)) ≤ 4 * (Real.exp B / N) := by gcongr
      _ = 4 * Real.exp B / N := by ring

lemma half_pow (n : ℕ) :
    (1 / 2 : ℝ) ^ n = Real.exp (-(n : ℝ) * Real.log 2) := by
  rw [show -(n : ℝ) * Real.log 2 = (n : ℝ) * (-Real.log 2) by ring,
    Real.exp_nat_mul, Real.exp_neg, Real.exp_log (by norm_num : (0 : ℝ) < 2)]
  simp

lemma prefactor_time_identity (n : ℕ) (g t : ℝ) (hg : g ≠ 0) :
    prefactor n * Real.exp (2 * g * t) =
      4 * ((1 / 2 : ℝ) ^ n * Real.exp (2 * g * (t - center n g))) := by
  rw [prefactor, half_pow, mul_assoc, ← Real.exp_add, ← Real.exp_add]
  congr 2
  unfold coefficient center
  field_simp
  <;> ring

lemma phase_time_identity (n : ℕ) (hn : 0 < n) (g t : ℝ) (hg : g ≠ 0) :
    Real.pi / 4 + g * (t - center n g) / (n : ℝ) = g * t / (n : ℝ) := by
  have hn0 : (n : ℝ) ≠ 0 := by exact_mod_cast (ne_of_gt hn)
  unfold center
  field_simp
  <;> ring

/-- The finite sine-power estimate expressed on an interval in absolute time,
with exactly the inverse-size candidate prefactor. -/
theorem profile_uniform_fit (n : ℕ) (hn : 0 < n) (g w : ℝ) (hg : 0 < g)
    (hw : 0 ≤ w) (hphase : |g| * w / (n : ℝ) ≤ Real.pi / 12) :
    ∀ t ∈ Icc (center n g - w) (center n g + w),
      |profile n g t / (prefactor n * Real.exp (2 * g * t)) - 1| ≤
        Real.exp (8 * g ^ 2 * w ^ 2 / (n : ℝ)) - 1 := by
  intro t ht
  have hu : |t - center n g| ≤ w := by
    apply abs_le.mpr
    constructor <;> linarith [ht.1, ht.2]
  have h := sin_power_uniform_fit n hn g w hw hphase (t - center n g) hu
  rw [phase_time_identity n hn g t (ne_of_gt hg)] at h
  rw [profile, prefactor_time_identity n g t (ne_of_gt hg)]
  have hden : (1 / 2 : ℝ) ^ n * Real.exp (2 * g * (t - center n g)) ≠ 0 := by positivity
  convert h using 1 <;> field_simp <;> ring

/-- A relative fit and a small upper envelope jointly bound the absolute
profile uniformly. This elementary implication does not assume positivity of C. -/
lemma absolute_small_of_relative_fit {C D ε : ℝ} (hD : 0 < D)
    (hfit : |C / D - 1| ≤ 1) (henv : D ≤ ε / 2) : |C| ≤ ε := by
  have h := (abs_le.mp hfit).2
  have hlo := (abs_le.mp hfit).1
  have hquot : 0 ≤ C / D := by linarith
  have hC : 0 ≤ C := by simpa using (le_div_iff₀ hD).mp hquot
  rw [abs_of_nonneg hC]
  have hupper : C / D ≤ 2 := by linarith
  have hc : C ≤ 2 * D := (div_le_iff₀ hD).mp hupper
  linarith

theorem profile_uniform_relative_limit (n : ℕ → ℕ) (w : ℕ → ℝ) (g : ℝ)
    (hg : 0 < g) (hn : ∀ᶠ (m : ℕ) in atTop, 0 < n m)
    (hw : ∀ᶠ (m : ℕ) in atTop, 0 ≤ w m)
    (hphase : ∀ᶠ (m : ℕ) in atTop, |g| * w m / (n m : ℝ) ≤ Real.pi / 12)
    (hquad : Tendsto (fun m ↦ w m ^ 2 / (n m : ℝ)) atTop (𝓝 0)) :
    ∀ ε > 0, ∀ᶠ (m : ℕ) in atTop,
      ∀ t ∈ Icc (center (n m) g - w m) (center (n m) g + w m),
        |profile (n m) g t / (prefactor (n m) * Real.exp (2 * g * t)) - 1| ≤ ε := by
  have hδ : Tendsto (fun m ↦ 8 * g ^ 2 * w m ^ 2 / (n m : ℝ)) atTop (𝓝 0) := by
    simpa only [mul_zero, mul_div_assoc] using
      (tendsto_const_nhds (x := 8 * g ^ 2)).mul hquad
  have hlim : Tendsto (fun m ↦ Real.exp (8 * g ^ 2 * w m ^ 2 / (n m : ℝ)) - 1)
      atTop (𝓝 0) := by
    simpa using (Real.continuous_exp.continuousAt.tendsto.comp hδ).sub_const 1
  intro ε hε
  have hbound : ∀ᶠ (m : ℕ) in atTop, Real.exp (8 * g ^ 2 * w m ^ 2 / (n m : ℝ)) - 1 < ε :=
    (tendsto_order.1 hlim).2 ε hε
  filter_upwards [hn, hw, hphase, hbound] with m hnm hwm hpm hbm
  intro t ht
  exact (profile_uniform_fit (n m) hnm g (w m) hg hwm hpm t ht).trans hbm.le

/-- Full scalar window conditions assembled from explicit conditions on the
integer lengths and real widths. Constructing such sequences and realizing the
profile by a thermal Hamiltonian are separate obligations. -/
theorem scalar_window_from_sequences (n : ℕ → ℕ) (w : ℕ → ℝ) (g : ℝ)
    (hg : 0 < g) (hn : ∀ᶠ (m : ℕ) in atTop, 0 < n m)
    (hw : ∀ᶠ (m : ℕ) in atTop, 0 ≤ w m)
    (hphase : ∀ᶠ (m : ℕ) in atTop, |g| * w m / (n m : ℝ) ≤ Real.pi / 12)
    (hquad : Tendsto (fun m ↦ w m ^ 2 / (n m : ℝ)) atTop (𝓝 0))
    (hwidth : Tendsto w atTop atTop)
    (hstart : ∃ t₀ : ℝ, 0 < t₀ ∧ ∀ᶠ (m : ℕ) in atTop, t₀ ≤ center (n m) g - w m)
    (hround : ∃ B : ℝ, ∀ᶠ (m : ℕ) in atTop,
      |coefficient * (n m : ℝ) - Real.log ((m : ℝ) + 2)| ≤ B)
    (henv : Tendsto (fun m ↦ 4 * ((1 / 2 : ℝ) ^ n m * Real.exp (2 * g * w m)))
      atTop (𝓝 0)) :
    0 < 2 * g ∧ ∃ a left right : ℕ → ℝ,
      (∃ c₁ c₂ : ℝ, 0 < c₁ ∧ 0 < c₂ ∧ ∀ᶠ (m : ℕ) in atTop,
        c₁ / ((m : ℝ) + 2) ≤ a m ∧ a m ≤ c₂ / ((m : ℝ) + 2)) ∧
      (∃ t₀ : ℝ, 0 < t₀ ∧ ∀ᶠ (m : ℕ) in atTop, t₀ ≤ left m ∧ left m ≤ right m) ∧
      Tendsto (fun m ↦ right m - left m) atTop atTop ∧
      (∀ ε > 0, ∀ᶠ (m : ℕ) in atTop, ∀ t ∈ Icc (left m) (right m),
        |profile (n m) g t - a m * Real.exp (2 * g * t)| ≤
          ε * (a m * Real.exp (2 * g * t)) ∧ |profile (n m) g t| ≤ ε) := by
  refine ⟨by positivity, (fun m ↦ prefactor (n m)),
    (fun m ↦ center (n m) g - w m), (fun m ↦ center (n m) g + w m), ?_, ?_, ?_, ?_⟩
  · obtain ⟨B, hB⟩ := hround
    refine ⟨4 * Real.exp (-B), 4 * Real.exp B, by positivity, by positivity, ?_⟩
    filter_upwards [hB] with m hm
    exact prefactor_bounds_of_rounding (n m) (by positivity) hm
  · obtain ⟨t₀, ht₀, hs⟩ := hstart
    refine ⟨t₀, ht₀, ?_⟩
    filter_upwards [hs, hw] with m hm hwm
    exact ⟨hm, by linarith⟩
  · have h := hwidth.const_mul_atTop (by norm_num : (0 : ℝ) < 2)
    convert h using 1 <;> ext m <;> ring
  · intro ε hε
    have hfit := profile_uniform_relative_limit n w g hg hn hw hphase hquad ε hε
    have hfitone := profile_uniform_relative_limit n w g hg hn hw hphase hquad 1 (by norm_num)
    have hsmall : ∀ᶠ (m : ℕ) in atTop,
        4 * ((1 / 2 : ℝ) ^ n m * Real.exp (2 * g * w m)) < ε / 2 :=
      (tendsto_order.1 henv).2 (ε / 2) (by linarith)
    filter_upwards [hfit, hfitone, hsmall] with m hm h1 he
    intro t ht
    have hD : 0 < prefactor (n m) * Real.exp (2 * g * t) :=
      mul_pos (prefactor_positive _) (Real.exp_pos _)
    have hrelative := hm t ht
    have hratio : profile (n m) g t / (prefactor (n m) * Real.exp (2 * g * t)) - 1 =
        (profile (n m) g t - prefactor (n m) * Real.exp (2 * g * t)) /
          (prefactor (n m) * Real.exp (2 * g * t)) := by
            rw [sub_div, div_self (ne_of_gt hD)]
    rw [hratio, abs_div, abs_of_pos hD] at hrelative
    have hrel := (div_le_iff₀ hD).mp hrelative
    refine ⟨hrel, absolute_small_of_relative_fit hD (h1 t ht) ?_⟩
    rw [prefactor_time_identity (n m) g t (ne_of_gt hg)]
    have ht' : t - center (n m) g ≤ w m := by linarith [ht.2]
    have he' : Real.exp (2 * g * (t - center (n m) g)) ≤ Real.exp (2 * g * w m) :=
      Real.exp_le_exp.mpr (mul_le_mul_of_nonneg_left ht' (by positivity))
    calc
      4 * ((1 / 2 : ℝ) ^ n m * Real.exp (2 * g * (t - center (n m) g))) ≤
          4 * ((1 / 2 : ℝ) ^ n m * Real.exp (2 * g * w m)) := by gcongr
      _ ≤ ε / 2 := he.le

end

end PC3084.ScalarWindow
