import ExplicitWindow
import ParityGibbs
import Mathlib.LinearAlgebra.Matrix.Kronecker
import Mathlib.Analysis.Matrix.Normed
import Mathlib.Tactic.FunProp

/-!
# Family assembly support

All statements here concern explicit scalar windows, finite-size bookkeeping,
or exact spectator padding of matrix expressions. No physical admissibility
claim is assumed as an axiom or asserted without its microscopic hypotheses.
-/

open Set Filter Matrix Kronecker
open scoped Topology Matrix.Norms.Operator

namespace PC3084.AssemblyBridge

noncomputable section

open PC3084.ExplicitWindow PC3084.ScalarWindow PC3084.ParityGibbs

/-- Use a two-site chain if the rounded chain would not fit. -/
def activeLength (m : ℕ) : ℕ :=
  if chainLength m + 1 ≤ m + 2 then chainLength m else 1

lemma activeLength_positive (m : ℕ) : 0 < activeLength m := by
  unfold activeLength
  split
  · exact chainLength_pos m
  · norm_num

lemma activeLength_odd (m : ℕ) : Odd (activeLength m) := by
  unfold activeLength
  split
  · exact chainLength_odd m
  · exact ⟨0, by norm_num⟩

lemma activeLength_fits (m : ℕ) : activeLength m + 1 ≤ m + 2 := by
  unfold activeLength
  split
  · assumption
  · omega

lemma activeLength_eventually : ∀ᶠ (m : ℕ) in atTop, activeLength m = chainLength m := by
  filter_upwards [chainLength_fits_eventually] with m hm
  simp [activeLength, hm]

def firstSite (m : ℕ) : Fin (m + 2) := ⟨0, by omega⟩

def lastSite (m : ℕ) : Fin (m + 2) :=
  ⟨activeLength m, Nat.lt_of_succ_le (activeLength_fits m)⟩

lemma endpoint_sites_distinct (m : ℕ) : firstSite m ≠ lastSite m := by
  intro h
  have hv := congrArg Fin.val h
  have hp := activeLength_positive m
  simp only [firstSite, lastSite] at hv
  omega

def spectatorCount (m : ℕ) : ℕ := (m + 2) - (activeLength m + 1)

lemma total_site_count (m : ℕ) : activeLength m + 1 + spectatorCount m = m + 2 := by
  exact Nat.add_sub_of_le (activeLength_fits m)

/-- Finite-size modifications preserve every numerical growth-window condition. -/
theorem growthWindow_of_eventual_equality {C D : ℕ → ℝ → ℝ} {rate : ℝ}
    (hC : HasScalarGrowthWindow C rate)
    (hEq : ∀ᶠ (m : ℕ) in atTop, ∀ t, C m t = D m t) :
    HasScalarGrowthWindow D rate := by
  obtain ⟨hr, a, l, r, ha, hl, hwidth, hfit⟩ := hC
  refine ⟨hr, a, l, r, ha, hl, hwidth, ?_⟩
  intro ε hε
  filter_upwards [hfit ε hε, hEq] with m hm he
  intro t ht
  rw [← he t]
  exact hm t ht

/-- The fallback profile still has the unconditional rate-eight scalar window. -/
theorem fallback_scalar_window :
    HasScalarGrowthWindow (fun m t ↦ profile (activeLength m) 4 t) 8 := by
  apply growthWindow_of_eventual_equality explicit_scalar_window
  filter_upwards [activeLength_eventually] with m hm
  intro t
  rw [hm]

/-- An eventual identity of actual correlators with the explicit fallback
profile suffices to transport the numerical window. The identity is explicit. -/
theorem growthWindow_of_eventual_profile (C : ℕ → ℝ → ℝ)
    (hC : ∀ᶠ (m : ℕ) in atTop, ∀ t,
      C m t = profile (activeLength m) 4 t) : HasScalarGrowthWindow C 8 := by
  apply growthWindow_of_eventual_equality fallback_scalar_window
  filter_upwards [hC] with m hm
  intro t
  exact (hm t).symm

section Padding

variable {α β : Type*} [Fintype α] [DecidableEq α] [Fintype β] [DecidableEq β]

/-- Identity spectator padding, viewed as an actual matrix ring homomorphism. -/
def padHom : Matrix α α ℂ →+* Matrix (α × β) (α × β) ℂ where
  toFun A := A ⊗ₖ (1 : Matrix β β ℂ)
  map_one' := Matrix.one_kronecker_one
  map_mul' A B := by rw [← Matrix.mul_kronecker_mul, mul_one]
  map_zero' := Matrix.zero_kronecker _
  map_add' A B := Matrix.add_kronecker A B _

lemma padHom_continuous : Continuous (padHom (α := α) (β := β)) := by
  change Continuous (fun A : Matrix α α ℂ => fun (i j : α × β) =>
    A i.1 j.1 * (1 : Matrix β β ℂ) i.2 j.2)
  fun_prop

