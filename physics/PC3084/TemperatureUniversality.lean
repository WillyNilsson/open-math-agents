import FullCounterexample

/-!
# Temperature universality of the fixed engineered family

These are consequences of the already-proved temperature-independent correlator.
The Hamiltonian family, coupling normalization, observables, and microscopic
bounds are unchanged as temperature varies.
-/

namespace PC3084.Next.TemperatureUniversality

open PC3084.FullCounterexample

/-- The same explicit family has the registered rate 8 at every positive temperature. -/
theorem fixed_family_thermal_growth (T : ℝ) (hT : 0 < T) :
    family.HasThermalGrowth T 8 := by
  refine ⟨hT, family_admissible, ?_⟩
  have he : family.correlator T = ScalarWindow.response := by
    funext m t
    exact family_correlator T m t
  rw [he]
  exact scalar_registered_window

/-- This is a fixed-family statement, not a rescaling of its Hamiltonians. -/
theorem fixed_family_all_temperatures : ∀ T > 0, family.HasThermalGrowth T 8 :=
  fixed_family_thermal_growth

/-- The ratio of registered rate to temperature is unbounded for this one family. -/
theorem fixed_family_unbounded_rate_temperature_ratio (M : ℝ) :
    ∃ T : ℝ, 0 < T ∧ family.HasThermalGrowth T 8 ∧ M < 8 / T := by
  have hd : 0 < |M| + 1 := by positivity
  refine ⟨8 / (|M| + 1), by positivity,
    fixed_family_thermal_growth _ (by positivity), ?_⟩
  have hr : (8 : ℝ) / (8 / (|M| + 1)) = |M| + 1 := by
    field_simp
  rw [hr]
  linarith [le_abs_self M]

/-- The same family violates the proposed quantitative bound at every temperature
below 4/pi, with its coupling scale still fixed. -/
theorem fixed_family_violation_below_threshold (T : ℝ) (hT : 0 < T)
    (hsmall : T < 4 / Real.pi) :
    family.HasThermalGrowth T 8 ∧ 2 * Real.pi * T < 8 := by
  refine ⟨fixed_family_thermal_growth T hT, ?_⟩
  have h := (lt_div_iff₀ Real.pi_pos).mp hsmall
  nlinarith

end PC3084.Next.TemperatureUniversality

#print axioms PC3084.Next.TemperatureUniversality.fixed_family_thermal_growth
#print axioms PC3084.Next.TemperatureUniversality.fixed_family_all_temperatures
#print axioms PC3084.Next.TemperatureUniversality.fixed_family_unbounded_rate_temperature_ratio
#print axioms PC3084.Next.TemperatureUniversality.fixed_family_violation_below_threshold
