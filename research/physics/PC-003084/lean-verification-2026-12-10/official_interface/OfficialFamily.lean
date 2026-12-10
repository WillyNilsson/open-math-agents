import OfficialAssemblyBridge
import SpinNorms
import ReindexGibbs
import FullChainWindow
import OfficialLocality

/-! Concrete total family for the official PC-003084 interface.
This file is private while the registered definitions are supplied privately. -/

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator

namespace PC3084.OfficialFamily
noncomputable section

open PC003084
open PC3084.SpinTransfer PC3084.SpinNorms PC3084.AssemblyBridge
open PC3084.QubitConfiguration PC3084.ReindexGibbs PC3084.OfficialAssemblyBridge

def fullWeights (m : ℕ) (i : Fin (m + 1)) : ℝ :=
  if h : i.val < activeLength m then
    engineeredWeight (activeLength m) 4 ⟨i.val, h⟩ else 0

theorem fullWeights_bound (m : ℕ) (i : Fin (m + 1)) : |fullWeights m i| ≤ 4 := by
  unfold fullWeights
  split
  · exact engineeredWeight_abs_le _ _ (by norm_num) _
  · norm_num

def spinHamiltonian (m : ℕ) : Op (m + 2) := chainHamiltonian (m + 1) (fullWeights m)

def concreteFamily : PC003084.Family where
  dim m := fun _ : Fin (m + 2) => 2
  H m := configOperator (m + 2) (spinHamiltonian m)
  i := firstSite
  j := lastSite
  A _ := pauliX
  B _ := pauliX

theorem configOperator_eq_relabel (n : ℕ) (A : Op n) :
    configOperator n A = relabelHom (configEquiv n) A := rfl

theorem family_dimensions_positive (m : ℕ) (s : Fin (m + 2)) :
    0 < concreteFamily.dim m s := by norm_num [concreteFamily]

theorem family_probes (m : ℕ) :
    concreteFamily.i m ≠ concreteFamily.j m ∧
      ‖concreteFamily.A m‖ = 1 ∧ ‖concreteFamily.B m‖ = 1 := by
  refine ⟨endpoint_sites_distinct m, ?_, ?_⟩ <;>
    exact hermitian_involution_norm pauliX pauliX_star pauliX_sq

theorem family_hermitian (m : ℕ) : (concreteFamily.H m).IsHermitian := by
  change (configOperator (m + 2) (chainHamiltonian (m + 1) (fullWeights m))).IsHermitian
  rw [configOperator_eq_relabel]
  exact relabel_hermitian _ _ (chainHamiltonian_hermitian _ _)

theorem family_energy_bound (m : ℕ) :
    ‖concreteFamily.H m‖ ≤ 8 * ((m : ℝ) + 2) := by
  change ‖configOperator (m + 2) (chainHamiltonian (m + 1) (fullWeights m))‖ ≤ _
  rw [configOperator_eq_relabel, relabel_norm]
  have h := chainHamiltonian_norm_le (m + 1) (fullWeights m) 4
    (by norm_num) (fullWeights_bound m)
  push_cast at h
  linarith

theorem family_local_commutator_bound (m : ℕ) (i : Fin (m + 2))
    (O : SiteOperator (concreteFamily.dim m i)) (hO : ‖O‖ ≤ 1) :
    ‖commutator (concreteFamily.H m) (PC003084.onSite i O)‖ ≤ 32 := by
  change OneQubit at O
  change ‖commutator (configOperator (m + 2) (spinHamiltonian m))
    (PC003084.onSite (d := fun _ : Fin (m + 2) => 2) i O)‖ ≤ _
  rw [← recursive_onSite_matches_official, configOperator_eq_relabel,
    configOperator_eq_relabel]
  unfold PC003084.commutator
  rw [← map_mul, ← map_mul, ← map_sub, relabel_norm]
  simpa only [spinHamiltonian, PC3084.SpinTransfer.comm,
    show (8 : ℝ) * 4 = 32 by norm_num] using
    chainHamiltonian_local_commutator_bound (m + 1) (fullWeights m) 4
      (by norm_num) (fullWeights_bound m) i O hO

theorem family_two_local (m : ℕ) : IsKLocal 2 (concreteFamily.H m) :=
  PC3084.OfficialLocality.chainHamiltonian_isKLocal (m + 1) (fullWeights m)

theorem family_admissible : concreteFamily.IsAdmissible := by
  refine ⟨family_dimensions_positive, family_probes,
    ⟨2, fun m => ⟨family_hermitian m, family_two_local m⟩⟩,
    ⟨8, by norm_num, family_energy_bound⟩,
    ⟨32, by norm_num, family_local_commutator_bound⟩⟩

/-- Exact agreement with the registered normalized thermal correlator.
All Hamiltonian, propagator, parity, Gibbs and spectator identities are proved. -/
theorem family_correlator_profile (m : ℕ) (t T : ℝ) (hT : 0 < T) :
    concreteFamily.correlator T m t = PC3084.ScalarWindow.profile (activeLength m) 4 t := by
  rw [official_correlator_expression]
  change PC3084.ParityGibbs.normalizedGibbsTrace
    (configOperator (m + 2) (spinHamiltonian m))
    (matrixHeisenberg (configOperator (m + 2) (spinHamiltonian m))
       (PC003084.onSite (d := fun _ : Fin (m + 2) => 2) (firstSite m) pauliX) t *
         PC003084.onSite (d := fun _ : Fin (m + 2) => 2) (lastSite m) pauliX -
      PC003084.onSite (d := fun _ : Fin (m + 2) => 2) (lastSite m) pauliX *
        matrixHeisenberg (configOperator (m + 2) (spinHamiltonian m))
          (PC003084.onSite (d := fun _ : Fin (m + 2) => 2) (firstSite m) pauliX) t) T = _
  rw [← recursive_onSite_matches_official, ← recursive_onSite_matches_official]
  simp only [configOperator_eq_relabel]
  rw [relabeled_correlator_identity]
  exact PC3084.FullChainWindow.full_chain_profile m t T hT

theorem family_growth : concreteFamily.HasThermalGrowth 1 8 := by
  refine ⟨by norm_num, family_admissible, ?_⟩
  apply official_window_of_eventual_profile
  exact Filter.Eventually.of_forall (fun m t => family_correlator_profile m t 1 (by norm_num))

/-- An explicit witness of the official counterexample alternative. -/
theorem complete_counterexample :
    ∃ (F : Family) (T rate : ℝ), F.HasThermalGrowth T rate ∧ 2 * Real.pi * T < rate := by
  refine ⟨concreteFamily, 1, 8, family_growth, ?_⟩
  nlinarith [Real.pi_lt_four]

#print axioms family_admissible
#print axioms family_correlator_profile
#print axioms family_growth
#print axioms complete_counterexample

end
end PC3084.OfficialFamily
