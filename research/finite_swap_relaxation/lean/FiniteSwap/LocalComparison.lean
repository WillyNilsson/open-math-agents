import Mathlib

/-!
# The actual two-site quadratic-form comparison

Coordinates x,y,z are the coefficients of |01>, |10>, |11>. The |00>
coordinate is annihilated by both operators and consequently does not occur.
For a = sqrt(1-c), b = sqrt(c), edgeEnergy is the reversible symmetric
East-plus-swap edge form. comparatorEnergy is the orthogonal-complement
projector form with kernel spanned by |00> and the two-site stationary vector.

The statements below prove the concrete quadratic inequalities. The assembly
over a graph and the identification of the empty-set dual basis remain in
the written proof. Research/formalization: ChatGPT. Direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

def edgeEnergy (eps a b x y z : ℝ) : ℝ :=
  (b * y - a * z)^2 + eps * (x - y)^2

def comparatorNumerator (a b x y z : ℝ) : ℝ :=
  (1 + a^2) * (x^2 + y^2 + z^2) - (a * x + a * y + b * z)^2

def comparatorEnergy (a b x y z : ℝ) : ℝ :=
  comparatorNumerator a b x y z / (1 + a^2)

theorem comparator_numerator_squares (a b x y z : ℝ)
    (hunit : a^2 + b^2 = 1) :
    comparatorNumerator a b x y z =
      a^2 * (x - y)^2 + (b * x - a * z)^2 + (b * y - a * z)^2 := by
  unfold comparatorNumerator
  linear_combination -(x^2 + y^2 + z^2) * hunit

theorem comparator_energy_nonneg (a b x y z : ℝ)
    (hunit : a^2 + b^2 = 1) : 0 ≤ comparatorEnergy a b x y z := by
  unfold comparatorEnergy
  rw [comparator_numerator_squares a b x y z hunit]
  positivity

/-- An exact sum-of-squares certificate; epsilon need not be positive here. -/
theorem local_comparison_sos (eps a b x y z : ℝ)
    (hunit : a^2 + b^2 = 1) :
    (1 + 2 * eps) * edgeEnergy eps a b x y z
        - eps * comparatorNumerator a b x y z =
      (b * y - a * z - eps * b * (x - y))^2
        + eps^2 * (1 + a^2) * (x - y)^2 := by
  unfold edgeEnergy comparatorNumerator
  linear_combination
    (eps * (2 * x * y + z^2) - eps^2 * (x - y)^2) * hunit

/-- Concrete local operator comparison, with no spectral conclusion assumed. -/
theorem local_edge_comparison (eps a b x y z : ℝ)
    (heps : 0 ≤ eps) (hunit : a^2 + b^2 = 1) :
    (eps * (1 + a^2) / (1 + 2 * eps)) * comparatorEnergy a b x y z
      ≤ edgeEnergy eps a b x y z := by
  have hd : 0 < 1 + a^2 := by positivity
  have he : 0 < 1 + 2 * eps := by linarith
  have hrw :
      (eps * (1 + a^2) / (1 + 2 * eps)) * comparatorEnergy a b x y z
        = eps * comparatorNumerator a b x y z / (1 + 2 * eps) := by
    unfold comparatorEnergy
    field_simp [ne_of_gt hd, ne_of_gt he]
    <;> ring
  rw [hrw]
  apply (div_le_iff₀ he).2
  have hsos := local_comparison_sos eps a b x y z hunit
  have hnonneg : 0 ≤
      (b * y - a * z - eps * b * (x - y))^2
        + eps^2 * (1 + a^2) * (x - y)^2 := by positivity
  nlinarith

theorem density_sqrt_unit (c : ℝ) (hc0 : 0 ≤ c) (hc1 : c ≤ 1) :
    (Real.sqrt (1 - c))^2 + (Real.sqrt c)^2 = 1 := by
  rw [Real.sq_sqrt (sub_nonneg.mpr hc1), Real.sq_sqrt hc0]
  ring

/-- The two-site comparison with the physical density parameter substituted. -/
theorem density_edge_comparison (eps c x y z : ℝ)
    (heps : 0 ≤ eps) (hc0 : 0 ≤ c) (hc1 : c ≤ 1) :
    (eps * (2 - c) / (1 + 2 * eps)) *
        comparatorEnergy (Real.sqrt (1 - c)) (Real.sqrt c) x y z
      ≤ edgeEnergy eps (Real.sqrt (1 - c)) (Real.sqrt c) x y z := by
  have h := local_edge_comparison eps (Real.sqrt (1 - c))
    (Real.sqrt c) x y z heps (density_sqrt_unit c hc0 hc1)
  rw [Real.sq_sqrt (sub_nonneg.mpr hc1)] at h
  have hid : (1 : ℝ) + (1 - c) = 2 - c := by ring
  rw [hid] at h
  exact h

/-- The elementary density factor used in the published simple gap bound. -/
theorem sqrt_density_square_lower (c : ℝ) (hc0 : 0 ≤ c) (hc1 : c ≤ 1) :
    c^2 / 4 ≤ (1 - Real.sqrt (1 - c))^2 := by
  let a := Real.sqrt (1 - c)
  have ha0 : 0 ≤ a := Real.sqrt_nonneg _
  have ha2 : a^2 = 1 - c := Real.sq_sqrt (sub_nonneg.mpr hc1)
  have ha1 : a ≤ 1 := by nlinarith
  have hhalf : c / 2 ≤ 1 - a := by nlinarith [sq_nonneg (1 - a)]
  have hprod := mul_nonneg (sub_nonneg.mpr hhalf)
    (show 0 ≤ 1 - a + c / 2 by linarith)
  change c^2 / 4 ≤ (1 - a)^2
  nlinarith

/-- A checked scalar consequence of the operator and weighted-row constants.
This statement alone is not the graph spectral-gap theorem. -/
theorem simple_density_gap_constant (eps c : ℝ)
    (heps : 0 ≤ eps) (hc0 : 0 ≤ c) (hc1 : c ≤ 1) :
    eps * c^2 / (4 * (1 + 2 * eps))
      ≤ eps * (1 - Real.sqrt (1 - c))^2 / (1 + 2 * eps) := by
  have he : 0 < 1 + 2 * eps := by linarith
  calc
    eps * c^2 / (4 * (1 + 2 * eps))
        = (eps / (1 + 2 * eps)) * (c^2 / 4) := by
          field_simp [ne_of_gt he]
          <;> ring
    _ ≤ (eps / (1 + 2 * eps)) * (1 - Real.sqrt (1 - c))^2 :=
      mul_le_mul_of_nonneg_left (sqrt_density_square_lower c hc0 hc1)
        (div_nonneg heps he.le)
    _ = eps * (1 - Real.sqrt (1 - c))^2 / (1 + 2 * eps) := by ring

end FiniteSwap
