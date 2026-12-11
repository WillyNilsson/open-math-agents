import Mathlib
import FCCGramBridge

/-!
Real-vector bridges for the FCC Gram enumeration.

This module works with actual triples of real coordinates. It proves the
Gram determinant identity, the adjugate quadratic identity for a real root,
the integer inner-product range, injectivity of inner-product coordinates,
and the determinant-four conclusion for twelve distinct real roots.

The final theorem assumes an independent normalized basis and integer
inner products. The off-diagonal range {-1,0,1} is proved from those
assumptions. Deriving the perfect-star distance constraints, the FCC
isometry, propagation and crystallization is outside this module.
-/

set_option maxRecDepth 1000000
set_option maxHeartbeats 0

namespace PC6135

abbrev RealTriple := ℝ × ℝ × ℝ

def realDot (u v : RealTriple) : ℝ :=
  u.1*v.1 + u.2.1*v.2.1 + u.2.2*v.2.2

def realNormSq (u : RealTriple) : ℝ := realDot u u

def realAdd (u v : RealTriple) : RealTriple :=
  (u.1+v.1, u.2.1+v.2.1, u.2.2+v.2.2)

def realSub (u v : RealTriple) : RealTriple :=
  (u.1-v.1, u.2.1-v.2.1, u.2.2-v.2.2)

def realDet (u v w : RealTriple) : ℝ :=
  u.1*(v.2.1*w.2.2-v.2.2*w.2.1) -
  u.2.1*(v.1*w.2.2-v.2.2*w.1) +
  u.2.2*(v.1*w.2.1-v.2.1*w.1)

theorem real_norm_nonnegative (u : RealTriple) : 0 ≤ realNormSq u := by
  rcases u with ⟨x,y,z⟩
  dsimp [realNormSq, realDot]
  nlinarith [sq_nonneg x, sq_nonneg y, sq_nonneg z]

theorem real_norm_add (u v : RealTriple) :
    realNormSq (realAdd u v) = realNormSq u + realNormSq v + 2*realDot u v := by
  rcases u with ⟨x,y,z⟩
  rcases v with ⟨a,b,c⟩
  simp only [realNormSq, realDot, realAdd]
  ring

theorem real_norm_sub (u v : RealTriple) :
    realNormSq (realSub u v) = realNormSq u + realNormSq v - 2*realDot u v := by
  rcases u with ⟨x,y,z⟩
  rcases v with ⟨a,b,c⟩
  simp only [realNormSq, realDot, realSub]
  ring

theorem real_gram_determinant (a b c : RealTriple) :
    realNormSq a*realNormSq b*realNormSq c +
      2*realDot a b*realDot a c*realDot b c -
      realNormSq a*realDot b c*realDot b c -
      realNormSq b*realDot a c*realDot a c -
      realNormSq c*realDot a b*realDot a b =
    (realDet a b c)^2 := by
  rcases a with ⟨a₁,a₂,a₃⟩
  rcases b with ⟨b₁,b₂,b₃⟩
  rcases c with ⟨c₁,c₂,c₃⟩
  simp only [realNormSq, realDot, realDet]
  ring

theorem real_gram_adjugate_identity (a b c v : RealTriple) :
    (realNormSq b*realNormSq c-realDot b c*realDot b c)*realDot a v*realDot a v +
    (realNormSq a*realNormSq c-realDot a c*realDot a c)*realDot b v*realDot b v +
    (realNormSq a*realNormSq b-realDot a b*realDot a b)*realDot c v*realDot c v +
    2*(realDot a c*realDot b c-realDot a b*realNormSq c)*realDot a v*realDot b v +
    2*(realDot a b*realDot b c-realDot a c*realNormSq b)*realDot a v*realDot c v +
    2*(realDot a b*realDot a c-realDot b c*realNormSq a)*realDot b v*realDot c v =
    realNormSq v *
      (realNormSq a*realNormSq b*realNormSq c +
       2*realDot a b*realDot a c*realDot b c -
       realNormSq a*realDot b c*realDot b c -
       realNormSq b*realDot a c*realDot a c -
       realNormSq c*realDot a b*realDot a b) := by
  rcases a with ⟨a₁,a₂,a₃⟩
  rcases b with ⟨b₁,b₂,b₃⟩
  rcases c with ⟨c₁,c₂,c₃⟩
  rcases v with ⟨v₁,v₂,v₃⟩
  simp only [realNormSq, realDot]
  ring

