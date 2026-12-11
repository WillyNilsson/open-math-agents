import FiniteSwap.CountHamiltonian
import FiniteSwap.WeightedLinear

/-! The count flow in its original finite-state coordinates, including its
actual generator ODE and its equilibrium correlation integral. -/

noncomputable section

namespace FiniteSwap

open scoped BigOperators InnerProductSpace
open MeasureTheory

def finiteCountFlow (N : ℕ) (c : ℝ) (hc : 0 < c) (hc1 : c < 1)
    (t : ℝ) (f : Fin (N + 1) → ℝ) : Fin (N + 1) → ℝ :=
  unweightVector (countEquilibrium N c)
    (spectralFlow (countHamiltonian N c) (countHamiltonian_isSymmetric N c hc hc1) t
      (weightVector (countEquilibrium N c) f))

theorem finiteCountFlow_zero (N : ℕ) (c : ℝ) (hc : 0 < c) (hc1 : c < 1)
    (f : Fin (N + 1) → ℝ) : finiteCountFlow N c hc hc1 0 f = f := by
  unfold finiteCountFlow
  rw [spectralFlow_zero, unweight_weightVector _ (countEquilibrium_pos N c hc hc1)]

theorem finiteCountFlow_semigroup (N : ℕ) (c : ℝ) (hc : 0 < c) (hc1 : c < 1)
    (s t : ℝ) (f : Fin (N + 1) → ℝ) :
    finiteCountFlow N c hc hc1 (s + t) f =
      finiteCountFlow N c hc hc1 s (finiteCountFlow N c hc hc1 t f) := by
  unfold finiteCountFlow
  rw [spectralFlow_semigroup,
    weight_unweightVector _ (countEquilibrium_pos N c hc hc1)]

theorem unweight_countHamiltonian (N : ℕ) (c : ℝ) (hc : 0 < c) (hc1 : c < 1)
    (v : EuclideanSpace ℝ (Fin (N + 1))) :
    unweightVector (countEquilibrium N c) (countHamiltonian N c v) =
      fun k => -finiteCountGenerator N c (unweightVector (countEquilibrium N c) v) k := by
  change unweightVector (countEquilibrium N c)
    (weightVector (countEquilibrium N c)
      (jumpOperator (finiteCountRates N c) (unweightVector (countEquilibrium N c) v))) = _
  rw [unweight_weightVector _ (countEquilibrium_pos N c hc hc1)]
  funext k
  exact finiteCount_jumpOperator N c _ k

/-- The spectral construction solves the original finite-generator equation
in the original observable coordinates, not only after conjugation. -/
theorem finiteCountFlow_hasDerivAt (N : ℕ) (c : ℝ) (hc : 0 < c) (hc1 : c < 1)
    (f : Fin (N + 1) → ℝ) (t : ℝ) :
    HasDerivAt (fun s => finiteCountFlow N c hc hc1 s f)
      (fun k => finiteCountGenerator N c (finiteCountFlow N c hc hc1 t f) k) t := by
  apply hasDerivAt_pi.mpr
  intro k
  have hs := spectralFlow_hasDerivAt (countHamiltonian N c)
    (countHamiltonian_isSymmetric N c hc hc1)
    (weightVector (countEquilibrium N c) f) t
  have hp := (EuclideanSpace.proj k).hasFDerivAt.comp_hasDerivAt t hs
  have hd := hp.div_const (Real.sqrt (countEquilibrium N c k))
  have hv : ((EuclideanSpace.proj k)
      (-(countHamiltonian N c)
        (spectralFlow (countHamiltonian N c) (countHamiltonian_isSymmetric N c hc hc1) t
          (weightVector (countEquilibrium N c) f)))) /
        Real.sqrt (countEquilibrium N c k) =
      finiteCountGenerator N c (finiteCountFlow N c hc hc1 t f) k := by
    change (-(countHamiltonian N c
      (spectralFlow (countHamiltonian N c) (countHamiltonian_isSymmetric N c hc hc1) t
        (weightVector (countEquilibrium N c) f)) k)) /
          Real.sqrt (countEquilibrium N c k) = _
    rw [neg_div]
    change -(unweightVector (countEquilibrium N c)
      (countHamiltonian N c
        (spectralFlow (countHamiltonian N c) (countHamiltonian_isSymmetric N c hc hc1) t
          (weightVector (countEquilibrium N c) f))) k) = _
    rw [unweight_countHamiltonian N c hc hc1]
    simp only [neg_neg]
    rfl
  rw [hv] at hd
  exact hd

theorem countCorrelation_eq_weightedFlow (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1) (t : ℝ) :
    countCorrelation N c hc hc1 t =
      weightedPairing (countEquilibrium N c) (countCenteredObservable N c)
        (finiteCountFlow N c hc hc1 t (countCenteredObservable N c)) := by
  unfold countCorrelation finiteCountFlow countObservableVector
  calc
    _ = inner ℝ (weightVector (countEquilibrium N c) (countCenteredObservable N c))
      (weightVector (countEquilibrium N c)
        (unweightVector (countEquilibrium N c)
          (spectralFlow (countHamiltonian N c) (countHamiltonian_isSymmetric N c hc hc1) t
            (weightVector (countEquilibrium N c) (countCenteredObservable N c))))) := by
      rw [weight_unweightVector _ (countEquilibrium_pos N c hc hc1)]
    _ = _ := weightVector_inner _
      (fun k => le_of_lt (countEquilibrium_pos N c hc hc1 k)) _ _

theorem finiteCountFlow_normalized_integral (N : ℕ) (c : ℝ)
    (hN : 0 < N) (hc : 0 < c) (hc1 : c < 1) :
    (∫ t : ℝ in Set.Ioi 0,
      weightedPairing (countEquilibrium N c) (countCenteredObservable N c)
        (finiteCountFlow N c hc hc1 t (countCenteredObservable N c))) /
      ((N : ℝ) * c * (1 - c)) = (1 - (1 - c) ^ N) / c := by
  have h := countCorrelation_normalized_integral N c hN hc hc1
  simp_rw [countCorrelation_eq_weightedFlow] at h
  rw [countObservableVector_norm N c hc hc1] at h
  exact h

end FiniteSwap
