import Mathlib.Algebra.Polynomial.Laurent
import Mathlib.Tactic.Linarith
import Mathlib.Analysis.Complex.Basic
import Mathlib.Tactic
import Mathlib.Algebra.Order.Round
import Mathlib.Algebra.Order.Archimedean.Real.Basic
import Mathlib.Logic.Relation
import Mathlib.Algebra.Polynomial.SpecificDegree
import Mathlib.RingTheory.Polynomial.GaussLemma
import Mathlib.RingTheory.Localization.Ideal

/-!
# A bounded-height counterexample to the toral Gap Theorem

Douglas Lind and Klaus Schmidt, *Divisibility of integer Laurent polynomials,
homoclinic points, and lacunary independence*, Question 5.1, arXiv:2403.20111.

For the irreducible integer Laurent polynomial 5 − 6T + 5T², the theorem
`LindEndpoints.counterexamples_real` constructs two nonzero Laurent polynomials
of coefficient height at most 5 at every prescribed real separation. The
filter divides their sum and divides neither separately. The final theorem
also certifies a unit-circle root of infinite order. The theorem
`counterexample_height_iff` certifies the matching lower bound.

Qualitative failure for this quadratic also follows from the finite-digit
result of S. Akiyama, J. M. Thuswaldner and T. Zaïmi,
*Characterization of the numbers which satisfy the height reducing property*,
Indagationes Mathematicae 26 (2015), 24–27, doi:10.1016/j.indag.2014.03.003.
The construction here supplies the exact coefficient threshold.
-/

namespace LindEndpoints

abbrev LP := LaurentPolynomial ℤ

/-- The coefficient at n of (5 - 6 T + 5 T²) times b. -/
def convolution (b : ℤ → ℤ) (n : ℤ) : ℤ :=
  5*b n - 6*b (n-1) + 5*b (n-2)

theorem zero_of_vanishing_left {b : ℤ →₀ ℤ} {s : ℤ}
    (h : ∀ t ≤ s, convolution b t = 0) : b s = 0 := by
  classical
  by_contra H
  have hs : s ∈ b.support := Finsupp.mem_support_iff.mpr H
  let lo := b.support.min' ⟨s,hs⟩
  have hlo : lo ∈ b.support := Finset.min'_mem _ _
  have hls : lo ≤ s := Finset.min'_le _ _ hs
  have hl (t : ℤ) (ht : t < lo) : b t = 0 := by
    by_contra hh
    have : lo ≤ t := Finset.min'_le _ _ (Finsupp.mem_support_iff.mpr hh)
    omega
  have H' := h lo hls
  unfold convolution at H'
  rw [hl (lo-1) (by omega), hl (lo-2) (by omega)] at H'
  exact (Finsupp.mem_support_iff.mp hlo) (by omega)

theorem zero_of_vanishing_right {b : ℤ →₀ ℤ} {s : ℤ}
    (h : ∀ t ≥ s+2, convolution b t = 0) : b s = 0 := by
  classical
  by_contra H
  have hs : s ∈ b.support := Finsupp.mem_support_iff.mpr H
  let hi := b.support.max' ⟨s,hs⟩
  have hhi : hi ∈ b.support := Finset.max'_mem _ _
  have hls : s ≤ hi := Finset.le_max' _ _ hs
  have hr (t : ℤ) (ht : hi < t) : b t = 0 := by
    by_contra hh
    have : t ≤ hi := Finset.le_max' _ _ (Finsupp.mem_support_iff.mpr hh)
    omega
  have H' := h (hi+2) (by omega)
  unfold convolution at H'
  rw [hr (hi+2) (by omega), hr (hi+2-1) (by omega),
    show hi+2-2=hi by omega] at H'
  exact (Finsupp.mem_support_iff.mp hhi) (by omega)


/-- The polynomial 5 − 6T + 5T², as an integer Laurent polynomial. -/
noncomputable def filterPoly : LP :=
  AddMonoidAlgebra.single 0 5 + AddMonoidAlgebra.single 1 (-6) + AddMonoidAlgebra.single 2 5

theorem filter_coeff (b : LP) (n : ℤ) :
    (filterPoly * b).coeff n = convolution b.coeff n := by
  simp only [filterPoly, add_mul, AddMonoidAlgebra.coeff_add, Finsupp.add_apply,
    AddMonoidAlgebra.coeff_single_mul_apply, neg_zero, zero_add, convolution]
  rw [show -1+n=n-1 by omega,show -2+n=n-2 by omega]
  ring

/-- A separated split across a nonzero coefficient of the multiplier has
neither piece divisible by the filter. The cut can be at any integer. -/
theorem not_dvd_halves {p q b : LP} {s : ℤ} (h : p+q=filterPoly*b)
    (hp : ∀ t ≥ s+2, p.coeff t=0) (hq : ∀ t ≤ s, q.coeff t=0)
    (hb : b.coeff s ≠ 0) : ¬ filterPoly ∣ p ∧ ¬ filterPoly ∣ q := by
  have hp' : ¬ filterPoly ∣ p := by
    rintro ⟨c,hc⟩
    have hd : q = filterPoly*(b-c) := by rw [mul_sub, ←h, ←hc, add_sub_cancel_left]
    have hc0 : c.coeff s=0 := zero_of_vanishing_right (by
      intro t ht; rw [←filter_coeff, ←hc]; exact hp t ht)
    have hbc : (b-c).coeff s=0 := zero_of_vanishing_left (by
      intro t ht; rw [←filter_coeff, ←hd]; exact hq t ht)
    rw [AddMonoidAlgebra.coeff_sub,Finsupp.sub_apply,hc0,sub_zero] at hbc
    exact hb hbc
  refine ⟨hp', ?_⟩
  intro hq'
  have hd : filterPoly ∣ p+q := ⟨b,h⟩
  apply hp'
  simpa using hd.sub hq'

end LindEndpoints

namespace LindEndpoints

/-- The unit-circle zero of the filter with positive imaginary part. -/
private noncomputable def alpha : ℂ := ⟨3/5, 4/5⟩

