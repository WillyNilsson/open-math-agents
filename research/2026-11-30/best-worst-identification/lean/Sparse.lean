import Mathlib.Data.Real.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset

/-! Identification from first and second binary marginals. The three observed
cells are selected by two binary tests A,B whose joint-true cell has zero mass
in the reference model. On the remaining cells, every extra bit has its full
cellwise first moment fixed by three observable probabilities. -/
namespace SparseChoice

open Finset

variable {α : Type*} [Fintype α]

def expect (p f : α → ℝ) : ℝ := ∑ t, p t * f t

def bit (f : α → Bool) (x : α) : ℝ := if f x then 1 else 0

def prodBit (f g : α → Bool) (x : α) : ℝ := bit f x * bit g x

structure Agreement (F : Set (α → Bool)) (p q : α → ℝ) : Prop where
  total : (∑ t, p t) = ∑ t, q t
  one : ∀ f ∈ F, expect p (bit f) = expect q (bit f)
  two : ∀ f ∈ F, ∀ g ∈ F, expect p (prodBit f g) = expect q (prodBit f g)

omit [Fintype α] in
private theorem bit_nonneg (f : α → Bool) (x : α) : 0 ≤ bit f x := by
  unfold bit
  split <;> norm_num

private theorem isolate (p q f : α → ℝ) (x : α)
    (hp : ∀ z, 0 ≤ p z) (hf : ∀ z, 0 ≤ f z)
    (hx : f x = 1) (hq : ∀ z, q z * f z = 0)
    (h : expect p f = expect q f) : p x = 0 := by
  have hz : expect q f = 0 := by simp [expect, hq]
  have hh : p x * f x ≤ expect p f :=
    Finset.single_le_sum (fun z (_ : z ∈ (Finset.univ : Finset α)) => mul_nonneg (hp z) (hf z))
      (Finset.mem_univ x)
  rw [h, hz, hx, mul_one] at hh
  exact le_antisymm hh (hp x)

/-- The fourth-cell correction guarantees a globally nonnegative quadratic
with value one at a point in the double-false cell whose extra bit is true. -/
def outside (A B C : α → Bool) (z : α) : ℝ :=
  bit C z - prodBit A C z - prodBit B C z + prodBit A B z

omit [Fintype α] in
theorem outside_nonneg (A B C : α → Bool) (z : α) : 0 ≤ outside A B C z := by
  cases ha : A z <;> cases hb : B z <;> cases hc : C z <;>
    norm_num [outside, prodBit, bit, ha, hb, hc]

private theorem outside_expect (p : α → ℝ) (A B C : α → Bool) :
   expect p (outside A B C) = expect p (bit C) - expect p (prodBit A C) -
     expect p (prodBit B C) + expect p (prodBit A B) := by
   simp [expect, outside, mul_add, mul_sub, Finset.sum_add_distrib, Finset.sum_sub_distrib]

private theorem feature_value (p : α → ℝ) (f : α → Bool) (a : α)
    (ha : f a = true) (h : ∀ z, z ≠ a → f z = true → p z = 0) :
    expect p (bit f) = p a := by
  classical
  unfold expect
  rw [Finset.sum_eq_single a]
  · simp [bit, ha]
  · intro x hx hxa
    cases hfx : f x
    · simp [bit, hfx]
    · simp [h x hxa hfx]
  · simp

