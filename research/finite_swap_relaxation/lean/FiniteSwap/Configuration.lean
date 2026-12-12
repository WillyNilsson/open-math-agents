import FiniteSwap.CountChain

/-!
# Actual finite binary reservoir-and-exchange generator

The state space is the full collection of binary configurations.  The
generator below resamples the left coordinate with Bernoulli parameter `c`
and exchanges each adjacent pair at rate `epsilon`.  Its exact Poisson
equation is proved pointwise for all configurations and all positive sizes.

Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators

abbrev BinaryConfiguration (N : ℕ) := Fin N → Bool

def binaryValue (b : Bool) : ℝ := if b then 1 else 0

def configurationCount {N : ℕ} (eta : BinaryConfiguration N) : ℝ :=
  ∑ i, binaryValue (eta i)

def configurationLinear {N : ℕ} (c : ℝ) (t : Fin N → ℝ)
    (eta : BinaryConfiguration N) : ℝ :=
  ∑ i, t i * (binaryValue (eta i) - c)

/-- A genuine coordinate resampling generator, including the zero change
when the proposed bit already equals the current bit. -/
def configurationHeatBath {N : ℕ} (c : ℝ) (i : Fin N)
    (f : BinaryConfiguration N → ℝ) (eta : BinaryConfiguration N) : ℝ :=
  c * (f (Function.update eta i true) - f eta) +
    (1 - c) * (f (Function.update eta i false) - f eta)

/-- The two updates use the original bits, so this is the transposition
of coordinates `i` and `j`. -/
def configurationSwap {N : ℕ} (eta : BinaryConfiguration N)
    (i j : Fin N) : BinaryConfiguration N :=
  Function.update (Function.update eta i (eta j)) j (eta i)

/-- `N+1` sites, left reservoir at site zero, and exactly `N` adjacent
exchange clocks. -/
def configurationReservoirGenerator (N : ℕ) (c epsilon : ℝ)
    (f : BinaryConfiguration (N + 1) → ℝ)
    (eta : BinaryConfiguration (N + 1)) : ℝ :=
  configurationHeatBath c 0 f eta +
    ∑ i : Fin N, epsilon *
      (f (configurationSwap eta i.castSucc i.succ) - f eta)

def configurationReservoirPotential (N : ℕ) (c epsilon : ℝ)
    (eta : BinaryConfiguration (N + 1)) : ℝ :=
  configurationLinear c
    (fun i => killedLifetime (N + 1) epsilon i.val) eta

theorem configuration_linear_update {N : ℕ} (c : ℝ) (t : Fin N → ℝ)
    (eta : BinaryConfiguration N) (i : Fin N) (b : Bool) :
    configurationLinear c t (Function.update eta i b) -
      configurationLinear c t eta =
      t i * (binaryValue b - binaryValue (eta i)) := by
  unfold configurationLinear
  rw [← Finset.sum_sub_distrib, Finset.sum_eq_single i]
  · simp only [Function.update_self]
    ring
  · intro j _ hji
    simp [Function.update_of_ne hji]
  · simp

theorem configuration_heatBath_linear {N : ℕ} (c : ℝ) (t : Fin N → ℝ)
    (eta : BinaryConfiguration N) (i : Fin N) :
    configurationHeatBath c i (configurationLinear c t) eta =
      t i * (c - binaryValue (eta i)) := by
  unfold configurationHeatBath
  rw [configuration_linear_update, configuration_linear_update]
  simp only [binaryValue, Bool.false_eq_true, ite_false, ite_true]
  ring

theorem configuration_linear_swap {N : ℕ} (c : ℝ) (t : Fin N → ℝ)
    (eta : BinaryConfiguration N) (i j : Fin N) (hij : i ≠ j) :
    configurationLinear c t (configurationSwap eta i j) -
      configurationLinear c t eta =
      (t i - t j) * (binaryValue (eta j) - binaryValue (eta i)) := by
  unfold configurationSwap
  calc
    configurationLinear c t (Function.update (Function.update eta i (eta j)) j (eta i)) -
        configurationLinear c t eta =
      (configurationLinear c t (Function.update (Function.update eta i (eta j)) j (eta i)) -
        configurationLinear c t (Function.update eta i (eta j))) +
      (configurationLinear c t (Function.update eta i (eta j)) -
        configurationLinear c t eta) := by ring
    _ = t j * (binaryValue (eta i) - binaryValue (eta j)) +
        t i * (binaryValue (eta j) - binaryValue (eta i)) := by
      rw [configuration_linear_update, configuration_linear_update]
      simp [Function.update_of_ne hij.symm]
    _ = (t i - t j) * (binaryValue (eta j) - binaryValue (eta i)) := by ring

