import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic.FunProp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
# PC-3084: exponential windows under a thermal integral budget

This file proves the analytic consequences of an explicit weighted-integral
budget. Deriving that budget from a quantum Hamiltonian is a separate theorem;
it is not claimed or hidden as a custom axiom here.
-/

open Filter MeasureTheory Set
open scoped Topology

namespace PC3084.GrowthWindow

noncomputable section

def thermalWeight (Λ u : ℝ) : ℝ := (Real.cosh (Λ * u))⁻¹

lemma thermalWeight_pos (Λ u : ℝ) : 0 < thermalWeight Λ u := by
  exact inv_pos.mpr (Real.cosh_pos _)

lemma thermalWeight_continuous (Λ : ℝ) : Continuous (thermalWeight Λ) := by
  unfold thermalWeight
  exact (Real.continuous_cosh.comp (continuous_const.mul continuous_id)).inv₀
    (fun u => ne_of_gt (Real.cosh_pos (Λ*u)))

/-- On nonnegative times, the thermal kernel dominates its exponential tail. -/
theorem thermalWeight_lower (Λ u : ℝ) (hΛ : 0 ≤ Λ) (hu : 0 ≤ u) :
    Real.exp (-Λ*u) ≤ thermalWeight Λ u := by
  have hx : 0 ≤ Λ*u := mul_nonneg hΛ hu
  have hex : Real.exp (-(Λ*u)) ≤ Real.exp (Λ*u) :=
    Real.exp_le_exp.mpr (by linarith)
  have hcosh : Real.cosh (Λ*u) ≤ Real.exp (Λ*u) := by
    rw [Real.cosh_eq]
    linarith
  have hi := one_div_le_one_div_of_le (Real.cosh_pos (Λ*u)) hcosh
  simpa [thermalWeight, Real.exp_neg, one_div, neg_mul] using hi

lemma exp_integrable (r s t : ℝ) :
    IntervalIntegrable (fun u : ℝ => Real.exp (r*u)) volume s t := by
  apply Continuous.intervalIntegrable
  fun_prop

/-- A nondecaying transformed exponential consumes at least the window length. -/
theorem length_le_exponential_integral (Λ rate s t : ℝ)
    (hs : 0 ≤ s) (hst : s ≤ t) (hrate : Λ ≤ rate) :
    t-s ≤ ∫ u in s..t, Real.exp ((rate-Λ)*u) := by
  have hmono := intervalIntegral.integral_mono_on hst
    (intervalIntegrable_const : IntervalIntegrable (fun _ : ℝ => (1:ℝ)) volume s t)
    (exp_integrable (rate-Λ) s t) (fun u hu => by
      apply Real.one_le_exp_iff.mpr
      exact mul_nonneg (sub_nonneg.mpr hrate) (hs.trans hu.1))
  simpa only [intervalIntegral.integral_const, smul_eq_mul, mul_one] using hmono

/-- Finite-window version: once the window exceeds its integral budget, the
    fitted rate is strictly below the thermal rate. -/
theorem rate_lt_of_long_window (Λ rate s t B : ℝ)
    (hs : 0 ≤ s) (hst : s ≤ t) (hlong : B < t-s)
    (hbudget : (∫ u in s..t, Real.exp ((rate-Λ)*u)) ≤ B) :
    rate < Λ := by
  by_contra h
  have hl := length_le_exponential_integral Λ rate s t hs hst (le_of_not_gt h)
  linarith

/-- The strict fixed-rate conclusion, including exclusion of exact saturation. -/
theorem fixed_rate_lt_of_diverging_windows
    (Λ rate B : ℝ) (left right : ℕ → ℝ)
    (hwindow : ∀ᶠ n in atTop, 0 ≤ left n ∧ left n ≤ right n)
    (hlength : Tendsto (fun n => right n-left n) atTop atTop)
    (hbudget : ∀ᶠ n in atTop,
      (∫ u in (left n)..(right n), Real.exp ((rate-Λ)*u)) ≤ B) :
    rate < Λ := by
  have hlong : ∀ᶠ n in atTop, B < right n-left n :=
    hlength.eventually (eventually_gt_atTop B)
  obtain ⟨n, hnwin, hnlong, hnbudget⟩ :=
    (hwindow.and (hlong.and hbudget)).exists
  exact rate_lt_of_long_window Λ rate (left n) (right n) B
    hnwin.1 hnwin.2 hnlong hnbudget

/-- The finite-size rate deficit follows from the minimum integrand at the
    terminal time. There is no claim of an N-independent positive rate gap. -/
