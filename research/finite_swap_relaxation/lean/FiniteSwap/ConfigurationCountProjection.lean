import FiniteSwap.FullEastFlow
import FiniteSwap.BinomialPoisson

/-!
# Actual configuration count projection and count-trial energy

The natural count is pushed through the recursively defined Bernoulli
expectation. The full East generator's energy on every count function is
then computed from its actual reservoir, exchange and facilitated clocks.
No conditional distribution or averaged-generator identity is assumed.

Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators InnerProductSpace
open MeasureTheory

def configurationNatCount {N : ℕ} (eta : BinaryConfiguration N) : ℕ :=
  ∑ i, if eta i then 1 else 0

theorem configuration_nat_count_cast {N : ℕ} (eta : BinaryConfiguration N) :
    (configurationNatCount eta : ℝ) = configurationCount eta := by
  simp [configurationNatCount, configurationCount, binaryValue]

theorem configuration_nat_count_cons (N : ℕ) (b : Bool)
    (eta : BinaryConfiguration N) :
    configurationNatCount (Fin.cons b eta) =
      configurationNatCount eta + (if b then 1 else 0) := by
  unfold configurationNatCount
  rw [Fin.sum_univ_succ]
  simp only [Fin.cons_zero, Fin.cons_succ]
  exact Nat.add_comm _ _

def configurationCountLift {N : ℕ} (h : ℕ → ℝ)
    (eta : BinaryConfiguration N) : ℝ := h (configurationNatCount eta)

theorem configuration_count_lift_cons_false (N : ℕ) (h : ℕ → ℝ)
    (eta : BinaryConfiguration N) :
    configurationCountLift h (Fin.cons false eta) = configurationCountLift h eta := by
  simp [configurationCountLift, configuration_nat_count_cons]

theorem configuration_count_lift_cons_true (N : ℕ) (h : ℕ → ℝ)
    (eta : BinaryConfiguration N) :
    configurationCountLift h (Fin.cons true eta) =
      configurationCountLift (fun k => h (k + 1)) eta := by
  simp [configurationCountLift, configuration_nat_count_cons]

/-- The actual product measure pushes forward to the explicit binomial law. -/
theorem configuration_count_pushforward (N : ℕ) (c : ℝ) (h : ℕ → ℝ) :
    configurationExpectation N c (configurationCountLift h) =
      binomialExpectation N c h := by
  induction N generalizing h with
  | zero => simp [configurationExpectation, configurationCountLift,
      configurationNatCount, binomialExpectation_zero]
  | succ N ih =>
      simp only [configurationExpectation]
      simp_rw [configuration_count_lift_cons_false, configuration_count_lift_cons_true]
      rw [ih, ih, binomialExpectation_succ]

theorem configuration_nat_count_adjacent_swap (N : ℕ)
    (eta : BinaryConfiguration (N + 1)) (i : Fin N) :
    configurationNatCount (configurationSwap eta i.castSucc i.succ) =
      configurationNatCount eta := by
  apply Nat.cast_injective (R := ℝ)
  rw [configuration_nat_count_cast, configuration_nat_count_cast]
  exact configuration_count_adjacent_swap N eta i

theorem configuration_count_lift_adjacent_swap (N : ℕ) (h : ℕ → ℝ)
    (eta : BinaryConfiguration (N + 1)) (i : Fin N) :
    configurationCountLift h (configurationSwap eta i.castSucc i.succ) =
      configurationCountLift h eta := by
  unfold configurationCountLift
  rw [configuration_nat_count_adjacent_swap]

theorem configuration_count_lift_head_difference (N : ℕ) (h : ℕ → ℝ)
    (b : Bool) (eta : BinaryConfiguration N) :
    configurationDifference (0 : Fin (N + 1)) (configurationCountLift h)
      (Fin.cons b eta) =
      h (configurationNatCount eta + 1) - h (configurationNatCount eta) := by
  simp [configurationDifference, configuration_update_head,
    configurationCountLift, configuration_nat_count_cons]

theorem configuration_count_lift_head_square (N : ℕ) (c : ℝ) (h : ℕ → ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => (configurationDifference 0 (configurationCountLift h) eta)^2) =
      binomialExpectation N c (fun k => (h (k + 1) - h k)^2) := by
  simp only [configurationExpectation]
  simp_rw [configuration_count_lift_head_difference]
  change (1-c) * configurationExpectation N c
      (configurationCountLift (fun k => (h (k+1)-h k)^2)) +
      c * configurationExpectation N c
      (configurationCountLift (fun k => (h (k+1)-h k)^2)) = _
  rw [configuration_count_pushforward]
  ring

