import TransferWindow

/-!
# Tangent windows for arbitrary positive transfer phase

The quadratic error constant is allowed to depend on the fixed phase. This gives
uniform exponential fits for any width whose square is little-o of chain length,
without changing the Hamiltonian or its coupling scale.
-/

open Set Filter
open scoped Topology

namespace PC3084.Next.PhaseAnalytic

open PC3084.TransferWindow

noncomputable section

/-- A cotangent derivative bound on any interval where sine is uniformly positive. -/
lemma cot_derivative_norm_of_sin_lower {σ x : ℝ} (hσ : 0 < σ)
    (hx : σ ≤ Real.sin x) :
    ‖(-1 : ℝ) / Real.sin x ^ 2‖ ≤ 1 / σ ^ 2 := by
  have hs : 0 < Real.sin x := lt_of_lt_of_le hσ hx
  have hp : 0 < Real.sin x ^ 2 := sq_pos_of_pos hs
  rw [Real.norm_eq_abs, abs_div, abs_neg, abs_one, abs_of_pos hp]
  apply one_div_le_one_div_of_le (sq_pos_of_pos hσ)
  nlinarith

lemma cot_lipschitz_of_sin_lower {a b σ x y : ℝ} (hσ : 0 < σ)
    (hsin : ∀ z ∈ Icc a b, σ ≤ Real.sin z)
    (hx : x ∈ Icc a b) (hy : y ∈ Icc a b) :
    |cot y - cot x| ≤ (1 / σ ^ 2) * |y - x| := by
  simpa only [Real.norm_eq_abs] using
    (convex_Icc a b).norm_image_sub_le_of_norm_hasDerivWithin_le
      (fun z hz ↦ (hasDerivAt_cot (ne_of_gt (lt_of_lt_of_le hσ (hsin z hz)))).hasDerivWithinAt)
      (fun z hz ↦ cot_derivative_norm_of_sin_lower hσ (hsin z hz)) hx hy

/-- A generic quantitative tangent estimate. The interval and sine lower bound
are inputs, rather than a fixed expansion point. -/
theorem logSin_tangent_bound_of_sin_lower {a b σ θ x : ℝ} (hσ : 0 < σ)
    (hsin : ∀ z ∈ Icc a b, σ ≤ Real.sin z)
    (hθ : θ ∈ Icc a b) (hx : x ∈ Icc a b) :
    |logSin x - logSin θ - cot θ * (x - θ)| ≤ (1 / σ ^ 2) * (x - θ) ^ 2 := by
  let f : ℝ → ℝ := fun z ↦ logSin z - logSin θ - cot θ * (z - θ)
  have hsub : uIcc θ x ⊆ Icc a b := uIcc_subset_Icc hθ hx
  have hd : ∀ z ∈ uIcc θ x,
      HasDerivWithinAt f (cot z - cot θ) (uIcc θ x) z := by
    intro z hz
    have hline : HasDerivAt (fun y : ℝ ↦ cot θ * (y - θ)) (cot θ) z := by
      convert! (((hasDerivAt_id z).sub_const θ).const_mul (cot θ)) using 1 <;> simp
    exact (((hasDerivAt_logSin (ne_of_gt (lt_of_lt_of_le hσ (hsin z (hsub hz))))).sub_const _).sub
      hline).hasDerivWithinAt
  have hb : ∀ z ∈ uIcc θ x, ‖cot z - cot θ‖ ≤ (1 / σ ^ 2) * |x - θ| := by
    intro z hz
    rw [Real.norm_eq_abs]
    exact (cot_lipschitz_of_sin_lower hσ hsin hθ (hsub hz)).trans
      (mul_le_mul_of_nonneg_left (abs_sub_left_of_mem_uIcc hz) (by positivity))
  have hmv := (convex_uIcc θ x).norm_image_sub_le_of_norm_hasDerivWithin_le
    hd hb left_mem_uIcc right_mem_uIcc
  simpa [f, Real.norm_eq_abs, mul_assoc, ← sq, sq_abs] using hmv

def phaseInterval (θ : ℝ) : Set ℝ := Icc (θ / 2) (3 * θ / 2)

def curvature (θ : ℝ) : ℝ := 1 / Real.sin (θ / 2) ^ 2

lemma curvature_nonneg (θ : ℝ) : 0 ≤ curvature θ := by
  unfold curvature
  positivity

lemma sin_half_pos {θ : ℝ} (hθ : 0 < θ) (hθupper : θ ≤ Real.pi / 4) :
    0 < Real.sin (θ / 2) := by
  apply Real.sin_pos_of_pos_of_lt_pi <;> linarith [Real.pi_pos]

lemma sin_phase_lower {θ x : ℝ} (hθ : 0 < θ) (hθupper : θ ≤ Real.pi / 4)
    (hx : x ∈ phaseInterval θ) : Real.sin (θ / 2) ≤ Real.sin x := by
  exact Real.sin_le_sin_of_le_of_le_pi_div_two (by linarith [Real.pi_pos])
    (by rcases hx with ⟨hl, hr⟩; linarith) hx.1

