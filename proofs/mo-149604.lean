import OMAStatements.S_mo_149604
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.Analysis.Convex.SpecificFunctions.Basic
import Mathlib.Data.Nat.Choose.Sum
import Mathlib.Tactic.FunProp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.GCongr
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.LinearCombination
import Mathlib.Analysis.Complex.CauchyIntegral
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Periodic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Sinc
import Mathlib.Analysis.SpecialFunctions.Gaussian.GaussianIntegral
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
import Mathlib.Analysis.SpecialFunctions.Complex.LogBounds
import Mathlib.Analysis.SpecialFunctions.Complex.CircleMap

/-!
# A binomial transform of the regularized lower incomplete gamma function

For positive weights the finite sum has explicit lower and upper bounds
with asymptotic ratio one. Its exponential growth and leading coefficient
follow from a Gaussian limit for an integral on the circle. The exact
finite identity allows arbitrary real weights.
-/

section

open Finset MeasureTheory
open scoped Interval BigOperators

namespace MO149604

noncomputable section

def P : ℕ → ℝ → ℝ
  | 0, _ => 1
  | k + 1, t => (∫ x in 0..t, x^k * Real.exp (-x)) / (k.factorial : ℝ)

def Q (k : ℕ) (t : ℝ) : ℝ := ∑ j ∈ range k, t^j / (j.factorial : ℝ)

theorem Q_succ (k : ℕ) (t : ℝ) : Q (k+1) t = Q k t + t^k / (k.factorial : ℝ) :=
  sum_range_succ _ _

theorem Q_zero_arg (k : ℕ) : Q (k+1) 0 = 1 := by
  induction k with
  | zero => simp [Q]
  | succ k ih => rw [Q_succ, ih]; simp

theorem deriv_Q (k : ℕ) (x : ℝ) : HasDerivAt (Q (k+1)) (Q k x) x := by
  induction k with
  | zero =>
    have hq : Q 1 = fun _ : ℝ => 1 := by funext y; simp [Q]
    rw [hq]
    simpa [Q] using (hasDerivAt_const x (1 : ℝ))
  | succ k ih =>
    have hq : Q (k+1+1) =
        Q (k+1) + fun y => y^(k+1) / ((k+1).factorial : ℝ) := by
      exact funext (Q_succ (k+1))
    rw [hq]
    apply (ih.add ((hasDerivAt_pow (k+1) x).div_const ((k+1).factorial : ℝ))).congr_deriv
    rw [Q_succ k, Nat.factorial_succ]
    push_cast
    field_simp

theorem gamma_integer (k : ℕ) (t : ℝ) :
    P k t = 1 - Real.exp (-t) * Q k t := by
  cases k with
  | zero => simp [P,Q]
  | succ k =>
    let F (x : ℝ) := 1 - Real.exp (-x) * Q (k+1) x
    let g (x : ℝ) := x^k * Real.exp (-x) / (k.factorial : ℝ)
    have deriv (x : ℝ) : HasDerivAt F (g x) x := by
      have h := (hasDerivAt_const x (1 : ℝ)).sub
        ((((hasDerivAt_id x).neg.exp)).mul (deriv_Q k x))
      apply h.congr_deriv
      dsimp [g]
      rw [Q_succ k x]
      ring
    have cont : Continuous g := by dsimp [g]; fun_prop
    have h := intervalIntegral.integral_eq_sub_of_hasDerivAt
      (a := 0) (b := t) (fun x _ => deriv x) (cont.intervalIntegrable ..)
    change (∫ x in 0..t, x^k * Real.exp (-x)) / (k.factorial : ℝ) = _
    rw [← intervalIntegral.integral_div]
    simpa [g,F,Q_zero_arg] using h

def S (n : ℕ) (l t : ℝ) := ∑ k ∈ range (n+1), (n.choose k : ℝ) * l^k * P k t

theorem binomial_total (n : ℕ) (l : ℝ) :
    (∑ k ∈ range (n+1), (n.choose k : ℝ) * l^k) = (1+l)^n := by
  simpa [mul_comm, add_comm] using (add_pow l 1 n).symm

theorem exact_formula (n : ℕ) (l t : ℝ) :
    S n l t = (1+l)^n - Real.exp (-t) *
      ∑ j ∈ range n, (t^j / (j.factorial : ℝ)) *
        ∑ k ∈ range (n+1), if j < k then (n.choose k : ℝ) * l^k else 0 := by
  let b (k : ℕ) := (n.choose k : ℝ) * l^k
  let c (j : ℕ) := t^j / (j.factorial : ℝ)
  have qr (k : ℕ) (hk : k ∈ range (n+1)) :
      Q k t = ∑ j ∈ range n, if j < k then c j else 0 := by
    rw [← Finset.sum_filter]
    have hf : (range n).filter (fun j => j < k) = range k := by
      ext j
      simp only [mem_filter,mem_range]
      simp only [mem_range] at hk
      omega
    rw [hf]; rfl
  have expand : S n l t =
      (∑ k ∈ range (n+1), b k) - Real.exp (-t) *
        (∑ k ∈ range (n+1), ∑ j ∈ range n, if j < k then c j * b k else 0) := by
    rw [S, Finset.mul_sum, ← Finset.sum_sub_distrib]
    apply sum_congr rfl
    intro k hk
    rw [gamma_integer, qr k hk]
    have swap : (∑ j ∈ range n, if j < k then c j * b k else 0) =
        (∑ j ∈ range n, if j < k then c j else 0) * b k := by
      rw [Finset.sum_mul]
      apply sum_congr rfl
      intro j _
      split_ifs <;> simp
    rw [swap]
    dsimp [b]
    ring
  rw [expand, binomial_total, Finset.sum_comm (s := range (n+1))]
  congr 2
  apply sum_congr rfl
  intro j _
  rw [Finset.mul_sum]
  apply sum_congr rfl
  intro k _
  split_ifs <;> simp [b,c]