theorem finite_window_deficit (Λ rate s t B : ℝ)
    (hs : 0 ≤ s) (hst : s < t) (hB : 0 < B) (hlong : B < t-s)
    (hbudget : (∫ u in s..t, Real.exp ((rate-Λ)*u)) ≤ B) :
    Real.log ((t-s)/B) / t ≤ Λ-rate := by
  have hrate := rate_lt_of_long_window Λ rate s t B hs hst.le hlong hbudget
  have hneg : rate-Λ ≤ 0 := by linarith
  have hmono := intervalIntegral.integral_mono_on hst.le
    (intervalIntegrable_const : IntervalIntegrable
      (fun _ : ℝ => Real.exp ((rate-Λ)*t)) volume s t)
    (exp_integrable (rate-Λ) s t) (fun u hu =>
      Real.exp_le_exp.mpr (mul_le_mul_of_nonpos_left hu.2 hneg))
  have hlow : (t-s)*Real.exp ((rate-Λ)*t) ≤ B := by
    have hh : (t-s)*Real.exp ((rate-Λ)*t) ≤
        ∫ u in s..t, Real.exp ((rate-Λ)*u) := by
      simpa only [intervalIntegral.integral_const, smul_eq_mul] using hmono
    exact hh.trans hbudget
  have hlen : 0 < t-s := sub_pos.mpr hst
  have hlog := Real.log_le_log (mul_pos hlen (Real.exp_pos _)) hlow
  rw [Real.log_mul (ne_of_gt hlen) (ne_of_gt (Real.exp_pos _)), Real.log_exp] at hlog
  apply (div_le_iff₀ (lt_of_le_of_lt hs hst)).mpr
  rw [Real.log_div (ne_of_gt hlen) (ne_of_gt hB)]
  nlinarith

/-- A relative fit with error at most one half supplies the required lower
    envelope. This is the only part of the uniform fit used in the theorem. -/
theorem relative_fit_lower (C a rate t : ℝ) (_ha : 0 ≤ a)
    (hfit : |C-a*Real.exp (rate*t)| ≤ (1/2:ℝ)*(a*Real.exp (rate*t))) :
    (a/2)*Real.exp (rate*t) ≤ C := by
  have h := (abs_le.mp hfit).1
  nlinarith

/-- The integral budget is connected to the observable itself, including the
    thermal kernel and inverse-size normalization, rather than assumed for the
    transformed exponential. -/
theorem observable_to_exponential_budget
    (C : ℝ → ℝ) (Λ rate s t a K N : ℝ)
    (hC : Continuous C) (hΛ : 0 ≤ Λ) (hs : 0 ≤ s) (hst : s ≤ t)
    (ha : 0 < a) (hN : 0 < N)
    (hlower : ∀ u ∈ Icc s t, (a/N)*Real.exp (rate*u) ≤ C u)
    (hbudget : (∫ u in s..t, thermalWeight Λ u * C u) ≤ K/N) :
    (∫ u in s..t, Real.exp ((rate-Λ)*u)) ≤ K/a := by
  have han : 0 < a/N := div_pos ha hN
  have hmono := intervalIntegral.integral_mono_on hst
    ((exp_integrable (rate-Λ) s t).const_mul (a/N))
    (((thermalWeight_continuous Λ).mul hC).intervalIntegrable s t)
    (fun u hu => by
      have hu0 : 0 ≤ u := hs.trans hu.1
      calc
        (a/N)*Real.exp ((rate-Λ)*u) =
            Real.exp (-Λ*u)*((a/N)*Real.exp (rate*u)) := by
              rw [← mul_assoc, mul_comm (Real.exp (-Λ*u)) (a/N), mul_assoc,
                ← Real.exp_add]
              congr 2
              ring
        _ ≤ thermalWeight Λ u * ((a/N)*Real.exp (rate*u)) :=
          mul_le_mul_of_nonneg_right (thermalWeight_lower Λ u hΛ hu0)
            (mul_nonneg han.le (Real.exp_nonneg _))
        _ ≤ thermalWeight Λ u*C u :=
          mul_le_mul_of_nonneg_left (hlower u hu) (thermalWeight_pos Λ u).le)
  rw [intervalIntegral.integral_const_mul] at hmono
  have hfinal : (a/N)*(∫ u in s..t, Real.exp ((rate-Λ)*u)) ≤ K/N :=
    hmono.trans hbudget
  apply (le_div_iff₀ ha).mpr
  have hscaled := (div_le_div_iff_of_pos_right hN).mp (show
      a*(∫ u in s..t, Real.exp ((rate-Λ)*u))/N ≤ K/N by
        simpa [div_mul_eq_mul_div] using hfinal)
  simpa [mul_comm] using hscaled

/-- Full scalar growth consequence of the explicit thermal budget. The
    half-prefactor accounts for eventual uniform relative error at most 1/2. -/
