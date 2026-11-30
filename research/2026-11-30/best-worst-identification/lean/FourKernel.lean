import Mathlib.Data.Real.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Fin
import Mathlib.Algebra.BigOperators.Group.List.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! A signed perturbation of population weights on the 24 strict rankings of
four alternatives leaves every observed best/worst probability unchanged
exactly when it is a scalar multiple of permutation parity.

The middle swap changes the sign by the full-menu report. Rotating the four
items changes the sign by one three-item report and the middle-swap equation.
A finite, checked list of words transports these rules to every ranking. -/
namespace BestWorstChoice.FourKernel

set_option maxRecDepth 12000
set_option maxHeartbeats 3500000

abbrev Item := Fin 4
abbrev Index := Fin 24
abbrev Menu := Fin 16

/-- All strict orders in lexicographic order. -/
def ranks : List (List Item) :=
  [[0, 1, 2, 3],
   [0, 1, 3, 2],
   [0, 2, 1, 3],
   [0, 2, 3, 1],
   [0, 3, 1, 2],
   [0, 3, 2, 1],
   [1, 0, 2, 3],
   [1, 0, 3, 2],
   [1, 2, 0, 3],
   [1, 2, 3, 0],
   [1, 3, 0, 2],
   [1, 3, 2, 0],
   [2, 0, 1, 3],
   [2, 0, 3, 1],
   [2, 1, 0, 3],
   [2, 1, 3, 0],
   [2, 3, 0, 1],
   [2, 3, 1, 0],
   [3, 0, 1, 2],
   [3, 0, 2, 1],
   [3, 1, 0, 2],
   [3, 1, 2, 0],
   [3, 2, 0, 1],
   [3, 2, 1, 0]]

def rank (i : Index) := ranks.getD i.val []
def lookup (r : List Item) : Index :=
  ⟨(ranks.idxOf r) % 24, Nat.mod_lt _ (by decide)⟩

def atPos (i : Index) (p : Nat) : Item := (rank i).getD p 0

def swapMiddle (i : Index) := lookup [atPos i 0, atPos i 2, atPos i 1, atPos i 3]
def swapFirst (i : Index) := lookup [atPos i 1, atPos i 0, atPos i 2, atPos i 3]
def rotate (i : Index) := lookup [atPos i 1, atPos i 2, atPos i 3, atPos i 0]

def without (a : Item) : Menu := ⟨(15 - 2^a.val) % 16, Nat.mod_lt _ (by decide)⟩

/-- A menu is its usual four-bit mask. Each response uses the extreme visible items. -/
def supporters (m : Menu) (a b : Item) : List Index :=
  (List.finRange 24).filter fun i =>
    let visible := (rank i).filter (fun t => m.val.testBit t.val)
    visible.head? == some a && visible.getLast? == some b

def weight (w : Index → ℝ) (m : Menu) (a b : Item) : ℝ :=
  ((supporters m a b).map w).sum

def Invisible (w : Index → ℝ) : Prop :=
  ∀ m a b, a ≠ b → weight w m a b = 0

private theorem literal_orders :
    ranks.length = 24 ∧ ranks.Nodup ∧
    (ranks.all (fun r => decide (r.Perm [0,1,2,3]))) = true := by decide

private theorem endpoint_indices : ∀ i : Index,
    atPos i 0 ≠ atPos i 3 ∧ atPos i 1 ≠ atPos i 3 := by decide

private theorem full_menu : ∀ i : Index,
    (supporters 15 (atPos i 0) (atPos i 3)).Perm [i, swapMiddle i] := by decide

private theorem triple_menu : ∀ i : Index,
    (supporters (without (atPos i 0)) (atPos i 1) (atPos i 3)).Perm
      [i, swapFirst i, swapMiddle (swapFirst i), rotate i] := by decide

