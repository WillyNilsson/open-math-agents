import Std

/-! Healy and Leo, Section 9. A ranking of a finite set is represented by a list
without repetitions. Its complete collection of menus is represented by Boolean
predicates on the item type. An empty menu returns `none` for every ranking.
A different list ranks the same set when it is a permutation of the first one. -/
namespace HLRanks

variable {α : Type} [DecidableEq α]

/-- Coordinatewise interval in the graph of unrestricted menu responses. -/
def Between (p r q : List α) : Prop := ∀ m : α → Bool,
    r.find? m = p.find? m ∨ r.find? m = q.find? m

/-- Restricted neighbors among the rational response patterns. -/
def RestrictedNeighbors (p q : List α) : Prop := p ≠ q ∧ ∀ r : List α,
    p.Perm r → Between p r q → r = p ∨ r = q

/-- The ordinary permutohedron's edge relation, as a swap of adjacent items. -/
def Adjacent (p q : List α) : Prop := ∃ (l : List α) (a b : α) (s : List α),
    a ≠ b ∧ p = l ++ a :: b :: s ∧ q = l ++ b :: a :: s

private theorem same_choices {p q : List α} (np : p.Nodup) (nq : q.Nodup)
    (h : ∀ m : α → Bool, p.find? m = q.find? m) : p = q := by
  induction p generalizing q with
  | nil =>
    cases q with
    | nil => rfl
    | cons b q => simpa using h (fun _ => true)
  | cons a p ih =>
    cases q with
    | nil => simpa using h (fun _ => true)
    | cons b q =>
      have hab : a = b := by simpa using h (fun _ => true)
      subst b
      obtain ⟨hp,np⟩ := List.nodup_cons.mp np
      obtain ⟨hq,nq⟩ := List.nodup_cons.mp nq
      have unchanged (s : List α) (hs : a ∉ s) :
          s.filter (fun x => decide (x ≠ a)) = s := by
        apply List.filter_eq_self.mpr
        intro x hx
        simp only [decide_eq_true_eq]
        rintro rfl
        exact hs hx
      congr 1
      apply ih np nq
      intro m
      let k : α → Bool := fun x => decide (x ≠ a)
      have e : ((a :: p).filter k).find? m = ((a :: q).filter k).find? m := by
        simpa only [List.find?_filter] using h _
      have ka : k a = false := by simp [k]
      have kp : (a :: p).filter k = p := by
        rw [List.filter_cons, if_neg (by simpa only [ka] using Bool.false_ne_true)]
        exact unchanged p hp
      have kq : (a :: q).filter k = q := by
        rw [List.filter_cons, if_neg (by simpa only [ka] using Bool.false_ne_true)]
        exact unchanged q hq
      simpa only [kp, kq] using e

omit [DecidableEq α] in
private theorem narrow_find {p : List α} {m k : α → Bool} {x : α}
    (h : p.find? m = some x) (hx : k x) (hk : ∀ y, k y → m y) :
    p.find? k = some x := by
  obtain ⟨_,s,t,hs,hpre⟩ := List.find?_eq_some_iff_append.mp h
  refine List.find?_eq_some_iff_append.mpr ⟨hx,s,t,hs,?_⟩
  intro y hy
  have hm := hpre y hy
  cases hky : k y with
  | false => rfl
  | true => have := hk y hky; simp_all

omit [DecidableEq α] in
private theorem swap_effect (l : List α) (a b : α) (s : List α) (m : α → Bool) :
    (l ++ a :: b :: s).find? m = (l ++ b :: a :: s).find? m ∨
    ((l ++ a :: b :: s).find? m = some a ∧ (l ++ b :: a :: s).find? m = some b ∧ m a ∧ m b) := by
  induction l with
  | nil => cases ha : m a <;> cases hb : m b <;> simp [ha,hb]
  | cons x l ih =>
    cases hx : m x
    · simpa only [List.cons_append, List.find?_cons, hx] using ih
    · left
      simp only [List.cons_append, List.find?_cons, hx]

