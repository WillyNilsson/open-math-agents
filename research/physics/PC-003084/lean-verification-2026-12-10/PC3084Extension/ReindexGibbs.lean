import AssemblyBridge
import QubitConfiguration
import Mathlib.Analysis.CStarAlgebra.Matrix
import Mathlib.Analysis.CStarAlgebra.Hom
import Mathlib.LinearAlgebra.Matrix.Reindex

/-! Exact norm and thermal invariance under basis relabeling, and exact
operator-norm invariance under nonempty identity spectator padding. -/

open Matrix Kronecker
open scoped Matrix.Norms.L2Operator
namespace PC3084.ReindexGibbs
noncomputable section

open PC3084.AssemblyBridge PC3084.ParityGibbs

variable {α β : Type*} [Fintype α] [DecidableEq α] [Fintype β] [DecidableEq β]

def relabelHom (e : α ≃ β) : Matrix α α ℂ →⋆ₐ[ℂ] Matrix β β ℂ where
  __ := (Matrix.reindexAlgEquiv ℂ ℂ e).toAlgHom
  map_star' _ := rfl

lemma relabel_injective (e : α ≃ β) : Function.Injective (relabelHom e) :=
  (Matrix.reindexAlgEquiv ℂ ℂ e).injective

lemma relabel_norm (e : α ≃ β) (A : Matrix α α ℂ) : ‖relabelHom e A‖ = ‖A‖ :=
  NonUnitalStarAlgHom.norm_map (relabelHom e) (relabel_injective e) A

lemma relabel_continuous (e : α ≃ β) : Continuous (relabelHom e) :=
  (NonUnitalStarAlgHom.isometry (relabelHom e) (relabel_injective e)).continuous

open scoped Matrix.Norms.Operator in
lemma relabel_exp (e : α ≃ β) (A : Matrix α α ℂ) :
    relabelHom e (NormedSpace.exp A) = NormedSpace.exp (relabelHom e A) :=
  NormedSpace.map_exp (relabelHom e).toAlgHom.toRingHom (relabel_continuous e) A

lemma relabel_trace (e : α ≃ β) (A : Matrix α α ℂ) :
    (relabelHom e A).trace = A.trace := by
  change (∑ i, A (e.symm i) (e.symm i)) = ∑ i, A i i
  exact e.symm.sum_comp (fun i ↦ A i i)

lemma relabel_star (e : α ≃ β) (A : Matrix α α ℂ) :
    relabelHom e A.conjTranspose = (relabelHom e A).conjTranspose := rfl

lemma relabel_hermitian (e : α ≃ β) (A : Matrix α α ℂ) (hA : A.IsHermitian) :
    (relabelHom e A).IsHermitian := by
  change (relabelHom e A).conjTranspose = relabelHom e A
  rw [← relabel_star, hA.eq]

lemma relabel_halfGibbs (e : α ≃ β) (H : Matrix α α ℂ) (T : ℝ) :
    halfGibbs (relabelHom e H) T = relabelHom e (halfGibbs H T) := by
  unfold halfGibbs
  rw [← map_smul, ← relabel_exp]

lemma relabel_partition (e : α ≃ β) (H : Matrix α α ℂ) (T : ℝ) :
    partition (relabelHom e H) T = partition H T := by
  unfold partition
  rw [← map_smul, ← relabel_exp, relabel_trace]

theorem normalizedGibbsTrace_relabel (e : α ≃ β) (H D : Matrix α α ℂ) (T : ℝ) :
    normalizedGibbsTrace (relabelHom e H) (relabelHom e D) T = normalizedGibbsTrace H D T := by
  unfold normalizedGibbsTrace
  rw [relabel_halfGibbs, ← relabel_star, ← map_mul, ← map_mul, ← map_mul,
    relabel_trace, relabel_partition]

lemma relabel_heisenberg (e : α ≃ β) (H A : Matrix α α ℂ) (t : ℝ) :
    matrixHeisenberg (relabelHom e H) (relabelHom e A) t =
      relabelHom e (matrixHeisenberg H A t) := by
  unfold matrixHeisenberg
  rw [← map_smul, ← relabel_exp, ← map_smul, ← relabel_exp, ← map_mul, ← map_mul]

theorem relabeled_correlator_identity (e : α ≃ β)
    (H A B : Matrix α α ℂ) (T t : ℝ) :
    normalizedGibbsTrace (relabelHom e H)
      (matrixHeisenberg (relabelHom e H) (relabelHom e A) t * relabelHom e B -
        relabelHom e B * matrixHeisenberg (relabelHom e H) (relabelHom e A) t) T =
    normalizedGibbsTrace H (matrixHeisenberg H A t * B - B * matrixHeisenberg H A t) T := by
  rw [relabel_heisenberg, ← map_mul, ← map_mul, ← map_sub]
  exact normalizedGibbsTrace_relabel e H _ T

def padStarHom : Matrix α α ℂ →⋆ₙₐ[ℂ] Matrix (α × β) (α × β) ℂ where
  toFun := padHom (β := β)
  map_zero' := map_zero padHom
  map_add' := map_add padHom
  map_mul' := map_mul padHom
  map_smul' := pad_smul
  map_star' := pad_star

lemma pad_injective [Nonempty β] : Function.Injective (padStarHom (α := α) (β := β)) := by
  intro A B h
  let j : β := Classical.choice inferInstance
  ext x y
  have he := congrArg (fun M : Matrix (α × β) (α × β) ℂ ↦ M (x, j) (y, j)) h
  simpa [padStarHom, padHom, Matrix.kronecker_apply] using he

/-- The active Hamiltonian and commutator retain exactly their Euclidean
operator norm after adding nonempty identity spectators. -/
theorem pad_norm [Nonempty β] (A : Matrix α α ℂ) :
    ‖padHom (β := β) A‖ = ‖A‖ :=
  NonUnitalStarAlgHom.norm_map padStarHom pad_injective A

end
end PC3084.ReindexGibbs
