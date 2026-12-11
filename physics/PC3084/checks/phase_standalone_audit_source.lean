import submission.Solution

/-! Audits the freshly generated standalone object, not the modular object cache. -/

theorem phase_unbounded_exact_type (R : ℝ) :
    ∃ (F : PC003084.Family) (rate : ℝ),
      R < rate ∧ PC3084.Next.PhaseFamily.HasFixedMicroscopicScale F ∧
        ∀ T > 0, F.HasThermalGrowth T rate :=
  PC3084.Next.PhaseFamily.arbitrary_rate_fixed_scale R

#print axioms phase_unbounded_exact_type
#print axioms PC3084.Next.PhaseFamily.arbitrary_rate_fixed_scale
#print axioms PC3084.Next.PhaseFamily.arbitrary_rate_at_temperature
#print axioms PC3084.Next.PhaseFamily.arbitrary_ratio_at_temperature
#print axioms PC3084.Next.PhaseRegistered.counterexample
#print axioms PC003084.thermalChaosCounterexample
