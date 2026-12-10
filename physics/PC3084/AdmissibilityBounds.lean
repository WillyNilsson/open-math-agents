import JordanWigner
import Mathlib.Analysis.CStarAlgebra.Matrix
import Mathlib.Analysis.CStarAlgebra.Spectrum
import Mathlib.LinearAlgebra.Matrix.Hermitian
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-!
# Actual L2 operator bounds for a weighted qubit XX chain

All matrix norms in this module use the same `Matrix.Norms.L2Operator` scope
as the registered challenge. Operators are the explicit qubit tensor matrices
from `QubitTensor`; no norm or commutator bound is assumed for their embeddings.
-/

open scoped BigOperators Matrix.Norms.L2Operator
open PC3084.QubitTensor PC3084.JordanWigner

namespace PC3084.AdmissibilityBounds

noncomputable section

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- A matrix isometry on a nonempty finite space has L2 operator norm one. -/
theorem norm_eq_one_of_conjTranspose_mul_self {κ : Type*}
    [Fintype κ] [DecidableEq κ] [Nonempty κ] (U : Matrix κ κ ℂ)
    (hU : U.conjTranspose * U = 1) : ‖U‖ = 1 := by
  have h := Matrix.l2_opNorm_conjTranspose_mul_self U
  rw [hU, norm_one] at h
  have hn := norm_nonneg U
  nlinarith

theorem onSite_isHermitian (i : ι) {A : Local} (hA : A.IsHermitian) :
    (onSite i A).IsHermitian := by
  change (onSite i A).conjTranspose = onSite i A
  rw [onSite_conjTranspose, hA.eq]

theorem onSite_unitary (i : ι) {A : Local} (hA : A.conjTranspose * A = 1) :
    (onSite i A).conjTranspose * onSite i A = 1 := by
  rw [onSite_conjTranspose, onSite_mul, hA, onSite_one]

theorem norm_onSite_X (i : ι) : ‖onSite i X‖ = 1 :=
  norm_eq_one_of_conjTranspose_mul_self _ (onSite_unitary i (by simp))

theorem norm_onSite_Y (i : ι) : ‖onSite i Y‖ = 1 :=
  norm_eq_one_of_conjTranspose_mul_self _ (onSite_unitary i (by simp))

theorem norm_local_X : ‖X‖ = 1 := norm_eq_one_of_conjTranspose_mul_self _ (by simp)

/-- The explicit single-site tensor embedding is a complex star algebra map. -/
def onSiteStarAlgHom (i : ι) : Local →⋆ₐ[ℂ] Operator ι where
  toFun := onSite i
  map_one' := onSite_one i
  map_mul' A B := (onSite_mul i A B).symm
  map_zero' := by simpa using onSite_smul i 0 (1 : Local)
  map_add' := onSite_add i
  commutes' z := by
    rw [Algebra.algebraMap_eq_smul_one, onSite_smul, onSite_one,
      Algebra.algebraMap_eq_smul_one]
  map_star' A := (onSite_conjTranspose i A).symm

/-- Contractivity of the actual embedding applies to arbitrary local operators,
including the non-Hermitian contractions quantified by the official target. -/
theorem norm_onSite_le (i : ι) (A : Local) : ‖onSite i A‖ ≤ ‖A‖ :=
  NonUnitalStarAlgHom.norm_apply_le (onSiteStarAlgHom i) A

def xxEdge (i j : ι) (w : ℝ) : Operator ι :=
  (-((w : ℂ) / 2)) • (onSite i X * onSite j X + onSite i Y * onSite j Y)

theorem xxEdge_isHermitian {i j : ι} (hij : i ≠ j) (w : ℝ) :
    (xxEdge i j w).IsHermitian := by
  have hX : (onSite i X * onSite j X).IsHermitian :=
    ((onSite_isHermitian i X_conjTranspose).commute_iff
      (onSite_isHermitian j X_conjTranspose)).mp (onSite_commute_of_ne hij X X)
  have hY : (onSite i Y * onSite j Y).IsHermitian :=
    ((onSite_isHermitian i Y_conjTranspose).commute_iff
      (onSite_isHermitian j Y_conjTranspose)).mp (onSite_commute_of_ne hij Y Y)
  exact (hX.add hY).smul (by show star (-((w : ℂ) / 2)) = -((w : ℂ) / 2); simp)