/-- The three distinguished types can be arbitrary elements of an arbitrary
finite population space. Complemented tests may be included directly in F. -/
theorem identify_three_cells {F : Set (α → Bool)} {p q : α → ℝ}
    (hp : ∀ z, 0 ≤ p z) (h : Agreement F p q)
    (sep : ∀ x y : α, x ≠ y → ∃ C ∈ F, C x = true ∧ C y = false)
    (a b c : α) (supp : ∀ z, z ≠ a → z ≠ b → z ≠ c → q z = 0)
    {A B : α → Bool} (hA : A ∈ F) (hB : B ∈ F)
    (Aa : A a = true) (Ab : A b = false) (Ac : A c = false)
    (Ba : B a = false) (Bb : B b = true) (Bc : B c = false) : p = q := by
  classical
  have vanish (z : α) (za : z ≠ a) (zb : z ≠ b) (zc : z ≠ c) : p z = 0 := by
    have reduce (g : α → ℝ) (ga : g a = 0) (gb : g b = 0) (gc : g c = 0) :
        ∀ y, q y * g y = 0 := by
      intro y
      by_cases hya : y = a
      · simp [hya,ga]
      by_cases hyb : y = b
      · simp [hyb,gb]
      by_cases hyc : y = c
      · simp [hyc,gc]
      simp [supp y hya hyb hyc]
    cases haz : A z
    · cases hbz : B z
      · obtain ⟨C,hC,Cz,Cc⟩ := sep z c zc
        apply isolate p q (outside A B C) z hp (outside_nonneg A B C)
        · simp [outside, prodBit, bit, haz, hbz, Cz]
        · apply reduce
          · simp [outside, prodBit, bit, Aa, Ba]
          · simp [outside, prodBit, bit, Ab, Bb]
          · simp [outside, prodBit, bit, Ac, Bc, Cc]
        · rw [outside_expect,outside_expect,h.one C hC,h.two A hA C hC,
              h.two B hB C hC,h.two A hA B hB]
      · obtain ⟨C,hC,Cz,Cb⟩ := sep z b zb
        apply isolate p q (prodBit B C) z hp
          (fun y => mul_nonneg (bit_nonneg B y) (bit_nonneg C y))
        · simp [prodBit, bit, hbz, Cz]
        · exact reduce _ (by simp [prodBit,bit,Ba]) (by simp [prodBit,bit,Cb])
             (by simp [prodBit,bit,Bc])
        · exact h.two B hB C hC
    · obtain ⟨C,hC,Cz,Ca⟩ := sep z a za
      apply isolate p q (prodBit A C) z hp
        (fun y => mul_nonneg (bit_nonneg A y) (bit_nonneg C y))
      · simp [prodBit, bit, haz, Cz]
      · exact reduce _ (by simp [prodBit,bit,Ca]) (by simp [prodBit,bit,Ab])
           (by simp [prodBit,bit,Ac])
      · exact h.two A hA C hC
  have as_value (w : α → ℝ) (hw : ∀ z, z ≠ a → z ≠ b → z ≠ c → w z = 0) :
      expect w (bit A) = w a := by
    apply feature_value w A a Aa
    intro z za hz
    apply hw z za <;> rintro rfl <;> simp_all
  have bs_value (w : α → ℝ) (hw : ∀ z, z ≠ a → z ≠ b → z ≠ c → w z = 0) :
      expect w (bit B) = w b := by
    apply feature_value w B b Bb
    intro z zb hz
    apply hw z _ zb <;> rintro rfl <;> simp_all
  have eqA : p a = q a := by rw [← as_value p vanish, ← as_value q supp]; exact h.one A hA
  have eqB : p b = q b := by rw [← bs_value p vanish, ← bs_value q supp]; exact h.one B hB
  have away (z : α) (hz : z ≠ c) : p z = q z := by
    by_cases za : z = a
    · simpa [za] using eqA
    by_cases zb : z = b
    · simpa [zb] using eqB
    rw [vanish z za zb hz, supp z za zb hz]
  have total_diff : (∑ z, (p z - q z)) = 0 := by rw [Finset.sum_sub_distrib,h.total,sub_self]
  have eqC : p c = q c := by
    rw [Finset.sum_eq_single c] at total_diff
    · exact sub_eq_zero.mp total_diff
    · intro z hz hzc; simp [away z hzc]
    · simp
  funext z
  by_cases hzc : z = c
  · simpa [hzc] using eqC
  · exact away z hzc



def flip (f : α → Bool) : α → Bool := fun z => !f z

omit [Fintype α] in
@[simp] theorem flip_flip (f : α → Bool) : flip (flip f) = f := by
  funext z
  simp [flip]

omit [Fintype α] in
@[simp] theorem bit_flip (f : α → Bool) (z : α) : bit (flip f) z = 1 - bit f z := by
  cases h : f z <;> norm_num [flip, bit, h]

private theorem eq_at_last {p q : α → ℝ} (hs : (∑ z, p z) = ∑ z, q z) (a : α)
    (hz : ∀ z, z ≠ a → p z = q z) : p a = q a := by
  classical
  have ht : (∑ z, (p z - q z)) = 0 := by rw [Finset.sum_sub_distrib,hs,sub_self]
  rw [Finset.sum_eq_single a] at ht
  · exact sub_eq_zero.mp ht
  · intro z _ za; simp [hz z za]
  · simp

private theorem identify_one {F : Set (α → Bool)} {p q : α → ℝ}
    (hp : ∀ z, 0 ≤ p z) (h : Agreement F p q)
    (sep : ∀ x y : α, x ≠ y → ∃ C ∈ F, C x = true ∧ C y = false)
    (a : α) (supp : ∀ z, z ≠ a → q z = 0) : p = q := by
  have away (z : α) (hz : z ≠ a) : p z = q z := by
    rw [supp z hz]
    obtain ⟨C,hC,Cz,Ca⟩ := sep z a hz
    apply isolate p q (bit C) z hp (bit_nonneg C)
    · simp [bit,Cz]
    · intro y
      by_cases ya : y = a
      · simp [bit,ya,Ca]
      · simp [supp y ya]
    · exact h.one C hC
  funext z
  by_cases hz : z = a
  · subst z; exact eq_at_last h.total a away
  · exact away z hz

