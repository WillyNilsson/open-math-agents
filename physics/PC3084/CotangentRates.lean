import TransferWindow
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds

/-!
# Unbounded tangent rates at fixed coupling scale

This file concerns selection of the fitting phase only. It does not rescale the
Hamiltonian. The phase-window and physical-family modules supply the corresponding
uniform fit and realization.
-/

namespace PC3084.Next.CotangentRates

open PC3084.TransferWindow

/-- A deliberately coarse bound that makes the small-phase rate divergence explicit. -/
theorem rate_lower_bound {θ : ℝ} (hθ : 0 < θ) (hθupper : θ ≤ Real.pi / 4) :
    4 / θ ≤ 8 * cot θ := by
  have hs : 0 < Real.sin θ :=
    Real.sin_pos_of_pos_of_lt_pi hθ (by linarith [Real.pi_pos])
  have hc : (1 / 2 : ℝ) ≤ Real.cos θ := by
    have h := Real.cos_le_cos_of_nonneg_of_le_pi hθ.le
      (show Real.pi / 3 ≤ Real.pi by linarith [Real.pi_pos])
      (show θ ≤ Real.pi / 3 by linarith [Real.pi_pos])
    simpa only [Real.cos_pi_div_three] using h
  have hsin := Real.sin_le hθ.le
  unfold cot
  rw [← mul_div_assoc]
  apply (div_le_div_iff₀ hθ hs).2
  nlinarith

/-- An explicit phase choice, bounded away from pi/2 but approaching zero as
the requested rate grows. -/
noncomputable def phaseFor (M : ℝ) : ℝ := min (Real.pi / 4) (1 / (|M| + 1))

theorem phaseFor_pos (M : ℝ) : 0 < phaseFor M := by
  unfold phaseFor
  apply lt_min <;> positivity

theorem phaseFor_le_pi_div_four (M : ℝ) : phaseFor M ≤ Real.pi / 4 :=
  min_le_left _ _

theorem phaseFor_rate_gt (M : ℝ) : M < 8 * cot (phaseFor M) := by
  have hθ : 0 < phaseFor M := phaseFor_pos M
  have hd : 0 < |M| + 1 := by positivity
  have hsmall : phaseFor M ≤ 1 / (|M| + 1) := min_le_right _ _
  have hprod : phaseFor M * (|M| + 1) ≤ 1 := (le_div_iff₀ hd).mp hsmall
  have hm : M < |M| + 1 := by linarith [le_abs_self M]
  have hmul := mul_lt_mul_of_pos_right hm hθ
  have hlarge : M < 4 / phaseFor M := by
    apply (lt_div_iff₀ hθ).2
    nlinarith
  exact hlarge.trans_le (rate_lower_bound hθ (phaseFor_le_pi_div_four M))

/-- The rates of the fixed-scale phase construction have no finite upper bound. -/
theorem exists_phase_rate_gt (M : ℝ) :
    ∃ θ : ℝ, 0 < θ ∧ θ ≤ Real.pi / 4 ∧ M < 8 * cot θ :=
  ⟨phaseFor M, phaseFor_pos M, phaseFor_le_pi_div_four M, phaseFor_rate_gt M⟩

end PC3084.Next.CotangentRates

#print axioms PC3084.Next.CotangentRates.rate_lower_bound
#print axioms PC3084.Next.CotangentRates.phaseFor_rate_gt
#print axioms PC3084.Next.CotangentRates.exists_phase_rate_gt
