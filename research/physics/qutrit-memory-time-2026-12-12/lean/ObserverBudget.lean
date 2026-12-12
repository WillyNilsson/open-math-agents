import Mathlib

/-! Finite hybrid argument with explicit per-round resource costs.
The Schatten norm applications are established in the written report. -/
namespace PhysicsResearch.ObserverBudget
noncomputable section
open scoped BigOperators

theorem variable_hybrid_bound {E : Type*} [NormedAddCommGroup E]
    (x y : ℕ → E) (cost : ℕ → ℝ)
    (hstep : ∀ j, ‖x (j+1)-y (j+1)‖ ≤ ‖x j-y j‖+cost j)
    (n : ℕ) :
    ‖x n-y n‖ ≤ ‖x 0-y 0‖+∑ j∈Finset.range n,cost j := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Finset.sum_range_succ]
    exact (hstep n).trans (by linarith)

theorem constant_hybrid_bound {E : Type*} [NormedAddCommGroup E]
    (x y : ℕ → E) (c : ℝ) (h0 : x 0=y 0)
    (hstep : ∀ j, ‖x (j+1)-y (j+1)‖≤‖x j-y j‖+c)
    (n : ℕ) :
    ‖x n-y n‖ ≤ (n:ℝ)*c := by
  have h := variable_hybrid_bound x y (fun _=>c) hstep n
  simpa [h0,nsmul_eq_mul] using h

/-- The memory-time product required for a specified distinguishing
advantage, given a rank-two gauge defect. -/
theorem memory_time_lower (D a g p ε T : ℝ)
    (hD : 0<D) (ha : 0<a) (hg : 0<g) (hp : 0<p)
    (h : 1-2*ε ≤ 2*Real.sqrt 3*a*g*p*T) :
    (1-2*ε)/(2*Real.sqrt 3*a*g*p) ≤ T := by
  have hs : 0<Real.sqrt 3 := Real.sqrt_pos.2 (by norm_num)
  apply (div_le_iff₀ (by positivity : 0<2*Real.sqrt 3*a*g*p)).2
  nlinarith only [h]

theorem infinite_temperature_budget (L : ℕ) (a g ε T : ℝ)
    (ha : 0<a) (hg : 0<g)
    (h : 1-2*ε ≤
      2*Real.sqrt 3*a*g*(1/(2*(3:ℝ)^L))*T) :
    (1-2*ε)*(3:ℝ)^L/(Real.sqrt 3*a*g) ≤ T := by
  have hs : 0<Real.sqrt 3 := Real.sqrt_pos.2 (by norm_num)
  have hp : 0<(3:ℝ)^L := by positivity
  apply (div_le_iff₀ (by positivity : 0<Real.sqrt 3*a*g)).2
  have hh := mul_le_mul_of_nonneg_right h hp.le
  have he : 2*Real.sqrt 3*a*g*(1/(2*(3:ℝ)^L))*T*(3:ℝ)^L =
      T*(Real.sqrt 3*a*g) := by field_simp <;> ring
  simpa only [he] using hh

end
end PhysicsResearch.ObserverBudget
