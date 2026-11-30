import Mathlib.Analysis.Complex.Polynomial.Basic
import Mathlib.RingTheory.Polynomial.GaussLemma
import Mathlib.Tactic
namespace MO40465
open Polynomial

private lemma norm_prod_bounds (s : Multiset ℂ) (h : ∀ z ∈ s, ‖z‖ < 1) :
    ‖s.prod‖ ≤ 1 ∧ (s ≠ 0 → ‖s.prod‖ < 1) := by
  induction s using Multiset.induction_on with
  | empty => simp
  | cons x s ih =>
    obtain ⟨hp,_⟩ := ih (fun z hz => h z (Multiset.mem_cons_of_mem hz))
    have h' : ‖x‖ * ‖s.prod‖ < 1 := calc
      _ ≤ ‖x‖ * 1 := mul_le_mul_of_nonneg_left hp (norm_nonneg _)
      _ < 1 := by simpa using h x (Multiset.mem_cons_self ..)
    simpa [norm_mul] using And.intro h'.le h'

private lemma lower_real_sum (s : Multiset ℂ) (h : ∀ z ∈ s, -1 ≤ z.re) :
    -(s.card : ℝ) ≤ s.sum.re := by
  induction s using Multiset.induction_on with
  | empty => simp
  | cons x s ih =>
    have hp := ih (fun z hz => h z (Multiset.mem_cons_of_mem hz))
    have hx := h x (Multiset.mem_cons_self ..)
    simp; linarith

private lemma lower_real_sum_big (s : Multiset ℂ) (a : ℝ)
    (h : ∀ z ∈ s, -1 ≤ z.re) (hb : ∃ z ∈ s, a - 1 ≤ z.re) :
    a - s.card ≤ s.sum.re := by
  obtain ⟨z,hz,hz'⟩ := hb
  obtain ⟨t,rfl⟩ := Multiset.exists_cons_of_mem hz
  have ht := lower_real_sum t (fun w hw => h w (Multiset.mem_cons_of_mem hw))
  simp; linarith