private theorem exp_chord {t x : ℝ} (ht : 0 < t) (hx : x ∈ Set.Icc 0 t) :
    Real.exp (-x) ≤ 1 + (Real.exp (-t) - 1)/t*x := by
  have h := @convexOn_exp.2 0 (Set.mem_univ _) (-t) (Set.mem_univ _)
    (1-x/t) (x/t) (sub_nonneg.mpr ((div_le_one ht).mpr hx.2))
    (div_nonneg hx.1 ht.le) (by ring)
  simp only [smul_eq_mul,mul_zero,zero_add,Real.exp_zero,mul_one] at h
  have he : x/t * -t = -x := by field_simp
  rw [he] at h
  linarith only [h, show 1-x/t+(x/t)*Real.exp (-t) =
      1+(Real.exp (-t)-1)/t*x by ring]

private theorem term_bounds (k : ℕ) {t : ℝ} (ht : 0 < t) :
    Real.exp (-t) * (t^k / (k.factorial : ℝ)) ≤ P k t ∧
    P k t ≤ Real.exp (-t) * (t^k / (k.factorial : ℝ)) +
      (1 - Real.exp (-t)) * (t^k / ((k+1).factorial : ℝ)) := by
  cases k with
  | zero =>
    simp only [P,pow_zero,Nat.factorial_zero,Nat.cast_one,div_one,mul_one]
    exact ⟨Real.exp_le_one_iff.mpr (by linarith),by linarith⟩
  | succ k =>
    let e := Real.exp (-t)
    let c := (e-1)/t
    have il : (∫ x in 0..t, x^k * e) ≤ (∫ x in 0..t, x^k * Real.exp (-x)) := by
      apply intervalIntegral.integral_mono_on ht.le
        ((by fun_prop : Continuous (fun x : ℝ => x^k*e)).intervalIntegrable ..)
        ((by fun_prop : Continuous (fun x : ℝ => x^k*Real.exp (-x))).intervalIntegrable ..)
      intro x hx
      exact mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr (by linarith [hx.2])) (pow_nonneg hx.1 _)
    have iu : (∫ x in 0..t, x^k * Real.exp (-x)) ≤
        (∫ x in 0..t, x^k + x^(k+1)*c) := by
      apply intervalIntegral.integral_mono_on ht.le
        ((by fun_prop : Continuous (fun x : ℝ => x^k*Real.exp (-x))).intervalIntegrable ..)
        ((by fun_prop : Continuous (fun x : ℝ => x^k+x^(k+1)*c)).intervalIntegrable ..)
      intro x hx
      calc
        _ ≤ x^k * (1+c*x) := mul_le_mul_of_nonneg_left (exp_chord ht hx) (pow_nonneg hx.1 _)
        _ = _ := by rw [pow_succ]; ring
    rw [intervalIntegral.integral_mul_const,integral_pow] at il
    rw [intervalIntegral.integral_add
        (by exact (continuous_id.pow k).intervalIntegrable ..)
        (by exact ((continuous_id.pow (k+1)).mul continuous_const).intervalIntegrable ..),
      intervalIntegral.integral_mul_const,integral_pow,integral_pow] at iu
    simp at il iu
    dsimp [P]
    have hfac : (0 : ℝ) < k.factorial := by positivity
    constructor
    · apply (le_div_iff₀ hfac).mpr
      dsimp [e] at il
      apply le_trans _ il
      apply le_of_eq
      rw [Nat.factorial_succ]
      push_cast
      field_simp
    · apply (div_le_iff₀ hfac).mpr
      apply le_trans iu
      apply le_of_eq
      dsimp [c,e]
      simp only [Nat.factorial_succ,Nat.cast_mul,Nat.cast_add,Nat.cast_one]
      rw [pow_succ t (k+1)]
      field_simp
      ring

def L (n : ℕ) (a : ℝ) := ∑ k ∈ range (n+1), (n.choose k : ℝ) * a^k / (k.factorial : ℝ)
def D (n : ℕ) (a : ℝ) := ∑ k ∈ range (n+1), (n.choose k : ℝ) * a^k / ((k+1).factorial : ℝ)

theorem bounds (n : ℕ) {l t : ℝ} (hl : 0 ≤ l) (ht : 0 < t) :
    Real.exp (-t) * L n (l*t) ≤ S n l t ∧
    S n l t ≤ Real.exp (-t) * L n (l*t) + (1 - Real.exp (-t)) * D n (l*t) := by
  simp only [L,D,S,Finset.mul_sum, ← Finset.sum_add_distrib, mul_pow]
  constructor
  · apply Finset.sum_le_sum
    intro k _
    convert mul_le_mul_of_nonneg_left (term_bounds k ht).1
      (show 0 ≤ (n.choose k : ℝ)*l^k by positivity) using 1 <;> ring
  · apply Finset.sum_le_sum
    intro k _
    convert mul_le_mul_of_nonneg_left (term_bounds k ht).2
      (show 0 ≤ (n.choose k : ℝ)*l^k by positivity) using 1 <;> ring

end

end MO149604

end

section

open Filter Finset
open scoped Topology

namespace MO149604

noncomputable def lagWeight (a : ℝ) (n k : ℕ) : ℝ :=
  (n.choose k : ℝ) * a ^ k / (k.factorial : ℝ)

noncomputable def lagSum (a : ℝ) (n : ℕ) : ℝ :=
  ∑ k ∈ range (n+1), lagWeight a n k

noncomputable def lagCompanion (a : ℝ) (n : ℕ) : ℝ :=
  ∑ k ∈ range (n+1), lagWeight a n k / ((k:ℝ)+1)

@[simp] theorem lagWeight_zero (a : ℝ) (n : ℕ) : lagWeight a n 0 = 1 := by
  simp [lagWeight]

