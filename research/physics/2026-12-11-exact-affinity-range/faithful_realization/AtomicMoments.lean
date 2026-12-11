import AtomicRealization

/-! Exact affinity and second/fourth modular moments of actual faithful atomic states. -/

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace FaithfulRealization
noncomputable section
open FaithfulAffinity ThermalMatrix
variable {ι : Type*} [Fintype ι] [DecidableEq ι]

lemma atomicRho_sqrt (p x : ι → ℝ) (hp : ∀ i, 0 < p i) :
    CFC.sqrt (atomicRho p x) = realDiagonal
      (fun ib : ι × Bool => Real.sqrt (atomProb (p ib.1) (x ib.1) ib.2)) :=
  sqrt_realDiagonal _ (fun ib => (atomProb_pos (hp ib.1) (x ib.1) ib.2).le)

lemma atomicSigma_sqrt (p x : ι → ℝ) (hp : ∀ i, 0 < p i) :
    CFC.sqrt (atomicSigma p x) = realDiagonal
      (fun ib : ι × Bool => Real.sqrt (atomProb (p ib.1) (x ib.1) (!ib.2))) :=
  sqrt_realDiagonal _ (fun ib => (atomProb_pos (hp ib.1) (x ib.1) (!ib.2)).le)

lemma paired_diagonal_trace (p y : ι → ℝ) :
    ((realDiagonal (fun ib : ι × Bool => p ib.1)) *
      realDiagonal (fun ib : ι × Bool => y ib.1)).trace.re / 2 = ∑ i, p i * y i := by
  rw [realDiagonal_mul,trace_realDiagonal]
  simp only [Complex.ofReal_re,Fintype.sum_prod_type,Fintype.sum_bool,Finset.sum_add_distrib]
  ring

lemma atomic_logDifference_square (p x : ι → ℝ) (hp : ∀ i, 0 < p i) :
    logDifference (atomicRho p x) (atomicSigma p x) *
      logDifference (atomicRho p x) (atomicSigma p x) =
        realDiagonal (fun ib : ι × Bool => (x ib.1)^2) := by
  rw [atomic_logDifference p x hp,realDiagonal_mul]
  congr 1
  funext ib
  simpa only [pow_two] using atomGap_sq (x ib.1) ib.2

/-- The ordered modular polynomial is computed from the actual matrix logarithms. -/
lemma atomic_orderedLogSecond (p x : ι → ℝ) (hp : ∀ i, 0 < p i) :
    orderedLogSecond (atomicRho p x) (atomicSigma p x) =
      realDiagonal (fun ib : ι × Bool => (x ib.1)^2) := by
  simp only [orderedLogSecond,atomicRho_log p x hp,atomicSigma_log p x hp,
    atomic_logDifference p x hp,realDiagonal_mul,realDiagonal_sub]
  congr 1
  funext ib
  calc
    _ = atomGap (x ib.1) ib.2 *
        (Real.log (atomProb (p ib.1) (x ib.1) ib.2) -
          Real.log (atomProb (p ib.1) (x ib.1) (!ib.2))) := by ring
    _ = (atomGap (x ib.1) ib.2)^2 := by rw [atomProb_log_difference (hp ib.1)]; ring
    _ = _ := atomGap_sq _ _

/-- The actual matrix affinity is the atomic sech average. -/
theorem atomic_affinity (p x : ι → ℝ) (hp : ∀ i, 0 < p i) :
    affinity (atomicRho p x) (atomicSigma p x) = ∑ i, p i / Real.cosh (x i/2) := by
  simp only [affinity,atomicRho_sqrt p x hp,atomicSigma_sqrt p x hp,
    realDiagonal_mul,trace_realDiagonal,Complex.ofReal_re]
  calc
    _ = ∑ ib : ι × Bool, p ib.1 / (2 * Real.cosh (x ib.1/2)) := by
      apply Finset.sum_congr rfl
      intro ib _
      exact atomProb_sqrt_mul_swap (hp ib.1) _ _
    _ = _ := by
      rw [Fintype.sum_prod_type]
      apply Finset.sum_congr rfl
      intro i _
      rw [Fintype.sum_bool]
      ring

/-- The second logarithmic moment is the actual atomic second moment. -/
theorem atomic_logMoment (p x : ι → ℝ) (hp : ∀ i, 0 < p i) :
    logMoment (atomicRho p x) (atomicSigma p x) = ∑ i, p i * (x i)^2 := by
  unfold logMoment
  rw [atomic_sum,atomic_logDifference_square p x hp]
  exact paired_diagonal_trace p (fun i => (x i)^2)