private theorem alpha_normSq : Complex.normSq alpha = 1 := by
  norm_num [Complex.normSq_apply, alpha]

private theorem alpha_norm : ‖alpha‖ = 1 := by
  have h := Complex.sq_norm alpha
  rw [alpha_normSq] at h
  nlinarith [norm_nonneg alpha]

private theorem alpha_ne : alpha ≠ 0 := by
  intro h
  have := alpha_norm
  simp [h] at this

private theorem alpha_quad : 5*alpha^2-6*alpha+5=0 := by
  apply Complex.ext <;> norm_num [alpha,pow_two, Complex.mul_re, Complex.mul_im]

private theorem alpha_inv : alpha⁻¹ = (starRingEnd ℂ) alpha := by
  apply Complex.ext <;> simp [Complex.inv_re, Complex.inv_im, alpha_normSq]

private lemma gaussian_powers (a b : ℤ) (n : ℕ) :
    ∃ u v : ℤ, ((⟨a,b⟩ : ℂ)^n).re = u ∧ ((⟨a,b⟩ : ℂ)^n).im = v := by
  induction n with
  | zero => exact ⟨1,0,by simp,by simp⟩
  | succ n ih =>
    obtain ⟨u,v,hu,hv⟩ := ih
    exact ⟨u*a-v*b,u*b+v*a,by simp [pow_succ, Complex.mul_re, hu,hv],
      by simp [pow_succ, Complex.mul_im, hu,hv]⟩

private theorem alpha_scaled (n : ℕ) : ∃ k : ℤ, (5:ℝ)^n * (alpha^n).re = k := by
  obtain ⟨u,_,hu,_⟩ := gaussian_powers 3 4 n
  refine ⟨u, ?_⟩
  have he : (⟨(3:ℤ),(4:ℤ)⟩ : ℂ) = (5:ℂ)*alpha := by
    apply Complex.ext <;> norm_num [alpha, Complex.mul_re, Complex.mul_im]
  rw [he, mul_pow] at hu
  rw [show (5:ℂ)^n = ((5:ℝ)^n:ℝ) by push_cast; rfl] at hu
  simpa only [Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, zero_mul, sub_zero] using hu

private theorem alpha_symmetry (t : ℤ) : (alpha^t).re = (alpha^t.natAbs).re := by
  cases t with
  | ofNat n => rfl
  | negSucc n =>
    rw [Int.negSucc_eq, zpow_neg, show (n:ℤ)+1=(↑(n+1):ℤ) by simp, zpow_natCast,
      ←inv_pow, alpha_inv, ←map_pow, Complex.conj_re]
    rfl

private theorem wave_recurrence (t : ℤ) :
    5*(alpha^t).re - 6*(alpha^(t-1)).re + 5*(alpha^(t-2)).re=0 := by
  have h : 5*alpha^t - 6*alpha^(t-1) + 5*alpha^(t-2) = 0 := by
    have h1 : alpha^t = alpha^(t-2)*alpha^2 := by
      conv_lhs => rw [show t = (t-2)+(2:ℤ) by omega]
      rw [zpow_add₀ alpha_ne]; norm_cast
    have h2 : alpha^(t-1) = alpha^(t-2)*alpha := by
      rw [show t-1=(t-2)+1 by omega,zpow_add₀ alpha_ne,zpow_one]
    rw [h1,h2]
    linear_combination alpha^(t-2)*alpha_quad
  simpa [Complex.mul_re] using congrArg Complex.re h

/-- A bounded, bi-infinite real filter solution for which a single positive
integer scale is integral on the entire central interval. -/
theorem wave_data (R : ℕ) : ∃ (s : ℤ → ℝ) (A : ℕ), 0 < A ∧ s 0 = 1 ∧
    (∀ t, |s t| ≤ 1) ∧ (∀ t, 5*s t-6*s (t-1)+5*s (t-2) = 0) ∧
    (∀ t : ℤ, t.natAbs ≤ R → ∃ k : ℤ, (A:ℝ)*s t = (k:ℝ)) := by
  refine ⟨fun t => (alpha^t).re,5^R,by positivity,by simp,?_,wave_recurrence,?_⟩
  · intro t
    simpa [norm_zpow, alpha_norm] using Complex.abs_re_le_norm (alpha^t)
  · intro t ht
    obtain ⟨k,hk⟩ := alpha_scaled t.natAbs
    refine ⟨5^(R-t.natAbs)*k,?_⟩
    push_cast
    rw [alpha_symmetry, ←hk, ←mul_assoc, ←pow_add, Nat.sub_add_cancel ht]

end LindEndpoints

namespace LindEndpoints

private def amplitude (A R : ℕ) (t : ℤ) : ℤ :=
  min (A : ℤ) (max 0 ((A : ℤ) + R - max t (-t)))

private theorem amplitude_middle {A R : ℕ} {t : ℤ}
    (hl : -(R : ℤ) ≤ t) (hr : t ≤ (R : ℤ)) : amplitude A R t = A := by
  unfold amplitude
  omega

private theorem amplitude_far {A R : ℕ} {t : ℤ}
    (h : t < -((A : ℤ)+R) ∨ (A : ℤ)+R < t) : amplitude A R t = 0 := by
  unfold amplitude
  omega

private theorem amplitude_step (A R : ℕ) (t : ℤ) :
    |amplitude A R t - amplitude A R (t-1)| ≤ 1 := by
  unfold amplitude
  rw [abs_le]
  omega