private theorem identify_two {F : Set (α → Bool)} {p q : α → ℝ}
    (hp : ∀ z, 0 ≤ p z) (h : Agreement F p q)
    (sep : ∀ x y : α, x ≠ y → ∃ C ∈ F, C x = true ∧ C y = false)
    (closed : ∀ f ∈ F, flip f ∈ F)
    (a b : α) (ab : a ≠ b) (supp : ∀ z, z ≠ a → z ≠ b → q z = 0) : p = q := by
  obtain ⟨A,hA,Aa,Ab⟩ := sep a b ab
  have vanish (z : α) (za : z ≠ a) (zb : z ≠ b) : p z = 0 := by
    have reduce (g : α → ℝ) (ga : g a = 0) (gb : g b = 0) : ∀ y, q y * g y = 0 := by
      intro y
      by_cases ya : y = a
      · simp [ya, ga]
      by_cases yb : y = b
      · simp [yb, gb]
      simp [supp y ya yb]
    cases Az : A z
    · obtain ⟨C,hC,Cz,Cb⟩ := sep z b zb
      apply isolate p q (prodBit (flip A) C) z hp
        (fun y => mul_nonneg (bit_nonneg _ y) (bit_nonneg _ y))
      · simp [prodBit,bit,flip,Az,Cz]
      · exact reduce _ (by simp [prodBit,bit,flip,Aa]) (by simp [prodBit,bit,Cb])
      · exact h.two _ (closed A hA) _ hC
    · obtain ⟨C,hC,Cz,Ca⟩ := sep z a za
      apply isolate p q (prodBit A C) z hp
        (fun y => mul_nonneg (bit_nonneg _ y) (bit_nonneg _ y))
      · simp [prodBit,bit,Az,Cz]
      · exact reduce _ (by simp [prodBit,bit,Ca]) (by simp [prodBit,bit,Ab])
      · exact h.two _ hA _ hC
  have proj (w : α → ℝ) (hw : ∀ z, z ≠ a → z ≠ b → w z = 0) : expect w (bit A) = w a := by
    apply feature_value w A a Aa
    intro z za Az
    apply hw z za
    rintro rfl
    simp_all
  have eqA : p a = q a := by rw [←proj p vanish,←proj q supp]; exact h.one _ hA
  have away (z : α) (zb : z ≠ b) : p z = q z := by
    by_cases za : z = a
    · simpa [za] using eqA
    · rw [vanish z za zb,supp z za zb]
  funext z
  by_cases zb : z = b
  · subst z; exact eq_at_last h.total b away
  · exact away z zb

private theorem distinguish_three {F : Set (α → Bool)} {p q : α → ℝ}
    (hp : ∀ z, 0 ≤ p z) (h : Agreement F p q)
    (sep : ∀ x y : α, x ≠ y → ∃ C ∈ F, C x = true ∧ C y = false)
    (closed : ∀ f ∈ F, flip f ∈ F) (a b c : α)
    (ab : a ≠ b) (ac : a ≠ c) (bc : b ≠ c)
    (supp : ∀ z, z ≠ a → z ≠ b → z ≠ c → q z = 0) : p = q := by
  have isolated (u v w : α) (vw : v ≠ w)
      (H : ∀ z, z ≠ u → z ≠ v → z ≠ w → q z = 0)
      (A : α → Bool) (hA : A ∈ F) (Au : A u = true) (Av : A v = false) (Aw : A w = false) :
      p = q := by
    obtain ⟨B,hB,Bv,Bw⟩ := sep v w vw
    cases Bu : B u
    · exact identify_three_cells hp h sep u v w H hA hB Au Av Aw Bu Bv Bw
    · exact identify_three_cells hp h sep u w v (fun z zu zw zv => H z zu zv zw)
        hA (closed B hB) Au Aw Av (by simp [flip,Bu]) (by simp [flip,Bw]) (by simp [flip,Bv])
  obtain ⟨A,hA,Aa,Ab⟩ := sep a b ab
  cases Ac : A c
  · exact isolated a b c bc supp A hA Aa Ab Ac
  · exact isolated b a c ac (fun z zb za zc => supp z za zb zc) (flip A) (closed A hA)
      (by simp [flip,Ab]) (by simp [flip,Aa]) (by simp [flip,Ac])