theorem real_gramDet_eq_square (a b c : RealTriple) (t : Triple)
    (ha : realNormSq a = 2) (hb : realNormSq b = 2) (hc : realNormSq c = 2)
    (hp : realDot a b = (t.1 : ℝ))
    (hq : realDot a c = (t.2.1 : ℝ))
    (hr : realDot b c = (t.2.2 : ℝ)) :
    (gramDet t : ℝ) = (realDet a b c)^2 := by
  have h := real_gram_determinant a b c
  rw [ha,hb,hc,hp,hq,hr] at h
  rcases t with ⟨p,q,r⟩
  simp only [gramDet]
  push_cast
  nlinarith only [h]

theorem real_root_code_equation (a b c v : RealTriple) (t k : Triple)
    (ha : realNormSq a = 2) (hb : realNormSq b = 2)
    (hc : realNormSq c = 2) (hv : realNormSq v = 2)
    (hp : realDot a b = (t.1 : ℝ))
    (hq : realDot a c = (t.2.1 : ℝ))
    (hr : realDot b c = (t.2.2 : ℝ))
    (hx : realDot a v = (k.1 : ℝ))
    (hy : realDot b v = (k.2.1 : ℝ))
    (hz : realDot c v = (k.2.2 : ℝ)) :
    adjQuadratic t k = 2*gramDet t := by
  have h := real_gram_adjugate_identity a b c v
  rw [ha,hb,hc,hv,hp,hq,hr,hx,hy,hz] at h
  have hreal : (adjQuadratic t k : ℝ) = 2*(gramDet t : ℝ) := by
    rcases t with ⟨p,q,r⟩
    rcases k with ⟨x,y,z⟩
    simp only [adjQuadratic, gramDet]
    push_cast
    nlinarith only [h]
  exact_mod_cast hreal

theorem real_integer_inner_range (a v : RealTriple) (k : ℤ)
    (ha : realNormSq a = 2) (hv : realNormSq v = 2)
    (hk : realDot a v = (k : ℝ)) :
    k ∈ ([-2,-1,0,1,2] : List ℤ) := by
  have hm := real_norm_nonnegative (realSub a v)
  have hp := real_norm_nonnegative (realAdd a v)
  rw [real_norm_sub,ha,hv,hk] at hm
  rw [real_norm_add,ha,hv,hk] at hp
  have hloR : (-2 : ℝ) ≤ (k : ℝ) := by linarith
  have hhiR : (k : ℝ) ≤ 2 := by linarith
  have hlo : -2 ≤ k := by exact_mod_cast hloR
  have hhi : k ≤ 2 := by exact_mod_cast hhiR
  simp only [List.mem_cons, List.mem_singleton]
  omega

theorem positive_inner_inputs_are_gram_inputs :
    (innerInputs.all fun t =>
      decide (gramDet t ≤ 0) || decide (t ∈ gramInputs)) = true := by decide