/-- A bounded real recurrence that is integral on a prescribed central
interval can be rounded to a finite integer sequence with bounded image. -/
theorem taper_from_wave (N : ℕ) (s : ℤ → ℝ) (A : ℕ) (hA : 0 < A)
    (hs0 : s 0 = 1) (hs : ∀ t, |s t| ≤ 1)
    (hw : ∀ t, 5*s t - 6*s (t-1) + 5*s (t-2) = 0)
    (hi : ∀ t : ℤ, t.natAbs ≤ N+5 → ∃ k : ℤ, (A : ℝ)*s t = (k : ℝ)) :
    ∃ b : ℤ →₀ ℤ, b 0 ≠ 0 ∧
      (∀ t : ℤ, -(N : ℤ)-3 ≤ t → t ≤ (N : ℤ)+3 → convolution b t = 0) ∧
      (∀ t : ℤ, |convolution b t| ≤ 18) := by
  classical
  let R := N+5
  let c (t : ℤ) : ℝ := amplitude A R t
  let r (t : ℤ) := round (c t*s t)
  let box := Finset.Icc (-((A:ℤ) + R)) ((A:ℤ) + R)
  have hbox (t : ℤ) (h : r t ≠ 0) : t ∈ box := by
    by_contra ht
    have hfar : t < -((A:ℤ)+R) ∨ (A:ℤ)+R < t := by
      change t ∉ Finset.Icc _ _ at ht
      rw [Finset.mem_Icc] at ht
      omega
    have hc : c t = 0 := by simp only [c, amplitude_far hfar, Int.cast_zero]
    exact h (by simp [r, hc])
  let b : ℤ →₀ ℤ := Finsupp.onFinset box r hbox
  have hbr (t : ℤ) : b t = r t := rfl
  have exact_mid (t : ℤ) (hl : -(R:ℤ) ≤ t) (hr : t ≤ (R:ℤ)) :
      (b t : ℝ) = (A:ℝ)*s t := by
    have ht : t.natAbs ≤ N+5 := by
      have hd := Int.natCast_natAbs t
      dsimp [R] at hl hr
      omega
    obtain ⟨k, hk⟩ := hi t ht
    have hc : c t = (A:ℝ) := by
      simp only [c, amplitude_middle hl hr, Int.cast_natCast]
    rw [hbr]
    simp only [r, hc, hk, round_intCast]
  refine ⟨b, ?_, ?_, ?_⟩
  · intro hz
    have h := exact_mid 0 (by omega) (by omega)
    rw [hz, hs0] at h
    simp only [Int.cast_zero, mul_one] at h
    have hpositive : (0:ℝ) < (A:ℝ) := by exact_mod_cast hA
    linarith
  · intro t hl hr
    have h0 := exact_mid t (by dsimp [R]; omega) (by dsimp [R]; omega)
    have h1 := exact_mid (t-1) (by dsimp [R]; omega) (by dsimp [R]; omega)
    have h2 := exact_mid (t-2) (by dsimp [R]; omega) (by dsimp [R]; omega)
    have hw' := hw t
    unfold convolution
    apply Int.cast_injective (α := ℝ)
    push_cast
    rw [h0, h1, h2]
    linarith only [congrArg (fun x : ℝ => (A:ℝ)*x) hw']
  · intro t
    have herr (j : ℤ) : |(b j : ℝ) - c j*s j| ≤ 1/2 := by
      rw [hbr, abs_sub_comm]
      exact abs_sub_round _
    have step (j : ℤ) : |c j-c (j-1)| ≤ 1 := by
      have h := amplitude_step A R j
      dsimp only [c]
      exact_mod_cast h
    have d0 : |(c t-c (t-1))*s t| ≤ 1 := by
      rw [abs_mul]
      simpa using mul_le_mul (step t) (hs t) (abs_nonneg _) (by norm_num : (0:ℝ) ≤ 1)
    have d2 : |(c (t-2)-c (t-1))*s (t-2)| ≤ 1 := by
      rw [abs_mul, abs_sub_comm]
      have h := step (t-1)
      rw [show t-1-1=t-2 by omega] at h
      simpa using mul_le_mul h (hs (t-2)) (abs_nonneg _) (by norm_num : (0:ℝ) ≤ 1)
    obtain ⟨e0l,e0h⟩ := abs_le.mp (herr t)
    obtain ⟨e1l,e1h⟩ := abs_le.mp (herr (t-1))
    obtain ⟨e2l,e2h⟩ := abs_le.mp (herr (t-2))
    obtain ⟨v0l,v0h⟩ := abs_le.mp d0
    obtain ⟨v2l,v2h⟩ := abs_le.mp d2
    have eq : c (t-1)*(5*s t-6*s (t-1)+5*s (t-2))=0 := by rw [hw, mul_zero]
    have bound : |5*(b t:ℝ) - 6*(b (t-1):ℝ) + 5*(b (t-2):ℝ)| ≤ 18 := by
      rw [abs_le]
      constructor <;> linarith
    unfold convolution
    exact_mod_cast bound

/-- An arbitrarily wide exact gap at a nonzero coefficient of a finite
integer multiplier, with the convolution height uniformly at most 18. -/
theorem taper_witness (N : ℕ) : ∃ b : ℤ →₀ ℤ, b 0 ≠ 0 ∧
    (∀ t : ℤ, -(N : ℤ)-3 ≤ t → t ≤ (N : ℤ)+3 → convolution b t = 0) ∧
    (∀ t : ℤ, |convolution b t| ≤ 18) := by
  obtain ⟨s, A, hA, hs0, hs, hw, hi⟩ := wave_data (N+5)
  exact taper_from_wave N s A hA hs0 hs hw hi

end LindEndpoints

namespace LindEndpoints

/-- A pair records (current coefficient, previous coefficient). -/
def step (a b : ℤ × ℤ) : Prop := a.1 = b.2 ∧ |5*b.1-6*a.1+5*a.2| ≤ 5

private def quadratic (x y : ℤ) : ℤ := 5*x^2-6*x*y+5*y^2

def energy (a : ℤ × ℤ) : ℕ := (quadratic a.1 a.2).toNat

private theorem quadratic_nonneg (x y : ℤ) : 0 ≤ quadratic x y := by
  unfold quadratic
  nlinarith [sq_nonneg (x-y),sq_nonneg x,sq_nonneg y]

private theorem approach (d : ℤ) (h : 5 < |d|) :
    ∃ q : ℤ, |5*q-d| ≤ 5 ∧ q*(5*q-d) < 0 := by
  by_cases hn : 0 ≤ d
  · rw [abs_of_nonneg hn] at h
    let q := (d-1)/5
    have hq : 0 < q := by dsimp [q]; omega
    have hu : -5 ≤ 5*q-d ∧ 5*q-d < 0 := by dsimp [q]; omega
    exact ⟨q, abs_le.mpr ⟨hu.1,by omega⟩, mul_neg_of_pos_of_neg hq hu.2⟩
  · rw [abs_of_neg (by omega : d<0)] at h
    let q := -((-d-1)/5)
    have hq : q < 0 := by dsimp [q]; omega
    have hu : 0 < 5*q-d ∧ 5*q-d ≤ 5 := by dsimp [q]; omega
    exact ⟨q, abs_le.mpr ⟨by omega,hu.2⟩, mul_neg_of_neg_of_pos hq hu.1⟩

private theorem energy_drop (y z : ℤ) (h : 5 < |6*y-10*z|) :
    ∃ b : ℤ×ℤ, energy b < energy (y,z) ∧ step (y,z) b := by
  obtain ⟨q,hq,hprod⟩ := approach (6*y-10*z) h
  refine ⟨(z+q,y), ?_, rfl, ?_⟩
  · have hd : quadratic (z+q) y < quadratic y z := by
      dsimp [quadratic]; nlinarith
    have hl := quadratic_nonneg (z+q) y
    unfold energy
    dsimp only
    omega
  · dsimp only
    rwa [show 5*(z+q)-6*y+5*z = 5*q-(6*y-10*z) by ring]

private lemma step_swap (y z : ℤ) (h : |6*y-10*z| ≤ 5) : step (y,z) (z,y) := by
  refine ⟨rfl,?_⟩
  dsimp only
  rwa [show 5*z-6*y+5*z = -(6*y-10*z) by ring, abs_neg]

private theorem energy_symm (y z : ℤ) : energy (y,z) = energy (z,y) := by
  dsimp [energy,quadratic]; congr 1; ring

/-- Every pair reaches zero, or reaches a pair of strictly smaller
nonnegative quadratic energy in at most two height-five steps. -/
theorem energy_reduction (a : ℤ×ℤ) : Relation.ReflTransGen step a (0,0) ∨
    ∃ b : ℤ×ℤ, energy b < energy a ∧ Relation.ReflTransGen step a b := by
  rcases a with ⟨y,z⟩
  by_cases h : 5 < |6*y-10*z|
  · obtain ⟨b,hb,hs⟩ := energy_drop y z h
    exact Or.inr ⟨b,hb,Relation.ReflTransGen.single hs⟩
  have hs : step (y,z) (z,y) := step_swap y z (by omega)
  by_cases h' : 5 < |6*z-10*y|
  · obtain ⟨b,hb,hs'⟩ := energy_drop z y h'
    exact Or.inr ⟨b,(energy_symm y z) ▸ hb, (Relation.ReflTransGen.single hs).tail hs'⟩
  have hbound := abs_le.mp (show |6*y-10*z| ≤ 5 by omega)
  have hbound' := abs_le.mp (show |6*z-10*y| ≤ 5 by omega)
  have hsmall : (y=0 ∧ z=0) ∨ (y=1 ∧ z=1) ∨ (y= -1 ∧ z= -1) := by omega
  left
  obtain ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ := hsmall
  · exact .refl
  · exact (Relation.ReflTransGen.single (show step (1,1) (0,1) by norm_num [step])).tail (by norm_num [step])
  · exact (Relation.ReflTransGen.single (show step (-1,-1) (0,-1) by norm_num [step])).tail (by norm_num [step])

end LindEndpoints

namespace LindEndpoints

private theorem path_to_zero {step : (ℤ × ℤ) → (ℤ × ℤ) → Prop}
    {energy : (ℤ × ℤ) → ℕ}
    (reduce : ∀ a, Relation.ReflTransGen step a (0,0) ∨
      ∃ b, energy b < energy a ∧ Relation.ReflTransGen step a b)
    (a : ℤ × ℤ) : Relation.ReflTransGen step a (0,0) := by
  generalize hm : energy a = m
  induction m using Nat.strong_induction_on generalizing a with
  | h m ih =>
    rcases reduce a with direct | ⟨b,hb,path⟩
    · exact direct
    · exact path.trans (ih (energy b) (hb.trans_le hm.le) b rfl)

/-- Translate a descending path of consecutive pairs into an eventually
zero integer sequence. -/
theorem tail_of_energy_reduction {step : (ℤ × ℤ) → (ℤ × ℤ) → Prop}
    {energy : (ℤ × ℤ) → ℕ}
    (reduce : ∀ a, Relation.ReflTransGen step a (0,0) ∨
      ∃ b, energy b < energy a ∧ Relation.ReflTransGen step a b)
    (hstep : ∀ {a b}, step a b → a.1=b.2 ∧ |5*b.1-6*a.1+5*a.2| ≤ 5)
    (a b : ℤ) :
    ∃ w : ℕ → ℤ, w 0 = a ∧ w 1 = b ∧
      (∀ n, |5*w (n+2)-6*w (n+1)+5*w n| ≤ 5) ∧ ∃ K, ∀ n ≥ K, w n=0 := by
  have seq (s : ℤ × ℤ) (p : Relation.ReflTransGen step s (0,0)) :
      ∃ w : ℕ → ℤ, w 0 = s.2 ∧ w 1 = s.1 ∧
      (∀ n, |5*w (n+2)-6*w (n+1)+5*w n| ≤ 5) ∧ ∃ K, ∀ n ≥ K, w n=0 := by
    induction p using Relation.ReflTransGen.head_induction_on with
    | refl => exact ⟨fun _ => 0,rfl,rfl,by simp,0,by simp⟩
    | @head s t hst _ ih =>
      obtain ⟨w,hw0,hw1,hrec,K,hK⟩ := ih
      obtain ⟨hs,he⟩ := hstep hst
      let w' (n : ℕ) : ℤ := match n with
        | 0 => s.2
        | n+1 => w n
      refine ⟨w',rfl,hw0.trans hs.symm,?_,K+1,?_⟩
      · intro n
        cases n with
        | zero =>
          change |5*w 1-6*w 0+5*s.2| ≤ 5
          rwa [hw1,hw0,←hs]
        | succ n => exact hrec n
      · rintro (_ | n) hn
        · omega
        · exact hK n (by omega)
  exact seq (b,a) (path_to_zero reduce (b,a))

end LindEndpoints

namespace LindEndpoints

/-- Starting with any two integer coefficients, continue to an eventually
zero sequence, using only recurrence errors in the integer range [-5,5]. -/
theorem sharp_tail (a b : ℤ) : ∃ w : ℕ → ℤ, w 0 = a ∧ w 1 = b ∧
    (∀ n, |5*w (n+2)-6*w (n+1)+5*w n| ≤ 5) ∧ ∃ K, ∀ n ≥ K, w n=0 :=
  tail_of_energy_reduction energy_reduction (fun h => h) a b

end LindEndpoints

namespace LindEndpoints

/-- Splice finite, bounded-error continuations on both ends of a central
integer segment. Symmetry of the outer coefficients permits time reversal. -/
theorem glue_sharp_tails
    (tail : ∀ a b : ℤ, ∃ w : ℕ → ℤ, w 0 = a ∧ w 1 = b ∧
       (∀ n, |5*w (n+2)-6*w (n+1)+5*w n| ≤ 5) ∧ ∃ K, ∀ n ≥ K, w n = 0)
    (N : ℕ) : ∃ b : ℤ →₀ ℤ, b 0 ≠ 0 ∧
    (∀ t : ℤ, -(N : ℤ)-3 ≤ t → t ≤ (N : ℤ)+3 → convolution b t = 0) ∧
    (∀ t : ℤ, |convolution b t| ≤ 5) := by
  classical
  obtain ⟨q, hq, hm, _⟩ := taper_witness (N+2)
  let R : ℤ := (N:ℤ)+5
  have hR : 5 ≤ R := by dsimp [R]; omega
  obtain ⟨v, v0, v1, verr, K, hK⟩ := tail (q (R-1)) (q R)
  obtain ⟨w, w0, w1, werr, J, hJ⟩ := tail (q (-R+1)) (q (-R))
  let u (t : ℤ) : ℤ :=
    if R < t then v (t-R+1).toNat else if t < -R then w (-R+1-t).toNat else q t
  have um {t : ℤ} (hl : -R ≤ t) (hr : t ≤ R) : u t = q t := by
    simp [u, show ¬ R < t by omega, show ¬ t < -R by omega]
  have ur {t : ℤ} (ht : R-1 ≤ t) : u t = v (t-R+1).toNat := by
    by_cases h : R < t
    · simp [u, h]
    · rw [um (by omega) (by omega)]
      rcases (show t = R-1 ∨ t = R by omega) with rfl | rfl
      · simpa using v0.symm
      · simpa using v1.symm
  have ul {t : ℤ} (ht : t ≤ -R+1) : u t = w (-R+1-t).toNat := by
    by_cases h : t < -R
    · simp [u, h, show ¬ R < t by omega]
    · rw [um (by omega) (by omega)]
      rcases (show t = -R+1 ∨ t = -R by omega) with rfl | rfl
      · simpa using w0.symm
      · simpa using w1.symm
  let S := Finset.Icc (-R-(J:ℤ)) (R+(K:ℤ))
  have support_sub (t : ℤ) (ht : u t ≠ 0) : t ∈ S := by
    by_contra h
    change t ∉ Finset.Icc _ _ at h
    rw [Finset.mem_Icc] at h
    rcases (show t < -R-(J:ℤ) ∨ R+(K:ℤ) < t by omega) with h | h
    · exact ht ((ul (by omega)).trans (hJ _ (by omega)))
    · exact ht ((ur (by omega)).trans (hK _ (by omega)))
  let b : ℤ →₀ ℤ := Finsupp.onFinset S u support_sub
  have bu (t : ℤ) : b t = u t := rfl
  have central {t : ℤ} (hl : -R ≤ t-2) (hr : t ≤ R) : convolution b t = 0 := by
    change 5*b t-6*b (t-1)+5*b (t-2) = 0
    rw [bu, bu, bu, um (by omega) hr, um (by omega) (by omega), um hl (by omega)]
    apply hm
    all_goals dsimp [R] at *; omega
  refine ⟨b, ?_, ?_, ?_⟩
  · rw [bu, um (by omega) (by omega)]
    exact hq
  · intro t hl hr
    apply central <;> dsimp [R] <;> omega
  · intro t
    by_cases hr : R < t
    · let n := (t-R-1).toNat
      have hh := verr n
      unfold convolution
      rw [bu, bu, bu, ur (by omega), ur (by omega), ur (by omega)]
      have h0 : (t-R+1).toNat = n+2 := by dsimp [n]; omega
      have h1 : (t-1-R+1).toNat = n+1 := by dsimp [n]; omega
      have h2 : (t-2-R+1).toNat = n := by dsimp [n]; omega
      rwa [h0, h1, h2]
    · by_cases hl : t-2 < -R
      · let n := (-R+1-t).toNat
        have hh := werr n
        unfold convolution
        rw [bu, bu, bu, ul (by omega), ul (by omega), ul (by omega)]
        have h1 : (-R+1-(t-1)).toNat = n+1 := by dsimp [n]; omega
        have h2 : (-R+1-(t-2)).toNat = n+2 := by dsimp [n]; omega
        rw [h1, h2]
        change |5*w n-6*w (n+1)+5*w (n+2)| ≤ 5
        rwa [show 5*w n-6*w (n+1)+5*w (n+2) = 5*w (n+2)-6*w (n+1)+5*w n by ring]
      · rw [central (by omega) (by omega)]
        norm_num

/-- Arbitrarily long exact central gaps, with the optimal convolution
coefficient bound five. -/
theorem taper_witness_five (N : ℕ) : ∃ b : ℤ →₀ ℤ, b 0 ≠ 0 ∧
    (∀ t : ℤ, -(N : ℤ)-3 ≤ t → t ≤ (N : ℤ)+3 → convolution b t = 0) ∧
    (∀ t : ℤ, |convolution b t| ≤ 5) := by
  exact glue_sharp_tails sharp_tail N

end LindEndpoints

namespace LindEndpoints

/-- A counterexample at coefficient height H and gap N, with the actual
(nonempty) supports as the two sets in the one-dimensional Gap Theorem. -/
def FailsAt (f : LP) (H N : ℤ) : Prop :=
  ∃ p q : LP, p.coeff.support.Nonempty ∧ q.coeff.support.Nonempty ∧
    (∀ n : ℤ, |p.coeff n| ≤ H) ∧ (∀ n : ℤ, |q.coeff n| ≤ H) ∧
    (∀ i ∈ p.coeff.support, ∀ j ∈ q.coeff.support, N < |i-j|) ∧
    f ∣ p+q ∧ ¬ f ∣ p ∧ ¬ f ∣ q

private theorem support_nonempty_of_not_dvd {f p : LP} (hp : ¬ f ∣ p) :
    p.coeff.support.Nonempty := by
  by_contra h
  have h2 := Finset.not_nonempty_iff_eq_empty.mp h
  have hc := Finsupp.support_eq_empty.mp h2
  have hz : p = 0 := AddMonoidAlgebra.coeff_injective hc
  exact hp (hz ▸ dvd_zero f)

theorem fail_of_multiplier (N : ℕ) (H : ℤ) (hH : 0 ≤ H) (b : ℤ →₀ ℤ)
    (hb : b 0 ≠ 0)
    (hgap : ∀ t : ℤ, -(N:ℤ)-3 ≤ t → t ≤ (N:ℤ)+3 → convolution b t = 0)
    (hbound : ∀ t : ℤ, |convolution b t| ≤ H) : FailsAt filterPoly H N := by
  classical
  let B : LP := .ofCoeff b
  let r := filterPoly * B
  let p : LP := .ofCoeff (r.coeff.filter (fun i => i < 0))
  let q := r-p
  have hsum : p+q=filterPoly*B := by dsimp [q,r]; abel
  have hpc (i : ℤ) : p.coeff i = if i<0 then convolution b i else 0 := by
    change r.coeff.filter _ i = _
    rw [Finsupp.filter_apply]
    simp only [r,filter_coeff,B]
  have hqc (i : ℤ) : q.coeff i = if i<0 then 0 else convolution b i := by
    change (r-p).coeff i = _
    rw [AddMonoidAlgebra.coeff_sub,Finsupp.sub_apply,hpc]
    simp only [r,filter_coeff,B]
    split <;> simp
  have hnd := not_dvd_halves (s:=0) hsum (by
    intro t ht; rw [hpc,if_neg (by omega)]) (by
    intro t ht; rw [hqc]; split
    · rfl
    · apply hgap <;> omega) (show B.coeff 0 ≠ 0 from hb)
  refine ⟨p,q,support_nonempty_of_not_dvd hnd.1,support_nonempty_of_not_dvd hnd.2,
    ?_,?_,?_,⟨B,hsum⟩,hnd⟩
  · intro i; rw [hpc]; split
    · exact hbound i
    · simpa using hH
  · intro i; rw [hqc]; split
    · simpa using hH
    · exact hbound i
  · intro i hi j hj
    have h1 := Finsupp.mem_support_iff.mp hi
    have h2 := Finsupp.mem_support_iff.mp hj
    rw [hpc] at h1
    rw [hqc] at h2
    split at h1
    next hi' =>
      split at h2
      next => contradiction
      next hj' =>
        have hleft : i < -(N:ℤ)-3 := by
          by_contra! hn
          exact h1 (hgap i hn (by omega))
        rw [abs_of_nonpos (by omega : i-j ≤ 0)]
        omega
    next => contradiction

end LindEndpoints

namespace LindEndpoints

/-- With uniform coefficient height 5, every proposed integer separation
threshold fails for 5 − 6T + 5T² in the integer Laurent polynomial ring. -/
theorem counterexamples (N : ℕ) : FailsAt filterPoly 5 N := by
  obtain ⟨b, hb, hgap, hbound⟩ := taper_witness_five N
  exact fail_of_multiplier N 5 (by decide) b hb hgap hbound

/-- The same assertion for real thresholds, as in the paper. -/
theorem counterexamples_real (M : ℝ) :
    ∃ p q : LP, p.coeff.support.Nonempty ∧ q.coeff.support.Nonempty ∧
      (∀ n : ℤ, |p.coeff n| ≤ 5) ∧ (∀ n : ℤ, |q.coeff n| ≤ 5) ∧
      (∀ i ∈ p.coeff.support, ∀ j ∈ q.coeff.support, M < (|i-j|:ℤ)) ∧
      filterPoly ∣ p+q ∧ ¬ filterPoly ∣ p ∧ ¬ filterPoly ∣ q := by
  obtain ⟨N, hN⟩ := exists_nat_gt M
  obtain ⟨p,q,hp,hq,hph,hqh,hgap,hd⟩ := counterexamples N
  refine ⟨p,q,hp,hq,hph,hqh,?_,hd⟩
  intro i hi j hj
  apply hN.trans
  exact_mod_cast hgap i hi j hj

end LindEndpoints

namespace LindEndpoints

open Polynomial

/-- The ordinary polynomial underlying the Laurent counterexample. -/
noncomputable def ordinaryFilter : Polynomial ℤ := 5 * X^2 - 6 * X + 5

private theorem ordinary_shape : ordinaryFilter =
    C 5 * X^2 + C (-6) * X + C 5 := by
  norm_num [ordinaryFilter]
  ring

private theorem ordinary_primitive : ordinaryFilter.IsPrimitive := by
  apply isPrimitive_iff_isUnit_of_C_dvd.mpr
  intro r hr
  have hd := (C_dvd_iff_dvd_coeff _ _).mp hr
  have h0 := hd 0
  have h1 := hd 1
  rw [ordinary_shape] at h0 h1
  simp [coeff_add,coeff_X_pow,coeff_X] at h0 h1
  apply isUnit_iff_dvd_one.mpr
  exact_mod_cast (show r ∣ (6:ℤ) - 5 from dvd_sub h1 h0)

theorem ordinaryFilter_irreducible : Irreducible ordinaryFilter := by
  apply (Polynomial.IsPrimitive.Int.irreducible_iff_irreducible_map_cast ordinary_primitive).mpr
  rw [ordinary_shape]
  simp only [Polynomial.map_add, Polynomial.map_mul, Polynomial.map_pow, Polynomial.map_X,
    Polynomial.map_C]
  apply Polynomial.irreducible_of_degree_le_three_of_not_isRoot
  · change (C (5:ℚ) * X^2 + C (-6) * X + C 5).natDegree ∈ Finset.Icc 1 3
    rw [natDegree_quadratic (by norm_num)]
    decide
  · intro x hh
    simp [IsRoot] at hh
    nlinarith [sq_nonneg (5*x-3)]

theorem ordinaryFilter_toLaurent : Polynomial.toLaurent ordinaryFilter = filterPoly := by
  rw [ordinary_shape]
  simp only [map_add, map_mul, Polynomial.toLaurent_C, Polynomial.toLaurent_X_pow, Polynomial.toLaurent_X]
  unfold filterPoly
  simp only [LaurentPolynomial.single_eq_C_mul_T, LaurentPolynomial.T_zero, mul_one]
  norm_num
  abel

end LindEndpoints

namespace LindEndpoints

open Polynomial

/-- A prime polynomial which does not divide X stays prime when X is inverted. -/
theorem toLaurent_prime_of_not_dvd_X {f : ℤ[X]} (hf : Prime f) (hx : ¬ f ∣ X) :
    Prime (Polynomial.toLaurent f) := by
  let I : Ideal ℤ[X] := Ideal.span {f}
  have hI : I.IsPrime := Ideal.isPrime_span_singleton_of_prime hf
  have hd : Disjoint (Submonoid.powers (X : ℤ[X]) : Set ℤ[X]) (I : Set ℤ[X]) := by
    rw [Ideal.disjoint_powers_iff_notMem_of_isPrime]
    exact fun h => hx (Ideal.mem_span_singleton.mp h)
  have hm := IsLocalization.isPrime_of_isPrime_disjoint
    (Submonoid.powers (X : ℤ[X])) LP I hI hd
  change (Ideal.map _ (Ideal.span {f})).IsPrime at hm
  rw [Ideal.map_span, Set.image_singleton] at hm
  have h0 : Polynomial.toLaurent f ≠ 0 := by
    intro hz
    apply hf.ne_zero
    exact Polynomial.toLaurent_injective (hz.trans (map_zero Polynomial.toLaurent).symm)
  exact (Ideal.span_singleton_prime h0).mp hm

/-- The filter in the counterexample is irreducible in the Laurent ring. -/
theorem filterPoly_irreducible : Irreducible filterPoly := by
  rw [← ordinaryFilter_toLaurent]
  apply (toLaurent_prime_of_not_dvd_X ordinaryFilter_irreducible.prime ?_).irreducible
  intro hd
  have hle := natDegree_le_of_dvd hd (X_ne_zero : (X:ℤ[X]) ≠ 0)
  rw [natDegree_X] at hle
  have hz := coeff_eq_zero_of_natDegree_lt (show ordinaryFilter.natDegree < 2 by omega)
  norm_num [ordinaryFilter, coeff_add, coeff_sub, coeff_X, coeff_X_pow, coeff_mul] at hz

end LindEndpoints

namespace LindEndpoints

private lemma gaussian_mod_five (n : ℕ) : ∃ k l : ℤ,
    ((⟨3,4⟩:ℂ)^(n+1)).re = (5*k+3:ℤ) ∧
    ((⟨3,4⟩:ℂ)^(n+1)).im = (5*l+4:ℤ) := by
  induction n with
  | zero => exact ⟨0,0,by norm_num,by norm_num⟩
  | succ n ih =>
    obtain ⟨k,l,hk,hl⟩ := ih
    refine ⟨3*k-4*l-2,4*k+3*l+4,?_,?_⟩
    · rw [pow_succ, Complex.mul_re, hk,hl]; push_cast; ring
    · rw [pow_succ, Complex.mul_im, hk,hl]; push_cast; ring

private theorem root_power_ne_one (n : ℕ) (hn : 0 < n) :
    (⟨3/5,4/5⟩:ℂ)^n ≠ 1 := by
  obtain ⟨m,rfl⟩ := Nat.exists_eq_succ_of_ne_zero (Nat.ne_of_gt hn)
  intro h
  obtain ⟨k,_,hk,_⟩ := gaussian_mod_five m
  have he : (⟨3,4⟩:ℂ) = (5:ℂ)*(⟨3/5,4/5⟩:ℂ) := by
    apply Complex.ext <;> norm_num [Complex.mul_re, Complex.mul_im]
  rw [he,mul_pow,h,mul_one,
    show (5:ℂ)^(m+1) = ((5:ℝ)^(m+1):ℝ) by push_cast; rfl, Complex.ofReal_re] at hk
  have hi : (5:ℤ)^(m+1) = 5*k+3 := by exact_mod_cast hk
  rw [pow_succ] at hi
  omega

/-- The Laurent filter vanishes at the unit-circle point (3+4i)/5.
In one variable an irreducible polynomial is toral exactly when this locus
is nonempty. -/
theorem filter_nontorsion_unit_root : ∃ z : ℂˣ, ‖(z:ℂ)‖ = 1 ∧
    (∀ n : ℕ, 0 < n → (z:ℂ)^n ≠ 1) ∧
    LaurentPolynomial.eval₂ (Int.castRingHom ℂ) z filterPoly = 0 := by
  let a : ℂ := ⟨3/5,4/5⟩
  have ha : ‖a‖ = 1 := by
    have h : Complex.normSq a = 1 := by norm_num [a,Complex.normSq_apply]
    have hs := Complex.sq_norm a
    nlinarith [norm_nonneg a]
  have hn : a ≠ 0 := by intro h; simp [h] at ha
  let z := Units.mk0 a hn
  refine ⟨z,ha,root_power_ne_one,?_⟩
  simp only [filterPoly, map_add, LaurentPolynomial.single_eq_C_mul_T,
    LaurentPolynomial.eval₂_C_mul_T, zpow_zero, zpow_one, Units.val_one, mul_one]
  change ((5:ℤ):ℂ) + ((-6:ℤ):ℂ)*a + ((5:ℤ):ℂ)*a^2 = 0
  apply Complex.ext <;> norm_num [a, pow_two, Complex.mul_re, Complex.mul_im]

theorem filter_unit_root : ∃ z : ℂˣ, ‖(z:ℂ)‖ = 1 ∧
    LaurentPolynomial.eval₂ (Int.castRingHom ℂ) z filterPoly = 0 := by
  obtain ⟨z,hn,_,he⟩ := filter_nontorsion_unit_root
  exact ⟨z,hn,he⟩

end LindEndpoints

namespace LindEndpoints

/-- Every nonzero Laurent multiple of the quadratic has a coefficient
of absolute value at least five, already at its least exponent. -/
theorem bounded_multiple_eq_zero {g : LP} (hd : filterPoly ∣ g)
    (hh : ∀ i : ℤ, |g.coeff i| < 5) : g = 0 := by
  obtain ⟨b,rfl⟩ := hd
  by_cases hb : b.coeff.support.Nonempty
  · classical
    let m := b.coeff.support.min' hb
    have hm : m ∈ b.coeff.support := Finset.min'_mem _ _
    have below (j : ℤ) (hj : j < m) : b.coeff j = 0 := by
      by_contra h
      have := Finset.min'_le _ _ (Finsupp.mem_support_iff.mpr h)
      omega
    have hc := hh m
    rw [filter_coeff] at hc
    unfold convolution at hc
    rw [below (m-1) (by omega), below (m-2) (by omega)] at hc
    have hn := Finsupp.mem_support_iff.mp hm
    rw [abs_lt] at hc
    omega
  · have hz : b = 0 := by
      ext k
      by_contra h
      exact hb ⟨k,Finsupp.mem_support_iff.mpr (by simpa using h)⟩
    simp [hz]

/-- At heights below five, no nonempty pair of positively separated pieces
can give a multiple when added together. -/
theorem no_counterexample_below_five {p q : LP} (hp : p.coeff.support.Nonempty)
    (hp4 : ∀ n : ℤ, |p.coeff n| < 5) (hq4 : ∀ n : ℤ, |q.coeff n| < 5)
    (sep : ∀ i ∈ p.coeff.support, ∀ j ∈ q.coeff.support, 0 < |i-j|) :
    ¬ filterPoly ∣ p + q := by
  have disj (i : ℤ) (hi : i ∈ p.coeff.support) : q.coeff i = 0 := by
    by_contra h
    simpa using sep i hi i (Finsupp.mem_support_iff.mpr h)
  intro hd
  have hz : p+q = 0 := bounded_multiple_eq_zero hd (by
    intro i
    rw [AddMonoidAlgebra.coeff_add, Finsupp.add_apply]
    by_cases hi : i ∈ p.coeff.support
    · simpa [disj i hi] using hp4 i
    · simpa [Finsupp.notMem_support_iff.mp hi] using hq4 i)
  obtain ⟨i,hi⟩ := hp
  have he := congrArg (fun g : LP => g.coeff i) hz
  simp only [AddMonoidAlgebra.coeff_add, Finsupp.add_apply, disj i hi,
    add_zero, AddMonoidAlgebra.coeff_zero, Finsupp.zero_apply] at he
  exact Finsupp.mem_support_iff.mp hi he

end LindEndpoints

namespace LindEndpoints

/-- The one-dimensional gap property, with the two finite supports as sets. -/
def GapProperty (f : LP) : Prop :=
  ∀ H : ℕ, 1 ≤ H → ∃ M : ℝ, ∀ p q : LP,
    p.coeff.support.Nonempty → q.coeff.support.Nonempty →
    (∀ n : ℤ, |p.coeff n| ≤ (H:ℤ)) → (∀ n : ℤ, |q.coeff n| ≤ (H:ℤ)) →
    (∀ i ∈ p.coeff.support, ∀ j ∈ q.coeff.support, M < (|i-j|:ℤ)) →
    f ∣ p+q → f ∣ p ∧ f ∣ q

/-- The coefficient bound five is exact at every nonnegative integer gap. -/
theorem counterexample_height_iff (H : ℤ) (N : ℕ) :
    FailsAt filterPoly H N ↔ 5 ≤ H := by
  constructor
  · rintro ⟨p,q,hp,_,hph,hqh,hs,hd,_⟩
    by_contra! hH
    apply no_counterexample_below_five hp (fun n => (hph n).trans_lt hH)
      (fun n => (hqh n).trans_lt hH) ?_ hd
    intro i hi j hj
    have := hs i hi j hj
    omega
  · intro hH
    obtain ⟨p,q,hp,hq,hph,hqh,hs,hd⟩ := counterexamples N
    exact ⟨p,q,hp,hq,fun n => (hph n).trans hH,
      fun n => (hqh n).trans hH,hs,hd⟩

/-- Lind–Schmidt Question 5.1 has a negative answer even if the irreducible
toral divisor has a unit-circle root which is not a root of unity. -/
theorem toral_gap_counterexample :
    Irreducible filterPoly ∧
    (∃ z : ℂˣ, ‖(z:ℂ)‖ = 1 ∧ (∀ n : ℕ, 0 < n → (z:ℂ)^n ≠ 1) ∧
      LaurentPolynomial.eval₂ (Int.castRingHom ℂ) z filterPoly = 0) ∧
    ¬ GapProperty filterPoly := by
  refine ⟨filterPoly_irreducible, filter_nontorsion_unit_root, ?_⟩
  intro h
  obtain ⟨M, hM⟩ := h 5 (by decide)
  obtain ⟨p,q,hp,hq,hph,hqh,hs,hd,hp',_⟩ := counterexamples_real M
  exact hp' (hM p q hp hq hph hqh hs hd).1

end LindEndpoints

#print axioms LindEndpoints.toral_gap_counterexample
#print axioms LindEndpoints.counterexample_height_iff