private theorem lagWeight_succ (a : ℝ) (n k : ℕ) :
    lagWeight a (n+1) (k+1) =
      lagWeight a n (k+1) + a * (lagWeight a n k / ((k:ℝ)+1)) := by
  unfold lagWeight
  rw [Nat.choose_succ_succ', Nat.factorial_succ, pow_succ]
  push_cast
  have hk : (k:ℝ)+1 ≠ 0 := by positivity
  have hf : (k.factorial:ℝ) ≠ 0 := by positivity
  field_simp
  ring

theorem lagSum_step (a : ℝ) (n : ℕ) :
    lagSum a (n+1) = lagSum a n + a * lagCompanion a n := by
  unfold lagSum lagCompanion
  rw [Finset.sum_range_succ' _ (n+1)]
  simp_rw [lagWeight_succ]
  rw [Finset.sum_add_distrib, ← Finset.mul_sum]
  have hz : lagWeight a n (n+1) = 0 := by
    simp [lagWeight]
  have hshift : (∑ x ∈ range (n+1), lagWeight a n (x+1)) + 1 =
      ∑ k ∈ range (n+1), lagWeight a n k := by
    calc
      _ = ∑ k ∈ range ((n+1)+1), lagWeight a n k := by
        rw [Finset.sum_range_succ' _ (n+1), lagWeight_zero]
      _ = _ := by rw [Finset.sum_range_succ, hz, add_zero]
  rw [lagWeight_zero]
  linarith

theorem lagSum_pos {a : ℝ} (ha : 0 ≤ a) (n : ℕ) : 0 < lagSum a n := by
  unfold lagSum
  apply Finset.sum_pos'
  · intro k hk
    unfold lagWeight
    positivity
  · exact ⟨0, by simp, by simp⟩

/-- Sufficient consequence of any sharp main term with consecutive-term ratio one. -/
theorem lagCompanion_div_tendsto_zero_of_ratio {a : ℝ} (ha : 0 < a)
    (h : Tendsto (fun n ↦ lagSum a (n+1) / lagSum a n) atTop (𝓝 1)) :
    Tendsto (fun n ↦ lagCompanion a n / lagSum a n) atTop (𝓝 0) := by
  have hlim : Tendsto (fun n ↦ ((lagSum a (n+1) / lagSum a n) - 1)/a)
      atTop (𝓝 ((1-1)/a)) :=
    (h.sub tendsto_const_nhds).div_const a
  convert hlim using 1
  · funext n
    rw [lagSum_step]
    have hn := (lagSum_pos ha.le n).ne'
    field_simp
    ring
  · simp

private theorem range_shift {f : ℕ → ℝ} {n : ℕ} (h0 : f 0 = 0)
    (hn : f (n+1) = 0) :
    (∑ k ∈ range (n+1), f (k+1)) = ∑ k ∈ range (n+1), f k := by
  have h := Finset.sum_range_succ' f (n+1)
  rw [Finset.sum_range_succ, hn, h0, add_zero, add_zero] at h
  exact h.symm

private theorem lagWeight_balance (a : ℝ) (n k : ℕ) :
    ((k:ℝ)+1)^2 * lagWeight a n (k+1) =
      a * ((n:ℝ)-k) * lagWeight a n k := by
  have hnat := Nat.add_one_mul_choose_eq n k
  rw [Nat.choose_succ_succ'] at hnat
  have hr : ((n:ℝ)+1) * n.choose k =
      ((n.choose k:ℝ) + n.choose (k+1)) * ((k:ℝ)+1) := by
    exact_mod_cast hnat
  have hc : ((k:ℝ)+1) * n.choose (k+1) =
      ((n:ℝ)-k) * n.choose k := by linarith
  unfold lagWeight
  rw [Nat.factorial_succ, pow_succ]
  push_cast
  have hk : (k:ℝ)+1 ≠ 0 := by positivity
  have hf : (k.factorial:ℝ) ≠ 0 := by positivity
  field_simp
  linear_combination a * a^k * hc

private theorem lagWeight_nonneg {a : ℝ} (ha : 0 ≤ a) (n k : ℕ) :
    0 ≤ lagWeight a n k := by unfold lagWeight; positivity

private noncomputable def m1 (a : ℝ) (n : ℕ) :=
  ∑ k ∈ range (n+1), (k:ℝ) * lagWeight a n k
private noncomputable def m2 (a : ℝ) (n : ℕ) :=
  ∑ k ∈ range (n+1), (k:ℝ)^2 * lagWeight a n k

private theorem companion_moment (a : ℝ) (n : ℕ) :
    a * ((n:ℝ)+1) * lagCompanion a n = a * lagSum a n + m1 a n := by
  have hz : lagWeight a n (n+1) = 0 := by
    simp [lagWeight]
  have hs := range_shift (f := fun k ↦ (k:ℝ) * lagWeight a n k) (n := n)
    (by simp) (by simp [hz])
  unfold lagCompanion lagSum m1
  rw [← hs, Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro k hk
  push_cast
  have h := lagWeight_balance a n k
  have hk' : (k:ℝ)+1 ≠ 0 := by positivity
  field_simp
  linarith

private theorem second_moment_le {a : ℝ} (ha : 0 ≤ a) (n : ℕ) :
    m2 a n ≤ (a * n) * lagSum a n := by
  have hz : lagWeight a n (n+1) = 0 := by
    simp [lagWeight]
  have hs := range_shift (f := fun k ↦ (k:ℝ)^2 * lagWeight a n k) (n := n)
    (by simp) (by simp [hz])
  unfold m2 lagSum
  rw [← hs, Finset.mul_sum]
  apply Finset.sum_le_sum
  intro k hk
  push_cast
  rw [lagWeight_balance]
  exact mul_le_mul_of_nonneg_right
    (mul_le_mul_of_nonneg_left (sub_le_self _ (Nat.cast_nonneg _)) ha)
    (lagWeight_nonneg ha _ _)

private theorem m1_le {a t : ℝ} (ha : 0 ≤ a) (n : ℕ) :
    t * m1 a n ≤ m2 a n + t^2 * lagSum a n := by
  unfold m1 m2 lagSum
  rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
  apply Finset.sum_le_sum
  intro k hk
  have h : t * (k:ℝ) ≤ (k:ℝ)^2 + t^2 := by nlinarith [sq_nonneg ((k:ℝ)-t)]
  have h' := mul_le_mul_of_nonneg_right h (lagWeight_nonneg ha n k)
  linarith

theorem lagCompanion_div_tendsto_zero {a : ℝ} (ha : 0 < a) :
    Tendsto (fun n ↦ lagCompanion a n / lagSum a n) atTop (𝓝 0) := by
  have hN : Tendsto (fun n : ℕ ↦ (n:ℝ)+1) atTop atTop :=
    tendsto_atTop_add_const_right _ 1 tendsto_natCast_atTop_atTop
  have hT := Real.tendsto_sqrt_atTop.comp hN
  have bound (n : ℕ) :
      lagCompanion a n / lagSum a n ≤ ((2*a+1)/a) / Real.sqrt ((n:ℝ)+1) := by
    let t := Real.sqrt ((n:ℝ)+1)
    have ht : 0 < t := Real.sqrt_pos.2 (by positivity)
    have ht2 : t^2 = (n:ℝ)+1 := Real.sq_sqrt (by positivity)
    have ht1 : 1 ≤ t := by nlinarith [Nat.cast_nonneg (α:=ℝ) n]
    have hL := lagSum_pos ha.le n
    have h := m1_le (t := t) ha.le n
    have hq := second_moment_le ha.le n
    have hm := companion_moment a n
    have hc : t * m1 a n ≤ (a+1)*t^2*lagSum a n := by
      rw [ht2] at h ⊢
      nlinarith [mul_nonneg ha.le hL.le]
    have hM : m1 a n ≤ (a+1)*t*lagSum a n := by
      apply (mul_le_mul_iff_right₀ ht).mp
      nlinarith only [hc]
    change lagCompanion a n / lagSum a n ≤ ((2*a+1)/a)/t
    rw [div_le_div_iff₀ hL ht, div_mul_eq_mul_div, le_div_iff₀ ha]
    have hag : a * lagSum a n ≤ a * t * lagSum a n := by
      nlinarith [mul_nonneg (sub_nonneg.mpr ht1) (mul_nonneg ha.le hL.le)]
    rw [← ht2] at hm
    have huu : a * t^2 * lagCompanion a n ≤ (2*a+1)*t*lagSum a n := by
      linarith only [hm,hM,hag]
    apply (mul_le_mul_iff_right₀ ht).mp
    nlinarith only [huu]
  refine squeeze_zero (fun n ↦ div_nonneg ?_ (lagSum_pos ha.le n).le) bound ?_
  · unfold lagCompanion
    exact Finset.sum_nonneg fun k hk ↦ div_nonneg (lagWeight_nonneg ha.le _ _) (by positivity)
  · exact hT.const_div_atTop _

end MO149604

end

section

open Complex Finset MeasureTheory
open scoped Topology

namespace MO149604

noncomputable def laguerreSum (a : ℝ) (n : ℕ) : ℝ :=
  ∑ k ∈ range (n+1), (n.choose k : ℝ) * a^k / (k.factorial : ℝ)

noncomputable abbrev cis (θ : ℝ) : ℂ := circleMap 0 1 θ

private theorem cis_ne (θ : ℝ) : cis θ ≠ 0 := by
  simp [cis, circleMap, Complex.exp_ne_zero]

open scoped ComplexConjugate in
theorem cis_add_inv (θ : ℝ) : cis θ + (cis θ)⁻¹ = (2 : ℂ) * (Real.cos θ : ℂ) := by
  have hconj : (cis θ)⁻¹ = conj (cis θ) := by
    simp [cis, circleMap_zero_inv, conj_circleMap_zero]
  rw [hconj, Complex.add_conj, circleMap_zero_re]
  simp

private theorem coeff_exp (t : ℂ) (k : ℕ) :
    (∫ θ in -Real.pi..Real.pi, (cis θ)⁻¹^k * Complex.exp (t * cis θ)) =
    (2*Real.pi : ℂ)*t^k/(k.factorial : ℂ) := by
  have hd : Differentiable ℂ (fun z : ℂ ↦ Complex.exp (t * z)) := by fun_prop
  have hh := DiffContOnCl.circleIntegral_one_div_sub_center_pow_smul (c := (0 : ℂ))
     (R := (1 : ℝ)) zero_lt_one k (hd.diffContOnCl)
  rw [iteratedDeriv_cexp_const_mul] at hh
  simp only [sub_zero, mul_zero, Complex.exp_zero, mul_one, smul_eq_mul] at hh
  rw [circleIntegral] at hh
  simp only [smul_eq_mul] at hh
  have hp := ((periodic_circleMap 0 1).comp (fun z : ℂ ↦ z⁻¹^k * Complex.exp (t*z))).intervalIntegral_add_eq (-Real.pi) 0
  have hlim : -Real.pi + 2*Real.pi = Real.pi := by ring
  simp only [hlim, zero_add, Function.comp_apply] at hp
  change (∫ θ in -Real.pi..Real.pi, (cis θ)⁻¹^k * Complex.exp (t * cis θ)) =
      (∫ θ in 0..2*Real.pi, (cis θ)⁻¹^k * Complex.exp (t * cis θ)) at hp
  rw [hp]
  apply mul_left_cancel₀ Complex.I_ne_zero
  rw [← intervalIntegral.integral_const_mul]
  calc
    _ = (∫ θ in 0..2*Real.pi, deriv (circleMap 0 1) θ *
       (1/(cis θ)^(k+1)*Complex.exp (t*cis θ))) := by
      apply intervalIntegral.integral_congr
      intro θ _
      dsimp only
      rw [deriv_circleMap]
      change I * ((cis θ)⁻¹ ^ k * Complex.exp (t * cis θ)) =
          cis θ * I * (1 / cis θ ^ (k + 1) * Complex.exp (t * cis θ))
      rw [inv_pow, pow_succ]
      field_simp [cis_ne]
    _ = _ := by
      rw [hh]
      ring

theorem laguerreSum_contour (n : ℕ) (s t : ℝ) :
    (∫ θ in -Real.pi..Real.pi,
      (1+(s:ℂ)*(cis θ)⁻¹)^n * Complex.exp ((t:ℂ)*cis θ)) =
        (2*Real.pi : ℂ)*laguerreSum (s*t) n := by
  let f (k : ℕ) (θ : ℝ) := ((n.choose k : ℂ)*(s:ℂ)^k) *
        ((cis θ)⁻¹^k*Complex.exp ((t:ℂ)*cis θ))
  have h (θ : ℝ) :
      (1+(s:ℂ)*(cis θ)⁻¹)^n * Complex.exp ((t:ℂ)*cis θ) =
        ∑ k ∈ range (n+1), f k θ := by
    rw [add_comm 1, add_pow, Finset.sum_mul]
    apply Finset.sum_congr rfl
    intro i _
    simp [f, mul_pow]
    ring
  simp_rw [h]
  rw [intervalIntegral.integral_finsetSum]
  · unfold laguerreSum
    push_cast
    rw [Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro k _
    dsimp only [f]
    rw [intervalIntegral.integral_const_mul,coeff_exp]
    ring
  · intro k _
    apply Continuous.intervalIntegrable
    have hcis : Continuous cis := continuous_circleMap 0 1
    unfold f
    fun_prop (disch := exact cis_ne)

end MO149604

end

section

open MeasureTheory Set Filter
open scoped Topology

namespace MO149604

/-- The Gaussian-scaled integral kernel on the principal period of the circle. -/
noncomputable def saddleKernel (r : ℝ) : ℝ → ℝ :=
  (Ioc (-(Real.pi * r)) (Real.pi * r)).indicator
    (fun x ↦ Real.exp (-(2 * r ^ 2) * (1 - Real.cos (x/r))))

private theorem kernel_exponent (r x : ℝ) (hr : 0 < r) :
    -(2 * r ^ 2) * (1 - Real.cos (x/r)) =
      -(x * Real.sinc (x / (2 * r))) ^ 2 := by
  by_cases hx : x = 0
  · simp [hx]
  have h0 : x / (2*r) ≠ 0 := div_ne_zero hx (by positivity)
  rw [Real.sinc_of_ne_zero h0]
  have hs := Real.sin_sq_eq_half_sub (x / (2*r))
  have h : 2 * (x / (2*r)) = x/r := by field_simp
  rw [h] at hs
  have he : x * (Real.sin (x / (2*r)) / (x/(2*r))) =
      2*r * Real.sin (x/(2*r)) := by field_simp
  rw [he, mul_pow, hs]
  ring

private theorem kernel_pointwise {r : ℕ → ℝ} (hr : ∀ n, 0 < r n)
    (hrTop : Tendsto r atTop atTop) (x : ℝ) :
    Tendsto (fun n ↦ saddleKernel (r n) x) atTop (𝓝 (Real.exp (-x^2))) := by
  have hsmall : Tendsto (fun n ↦ x / (2*r n)) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop (hrTop.const_mul_atTop (by norm_num : (0:ℝ)<2))
  have hsinc : Tendsto (fun n ↦ Real.sinc (x / (2*r n))) atTop (𝓝 1) := by
    simpa [Function.comp_def] using Real.continuous_sinc.continuousAt.tendsto.comp hsmall
  have hexp : Tendsto (fun n ↦ Real.exp (-(x * Real.sinc (x / (2*r n))) ^ 2))
      atTop (𝓝 (Real.exp (-x^2))) := by
    simpa [Function.comp_def] using Real.continuous_exp.continuousAt.tendsto.comp
      (((hsinc.const_mul x).pow 2).neg)
  apply hexp.congr'
  filter_upwards [(hrTop.const_mul_atTop Real.pi_pos).eventually_gt_atTop |x|] with n hn
  have hin : x ∈ Ioc (-(Real.pi * r n)) (Real.pi * r n) := by
    exact ⟨by linarith [neg_abs_le x], (le_abs_self x).trans hn.le⟩
  simp only [saddleKernel, indicator_of_mem hin, kernel_exponent _ _ (hr n)]

private theorem kernel_bound (r x : ℝ) (hr : 0 < r) :
    ‖saddleKernel r x‖ ≤ Real.exp (-(4 / Real.pi^2)*x^2) := by
  by_cases hx : x ∈ Ioc (-(Real.pi*r)) (Real.pi*r)
  · rw [saddleKernel, indicator_of_mem hx, Real.norm_eq_abs, abs_of_pos (Real.exp_pos _),
        Real.exp_le_exp]
    have hx' : |x/r| ≤ Real.pi := by
      rw [abs_div, abs_of_pos hr, div_le_iff₀ hr, abs_le]
      exact ⟨le_of_lt hx.1, hx.2⟩
    have hc := Real.cos_le_one_sub_mul_cos_sq hx'
    have H := mul_le_mul_of_nonneg_left hc (by positivity : 0 ≤ 2*r^2)
    have hrew : (2*r^2)*(1-2/Real.pi^2*(x/r)^2) =
          2*r^2 - (4/Real.pi^2)*x^2 := by field_simp <;> ring
    rw [hrew] at H
    linarith
  · simp [saddleKernel, indicator_of_notMem hx, (Real.exp_pos _).le]

/-- A bounded continuous factor is evaluated at the Gaussian saddle. -/
theorem saddle_weighted_limit {r : ℕ → ℝ} (hr : ∀ n, 0 < r n)
    (hrTop : Tendsto r atTop atTop) (w : ℕ → ℝ → ℂ) (W : ℂ) (M : ℝ)
    (hw : ∀ n, Continuous (w n))
    (hbd : ∀ n θ, ‖w n θ‖ ≤ M)
    (hpt : ∀ x : ℝ, Tendsto (fun n ↦ w n (x / r n)) atTop (𝓝 W)) :
    Tendsto (fun n ↦ (r n) • ∫ θ in -Real.pi..Real.pi,
      (Real.exp (-(2*(r n)^2)*(1-Real.cos θ)) : ℂ) * w n θ)
      atTop (𝓝 ((Real.sqrt Real.pi : ℂ) * W)) := by
  let F (n : ℕ) (x : ℝ) : ℂ := (saddleKernel (r n) x : ℂ) * w n (x/r n)
  have hM (n : ℕ) : AEStronglyMeasurable (F n) volume := by
    have hk : AEStronglyMeasurable (saddleKernel (r n)) volume := by
      apply AEStronglyMeasurable.indicator _ measurableSet_Ioc
      apply Continuous.aestronglyMeasurable
      fun_prop
    exact (Complex.continuous_ofReal.comp_aestronglyMeasurable hk).mul
      ((hw n).comp (continuous_id.div_const (r n))).aestronglyMeasurable
  have hd (n : ℕ) (x : ℝ) :
      ‖F n x‖ ≤ Real.exp (-(4/Real.pi^2)*x^2) * M := by
    simp only [F,norm_mul,Complex.norm_real]
    exact mul_le_mul (kernel_bound (r n) x (hr n)) (hbd n _) (norm_nonneg _) (Real.exp_pos _).le
  have hp (x : ℝ) : Tendsto (fun n ↦ F n x) atTop (𝓝 ((Real.exp (-x^2) : ℂ)*W)) :=
    (Complex.continuous_ofReal.continuousAt.tendsto.comp (kernel_pointwise hr hrTop x)).mul (hpt x)
  have hdom := tendsto_integral_of_dominated_convergence (μ := volume)
      (fun x : ℝ ↦ Real.exp (-(4/Real.pi^2)*x^2) * M) hM
      ((integrable_exp_neg_mul_sq (by positivity)).mul_const M)
      (fun n ↦ ae_of_all _ (hd n)) (ae_of_all _ hp)
  have hgauss : (∫ x : ℝ, Real.exp (-x^2)) = Real.sqrt Real.pi := by
    simpa using integral_gaussian (1:ℝ)
  rw [integral_mul_const, integral_complex_ofReal, hgauss] at hdom
  apply hdom.congr
  intro n
  have hI : -(Real.pi * r n) ≤ Real.pi * r n := by nlinarith [mul_pos Real.pi_pos (hr n)]
  have hF : F n = (Ioc (-(Real.pi * r n)) (Real.pi * r n)).indicator
      (fun x ↦ (Real.exp (-(2*(r n)^2)*(1-Real.cos (x / r n))) : ℂ) * w n (x/r n)) := by
    funext x
    by_cases hx : x ∈ Ioc (-(Real.pi * r n)) (Real.pi * r n) <;> simp [F, saddleKernel, hx]
  rw [hF, integral_indicator measurableSet_Ioc, ← intervalIntegral.integral_of_le hI]
  have hf := intervalIntegral.integral_comp_div
      (a := -(Real.pi * r n)) (b := Real.pi * r n)
      (fun θ : ℝ ↦ (Real.exp (-(2*(r n)^2)*(1-Real.cos θ)) : ℂ) * w n θ) (hr n).ne'
  simpa [neg_div, (hr n).ne'] using hf

end MO149604

end

section

open Filter Complex
open scoped Topology

namespace MO149604

noncomputable def centeredPow (n : ℕ) (z : ℂ) : ℂ :=
  (1+z)^n * Complex.exp (-((n:ℂ)*z))

private theorem norm_one_add_le (z : ℂ) : ‖1+z‖ ≤ Real.exp (z.re+‖z‖^2/2) := by
  have h : ‖1+z‖^2 = 1+2*z.re+‖z‖^2 := by
    rw [Complex.sq_norm (1+z), Complex.normSq_add, ← Complex.normSq_eq_norm_sq z]
    simp
    ring
  have e : Real.exp (z.re+‖z‖^2/2)^2 = Real.exp (2*z.re+‖z‖^2) := by
    rw [sq, ← Real.exp_add]
    congr 1
    ring
  nlinarith [Real.add_one_le_exp (2*z.re+‖z‖^2), Real.exp_pos (z.re+‖z‖^2/2),
    norm_nonneg (1+z)]

theorem centeredPow_norm_le (n : ℕ) (z : ℂ) :
    ‖centeredPow n z‖ ≤ Real.exp ((n:ℝ)*‖z‖^2/2) := by
  rw [centeredPow, norm_mul, norm_pow, Complex.norm_exp]
  have h : (-(↑n*z)).re = -(n:ℝ)*z.re := by simp [Complex.mul_re]
  rw [h]
  calc
    _ ≤ Real.exp (z.re+‖z‖^2/2)^n * Real.exp (-(n:ℝ)*z.re) := by
      gcongr
      exact norm_one_add_le z
    _ = _ := by
      rw [← Real.exp_nat_mul, ← Real.exp_add]
      congr 1
      ring

private theorem log_error (z : ℂ) (hz : ‖z‖ < 1/2) :
    ‖Complex.log (1+z) - (z-z^2/2)‖ ≤ ‖z‖^3 := by
  have h := Complex.norm_log_sub_logTaylor_le 2 (by linarith : ‖z‖ < 1)
  have id : Complex.logTaylor 3 z = z-z^2/2 := by
    norm_num [Complex.logTaylor, Finset.sum_range_succ]
    ring
  rw [id] at h
  norm_num at h
  refine h.trans ?_
  have hpos : 0 < 1-‖z‖ := by linarith
  have b : (1-‖z‖)⁻¹ ≤ 2 := by rw [inv_le_comm₀ hpos (by norm_num)]; linarith
  nlinarith [mul_le_mul_of_nonneg_left b (pow_nonneg (norm_nonneg z) 3), pow_nonneg (norm_nonneg z) 3]

theorem centeredPow_limit {m : ℕ → ℕ} {z : ℕ → ℂ} {a : ℝ} {A : ℂ}
    (h₀ : Tendsto z atTop (𝓝 0))
    (ha : ∀ n, (m n:ℝ)*‖z n‖^2 = a)
    (h₂ : Tendsto (fun n ↦ (m n : ℂ)*(z n)^2) atTop (𝓝 A)) :
    Tendsto (fun n ↦ centeredPow (m n) (z n)) atTop (𝓝 (Complex.exp (-A/2))) := by
  let E (n : ℕ) := Complex.log (1+z n) - (z n-(z n)^2/2)
  have hnorm : Tendsto (fun n ↦ ‖z n‖) atTop (𝓝 0) := by simpa using h₀.norm
  have hsmall := hnorm.eventually_lt_const (by norm_num : (0:ℝ) < 1/2)
  have hE : Tendsto (fun n ↦ (m n:ℂ)*E n) atTop (𝓝 0) := by
    apply squeeze_zero_norm' (a := fun n ↦ a*‖z n‖)
    · filter_upwards [hsmall] with n hn
      rw [norm_mul, Complex.norm_natCast, ← ha n]
      calc
        _ ≤ (m n:ℝ)*‖z n‖^3 := mul_le_mul_of_nonneg_left (log_error _ hn) (by positivity)
        _ = _ := by ring
    · simpa using hnorm.const_mul a
  have hlim := hE.sub (h₂.div_const 2)
  have hl : Tendsto (fun n ↦ (m n:ℂ)*(Complex.log (1+z n) - z n))
      atTop (𝓝 (-A/2)) := by
    convert hlim using 2
    · dsimp [E]
      ring
    · ring
  apply (Complex.continuous_exp.continuousAt.tendsto.comp hl).congr'
  filter_upwards [hsmall] with n hn
  have h1 : 1+z n ≠ 0 := by
    intro hh
    have he : z n = -1 := by linear_combination hh
    simp [he] at hn
    linarith
  rw [Function.comp_apply, mul_sub, Complex.exp_sub, Complex.exp_nat_mul,
    Complex.exp_log h1, centeredPow, Complex.exp_neg, div_eq_mul_inv]

/-- For the circle of radius one, supply precisely the hypotheses of the
quadratic log expansion at every fixed point in the rescaled Fourier integral. -/
theorem centeredPow_circle_limit {m : ℕ → ℕ} {s r : ℕ → ℝ} {a : ℝ}
    (hs : Tendsto s atTop (𝓝 0)) (hr : Tendsto r atTop atTop)
    (ha : ∀ n, (m n : ℝ)*(s n)^2 = a) (x : ℝ) :
    Tendsto (fun n ↦ centeredPow (m n) ((s n : ℂ)*(circleMap 0 1 (x/r n))⁻¹))
      atTop (𝓝 (Complex.exp (-(a:ℂ)/2))) := by
  let u (n : ℕ) := (circleMap 0 1 (x/r n))⁻¹
  have hu : Tendsto u atTop (𝓝 1) := by
    have hq : Tendsto (fun n ↦ x/r n) atTop (𝓝 0) := tendsto_const_nhds.div_atTop hr
    have hc : Continuous (circleMap (0:ℂ) 1) := by unfold circleMap; fun_prop
    have H := hc.continuousAt.tendsto.comp hq
    simpa [u, circleMap] using H.inv₀ (by simp [circleMap])
  have hsC := Complex.continuous_ofReal.continuousAt.tendsto.comp hs
  apply centeredPow_limit
  · simpa [u] using hsC.mul hu
  · intro n
    simpa [norm_mul,norm_inv,norm_circleMap_zero, sq_abs] using ha n
  · have h := (hu.pow 2).const_mul (a:ℂ)
    apply (show Tendsto (fun n ↦ (a:ℂ)*(u n)^2) atTop (𝓝 (a:ℂ)) by simpa using h).congr
    intro n
    have hc : (m n : ℂ)*(s n : ℂ)^2 = (a:ℂ) := by exact_mod_cast ha n
    rw [← hc,mul_pow]
    ring

end MO149604

end

section

open Filter MeasureTheory
open scoped Topology
namespace MO149604

private theorem circle_pair (θ : ℝ) :
    circleMap 0 1 θ + (circleMap 0 1 θ)⁻¹ = 2*(Real.cos θ : ℂ) := by
  rw [Complex.ofReal_cos, Complex.cos]
  simp only [circleMap_zero, Complex.ofReal_one, one_mul, neg_mul, Complex.exp_neg]
  ring

private theorem kernel_identity (n : ℕ) (s t : ℝ) (hm : (n:ℝ)*s = t) (θ : ℝ) :
    (Real.exp (-(2*t)*(1-Real.cos θ)) : ℂ) *
      centeredPow n ((s:ℂ)*(circleMap 0 1 θ)⁻¹) =
    (Real.exp (-(2*t)) : ℂ) *
       ((1+(s:ℂ)*(circleMap 0 1 θ)⁻¹)^n * Complex.exp ((t:ℂ)*circleMap 0 1 θ)) := by
  have hmc : (n:ℂ)*(s:ℂ) = t := by exact_mod_cast hm
  unfold centeredPow
  simp only [Complex.ofReal_exp,Complex.ofReal_neg,Complex.ofReal_mul,Complex.ofReal_ofNat,
    Complex.ofReal_sub,Complex.ofReal_one]
  rw [mul_left_comm, ← Complex.exp_add, mul_left_comm (Complex.exp _), ← Complex.exp_add]
  congr 2
  rw [← mul_assoc, hmc]
  linear_combination (t:ℂ) * (circle_pair θ).symm

noncomputable def rootParam (a : ℝ) (n : ℕ) := Real.sqrt ((n:ℝ)*a)
noncomputable def fourthParam (a : ℝ) (n : ℕ) := Real.sqrt (rootParam a n)

/-- The finite binomial polynomial has its full Perron normalization. -/
theorem laguerre_asymptotic {a : ℝ} (ha : 0 < a) :
    Tendsto (fun n ↦ (2*Real.pi)*fourthParam a n*Real.exp (-(2*rootParam a n))*
      laguerreSum a n) atTop (𝓝 (Real.sqrt Real.pi*Real.exp (-a/2))) := by
  apply (tendsto_add_atTop_iff_nat 1).mp
  let m (n : ℕ) := n+1
  let t (n : ℕ) := rootParam a (m n)
  let r (n : ℕ) := Real.sqrt (t n)
  let s (n : ℕ) := a/t n
  have hm (n : ℕ) : 0 < (m n : ℝ) := by dsimp [m]; positivity
  have ht (n : ℕ) : 0 < t n := Real.sqrt_pos.mpr (mul_pos (hm n) ha)
  have hr (n : ℕ) : 0 < r n := Real.sqrt_pos.mpr (ht n)
  have htsq (n : ℕ) : (t n)^2 = (m n : ℝ)*a := Real.sq_sqrt (mul_pos (hm n) ha).le
  have hrsq (n : ℕ) : (r n)^2 = t n := Real.sq_sqrt (ht n).le
  have Hm : Tendsto (fun n ↦ (m n : ℝ)) atTop atTop :=
    tendsto_natCast_atTop_atTop.comp (tendsto_add_atTop_nat 1)
  have Ht : Tendsto t atTop atTop := Real.tendsto_sqrt_atTop.comp (Hm.atTop_mul_const ha)
  have Hr : Tendsto r atTop atTop := Real.tendsto_sqrt_atTop.comp Ht
  have Hs : Tendsto s atTop (𝓝 0) := tendsto_const_nhds.div_atTop Ht
  have mst (n : ℕ) : (m n : ℝ)*s n = t n := by
    change (m n : ℝ)*(a/t n) = t n
    rw [← mul_div_assoc, div_eq_iff (ht n).ne', ← htsq n, sq]
  have st (n : ℕ) : s n*t n = a := div_mul_cancel₀ _ (ht n).ne'
  have ms2 (n : ℕ) : (m n : ℝ)*(s n)^2 = a := by
    rw [sq, ← mul_assoc, mst, mul_comm, st]
  let w (n : ℕ) (θ : ℝ) := centeredPow (m n) ((s n : ℂ)*(circleMap 0 1 θ)⁻¹)
  have hw (n : ℕ) : Continuous (w n) := by
    have hc := continuous_circleMap (0:ℂ) 1
    have he (θ : ℝ) : circleMap 0 1 θ ≠ 0 := by simp [circleMap, Complex.exp_ne_zero]
    dsimp [w,centeredPow]
    fun_prop (disch := exact he _)
  have hb (n : ℕ) (θ : ℝ) : ‖w n θ‖ ≤ Real.exp (a/2) := by
    have h := centeredPow_norm_le (m n) ((s n : ℂ)*(circleMap 0 1 θ)⁻¹)
    simpa [w,norm_mul,norm_inv,norm_circleMap_zero,sq_abs,ms2] using h
  have hpt := centeredPow_circle_limit Hs Hr ms2
  have H := saddle_weighted_limit hr Hr w (Complex.exp (-(a:ℂ)/2)) (Real.exp (a/2)) hw hb hpt
  have id (n : ℕ) :
      (r n) • (∫ θ in -Real.pi..Real.pi,
        (Real.exp (-(2*(r n)^2)*(1-Real.cos θ)) : ℂ)*w n θ) =
      (((2*Real.pi)*r n*Real.exp (-(2*t n))*laguerreSum a (m n) : ℝ) : ℂ) := by
    simp only [w, hrsq, kernel_identity (m n) _ _ (mst n), intervalIntegral.integral_const_mul,
      laguerreSum_contour, st, Complex.real_smul, Complex.ofReal_mul, Complex.ofReal_ofNat]
    ring
  simp_rw [id] at H
  have hh : Complex.exp (-(a:ℂ)/2) = (Real.exp (-a/2) : ℂ) := by
    rw [Complex.ofReal_exp]
    congr 1
    push_cast
    ring
  rw [hh, ← Complex.ofReal_mul] at H
  have HR := Complex.continuous_re.continuousAt.tendsto.comp H
  simpa only [Function.comp_def, Complex.ofReal_re, fourthParam, r, t, m] using HR

end MO149604

end

section

open Filter Finset
open scoped Topology
namespace MO149604

private theorem companion_eq (n : ℕ) (a : ℝ) : D n a = lagCompanion a n := by
  apply sum_congr rfl
  intro k _
  dsimp [lagWeight]
  rw [Nat.factorial_succ]
  push_cast
  field_simp

private theorem S_div_L_tendsto {l t : ℝ} (hl : 0 < l) (ht : 0 < t) :
    Tendsto (fun n ↦ S n l t / L n (l*t)) atTop (𝓝 (Real.exp (-t))) := by
  let a := l*t
  have ha : 0 < a := mul_pos hl ht
  have low (n : ℕ) : Real.exp (-t) ≤ S n l t / L n a := by
    have hp : 0 < L n a := lagSum_pos ha.le n
    exact (le_div_iff₀ hp).mpr (bounds n hl.le ht).1
  have upp (n : ℕ) : S n l t / L n a ≤ Real.exp (-t) +
      (1-Real.exp (-t))*(lagCompanion a n / lagSum a n) := by
    have hp : 0 < L n a := lagSum_pos ha.le n
    apply (div_le_iff₀ hp).mpr
    have h := (bounds n hl.le ht).2
    change S n l t ≤ Real.exp (-t)*L n a+(1-Real.exp (-t))*D n a at h
    rw [companion_eq] at h
    calc
      S n l t ≤ Real.exp (-t)*L n a + (1-Real.exp (-t))*lagCompanion a n := h
      _ = _ := by
        change _ = (Real.exp (-t)+(1-Real.exp (-t))*(lagCompanion a n / L n a))*L n a
        field_simp [hp.ne']
  have htop := ((lagCompanion_div_tendsto_zero ha).const_mul (1-Real.exp (-t))).const_add
    (Real.exp (-t))
  exact tendsto_of_tendsto_of_tendsto_of_le_of_le tendsto_const_nhds
    (by simpa using htop) low upp

/-- Normalization equivalent to the asymptotic in the paper; the positive
fourth root and elementary exponential are defined even at index zero. -/
theorem full_asymptotic {l t : ℝ} (hl : 0 < l) (ht : 0 < t) :
    Tendsto (fun n ↦ (2*Real.pi)*fourthParam (l*t) n*Real.exp (-(2*rootParam (l*t) n))*
       S n l t) atTop (𝓝 (Real.sqrt Real.pi*Real.exp (-t-l*t/2))) := by
  have ha := mul_pos hl ht
  have H := (laguerre_asymptotic ha).mul (S_div_L_tendsto hl ht)
  have hconst : Real.sqrt Real.pi * Real.exp (-(l*t)/2) * Real.exp (-t) =
      Real.sqrt Real.pi * Real.exp (-t-l*t/2) := by
    rw [mul_assoc, ← Real.exp_add]
    congr 2
    ring
  rw [hconst] at H
  apply H.congr
  intro n
  change _ * L n (l*t) * (S n l t / L n (l*t)) = _
  have hp : 0 < L n (l*t) := lagSum_pos ha.le n
  field_simp


/-- Finite evaluation, two-sided finite bounds, and the sharp large-index limit. -/
theorem complete_solution :
    (∀ (n : ℕ) (l t : ℝ),
      S n l t = (1+l)^n - Real.exp (-t) *
        ∑ j ∈ range n, (t^j / (j.factorial : ℝ)) *
          ∑ k ∈ range (n+1), if j < k then (n.choose k : ℝ) * l^k else 0) ∧
    (∀ (n : ℕ) (l t : ℝ), 0 ≤ l → 0 < t →
      Real.exp (-t) * L n (l*t) ≤ S n l t ∧
      S n l t ≤ Real.exp (-t) * L n (l*t) + (1 - Real.exp (-t)) * D n (l*t)) ∧
    (∀ (l t : ℝ), 0 < l → 0 < t →
      Tendsto (fun n : ℕ ↦ (2*Real.pi)*Real.sqrt (Real.sqrt ((n:ℝ)*(l*t)))*
        Real.exp (-(2*Real.sqrt ((n:ℝ)*(l*t)))) * S n l t)
        atTop (𝓝 (Real.sqrt Real.pi * Real.exp (-t-l*t/2)))) := by
  exact ⟨exact_formula, fun n _ _ hl ht ↦ bounds n hl ht,
    fun _ _ hl ht ↦ full_asymptotic hl ht⟩

end MO149604

end

theorem OMA.solution : type_of% @OMA.S_mo_149604.main := by
  exact MO149604.complete_solution