private theorem swap_extreme (l : List α) (a b : α) (s r : List α) (hab : a ≠ b)
    (hp : (l ++ a :: b :: s).Nodup) (nr : r.Nodup)
    (h : Between (l ++ a :: b :: s) r (l ++ b :: a :: s)) :
    r = l ++ a :: b :: s ∨ r = l ++ b :: a :: s := by
  let pair : α → Bool := fun x => decide (x = a ∨ x = b)
  have sb : (l ++ b :: a :: s).Nodup := ((List.Perm.swap b a s).append_left l).nodup_iff.mp hp
  have sub {m : α → Bool} (ha : m a) (hb : m b) (x : α) (hx : pair x) : m x := by
    change decide (x = a ∨ x = b) = true at hx
    rcases of_decide_eq_true hx with rfl | rfl <;> assumption
  by_cases choice : r.find? pair = some a
  · left
    apply same_choices nr hp
    intro m
    rcases swap_effect l a b s m with he | ⟨ha,hb,ma,mb⟩
    · rcases h m with z|z <;> simp_all
    · rcases h m with z|z
      · exact z
      · have e : r.find? pair = some b := narrow_find (z.trans hb) (by simp [pair]) (sub ma mb)
        exact False.elim (hab (Option.some.inj (choice.symm.trans e)))
  · right
    apply same_choices nr sb
    intro m
    rcases swap_effect l a b s m with he | ⟨ha,hb,ma,mb⟩
    · rcases h m with z|z <;> simp_all
    · rcases h m with z|z
      · exact False.elim (choice (narrow_find (z.trans ha) (by simp [pair]) (sub ma mb)))
      · exact z

omit [DecidableEq α] in
private theorem cons_between (x : α) {p r q : List α} (h : Between p r q) :
    Between (x::p) (x::r) (x::q) := by
  intro m
  cases hm : m x <;> simp [hm, h m]

omit [DecidableEq α] in
private theorem snoc_exists (a : α) (l : List α) : ∃ u x, a :: l = u ++ [x] := by
  induction l generalizing a with
  | nil => exact ⟨[],a,rfl⟩
  | cons b l ih => obtain ⟨u,x,h⟩ := ih b; exact ⟨a :: u,x,congrArg (a :: ·) h⟩

