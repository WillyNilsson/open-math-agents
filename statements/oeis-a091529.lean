import Mathlib.NumberTheory.Chebyshev

/-!
# The density of OEIS A091529

Leroy Quet, 8 January 2004. Source: https://oeis.org/A091529

Let H(k) be the k-th harmonic number. A091529 lists the positive integers n for
which the sum of H(k) k! (n-k)! over 1 ≤ k ≤ n is nonzero modulo n+1.
Each k!/j is an integer when 1 ≤ j ≤ k. Expanding the harmonic number using
these exact quotients gives the integer sum below, with the two indices
shifted by one to start at zero.

The entry records decreasing density and century counts that fluctuate.
We take its asymptotic sparsity conjecture to mean natural density zero.
The zero index contributes nothing.
-/

namespace OMA.S_oeis_a091529

open Finset Filter
open scoped Topology

def harmonicFactorialSum (n : ℕ) : ℕ :=
  ∑ k ∈ range n, ∑ j ∈ range (k + 1),
    ((k + 1).factorial / (j + 1)) * (n - (k + 1)).factorial

theorem main :
    Tendsto (fun N : ℕ =>
      (((range N).filter fun n => harmonicFactorialSum n % (n + 1) ≠ 0).card : ℝ) / N)
      atTop (𝓝 0) := by
  sorry

end OMA.S_oeis_a091529
