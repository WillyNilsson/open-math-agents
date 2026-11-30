import Mathlib.Computability.DFA
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sets
import Mathlib.Data.List.Infix

/-! Consecutive triples as an alphabet for deterministic finite automata.

The first triple supplies three letters. Each subsequent triple must overlap
the previous one in two letters and then supplies one new letter. The empty
window string is rejected, as it cannot distinguish source words of length
zero, one and two. -/

namespace SlidingWindowDFA

variable {A S : Type} [DecidableEq A]

abbrev Triple (A : Type) := A × A × A

def windows (a b : A) : List A → List (Triple A)
  | [] => []
  | c :: cs => (a,b,c) :: windows b c cs

/-- The nonempty window strings obtained from accepted sign words. -/
def encoding (L : Language A) : Language (Triple A) :=
  {w | ∃ a b c cs, a :: b :: c :: cs ∈ L ∧ w = windows a b (c :: cs)}

private abbrev State (A S : Type) := Option (Option (S × A × A))

/-- Outer none marks a failed overlap. The separate starting state has not
read its first window yet. A live state carries the source automaton and the
last two letters. -/
def lift (M : DFA A S) : DFA (Triple A) (State A S) where
  start := some none
  step st t := match st with
    | none => none
    | some none =>
      some (some (M.step (M.step (M.step M.start t.1) t.2.1) t.2.2, t.2.1, t.2.2))
    | some (some (s,a,b)) =>
      if a = t.1 ∧ b = t.2.1 then
        some (some (M.step s t.2.2,b,t.2.2))
      else none
  accept := {st | match st with
    | some (some (s,_,_)) => s ∈ M.accept
    | _ => False}

private theorem dead (M : DFA A S) (w : List (Triple A)) :
    (lift M).evalFrom none w = none := by
  induction w with
  | nil => rfl
  | cons t ts ih => exact ih

private theorem live (M : DFA A S) (a b : A) (s : S) (w : List (Triple A)) :
    (lift M).evalFrom (some (some (s,a,b))) w ∈ (lift M).accept ↔
    ∃ cs, w = windows a b cs ∧ M.evalFrom s cs ∈ M.accept := by
  induction w generalizing a b s with
  | nil =>
    change s ∈ M.accept ↔ _
    constructor
    · intro h; exact ⟨[],rfl,h⟩
    · rintro ⟨cs,e,h⟩
      cases cs with
      | nil => exact h
      | cons c cs => cases e
  | cons t ts ih =>
    rcases t with ⟨u,v,c⟩
    rw [DFA.evalFrom_cons]
    by_cases ab : a = u ∧ b = v
    · rcases ab with ⟨rfl,rfl⟩
      simp only [lift, if_true, and_self, eq_self] at *
      rw [ih]
      constructor
      · rintro ⟨cs,e,h⟩
        exact ⟨c::cs, congrArg (List.cons (a,b,c)) e,h⟩
      · rintro ⟨cs,e,h⟩
        cases cs with
        | nil => cases e
        | cons d ds => cases e; exact ⟨ds,rfl,h⟩
    · have hs : (lift M).step (some (some (s,a,b))) (u,v,c) = none := by
        simp [lift,ab]
      rw [hs,dead]
      constructor
      · intro h; exact False.elim h
      · rintro ⟨cs,e,_⟩
        cases cs with
        | nil => cases e
        | cons d ds => cases e; exact ab ⟨rfl,rfl⟩

theorem accepts_lift (M : DFA A S) : (lift M).accepts = encoding M.accepts := by
  ext w
  rw [DFA.mem_accepts]
  cases w with
  | nil =>
    change False ↔ ∃ a b c cs, _ ∧ [] = windows a b (c :: cs)
    constructor
    · exact False.elim
    · rintro ⟨a,b,c,cs,_,e⟩; cases e
  | cons t ts =>
    rcases t with ⟨a,b,c⟩
    change (lift M).evalFrom (some (some (M.step (M.step (M.step M.start a) b) c,b,c))) ts
      ∈ (lift M).accept ↔ _
    rw [live]
    constructor
    · rintro ⟨cs,e,h⟩
      exact ⟨a,b,c,cs,h,congrArg (List.cons (a,b,c)) e⟩
    · rintro ⟨u,v,d,ds,h,e⟩
      cases e
      exact ⟨ds,rfl,h⟩

/-- The exact sliding-window encoding of a regular language is regular. -/
theorem isRegular_encoding [Fintype A] {L : Language A} (hL : L.IsRegular) :
    (encoding L).IsRegular := by
  rcases hL with ⟨S,hS,M,rfl⟩
  exact ⟨State A S,inferInstance,lift M, accepts_lift M⟩

