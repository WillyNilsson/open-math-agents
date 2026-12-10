import Mathlib.Analysis.Normed.Algebra.MatrixExponential
import Mathlib.Analysis.Matrix.Normed
import Mathlib.Topology.UniformSpace.Matrix
import Mathlib.Tactic.NoncommRing

/-!
# Exact dynamics from finite commutator closure

Theorems in this file turn a finite family closed under commutation with a
Hamiltonian into an exact matrix exponential formula. The proof uses block
matrices and exponential intertwining, without an ODE uniqueness assumption.
-/

open scoped BigOperators Matrix
open NormedSpace

namespace PC3084.Dynamics

section BanachAlgebra

variable {A : Type*} [NormedRing A] [NormedAlgebra ℚ A] [CompleteSpace A]

/-- A commuting left-action generator gives exact conjugation dynamics. -/
theorem exp_conj_eq_exp_mul (D M C : A) (hDM : Commute D M)
    (hclosure : D * C - C * D = M * C) :
    exp D * C * exp (-D) = exp M * C := by
  have hintertwine : SemiconjBy C D (D - M) := by
    change C * D = (D - M) * C
    rw [sub_mul, ← hclosure]
    noncomm_ring
  have hMDM : Commute M (D - M) := hDM.symm.sub_right (Commute.refl M)
  have hsplit : exp D = exp M * exp (D - M) := by
    rw [← exp_add_of_commute hMDM]
    congr 1
    noncomm_ring
  have hinverse : exp D * exp (-D) = (1 : A) := by
    rw [← exp_add_of_commute (Commute.refl D).neg_right]
    simp
  calc
    exp D * C * exp (-D) = exp M * (exp (D - M) * C) * exp (-D) := by
      rw [hsplit]
      simp only [mul_assoc]
    _ = exp M * (C * exp D) * exp (-D) := by
      rw [← hintertwine.exp_right.eq]
    _ = exp M * C := by
      simp only [mul_assoc, hinverse, mul_one]

end BanachAlgebra

section FiniteFamily

variable {ι A : Type*} [Fintype ι] [DecidableEq ι]
  [NormedRing A] [NormedAlgebra ℂ A] [CompleteSpace A]

open scoped Matrix.Norms.Operator

set_option backward.isDefEq.respectTransparency false in
/-- Exact conjugation of every member of a finite commutator-closed family.

No linear independence of `c` is needed. The coefficient convention is row-wise:
`[H,c i] = ∑ j, K i j • c j`. -/
theorem exp_conj_family_of_commutator
    (H : A) (K : Matrix ι ι ℂ) (c : ι → A)
    (hclosure : ∀ i, H * c i - c i * H = ∑ j, K i j • c j)
    (z : ℂ) (i : ι) :
    exp (z • H) * c i * exp (-(z • H)) =
      ∑ j, (exp (z • K)) i j • c j := by
  let : NormedAlgebra ℚ A := NormedAlgebra.restrictScalars ℚ ℂ A
  let D : Matrix ι ι A := Matrix.diagonal fun _ => z • H
  let M : Matrix ι ι A := (algebraMap ℂ A).mapMatrix (z • K)
  let C : Matrix ι ι A := Matrix.of (fun k _ => c k)
  have hDM : Commute D M := by
    change D * M = M * D
    ext k l
    simp only [D, Matrix.diagonal_mul, Matrix.mul_diagonal]
    exact (Algebra.commutes (z * K k l) (z • H)).symm
  have hblocks : D * C - C * D = M * C := by
    ext k l
    change (D * C) k l - (C * D) k l = (M * C) k l
    dsimp only [D]
    rw [Matrix.diagonal_mul, Matrix.mul_diagonal]
    change (z • H) * c k - c k * (z • H) =
      ∑ j, (algebraMap ℂ A) (z * K k j) * c j
    rw [smul_mul_assoc, mul_smul_comm, ← smul_sub, hclosure k, Finset.smul_sum]
    simp only [Algebra.algebraMap_eq_smul_one, smul_mul_assoc, one_mul, smul_smul]
  have hblockexp := exp_conj_eq_exp_mul D M C hDM hblocks
  have hmap : exp M = (algebraMap ℂ A).mapMatrix (exp (z • K)) := by
    symm
    exact map_exp ((algebraMap ℂ A).mapMatrix)
      (continuous_id.matrix_map (continuous_algebraMap ℂ A)) (z • K)
  have hexpD : exp D = Matrix.diagonal (fun _ => exp (z • H)) := by
    simpa only [D, Pi.exp_def] using Matrix.exp_diagonal (fun _ : ι => z • H)
  have hexpnegD : exp (-D) = Matrix.diagonal (fun _ => exp (-(z • H))) := by
    rw [show -D = Matrix.diagonal (fun _ : ι => -(z • H)) by
      simp only [D, Matrix.diagonal_neg]]
    simpa only [Pi.exp_def] using Matrix.exp_diagonal (fun _ : ι => -(z • H))
  have hentry := congrArg (fun B : Matrix ι ι A => B i i) hblockexp
  rw [hexpD, hexpnegD, hmap, Matrix.mul_diagonal, Matrix.diagonal_mul] at hentry
  simpa only [C, Matrix.of_apply, Matrix.mul_apply, RingHom.mapMatrix_apply,
    Matrix.map_apply, Algebra.algebraMap_eq_smul_one, smul_mul_assoc, one_mul] using hentry

