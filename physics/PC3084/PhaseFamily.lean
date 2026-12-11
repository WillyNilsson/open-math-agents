import OfficialFamily
import EngineeredTransfer
import PhaseWindow
import CotangentRates

/-!
# Arbitrarily large registered rates at fixed microscopic scale

Only the logarithmic active-chain length and the fitting phase vary. Every
coupling retains the original scale 4. Local dimensions, locality degree, and
the numerical norm/commutator bounds are uniform over all phase choices.

This module imports the authorized original task through `OfficialFamily`; it
does not reproduce that task's definitions or use either unfinished target.
-/

open scoped Matrix.Norms.L2Operator
open PC3084.QubitTensor PC3084.JordanWigner PC3084.AdmissibilityBounds

namespace PC3084.Next.PhaseFamily

noncomputable section

def weights (θ : ℝ) (m : ℕ) : Fin (m + 1) → ℝ :=
  EngineeredWeights.weights (PhaseIndex.chain θ m)

def family (θ : ℝ) (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) : PC003084.Family :=
  OfficialFamily.weightedChainFamily (weights θ) (PhaseIndex.endpoint θ hθ hhi)

/-- A fixed numerical resource certificate, stronger than leaving the constants
in admissibility existential. These constants do not depend on phase or rate. -/
structure HasFixedMicroscopicScale (F : PC003084.Family) : Prop where
  qubit_dimensions : ∀ m s, F.dim m s = 2
  unit_distinct_probes : ∀ m, F.i m ≠ F.j m ∧ ‖F.A m‖ = 1 ∧ ‖F.B m‖ = 1
  hermitian : ∀ m, (F.H m).IsHermitian
  two_local : ∀ m, PC003084.IsKLocal 2 (F.H m)
  hamiltonian_norm : ∀ m, ‖F.H m‖ ≤ 4 * ((m : ℝ) + 2)
  local_commutator_norm : ∀ m i (O : PC003084.SiteOperator (F.dim m i)),
    ‖O‖ ≤ 1 →
      ‖F.H m * PC003084.onSite (d := F.dim m) i O -
          PC003084.onSite (d := F.dim m) i O * F.H m‖ ≤ 16

theorem weights_bound (θ : ℝ) (m : ℕ) (k : Fin (m + 1)) :
    |weights θ m k| ≤ 4 :=
  EngineeredWeights.weights_bound (PhaseIndex.chain θ m) k

set_option backward.isDefEq.respectTransparency false in
theorem family_fixed_scale {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) :
    HasFixedMicroscopicScale (family θ hθ hhi) := by
  constructor
  · intro m s
    rfl
  · intro m
    exact ⟨(PhaseIndex.endpoint_ne_zero θ hθ hhi m).symm, norm_local_X, norm_local_X⟩
  · intro m
    exact chainHamiltonian_isHermitian _
  · intro m
    exact OfficialLocality.chainHamiltonian_isTwoLocal _
  · intro m
    change ‖chainHamiltonian (weights θ m)‖ ≤ 4 * ((m : ℝ) + 2)
    simpa [Nat.cast_add, Nat.cast_one, add_assoc, show (1 : ℝ) + 1 = 2 by norm_num] using
      chainHamiltonian_norm_le_site_count (weights θ m) (weights_bound θ m)
  · intro m i O hO
    change Local at O
    change ‖O‖ ≤ 1 at hO
    change ‖chainHamiltonian (weights θ m) *
      PC003084.onSite (d := OfficialLocality.qubitDim (m + 2)) i O -
      PC003084.onSite (d := OfficialLocality.qubitDim (m + 2)) i O *
      chainHamiltonian (weights θ m)‖ ≤ 16
    rw [OfficialLocality.official_onSite_eq]
    exact chain_local_commutator_le_sixteen (weights θ m) (weights_bound θ m) i O hO

theorem family_admissible {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) :
    (family θ hθ hhi).IsAdmissible :=
  OfficialFamily.weightedChainFamily_admissible (weights θ) (PhaseIndex.endpoint θ hθ hhi)
    (weights_bound θ) (PhaseIndex.endpoint_ne_zero θ hθ hhi)