theorem middle_neg (w : Index → ℝ) (hw : Invisible w) (i : Index) :
    w (swapMiddle i) = - w i := by
  have h := hw 15 (atPos i 0) (atPos i 3) (endpoint_indices i).1
  unfold weight at h
  rw [((full_menu i).map w).sum_eq] at h
  simp at h
  linarith

theorem rotate_neg (w : Index → ℝ) (hw : Invisible w) (i : Index) :
    w (rotate i) = - w i := by
  have h := hw (without (atPos i 0)) (atPos i 1) (atPos i 3) (endpoint_indices i).2
  unfold weight at h
  rw [((triple_menu i).map w).sum_eq] at h
  simp at h
  linarith [middle_neg w hw (swapFirst i)]

def inversions : List Item → Nat
  | [] => 0
  | x :: xs => (xs.filter (fun y => decide (y < x))).length + inversions xs

def odd (i : Index) : Bool := (inversions (rank i)) % 2 == 1

def walk (i : Index) : List Bool → Index
  | [] => i
  | step :: tail => walk (if step then rotate i else swapMiddle i) tail

def flips : List Bool → Bool
  | [] => false
  | _ :: tail => !(flips tail)

/-- Concrete generator words. Their endpoints and parities are kernel-checked. -/
def words : List (List Bool) :=
  [[],
   [true, false, true, true, true],
   [false],
   [false, true, false, true, true, true],
   [true, true, false, true],
   [false, true, true, false, true],
   [false, true, false, true, true],
   [false, true, true, false],
   [false, true, false, true, true, false],
   [true],
   [false, true, true],
   [true, false],
   [true, false, true, true],
   [true, true, false],
   [true, false, true, true, false],
   [false, true],
   [true, true],
   [false, true, false],
   [true, true, true],
   [false, true, true, true],
   [false, true, false, true],
   [true, true, false, true, true],
   [true, false, true],
   [false, true, true, false, true, true]]

private theorem check_words : ∀ i : Index,
    walk 0 (words.getD i.val []) = i ∧ flips (words.getD i.val []) = odd i := by decide

private theorem walk_rule (w : Index → ℝ) (hw : Invisible w) (i : Index) (p : List Bool) :
    w (walk i p) = if flips p then -w i else w i := by
  induction p generalizing i with
  | nil => rfl
  | cons s t ih =>
    cases s <;> cases h : flips t <;>
      simp [walk, flips, ih, h, middle_neg w hw, rotate_neg w hw]

/-- Necessity in actual best/worst response coordinates. -/
theorem invisible_proportional (w : Index → ℝ) (hw : Invisible w) (i : Index) :
    w i = if odd i then -w 0 else w 0 := by
  simpa only [(check_words i).1, (check_words i).2] using
    walk_rule w hw 0 (words.getD i.val [])

def imbalance : List Index → ℤ
  | [] => 0
  | i :: is => (if odd i then -1 else 1) + imbalance is

private theorem zero_imbalance : ∀ m : Menu, ∀ a b : Item,
    imbalance (supporters m a b) = 0 := by decide

private theorem sum_parity (w : Index → ℝ) (c : ℝ)
    (hw : ∀ i, w i = if odd i then -c else c) (is : List Index) :
    (is.map w).sum = (imbalance is : ℝ) * c := by
  induction is with
  | nil => simp [imbalance]
  | cons i is ih =>
    cases ho : odd i <;> simp [imbalance, ih, hw i, ho] <;> ring

/-- Complete real kernel of the four-alternative best/worst observation map. -/
theorem invisible_iff (w : Index → ℝ) :
    Invisible w ↔ ∃ c : ℝ, ∀ i, w i = if odd i then -c else c := by
  constructor
  · intro h
    exact ⟨w 0, invisible_proportional w h⟩
  · rintro ⟨c, hc⟩ m a b _
    unfold weight
    rw [sum_parity w c hc, zero_imbalance]
    simp

private def parityClass (b : Bool) : Finset Index := Finset.univ.filter fun i => odd i = b

