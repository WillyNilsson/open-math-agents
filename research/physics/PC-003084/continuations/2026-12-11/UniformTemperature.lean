import OfficialFamily

/-! Temperature corollaries for the already constructed, fixed spin family.

These results reuse its exact temperature-independent normalized Gibbs trace.
They do not change the Hamiltonians, the probes, the growth rate, or the window
witnesses. They are corollaries of that identity, not a new chaos result.
This module imports the private official interface without reproducing it.
-/

namespace PC3084.UniformTemperature
noncomputable section

open PC003084 PC3084.OfficialFamily

/-- The complete correlator functions agree at all positive temperatures. -/
theorem correlator_temperature_independent (T₁ T₂ : ℝ)
    (hT₁ : 0 < T₁) (hT₂ : 0 < T₂) :
    concreteFamily.correlator T₁ = concreteFamily.correlator T₂ := by
  funext m t
  rw [family_correlator_profile m t T₁ hT₁,
    family_correlator_profile m t T₂ hT₂]

/-- The same fixed Hamiltonian family has the registered growth property at
every positive temperature. Its admissibility constants are unchanged. -/
theorem family_growth_at_temperature (T : ℝ) (hT : 0 < T) :
    concreteFamily.HasThermalGrowth T 8 := by
  refine ⟨hT, family_admissible, ?_⟩
  rw [correlator_temperature_independent T 1 hT (by norm_num)]
  exact family_growth.2.2

/-- The existential family witness is chosen before the temperature. -/
theorem one_family_all_positive_temperatures :
    ∃ F : Family, F.IsAdmissible ∧ ∀ T : ℝ, 0 < T → F.HasThermalGrowth T 8 :=
  ⟨concreteFamily, family_admissible, family_growth_at_temperature⟩

/-- An explicit positive temperature realizing a prescribed positive ratio. -/
def temperatureForRatio (R : ℝ) : ℝ := 4 / (Real.pi * R)

theorem temperatureForRatio_positive (R : ℝ) (hR : 0 < R) :
    0 < temperatureForRatio R := by
  exact div_pos (by norm_num) (mul_pos Real.pi_pos hR)

theorem temperatureForRatio_exact (R : ℝ) (hR : 0 < R) :
    8 / (2 * Real.pi * temperatureForRatio R) = R := by
  unfold temperatureForRatio
  field_simp [Real.pi_ne_zero, ne_of_gt hR]
  <;> ring

/-- Any prescribed positive dimensionless ratio occurs for this fixed family. -/
theorem family_growth_at_exact_ratio (R : ℝ) (hR : 0 < R) :
    concreteFamily.HasThermalGrowth (temperatureForRatio R) 8 ∧
      8 / (2 * Real.pi * temperatureForRatio R) = R :=
  ⟨family_growth_at_temperature _ (temperatureForRatio_positive R hR),
    temperatureForRatio_exact R hR⟩

/-- Its rate divided by `2*pi*T` is unbounded as the positive temperature is
chosen smaller; this is a low-temperature corollary of the exact profile. -/
theorem unbounded_dimensionless_ratio (R : ℝ) :
    ∃ T : ℝ, 0 < T ∧ concreteFamily.HasThermalGrowth T 8 ∧
      R < 8 / (2 * Real.pi * T) := by
  have hR : 0 < |R| + 1 := by positivity
  refine ⟨temperatureForRatio (|R| + 1), temperatureForRatio_positive _ hR,
    (family_growth_at_exact_ratio _ hR).1, ?_⟩
  rw [temperatureForRatio_exact _ hR]
  exact lt_of_le_of_lt (le_abs_self R) (lt_add_one _)

/-- The registered bound is violated throughout the positive-temperature
interval below `4/pi`, with the same rate and the same family. -/
theorem counterexample_below_threshold (T : ℝ) (hT : 0 < T)
    (hthreshold : T < 4 / Real.pi) :
    concreteFamily.HasThermalGrowth T 8 ∧ 2 * Real.pi * T < 8 := by
  refine ⟨family_growth_at_temperature T hT, ?_⟩
  have h := (lt_div_iff₀ Real.pi_pos).mp hthreshold
  nlinarith

#print axioms correlator_temperature_independent
#print axioms family_growth_at_temperature
#print axioms one_family_all_positive_temperatures
#print axioms temperatureForRatio_positive
#print axioms temperatureForRatio_exact
#print axioms family_growth_at_exact_ratio
#print axioms unbounded_dimensionless_ratio
#print axioms counterexample_below_threshold

end
end PC3084.UniformTemperature
