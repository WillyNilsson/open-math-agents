import SpinDynamics
import SpinNorms
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.SpecialFunctions.Exponential
import Mathlib.Analysis.CStarAlgebra.Basic

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator

namespace PC3084.DuhamelStability
noncomputable section
open PC3084.SpinTransfer PC3084.SpinDynamics

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

def propagator (H : Matrix ι ι ℂ) (t : ℝ) : Matrix ι ι ℂ :=
  NormedSpace.exp (t • (Complex.I • H))

lemma propagator_eq (H : Matrix ι ι ℂ) (t : ℝ) :
    propagator H t = NormedSpace.exp (((t : ℂ)*Complex.I) • H) := by
  unfold propagator
  congr 1
  exact (smul_assoc t Complex.I H).symm

lemma propagator_zero (H : Matrix ι ι ℂ) : propagator H 0 = 1 := by
  simp [propagator]

lemma propagator_unitary (H : Matrix ι ι ℂ) (hH : H.IsHermitian) (t : ℝ) :
    propagator H t ∈ unitary (Matrix ι ι ℂ) := by
  rw [propagator_eq]
  change _ ∈ Matrix.unitaryGroup ι ℂ
  apply Matrix.mem_unitaryGroup_iff.mpr
  change NormedSpace.exp (((t : ℂ)*Complex.I) • H) *
    (NormedSpace.exp (((t : ℂ)*Complex.I) • H))ᴴ = 1
  rw [exp_time_star H t hH]
  exact exp_smul_mul_neg H ((t : ℂ)*Complex.I)

lemma propagator_norm [Nonempty ι] (H : Matrix ι ι ℂ) (hH : H.IsHermitian) (t : ℝ) :
    ‖propagator H t‖ = 1 :=
  CStarRing.norm_of_mem_unitary (propagator_unitary H hH t)

lemma propagator_derivative (H : Matrix ι ι ℂ) (t : ℝ) :
    HasDerivAt (propagator H) (propagator H t * (Complex.I • H)) t :=
  hasDerivAt_exp_smul_const (Complex.I • H) t

lemma propagator_derivative_left (H : Matrix ι ι ℂ) (t : ℝ) :
    HasDerivAt (propagator H) ((Complex.I • H) * propagator H t) t :=
  hasDerivAt_exp_smul_const' (Complex.I • H) t

lemma product_path_derivative (H V : Matrix ι ι ℂ) (t s : ℝ) :
    HasDerivAt (fun r : ℝ ↦ propagator (H+V) (t-r) * propagator H r)
      (propagator (H+V) (t-s) * (-Complex.I • V) * propagator H s) s := by
  have hl := (propagator_derivative (H+V) (t-s)).scomp s ((hasDerivAt_id s).const_sub t)
  have hr := propagator_derivative_left H s
  convert hl.mul hr using 1
  all_goals try simp only [Function.comp_apply, neg_smul, one_smul, smul_add, smul_mul_assoc, mul_smul_comm]
  all_goals noncomm_ring

/-- Finite-matrix Duhamel estimate, obtained by differentiating a product of
two unitary propagators and applying the Banach-space mean value inequality. -/
theorem propagator_perturbation_bound (H V : Matrix ι ι ℂ)
    (hH : H.IsHermitian) (hV : V.IsHermitian) (t : ℝ) :
    ‖propagator (H+V) t - propagator H t‖ ≤ |t| * ‖V‖ := by
  have hnorm (s : ℝ) :
      ‖propagator (H+V) (t-s) * (-Complex.I • V) * propagator H s‖ ≤ ‖V‖ := by
    rw [CStarRing.norm_mul_mem_unitary _ (propagator_unitary H hH s),
      CStarRing.norm_mem_unitary_mul _ (propagator_unitary (H+V) (hH.add hV) (t-s)),
      norm_smul]
    simp
  have hmv := (convex_univ : Convex ℝ (Set.univ : Set ℝ)).norm_image_sub_le_of_norm_hasDerivWithin_le
    (fun s _ ↦ (product_path_derivative H V t s).hasDerivWithinAt)
    (fun s _ ↦ hnorm s) (Set.mem_univ (0 : ℝ)) (Set.mem_univ t)
  simpa only [sub_self, sub_zero, propagator_zero, one_mul, mul_one,
    norm_sub_rev, Real.norm_eq_abs, mul_comm] using hmv

lemma evolution_eq (H A : Matrix ι ι ℂ) (t : ℝ) :
    timeEvolution H A t = propagator H t * A * propagator H (-t) := by
  rw [propagator_eq, propagator_eq]
  simp only [timeEvolution, Complex.ofReal_neg, neg_mul]

/-- Perturbing any finite Hermitian Hamiltonian changes a Heisenberg observable
by at most twice time times perturbation norm times observable norm. -/
theorem evolution_perturbation_bound (H V A : Matrix ι ι ℂ)
    (hH : H.IsHermitian) (hV : V.IsHermitian) (t : ℝ) :
    ‖timeEvolution (H+V) A t - timeEvolution H A t‖ ≤ 2*|t| * ‖V‖ * ‖A‖ := by
  rw [evolution_eq, evolution_eq]
  have heq : propagator (H+V) t * A * propagator (H+V) (-t) -
      propagator H t * A * propagator H (-t) =
      (propagator (H+V) t - propagator H t) * A * propagator (H+V) (-t) +
        propagator H t * A * (propagator (H+V) (-t) - propagator H (-t)) := by
    noncomm_ring
  rw [heq]
  calc
    _ ≤ ‖(propagator (H+V) t - propagator H t) * A * propagator (H+V) (-t)‖ +
        ‖propagator H t * A * (propagator (H+V) (-t) - propagator H (-t))‖ := norm_add_le _ _
    _ = ‖(propagator (H+V) t - propagator H t) * A‖ +
        ‖A * (propagator (H+V) (-t) - propagator H (-t))‖ := by
      rw [CStarRing.norm_mul_mem_unitary _ (propagator_unitary (H+V) (hH.add hV) (-t)),
        mul_assoc, CStarRing.norm_mem_unitary_mul _ (propagator_unitary H hH t)]
    _ ≤ ‖propagator (H+V) t - propagator H t‖ * ‖A‖ +
        ‖A‖ * ‖propagator (H+V) (-t) - propagator H (-t)‖ :=
      add_le_add (norm_mul_le _ _) (norm_mul_le _ _)
    _ ≤ (|t| * ‖V‖)*‖A‖ + ‖A‖ * (|-t| * ‖V‖) := by
      exact add_le_add
        (mul_le_mul_of_nonneg_right (propagator_perturbation_bound H V hH hV t) (norm_nonneg _))
        (mul_le_mul_of_nonneg_left (propagator_perturbation_bound H V hH hV (-t)) (norm_nonneg _))
    _ = _ := by rw [abs_neg]; ring

end
end PC3084.DuhamelStability
