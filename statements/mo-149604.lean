import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.Data.Nat.Choose.Sum
import Mathlib.Analysis.Real.Sqrt

/-!
MathOverflow 149604 asks for an elementary characterization of a binomial sum
weighted by the regularized lower incomplete gamma function, and tight upper
and lower bounds. The formula is valid for real weights. The two-sided bounds
use nonnegative weights, and the asymptotic fixes the two positive parameters.

For positive integer shape the gamma integral is divided by the factorial of
the shape minus one. At shape zero we use the continuous extension in the
shape parameter for positive t, giving P(0,t) = 1.
-/

open Finset MeasureTheory Filter
open scoped Topology

namespace OMA.S_mo_149604

noncomputable section

def P : ℕ → ℝ → ℝ
  | 0, _ => 1
  | k + 1, t => (∫ x in 0..t, x^k * Real.exp (-x)) / (k.factorial : ℝ)

def S (n : ℕ) (l t : ℝ) := ∑ k ∈ range (n+1), (n.choose k : ℝ) * l^k * P k t

def L (n : ℕ) (a : ℝ) :=
  ∑ k ∈ range (n+1), (n.choose k : ℝ) * a^k / (k.factorial : ℝ)

def D (n : ℕ) (a : ℝ) :=
  ∑ k ∈ range (n+1), (n.choose k : ℝ) * a^k / ((k+1).factorial : ℝ)

theorem main :
    (∀ (n : ℕ) (l t : ℝ),
      S n l t = (1+l)^n - Real.exp (-t) *
        ∑ j ∈ range n, (t^j / (j.factorial : ℝ)) *
          ∑ k ∈ range (n+1), if j < k then (n.choose k : ℝ) * l^k else 0) ∧
    (∀ (n : ℕ) (l t : ℝ), 0 ≤ l → 0 < t →
      Real.exp (-t) * L n (l*t) ≤ S n l t ∧
      S n l t ≤ Real.exp (-t) * L n (l*t) + (1-Real.exp (-t)) * D n (l*t)) ∧
    (∀ (l t : ℝ), 0 < l → 0 < t →
      Tendsto (fun n : ℕ ↦
        (2*Real.pi) * Real.sqrt (Real.sqrt ((n : ℝ)*(l*t))) *
        Real.exp (-(2*Real.sqrt ((n : ℝ)*(l*t)))) * S n l t)
        atTop (𝓝 (Real.sqrt Real.pi * Real.exp (-t-l*t/2)))) := by sorry

end

end OMA.S_mo_149604