private lemma exists_large_root (p : Polynomial ℤ) (hp : p.Monic) (hp0 : p.coeff 0 ≠ 0)
    (hd : 0 < p.natDegree) :
    ∃ z ∈ (p.map (Int.castRingHom ℂ)).roots, 1 ≤ ‖z‖ := by
  let q := p.map (Int.castRingHom ℂ)
  have hg : q.Monic := hp.map _
  have hs : q.Splits := IsAlgClosed.splits _
  by_contra! hn
  have ht := (norm_prod_bounds q.roots hn).2
  have hr : q.roots ≠ 0 := by
    intro he
    have hd' := hs.natDegree_eq_card_roots
    rw [he] at hd'
    simp [q, hp.natDegree_map] at hd'
    omega
  have ht' := ht hr
  have hvm := congrArg (fun w : ℂ => ‖w‖) (hs.coeff_zero_eq_prod_roots_of_monic hg)
  simp at hvm
  have h1 : 1 ≤ ‖(p.coeff 0 : ℂ)‖ := by
    rw [Complex.norm_intCast]
    exact_mod_cast Int.one_le_abs hp0
  change 1 ≤ ‖(p.coeff 0 : ℂ)‖ at h1
  simpa [q] using show False from (not_lt_of_ge h1) (by simpa [q] using hvm.trans_lt ht')

/-- T^(k+1) − a T^k + 1. -/
noncomputable def special (a : ℤ) (k : ℕ) : Polynomial ℤ :=
  X^k * (X - C a) + 1

private lemma root_bounds (a : ℤ) (k : ℕ) (ha : 0 ≤ a) (z : ℂ)
    (hr : ((special a k).map (Int.castRingHom ℂ)).IsRoot z) :
    (-1 ≤ z.re) ∧ (1 ≤ ‖z‖ → (a : ℝ)-1 ≤ z.re) := by
  change eval z _ = 0 at hr
  simp [special] at hr
  have hz : z^k * ((a:ℂ)-z) = 1 := by linear_combination -hr
  have hzn := congrArg (fun w : ℂ => ‖w‖) hz
  rw [norm_mul, norm_pow, norm_one] at hzn
  have hext (h : 1 ≤ ‖z‖) : (a:ℝ)-1 ≤ z.re := by
    have hp := one_le_pow₀ h (n := k)
    have hh := mul_le_mul_of_nonneg_right hp (norm_nonneg ((a:ℂ)-z))
    rw [hzn,one_mul] at hh
    have := Complex.re_le_norm ((a:ℂ)-z)
    simp only [Complex.sub_re, Complex.intCast_re] at this
    linarith
  refine ⟨?_,hext⟩
  by_cases h : 1 ≤ ‖z‖
  · have := hext h
    have har : 0 ≤ (a:ℝ) := by exact_mod_cast ha
    linarith
  · have := (abs_le.mp (Complex.abs_re_le_norm z)).1
    linarith

private lemma factor_trace (a : ℤ) (k : ℕ) (ha : 0 ≤ a) (p : Polynomial ℤ)
    (hp : p.Monic) (hp0 : p.coeff 0 ≠ 0) (hd : 0 < p.natDegree)
    (hdiv : p ∣ special a k) :
    a - p.natDegree ≤ -p.nextCoeff := by
  let q := p.map (Int.castRingHom ℂ)
  have hm : q.Monic := hp.map _
  have hs : q.Splits := IsAlgClosed.splits _
  have hb (z : ℂ) (hz : z ∈ q.roots) := root_bounds a k ha z
    (((mem_roots hm.ne_zero).mp hz).dvd (Polynomial.map_dvd _ hdiv))
  obtain ⟨w,hw,hn⟩ := exists_large_root p hp hp0 hd
  have hlow := lower_real_sum_big q.roots a (fun z hz => (hb z hz).1)
    ⟨w,hw,(hb w hw).2 hn⟩
  rw [← hs.natDegree_eq_card_roots] at hlow
  have hdeg : q.natDegree = p.natDegree := hp.natDegree_map _
  rw [hdeg] at hlow
  have ht := congrArg Complex.re (hs.nextCoeff_eq_neg_sum_roots_of_monic hm)
  have hnext : q.nextCoeff = (p.nextCoeff : ℂ) :=
    nextCoeff_map_of_leadingCoeff_ne_zero (Int.castRingHom ℂ) (p := p) (by simp [hp.leadingCoeff])
  rw [hnext, Complex.intCast_re, Complex.neg_re] at ht
  change (p.nextCoeff : ℝ) = -q.roots.sum.re at ht
  exact_mod_cast show (a:ℝ) - p.natDegree ≤ -(p.nextCoeff : ℝ) by linarith

private lemma special_monic (a : ℤ) (k : ℕ) : (special a k).Monic := by
  apply ((monic_X_pow k).mul (monic_X_sub_C a)).add_of_left
  rw [degree_one, degree_mul,degree_X_pow,degree_X_sub_C]
  exact WithBot.coe_pos.mpr (show 0 < k+1 by omega)

private lemma special_degree (a : ℤ) (k : ℕ) : (special a k).natDegree = k+1 := by
  have h := (monic_X_pow (R := ℤ) k).natDegree_mul (monic_X_sub_C a)
  rw [natDegree_X_pow,natDegree_X_sub_C] at h
  rw [special,natDegree_add_eq_left_of_natDegree_lt, h]
  rw [h,natDegree_one]
  omega

private lemma special_next (a : ℤ) (k : ℕ) (hk : 0 < k) : (special a k).nextCoeff = -a := by
  rw [nextCoeff_of_natDegree_pos (by rw [special_degree]; omega), special_degree]
  simp only [Nat.add_sub_cancel, special, coeff_add]
  have hcoeff := coeff_X_pow_mul (X-C a) k 0
  rw [zero_add] at hcoeff
  rw [hcoeff]
  simp [coeff_one, hk.ne']

theorem special_irreducible (a : ℤ) (k : ℕ) (hk : 0 < k) (ha : (k:ℤ) + 1 < a) :
    Irreducible (special a k) := by
  rw [(special_monic a k).irreducible_iff_natDegree]
  refine ⟨(special_monic a k).natDegree_pos.mp (by rw [special_degree]; omega),?_⟩
  intro f g hf hg hfg
  by_contra! h
  have hc : f.coeff 0 * g.coeff 0 = 1 := calc
    _ = (f*g).coeff 0 := by simp
    _ = (special a k).coeff 0 := by rw [hfg]
    _ = 1 := by simp [special,coeff_zero_eq_eval_zero,zero_pow hk.ne']
  have h0a : 0 ≤ a := by omega
  have hftrace := factor_trace a k h0a f hf (by intro e; simp [e] at hc)
     (by omega) (hfg ▸ dvd_mul_right f g)
  have hgtrace := factor_trace a k h0a g hg (by intro e; simp [e] at hc)
     (by omega) (hfg ▸ dvd_mul_left g f)
  have hsumdeg := hf.natDegree_mul hg
  rw [hfg,special_degree] at hsumdeg
  have hsumtrace := hf.nextCoeff_mul hg
  rw [hfg,special_next a k hk] at hsumtrace
  omega

theorem rational_special_irreducible (a : ℤ) (k : ℕ) (hk : 0 < k)
    (ha : (k:ℤ) + 1 < a) :
    Irreducible ((special a k).map (Int.castRingHom ℚ)) :=
  (IsPrimitive.Int.irreducible_iff_irreducible_map_cast (special_monic a k).isPrimitive).mp
    (special_irreducible a k hk ha)

private lemma power_bound (k : ℕ) : (k:ℤ)+2 < (2:ℤ)^(2*(k+1)) := by
  induction k with
  | zero => norm_num
  | succ k ih =>
    rw [show 2*(k+1+1) = 2*(k+1)+2 by omega, pow_add]
    push_cast
    linarith

/-- The reciprocal polynomial at every x=1/h, h≥2, is irreducible in every degree m≥2. -/
theorem reciprocal_integer_irreducible (m : ℕ) (hm : 2 ≤ m) (b : ℤ) (hb : 2 ≤ b) :
    Irreducible ((special (b^(2*(m-1))) (m-1)).map (Int.castRingHom ℚ)) := by
  apply rational_special_irreducible _ _ (by omega)
  have h := power_bound (m-2)
  rw [show m-2+1 = m-1 by omega] at h
  have hh := pow_le_pow_left₀ (by norm_num : (0 : ℤ) ≤ 2) hb (2*(m-1))
  omega

theorem quarter_irreducible (m : ℕ) (hm : 2 ≤ m) :
    Irreducible ((special ((4:ℤ)^(2*(m-1))) (m-1)).map (Int.castRingHom ℚ)) :=
  reciprocal_integer_irreducible m hm 4 (by decide)

end MO40465
#print axioms MO40465.rational_special_irreducible
#print axioms MO40465.reciprocal_integer_irreducible
#print axioms MO40465.quarter_irreducible
