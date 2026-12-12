import Mathlib

/-! Exact all-size connectivity certificate for the directed qutrit carry
graph. Each digit is 0,1,2. The boundary bit has weight one. -/
namespace PhysicsResearch.QutritRoute

def bounded (b : ℕ) : List ℕ → Prop
  | [] => True
  | a::xs => a ≤ b ∧ bounded b xs

def chargeDigits : List ℕ → ℕ
  | [] => 0
  | a::xs => a+2*chargeDigits xs

inductive DigitMove : List ℕ → List ℕ → Prop
  | carry (a : ℕ) (xs : List ℕ) (ha : a < 2) :
      DigitMove (2::a::xs) (0::(a+1)::xs)
  | discharge : DigitMove [2] [0]
  | tail (a : ℕ) {xs ys : List ℕ} : DigitMove xs ys →
      DigitMove (a::xs) (a::ys)

theorem digit_move_length {xs ys : List ℕ} (h : DigitMove xs ys) :
    xs.length=ys.length := by
  induction h with
  | carry => rfl
  | discharge => rfl
  | tail a h ih => simp [ih]

theorem digit_move_sum_lt {xs ys : List ℕ} (h : DigitMove xs ys) :
    ys.sum < xs.sum := by
  induction h with
  | carry a xs ha => simp; omega
  | discharge => decide
  | tail a h ih => simp; omega

theorem digit_move_valid {xs ys : List ℕ} (h : DigitMove xs ys) :
    bounded 2 xs → bounded 2 ys := by
  induction h with
  | carry a xs ha =>
    intro h
    change 2 ≤ 2 ∧ a ≤ 2 ∧ bounded 2 xs at h
    exact ⟨by omega,by omega,h.2.2⟩
  | discharge => intro _; simp [bounded]
  | tail a h ih => intro hv; exact ⟨hv.1,ih hv.2⟩

theorem digit_move_charge {xs ys : List ℕ} (h : DigitMove xs ys) :
    chargeDigits xs=chargeDigits ys ∨
      chargeDigits xs=chargeDigits ys+2^xs.length := by
  induction h with
  | carry a xs ha =>
    left
    simp [chargeDigits]
    omega
  | discharge => right; decide
  | tail a h ih =>
    simp only [chargeDigits,List.length_cons,pow_succ]
    rcases ih with he|he
    · left; omega
    · right; omega

/-- An unstable valid list always admits a forward carry or discharge. -/
theorem unstable_digit_move (xs : List ℕ) (hv : bounded 2 xs)
    (hu : ¬bounded 1 xs) : ∃ ys, DigitMove xs ys := by
  induction xs with
  | nil => exact (hu trivial).elim
  | cons a xs ih =>
    by_cases htail : bounded 1 xs
    · have ha : a=2 := by
        have hle : a≤2 := hv.1
        have hn : ¬a≤1 := fun hh => hu ⟨hh,htail⟩
        omega
      subst a
      cases xs with
      | nil => exact ⟨[0],DigitMove.discharge⟩
      | cons b bs =>
        have hb : b≤1 := htail.1
        exact ⟨0::(b+1)::bs,DigitMove.carry b bs (by omega)⟩
    · obtain ⟨ys,hy⟩ := ih hv.2 htail
      exact ⟨a::ys,DigitMove.tail a hy⟩

abbrev State := ℕ × List ℕ

inductive Move : State → State → Prop
  | transfer (a : ℕ) (xs : List ℕ) (ha : a<2) :
      Move (1,a::xs) (0,(a+1)::xs)
  | bulk (u : ℕ) {xs ys : List ℕ} :
      DigitMove xs ys → Move (u,xs) (u,ys)

def valid (s : State) : Prop := s.1≤1 ∧ bounded 2 s.2

def residue (s : State) : ℕ :=
  (s.1+chargeDigits s.2)%2^s.2.length

def measure (s : State) : ℕ :=
  2*(s.1+s.2.sum)+s.1

theorem move_length {s t : State} (h : Move s t) :
    s.2.length=t.2.length := by
  cases h with
  | transfer => rfl
  | bulk u h => exact digit_move_length h

theorem move_valid {s t : State} (h : Move s t) :
    valid s → valid t := by
  cases h with
  | transfer a xs ha =>
    intro hv
    exact ⟨by omega,by omega,hv.2.2⟩
  | bulk u h => intro hv; exact ⟨hv.1,digit_move_valid h hv.2⟩

theorem move_measure_lt {s t : State} (h : Move s t) :
    measure t < measure s := by
  cases h with
  | transfer a xs ha => simp [measure]; omega
  | bulk u h =>
    have hh := digit_move_sum_lt h
    simp [measure]
    omega

theorem move_residue {s t : State} (h : Move s t) :
    residue s=residue t := by
  cases h with
  | transfer a xs ha =>
    unfold residue
    simp only [chargeDigits,List.length_cons]
    congr 1 <;> omega
  | bulk u h =>
    have hl := digit_move_length h
    rcases digit_move_charge h with hc|hc
    · simp [residue,hl,hc]
    · simp only [residue,Prod.fst,Prod.snd]
      rw [← hl,hc,← Nat.add_assoc,Nat.add_mod_right]

