import OfficialLocality
import ChainMatrix
import ChainIndexFit

/-!
# Actual Physics Commons admissible weighted-chain families

This optional module imports the externally supplied registered `Challenge`.
It uses its definitions and neither of its unfinished target declarations.
-/

open scoped Matrix.Norms.L2Operator
open PC3084.QubitTensor PC3084.JordanWigner PC3084.AdmissibilityBounds

namespace PC3084.OfficialFamily

noncomputable section

def weightedChainFamily (w : (m : ℕ) → Fin (m + 1) → ℝ)
    (p : (m : ℕ) → Fin (m + 2)) : PC003084.Family where
  dim m := OfficialLocality.qubitDim (m + 2)
  H m := chainHamiltonian (w m)
  i _ := 0
  j m := p m
  A _ := X
  B _ := X

set_option backward.isDefEq.respectTransparency false in
theorem weightedChainFamily_admissible
    (w : (m : ℕ) → Fin (m + 1) → ℝ) (p : (m : ℕ) → Fin (m + 2))
    (hw : ∀ m k, |w m k| ≤ 4) (hp : ∀ m, p m ≠ 0) :
    (weightedChainFamily w p).IsAdmissible := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro m s
    norm_num [weightedChainFamily, OfficialLocality.qubitDim]
  · intro m
    exact ⟨(hp m).symm, norm_local_X, norm_local_X⟩
  · exact ⟨2, fun m ↦ ⟨chainHamiltonian_isHermitian _,
      OfficialLocality.chainHamiltonian_isTwoLocal _⟩⟩
  · refine ⟨4, by norm_num, ?_⟩
    intro m
    simpa [weightedChainFamily, Nat.cast_add, Nat.cast_one, add_assoc, show (1 : ℝ) + 1 = 2 by norm_num] using
      chainHamiltonian_norm_le_site_count (w m) (hw m)
  · refine ⟨16, by norm_num, ?_⟩
    intro m i A hA
    change Local at A
    change ‖A‖ ≤ 1 at hA
    change ‖chainHamiltonian (w m) * PC003084.onSite (d := OfficialLocality.qubitDim (m + 2)) i A -
      PC003084.onSite (d := OfficialLocality.qubitDim (m + 2)) i A * chainHamiltonian (w m)‖ ≤ 16
    rw [OfficialLocality.official_onSite_eq]
    exact chain_local_commutator_le_sixteen (w m) (hw m) i A hA

theorem registered_correlator_eq
    (w : (m : ℕ) → Fin (m + 1) → ℝ) (p : (m : ℕ) → Fin (m + 2)) (T t : ℝ) (m : ℕ) :
    (weightedChainFamily w p).correlator T m t =
      ChainThermal.correlator (chainHamiltonian (w m)) (onSite 0 X) (onSite (p m) X) T t := by
  unfold PC003084.Family.correlator
  simp only [weightedChainFamily, OfficialLocality.official_onSite_eq]
  rfl

theorem chosen_endpoint_admissible (w : (m : ℕ) → Fin (m + 1) → ℝ)
    (hw : ∀ m k, |w m k| ≤ 4) :
    (weightedChainFamily w ChainIndexFit.endpoint).IsAdmissible :=
  weightedChainFamily_admissible w ChainIndexFit.endpoint hw ChainIndexFit.endpoint_ne_zero

end
end PC3084.OfficialFamily

#print axioms PC3084.OfficialFamily.weightedChainFamily_admissible
#print axioms PC3084.OfficialFamily.registered_correlator_eq
#print axioms PC3084.OfficialFamily.chosen_endpoint_admissible
