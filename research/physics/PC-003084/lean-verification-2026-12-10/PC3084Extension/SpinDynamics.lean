import SpinTransfer
import OneParticleTransfer
import ParityGibbs
import Mathlib.Analysis.Normed.Algebra.MatrixExponential
import Mathlib.Topology.Algebra.InfiniteSum.Module
import Mathlib.Tactic.FunProp
import Mathlib.Tactic.Abel

/-!
# Exact second-quantized Heisenberg evolution

The proof uses an actual rectangular intertwiner, matrix exponential power
series, and Kronecker-sum factorization. No dynamical identity is an axiom.
-/

open Matrix Kronecker
open scoped BigOperators Matrix.Norms.Operator

namespace PC3084.SpinDynamics

noncomputable section

open PC3084.SpinTransfer PC3084.OneParticleTransfer

section Rectangular

variable {α β : Type*} [Fintype α] [DecidableEq α] [Fintype β] [DecidableEq β]

/-- Matrix exponentiation preserves a rectangular intertwining identity. -/
theorem rectangular_exp_intertwine
    (A : Matrix α α ℂ) (B : Matrix β β ℂ) (X : Matrix α β ℂ)
    (h : A * X = X * B) : NormedSpace.exp A * X = X * NormedSpace.exp B := by
  have hp : ∀ k : ℕ, A ^ k * X = X * B ^ k := by
    intro k
    induction k with
    | zero => simp
    | succ k ih =>
        rw [pow_succ, pow_succ, Matrix.mul_assoc, h, ← Matrix.mul_assoc, ih,
          Matrix.mul_assoc]
  let R : Matrix α α ℂ →+ Matrix α β ℂ :=
    { toFun := fun Y => Y * X
      map_zero' := Matrix.zero_mul _
      map_add' := fun Y Z => Matrix.add_mul Y Z X }
  let L : Matrix β β ℂ →+ Matrix α β ℂ :=
    { toFun := fun Y => X * Y
      map_zero' := Matrix.mul_zero _
      map_add' := fun Y Z => Matrix.mul_add X Y Z }
  have hR := (NormedSpace.exp_series_hasSum_exp' (𝕂 := ℂ) A).map R
    (continuous_id.matrix_mul continuous_const)
  have hL := (NormedSpace.exp_series_hasSum_exp' (𝕂 := ℂ) B).map L
    (continuous_const.matrix_mul continuous_id)
  have heq : (fun k : ℕ => R (((k.factorial : ℂ)⁻¹) • A ^ k)) =
      (fun k : ℕ => L (((k.factorial : ℂ)⁻¹) • B ^ k)) := by
    funext k
    change (((k.factorial : ℂ)⁻¹) • A ^ k) * X = X * (((k.factorial : ℂ)⁻¹) • B ^ k)
    rw [Matrix.smul_mul, Matrix.mul_smul, hp k]
  simp only [Function.comp_def] at hR hL
  rw [heq] at hR
  exact hR.unique hL

end Rectangular

section StackedOperators

variable {ι α : Type*} [Fintype ι] [DecidableEq ι] [Fintype α] [DecidableEq α]

def stack (c : ι → Matrix α α ℂ) : Matrix (ι × α) α ℂ :=
  fun ia b => c ia.1 ia.2 b

lemma stack_add (c d : ι → Matrix α α ℂ) :
    stack (fun i => c i + d i) = stack c + stack d := rfl

lemma stack_right_mul (c : ι → Matrix α α ℂ) (B : Matrix α α ℂ) :
    stack c * B = stack (fun i => c i * B) := rfl

lemma tensor_mul_stack (A : Matrix ι ι ℂ) (B : Matrix α α ℂ)
    (c : ι → Matrix α α ℂ) :
    (A ⊗ₖ B) * stack c = stack (fun i => ∑ j, A i j • (B * c j)) := by
  ext ⟨i, a⟩ b
  simp only [Matrix.mul_apply, Matrix.kronecker_apply, stack, Matrix.sum_apply,
    Matrix.smul_apply, smul_eq_mul, Fintype.sum_prod_type, Finset.mul_sum, mul_assoc]

lemma left_tensor_stack (B : Matrix α α ℂ) (c : ι → Matrix α α ℂ) :
    ((1 : Matrix ι ι ℂ) ⊗ₖ B) * stack c = stack (fun i => B * c i) := by
  rw [tensor_mul_stack]
  congr 1
  funext i
  simp [Matrix.one_apply, ite_smul]

lemma right_tensor_stack (A : Matrix ι ι ℂ) (c : ι → Matrix α α ℂ) :
    (A ⊗ₖ (1 : Matrix α α ℂ)) * stack c = stack (fun i => ∑ j, A i j • c j) := by
  rw [tensor_mul_stack]
  simp

lemma closure_intertwiner (H : Matrix α α ℂ) (h : Matrix ι ι ℂ)
    (c : ι → Matrix α α ℂ)
    (hc : ∀ i, H * c i - c i * H = -(∑ j, h i j • c j)) :
    (h ⊗ₖ (1 : Matrix α α ℂ) + (1 : Matrix ι ι ℂ) ⊗ₖ H) * stack c = stack c * H := by
  rw [Matrix.add_mul, right_tensor_stack, left_tensor_stack, stack_right_mul, ← stack_add]
  congr 1
  funext i
  have hi := (sub_eq_iff_eq_add).mp (hc i)
  rw [hi]
  abel

lemma exp_neg_smul_mul (A : Matrix α α ℂ) (z : ℂ) :
    NormedSpace.exp ((-z) • A) * NormedSpace.exp (z • A) = 1 := by
  rw [neg_smul, ← Matrix.exp_add_of_commute _ _ (Commute.refl (z • A)).neg_left,
    neg_add_cancel, NormedSpace.exp_zero]

lemma exp_smul_mul_neg (A : Matrix α α ℂ) (z : ℂ) :
    NormedSpace.exp (z • A) * NormedSpace.exp ((-z) • A) = 1 := by
  rw [neg_smul, ← Matrix.exp_add_of_commute _ _ (Commute.refl (z • A)).neg_right,
    add_neg_cancel, NormedSpace.exp_zero]

/-- Exact matrix-exponential evolution of any finite operator family with a
closed linear commutator equation. The propagator identity is derived here. -/
theorem heisenberg_of_closed_commutator (H : Matrix α α ℂ) (h : Matrix ι ι ℂ)
    (c : ι → Matrix α α ℂ)
    (hc : ∀ i, H * c i - c i * H = -(∑ j, h i j • c j)) (z : ℂ) (i : ι) :
    NormedSpace.exp (z • H) * c i * NormedSpace.exp ((-z) • H) =
      ∑ j, NormedSpace.exp ((-z) • h) i j • c j := by
  have hs : ((z • h) ⊗ₖ (1 : Matrix α α ℂ) + (1 : Matrix ι ι ℂ) ⊗ₖ (z • H)) * stack c =
      stack c * (z • H) := by
    rw [Matrix.smul_kronecker, Matrix.kronecker_smul, ← smul_add,
      Matrix.smul_mul, closure_intertwiner H h c hc, Matrix.mul_smul]
  have he := rectangular_exp_intertwine
    ((z • h) ⊗ₖ (1 : Matrix α α ℂ) + (1 : Matrix ι ι ℂ) ⊗ₖ (z • H))
    (z • H) (stack c) hs
  rw [exp_kronecker_sum] at he
  have he' := congrArg
    (fun Y : Matrix (ι × α) α ℂ =>
      (NormedSpace.exp ((-z) • h) ⊗ₖ (1 : Matrix α α ℂ)) * Y *
        NormedSpace.exp ((-z) • H)) he
  have hl :
      (NormedSpace.exp ((-z) • h) ⊗ₖ (1 : Matrix α α ℂ)) *
          ((NormedSpace.exp (z • h) ⊗ₖ NormedSpace.exp (z • H)) * stack c) *
            NormedSpace.exp ((-z) • H) =
        stack (fun k => NormedSpace.exp (z • H) * c k * NormedSpace.exp ((-z) • H)) := by
    rw [← Matrix.mul_assoc, ← Matrix.mul_kronecker_mul, exp_neg_smul_mul,
      Matrix.one_mul, left_tensor_stack, stack_right_mul]
  have hr :
      (NormedSpace.exp ((-z) • h) ⊗ₖ (1 : Matrix α α ℂ)) *
          (stack c * NormedSpace.exp (z • H)) * NormedSpace.exp ((-z) • H) =
        stack (fun k => ∑ j, NormedSpace.exp ((-z) • h) k j • c j) := by
    rw [Matrix.mul_assoc, Matrix.mul_assoc, exp_smul_mul_neg, Matrix.mul_one,
      right_tensor_stack]
  rw [hl, hr] at he'
  ext a b
  exact congrArg (fun M : Matrix (ι × α) α ℂ => M (i, a) b) he'

end StackedOperators

def chainOneParticle (n : ℕ) (w : Fin n → ℝ) : Matrix (Fin (n + 1)) (Fin (n + 1)) ℂ :=
  ∑ i, (w i : ℂ) •
    (Matrix.single i.castSucc i.succ 1 + Matrix.single i.succ i.castSucc 1)

theorem secondQuantized_add (n : ℕ) (h k : Matrix (Fin n) (Fin n) ℂ) :
    secondQuantized n (h + k) = secondQuantized n h + secondQuantized n k := by
  simp [secondQuantized, add_smul, Finset.sum_add_distrib]

theorem secondQuantized_smul (n : ℕ) (z : ℂ) (h : Matrix (Fin n) (Fin n) ℂ) :
    secondQuantized n (z • h) = z • secondQuantized n h := by
  simp [secondQuantized, mul_smul, Finset.smul_sum]

set_option backward.isDefEq.respectTransparency false in
theorem secondQuantized_sum (n : ℕ) {ι : Type*} [Fintype ι]
    (h : ι → Matrix (Fin n) (Fin n) ℂ) :
    secondQuantized n (∑ a, h a) = ∑ a, secondQuantized n (h a) := by
  simp only [secondQuantized, Matrix.sum_apply, Finset.sum_apply, Finset.sum_smul]
  calc
    (∑ i, ∑ j, ∑ a, h a i j • (creator n i * annihilator n j)) =
        ∑ i, ∑ a, ∑ j, h a i j • (creator n i * annihilator n j) := by
          apply Finset.sum_congr rfl
          intro i _
          exact Finset.sum_comm
    _ = _ := Finset.sum_comm

theorem secondQuantized_single (n : ℕ) (i j : Fin n) :
    secondQuantized n (Matrix.single i j (1 : ℂ)) = creator n i * annihilator n j := by
  simp [secondQuantized, Matrix.single, Matrix.of_apply, ite_smul, ite_and, eq_comm]

set_option backward.isDefEq.respectTransparency false in
/-- The physical XX chain and its one-particle matrix are exactly related by
the concrete second-quantization map, with no spectral identity assumed. -/
theorem chain_secondQuantization (n : ℕ) (w : Fin n → ℝ) :
    secondQuantized (n + 1) (chainOneParticle n w) = chainHamiltonian n w := by
  unfold chainOneParticle chainHamiltonian
  rw [secondQuantized_sum]
  apply Finset.sum_congr rfl
  intro i _
  rw [secondQuantized_smul, secondQuantized_add,
    secondQuantized_single, secondQuantized_single]
  rfl

/-- Actual second-quantized propagator, proved from the concrete CAR. -/
theorem secondQuantized_evolution (n : ℕ) (h : Matrix (Fin n) (Fin n) ℂ)
    (z : ℂ) (k : Fin n) :
    NormedSpace.exp (z • secondQuantized n h) * annihilator n k *
        NormedSpace.exp ((-z) • secondQuantized n h) =
      ∑ j, NormedSpace.exp ((-z) • h) k j • annihilator n j := by
  apply heisenberg_of_closed_commutator (secondQuantized n h) h (annihilator n)
  intro i
  exact secondQuantized_commutator n h i

theorem chain_annihilator_evolution (n : ℕ) (w : Fin n → ℝ)
    (z : ℂ) (k : Fin (n + 1)) :
    NormedSpace.exp (z • chainHamiltonian n w) * annihilator (n + 1) k *
        NormedSpace.exp ((-z) • chainHamiltonian n w) =
      ∑ j, NormedSpace.exp ((-z) • chainOneParticle n w) k j • annihilator (n + 1) j := by
  rw [← chain_secondQuantization]
  exact secondQuantized_evolution (n + 1) (chainOneParticle n w) z k

def timeEvolution {α : Type*} [Fintype α] [DecidableEq α]
    (H A : Matrix α α ℂ) (t : ℝ) : Matrix α α ℂ :=
  NormedSpace.exp (((t : ℂ) * Complex.I) • H) * A *
    NormedSpace.exp ((-((t : ℂ) * Complex.I)) • H)

def chainPropagator (n : ℕ) (w : Fin n → ℝ) (t : ℝ) :
    Matrix (Fin (n + 1)) (Fin (n + 1)) ℂ :=
  NormedSpace.exp ((-((t : ℂ) * Complex.I)) • chainOneParticle n w)

lemma exp_time_star {α : Type*} [Fintype α] [DecidableEq α]
    (H : Matrix α α ℂ) (t : ℝ) (hH : H.IsHermitian) :
    (NormedSpace.exp (((t : ℂ) * Complex.I) • H))ᴴ =
      NormedSpace.exp ((-((t : ℂ) * Complex.I)) • H) := by
  rw [← Matrix.exp_conjTranspose, Matrix.conjTranspose_smul, hH.eq]
  congr 2
  simp

lemma timeEvolution_star {α : Type*} [Fintype α] [DecidableEq α]
    (H A : Matrix α α ℂ) (t : ℝ) (hH : H.IsHermitian) :
    timeEvolution H Aᴴ t = (timeEvolution H A t)ᴴ := by
  have hm : (NormedSpace.exp ((-((t : ℂ) * Complex.I)) • H))ᴴ =
      NormedSpace.exp (((t : ℂ) * Complex.I) • H) := by
    simpa only [Complex.ofReal_neg, neg_mul, neg_neg] using exp_time_star H (-t) hH
  unfold timeEvolution
  rw [Matrix.conjTranspose_mul, Matrix.conjTranspose_mul, exp_time_star H t hH, hm]
  exact Matrix.mul_assoc _ _ _

lemma timeEvolution_add {α : Type*} [Fintype α] [DecidableEq α]
    (H A B : Matrix α α ℂ) (t : ℝ) :
    timeEvolution H (A + B) t = timeEvolution H A t + timeEvolution H B t := by
  simp only [timeEvolution, Matrix.mul_add, Matrix.add_mul]

theorem chain_source_evolution (n : ℕ) (w : Fin n → ℝ) (t : ℝ) :
    timeEvolution (chainHamiltonian n w) (onSite (n + 1) 0 pauliX) t =
      fermionField (n + 1) (fun j => chainPropagator n w t 0 j) := by
  have ha : timeEvolution (chainHamiltonian n w) (annihilator (n + 1) 0) t =
      ∑ j, chainPropagator n w t 0 j • annihilator (n + 1) j :=
    chain_annihilator_evolution n w ((t : ℂ) * Complex.I) 0
  have hb : timeEvolution (chainHamiltonian n w) (creator (n + 1) 0) t =
      ∑ j, star (chainPropagator n w t 0 j) • creator (n + 1) j := by
    unfold creator
    rw [timeEvolution_star _ _ _ (chainHamiltonian_hermitian n w), ha,
      Matrix.conjTranspose_sum]
    apply Finset.sum_congr rfl
    intro j _
    rw [Matrix.conjTranspose_smul]
  rw [← source_pauli_field, timeEvolution_add, ha, hb]
  simp only [fermionField, Finset.sum_add_distrib]

/-- Exact endpoint commutator for an arbitrary real-weight XX chain, expressed
in terms of its actual one-particle matrix exponential. -/
theorem chain_endpoint_commutator (n : ℕ) (w : Fin n → ℝ) (t : ℝ) :
    comm (timeEvolution (chainHamiltonian n w) (onSite (n + 1) 0 pauliX) t) (endpointX n) =
      (star (chainPropagator n w t 0 (Fin.last n)) -
        chainPropagator n w t 0 (Fin.last n)) • parity (n + 1) := by
  rw [chain_source_evolution, field_endpoint_commutator]

/-- The literal normalized Gibbs correlator of the actual XX chain equals its
endpoint transition channel, at every positive temperature. Dynamics, parity,
and Gibbs normalization have all been proved in the imported modules. -/
theorem chain_gibbs_correlator (n : ℕ) (w : Fin n → ℝ) (t T : ℝ) (hT : 0 < T) :
    PC3084.ParityGibbs.normalizedGibbsTrace (chainHamiltonian n w)
      (comm (timeEvolution (chainHamiltonian n w) (onSite (n + 1) 0 pauliX) t) (endpointX n)) T =
      Complex.normSq (star (chainPropagator n w t 0 (Fin.last n)) -
        chainPropagator n w t 0 (Fin.last n)) := by
  rw [chain_endpoint_commutator]
  apply PC3084.ParityGibbs.normalizedGibbsTrace_smul_unitary
  · exact chainHamiltonian_hermitian n w
  · exact hT
  · rw [parity_star, parity_sq]
  · exact (chainHamiltonian_parity_commutes n w).symm

#print axioms heisenberg_of_closed_commutator
#print axioms chain_annihilator_evolution
#print axioms chain_source_evolution
#print axioms chain_gibbs_correlator

end
end PC3084.SpinDynamics