/-- Adjoin either polarity of every feature. The two identities below show
that this uses only the supplied raw moments and total mass. -/
def both (F : Set (α → Bool)) : Set (α → Bool) :=
  {f | f ∈ F ∨ ∃ g ∈ F, f = flip g}

private theorem flip_one (p : α → ℝ) (f : α → Bool) :
    expect p (bit (flip f)) = (∑ z, p z) - expect p (bit f) := by
  simp [expect,mul_sub,Finset.sum_sub_distrib]

private theorem flip_left (p : α → ℝ) (f g : α → Bool) :
    expect p (prodBit (flip f) g) = expect p (bit g) - expect p (prodBit f g) := by
  simp [expect,prodBit,sub_mul,mul_sub,Finset.sum_sub_distrib]

private theorem flip_right (p : α → ℝ) (f g : α → Bool) :
    expect p (prodBit f (flip g)) = expect p (bit f) - expect p (prodBit f g) := by
  simp [expect,prodBit,mul_sub,Finset.sum_sub_distrib]

private theorem agreement_both {F : Set (α → Bool)} {p q : α → ℝ}
    (h : Agreement F p q) : Agreement (both F) p q := by
  refine ⟨h.total, ?_, ?_⟩
  · intro f hf
    rcases hf with hf | ⟨g,hg,rfl⟩
    · exact h.one f hf
    · rw [flip_one,flip_one,h.total,h.one g hg]
  · intro f hf g hg
    rcases hf with hf | ⟨a,ha,rfl⟩ <;> rcases hg with hg | ⟨b,hb,rfl⟩
    · exact h.two f hf g hg
    · rw [flip_right,flip_right,h.one f hf,h.two f hf b hb]
    · rw [flip_left,flip_left,h.one g hg,h.two a ha g hg]
    · rw [flip_left,flip_left,flip_right,flip_right,flip_one,flip_one,h.total,
          h.one a ha,h.one b hb,h.two a ha b hb]

/-- A distribution supported on at most three states is the only nonnegative
distribution with its mass and its single and joint binary moments. No
support-size restriction is imposed on the competitor p. -/
theorem identify_sparse {F : Set (α → Bool)} {p q : α → ℝ}
    (hp : ∀ z, 0 ≤ p z) (h : Agreement F p q)
    (sep : ∀ x y : α, x ≠ y → ∃ f ∈ F, f x ≠ f y)
    (S : Finset α) (hS : S.card ≤ 3) (outsideS : ∀ z, z ∉ S → q z = 0) : p = q := by
  classical
  have h' := agreement_both h
  have sep' (x y : α) (xy : x ≠ y) : ∃ f ∈ both F, f x = true ∧ f y = false := by
    obtain ⟨f,hf,hxy⟩ := sep x y xy
    cases fx : f x <;> cases fy : f y
    · simp_all
    · exact ⟨flip f,Or.inr ⟨f,hf,rfl⟩,by simp [flip,fx],by simp [flip,fy]⟩
    · exact ⟨f,Or.inl hf,fx,fy⟩
    · simp_all
  have closed (f : α → Bool) (hf : f ∈ both F) : flip f ∈ both F := by
    rcases hf with hf | ⟨g,hg,rfl⟩
    · exact Or.inr ⟨f,hf,rfl⟩
    · rw [flip_flip]
      exact Or.inl hg
  have cases_card : S.card = 0 ∨ S.card = 1 ∨ S.card = 2 ∨ S.card = 3 := by omega
  rcases cases_card with hs | hs | hs | hs
  · have hq (z : α) : q z = 0 := by apply outsideS; simp [Finset.card_eq_zero.mp hs]
    funext z
    rw [hq z]
    have hz : p z ≤ ∑ i, p i := Finset.single_le_sum (fun x _ => hp x) (Finset.mem_univ z)
    rw [h.total] at hz
    simpa [hq] using le_antisymm (by simpa [hq] using hz) (hp z)
  · obtain ⟨a,rfl⟩ := Finset.card_eq_one.mp hs
    exact identify_one hp h' sep' a (fun z za => outsideS z (by simp [za]))
  · obtain ⟨a,b,ab,rfl⟩ := Finset.card_eq_two.mp hs
    exact identify_two hp h' sep' closed a b ab (fun z za zb => outsideS z (by simp [za,zb]))
  · obtain ⟨a,b,c,ab,ac,bc,rfl⟩ := Finset.card_eq_three.mp hs
    exact distinguish_three hp h' sep' closed a b c ab ac bc
      (fun z za zb zc => outsideS z (by simp [za,zb,zc]))

#print axioms identify_sparse
end SparseChoice