end FiniteFamily

section MatrixFamily

variable {ι n : Type*} [Fintype ι] [DecidableEq ι] [Fintype n] [DecidableEq n]

open scoped Matrix.Norms.Operator

/-- The finite-dimensional matrix specialization, with no choice of norm in its statement. -/
theorem matrix_exp_conj_family_of_commutator
    (H : Matrix n n ℂ) (K : Matrix ι ι ℂ) (c : ι → Matrix n n ℂ)
    (hclosure : ∀ i, H * c i - c i * H = ∑ j, K i j • c j)
    (z : ℂ) (i : ι) :
    exp (z • H) * c i * exp (-(z • H)) =
      ∑ j, (exp (z • K)) i j • c j :=
  exp_conj_family_of_commutator H K c hclosure z i

/-- Physical Heisenberg convention for annihilation operators with negative
coefficient-matrix commutator closure. -/
theorem heisenberg_of_negative_commutator_closure
    (H : Matrix n n ℂ) (K : Matrix ι ι ℂ) (c : ι → Matrix n n ℂ)
    (hclosure : ∀ i, H * c i - c i * H = -(∑ j, K i j • c j))
    (t : ℝ) (i : ι) :
    exp (((t : ℂ) * Complex.I) • H) * c i *
        exp ((-((t : ℂ) * Complex.I)) • H) =
      ∑ j, (exp ((-((t : ℂ) * Complex.I)) • K)) i j • c j := by
  have h : ∀ i, H * c i - c i * H = ∑ j, (-K) i j • c j := by
    intro j
    simpa only [Matrix.neg_apply, neg_smul, Finset.sum_neg_distrib] using hclosure j
  simpa only [smul_neg, neg_smul] using
    matrix_exp_conj_family_of_commutator H (-K) c h ((t : ℂ) * Complex.I) i

/-- Heisenberg conjugation by a Hermitian generator respects adjoints when the
complex time coefficient is purely imaginary. -/
theorem matrix_exp_conj_adjoint
    (H B : Matrix n n ℂ) (hH : H.IsHermitian) (z : ℂ) (hz : star z = -z) :
    (exp (z • H) * B * exp ((-z) • H)).conjTranspose =
      exp (z • H) * B.conjTranspose * exp ((-z) • H) := by
  simp only [Matrix.conjTranspose_mul, ← Matrix.exp_conjTranspose,
    Matrix.conjTranspose_smul, hH.eq, star_neg, hz, neg_neg, mul_assoc]

/-- Exact dynamics of the Hermitian Majorana-type probe `c i + (c i)†`.
The annihilation and creation coefficients are conjugates of one another. -/
theorem heisenberg_probe_of_negative_commutator_closure
    (H : Matrix n n ℂ) (K : Matrix ι ι ℂ) (c : ι → Matrix n n ℂ)
    (hH : H.IsHermitian)
    (hclosure : ∀ i, H * c i - c i * H = -(∑ j, K i j • c j))
    (t : ℝ) (i : ι) :
    exp (((t : ℂ) * Complex.I) • H) * (c i + (c i).conjTranspose) *
        exp ((-((t : ℂ) * Complex.I)) • H) =
      (∑ j, (exp ((-((t : ℂ) * Complex.I)) • K)) i j • c j) +
      ∑ j, star ((exp ((-((t : ℂ) * Complex.I)) • K)) i j) •
        (c j).conjTranspose := by
  have hz : star ((t : ℂ) * Complex.I) = -((t : ℂ) * Complex.I) := by simp
  have hc := heisenberg_of_negative_commutator_closure H K c hclosure t i
  have hcdag := congrArg Matrix.conjTranspose hc
  rw [matrix_exp_conj_adjoint H (c i) hH _ hz] at hcdag
  rw [mul_add, add_mul, hc, hcdag]
  simp only [Matrix.conjTranspose_sum, Matrix.conjTranspose_smul]

end MatrixFamily

#print axioms exp_conj_eq_exp_mul
#print axioms exp_conj_family_of_commutator
#print axioms matrix_exp_conj_family_of_commutator
#print axioms heisenberg_of_negative_commutator_closure
#print axioms matrix_exp_conj_adjoint
#print axioms heisenberg_probe_of_negative_commutator_closure

end PC3084.Dynamics
