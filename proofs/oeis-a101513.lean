import OMAStatements.S_oeis_a101513
import Mathlib.Data.Nat.Nth
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Finset.Union
import Mathlib.Tactic.Push


namespace OMA.S_oeis_a101513

def eligible (k m : ℕ) : Prop :=
  0 < m ∧ m ∉ (st k).2 ∧ ∃ x ∈ row k, 1 < Nat.gcd m x

structure RowFacts : Prop where
  positive : ∀ k, ∀ m ∈ row k, 0 < m
  size : ∀ k, (row k).card = k + 1
  disjoint : ∀ k l, k ≠ l → Disjoint (row k) (row l)
  used_iff : ∀ {k m}, m ∈ (st k).2 ↔ ∃ i ≤ k, m ∈ row i
  next_eligible : ∀ {k m}, 1 ≤ k → m ∈ row (k+1) → eligible k m
  before : ∀ {k m x}, 1 ≤ k → eligible k m → m ∉ row (k+1) → x ∈ row (k+1) → x < m

end OMA.S_oeis_a101513


namespace OMA.S_oeis_a101513

private theorem row_form (k : ℕ) :
    row (k + 2) = (Finset.range (k + 3)).image (Nat.nth (eligible (k + 1))) := rfl

private theorem used_succ (k : ℕ) : (st (k+1)).2 = (st k).2 ∪ row (k+1) := by
  cases k with
  | zero =>
    ext m
    simp [row, st]
    tauto
  | succ k => rfl

theorem mem_used_iff {k m : ℕ} : m ∈ (st k).2 ↔ ∃ i ≤ k, m ∈ row i := by
  induction k with
  | zero => simp [row, st]
  | succ k ih =>
    rw [used_succ, Finset.mem_union, ih]
    constructor
    · rintro (⟨i, hi, hm⟩ | hm)
      · exact ⟨i, by omega, hm⟩
      · exact ⟨k+1, le_rfl, hm⟩
    · rintro ⟨i, hi, hm⟩
      obtain hi | rfl := Nat.lt_or_eq_of_le hi
      · exact Or.inl ⟨i, by omega, hm⟩
      · exact Or.inr hm

private theorem eligible_stream {k x : ℕ} (hx : x ∈ row k) (hbig : 1 < x) :
    (Set.ofPred (eligible k)).Infinite := by
  apply Set.infinite_of_forall_exists_gt
  intro a
  let c := (st k).2.sup id + a + 1
  have hlarge : c ≤ c * x := Nat.le_mul_of_pos_right _ (by omega)
  have ha : a < c := by dsimp [c]; omega
  have hs : (st k).2.sup id < c := by dsimp [c]; omega
  refine ⟨c*x, ⟨by omega, ?_, x, hx, ?_⟩, by omega⟩
  · intro h
    have hb : id (c*x) ≤ (st k).2.sup id := Finset.le_sup h
    change c*x ≤ _ at hb
    omega
  · simpa [Nat.gcd_eq_right (dvd_mul_left x c)] using hbig

private theorem row_has_large (k : ℕ) : ∃ x ∈ row (k + 1), 1 < x := by
  induction k with
  | zero => exact ⟨2, by simp [row, st], by decide⟩
  | succ k ih =>
    obtain ⟨x, hx, hbig⟩ := ih
    have hinf := eligible_stream hx hbig
    let t := Nat.nth (eligible (k+1)) 0
    have ht : eligible (k+1) t := Nat.nth_mem_of_infinite hinf 0
    obtain ⟨hpos, _, u, _, hu⟩ := ht
    refine ⟨t, ?_, lt_of_lt_of_le hu (Nat.gcd_le_left u hpos)⟩
    rw [row_form]
    exact Finset.mem_image.mpr ⟨0, Finset.mem_range.mpr (by omega), rfl⟩

private theorem eligible_infinite (k : ℕ) : (Set.ofPred (eligible (k+1))).Infinite := by
  obtain ⟨x,hx,hbig⟩ := row_has_large k
  exact eligible_stream hx hbig

theorem row_next_eligible {k m : ℕ} (hk : 1 ≤ k) (hm : m ∈ row (k+1)) : eligible k m := by
  obtain _ | k := k
  · omega
  rw [row_form] at hm
  obtain ⟨i, _, rfl⟩ := Finset.mem_image.mp hm
  exact Nat.nth_mem_of_infinite (eligible_infinite k) i

