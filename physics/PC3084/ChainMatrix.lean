import AdmissibilityBounds
import ChainThermal

/-! # The real tridiagonal coefficient matrix and its concrete XX Hamiltonian -/

open scoped BigOperators
open PC3084.QubitTensor PC3084.JordanWigner PC3084.AdmissibilityBounds

namespace PC3084.ChainMatrix

noncomputable section

variable {ι : Type*} [Fintype ι] [LinearOrder ι]

theorem quadratic_add (K L : Matrix ι ι ℂ) :
    quadratic (K + L) = quadratic K + quadratic L := by
  simp [quadratic, add_smul, Finset.sum_add_distrib]

theorem quadratic_single (a b : ι) (z : ℂ) :
    quadratic (Matrix.single a b z) = z • (create a * annihilate b) := by
  simp [quadratic, Matrix.single_apply, ite_and]

theorem quadratic_sum {κ : Type*} [Fintype κ] (K : κ → Matrix ι ι ℂ) :
    quadratic (∑ k, K k) = ∑ k, quadratic (K k) := by
  unfold quadratic
  simp only [Matrix.sum_apply, Finset.sum_smul]
  calc
    (∑ i, ∑ j, ∑ k, K k i j • (create i * annihilate j)) =
        ∑ i, ∑ k, ∑ j, K k i j • (create i * annihilate j) := by
      apply Finset.sum_congr rfl
      intro i hi
      exact Finset.sum_comm
    _ = _ := Finset.sum_comm

variable {N : ℕ}

def coefficient (w : Fin N → ℝ) : Matrix (Fin (N + 1)) (Fin (N + 1)) ℂ :=
  ∑ k : Fin N, (Matrix.single k.castSucc k.succ (w k : ℂ) +
    Matrix.single k.succ k.castSucc (w k : ℂ))

theorem coefficient_isHermitian (w : Fin N → ℝ) : (coefficient w).IsHermitian := by
  change (coefficient w).conjTranspose = coefficient w
  unfold coefficient
  rw [Matrix.conjTranspose_sum]
  apply Finset.sum_congr rfl
  intro k hk
  simp only [Matrix.conjTranspose_add, Matrix.conjTranspose_single, Complex.star_def,
    Complex.conj_ofReal, add_comm]

/-- The quadratic CAR Hamiltonian is exactly the bounded-coupling Pauli chain. -/
theorem quadratic_coefficient (w : Fin N → ℝ) :
    quadratic (coefficient w) = chainHamiltonian w := by
  rw [coefficient, quadratic_sum]
  unfold chainHamiltonian
  apply Finset.sum_congr rfl
  intro k hk
  rw [quadratic_add, quadratic_single, quadratic_single, ← smul_add,
    fin_neighbor_hopping_eq_pauli, smul_smul]
  unfold xxEdge
  congr 1
  ring

/-- Zero edge weights after p leave the coefficient matrix supported on 0,...,p. -/
theorem coefficient_support (w : Fin N → ℝ) (p : Fin (N + 1))
    (hw : ∀ k, w k ≠ 0 → k.succ ≤ p) :
    ∀ i j, coefficient w i j ≠ 0 → i ≤ p ∧ j ≤ p := by
  intro i j hij
  by_contra hn
  apply hij
  unfold coefficient
  rw [Matrix.sum_apply]
  apply Finset.sum_eq_zero
  intro k hk
  by_cases hz : w k = 0
  · simp [hz]
  · have hs : k.succ ≤ p := hw k hz
    have hc : k.castSucc ≤ p := (le_of_lt (Fin.castSucc_lt_succ (i := k))).trans hs
    have hne1 : ¬(i = k.castSucc ∧ j = k.succ) := by
      rintro ⟨rfl, rfl⟩
      exact hn ⟨hc, hs⟩
    have hne2 : ¬(i = k.succ ∧ j = k.castSucc) := by
      rintro ⟨rfl, rfl⟩
      exact hn ⟨hs, hc⟩
    simp only [Matrix.add_apply, Matrix.single_apply]
    simp [eq_comm, hne1, hne2]

theorem chain_endpoint_correlator (w : Fin N → ℝ) (p : Fin (N + 1))
    (hw : ∀ k, w k ≠ 0 → k.succ ≤ p) (T t : ℝ) :
    ChainThermal.correlator (chainHamiltonian w) (onSite 0 X) (onSite p X) T t =
      Complex.normSq (star (ChainThermal.propagator (coefficient w) t 0 p) -
        ChainThermal.propagator (coefficient w) t 0 p) := by
  rw [← quadratic_coefficient]
  exact ChainThermal.exact_endpoint_correlator (coefficient w)
    (coefficient_isHermitian w) 0 p (fun i ↦ Fin.zero_le i) (coefficient_support w p hw) T t

end
end PC3084.ChainMatrix

#print axioms PC3084.ChainMatrix.coefficient_isHermitian
#print axioms PC3084.ChainMatrix.quadratic_coefficient
#print axioms PC3084.ChainMatrix.coefficient_support
#print axioms PC3084.ChainMatrix.chain_endpoint_correlator