theorem real_independent_basis_mem_gramInputs (a b c : RealTriple) (t : Triple)
    (ha : realNormSq a = 2) (hb : realNormSq b = 2) (hc : realNormSq c = 2)
    (hp : realDot a b = (t.1 : ℝ))
    (hq : realDot a c = (t.2.1 : ℝ))
    (hr : realDot b c = (t.2.2 : ℝ))
    (hd : realDet a b c ≠ 0) : t ∈ gramInputs := by
  have hpe := real_integer_inner_range a b t.1 ha hb hp
  have hqe := real_integer_inner_range a c t.2.1 ha hc hq
  have hre := real_integer_inner_range b c t.2.2 hb hc hr
  have hin : t ∈ innerInputs := by
    rcases t with ⟨p,q,r⟩
    simp only [innerInputs, triples, List.mem_flatMap, List.mem_map]
    exact ⟨p,hpe,q,hqe,r,hre,rfl⟩
  have hgram := real_gramDet_eq_square a b c t ha hb hc hp hq hr
  have hposR : (0 : ℝ) < (gramDet t : ℝ) := by
    rw [hgram]
    exact sq_pos_of_ne_zero hd
  have hpos : 0 < gramDet t := by exact_mod_cast hposR
  have hall := List.all_eq_true.mp positive_inner_inputs_are_gram_inputs t hin
  have hcase : gramDet t ≤ 0 ∨ t ∈ gramInputs := by simpa using hall
  rcases hcase with hbad | hgood
  · omega
  · exact hgood

def realRootCandidates (t : Triple) : Finset Triple :=
  (innerInputs.filter fun k => adjQuadratic t k == 2*gramDet t).toFinset

theorem real_root_mem_candidates (a b c v : RealTriple) (t k : Triple)
    (ha : realNormSq a = 2) (hb : realNormSq b = 2)
    (hc : realNormSq c = 2) (hv : realNormSq v = 2)
    (hp : realDot a b = (t.1 : ℝ))
    (hq : realDot a c = (t.2.1 : ℝ))
    (hr : realDot b c = (t.2.2 : ℝ))
    (hx : realDot a v = (k.1 : ℝ))
    (hy : realDot b v = (k.2.1 : ℝ))
    (hz : realDot c v = (k.2.2 : ℝ)) :
    k ∈ realRootCandidates t := by
  have hxe := real_integer_inner_range a v k.1 ha hv hx
  have hye := real_integer_inner_range b v k.2.1 hb hv hy
  have hze := real_integer_inner_range c v k.2.2 hc hv hz
  have hin : k ∈ innerInputs := by
    rcases k with ⟨x,y,z⟩
    simp only [innerInputs, triples, List.mem_flatMap, List.mem_map]
    exact ⟨x,hxe,y,hye,z,hze,rfl⟩
  have heq := real_root_code_equation a b c v t k ha hb hc hv hp hq hr hx hy hz
  simp only [realRootCandidates, List.mem_toFinset, List.mem_filter, beq_iff_eq]
  exact ⟨hin,heq⟩

theorem real_cramer_coordinates (a b c v : RealTriple) :
    ((b.2.1*c.2.2-b.2.2*c.2.1)*realDot a v +
      (a.2.2*c.2.1-a.2.1*c.2.2)*realDot b v +
      (a.2.1*b.2.2-a.2.2*b.2.1)*realDot c v = realDet a b c*v.1) ∧
    ((b.2.2*c.1-b.1*c.2.2)*realDot a v +
      (a.1*c.2.2-a.2.2*c.1)*realDot b v +
      (a.2.2*b.1-a.1*b.2.2)*realDot c v = realDet a b c*v.2.1) ∧
    ((b.1*c.2.1-b.2.1*c.1)*realDot a v +
      (a.2.1*c.1-a.1*c.2.1)*realDot b v +
      (a.1*b.2.1-a.2.1*b.1)*realDot c v = realDet a b c*v.2.2) := by
  rcases a with ⟨a₁,a₂,a₃⟩
  rcases b with ⟨b₁,b₂,b₃⟩
  rcases c with ⟨c₁,c₂,c₃⟩
  rcases v with ⟨v₁,v₂,v₃⟩
  simp only [realDot, realDet]
  constructor
  · ring
  constructor <;> ring

