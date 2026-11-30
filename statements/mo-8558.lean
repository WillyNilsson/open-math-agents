import Mathlib.RingTheory.PowerSeries.WellKnown
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Analysis.Complex.Basic

/-!
# Explicit moments of the limiting squared singular-value distribution

Radek Adamczak, MathOverflow question 8558 (December 2009):
https://mathoverflow.net/questions/8558

The entries of the iid matrix are normalized to variance one. Let `a = |z|²`.
The compactly supported limiting probability law of `(X/√n-zI)(X/√n-zI)*`
is characterized by its Stieltjes transform `m(w) = ∫ (s-w)⁻¹ dν(s)`. With
`U(t) = -m(1/t)`, its published equation reads
`U (1-U)² = t (1+(a-1)U)` and `U(0) = 0`. See Bourgade, Yau and Yin,
*Local Circular Law for Random Matrices*, equation (3.1),
https://doi.org/10.1007/s00440-013-0514-z . The macroscopic limiting law under
the iid finite-variance assumption is also the square, scalar-signal case of
Dozier and Silverstein, *On the empirical distribution of eigenvalues of large
dimensional information-plus-noise-type matrices*,
https://doi.org/10.1016/j.jmva.2006.09.006 . For compact support, the
coefficient of `t^(k+1)` in `U` is exactly `∫ s^k dν(s)`, by expansion at
infinity. `IsShiftedSquaredLimit` uses this standard moment-transform
characterization to specify the limiting law independently of the answer.

The question asks to evaluate these deterministic limiting moments. The
probability theorem that identifies the limiting law of the iid matrix
ensemble is the published input. Existence and uniqueness of the normalized
series branch, and the binomial expression for every measure moment, are
both included below.
-/

namespace OMA.S_mo_8558
open PowerSeries MeasureTheory Finset
open scoped PowerSeries

/-- The expansion of `-m(1/t)` for a compactly supported real measure. -/
noncomputable def momentTransform (ν : Measure ℝ) : ℝ⟦X⟧ :=
  X * mk (fun k : ℕ => ∫ s : ℝ, s ^ k ∂ν)

/-- Published characterization in formal powers of `t = 1/w`. -/
def IsLimitBranch (a : ℝ) (U : ℝ⟦X⟧) : Prop :=
  constantCoeff U = 0 ∧ U * (1 - U)^2 = X * (1 + (C a - 1) * U)

/-- A compactly supported probability law on the nonnegative real axis whose
moment transform obeys the shifted circular-law equation. -/
def IsShiftedSquaredLimit (a : ℝ) (ν : Measure ℝ) : Prop :=
  IsProbabilityMeasure ν ∧ (∃ b : ℝ, ∀ᵐ s ∂ν, s ∈ Set.Icc 0 b) ∧
    IsLimitBranch a (momentTransform ν)

theorem main :
    ∀ z : ℂ, (∃! U : ℝ⟦X⟧, IsLimitBranch (Complex.normSq z) U) ∧
      ∀ ν : Measure ℝ, IsShiftedSquaredLimit (Complex.normSq z) ν → ∀ k : ℕ,
        (∫ s : ℝ, s ^ k ∂ν) =
          (∑ j ∈ range (k + 1), ((k + 1).choose j : ℝ) *
            ((2*k).choose (k-j) : ℝ) * (Complex.normSq z)^j) / (k+1 : ℝ) := by
  sorry

end OMA.S_mo_8558
