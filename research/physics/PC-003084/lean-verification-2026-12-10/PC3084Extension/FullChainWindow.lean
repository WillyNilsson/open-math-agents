import ChainPadding
import EngineeredChain

/-! The exact full-size, zero-extended engineered chain correlator realizes the
explicit growth window. Local admissibility is certified separately. -/

open Matrix Filter
open scoped Topology
namespace PC3084.FullChainWindow
noncomputable section

open PC3084.SpinTransfer PC3084.SpinNorms PC3084.ChainPadding
open PC3084.EngineeredChain PC3084.AssemblyBridge PC3084.ScalarWindow
open PC3084.ExplicitWindow

/-- Exact profile for the engineered active chain in any larger zero-extended
chain, with the original first and last active sites as the probes. -/
theorem extended_engineered_chain_gibbs_exact (n N : ℕ) (hn : Odd n) (hnN : n ≤ N)
    (g t T : ℝ) (hT : 0 < T) :
    spinCorrelator (chainHamiltonian N (extendWeights n N (engineeredWeight n g)))
      (onSite (N + 1) ⟨0, by omega⟩ pauliX)
      (onSite (N + 1) ⟨n, by omega⟩ pauliX) T t = profile n g t := by
  calc
    _ = spinCorrelator (chainHamiltonian n (engineeredWeight n g))
        (onSite (n + 1) 0 pauliX) (onSite (n + 1) (Fin.last n) pauliX) T t := by
      exact extended_chain_correlator n N hnN (engineeredWeight n g) 0
        (Fin.last n) pauliX pauliX T t
    _ = profile n g t := by
      rw [onSite_last]
      exact engineered_chain_gibbs_exact n hn g t T hT

/-- All-size version, including the two-site fallback whenever the rounded
chain would not fit. The equality holds for every positive temperature. -/
theorem full_chain_profile (m : ℕ) (t T : ℝ) (hT : 0 < T) :
    spinCorrelator
      (chainHamiltonian (m + 1)
        (extendWeights (activeLength m) (m + 1) (engineeredWeight (activeLength m) 4)))
      (onSite (m + 2) (firstSite m) pauliX)
      (onSite (m + 2) (lastSite m) pauliX) T t = profile (activeLength m) 4 t := by
  have hn : activeLength m ≤ m + 1 := by
    have := activeLength_fits m
    omega
  exact extended_engineered_chain_gibbs_exact (activeLength m) (m + 1)
    (activeLength_odd m) hn 4 t T hT

/-- The actual matrix correlator of the concrete family at temperature one. -/
def fullSpinCorrelator (m : ℕ) (t : ℝ) : ℝ :=
  spinCorrelator
    (chainHamiltonian (m + 1)
      (extendWeights (activeLength m) (m + 1) (engineeredWeight (activeLength m) 4)))
    (onSite (m + 2) (firstSite m) pauliX)
    (onSite (m + 2) (lastSite m) pauliX) 1 t

/-- The physical matrix expression equals the proved scalar profile exactly. -/
theorem fullSpinCorrelator_profile (m : ℕ) (t : ℝ) :
    fullSpinCorrelator m t = profile (activeLength m) 4 t :=
  full_chain_profile m t 1 (by norm_num)

/-- An unconditional numerical growth window for this actual matrix family. -/
theorem fullSpinCorrelator_window : HasScalarGrowthWindow fullSpinCorrelator 8 := by
  apply growthWindow_of_eventual_profile
  exact Filter.Eventually.of_forall fullSpinCorrelator_profile

theorem fullSpinCorrelator_rate_exceeds_thermal_coefficient :
    HasScalarGrowthWindow fullSpinCorrelator 8 ∧ 2 * Real.pi * 1 < 8 := by
  refine ⟨fullSpinCorrelator_window, ?_⟩
  nlinarith [Real.pi_lt_four]

end
end PC3084.FullChainWindow