lemma sin_phase_pos {θ x : ℝ} (hθ : 0 < θ) (hθupper : θ ≤ Real.pi / 4)
    (hx : x ∈ phaseInterval θ) : 0 < Real.sin x :=
  lt_of_lt_of_le (sin_half_pos hθ hθupper) (sin_phase_lower hθ hθupper hx)

lemma center_mem {θ : ℝ} (hθ : 0 ≤ θ) : θ ∈ phaseInterval θ := by
  constructor <;> linarith

/-- The phase may approach zero between separate constructions; for each fixed
positive phase this is a finite curvature constant. -/
theorem logSin_tangent_bound {θ x : ℝ} (hθ : 0 < θ) (hθupper : θ ≤ Real.pi / 4)
    (hx : x ∈ phaseInterval θ) :
    |logSin x - logSin θ - cot θ * (x - θ)| ≤ curvature θ * (x - θ) ^ 2 := by
  exact logSin_tangent_bound_of_sin_lower (sin_half_pos hθ hθupper)
    (fun z hz ↦ sin_phase_lower hθ hθupper hz) (center_mem hθ.le) hx

theorem scaled_log_profile_bound {θ n g u : ℝ} (hθ : 0 < θ)
    (hθupper : θ ≤ Real.pi / 4) (hn : 0 < n)
    (ha : θ + g * u / n ∈ phaseInterval θ) :
    |2 * n * (logSin (θ + g * u / n) - logSin θ) - 2 * g * cot θ * u| ≤
      2 * curvature θ * g ^ 2 * u ^ 2 / n := by
  have h := logSin_tangent_bound hθ hθupper ha
  have hn0 : n ≠ 0 := ne_of_gt hn
  have heq :
      2 * n * (logSin (θ + g * u / n) - logSin θ) - 2 * g * cot θ * u =
      (2 * n) * (logSin (θ + g * u / n) - logSin θ -
        cot θ * (θ + g * u / n - θ)) := by
    field_simp
    ring
  rw [heq, abs_mul, abs_of_pos (by positivity : 0 < 2 * n)]
  calc
    2 * n * |logSin (θ + g * u / n) - logSin θ - cot θ * (θ + g * u / n - θ)| ≤
        2 * n * (curvature θ * (θ + g * u / n - θ) ^ 2) :=
          mul_le_mul_of_nonneg_left h (by positivity)
    _ = 2 * curvature θ * g ^ 2 * u ^ 2 / n := by field_simp; ring

theorem exp_profile_relative_error {θ n g u : ℝ} (hθ : 0 < θ)
    (hθupper : θ ≤ Real.pi / 4) (hn : 0 < n)
    (ha : θ + g * u / n ∈ phaseInterval θ) :
    |Real.exp (2 * n * logSin (θ + g * u / n)) /
        Real.exp (2 * n * logSin θ + 2 * g * cot θ * u) - 1| ≤
      Real.exp (2 * curvature θ * g ^ 2 * u ^ 2 / n) - 1 := by
  rw [← Real.exp_sub]
  have heq :
      2 * n * logSin (θ + g * u / n) - (2 * n * logSin θ + 2 * g * cot θ * u) =
      2 * n * (logSin (θ + g * u / n) - logSin θ) - 2 * g * cot θ * u := by ring
  rw [heq]
  exact abs_exp_sub_one (scaled_log_profile_bound hθ hθupper hn ha)

lemma exp_logSin_mul_nat (n : ℕ) {x : ℝ} (hx : 0 < Real.sin x) :
    Real.exp (2 * (n : ℝ) * logSin x) = Real.sin x ^ (2 * n) := by
  have hcast : 2 * (n : ℝ) = ((2 * n : ℕ) : ℝ) := by simp
  rw [hcast, Real.exp_nat_mul, logSin, Real.exp_log hx]

theorem sin_power_exponential_fit (θ : ℝ) (hθ : 0 < θ) (hθupper : θ ≤ Real.pi / 4)
    (n : ℕ) (hn : 0 < n) (g u : ℝ) (ha : θ + g * u / (n : ℝ) ∈ phaseInterval θ) :
    |Real.sin (θ + g * u / (n : ℝ)) ^ (2 * n) /
        (Real.sin θ ^ (2 * n) * Real.exp (2 * g * cot θ * u)) - 1| ≤
      Real.exp (2 * curvature θ * g ^ 2 * u ^ 2 / (n : ℝ)) - 1 := by
  have h := exp_profile_relative_error (n := (n : ℝ)) (g := g) (u := u)
    hθ hθupper (Nat.cast_pos.mpr hn) ha
  simpa only [Real.exp_add, exp_logSin_mul_nat n (sin_phase_pos hθ hθupper ha),
    exp_logSin_mul_nat n (sin_phase_pos hθ hθupper (center_mem hθ.le))] using h