theorem norm_xxEdge_le (i j : ι) (w : ℝ) : ‖xxEdge i j w‖ ≤ |w| := by
  have hX : ‖onSite i X * onSite j X‖ ≤ 1 := by
    simpa only [norm_onSite_X, one_mul] using norm_mul_le (onSite i X) (onSite j X)
  have hY : ‖onSite i Y * onSite j Y‖ ≤ 1 := by
    simpa only [norm_onSite_Y, one_mul] using norm_mul_le (onSite i Y) (onSite j Y)
  have hsum : ‖onSite i X * onSite j X + onSite i Y * onSite j Y‖ ≤ 2 := by
    exact (norm_add_le _ _).trans (by linarith)
  rw [xxEdge, norm_smul]
  have hc : ‖-((w : ℂ) / 2)‖ = |w| / 2 := by
    simp [Complex.norm_real, Real.norm_eq_abs]
  rw [hc]
  have hmul := mul_le_mul_of_nonneg_left hsum (by positivity : 0 ≤ |w| / 2)
  nlinarith

theorem xxEdge_commute_away {i j k : ι} (hik : i ≠ k) (hjk : j ≠ k)
    (w : ℝ) (A : Local) : Commute (xxEdge i j w) (onSite k A) := by
  apply Commute.smul_left
  apply Commute.add_left
  · exact (onSite_commute_of_ne hik X A).mul_left (onSite_commute_of_ne hjk X A)
  · exact (onSite_commute_of_ne hik Y A).mul_left (onSite_commute_of_ne hjk Y A)

theorem norm_commutator_le (A B : Operator ι) :
    ‖A * B - B * A‖ ≤ 2 * ‖A‖ * ‖B‖ := by
  calc
    ‖A * B - B * A‖ ≤ ‖A * B‖ + ‖B * A‖ := norm_sub_le _ _
    _ ≤ ‖A‖ * ‖B‖ + ‖B‖ * ‖A‖ := add_le_add (norm_mul_le _ _) (norm_mul_le _ _)
    _ = 2 * ‖A‖ * ‖B‖ := by ring

variable {N : ℕ}

/-- N edges on N+1 qubit sites. Weights can be zero on spectator edges. -/
def chainHamiltonian (w : Fin N → ℝ) : Operator (Fin (N + 1)) :=
  ∑ k : Fin N, xxEdge k.castSucc k.succ (w k)

theorem chainHamiltonian_isHermitian (w : Fin N → ℝ) :
    (chainHamiltonian w).IsHermitian := by
  change (∑ k : Fin N, xxEdge k.castSucc k.succ (w k)).conjTranspose = _
  rw [Matrix.conjTranspose_sum]
  apply Finset.sum_congr rfl
  intro k hk
  exact (xxEdge_isHermitian (by intro h; have := congrArg Fin.val h; simp at this) (w k)).eq

theorem chainHamiltonian_norm_le (w : Fin N → ℝ) (hw : ∀ k, |w k| ≤ 4) :
    ‖chainHamiltonian w‖ ≤ 4 * (N : ℝ) := by
  unfold chainHamiltonian
  calc
    ‖∑ k : Fin N, xxEdge k.castSucc k.succ (w k)‖ ≤
        ∑ k : Fin N, ‖xxEdge k.castSucc k.succ (w k)‖ := norm_sum_le _ _
    _ ≤ ∑ _k : Fin N, (4 : ℝ) := Finset.sum_le_sum fun k _ ↦
      (norm_xxEdge_le _ _ _).trans (hw k)
    _ = 4 * (N : ℝ) := by simp; ring

def incidentEdges (i : Fin (N + 1)) : Finset (Fin N) :=
  Finset.univ.filter (fun k ↦ k.castSucc = i ∨ k.succ = i)

theorem incidentEdges_card_le_two (i : Fin (N + 1)) : (incidentEdges i).card ≤ 2 := by
  have hl : (Finset.univ.filter (fun k : Fin N ↦ k.castSucc = i)).card ≤ 1 := by
    apply Finset.card_le_one.mpr
    intro a ha b hb
    apply Fin.ext
    exact (congrArg Fin.val (Finset.mem_filter.mp ha).2).trans
      (congrArg Fin.val (Finset.mem_filter.mp hb).2).symm
  have hr : (Finset.univ.filter (fun k : Fin N ↦ k.succ = i)).card ≤ 1 := by
    apply Finset.card_le_one.mpr
    intro a ha b hb
    apply Fin.ext
    have h := (congrArg Fin.val (Finset.mem_filter.mp ha).2).trans
      (congrArg Fin.val (Finset.mem_filter.mp hb).2).symm
    exact Nat.succ.inj h
  have hs : incidentEdges i =
      (Finset.univ.filter (fun k : Fin N ↦ k.castSucc = i)) ∪
      (Finset.univ.filter (fun k : Fin N ↦ k.succ = i)) := by
    ext k
    simp [incidentEdges]
  rw [hs]
  exact (Finset.card_union_le _ _).trans (by omega)

