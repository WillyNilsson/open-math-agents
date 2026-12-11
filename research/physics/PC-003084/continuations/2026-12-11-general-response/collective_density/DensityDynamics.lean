import DensityCAR

/-! Identification of the CAR density bound with actual Pauli-Z observables
evolved by an arbitrary finite Hermitian number-conserving quadratic Hamiltonian. -/

open Matrix Kronecker
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.CollectiveDensity
noncomputable section
open PC3084.SpinTransfer PC3084.SpinNorms PC3084.SpinDynamics

lemma occupation_onSite (n : ℕ) (j : Fin n) :
    creator n j * annihilator n j = onSite n j (upper * lower) := by
  induction n with
  | zero => exact Fin.elim0 j
  | succ n ih =>
      refine Fin.lastCases ?_ (fun k ↦ ?_) j
      · rw [creator_last, annihilator_last, onSite_last,
          ← Matrix.mul_kronecker_mul, parity_sq]
      · rw [creator_castSucc, annihilator_castSucc, onSite_castSucc,
          ← Matrix.mul_kronecker_mul, Matrix.one_mul, ih]

lemma oneQubit_density : (2 : ℂ) • (upper * lower) - 1 = pauliZ := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [upper, lower, pauliZ, Matrix.mul_apply, Fin.sum_univ_two]

/-- With the frozen Jordan-Wigner convention, the density observable is exactly Z. -/
theorem densityOf_annihilator (n : ℕ) (j : Fin n) :
    densityOf (annihilator n j) = onSite n j pauliZ := by
  change (2 : ℂ) • (creator n j * annihilator n j) - 1 = _
  rw [occupation_onSite, ← onSite_smul, ← onSite_one n j]
  change (onSiteHom n j) ((2 : ℂ) • (upper * lower)) - (onSiteHom n j) 1 = _
  rw [← map_sub, oneQubit_density]
  rfl

theorem secondQuantized_isHermitian (n : ℕ) (h : Matrix (Fin n) (Fin n) ℂ)
    (hh : h.IsHermitian) : (secondQuantized n h).IsHermitian := by
  change (secondQuantized n h)ᴴ = secondQuantized n h
  simp only [secondQuantized, creator, Matrix.conjTranspose_sum,
    Matrix.conjTranspose_smul, Matrix.conjTranspose_mul,
    Matrix.conjTranspose_conjTranspose]
  rw [Finset.sum_comm]
  simp only [hh.apply]

lemma timeEvolution_one {α : Type*} [Fintype α] [DecidableEq α]
    (H : Matrix α α ℂ) (t : ℝ) : timeEvolution H 1 t = 1 := by
  simp only [timeEvolution, mul_one, exp_smul_mul_neg]

lemma timeEvolution_mul {α : Type*} [Fintype α] [DecidableEq α]
    (H A B : Matrix α α ℂ) (t : ℝ) :
    timeEvolution H (A * B) t = timeEvolution H A t * timeEvolution H B t := by
  unfold timeEvolution
  symm
  calc
    _ = NormedSpace.exp (((t : ℂ) * Complex.I) • H) * A *
        (NormedSpace.exp ((-((t : ℂ) * Complex.I)) • H) *
          NormedSpace.exp (((t : ℂ) * Complex.I) • H)) * B *
        NormedSpace.exp ((-((t : ℂ) * Complex.I)) • H) := by noncomm_ring
    _ = _ := by rw [exp_neg_smul_mul]; simp only [mul_one, mul_assoc]

lemma timeEvolution_smul {α : Type*} [Fintype α] [DecidableEq α]
    (H A : Matrix α α ℂ) (t : ℝ) (z : ℂ) :
    timeEvolution H (z • A) t = z • timeEvolution H A t := by
  simp only [timeEvolution, mul_smul_comm, smul_mul_assoc]

lemma timeEvolution_sub {α : Type*} [Fintype α] [DecidableEq α]
    (H A B : Matrix α α ℂ) (t : ℝ) :
    timeEvolution H (A - B) t = timeEvolution H A t - timeEvolution H B t := by
  simp only [timeEvolution, mul_sub, sub_mul]

theorem timeEvolution_densityOf {α : Type*} [Fintype α] [DecidableEq α]
    (H A : Matrix α α ℂ) (t : ℝ) (hH : H.IsHermitian) :
    timeEvolution H (densityOf A) t = densityOf (timeEvolution H A t) := by
  simp only [densityOf, timeEvolution_sub, timeEvolution_smul,
    timeEvolution_mul, timeEvolution_one, timeEvolution_star H A t hH]

