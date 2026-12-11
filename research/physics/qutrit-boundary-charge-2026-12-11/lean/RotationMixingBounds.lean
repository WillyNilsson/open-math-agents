import Mathlib

/-! Finite dimensional/evaluation and contraction bounds. The abstract
hypotheses are instantiated in the written report by the published LPS
spectral gap and the compact group evaluation identity. -/
namespace PhysicsResearch.FixedAlphabet
noncomputable section
open scoped BigOperators

def contractionIter {E : Type*} (T : E → E) : ℕ → E → E
  | 0,x => x
  | n+1,x => T (contractionIter T n x)

theorem contraction_iter_norm {E : Type*} [NormedAddCommGroup E]
    (T : E → E) (ρ : ℝ) (hρ : 0 ≤ ρ)
    (hT : ∀ x, ‖T x‖ ≤ ρ*‖x‖) (n : ℕ) (x : E) :
    ‖contractionIter T n x‖ ≤ ρ^n*‖x‖ := by
  induction n with
  | zero => simp [contractionIter]
  | succ n ih =>
    calc
      _ ≤ ρ*‖contractionIter T n x‖ := hT _
      _ ≤ ρ*(ρ^n*‖x‖) := mul_le_mul_of_nonneg_left ih hρ
      _ = _ := by rw [pow_succ]; ring

/-- Two point evaluations on a mean-zero subspace with a common norm
bound. No assumption of exact vanishing of the observations. -/
theorem two_evaluation_bound {E : Type*} [NormedAddCommGroup E]
    (T : E → E) (ρ c : ℝ) (hρ : 0 ≤ ρ) (hc : 0 ≤ c)
    (hT : ∀ x, ‖T x‖ ≤ ρ*‖x‖) (f g : E → ℂ)
    (hf : ∀ x, ‖f x‖ ≤ c*‖x‖) (hg : ∀ x, ‖g x‖ ≤ c*‖x‖)
    (n : ℕ) (x : E) :
    ‖f (contractionIter T n x)-g (contractionIter T n x)‖ ≤
      2*c*ρ^n*‖x‖ := by
  let y := contractionIter T n x
  have hy : ‖y‖ ≤ ρ^n*‖x‖ := contraction_iter_norm T ρ hρ hT n x
  calc
    _ ≤ ‖f y‖+‖g y‖ := norm_sub_le _ _
    _ ≤ c*‖y‖+c*‖y‖ := add_le_add (hf _) (hg _)
    _ = 2*c*‖y‖ := by ring
    _ ≤ 2*c*(ρ^n*‖x‖) := mul_le_mul_of_nonneg_left hy (by positivity)
    _ = _ := by ring

/-- Dimension bound for the full polynomial coefficient space through
integer angular momentum d. -/
theorem rotation_dimension_bound (d : ℕ) :
    (∑ l ∈ Finset.range (d+1), (2*l+1)^2) ≤ 4*(d+1)^3 := by
  calc
    _ ≤ ∑ _l ∈ Finset.range (d+1), (2*(d+1))^2 := by
      apply Finset.sum_le_sum
      intro l hl
      have hh : l < d+1 := Finset.mem_range.mp hl
      have hh' : 2*l+1 ≤ 2*(d+1) := by omega
      gcongr
    _ = _ := by simp; ring

def lazyRate : ℝ := (1+Real.sqrt 5)/4

theorem lazy_rate_nonnegative : 0 ≤ lazyRate := by
  unfold lazyRate
  positivity

theorem lazy_rate_upper : lazyRate ≤ (13/16:ℝ) := by
  unfold lazyRate
  have hs : (Real.sqrt 5)^2=5 := Real.sq_sqrt (by norm_num)
  have hn := Real.sqrt_nonneg 5
  nlinarith

theorem rational_rate_fourth : (13/16:ℝ)^4 < 1/2 := by norm_num

theorem rational_rate_twelfth : (13/16:ℝ)^12 ≤ 1/8 := by norm_num

/-- A conservative integer-block exponential budget. For d=2k-1,
the sqrt-dimension factor is at most 32 k^2 when k>=1. -/
theorem block_exponential_budget (u : ℕ) (k ρ : ℝ)
    (hk0 : 0 ≤ k) (hk : k ≤ (2:ℝ)^u)
    (hρ0 : 0 ≤ ρ) (hρ : ρ ≤ 13/16) :
    32*k^2*ρ^(12*u) ≤ 32*(1/2:ℝ)^u := by
  have hp : ρ^12 ≤ (1/8:ℝ) :=
    (pow_le_pow_left₀ hρ0 hρ 12).trans rational_rate_twelfth
  have hp' : ρ^(12*u) ≤ (1/8:ℝ)^u := by
    rw [pow_mul]
    exact pow_le_pow_left₀ (by positivity) hp u
  have hk2 : k^2 ≤ ((2:ℝ)^u)^2 :=
    (sq_le_sq₀ hk0 (by positivity)).2 hk
  calc
    _ ≤ (32*((2:ℝ)^u)^2)*(1/8:ℝ)^u := by
      exact mul_le_mul (mul_le_mul_of_nonneg_left hk2 (by norm_num)) hp'
        (by positivity) (by positivity)
    _ = 32*((((2:ℝ)^2)^u)*(1/8:ℝ)^u) := by
      rw [show ((2:ℝ)^u)^2 = ((2:ℝ)^2)^u by rw [← pow_mul, ← pow_mul, Nat.mul_comm u 2]]
      ring
    _ = _ := by rw [← mul_pow]; norm_num

/-- Exponential iteration and two evaluation estimates are separated
from the actual SO(3) representation proof. -/
theorem fixed_rate_budget (u : ℕ) (k : ℝ) (hk0 : 0 ≤ k) (hk : k ≤ (2:ℝ)^u) :
    32*k^2*lazyRate^(12*u) ≤ 32*(1/2:ℝ)^u :=
  block_exponential_budget u k lazyRate hk0 hk lazy_rate_nonnegative lazy_rate_upper

end
end PhysicsResearch.FixedAlphabet