/-- All nonincident edges cancel from the local commutator exactly. -/
theorem chain_commutator_eq_incident_sum (w : Fin N → ℝ)
    (i : Fin (N + 1)) (A : Local) :
    chainHamiltonian w * onSite i A - onSite i A * chainHamiltonian w =
      ∑ k ∈ incidentEdges i,
        (xxEdge k.castSucc k.succ (w k) * onSite i A -
          onSite i A * xxEdge k.castSucc k.succ (w k)) := by
  unfold chainHamiltonian
  rw [Finset.sum_mul, Finset.mul_sum, ← Finset.sum_sub_distrib]
  symm
  apply Finset.sum_subset (Finset.subset_univ _)
  intro k hk hknot
  have haway : k.castSucc ≠ i ∧ k.succ ≠ i := by
    simpa [incidentEdges] using hknot
  exact sub_eq_zero.mpr (xxEdge_commute_away haway.1 haway.2 (w k) A).eq

/-- The microscopic commutator bound is independent of the number of sites.
It quantifies over every local operator of norm at most one. -/
theorem chain_local_commutator_le_sixteen (w : Fin N → ℝ)
    (hw : ∀ k, |w k| ≤ 4) (i : Fin (N + 1)) (A : Local) (hA : ‖A‖ ≤ 1) :
    ‖chainHamiltonian w * onSite i A - onSite i A * chainHamiltonian w‖ ≤ 16 := by
  have hlocal : ‖onSite i A‖ ≤ 1 := (norm_onSite_le i A).trans hA
  have hterm (k : Fin N) :
      ‖xxEdge k.castSucc k.succ (w k) * onSite i A -
        onSite i A * xxEdge k.castSucc k.succ (w k)‖ ≤ 8 := by
    have he : ‖xxEdge k.castSucc k.succ (w k)‖ ≤ 4 :=
      (norm_xxEdge_le _ _ _).trans (hw k)
    have hp : ‖xxEdge k.castSucc k.succ (w k)‖ * ‖onSite i A‖ ≤ 4 := by
      simpa using mul_le_mul he hlocal (norm_nonneg _) (by norm_num : (0 : ℝ) ≤ 4)
    have hc := norm_commutator_le (xxEdge k.castSucc k.succ (w k)) (onSite i A)
    nlinarith
  rw [chain_commutator_eq_incident_sum]
  calc
    ‖∑ k ∈ incidentEdges i,
        (xxEdge k.castSucc k.succ (w k) * onSite i A -
          onSite i A * xxEdge k.castSucc k.succ (w k))‖ ≤
        ∑ k ∈ incidentEdges i,
          ‖xxEdge k.castSucc k.succ (w k) * onSite i A -
            onSite i A * xxEdge k.castSucc k.succ (w k)‖ := norm_sum_le _ _
    _ ≤ ∑ _k ∈ incidentEdges i, (8 : ℝ) := Finset.sum_le_sum fun k _ ↦ hterm k
    _ = ((incidentEdges i).card : ℝ) * 8 := by simp
    _ ≤ 16 := by
      have hcard : ((incidentEdges i).card : ℝ) ≤ 2 := by
        exact_mod_cast incidentEdges_card_le_two i
      nlinarith

/-- The total-energy bound in terms of the number of sites, N+1. -/
theorem chainHamiltonian_norm_le_site_count (w : Fin N → ℝ) (hw : ∀ k, |w k| ≤ 4) :
    ‖chainHamiltonian w‖ ≤ 4 * ((N : ℝ) + 1) := by
  have h := chainHamiltonian_norm_le w hw
  linarith

end
end PC3084.AdmissibilityBounds

#print axioms PC3084.AdmissibilityBounds.norm_onSite_le
#print axioms PC3084.AdmissibilityBounds.chainHamiltonian_isHermitian
#print axioms PC3084.AdmissibilityBounds.chainHamiltonian_norm_le
#print axioms PC3084.AdmissibilityBounds.incidentEdges_card_le_two
#print axioms PC3084.AdmissibilityBounds.chain_local_commutator_le_sixteen