/-- Words formed by concatenating the blocks true :: u and false :: v. -/
inductive Blocks (u v : List Bool) : List Bool → Prop
  | nil : Blocks u v []
  | pos {z} : Blocks u v z → Blocks u v (true :: (u ++ z))
  | neg {z} : Blocks u v z → Blocks u v (false :: (v ++ z))

private theorem blocks_cons (u v : List Bool) (c : Bool) (w : List Bool) :
    Blocks u v (c::w) ↔ ∃ z, w = (if c then u else v) ++ z ∧ Blocks u v z := by
  constructor
  · intro h; cases h with
    | pos h => exact ⟨_,rfl,h⟩
    | neg h => exact ⟨_,rfl,h⟩
  · rintro ⟨z,rfl,h⟩
    cases c
    · exact .neg h
    · exact .pos h

private abbrev Remainder (u v : List Bool) :=
  {w // w ∈ u.tails ++ v.tails}

private theorem remainder_iff (u v w : List Bool) :
    w ∈ u.tails ++ v.tails ↔ w <:+ u ∨ w <:+ v := by
  simp [List.mem_tails]

private theorem remainder_tail (u v : List Bool) (a : Bool) (r : List Bool)
    (h : a :: r ∈ u.tails ++ v.tails) : r ∈ u.tails ++ v.tails := by
  rw [remainder_iff] at h ⊢
  exact h.imp ((List.suffix_cons a r).trans ·) ((List.suffix_cons a r).trans ·)

private def blockMachine (u v : List Bool) : DFA Bool (Option (Remainder u v)) where
  start := some ⟨[], (remainder_iff ..).mpr (.inl List.nil_suffix)⟩
  step st c := match st with
    | none => none
    | some ⟨[],_⟩ =>
      if c then some ⟨u,(remainder_iff ..).mpr (.inl List.suffix_rfl)⟩
      else some ⟨v,(remainder_iff ..).mpr (.inr List.suffix_rfl)⟩
    | some ⟨a :: r,h⟩ =>
      if a = c then some ⟨r,remainder_tail u v a r h⟩ else none
  accept := {st | match st with
    | some r => r.val = []
    | none => False}

private theorem block_dead (u v w : List Bool) :
    (blockMachine u v).evalFrom none w = none := by
  induction w with
  | nil => rfl
  | cons a w ih => exact ih

private theorem block_live (u v w r : List Bool) (hr : r ∈ u.tails ++ v.tails) :
    (blockMachine u v).evalFrom (some ⟨r,hr⟩) w ∈ (blockMachine u v).accept ↔
    ∃ z, w = r ++ z ∧ Blocks u v z := by
  induction w generalizing r with
  | nil =>
    change r = [] ↔ _
    constructor
    · rintro rfl; exact ⟨[],rfl,.nil⟩
    · rintro ⟨z,e,_⟩; cases r with
      | nil => rfl
      | cons a r => cases e
  | cons c w ih =>
    cases r with
    | nil =>
      rw [DFA.evalFrom_cons]
      have e : (blockMachine u v).step (some ⟨[],hr⟩) c =
          some ⟨if c then u else v, by
            cases c
            · exact (remainder_iff ..).mpr (.inr List.suffix_rfl)
            · exact (remainder_iff ..).mpr (.inl List.suffix_rfl)⟩ := by
        cases c <;> rfl
      rw [e, ih]
      simpa only [List.nil_append, exists_eq_left'] using (blocks_cons u v c w).symm
    | cons a r =>
      rw [DFA.evalFrom_cons]
      by_cases h : a = c
      · subst c
        have e : (blockMachine u v).step (some ⟨a::r,hr⟩) a =
            some ⟨r,remainder_tail u v a r hr⟩ := by simp [blockMachine]
        rw [e, ih]
        simp
      · have e : (blockMachine u v).step (some ⟨a::r,hr⟩) c = none := by
          simp [blockMachine,h]
        rw [e,block_dead]
        simp [blockMachine,Ne.symm h]

/-- The two blocks may have arbitrary tails and must start with opposite signs. -/
theorem isRegular_blocks (u v : List Bool) :
    Language.IsRegular (Blocks u v) := by
  refine ⟨Option (Remainder u v),inferInstance,blockMachine u v,?_⟩
  ext w
  change (blockMachine u v).evalFrom (some ⟨[],_⟩) w ∈ (blockMachine u v).accept ↔ _
  rw [block_live]
  change (∃ z, w = [] ++ z ∧ Blocks u v z) ↔ Blocks u v w
  simp

/-- In the matrix construction, the first block has m plus and m-2 minus signs,
and the other block has 2(m-1) minus signs (for m ≥ 2). Encoding automatically
discards the empty word and words shorter than three signs. -/
theorem isRegular_matrix_sign_windows (m : ℕ) :
    (encoding (Blocks (List.replicate (m-1) true ++ List.replicate (m-2) false)
      (List.replicate (2*(m-1)-1) false) : Language Bool)).IsRegular :=
  isRegular_encoding (isRegular_blocks _ _)

/-- Relabel a DFA using any injective map of alphabets. Letters outside the
image go to a rejecting state. The new state space remains finite. -/
private noncomputable def relabel {B : Type} (f : A → B) (M : DFA A S) :
    DFA B (Option S) := by
  classical
  exact {
    start := some M.start
    step := fun st b => match st with
      | none => none
      | some s => if h : ∃ a, f a = b then some (M.step s h.choose) else none
    accept := {st | match st with | none => False | some s => s ∈ M.accept}
  }

omit [DecidableEq A] in
private theorem relabel_dead {B : Type} (f : A → B) (M : DFA A S) (w : List B) :
    (relabel f M).evalFrom none w = none := by
  induction w with
  | nil => rfl
  | cons b w ih => exact ih

omit [DecidableEq A] in
private theorem relabel_live {B : Type} (f : A → B) (hf : Function.Injective f)
    (M : DFA A S) (s : S) (w : List B) :
    (relabel f M).evalFrom (some s) w ∈ (relabel f M).accept ↔
    ∃ z, w = z.map f ∧ M.evalFrom s z ∈ M.accept := by
  induction w generalizing s with
  | nil =>
    change s ∈ M.accept ↔ _
    constructor
    · exact fun h => ⟨[],rfl,h⟩
    · rintro ⟨z,e,h⟩; cases z with
      | nil => exact h
      | cons a z => cases e
  | cons b w ih =>
    rw [DFA.evalFrom_cons]
    by_cases h : ∃ a, f a = b
    · have e : (relabel f M).step (some s) b = some (M.step s h.choose) := by
        simp [relabel,h]
      rw [e,ih]
      constructor
      · rintro ⟨z,rfl,hz⟩
        exact ⟨h.choose::z, by simp [h.choose_spec],hz⟩
      · rintro ⟨z,he,hz⟩; cases z with
        | nil => cases he
        | cons a z =>
          obtain ⟨e₁,e₂⟩ := List.cons.inj he
          have ha := hf (h.choose_spec.trans e₁)
          exact ⟨z,e₂,ha.symm ▸ hz⟩
    · have e : (relabel f M).step (some s) b = none := by
        simp [relabel,h]
      rw [e,relabel_dead]
      constructor
      · exact False.elim
      · rintro ⟨z,he,_⟩; cases z with
        | nil => cases he
        | cons a z => exact h ⟨a,(List.cons.inj he).1.symm⟩

omit [DecidableEq A] in
theorem isRegular_relabel {B : Type} (f : A → B) (hf : Function.Injective f)
    {L : Language A} (hL : L.IsRegular) :
    Language.IsRegular {w | ∃ z, w = z.map f ∧ z ∈ L} := by
  obtain ⟨S,_,M,rfl⟩ := hL
  exact ⟨Option S,inferInstance,relabel f M,Set.ext fun _ => relabel_live f hf M M.start _⟩

abbrev MatrixLetter := Fin 2 → Fin 2 → ℤ

private def sign (b : Bool) : ℤ := if b then 1 else -1

/-- The diagonal entries are successive pair sums. Both off-diagonal entries
are the negative of the central sign. -/
def matrixLetter (t : Triple Bool) : MatrixLetter := fun i j =>
  if i = j then
    if i = 0 then sign t.1 + sign t.2.1 else sign t.2.1 + sign t.2.2
  else -(sign t.2.1)

theorem matrixLetter_injective : Function.Injective matrixLetter := by
  change ∀ (x y : Triple Bool), matrixLetter x = matrixLetter y → x = y
  decide

/-- Over the actual integer-matrix alphabet the accepted words are precisely
the encodings of the stated sign blocks. Unused matrix letters are rejected. -/
theorem isRegular_matrix_words (m : ℕ) :
    Language.IsRegular {w : List MatrixLetter | ∃ z, w = z.map matrixLetter ∧
      z ∈ encoding (Blocks (List.replicate (m-1) true ++ List.replicate (m-2) false)
        (List.replicate (2*(m-1)-1) false) : Language Bool)} :=
  isRegular_relabel matrixLetter matrixLetter_injective (isRegular_matrix_sign_windows m)

#print axioms isRegular_encoding
#print axioms isRegular_matrix_words


end SlidingWindowDFA