private theorem twelve_each : ∀ b : Bool, (parityClass b).card = 12 := by decide

noncomputable def support (p : Index → ℝ) : Finset Index := by
  classical
  exact Finset.univ.filter (fun i => p i ≠ 0)

private theorem missing_of_small (p : Index → ℝ) (hp : (support p).card ≤ 11) (b : Bool) :
    ∃ i, odd i = b ∧ p i = 0 := by
  classical
  by_contra! h
  have hs : parityClass b ⊆ support p := by
    intro i hi
    have hpar : odd i = b := by simpa [parityClass] using hi
    exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, h i hpar⟩
  have hc := Finset.card_le_card hs
  rw [twelve_each] at hc
  omega

private theorem sum_difference (p q : Index → ℝ) (is : List Index) :
    (is.map (fun i => q i - p i)).sum = (is.map q).sum - (is.map p).sum := by
  induction is with
  | nil => simp
  | cons i is ih => simp [ih]; ring

/-- One population has at most eleven supported rankings. Its rival may use all
24. Equality of all literal observed best/worst frequencies forces equality of
the populations. In fact the proof only needs nonnegativity of the rival. -/
theorem identify_eleven (p q : Index → ℝ) (hp : (support p).card ≤ 11)
    (hq : ∀ i, 0 ≤ q i)
    (reports_agree : ∀ m a b, a ≠ b → weight p m a b = weight q m a b) : p = q := by
  have hz : Invisible (fun i => q i - p i) := by
    intro m a b hab
    unfold weight
    rw [sum_difference]
    exact sub_eq_zero.mpr (reports_agree m a b hab).symm
  obtain ⟨c, hc⟩ := (invisible_iff _).mp hz
  obtain ⟨i, hi, pi⟩ := missing_of_small p hp false
  obtain ⟨j, hj, pj⟩ := missing_of_small p hp true
  have ce := hc i
  have co := hc j
  simp [hi, pi] at ce
  simp [hj, pj] at co
  have hzero : c = 0 := by linarith [hq i, hq j]
  funext k
  have hk := hc k
  simp [hzero] at hk
  linarith

/-- Two equal-size lists of twelve unit masses have identical observations.
Dividing each mass by 12 gives two probability distributions. -/
def parityMass (b : Bool) (i : Index) : ℝ := if odd i = b then 1 else 0

theorem sharp_twelve :
    (support (parityMass false)).card = 12 ∧ (support (parityMass true)).card = 12 ∧
    parityMass false ≠ parityMass true ∧
    ∀ m a b, a ≠ b → weight (parityMass false) m a b = weight (parityMass true) m a b := by
  have hs : ∀ bit, support (parityMass bit) = parityClass bit := by
    intro bit
    classical
    ext k
    simp [support, parityClass, parityMass]
  have hdiff : Invisible (fun i => parityMass false i - parityMass true i) := by
    apply (invisible_iff _).mpr
    refine ⟨1, ?_⟩
    intro i
    cases ho : odd i <;> simp [parityMass, ho]
  refine ⟨by rw [hs, twelve_each], by rw [hs, twelve_each], ?_, ?_⟩
  · intro h
    have he := congrFun h 0
    have heven : odd 0 = false := by decide
    simp [parityMass, heven] at he
  · intro m a b hab
    have h := hdiff m a b hab
    unfold weight at *
    rw [sum_difference] at h
    exact sub_eq_zero.mp h

end BestWorstChoice.FourKernel

#print axioms BestWorstChoice.FourKernel.middle_neg
#print axioms BestWorstChoice.FourKernel.rotate_neg
#print axioms BestWorstChoice.FourKernel.invisible_proportional
#print axioms BestWorstChoice.FourKernel.invisible_iff

#print axioms BestWorstChoice.FourKernel.identify_eleven
#print axioms BestWorstChoice.FourKernel.sharp_twelve
