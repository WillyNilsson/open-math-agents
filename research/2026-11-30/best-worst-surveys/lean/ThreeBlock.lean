import Std

/-! A finite integer triangle contraction and an exact decoding criterion.
    The three lists can for example enumerate the orders of three blocks.
    Duplicates count with multiplicity. No condition on the lists is required
    for contraction; the maximum theorem assumes a maximizing triple exists. -/
namespace BestWorstChoice.ThreeBlock

universe u v w
variable {α : Type u} {β : Type v} {γ : Type w}

def total (xs : List α) (f : α → Nat) : Nat :=
  match xs with
  | [] => 0
  | a :: as => f a + total as f

private theorem total_congr (xs : List α) {f g : α → Nat}
    (h : ∀ x, f x = g x) : total xs f = total xs g := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [total, h, ih]

private theorem total_add (xs : List α) (f g : α → Nat) :
    total xs (fun x => f x + g x) = total xs f + total xs g := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp only [total, ih]; omega

private theorem total_zero (xs : List α) : total xs (fun _ => 0) = 0 := by
  induction xs with
  | nil => rfl
  | cons x xs h => simp [total,h]

private theorem total_mul_right (xs : List α) (f : α → Nat) (c : Nat) :
    total xs (fun x => f x * c) = total xs f * c := by
  induction xs with
  | nil => simp [total]
  | cons x xs ih => simp only [total, Nat.add_mul, ih]

private theorem total_swap (xs : List α) (ys : List β) (f : α → β → Nat) :
    total xs (fun x => total ys (f x)) = total ys (fun y => total xs (fun x => f x y)) := by
  induction xs with
  | nil => simp [total, total_zero]
  | cons x xs ih => simp only [total, total_add, ih]

def score (a : α → β → Nat) (b : β → γ → Nat) (c : γ → α → Nat)
    (x : α) (y : β) (z : γ) : Nat := a x y + b y z + c z x

def contraction (xs : List α) (ys : List β) (zs : List γ) (base : Nat)
    (a : α → β → Nat) (b : β → γ → Nat) (c : γ → α → Nat) : Nat :=
  total xs fun x => total zs fun z =>
    (total ys fun y => base ^ a x y * base ^ b y z) * base ^ c z x

/-- The sum over triples equals the triangle contraction, i.e. `tr ((AB)C)`
    with entries `base ^ weight`. Inner matrix products are ordinary natural
    number products; all three index sets may differ in size. -/
theorem triangle_contraction (xs : List α) (ys : List β) (zs : List γ) (base : Nat)
    (a : α → β → Nat) (b : β → γ → Nat) (c : γ → α → Nat) :
    (total xs fun x => total ys fun y => total zs fun z =>
       base ^ score a b c x y z) = contraction xs ys zs base a b c := by
  unfold contraction
  apply total_congr
  intro x
  rw [total_swap ys zs]
  apply total_congr
  intro z
  simp [score, Nat.pow_add, total_mul_right]

private theorem total_upper (xs : List α) (f : α → Nat) (k : Nat)
    (h : ∀ x ∈ xs, f x ≤ k) : total xs f ≤ xs.length * k := by
  induction xs with
  | nil => simp [total]
  | cons x xs ih =>
    have hx := h x (by simp)
    have ht := ih (fun a ha => h a (by simp [ha]))
    simpa only [total, List.length_cons, Nat.succ_mul, Nat.add_comm (xs.length*k)]
      using Nat.add_le_add hx ht

private theorem le_total {xs : List α} {x : α} (hx : x ∈ xs) (f : α → Nat) :
    f x ≤ total xs f := by
  induction xs with
  | nil => simp at hx
  | cons a xs ih =>
    rcases List.mem_cons.mp hx with h | h
    · subst x; simp [total]
    · have ht := ih h; simp only [total]; omega