lemma angle_mem_of_small_shift {θ v : ℝ} (hv : |v| ≤ θ / 2) :
    θ + v ∈ phaseInterval θ := by
  obtain ⟨hl, hr⟩ := abs_le.mp hv
  constructor <;> linarith

theorem sin_power_uniform_fit (θ : ℝ) (hθ : 0 < θ) (hθupper : θ ≤ Real.pi / 4)
    (n : ℕ) (hn : 0 < n) (g w : ℝ) (_hw : 0 ≤ w)
    (hphase : |g| * w / (n : ℝ) ≤ θ / 2) :
    ∀ u : ℝ, |u| ≤ w →
      |Real.sin (θ + g * u / (n : ℝ)) ^ (2 * n) /
          (Real.sin θ ^ (2 * n) * Real.exp (2 * g * cot θ * u)) - 1| ≤
        Real.exp (2 * curvature θ * g ^ 2 * w ^ 2 / (n : ℝ)) - 1 := by
  intro u hu
  have hnR : 0 < (n : ℝ) := Nat.cast_pos.mpr hn
  have hsmall : |g * u / (n : ℝ)| ≤ θ / 2 := by
    rw [abs_div, abs_mul, abs_of_pos hnR]
    exact (div_le_div_of_nonneg_right
      (mul_le_mul_of_nonneg_left hu (abs_nonneg g)) (le_of_lt hnR)).trans hphase
  have hfit := sin_power_exponential_fit θ hθ hθupper n hn g u (angle_mem_of_small_shift hsmall)
  have hsq : u ^ 2 ≤ w ^ 2 := by
    have h := mul_self_le_mul_self (abs_nonneg u) hu
    simpa only [← sq, sq_abs] using h
  have hc : 0 ≤ 2 * curvature θ * g ^ 2 :=
    mul_nonneg (mul_nonneg (by norm_num) (curvature_nonneg θ)) (sq_nonneg g)
  exact hfit.trans (sub_le_sub_right (Real.exp_le_exp.mpr
    (div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left hsq hc) (le_of_lt hnR))) 1)

/-- Every fixed positive phase has a uniform relative exponential window whenever
`w^2/n → 0`; the phase itself need not equal pi/4. -/
theorem sin_power_uniform_relative_limit (θ g : ℝ) (hθ : 0 < θ)
    (hθupper : θ ≤ Real.pi / 4) (n : ℕ → ℕ) (w : ℕ → ℝ)
    (hn : ∀ᶠ m in atTop, 0 < n m)
    (hw : ∀ᶠ m in atTop, 0 ≤ w m)
    (hphase : ∀ᶠ m in atTop, |g| * w m / (n m : ℝ) ≤ θ / 2)
    (hquad : Tendsto (fun m ↦ w m ^ 2 / (n m : ℝ)) atTop (𝓝 0)) :
    ∀ ε > 0, ∀ᶠ m in atTop, ∀ u : ℝ, |u| ≤ w m →
      |Real.sin (θ + g * u / (n m : ℝ)) ^ (2 * n m) /
          (Real.sin θ ^ (2 * n m) * Real.exp (2 * g * cot θ * u)) - 1| ≤ ε := by
  have hδ : Tendsto (fun m ↦ 2 * curvature θ * g ^ 2 * w m ^ 2 / (n m : ℝ))
      atTop (𝓝 0) := by
    simpa only [mul_zero, mul_div_assoc] using
      (tendsto_const_nhds (x := 2 * curvature θ * g ^ 2)).mul hquad
  have hlim : Tendsto (fun m ↦ Real.exp (2 * curvature θ * g ^ 2 * w m ^ 2 / (n m : ℝ)) - 1)
      atTop (𝓝 0) := by
    have hexp := Real.continuous_exp.continuousAt.tendsto.comp hδ
    simpa using hexp.sub_const 1
  intro ε hε
  have hbound : ∀ᶠ m in atTop,
      Real.exp (2 * curvature θ * g ^ 2 * w m ^ 2 / (n m : ℝ)) - 1 < ε :=
    (tendsto_order.1 hlim).2 ε hε
  filter_upwards [hn, hw, hphase, hbound] with m hnm hwm hpm hbm
  intro u hu
  exact (sin_power_uniform_fit θ hθ hθupper (n m) hnm g (w m) hwm hpm u hu).trans hbm.le

end

end PC3084.Next.PhaseAnalytic

#print axioms PC3084.Next.PhaseAnalytic.logSin_tangent_bound_of_sin_lower
#print axioms PC3084.Next.PhaseAnalytic.logSin_tangent_bound
#print axioms PC3084.Next.PhaseAnalytic.sin_power_uniform_fit
#print axioms PC3084.Next.PhaseAnalytic.sin_power_uniform_relative_limit
