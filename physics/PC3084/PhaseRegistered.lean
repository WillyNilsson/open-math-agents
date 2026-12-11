import PhaseFamily

/-!
# Registered existential consequence of the fixed-scale unbounded-rate theorem

The stronger research theorem supplies a counterexample at temperature one for
the exact original existential proposition. No original unfinished target is used.
-/

namespace PC3084.Next.PhaseRegistered

theorem counterexample :
    ∃ (F : PC003084.Family) (T rate : ℝ),
      F.HasThermalGrowth T rate ∧ 2 * Real.pi * T < rate := by
  obtain ⟨F, rate, _hscale, hgrowth, hrate⟩ :=
    PhaseFamily.arbitrary_rate_at_temperature 1 (by norm_num) (2 * Real.pi)
  exact ⟨F, 1, rate, hgrowth, by simpa only [mul_one] using hrate⟩

end PC3084.Next.PhaseRegistered

#print axioms PC3084.Next.PhaseFamily.arbitrary_rate_fixed_scale
#print axioms PC3084.Next.PhaseRegistered.counterexample