theorem row_pos {k m : ℕ} (hm : m ∈ row k) : 0 < m := by
  match k with
  | 0 =>
    simp [row, st] at hm
    omega
  | 1 =>
    simp [row, st] at hm
    omega
  | k + 2 => exact (row_next_eligible (k := k+1) (by omega) hm).1

theorem row_card (k : ℕ) : (row k).card = k+1 := by
  match k with
  | 0 => decide
  | 1 => decide
  | k+2 =>
    rw [row_form, Finset.card_image_of_injective _ (Nat.nth_injective (eligible_infinite k)),
      Finset.card_range]

private theorem row_disjoint_of_lt {k l : ℕ} (hlt : k < l) : Disjoint (row k) (row l) := by
  rw [Finset.disjoint_left]
  intro m hm hm'
  match l with
  | 0 => omega
  | 1 =>
    have hk : k = 0 := by omega
    subst k
    simp [row, st] at hm hm'
    omega
  | l+2 =>
    have hused : m ∈ (st (l+1)).2 := mem_used_iff.mpr ⟨k, by omega, hm⟩
    exact (row_next_eligible (k := l+1) (by omega) hm').2.1 hused

theorem row_disjoint {k l : ℕ} (hne : k ≠ l) : Disjoint (row k) (row l) := by
  obtain h | h := lt_or_gt_of_ne hne
  · exact row_disjoint_of_lt h
  · exact (row_disjoint_of_lt h).symm

theorem row_lt_skipped {k m x : ℕ} (hk : 1 ≤ k) (hm : eligible k m)
    (hskip : m ∉ row (k+1)) (hx : x ∈ row (k+1)) : x < m := by
  classical
  obtain _ | k := k
  · omega
  rw [row_form] at hskip hx
  obtain ⟨i, hi, rfl⟩ := Finset.mem_image.mp hx
  have hcount : ¬ Nat.count (eligible (k+1)) m < k+3 := by
    intro h
    exact hskip (Finset.mem_image.mpr ⟨_, Finset.mem_range.mpr h, Nat.nth_count hm⟩)
  have hindex : i < Nat.count (eligible (k+1)) m :=
    lt_of_lt_of_le (Finset.mem_range.mp hi) (Nat.le_of_not_gt hcount)
  have hb := Nat.nth_strictMono (eligible_infinite k) hindex
  rwa [Nat.nth_count hm] at hb

theorem eligible_small {k m : ℕ} (hk : 1 ≤ k) (hm : eligible k m) (hsize : m < k+2) :
    m ∈ row (k+1) := by
  classical
  obtain _ | k := k
  · omega
  rw [row_form]
  exact Finset.mem_image.mpr ⟨_, Finset.mem_range.mpr
    (lt_of_le_of_lt (Nat.count_le _ (n := m)) hsize), Nat.nth_count hm⟩

theorem greedyFacts : RowFacts where
  positive := fun _ _ h => row_pos h
  size := row_card
  disjoint := fun _ _ h => row_disjoint h
  used_iff := mem_used_iff
  next_eligible := row_next_eligible
  before := row_lt_skipped

end OMA.S_oeis_a101513


namespace TriangleTail

/-- In a greedy triangle some prime divides entries in arbitrarily late rows. -/
theorem prime_recurrence (R : ℕ → Finset ℕ)
    (hpos : ∀ k, ∀ x ∈ R k, 0 < x)
    (hlarge : ∀ k, 1 ≤ k → ∃ x ∈ R k, 1 < x)
    (hshared : ∀ k, 1 ≤ k → ∀ x ∈ R (k+1),
      ∃ p, p.Prime ∧ p ∣ x ∧ ∃ y ∈ R k, p ∣ y)
    (horder : ∀ k, 1 ≤ k → ∀ p, p.Prime → (∃ y ∈ R k, p ∣ y) →
      (∀ j, 2*p ∉ R j) → ∀ x ∈ R (k+1), x < 2*p)
    (hfresh : ∀ k, Disjoint (R k) (R (k+1))) :
    ∃ p, p.Prime ∧ ∀ K, ∃ k ≥ K, ∃ x ∈ R k, p ∣ x := by
  classical
  by_contra h
  push Not at h
  obtain ⟨cutoff, htwo⟩ := h 2 Nat.prime_two
  let early := (Finset.range cutoff).biUnion R
  let E := early.sup id
  have noEven {q : ℕ} (hbig : E < q) : ∀ j, 2*q ∉ R j := by
    intro j hj
    by_cases hwhen : cutoff ≤ j
    · exact htwo j hwhen (2*q) hj (Nat.dvd_mul_right 2 q)
    · have hm : 2*q ∈ early :=
        Finset.mem_biUnion.mpr ⟨j, Finset.mem_range.mpr (by omega), hj⟩
      have hbound : 2*q ≤ E := Finset.le_sup (f := id) hm
      omega
  have small (L : ℕ) :
      ∃ K, ∀ k ≥ K, ∀ p ≤ L, p.Prime → ∀ x ∈ R k, ¬ p ∣ x := by
    induction L with
    | zero =>
      exact ⟨0, fun _ _ p hp hprime => by have := hprime.two_le; omega⟩
    | succ L ih =>
      obtain ⟨K, hK⟩ := ih
      by_cases hP : (L+1).Prime
      · obtain ⟨J, hJ⟩ := h (L+1) hP
        refine ⟨max K J, ?_⟩
        intro k hk p hp hprime x hx
        rcases Nat.lt_or_eq_of_le hp with hlt | rfl
        · exact hK k (by omega) p (by omega) hprime x hx
        · exact hJ k (by omega) x hx
      · refine ⟨K, ?_⟩
        intro k hk p hp hprime x hx
        have hne : p ≠ L+1 := by rintro rfl; exact hP hprime
        exact hK k hk p (by omega) hprime x hx
  obtain ⟨K, hK⟩ := small E
  have prime_row {k : ℕ} (hk : K ≤ k) (hk1 : 1 ≤ k) :
      ∀ x ∈ R (k+1), x.Prime := by
    obtain ⟨y, hy, hygt⟩ := hlarge k hk1
    obtain ⟨p, hp, hpy⟩ := Nat.exists_prime_and_dvd (n := y) (by omega)
    have hex : ∃ q, q.Prime ∧ ∃ y ∈ R k, q ∣ y := ⟨p, hp, y, hy, hpy⟩
    let q := Nat.find hex
    obtain ⟨hq, z, hz, hqz⟩ := Nat.find_spec hex
    have hbig : E < q := by
      by_contra hn
      exact hK k hk q (by omega) hq z hz hqz
    intro x hx
    have hxl := horder k hk1 q hq ⟨z,hz,hqz⟩ (noEven hbig) x hx
    obtain ⟨a, ha, hax, w, hw, haw⟩ := hshared k hk1 x hx
    have hqa : q ≤ a := Nat.find_min' hex ⟨ha, w, hw, haw⟩
    obtain ⟨r, hr⟩ := hax
    have hr2 : r < 2 := Nat.lt_of_mul_lt_mul_left (a := a) (by rw [← hr, Nat.mul_comm a 2]; omega)
    have hr0 : r ≠ 0 := by
      rintro rfl
      have := hpos (k+1) x hx
      simp [hr] at this
    have hr1 : r = 1 := by omega
    simpa [hr, hr1] using ha
  let k := K+1
  obtain ⟨x, hx, _⟩ := hlarge (k+1+1) (by omega)
  have hxprime := prime_row (k := k+1) (by dsimp [k]; omega) (by omega) x hx
  obtain ⟨a, ha, hax, y, hy, hay⟩ := hshared (k+1) (by omega) x hx
  have hyprime := prime_row (k := k) (by dsimp [k]; omega) (by dsimp [k]; omega) y hy
  have hxy : x = y :=
    ((Nat.prime_dvd_prime_iff_eq ha hxprime).mp hax).symm.trans
      ((Nat.prime_dvd_prime_iff_eq ha hyprime).mp hay)
  exact Finset.disjoint_left.mp (hfresh (k+1)) (hxy ▸ hy) hx

end TriangleTail


namespace OMA.S_oeis_a101513

theorem recurring_prime (f : RowFacts) :
    ∃ p, p.Prime ∧ ∀ K, ∃ k ≥ K, ∃ x ∈ row k, p ∣ x := by
  classical
  apply TriangleTail.prime_recurrence row f.positive
  · intro k hk
    by_contra h
    push Not at h
    have hsub : row k ⊆ {1} := by
      intro x hx
      have hp := f.positive k x hx
      have hb := h x hx
      simp only [Finset.mem_singleton]; omega
    have hs := Finset.card_le_card hsub
    rw [f.size, Finset.card_singleton] at hs
    omega
  · intro k hk m hm
    obtain ⟨_, _, x, hx, hgcd⟩ := f.next_eligible hk hm
    obtain ⟨p, hp, hd⟩ := Nat.exists_prime_and_dvd (n := m.gcd x) (by omega)
    exact ⟨p, hp, hd.trans (Nat.gcd_dvd_left m x), x, hx, hd.trans (Nat.gcd_dvd_right m x)⟩
  · intro k hk p hp hex hnever x hx
    obtain ⟨y, hy, hd⟩ := hex
    have hpos : 0 < 2*p := by have := hp.two_le; omega
    have hfree : 2*p ∉ (st k).2 := by
      intro hm
      obtain ⟨j, _, hj⟩ := f.used_iff.mp hm
      exact hnever j hj
    apply f.before hk _ (hnever (k+1)) hx
    refine ⟨hpos, hfree, y, hy, hp.one_lt.trans_le ?_⟩
    exact Nat.le_of_dvd (Nat.gcd_pos_of_pos_left y hpos)
      (Nat.dvd_gcd (Nat.dvd_mul_left p 2) hd)
  · intro k
    exact f.disjoint k (k+1) (by omega)

end OMA.S_oeis_a101513


namespace OMA.S_oeis_a101513

theorem force_at_late_row (F : RowFacts) {k m d x : ℕ}
    (hk : m ≤ k) (hm : 0 < m) (hd : 1 < d)
    (hdm : d ∣ m) (hdx : d ∣ x) (hx : x ∈ row k) : ∃ i, m ∈ row i := by
  classical
  by_cases used : m ∈ (st k).2
  · obtain ⟨i, _, hi⟩ := F.used_iff.mp used
    exact ⟨i, hi⟩
  have hdiv := Nat.dvd_gcd hdm hdx
  have hg := Nat.le_of_dvd (Nat.gcd_pos_of_pos_left x hm) hdiv
  have elig : eligible k m := ⟨hm, used, x, hx, by omega⟩
  refine ⟨k+1, ?_⟩
  by_contra h
  have hsub : row (k+1) ⊆ Finset.range m := by
    intro a ha
    exact Finset.mem_range.mpr (F.before (by omega) elig h ha)
  have hcard := Finset.card_le_card hsub
  rw [F.size, Finset.card_range] at hcard
  omega

theorem occurs_via_recurrence (F : RowFacts) {q : ℕ} (hq : q.Prime)
    (hr : ∀ K, ∃ k ≥ K, ∃ x ∈ row k, q ∣ x) :
    ∀ m : ℕ, 0 < m → ∃ k, m ∈ row k := by
  intro m hm
  by_cases hm1 : m = 1
  · subst m
    exact ⟨0, by simp [row, st]⟩
  let B := (st m).2.sup id + 1
  let z := (q*m)*B
  have hqm : 0 < q*m := Nat.mul_pos hq.pos hm
  have hB : 0 < B := Nat.succ_pos _
  have hz : 0 < z := Nat.mul_pos hqm hB
  have hBz : B ≤ z := Nat.le_mul_of_pos_left B hqm
  have hqz : q ∣ z := dvd_mul_of_dvd_left (Nat.dvd_mul_right q m) B
  have hmz : m ∣ z := dvd_mul_of_dvd_left (Nat.dvd_mul_left m q) B
  obtain ⟨r, hrz, a, ha, hqa⟩ := hr z
  obtain ⟨k, hzk⟩ := force_at_late_row F hrz hz hq.one_lt hqz hqa ha
  have hmk : m ≤ k := by
    by_contra! hlt
    have hmem : z ∈ (st m).2 := F.used_iff.mpr ⟨k, by omega, hzk⟩
    have hbound : z ≤ (st m).2.sup id := Finset.le_sup (f := id) hmem
    unfold B at hBz
    omega
  exact force_at_late_row F hmk hm (by omega : 1 < m) (Nat.dvd_refl m) hmz hzk

end OMA.S_oeis_a101513

open OMA.S_oeis_a101513 in
theorem OMA.solution : type_of% @OMA.S_oeis_a101513.main := by
  obtain ⟨q,hq,hrec⟩ := recurring_prime greedyFacts
  exact ⟨greedyFacts.positive, greedyFacts.size, greedyFacts.disjoint,
    occurs_via_recurrence greedyFacts hq hrec⟩