theorem configuration_reservoir_linear (N : ℕ) (c epsilon : ℝ)
    (t : Fin (N + 1) → ℝ) (eta : BinaryConfiguration (N + 1)) :
    configurationReservoirGenerator N c epsilon (configurationLinear c t) eta =
      t 0 * (c - binaryValue (eta 0)) +
      ∑ i : Fin N, epsilon * (t i.castSucc - t i.succ) *
        (binaryValue (eta i.succ) - binaryValue (eta i.castSucc)) := by
  unfold configurationReservoirGenerator
  rw [configuration_heatBath_linear]
  congr 1
  apply Finset.sum_congr rfl
  intro i _
  have hne : i.castSucc ≠ i.succ := by
    intro h
    have hv := congrArg Fin.val h
    simp only [Fin.val_castSucc, Fin.val_succ] at hv
    omega
  rw [configuration_linear_swap c t eta i.castSucc i.succ hne]
  ring

/-- Discrete integration by parts on the path, including the one-site case. -/
theorem configuration_weighted_path_sum (N : ℕ) :
    ∀ x : Fin (N + 1) → ℝ,
      ((N : ℝ) + 1) * x 0 +
        (∑ i : Fin N, ((N : ℝ) - (i.val : ℝ)) *
          (x i.succ - x i.castSucc)) = ∑ i, x i := by
  induction N with
  | zero =>
      intro x
      simp
  | succ N ih =>
      intro x
      have h := ih (fun i : Fin (N + 1) => x i.succ)
      rw [Fin.sum_univ_succ (fun i : Fin (N + 1) =>
        (((N + 1 : ℕ) : ℝ) - (i.val : ℝ)) * (x i.succ - x i.castSucc))]
      rw [Fin.sum_univ_succ (fun i : Fin (N + 1 + 1) => x i)]
      have ht :
          (∑ i : Fin N, (((N + 1 : ℕ) : ℝ) - (i.succ.val : ℝ)) *
            (x i.succ.succ - x i.succ.castSucc)) =
          ∑ i : Fin N, ((N : ℝ) - (i.val : ℝ)) *
            (x i.succ.succ - x i.castSucc.succ) := by
        apply Finset.sum_congr rfl
        intro i _
        simp only [Fin.val_succ, Nat.cast_add, Nat.cast_one, Fin.castSucc_succ]
        ring
      rw [ht]
      simp only [Fin.val_zero, Nat.cast_zero, sub_zero, Fin.castSucc_zero,
        Nat.cast_add, Nat.cast_one] at *
      linarith

/-- The explicit potential solves the count Poisson equation for the
actual full configuration generator.  No averaging or desired generator
identity appears among the assumptions. -/
theorem configuration_reservoir_poisson (N : ℕ) (c epsilon : ℝ)
    (he : epsilon ≠ 0) (eta : BinaryConfiguration (N + 1)) :
    -configurationReservoirGenerator N c epsilon
      (configurationReservoirPotential N c epsilon) eta =
      configurationCount eta - ((N : ℝ) + 1) * c := by
  unfold configurationReservoirPotential
  rw [configuration_reservoir_linear]
  have hz : killedLifetime (N + 1) epsilon 0 = (N : ℝ) + 1 := by
    simp [killedLifetime]
  have hc : ∀ i : Fin N,
      epsilon * (killedLifetime (N + 1) epsilon i.castSucc.val -
        killedLifetime (N + 1) epsilon i.succ.val) =
        -((N : ℝ) - (i.val : ℝ)) := by
    intro i
    have hf := killedLifetime_forward (N + 1) i.val epsilon he
    simp only [Fin.val_castSucc, Fin.val_succ]
    push_cast at hf
    have heq : killedLifetime (N + 1) epsilon (i.val + 1) -
        killedLifetime (N + 1) epsilon i.val =
        ((N : ℝ) - (i.val : ℝ)) / epsilon := by
      convert hf using 1 <;> ring
    have hm := (eq_div_iff he).mp heq
    nlinarith
  simp only [Fin.val_zero, hz]
  simp_rw [hc]
  have h := configuration_weighted_path_sum N
    (fun i => binaryValue (eta i) - c)
  have hs : (∑ i : Fin (N + 1), (binaryValue (eta i) - c)) =
      configurationCount eta - ((N : ℝ) + 1) * c := by
    simp [Finset.sum_sub_distrib, configurationCount]
  rw [hs] at h
  have ht :
      (∑ i : Fin N, -((N : ℝ) - (i.val : ℝ)) *
        (binaryValue (eta i.succ) - binaryValue (eta i.castSucc))) =
      -(∑ i : Fin N, ((N : ℝ) - (i.val : ℝ)) *
        ((binaryValue (eta i.succ) - c) - (binaryValue (eta i.castSucc) - c))) := by
    rw [← Finset.sum_neg_distrib]
    apply Finset.sum_congr rfl
    intro i _
    ring
  rw [ht]
  linarith

end FiniteSwap