theorem real_inner_coordinates_injective (a b c u v : RealTriple)
    (hd : realDet a b c ≠ 0)
    (hx : realDot a u = realDot a v)
    (hy : realDot b u = realDot b v)
    (hz : realDot c u = realDot c v) : u = v := by
  have hu := real_cramer_coordinates a b c u
  have hv := real_cramer_coordinates a b c v
  rw [hx,hy,hz] at hu
  have h₁ : u.1 = v.1 := mul_left_cancel₀ hd (hu.1.symm.trans hv.1)
  have h₂ : u.2.1 = v.2.1 := mul_left_cancel₀ hd (hu.2.1.symm.trans hv.2.1)
  have h₃ : u.2.2 = v.2.2 := mul_left_cancel₀ hd (hu.2.2.symm.trans hv.2.2)
  exact Prod.ext h₁ (Prod.ext h₂ h₃)

theorem real_candidate_card_table :
    (positiveCases.all fun t =>
      (gramDet t == 4 && (realRootCandidates t).card == 12) ||
      (gramDet t == 6 && (realRootCandidates t).card == 8) ||
      (gramDet t == 8 && (realRootCandidates t).card == 6)) = true := by decide

theorem twelve_codes_force_det_four (t : Triple)
    (ht : t ∈ gramInputs) (hpos : 0 < gramDet t)
    (k : Fin 12 → Triple) (hk : Function.Injective k)
    (hmem : ∀ i, k i ∈ realRootCandidates t) : gramDet t = 4 := by
  let f : Fin 12 → ↥(realRootCandidates t) := fun i => ⟨k i,hmem i⟩
  have hf : Function.Injective f := by
    intro i j h
    apply hk
    exact congrArg Subtype.val h
  have hcard : 12 ≤ (realRootCandidates t).card := by
    simpa only [Fintype.card_fin, Fintype.card_coe] using Fintype.card_le_of_injective f hf
  have htpos : t ∈ positiveCases := by
    apply List.mem_filter.mpr
    exact ⟨ht,by simpa using hpos⟩
  have table := List.all_eq_true.mp real_candidate_card_table t htpos
  have table' : (gramDet t = 4 ∧ (realRootCandidates t).card = 12) ∨
      (gramDet t = 6 ∧ (realRootCandidates t).card = 8) ∨
      (gramDet t = 8 ∧ (realRootCandidates t).card = 6) := by
    simpa only [Bool.or_eq_true, Bool.and_eq_true, beq_iff_eq, or_assoc] using table
  rcases table' with h | h | h
  · exact h.1
  · omega
  · omega

theorem twelve_real_roots_force_det_four
    (a b c : RealTriple) (t : Triple)
    (ha : realNormSq a = 2) (hb : realNormSq b = 2) (hc : realNormSq c = 2)
    (hp : realDot a b = (t.1 : ℝ))
    (hq : realDot a c = (t.2.1 : ℝ))
    (hr : realDot b c = (t.2.2 : ℝ))
    (hd : realDet a b c ≠ 0)
    (v : Fin 12 → RealTriple) (hv : Function.Injective v)
    (hnorm : ∀ i, realNormSq (v i) = 2)
    (k : Fin 12 → Triple)
    (hx : ∀ i, realDot a (v i) = ((k i).1 : ℝ))
    (hy : ∀ i, realDot b (v i) = ((k i).2.1 : ℝ))
    (hz : ∀ i, realDot c (v i) = ((k i).2.2 : ℝ)) :
    gramDet t = 4 := by
  have ht := real_independent_basis_mem_gramInputs a b c t ha hb hc hp hq hr hd
  have hgram := real_gramDet_eq_square a b c t ha hb hc hp hq hr
  have hposR : (0 : ℝ) < (gramDet t : ℝ) := by
    rw [hgram]
    exact sq_pos_of_ne_zero hd
  have hpos : 0 < gramDet t := by exact_mod_cast hposR
  have hkinj : Function.Injective k := by
    intro i j hij
    apply hv
    apply real_inner_coordinates_injective a b c (v i) (v j) hd
    · rw [hx i,hx j,hij]
    · rw [hy i,hy j,hij]
    · rw [hz i,hz j,hij]
  apply twelve_codes_force_det_four t ht hpos k hkinj
  intro i
  exact real_root_mem_candidates a b c (v i) t (k i)
    ha hb hc (hnorm i) hp hq hr (hx i) (hy i) (hz i)

end PC6135
