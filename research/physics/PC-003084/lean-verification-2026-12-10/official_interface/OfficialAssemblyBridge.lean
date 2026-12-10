import OfficialDefinitions
import AssemblyBridge
import QubitConfiguration

/-! This private interface imports the gated official definitions. Do not copy
OfficialDefinitions.lean or the raw official task package into public evidence. -/

open Filter
open scoped Topology Matrix.Norms.L2Operator

namespace PC3084.OfficialAssemblyBridge
noncomputable section

open PC003084
open PC3084.ExplicitWindow PC3084.ScalarWindow PC3084.AssemblyBridge

/-- The generic actual matrix expression matches the official correlator
by definition, including the Gibbs denominator and Heisenberg exponentials. -/
theorem official_correlator_expression (F : Family) (T : ℝ) (m : ℕ) (t : ℝ) :
    F.correlator T m t = PC3084.ParityGibbs.normalizedGibbsTrace (F.H m)
      (matrixHeisenberg (F.H m) (PC003084.onSite (F.i m) (F.A m)) t *
          PC003084.onSite (F.j m) (F.B m) -
        PC003084.onSite (F.j m) (F.B m) *
          matrixHeisenberg (F.H m) (PC003084.onSite (F.i m) (F.A m)) t) T := by
  rfl

/-- No asymptotic gap remains once the concrete official correlator is
identified with the already constructed scalar profile. -/
theorem official_window_of_eventual_profile (F : Family)
    (hC : ∀ᶠ (m : ℕ) in atTop, ∀ t,
      F.correlator 1 m t = profile (activeLength m) 4 t) :
    HasEarlyScramblingWindow (F.correlator 1) 8 := by
  exact growthWindow_of_eventual_profile (F.correlator 1) hC

/-- Explicit list of the remaining microscopic obligations. This is a
conditional assembly theorem, not a proof of these obligations for a family. -/
theorem counterexample_of_microscopic_data (F : Family) (cE cJ : ℝ)
    (hE : 0 < cE) (hJ : 0 < cJ)
    (hdim : ∀ m s, 0 < F.dim m s)
    (hprobes : ∀ m, F.i m ≠ F.j m ∧ ‖F.A m‖ = 1 ∧ ‖F.B m‖ = 1)
    (hHermitian : ∀ m, (F.H m).IsHermitian)
    (hLocal : ∀ m, IsKLocal 2 (F.H m))
    (hEnergy : ∀ m, ‖F.H m‖ ≤ cE * ((m : ℝ) + 2))
    (hComm : ∀ m i (O : SiteOperator (F.dim m i)),
      ‖O‖ ≤ 1 → ‖commutator (F.H m) (PC003084.onSite i O)‖ ≤ cJ)
    (hCorrelator : ∀ᶠ (m : ℕ) in atTop, ∀ t,
      F.correlator 1 m t = profile (activeLength m) 4 t) :
    ∃ (F : Family) (T rate : ℝ), F.HasThermalGrowth T rate ∧
      2 * Real.pi * T < rate := by
  refine ⟨F, 1, 8, ?_, ?_⟩
  · refine ⟨by norm_num, ?_, official_window_of_eventual_profile F hCorrelator⟩
    refine ⟨hdim, hprobes, ⟨2, fun m ↦ ⟨hHermitian m, hLocal m⟩⟩,
      ⟨cE, hE, hEnergy⟩, ⟨cJ, hJ, hComm⟩⟩
  · nlinarith [Real.pi_lt_four]

/-- The independent product-coordinate one-site formula agrees exactly
with the registered tensor-product embedding for two-dimensional sites. -/
theorem official_onSite_matches (N : ℕ) (i : Fin N)
    (A : PC3084.SpinTransfer.OneQubit) :
    PC003084.onSite (d := fun _ : Fin N ↦ 2) i A =
      PC3084.QubitConfiguration.configOnSite N i A := by
  ext x y
  simp [PC003084.onSite, PC003084.embed,
    PC3084.QubitConfiguration.configOnSite, PC3084.QubitConfiguration.offEqual]
  congr 1

/-- The recursively implemented Pauli-site operators become the official
one-site matrices under the coordinate-preserving basis equivalence. -/
theorem recursive_onSite_matches_official (N : ℕ) (i : Fin N)
    (A : PC3084.SpinTransfer.OneQubit) :
    PC3084.QubitConfiguration.configOperator N (PC3084.SpinTransfer.onSite N i A) =
      PC003084.onSite (d := fun _ : Fin N ↦ 2) i A := by
  rw [PC3084.QubitConfiguration.configOperator_onSite, official_onSite_matches]

#print axioms official_onSite_matches
#print axioms recursive_onSite_matches_official

#print axioms official_correlator_expression
#print axioms official_window_of_eventual_profile
#print axioms counterexample_of_microscopic_data

end
end PC3084.OfficialAssemblyBridge
