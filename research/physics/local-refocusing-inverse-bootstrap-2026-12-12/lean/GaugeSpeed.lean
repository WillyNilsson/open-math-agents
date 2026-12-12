import Mathlib

/-! Finite scalar ingredients for the distributed-phase gauge.
The quantum matrix spectrum and adaptive speed bounds are written. -/
namespace PhysicsResearch.GaugeSpeed
noncomputable section
open scoped BigOperators

/-- Concavity ensures that distributing an angle over s identical
slots cannot reduce their total chord length below a single chord. -/
theorem spread_sin (s : ℝ) (hs : 1 ≤ s) (x : ℝ)
    (hx : 0 ≤ x) (hxpi : x ≤ Real.pi) :
    Real.sin x ≤ s*Real.sin (x/s) := by
  have hs0 : 0 < s := by linarith
  have h0 : 0 ≤ 1/s := by positivity
  have h1 : 0 ≤ 1-1/s := by
    have hh := (div_le_iff₀ hs0).mpr (by simpa using hs : 1 ≤ 1*s)
    linarith
  have hc : ConcaveOn ℝ (Set.Icc (0:ℝ) Real.pi) Real.sin :=
    StrictConcaveOn.concaveOn strictConcaveOn_sin_Icc
  have hh := hc.2 ⟨hx,hxpi⟩ ⟨le_rfl,Real.pi_pos.le⟩ h0 h1
    (by ring : 1/s+(1-1/s)=1)
  simp only [smul_eq_mul,mul_zero,add_zero,Real.sin_zero] at hh
  have hh' : (1/s)*Real.sin x ≤ Real.sin (x/s) := by
    simpa [div_eq_mul_inv,mul_comm] using hh
  have hdiv : Real.sin x/s ≤ Real.sin (x/s) := by
    simpa [div_eq_mul_inv,mul_comm] using hh'
  have he := (div_le_iff₀ hs0).mp hdiv
  simpa [mul_comm] using he

theorem combined_speed_bound (T δ rate smallRate D a : ℝ)
    (hrate : 0 < rate) (hsmallRate : 0 < smallRate) (ha : 0 < a)
    (h1 : D*Real.arcsin δ  ≤  a*rate*T)
    (h2 : Real.arcsin δ ≤ smallRate*T) :
    max (D*Real.arcsin δ/(a*rate)) (Real.arcsin δ/smallRate) ≤ T := by
  apply max_le
  · apply (div_le_iff₀ (mul_pos ha hrate)).mpr
    exact h1.trans_eq (by ring)
  · apply (div_le_iff₀ hsmallRate).mpr
    exact h2.trans_eq (by ring)

/-- Endpoint alternatives of the optimal Ky Fan gauge estimate. -/
theorem endpoint_speed_min (k a s C f g : ℝ)
    (hk : 0 ≤ k) (ha : 0 ≤ a) (hs : 0 ≤ s) (hC : s ≤ C)
    (hf : 0 ≤ f) (hg : 0 ≤ g)
    (hrare : g ≤ s*f) :
    min (a*g) (k*f) ≤ min k (a*C)*f := by
  by_cases h : k ≤ a*C
  · rw [min_eq_left h]
    exact min_le_right _ _
  · rw [min_eq_right (le_of_not_ge h)]
    apply (min_le_left _ _).trans
    have h1 := mul_le_mul_of_nonneg_left hrare ha
    have h2 := mul_le_mul_of_nonneg_left hC ha
    exact h1.trans (by
      have hh := mul_le_mul_of_nonneg_right h2 hf
      simpa only [mul_assoc] using hh)

end
end PhysicsResearch.GaugeSpeed