/-- The ordered fourth modular moment is the actual atomic fourth moment. -/
theorem atomic_logFourthMoment (p x : ι → ℝ) (hp : ∀ i, 0 < p i) :
    logFourthMoment (atomicRho p x) (atomicSigma p x) = ∑ i, p i * (x i)^4 := by
  have hsq : realDiagonal (fun ib : ι × Bool => (x ib.1)^2) *
      realDiagonal (fun ib : ι × Bool => (x ib.1)^2) =
        realDiagonal (fun ib : ι × Bool => (x ib.1)^4) := by
    rw [realDiagonal_mul]
    congr 1
    funext ib
    ring
  simp only [logFourthMoment,atomic_orderedLogSecond p x hp,
    (realDiagonal_isHermitian (fun ib : ι × Bool => (x ib.1)^2)).eq,hsq]
  rw [← Complex.add_re,← Matrix.trace_add,← add_mul,atomic_sum]
  exact paired_diagonal_trace p (fun i => (x i)^4)

/-- All conclusions for the explicit actual pair, with no supplied matching assumptions. -/
theorem atomic_realization (p x : ι → ℝ) (hp : ∀ i, 0 < p i) (hs : ∑ i, p i = 1) :
    (atomicRho p x).PosDef ∧ (atomicSigma p x).PosDef ∧
      (atomicRho p x).trace = 1 ∧ (atomicSigma p x).trace = 1 ∧
      Commute (atomicRho p x) (atomicSigma p x) ∧
      affinity (atomicRho p x) (atomicSigma p x) = ∑ i, p i / Real.cosh (x i/2) ∧
      logMoment (atomicRho p x) (atomicSigma p x) = ∑ i, p i * (x i)^2 ∧
      logFourthMoment (atomicRho p x) (atomicSigma p x) = ∑ i, p i * (x i)^4 := by
  refine ⟨atomicRho_posDef p x hp,atomicSigma_posDef p x hp,?_,?_,atomic_commute p x,
    atomic_affinity p x hp,atomic_logMoment p x hp,atomic_logFourthMoment p x hp⟩
  · rw [atomicRho_trace,hs]
    norm_num
  · rw [atomicSigma_trace,hs]
    norm_num

/-- Every finite positive atomic log-gap law is realized by commuting faithful states. -/
theorem exists_atomic_realization (p x : ι → ℝ)
    (hp : ∀ i, 0 < p i) (hs : ∑ i, p i = 1) :
    ∃ ρ σ : Matrix (ι × Bool) (ι × Bool) ℂ,
      ρ.PosDef ∧ σ.PosDef ∧ ρ.trace = 1 ∧ σ.trace = 1 ∧ Commute ρ σ ∧
      affinity ρ σ = ∑ i, p i / Real.cosh (x i/2) ∧
      logMoment ρ σ = ∑ i, p i * (x i)^2 ∧
      logFourthMoment ρ σ = ∑ i, p i * (x i)^4 :=
  ⟨atomicRho p x,atomicSigma p x,atomic_realization p x hp hs⟩

/-- A scalar squared-gap law needs only nonnegative support, including zero atoms. -/
theorem exists_atomic_squared_realization (p y : ι → ℝ)
    (hp : ∀ i, 0 < p i) (hs : ∑ i, p i = 1) (hy : ∀ i, 0 ≤ y i) :
    ∃ ρ σ : Matrix (ι × Bool) (ι × Bool) ℂ,
      ρ.PosDef ∧ σ.PosDef ∧ ρ.trace = 1 ∧ σ.trace = 1 ∧ Commute ρ σ ∧
      affinity ρ σ = ∑ i, p i / Real.cosh (Real.sqrt (y i)/2) ∧
      logMoment ρ σ = ∑ i, p i * y i ∧
      logFourthMoment ρ σ = ∑ i, p i * (y i)^2 := by
  obtain ⟨ρ,σ,hρ,hσ,htρ,htσ,hc,hA,hM,hW⟩ :=
    exists_atomic_realization p (fun i => Real.sqrt (y i)) hp hs
  refine ⟨ρ,σ,hρ,hσ,htρ,htσ,hc,hA,?_,?_⟩
  · rw [hM]
    apply Finset.sum_congr rfl
    intro i _
    rw [Real.sq_sqrt (hy i)]
  · rw [hW]
    apply Finset.sum_congr rfl
    intro i _
    rw [show (4 : ℕ) = 2*2 from rfl,pow_mul,Real.sq_sqrt (hy i)]

end
end FaithfulRealization