/-- Exact realization for all finite sizes, all real times, and all temperatures. -/
theorem family_correlator {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4)
    (T : ℝ) (m : ℕ) (t : ℝ) :
    (family θ hθ hhi).correlator T m t = PhaseWindow.response θ m t := by
  rw [family, OfficialFamily.registered_correlator_eq]
  have h := EngineeredTransfer.engineered_chain_correlator
    (PhaseIndex.chain_le_available_edges hθ hhi m)
    (TransferIndex.oddRound_odd (Real.log ((m : ℝ) + 2) / PhaseIndex.cost θ)) T t
  simpa only [weights, PhaseIndex.endpoint, PhaseWindow.response, PhaseIndex.size,
    PhaseIndex.chain] using h

theorem correlator_temperature_independent {θ : ℝ} (hθ : 0 < θ)
    (hhi : θ ≤ Real.pi / 4) (T S : ℝ) :
    (family θ hθ hhi).correlator T = (family θ hθ hhi).correlator S := by
  funext m t
  rw [family_correlator hθ hhi, family_correlator hθ hhi]

theorem scalar_registered_window {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4) :
    PC003084.HasEarlyScramblingWindow (PhaseWindow.response θ) (PhaseIndex.rate θ) := by
  have h := PhaseWindow.complete_scalar_window hθ hhi
  exact ⟨h.1, PhaseWindow.prefactor θ, PhaseWindow.left θ, PhaseWindow.right θ, h.2⟩

/-- Each fixed phase realizes its own registered rate at every positive temperature. -/
theorem family_thermal_growth {θ : ℝ} (hθ : 0 < θ) (hhi : θ ≤ Real.pi / 4)
    (T : ℝ) (hT : 0 < T) :
    (family θ hθ hhi).HasThermalGrowth T (PhaseIndex.rate θ) := by
  refine ⟨hT, family_admissible hθ hhi, ?_⟩
  have he : (family θ hθ hhi).correlator T = PhaseWindow.response θ := by
    funext m t
    exact family_correlator hθ hhi T m t
  rw [he]
  exact scalar_registered_window hθ hhi

/-- There is no finite universal upper bound on the registered rates, even with
all microscopic constants fixed. The selected family works at every T>0. -/
theorem arbitrary_rate_fixed_scale (R : ℝ) :
    ∃ (F : PC003084.Family) (rate : ℝ),
      R < rate ∧ HasFixedMicroscopicScale F ∧
        ∀ T > 0, F.HasThermalGrowth T rate := by
  obtain ⟨θ, hθ, hhi, hrate⟩ := CotangentRates.exists_phase_rate_gt R
  refine ⟨family θ hθ hhi, PhaseIndex.rate θ, hrate, family_fixed_scale hθ hhi, ?_⟩
  intro T hT
  exact family_thermal_growth hθ hhi T hT

/-- The arbitrary-rate result with temperature fixed before selecting a family. -/
theorem arbitrary_rate_at_temperature (T : ℝ) (hT : 0 < T) (R : ℝ) :
    ∃ (F : PC003084.Family) (rate : ℝ),
      HasFixedMicroscopicScale F ∧ F.HasThermalGrowth T rate ∧ R < rate := by
  obtain ⟨F, rate, hrate, hscale, hall⟩ := arbitrary_rate_fixed_scale R
  exact ⟨F, rate, hscale, hall T hT, hrate⟩

/-- At any fixed positive temperature, the rate/temperature ratio is unbounded
within the same fixed numerical resource class. -/
theorem arbitrary_ratio_at_temperature (T : ℝ) (hT : 0 < T) (R : ℝ) :
    ∃ (F : PC003084.Family) (rate : ℝ),
      HasFixedMicroscopicScale F ∧ F.HasThermalGrowth T rate ∧ R < rate / T := by
  obtain ⟨F, rate, hscale, hgrowth, hrate⟩ := arbitrary_rate_at_temperature T hT (R * T)
  exact ⟨F, rate, hscale, hgrowth, (lt_div_iff₀ hT).2 hrate⟩

end
end PC3084.Next.PhaseFamily

#print axioms PC3084.Next.PhaseFamily.family_fixed_scale
#print axioms PC3084.Next.PhaseFamily.family_correlator
#print axioms PC3084.Next.PhaseFamily.family_thermal_growth
#print axioms PC3084.Next.PhaseFamily.arbitrary_rate_fixed_scale
#print axioms PC3084.Next.PhaseFamily.arbitrary_rate_at_temperature
#print axioms PC3084.Next.PhaseFamily.arbitrary_ratio_at_temperature