theorem collective_rate_strict
    (C : ℕ → ℝ → ℝ) (Λ rate a K : ℝ) (left right : ℕ → ℝ)
    (hC : ∀ n, Continuous (C n)) (hΛ : 0 ≤ Λ) (ha : 0 < a)
    (hwindow : ∀ᶠ n in atTop, 0 ≤ left n ∧ left n ≤ right n)
    (hlength : Tendsto (fun n => right n-left n) atTop atTop)
    (hlower : ∀ᶠ n in atTop, ∀ u ∈ Icc (left n) (right n),
      (a/((n:ℝ)+2))*Real.exp (rate*u) ≤ C n u)
    (hbudget : ∀ᶠ n in atTop,
      (∫ u in (left n)..(right n), thermalWeight Λ u * C n u) ≤ K/((n:ℝ)+2)) :
    rate < Λ := by
  apply fixed_rate_lt_of_diverging_windows Λ rate (K/a) left right hwindow hlength
  filter_upwards [hwindow, hlower, hbudget] with n hn hlow hbud
  exact observable_to_exponential_budget (C n) Λ rate (left n) (right n) a K
    ((n:ℝ)+2) (hC n) hΛ hn.1 hn.2 ha (by positivity) hlow hbud

/-- Restricting a nonnegative integrable response to any positive-orientation
    time interval cannot increase its total integral. -/
theorem interval_budget_of_global (C : ℝ → ℝ) (Λ s t B : ℝ)
    (hC : ∀ u, 0 ≤ C u) (hst : s ≤ t)
    (hint : Integrable (fun u => thermalWeight Λ u * C u))
    (hglobal : (∫ u : ℝ, thermalWeight Λ u * C u) ≤ B) :
    (∫ u in s..t, thermalWeight Λ u * C u) ≤ B := by
  rw [intervalIntegral.integral_of_le hst]
  apply le_trans (MeasureTheory.setIntegral_le_integral hint ?_) hglobal
  exact Filter.Eventually.of_forall (fun u =>
    mul_nonneg (thermalWeight_pos Λ u).le (hC u))

/-- A uniform inverse-size exponential fit and a global thermal integral budget
    imply the strict collective rate bound. The hypotheses here are ordinary
    real analysis; no Hamiltonian theorem is assumed as an axiom declaration. -/
theorem collective_rate_of_uniform_relative_fit
    (C : ℕ → ℝ → ℝ) (Λ rate a K : ℝ) (pref left right : ℕ → ℝ)
    (hC : ∀ n, Continuous (C n)) (hnonneg : ∀ n u, 0 ≤ C n u)
    (hΛ : 0 ≤ Λ) (ha : 0 < a)
    (hwindow : ∀ᶠ n in atTop, 0 ≤ left n ∧ left n ≤ right n)
    (hlength : Tendsto (fun n => right n-left n) atTop atTop)
    (hscale : ∀ᶠ n : ℕ in atTop, a/((n:ℝ)+2) ≤ pref n)
    (hfit : ∀ ε > 0, ∀ᶠ n in atTop, ∀ u ∈ Icc (left n) (right n),
      |C n u-pref n*Real.exp (rate*u)| ≤ ε*(pref n*Real.exp (rate*u)))
    (hint : ∀ n, Integrable (fun u => thermalWeight Λ u*C n u))
    (hglobal : ∀ᶠ n in atTop,
      (∫ u : ℝ, thermalWeight Λ u*C n u) ≤ K/((n:ℝ)+2)) :
    rate < Λ := by
  apply collective_rate_strict C Λ rate (a/2) K left right hC hΛ
    (by positivity) hwindow hlength
  · filter_upwards [hscale, hfit (1/2) (by norm_num)] with n hpn hfn
    intro u hu
    have hN : 0 < (n:ℝ)+2 := by positivity
    have hp : 0 ≤ pref n := (div_pos ha hN).le.trans hpn
    calc
      ((a/2)/((n:ℝ)+2))*Real.exp (rate*u) =
          ((a/((n:ℝ)+2))/2)*Real.exp (rate*u) := by ring
      _ ≤ (pref n/2)*Real.exp (rate*u) :=
        mul_le_mul_of_nonneg_right
          (div_le_div_of_nonneg_right hpn (by norm_num)) (Real.exp_nonneg _)
      _ ≤ C n u := relative_fit_lower (C n u) (pref n) rate u hp (hfn u hu)
  · filter_upwards [hwindow, hglobal] with n hn hgn
    exact interval_budget_of_global (C n) Λ (left n) (right n)
      (K/((n:ℝ)+2)) (hnonneg n) hn.2 (hint n) hgn

#print axioms thermalWeight_lower
#print axioms fixed_rate_lt_of_diverging_windows
#print axioms finite_window_deficit
#print axioms observable_to_exponential_budget
#print axioms collective_rate_strict
#print axioms interval_budget_of_global
#print axioms collective_rate_of_uniform_relative_fit

end
end PC3084.GrowthWindow