def oneParticlePropagator (n : ℕ) (h : Matrix (Fin n) (Fin n) ℂ) (t : ℝ) :
    Matrix (Fin n) (Fin n) ℂ :=
  NormedSpace.exp ((-((t : ℂ) * Complex.I)) • h)

theorem propagator_mul_star (n : ℕ) (h : Matrix (Fin n) (Fin n) ℂ) (t : ℝ)
    (hh : h.IsHermitian) :
    oneParticlePropagator n h t * (oneParticlePropagator n h t)ᴴ = 1 := by
  have hs : (oneParticlePropagator n h t)ᴴ =
      NormedSpace.exp (((t : ℂ) * Complex.I) • h) := by
    simpa only [oneParticlePropagator, Complex.ofReal_neg, neg_mul, neg_neg] using
      exp_time_star h (-t) hh
  rw [hs, oneParticlePropagator, exp_neg_smul_mul]

lemma row_norm_sq_of_mul_star {α : Type*} [Fintype α] [DecidableEq α]
    (U : Matrix α α ℂ) (hU : U * Uᴴ = 1) (i : α) :
    ∑ j, ‖U i j‖ ^ 2 = 1 := by
  have hentry : (U * Uᴴ) i i = ((∑ j, ‖U i j‖ ^ 2 : ℝ) : ℂ) := by
    simp only [Matrix.mul_apply, Matrix.conjTranspose_apply,
      ← starRingEnd_apply, RCLike.mul_conj]
    norm_cast
  have h := congrArg Complex.re hentry
  rw [hU, Matrix.one_apply_eq, Complex.one_re, Complex.ofReal_re] at h
  exact h.symm

theorem propagator_row_normalized (n : ℕ) (h : Matrix (Fin n) (Fin n) ℂ)
    (t : ℝ) (hh : h.IsHermitian) (i : Fin n) :
    ∑ j, ‖oneParticlePropagator n h t i j‖ ^ 2 = 1 :=
  row_norm_sq_of_mul_star _ (propagator_mul_star n h t hh) i

/-- Exact evolved density in terms of the actual one-particle matrix exponential. -/
theorem quadratic_density_evolution (n : ℕ) (h : Matrix (Fin n) (Fin n) ℂ)
    (t : ℝ) (hh : h.IsHermitian) (i : Fin n) :
    timeEvolution (secondQuantized n h) (onSite n i pauliZ) t =
      densityOf (linearAnnihilator n (fun j ↦ oneParticlePropagator n h t i j)) := by
  rw [← densityOf_annihilator,
    timeEvolution_densityOf _ _ _ (secondQuantized_isHermitian n h hh)]
  congr 1
  exact secondQuantized_evolution n h ((t : ℂ) * Complex.I) i

def physicalDensityCommutator (n : ℕ) (h : Matrix (Fin n) (Fin n) ℂ)
    (t : ℝ) (i j : Fin n) : Op n :=
  comm (timeEvolution (secondQuantized n h) (onSite n i pauliZ) t)
    (onSite n j pauliZ)

theorem physicalDensityCommutator_eq (n : ℕ) (h : Matrix (Fin n) (Fin n) ℂ)
    (t : ℝ) (hh : h.IsHermitian) (i j : Fin n) :
    physicalDensityCommutator n h t i j =
      densityCommutator
        (linearAnnihilator n (fun k ↦ oneParticlePropagator n h t i k))
        (annihilator n j) := by
  rw [physicalDensityCommutator, quadratic_density_evolution n h t hh,
    ← densityOf_annihilator]
  rfl

/-- Actual Fock-space dynamics, arbitrary Hermitian one-particle h and all real times.
Only the selected local Pauli-Z density-probe family is summed. -/
theorem quadratic_density_collective_norm_bound (n : ℕ)
    (h : Matrix (Fin n) (Fin n) ℂ) (hh : h.IsHermitian) (t : ℝ) (i : Fin n) :
    ∑ j, ‖physicalDensityCommutator n h t i j‖ ^ 2 ≤ 64 := by
  simp_rw [physicalDensityCommutator_eq n h t hh]
  exact sum_densityCommutator_norm_sq_le n _ (propagator_row_normalized n h t hh i)

end
end PC3084.CollectiveDensity