lemma pad_smul (z : ℂ) (A : Matrix α α ℂ) :
    padHom (β := β) (z • A) = z • padHom (β := β) A :=
  Matrix.smul_kronecker _ _ _

lemma pad_star (A : Matrix α α ℂ) :
    padHom (β := β) A.conjTranspose = (padHom (β := β) A).conjTranspose := by
  change A.conjTranspose ⊗ₖ (1 : Matrix β β ℂ) = (A ⊗ₖ (1 : Matrix β β ℂ)).conjTranspose
  rw [Matrix.conjTranspose_kronecker, Matrix.conjTranspose_one]

lemma pad_exp (A : Matrix α α ℂ) :
    padHom (β := β) (NormedSpace.exp A) = NormedSpace.exp (padHom (β := β) A) :=
  NormedSpace.map_exp padHom padHom_continuous A

lemma pad_hermitian (A : Matrix α α ℂ) (hA : A.IsHermitian) :
    (padHom (β := β) A).IsHermitian := by
  change (padHom (β := β) A).conjTranspose = padHom (β := β) A
  rw [← pad_star, hA.eq]

lemma pad_trace (A : Matrix α α ℂ) :
    (padHom (β := β) A).trace = A.trace * (Fintype.card β : ℂ) := by
  change (A ⊗ₖ (1 : Matrix β β ℂ)).trace = _
  simp [Matrix.trace_kronecker]

lemma pad_halfGibbs (H : Matrix α α ℂ) (T : ℝ) :
    halfGibbs (padHom (β := β) H) T = padHom (β := β) (halfGibbs H T) := by
  unfold halfGibbs
  rw [← pad_smul, ← pad_exp]

lemma pad_partition (H : Matrix α α ℂ) (T : ℝ) :
    partition (padHom (β := β) H) T = partition H T * (Fintype.card β : ℂ) := by
  unfold partition
  rw [← pad_smul, ← pad_exp, pad_trace]

/-- Identity spectators cancel exactly from the normalized Gibbs expression.
No approximation or thermodynamic limit is involved. -/
theorem normalizedGibbsTrace_pad [Nonempty β] (H D : Matrix α α ℂ) (T : ℝ) :
    normalizedGibbsTrace (padHom (β := β) H) (padHom (β := β) D) T =
      normalizedGibbsTrace H D T := by
  have hcard : (Fintype.card β : ℂ) ≠ 0 := by
    exact_mod_cast Fintype.card_ne_zero
  unfold normalizedGibbsTrace
  rw [pad_halfGibbs, ← pad_star, ← map_mul, ← map_mul, ← map_mul,
    pad_trace, pad_partition]
  rw [mul_div_mul_right _ _ hcard]

/-- Spectator operators commute with the padded active Hamiltonian. -/
theorem spectator_commutes (H : Matrix α α ℂ) (O : Matrix β β ℂ) :
    Commute (padHom (β := β) H) ((1 : Matrix α α ℂ) ⊗ₖ O) := by
  change (H ⊗ₖ 1) * (1 ⊗ₖ O) = (1 ⊗ₖ O) * (H ⊗ₖ 1)
  rw [← Matrix.mul_kronecker_mul, ← Matrix.mul_kronecker_mul]
  simp

def matrixHeisenberg (H A : Matrix α α ℂ) (t : ℝ) : Matrix α α ℂ :=
  NormedSpace.exp (((t : ℂ) * Complex.I) • H) * A *
    NormedSpace.exp ((-((t : ℂ) * Complex.I)) • H)

lemma pad_heisenberg (H A : Matrix α α ℂ) (t : ℝ) :
    matrixHeisenberg (padHom (β := β) H) (padHom (β := β) A) t =
      padHom (β := β) (matrixHeisenberg H A t) := by
  unfold matrixHeisenberg
  rw [← pad_smul, ← pad_exp, ← pad_smul, ← pad_exp, ← map_mul, ← map_mul]

/-- Padding preserves the complete time-dependent normalized squared
commutator, including the actual matrix exponentials. -/
theorem padded_correlator_identity [Nonempty β]
    (H A B : Matrix α α ℂ) (T t : ℝ) :
    normalizedGibbsTrace (padHom (β := β) H)
      (matrixHeisenberg (padHom (β := β) H) (padHom (β := β) A) t * padHom (β := β) B -
        padHom (β := β) B * matrixHeisenberg (padHom (β := β) H) (padHom (β := β) A) t) T =
    normalizedGibbsTrace H (matrixHeisenberg H A t * B - B * matrixHeisenberg H A t) T := by
  rw [pad_heisenberg, ← map_mul, ← map_mul, ← map_sub]
  exact normalizedGibbsTrace_pad H _ T

end Padding

end
end PC3084.AssemblyBridge
