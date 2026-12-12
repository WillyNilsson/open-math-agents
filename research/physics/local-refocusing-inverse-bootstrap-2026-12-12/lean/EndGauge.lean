import QutritRoute
import Mathlib

/-! Exact integer charge differences and actual diagonal conjugation
of graded matrices. This supplies a tensor-independent matrix bridge
for the terminal phase gauge. -/
namespace PhysicsResearch.EndGauge
noncomputable section
open Matrix
open PhysicsResearch.QutritRoute

def rawCharge (s : State) : ℕ := s.1+chargeDigits s.2

theorem raw_move_charge {s t : State} (h : Move s t) :
    rawCharge s=rawCharge t ∨ rawCharge s=rawCharge t+2^s.2.length := by
  cases h with
  | transfer a xs ha =>
    left
    simp [rawCharge,chargeDigits]
    omega
  | bulk u h =>
    rcases digit_move_charge h with hc|hc
    · left; simp [rawCharge,hc]
    · right; simp [rawCharge,hc,Nat.add_assoc]

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

def phaseGauge (q : ι → ℤ) (z : ℂ) : Matrix ι ι ℂ :=
  Matrix.diagonal (fun i=>z^(q i))

theorem gauge_inverse (q : ι → ℤ) (z : ℂ) (hz : z≠0) :
    phaseGauge q z * phaseGauge (fun i=>-q i) z = 1 := by
  unfold phaseGauge
  rw [Matrix.diagonal_mul_diagonal]
  ext i j
  by_cases h : i=j
  · subst j
    simp only [Matrix.diagonal_apply_eq, Pi.mul_apply,Matrix.one_apply_eq]
    rw [← zpow_add₀ hz,add_neg_cancel,zpow_zero]
  · simp [Matrix.diagonal_apply,Matrix.one_apply,h]

theorem graded_gauge (q : ι → ℤ) (z : ℂ) (hz : z≠0) (k : ℤ)
    (A : Matrix ι ι ℂ)
    (hA : ∀ i j,A i j≠0 → q i-q j=k) :
    phaseGauge q z*A*phaseGauge (fun i=>-q i) z = (z^k) • A := by
  ext i j
  unfold phaseGauge
  rw [Matrix.mul_diagonal,Matrix.diagonal_mul,Matrix.smul_apply,smul_eq_mul]
  by_cases he : A i j=0
  · simp [he]
  · have hh := hA i j he
    calc
      _ = (z^(q i)*z^(-q j))*A i j := by ring
      _ = _ := by rw [← zpow_add₀ hz,← sub_eq_add_neg,hh]

end
end PhysicsResearch.EndGauge
