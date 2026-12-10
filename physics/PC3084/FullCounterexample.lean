import OfficialFamily
import EngineeredTransfer

/-!
# Complete counterexample to the registered PC-003084 quantitative formulation

The explicit two-local family has rate 8 at temperature 1. Its endpoint
correlator is proved equal to the scalar profile for every experiment and time.
The active chain grows logarithmically; remaining sites are spectators.
-/

namespace PC3084.FullCounterexample

noncomputable section

def weights (m : ℕ) : Fin (m + 1) → ℝ :=
  EngineeredWeights.weights (ScalarWindow.chain m)

def family : PC003084.Family :=
  OfficialFamily.weightedChainFamily weights ChainIndexFit.endpoint

theorem family_admissible : family.IsAdmissible := by
  exact OfficialFamily.chosen_endpoint_admissible weights
    (fun m k ↦ EngineeredWeights.weights_bound (ScalarWindow.chain m) k)

/-- Exact equality for all system sizes, temperatures and real times. -/
theorem family_correlator (T : ℝ) (m : ℕ) (t : ℝ) :
    family.correlator T m t = ScalarWindow.response m t := by
  rw [family, OfficialFamily.registered_correlator_eq]
  have h := EngineeredTransfer.engineered_chain_correlator
    (ChainIndexFit.chain_le_available_edges m)
    (TransferIndex.oddRound_odd (Real.log ((m : ℝ) + 2) / ScalarWindow.cost)) T t
  simpa only [weights, ChainIndexFit.endpoint, ScalarWindow.response,
    ScalarWindow.size, ScalarWindow.chain] using h

theorem scalar_registered_window :
    PC003084.HasEarlyScramblingWindow ScalarWindow.response 8 := by
  have h := ScalarWindow.complete_scalar_window
  exact ⟨h.1, ScalarWindow.prefactor, ScalarWindow.left, ScalarWindow.right, h.2⟩

theorem family_thermal_growth : family.HasThermalGrowth 1 8 := by
  refine ⟨by norm_num, family_admissible, ?_⟩
  have he : family.correlator 1 = ScalarWindow.response := by
    funext m t
    exact family_correlator 1 m t
  rw [he]
  exact scalar_registered_window

/-- The exact registered existential alternative, with explicit witnesses. -/
theorem counterexample :
    ∃ (F : PC003084.Family) (T rate : ℝ),
      F.HasThermalGrowth T rate ∧ 2 * Real.pi * T < rate := by
  refine ⟨family, 1, 8, family_thermal_growth, ?_⟩
  linarith [Real.pi_lt_four]

end
end PC3084.FullCounterexample

#print axioms PC3084.FullCounterexample.family_admissible
#print axioms PC3084.FullCounterexample.family_correlator
#print axioms PC3084.FullCounterexample.family_thermal_growth
#print axioms PC3084.FullCounterexample.counterexample
