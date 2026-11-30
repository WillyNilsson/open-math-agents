import Mathlib.Data.Real.Basic
import Mathlib.Data.Finset.Insert
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! The ten four-item probes on ten alternatives. Smaller numerical rank
means a more preferred item. A successful report observes the same local
label as BEST in the first block and WORST in the second block; in that
case the two blocks' preferred labels differ. -/
noncomputable section
namespace TenQuestions

abbrev Item := Fin 10
abbrev Block := Fin 5
abbrev Rank := Item → ℕ

def item (i : Block) (b : Bool) : Item :=
  ⟨2*i.val + (if b then 1 else 0), by have := i.isLt; split <;> omega⟩

theorem different (i : Block) : item i false ≠ item i true := by
  intro h
  have hv := congrArg Fin.val h
  simp [item] at hv

def menu (i j : Block) : Finset Item :=
  {item i false, item i true, item j false, item j true}

def best (r : Rank) (s : Finset Item) (x : Item) : Prop :=
  x ∈ s ∧ ∀ y ∈ s, y ≠ x → r x < r y

def worst (r : Rank) (s : Finset Item) (x : Item) : Prop :=
  x ∈ s ∧ ∀ y ∈ s, y ≠ x → r y < r x

def hit (r : Rank) (i j : Block) : Prop :=
  ∃ b : Bool, best r (menu i j) (item i b) ∧ worst r (menu i j) (item j b)

def preferred (r : Rank) (i : Block) : Bool := decide (r (item i true) < r (item i false))

theorem hit_implies_disagreement (r : Rank) (i j : Block) (h : hit r i j) :
    preferred r i ≠ preferred r j := by
  obtain ⟨b, hb, hw⟩ := h
  cases b with
  | false =>
    have l := hb.2 (item i true) (by simp [menu]) (different i).symm
    have v := hw.2 (item j true) (by simp [menu]) (different j).symm
    simp [preferred, Nat.not_lt_of_ge (Nat.le_of_lt l), v]
  | true =>
    have l := hb.2 (item i false) (by simp [menu]) (different i)
    have v := hw.2 (item j false) (by simp [menu]) (different j)
    simp [preferred, l, Nat.not_lt_of_ge (Nat.le_of_lt v)]

abbrev Pair := Block × Block
def probes : List Pair :=
  [(0,1),(0,2),(0,3),(0,4),(1,2),(1,3),(1,4),(2,3),(2,4),(3,4)]

def count (p : Pair → Prop) (s : List Pair) : ℕ := by
  classical exact (s.filter (fun e => decide (p e))).length

theorem count_mono (p q : Pair → Prop) (s : List Pair) (h : ∀ e, p e → q e) :
    count p s ≤ count q s := by
  classical
  induction s with
  | nil => rfl
  | cons e s ih =>
    by_cases hp : p e <;> by_cases hq : q e <;> simp [count, hp, hq] at ih ⊢ <;>
      first | exact ih | omega | exact False.elim (hq (h e hp))

/-- This is a five-bit finite lemma; all 32 cases reduce symbolically. -/
theorem five_bit_cut (w : Block → Bool) :
    count (fun e => w e.1 ≠ w e.2) probes ≤ 6 := by
  classical
  cases h₀ : w 0 <;> cases h₁ : w 1 <;> cases h₂ : w 2 <;>
    cases h₃ : w 3 <;> cases h₄ : w 4 <;> simp [count, probes, h₀, h₁, h₂, h₃, h₄]

def totalScore (r : Rank) : ℕ := count (fun e => hit r e.1 e.2) probes

/-- Pointwise inequality on actual four-item menus, valid for every injective
ranking (and even for rank functions with ties, when extrema must be strict). -/
theorem ten_probes_bound (r : Rank) : totalScore r ≤ 6 :=
  (count_mono _ _ _ (fun e => hit_implies_disagreement r e.1 e.2)).trans (five_bit_cut _)

abbrev Mixture := List (ℝ × Rank)
def mass (L : Mixture) := (L.map Prod.fst).sum
def expected (L : Mixture) := (L.map (fun p => p.1 * (totalScore p.2 : ℝ))).sum

theorem mixture_bound (L : Mixture) (hn : ∀ p ∈ L, 0 ≤ p.1) :
    expected L ≤ 6 * mass L := by
  induction L with
  | nil => simp [expected, mass]
  | cons p ps ih =>
    have hp := hn p (by simp)
    have ht := ih (fun q h => hn q (by simp [h]))
    have hr : (totalScore p.2 : ℝ) ≤ 6 := by exact_mod_cast ten_probes_bound p.2
    have hterm := mul_le_mul_of_nonneg_left hr hp
    simp only [expected, mass, List.map_cons, List.sum_cons] at ht ⊢
    linarith

theorem ten_menu_refutation (L : Mixture) (hn : ∀ p ∈ L, 0 ≤ p.1) (hs : mass L = 1) :
    expected L < 10 * (2/3 : ℝ) := by
  have h := mixture_bound L hn
  rw [hs] at h
  linarith

def indicator (r : Rank) (e : Pair) : ℝ := by
  classical exact if hit r e.1 e.2 then 1 else 0

def probability : Mixture → Pair → ℝ
  | [], _ => 0
  | p :: ps, e => p.1 * indicator p.2 e + probability ps e

private theorem sum_indicator (r : Rank) (s : List Pair) :
    (s.map (indicator r)).sum = (count (fun e => hit r e.1 e.2) s : ℝ) := by
  classical
  induction s with
  | nil => simp [count]
  | cons e s ih =>
    by_cases he : hit r e.1 e.2 <;>
      simp [count, indicator, he] at ih ⊢ <;> linarith

private theorem sum_probability_cons (p : ℝ × Rank) (ps : Mixture) (s : List Pair) :
    (s.map (probability (p :: ps))).sum =
      p.1 * (s.map (indicator p.2)).sum + (s.map (probability ps)).sum := by
  induction s with
  | nil => simp
  | cons e s ih =>
    simp only [List.map_cons, List.sum_cons, ih]
    rw [probability]
    ring

theorem expected_is_sum_of_report_probabilities (L : Mixture) :
    (probes.map (probability L)).sum = expected L := by
  induction L with
  | nil => simp [probes, probability, expected]
  | cons p ps ih =>
    rw [sum_probability_cons, ih, sum_indicator]
    rfl

/-- A single distribution over unrestricted rankings cannot give the
designated successful reports probability 2/3 on each of the ten menus. -/
theorem no_distribution_matches_ten_questions (L : Mixture)
    (hn : ∀ p ∈ L, 0 ≤ p.1) (hs : mass L = 1)
    (hall : ∀ e ∈ probes, probability L e = 2/3) : False := by
  have eqs : probes.map (probability L) = probes.map (fun _ => (2/3 : ℝ)) :=
    List.map_congr_left hall
  have hsum := expected_is_sum_of_report_probabilities L
  rw [eqs] at hsum
  simp [probes] at hsum
  have hbound := mixture_bound L hn
  rw [hs] at hbound
  linarith

end TenQuestions

#print axioms TenQuestions.hit_implies_disagreement
#print axioms TenQuestions.ten_probes_bound
#print axioms TenQuestions.ten_menu_refutation

#print axioms TenQuestions.no_distribution_matches_ten_questions
