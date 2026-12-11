import Mathlib

/-! Conditional algebraic lemmas. Every geometric/analytic input is explicit. -/

namespace PC6135

theorem tail_absorption (N D T base tail E e : ℝ)
    (hbase : -6*N + D ≤ base)
    (htail : tail ≤ N*T + D)
    (hE : E = base - tail/2)
    (he : e = -6-T/2) : N*e + D/2 ≤ E := by
  rw [hE, he]
  nlinarith

theorem defect_budget (N D E e C : ℝ)
    (hlower : N*e+D/2 ≤ E)
    (hupper : E ≤ N*e+C) : D ≤ 2*C := by
  linarith

theorem bad_anchor_budget (N D E e K delta bad : ℝ)
    (hK : 0 ≤ K)
    (hlower : N*e+D/2 ≤ E)
    (hcount : delta*bad ≤ K*D) : delta*bad ≤ 2*K*(E-N*e) := by
  have hD : D ≤ 2*(E-N*e) := by linarith
  have hmul := mul_le_mul_of_nonneg_left hD hK
  nlinarith

theorem occupancy_exclusion (M : ℕ) (hM : 1 ≤ M)
    (hincident : (800:ℝ)*((M:ℝ)-1)-363*(M:ℝ) ≤ 1) : M = 1 := by
  by_contra h
  have htwo : 2 ≤ M := by omega
  have htwo' : (2:ℝ) ≤ (M:ℝ) := by exact_mod_cast htwo
  nlinarith

theorem widened_spherical_code_margin (w : ℝ) (hw0 : 0 ≤ w)
    (hw1 : w ≤ 1/100) :
    (1+5*w)/(2*(1+w)) ≤ 105/202 ∧ (105:ℝ)/202 < 209/400 := by
  constructor
  · apply (div_le_iff₀ (by linarith : 0 < 2*(1+w))).2
    nlinarith
  · norm_num

theorem cell_interaction_constants :
    (439913:ℝ)/1215 < 363 ∧
    (1:ℝ) < 800-2*(439913/1215) ∧
    (1:ℝ) < 800-439913/1215 := by norm_num

theorem covering_and_path_constants :
    (1:ℝ)/2 < (99/100)^2 ∧ (3:ℝ)/4 < (99/100)^2 ∧
    (27:ℝ)/2 < 16 := by norm_num

theorem deletion_energy_budget (N m e D E EY : ℝ)
    (hdrop : EY+74*m ≤ E)
    (hseparated : (N-m)*e+D/2 ≤ EY) :
    N*e+D/2+(74-e)*m ≤ E := by
  nlinarith

theorem deletion_count_budget (N m e D E : ℝ)
    (he : e ≤ 0) (hm : 0 ≤ m) (hD : 0 ≤ D)
    (hbudget : N*e+D/2+(74-e)*m ≤ E) :
    74*m ≤ E-N*e := by
  have hprod := mul_nonpos_of_nonpos_of_nonneg he hm
  nlinarith

theorem retained_defect_budget (N m e D E : ℝ)
    (he : e ≤ 0) (hm : 0 ≤ m)
    (hbudget : N*e+D/2+(74-e)*m ≤ E) :
    D ≤ 2*(E-N*e) := by
  have hprod := mul_nonpos_of_nonpos_of_nonneg he hm
  nlinarith

end PC6135