theorem unstable_state_move (s : State) (hv : valid s)
    (hn : 0<s.2.length) (h : ¬(s.1=0 ∧ bounded 1 s.2)) :
    ∃ t, Move s t := by
  rcases s with ⟨u,xs⟩
  by_cases hb : bounded 1 xs
  · have hu : u=1 := by
      have hh : u≤1 := hv.1
      have hzero : u≠0 := fun he => h ⟨he,hb⟩
      omega
    subst u
    cases xs with
    | nil => simp at hn
    | cons a xs =>
      have ha : a≤1 := hb.1
      exact ⟨(0,(a+1)::xs),Move.transfer a xs (by omega)⟩
  · obtain ⟨ys,hy⟩ := unstable_digit_move xs hv.2 hb
    exact ⟨(u,ys),Move.bulk u hy⟩

inductive Path : State → State → Prop
  | refl (s : State) : Path s s
  | cons {s t u : State} : Move s t → Path t u → Path s u

/-- Every physical configuration has a finite directed path to a
canonical binary digit configuration of the same modular charge. -/
theorem canonical_reachable (s : State) (hv : valid s)
    (hn : 0<s.2.length) :
    ∃ ys : List ℕ, bounded 1 ys ∧ ys.length=s.2.length ∧
      residue (0,ys)=residue s ∧ Path s (0,ys) := by
  have aux (n : ℕ) : ∀ s : State, valid s → 0<s.2.length →
      measure s=n → ∃ ys : List ℕ, bounded 1 ys ∧ ys.length=s.2.length ∧
        residue (0,ys)=residue s ∧ Path s (0,ys) := by
    induction n using Nat.strong_induction_on with
    | h n ih =>
      intro s hv hn hm
      by_cases hc : s.1=0 ∧ bounded 1 s.2
      · have he : s=(0,s.2) := Prod.ext hc.1 rfl
        refine ⟨s.2,hc.2,rfl,?_,?_⟩
        · exact congrArg residue he.symm
        · rw [← he]
          exact Path.refl s
      · obtain ⟨t,ht⟩ := unstable_state_move s hv hn hc
        have hl := move_length ht
        have hlt : measure t<n := by rw [← hm]; exact move_measure_lt ht
        have hn' : 0<t.2.length := by rw [← hl]; exact hn
        obtain ⟨ys,hy,hly,hres,hpath⟩ :=
          ih (measure t) hlt t (move_valid ht hv) hn' rfl
        exact ⟨ys,hy,hly.trans hl.symm,hres.trans (move_residue ht).symm,
          Path.cons ht hpath⟩
  exact aux (measure s) s hv hn rfl

theorem binary_charge_bound (xs : List ℕ) (h : bounded 1 xs) :
    chargeDigits xs<2^xs.length := by
  induction xs with
  | nil => decide
  | cons a xs ih =>
    have ha : a≤1 := h.1
    have hh := ih h.2
    simp only [chargeDigits,List.length_cons,pow_succ]
    omega

theorem binary_charge_injective (xs ys : List ℕ)
    (hx : bounded 1 xs) (hy : bounded 1 ys) (hl : xs.length=ys.length)
    (hc : chargeDigits xs=chargeDigits ys) : xs=ys := by
  induction xs generalizing ys with
  | nil =>
    cases ys with
    | nil => rfl
    | cons b bs => simp at hl
  | cons a xs ih =>
    cases ys with
    | nil => simp at hl
    | cons b ys =>
      have ha : a≤1 := hx.1
      have hb : b≤1 := hy.1
      simp only [List.length_cons] at hl
      simp only [chargeDigits] at hc
      have hab : a=b := by omega
      have htail : chargeDigits xs=chargeDigits ys := by omega
      have he := ih ys hx.2 hy.2 (by omega) htail
      rw [hab,he]

/-- Configurations of a fixed length and residue share one canonical
endpoint. This is the actual graph-connectivity argument. -/
theorem common_canonical_endpoint (s t : State)
    (hs : valid s) (ht : valid t) (hn : 0<s.2.length)
    (hl : s.2.length=t.2.length) (hr : residue s=residue t) :
    ∃ ys : List ℕ, bounded 1 ys ∧ Path s (0,ys) ∧ Path t (0,ys) := by
  obtain ⟨xs,hx,hlx,hrx,hpx⟩ := canonical_reachable s hs hn
  obtain ⟨ys,hy,hly,hry,hpy⟩ := canonical_reachable t ht (by rw [← hl]; exact hn)
  have he : residue (0,xs)=residue (0,ys) := hrx.trans (hr.trans hry.symm)
  simp only [residue,Prod.fst,Prod.snd,zero_add,
    Nat.mod_eq_of_lt (binary_charge_bound xs hx),
    Nat.mod_eq_of_lt (binary_charge_bound ys hy)] at he
  have hh := binary_charge_injective xs ys hx hy (hlx.trans (hl.trans hly.symm)) he
  exact ⟨ys,hy,hh ▸ hpx,hpy⟩

end PhysicsResearch.QutritRoute