private theorem step_toward {p q : List α} (np : p.Nodup) (perm : p.Perm q) (hne : p ≠ q) :
    ∃ r, Adjacent p r ∧ p.Perm r ∧ p ≠ r ∧ Between p r q := by
  induction p generalizing q with
  | nil => simp_all
  | cons a p ih =>
    cases q with
    | nil => simp_all
    | cons b q =>
      by_cases e : a = b
      · subst b
        obtain ⟨r,⟨l,u,v,t,hu,ep,er⟩,hp,hn,hb⟩ :=
          ih (List.nodup_cons.mp np).2 perm.cons_inv (by intro z; exact hne (congrArg (a :: ·) z))
        exact ⟨a::r,⟨a::l,u,v,t,hu,congrArg (a :: ·) ep,congrArg (a :: ·) er⟩,
          hp.cons _,by simpa using hn,cons_between _ hb⟩
      · have hb : b ∈ p := by
          have H : b ∈ a :: p := perm.mem_iff.mpr List.mem_cons_self
          simpa [Ne.symm e] using H
        obtain ⟨l,t,hp,hl⟩ := List.eq_append_cons_of_mem hb
        obtain ⟨u,v,hs⟩ := snoc_exists a l
        have ep : a::p = u ++ v :: b :: t := calc
          a::p = (a::l) ++ b::t := by rw [hp]; rfl
          _ = _ := by rw [hs]; simp
        have hv : v ≠ b := by
          intro z
          have H : b ∈ a::l := by rw [hs]; simp [z]
          simp [Ne.symm e,hl] at H
        refine ⟨u ++ b :: v :: t,⟨u,v,b,t,hv,ep,rfl⟩,?_,?_,?_⟩
        · rw [ep]; exact (List.Perm.swap b v t).append_left u
        · rw [ep]; simp [hv]
        · rw [ep]; intro m
          rcases swap_effect u v b t m with he | ⟨_,hb',_,mb⟩
          · exact Or.inl he.symm
          · exact Or.inr (by simpa [List.find?_cons,mb] using hb')

/-- On the full finite menu domain, visibility through arbitrary choice functions
recovers exactly the adjacent-swap graph on the strict rankings. -/
theorem restricted_iff_adjacent {p q : List α} (np : p.Nodup) (h : p.Perm q) :
    RestrictedNeighbors p q ↔ Adjacent p q := by
  constructor
  · rintro ⟨hn,H⟩
    obtain ⟨r,ha,hr,hneq,hb⟩ := step_toward np h hn
    rcases H r hr hb with hrp|hrq
    · exact False.elim (hneq hrp.symm)
    · simpa [hrq] using ha
  · rintro ⟨l,a,b,s,hab,rfl,rfl⟩
    refine ⟨by simp [hab],?_⟩
    intro r perm hbet
    exact swap_extreme l a b s r hab np (perm.nodup_iff.mp np) hbet

omit [DecidableEq α] in
/-- The exact menu label on an adjacent-swap edge. The prefix is the list
of items strictly above the exchanged alternatives. -/
theorem swap_labels (l : List α) (a b : α) (s : List α) (m : α → Bool) (hab : a ≠ b) :
    (l ++ a :: b :: s).find? m ≠ (l ++ b :: a :: s).find? m ↔
    (∀ x ∈ l, m x = false) ∧ m a = true ∧ m b = true := by
  induction l with
  | nil => cases ma : m a <;> cases mb : m b <;> simp [ma,mb,hab]
  | cons x l ih =>
    cases mx : m x
    · simpa only [List.cons_append, List.find?_cons, mx, List.forall_mem_cons,
        Bool.false_eq_true, true_and] using ih
    · simp [mx]

/-- Hamming distance for the answers on any finite list of menus. -/
def hamming (p q : List α) (menus : List (α → Bool)) : Nat :=
  match menus with
  | [] => 0
  | m :: ms => (if p.find? m = q.find? m then 0 else 1) + hamming p q ms

private theorem hamming_triangle (p r q : List α) (ms : List (α → Bool)) :
    hamming p q ms ≤ hamming p r ms + hamming r q ms := by
  induction ms with
  | nil => simp [hamming]
  | cons m ms ih =>
    simp only [hamming]
    by_cases h₁ : p.find? m = r.find? m <;> by_cases h₂ : r.find? m = q.find? m <;>
      by_cases h₃ : p.find? m = q.find? m <;> simp_all <;> omega

/-- Equality in the Hamming triangle inequality characterizes the coordinate
interval. For the full distinct menu list this is precisely the ambient graph
interval, since an edge changes one menu and the differing menus can be
changed one at a time. -/
theorem hamming_interval (p r q : List α) (ms : List (α → Bool)) :
    hamming p q ms = hamming p r ms + hamming r q ms ↔
    ∀ m ∈ ms, r.find? m = p.find? m ∨ r.find? m = q.find? m := by
  induction ms with
  | nil => simp [hamming]
  | cons m ms ih =>
    have tri := hamming_triangle p r q ms
    simp only [List.forall_mem_cons, ← ih, hamming, eq_comm (a := r.find? m) (b := p.find? m)]
    clear ih
    by_cases h₁ : p.find? m = r.find? m <;> by_cases h₂ : r.find? m = q.find? m <;>
      by_cases h₃ : p.find? m = q.find? m <;> simp_all <;> omega

#print axioms restricted_iff_adjacent
#print axioms swap_labels
#print axioms hamming_interval
end HLRanks
