import FiniteSwap.BinomialPoisson
import FiniteSwap.WeightedJump
import FiniteSwap.SpectralPoisson

/-!
# The actual finite count generator as a positive Euclidean operator

Explicit count rates and binomial weights instantiate the generic reversible
and spectral bridges. No spectral, stationarity or target-integral assumption
is supplied as a hypothesis of the final model theorem.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators InnerProductSpace
open MeasureTheory

def countEquilibrium (N : ℕ) (c : ℝ) (k : Fin (N + 1)) : ℝ :=
  binomialWeight N c k.val

def finiteCountRates (N : ℕ) (c : ℝ) (x y : Fin (N + 1)) : ℝ :=
  (if y.val = x.val + 1 then countBirth N c x.val else 0) +
    (if x.val = y.val + 1 then countDeath N c x.val else 0)

theorem countEquilibrium_pos (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (k : Fin (N + 1)) : 0 < countEquilibrium N c k := by
  exact binomialWeight_pos N k.val c hc hc1 (by omega)

theorem finiteCountRates_nonneg (N : ℕ) (c : ℝ)
    (hc : 0 ≤ c) (hc1 : c ≤ 1) (x y : Fin (N + 1)) :
    0 ≤ finiteCountRates N c x y := by
  have hb := countBirth_nonneg N x.val c hc (by omega)
  have hd := countDeath_nonneg N x.val c hc1
  unfold finiteCountRates
  split_ifs <;> linarith

theorem finiteCountRates_detailed_balance (N : ℕ) (c : ℝ) (x y : Fin (N + 1)) :
    countEquilibrium N c x * finiteCountRates N c x y =
      countEquilibrium N c y * finiteCountRates N c y x := by
  by_cases hu : y.val = x.val + 1
  · have hd : ¬ x.val = y.val + 1 := by omega
    have hx : x.val < N := by omega
    simp only [finiteCountRates, ite_eq_left hu, ite_eq_right hd, add_zero, zero_add]
    change binomialWeight N c x.val * countBirth N c x.val =
      binomialWeight N c y.val * countDeath N c y.val
    rw [hu]
    exact binomial_count_detailed_balance N x.val c hx
  · by_cases hd : x.val = y.val + 1
    · have hy : y.val < N := by omega
      simp only [finiteCountRates, ite_eq_right hu, ite_eq_left hd, add_zero, zero_add]
      change binomialWeight N c x.val * countDeath N c x.val =
        binomialWeight N c y.val * countBirth N c y.val
      rw [hd]
      exact (binomial_count_detailed_balance N y.val c hy).symm
    · simp [finiteCountRates, hu, hd]

/-- The finite-rate matrix is exactly minus the already defined finite generator. -/
theorem finiteCount_jumpOperator (N : ℕ) (c : ℝ)
    (u : Fin (N + 1) → ℝ) (x : Fin (N + 1)) :
    jumpOperator (finiteCountRates N c) u x = -finiteCountGenerator N c u x := by
  have hup : (∑ y : Fin (N + 1),
      (if y.val = x.val + 1 then countBirth N c x.val else 0) * (u x - u y)) =
      if h : x.val < N then countBirth N c x.val *
        (u x - u ⟨x.val + 1, by omega⟩) else 0 := by
    by_cases h : x.val < N
    · rw [dif_pos h]
      let j : Fin (N + 1) := ⟨x.val + 1, by omega⟩
      have heq : ∀ y : Fin (N + 1), y.val = x.val + 1 ↔ y = j := by
        intro y
        constructor
        · intro hval
          apply Fin.ext
          exact hval
        · intro hval
          subst y
          rfl
      change (∑ y : Fin (N + 1),
        (if y.val = x.val + 1 then countBirth N c x.val else 0) * (u x - u y)) =
        countBirth N c x.val * (u x - u j)
      simp [heq]
    · rw [dif_neg h]
      apply Finset.sum_eq_zero
      intro y hy
      have heq : ¬ y.val = x.val + 1 := by omega
      simp [heq]
  have hdown : (∑ y : Fin (N + 1),
      (if x.val = y.val + 1 then countDeath N c x.val else 0) * (u x - u y)) =
      if h : 0 < x.val then countDeath N c x.val *
        (u x - u ⟨x.val - 1, by omega⟩) else 0 := by
    by_cases h : 0 < x.val
    · rw [dif_pos h]
      let j : Fin (N + 1) := ⟨x.val - 1, by omega⟩
      have heq : ∀ y : Fin (N + 1), x.val = y.val + 1 ↔ y = j := by
        intro y
        constructor
        · intro hval
          apply Fin.ext
          dsimp [j]
          omega
        · intro hval
          subst y
          dsimp [j]
          omega
      change (∑ y : Fin (N + 1),
        (if x.val = y.val + 1 then countDeath N c x.val else 0) * (u x - u y)) =
        countDeath N c x.val * (u x - u j)
      simp [heq]
    · rw [dif_neg h]
      apply Finset.sum_eq_zero
      intro y hy
      have heq : ¬ x.val = y.val + 1 := by omega
      simp [heq]
  unfold jumpOperator finiteCountRates
  simp_rw [add_mul]
  rw [Finset.sum_add_distrib, hup, hdown]
  unfold finiteCountGenerator
  split_ifs <;> ring

theorem weightedPairing_count_lift (N : ℕ) (c : ℝ) (f g : ℕ → ℝ) :
    weightedPairing (countEquilibrium N c) (fun k => f k.val) (fun k => g k.val) =
      binomialExpectation N c (fun k => f k * g k) := by
  unfold weightedPairing countEquilibrium binomialExpectation
  change (∑ k : Fin (N + 1), binomialWeight N c k.val * f k.val * g k.val) =
    ∑ k ∈ Finset.range (N + 1), binomialWeight N c k * (f k * g k)
  rw [Fin.sum_univ_eq_sum_range (fun k : ℕ => binomialWeight N c k * f k * g k)]
  apply Finset.sum_congr rfl
  intro k hk
  ring

def countHamiltonian (N : ℕ) (c : ℝ) :
    EuclideanSpace ℝ (Fin (N + 1)) →ₗ[ℝ] EuclideanSpace ℝ (Fin (N + 1)) :=
  conjugatedJumpOperator (countEquilibrium N c) (finiteCountRates N c)

theorem countHamiltonian_isSymmetric (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1) : (countHamiltonian N c).IsSymmetric := by
  exact conjugatedJumpOperator_isSymmetric _ _
    (countEquilibrium_pos N c hc hc1) (finiteCountRates_detailed_balance N c)

theorem countHamiltonian_nonneg (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (v : EuclideanSpace ℝ (Fin (N + 1))) :
    0 ≤ inner ℝ v (countHamiltonian N c v) := by
  exact conjugatedJumpOperator_nonneg _ _ (countEquilibrium_pos N c hc hc1)
    (finiteCountRates_nonneg N c (le_of_lt hc) (le_of_lt hc1))
    (finiteCountRates_detailed_balance N c) v

theorem countHamiltonian_isPositive (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1) : (countHamiltonian N c).IsPositive := by
  exact conjugatedJumpOperator_isPositive _ _ (countEquilibrium_pos N c hc hc1)
    (finiteCountRates_nonneg N c (le_of_lt hc) (le_of_lt hc1))
    (finiteCountRates_detailed_balance N c)

def countCenteredObservable (N : ℕ) (c : ℝ) (k : Fin (N + 1)) : ℝ :=
  (k.val : ℝ) - (N : ℝ) * c

def countHarmonicSolution (N : ℕ) (k : Fin (N + 1)) : ℝ :=
  harmonicPotential N k.val

def countObservableVector (N : ℕ) (c : ℝ) : EuclideanSpace ℝ (Fin (N + 1)) :=
  weightVector (countEquilibrium N c) (countCenteredObservable N c)

def countPoissonVector (N : ℕ) (c : ℝ) : EuclideanSpace ℝ (Fin (N + 1)) :=
  weightVector (countEquilibrium N c) (countHarmonicSolution N)

theorem finiteCount_jump_poisson (N : ℕ) (c : ℝ) (hN : 0 < N) :
    jumpOperator (finiteCountRates N c) (countHarmonicSolution N) =
      countCenteredObservable N c := by
  funext k
  rw [finiteCount_jumpOperator]
  change -finiteCountGenerator N c (fun j => harmonicPotential N j.val) k =
    (k.val : ℝ) - (N : ℝ) * c
  rw [finite_count_poisson N c hN]
  ring

theorem countHamiltonian_poisson (N : ℕ) (c : ℝ)
    (hN : 0 < N) (hc : 0 < c) (hc1 : c < 1) :
    countHamiltonian N c (countPoissonVector N c) = countObservableVector N c := by
  exact conjugatedJumpOperator_poisson _ _ (countEquilibrium_pos N c hc hc1)
    _ _ (finiteCount_jump_poisson N c hN)

theorem countObservableVector_norm (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1) :
    inner ℝ (countObservableVector N c) (countObservableVector N c) =
      (N : ℝ) * c * (1 - c) := by
  unfold countObservableVector
  rw [weightVector_inner _ (fun k => le_of_lt (countEquilibrium_pos N c hc hc1 k))]
  unfold countCenteredObservable
  rw [weightedPairing_count_lift N c
    (fun k : ℕ => (k : ℝ) - (N : ℝ) * c) (fun k : ℕ => (k : ℝ) - (N : ℝ) * c)]
  simpa only [pow_two] using binomial_count_variance N c

theorem countObservableVector_poisson_pairing (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1) :
    inner ℝ (countObservableVector N c) (countPoissonVector N c) =
      (N : ℝ) * (1 - c) * (1 - (1 - c) ^ N) := by
  unfold countObservableVector countPoissonVector
  rw [weightVector_inner _ (fun k => le_of_lt (countEquilibrium_pos N c hc hc1 k))]
  unfold countCenteredObservable countHarmonicSolution
  rw [weightedPairing_count_lift N c
    (fun k : ℕ => (k : ℝ) - (N : ℝ) * c) (harmonicPotential N)]
  exact binomial_harmonic_poisson_quadratic N c

/-- Correlation of the centered count under the flow generated by the actual
finite count operator, after the proved square-root-weight conjugation. -/
def countCorrelation (N : ℕ) (c : ℝ) (hc : 0 < c) (hc1 : c < 1) (t : ℝ) : ℝ :=
  inner ℝ (countObservableVector N c)
    (spectralFlow (countHamiltonian N c) (countHamiltonian_isSymmetric N c hc hc1)
      t (countObservableVector N c))

theorem countCorrelation_integrable (N : ℕ) (c : ℝ)
    (hN : 0 < N) (hc : 0 < c) (hc1 : c < 1) :
    IntegrableOn (countCorrelation N c hc hc1) (Set.Ioi 0) := by
  unfold countCorrelation
  rw [← countHamiltonian_poisson N c hN hc hc1]
  exact spectral_poisson_correlation_integrable _ _
    (countHamiltonian_nonneg N c hc hc1) _

theorem countCorrelation_integral (N : ℕ) (c : ℝ)
    (hN : 0 < N) (hc : 0 < c) (hc1 : c < 1) :
    (∫ t : ℝ in Set.Ioi 0, countCorrelation N c hc hc1 t) =
      (N : ℝ) * (1 - c) * (1 - (1 - c) ^ N) := by
  unfold countCorrelation
  rw [spectral_poisson_integral_of_solution _ _ (countHamiltonian_nonneg N c hc hc1)
    _ _ (countHamiltonian_poisson N c hN hc hc1)]
  exact countObservableVector_poisson_pairing N c hc hc1

/-- The normalized actual time integral for the finite count-generator flow. -/
theorem countCorrelation_normalized_integral (N : ℕ) (c : ℝ)
    (hN : 0 < N) (hc : 0 < c) (hc1 : c < 1) :
    (∫ t : ℝ in Set.Ioi 0, countCorrelation N c hc hc1 t) /
      inner ℝ (countObservableVector N c) (countObservableVector N c) =
        (1 - (1 - c) ^ N) / c := by
  rw [countCorrelation_integral N c hN hc hc1, countObservableVector_norm N c hc hc1]
  have hNr : (N : ℝ) ≠ 0 := by exact_mod_cast (Nat.ne_of_gt hN)
  have hcr : c ≠ 0 := ne_of_gt hc
  have hqr : 1 - c ≠ 0 := ne_of_gt (sub_pos.mpr hc1)
  field_simp [hNr, hcr, hqr]

end FiniteSwap