/-- If `m` is the largest score and the radix exceeds the number of triples,
    the highest occupied base-`base` position of the contraction is exactly `m`.
    A tie contributes several units in that position without causing a carry. -/
theorem maximum_digit (xs : List α) (ys : List β) (zs : List γ) (base : Nat)
    (a : α → β → Nat) (b : β → γ → Nat) (c : γ → α → Nat) (m : Nat)
    (hbase : 1 < base) (hcount : xs.length * (ys.length * zs.length) < base)
    (hbound : ∀ x ∈ xs, ∀ y ∈ ys, ∀ z ∈ zs, score a b c x y z ≤ m)
    (hwitness : ∃ x ∈ xs, ∃ y ∈ ys, ∃ z ∈ zs, score a b c x y z = m) :
    base ^ m ≤ contraction xs ys zs base a b c ∧
      contraction xs ys zs base a b c < base ^ (m+1) := by
  rw [← triangle_contraction]
  let f := fun x y z => base ^ score a b c x y z
  change base^m ≤ total xs (fun x => total ys (fun y => total zs (f x y))) ∧ _
  constructor
  · obtain ⟨x,hx,y,hy,z,hz,hm⟩ := hwitness
    have p : base ^ m = f x y z := by simp [f, hm]
    calc
      base ^ m = f x y z := p
      _ ≤ total zs (f x y) := le_total hz _
      _ ≤ total ys (fun j => total zs (f x j)) := le_total hy (fun j => total zs (f x j))
      _ ≤ total xs (fun i => total ys (fun j => total zs (f i j))) := le_total hx (fun i => total ys (fun j => total zs (f i j)))
  · have upper : total xs (fun x => total ys (fun y => total zs (f x y))) ≤
        xs.length * (ys.length * (zs.length * base^m)) := by
      apply total_upper
      intro x hx
      apply total_upper
      intro y hy
      apply total_upper
      intro z hz
      exact Nat.pow_le_pow_of_le hbase (hbound x hx y hy z hz)
    calc
      _ ≤ xs.length * (ys.length * (zs.length * base^m)) := upper
      _ = (xs.length * (ys.length * zs.length)) * base^m := by simp [Nat.mul_assoc]
      _ < base * base ^ m := Nat.mul_lt_mul_of_pos_right hcount (Nat.pow_pos (by omega))
      _ = base ^ (m+1) := (Nat.pow_add_one' (m:=base) (n:=m)).symm

/-- A pair of power comparisons decodes at most one natural exponent. -/
theorem digit_unique {base n i j : Nat} (hb : 1 < base)
    (hi : base^i ≤ n ∧ n < base^(i+1)) (hj : base^j ≤ n ∧ n < base^(j+1)) : i=j := by
  have aux : ∀ p q : Nat, base^p ≤ n → n < base^(q+1) → p ≤ q := by
    intro p q hp hq
    by_cases h : p ≤ q
    · exact h
    · have hpow := Nat.pow_le_pow_of_le hb (show q+1 ≤ p by omega)
      omega
  exact Nat.le_antisymm (aux i j hi.1 hj.2) (aux j i hj.1 hi.2)

#print axioms triangle_contraction
#print axioms maximum_digit
#print axioms digit_unique
/-- Compute the leading base-`base` digit position by repeated integer division. -/
def leadingPosition (base value : Nat) : Nat :=
  if h : 1 < base ∧ base ≤ value then leadingPosition base (value/base) + 1 else 0
termination_by value
decreasing_by exact Nat.div_lt_self (by omega) h.1

theorem leadingPosition_of_bounds {base m value : Nat} (hb : 1 < base)
    (hlo : base^m ≤ value) (hhi : value < base^(m+1)) : leadingPosition base value = m := by
  induction m generalizing value with
  | zero =>
    have hv : value < base := by simpa using hhi
    have h : ¬ (1 < base ∧ base ≤ value) := by omega
    rw [leadingPosition, dif_neg h]
  | succ m ih =>
    have hb' : 0 < base := by omega
    have hpow : base ≤ base^(m+1) := by
      simpa using Nat.pow_le_pow_of_le hb (show 1 ≤ m+1 by omega)
    rw [leadingPosition, dif_pos ⟨hb,Nat.le_trans hpow hlo⟩]
    have lo : base^m ≤ value/base := (Nat.le_div_iff_mul_le hb').2 (by simpa [Nat.pow_succ] using hlo)
    have hi : value/base < base^(m+1) := (Nat.div_lt_iff_lt_mul hb').2 (by simpa only [Nat.pow_succ] using hhi)
    rw [ih lo hi]

/-- An ordered block partition together with its three score tables. Different
    partitions may have different lists and cardinalities. -/
structure Block (α : Type u) (β : Type v) (γ : Type w) where
  xs : List α
  ys : List β
  zs : List γ
  a : α → β → Nat
  b : β → γ → Nat
  c : γ → α → Nat

namespace Block

def size (p : Block α β γ) := p.xs.length * (p.ys.length * p.zs.length)
def value (p : Block α β γ) (base : Nat) := contraction p.xs p.ys p.zs base p.a p.b p.c

def Bounded (p : Block α β γ) (m : Nat) :=
  ∀ x ∈ p.xs, ∀ y ∈ p.ys, ∀ z ∈ p.zs, score p.a p.b p.c x y z ≤ m

def Attained (p : Block α β γ) (m : Nat) :=
  ∃ x ∈ p.xs, ∃ y ∈ p.ys, ∃ z ∈ p.zs, score p.a p.b p.c x y z = m

private theorem bounded_value {p : Block α β γ} {base m : Nat} (hb : 1 < base)
    (bound : p.Bounded m) : p.value base ≤ p.size * base^m := by
  unfold value size
  rw [← triangle_contraction, Nat.mul_assoc, Nat.mul_assoc]
  apply total_upper
  intro x hx
  apply total_upper
  intro y hy
  apply total_upper
  intro z hz
  exact Nat.pow_le_pow_of_le hb (bound x hx y hy z hz)

end Block

private theorem total_mono_mem (xs : List α) (f g : α → Nat)
    (h : ∀ x ∈ xs, f x ≤ g x) : total xs f ≤ total xs g := by
  induction xs with
  | nil => exact Nat.le_refl _
  | cons x xs ih =>
    exact Nat.add_le_add (h x (by simp)) (ih (fun v hv => h v (by simp [hv])))

/-- The complete support computation may pool many partition traces before
    decoding. The base need only exceed the total number of scored triples. -/
theorem decode_all_blocks (ps : List (Block α β γ)) (base m : Nat) (hb : 1 < base)
    (hsize : total ps Block.size < base) (bound : ∀ p ∈ ps, p.Bounded m)
    (attained : ∃ p ∈ ps, p.Attained m) :
    leadingPosition base (total ps (fun p => p.value base)) = m := by
  apply leadingPosition_of_bounds hb
  · obtain ⟨p,hp,hm⟩ := attained
    have hr : p.size < base := Nat.lt_of_le_of_lt (le_total hp Block.size) hsize
    have hm' := maximum_digit p.xs p.ys p.zs base p.a p.b p.c m hb hr (bound p hp) hm
    exact Nat.le_trans hm'.1 (le_total hp (fun q => q.value base))
  · calc
      _ ≤ total ps (fun p => p.size * base^m) := total_mono_mem ps _ _ (fun p hp => Block.bounded_value hb (bound p hp))
      _ = total ps Block.size * base^m := total_mul_right _ _ _
      _ < base * base^m := Nat.mul_lt_mul_of_pos_right hsize (Nat.pow_pos (by omega))
      _ = _ := (Nat.pow_add_one' (m:=base) (n:=m)).symm

#print axioms leadingPosition_of_bounds
#print axioms decode_all_blocks

end BestWorstChoice.ThreeBlock