theorem configuration_count_lift_head_pair_energy (N : ℕ) (c : ℝ) (h : ℕ → ℝ) :
    configurationExpectation (N + 1 + 1) c
      (fun eta => binaryValue (eta 0) *
        (configurationDifference (Fin.succ (0 : Fin (N + 1)))
          (configurationCountLift h) eta)^2) =
      c * binomialExpectation N c (fun k => (h (k + 2) - h (k + 1))^2) := by
  change (1-c) * configurationExpectation (N+1) c
    (fun eta => binaryValue false *
      (configurationDifference (Fin.succ (0 : Fin (N+1)))
        (configurationCountLift h) (Fin.cons false eta))^2) +
    c * configurationExpectation (N+1) c
    (fun eta => binaryValue true *
      (configurationDifference (Fin.succ (0 : Fin (N+1)))
        (configurationCountLift h) (Fin.cons true eta))^2) = _
  simp only [binaryValue,
    Bool.false_eq_true, ite_false, ite_true, zero_mul, one_mul,
    configuration_expectation_const, mul_zero, zero_add,
    configuration_difference_cons_succ]
  simp_rw [configuration_count_lift_cons_true]
  rw [configuration_count_lift_head_square]

/-- Every actual adjacent facilitated count-trial energy has the same
two-coordinate binomial expression. -/
theorem configuration_count_lift_adjacent_energy (N : ℕ) (c : ℝ) :
    ∀ (i : Fin (N + 1)) (h : ℕ → ℝ),
      configurationExpectation (N + 1 + 1) c
        (fun eta => binaryValue (eta i.castSucc) *
          (configurationDifference i.succ (configurationCountLift h) eta)^2) =
        c * binomialExpectation N c (fun k => (h (k + 2) - h (k + 1))^2) := by
  induction N with
  | zero =>
      intro i h
      have hi : i = 0 := Fin.eq_zero i
      subst i
      simpa only [Fin.castSucc_zero] using configuration_count_lift_head_pair_energy 0 c h
  | succ N ih =>
      intro i
      refine Fin.cases ?_ (fun j => ?_) i
      · intro h
        simpa only [Fin.castSucc_zero] using
          configuration_count_lift_head_pair_energy (N+1) c h
      · intro h
        change (1-c) * configurationExpectation (N+1+1) c
          (fun eta => binaryValue ((Fin.cons false eta : BinaryConfiguration (N+1+1+1))
              j.succ.castSucc) *
            (configurationDifference j.succ.succ (configurationCountLift h)
              (Fin.cons false eta))^2) +
          c * configurationExpectation (N+1+1) c
          (fun eta => binaryValue ((Fin.cons true eta : BinaryConfiguration (N+1+1+1))
              j.succ.castSucc) *
            (configurationDifference j.succ.succ (configurationCountLift h)
              (Fin.cons true eta))^2) = _
        simp only [Fin.castSucc_succ, Fin.cons_succ,
          configuration_difference_cons_succ]
        simp_rw [configuration_count_lift_cons_false, configuration_count_lift_cons_true]
        rw [ih j h, ih j (fun k => h (k+1)), binomialExpectation_succ]
        ring

theorem configuration_reservoir_count_lift_energy (N : ℕ) (c epsilon : ℝ)
    (h : ℕ → ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => configurationCountLift h eta *
        -configurationReservoirGenerator N c epsilon (configurationCountLift h) eta) =
      c * (1-c) * binomialExpectation N c (fun k => (h (k+1)-h k)^2) := by
  rw [configuration_reservoir_dirichlet]
  simp_rw [configuration_count_lift_adjacent_swap]
  simp only [sub_self, zero_pow (by decide : 2 ≠ 0), configuration_expectation_const,
    Finset.sum_const_zero, mul_zero, add_zero]
  simp_rw [configuration_count_lift_cons_true, configuration_count_lift_cons_false]
  change c * (1-c) * configurationExpectation N c
    (configurationCountLift (fun k => (h (k+1)-h k)^2)) = _
  rw [configuration_count_pushforward]

/-- Exact energy of every count-only trial for the actual full model.
The swap contribution vanishes by a proved count-preservation identity. -/
theorem configuration_east_count_lift_energy (N : ℕ) (c epsilon : ℝ)
    (h : ℕ → ℝ) :
    configurationExpectation (N + 1) c
      (fun eta => configurationCountLift h eta *
        -configurationEastGenerator N c epsilon (configurationCountLift h) eta) =
      c * (1-c) * binomialExpectation N c
        (fun k => ((k : ℝ)+1) * (h (k+1)-h k)^2) := by
  rw [configuration_east_dirichlet, configuration_reservoir_count_lift_energy]
  cases N with
  | zero =>
      simp [binomialExpectation_zero]
  | succ N =>
      simp_rw [configuration_count_lift_adjacent_energy]
      simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
      have hs := binomial_first_moment_stein N c
        (fun k => (h (k+1)-h k)^2)
      have hf : (fun k : ℕ => ((k : ℝ)+1) * (h (k+1)-h k)^2) =
          (fun k : ℕ => (k : ℝ) * (h (k+1)-h k)^2 + (h (k+1)-h k)^2) := by
        funext k
        ring
      rw [hf, binomialExpectation_add, hs]
      ring

end FiniteSwap
