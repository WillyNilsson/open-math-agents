import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Data.Real.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Nat.Choose.Basic

/-!
Arithmetic and cut arguments for the odd-panel construction. A Boolean string
lists the preferred member of each two-item block. All cut counts are counts
of unordered pairs, and mixture weights range over the nonnegative reals.
-/

noncomputable section
namespace OddPanels

def ones : List Bool → ℕ
  | [] => 0
  | true :: xs => ones xs + 1
  | false :: xs => ones xs

def zeros : List Bool → ℕ
  | [] => 0
  | true :: xs => zeros xs
  | false :: xs => zeros xs + 1

/-- Number of unordered position pairs carrying opposite bits. -/
def disagreements : List Bool → ℕ
  | [] => 0
  | true :: xs => zeros xs + disagreements xs
  | false :: xs => ones xs + disagreements xs

theorem bits_count (xs : List Bool) : ones xs + zeros xs = xs.length := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    cases x <;> simp only [ones, zeros, List.length_cons] <;> omega

theorem disagreements_eq_cut (xs : List Bool) :
    disagreements xs = ones xs * zeros xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    cases x <;> simp only [ones, zeros, disagreements, ih] <;> ring

/-- A cut of an odd complete graph has at most t(t+1) crossing edges. -/
theorem odd_cut_bound (xs : List Bool) (t : ℕ) (h : xs.length = 2*t+1) :
    disagreements xs ≤ t*(t+1) := by
  rw [disagreements_eq_cut]
  have hs : ones xs + zeros xs = 2*t+1 := (bits_count xs).trans h
  have hz : (ones xs : ℤ) + (zeros xs : ℤ) = 2*(t : ℤ)+1 := by exact_mod_cast hs
  have goal : (ones xs : ℤ)*(zeros xs : ℤ) ≤ (t : ℤ)*(t+1) := by
    by_cases hle : (ones xs : ℤ) ≤ t
    · have hge : (t : ℤ) + 1 ≤ zeros xs := by omega
      nlinarith [mul_nonneg (sub_nonneg.mpr hle) (sub_nonneg.mpr hge)]
    · have hge : (t : ℤ) + 1 ≤ ones xs := by omega
      have hle' : (zeros xs : ℤ) ≤ t := by omega
      nlinarith [mul_nonneg (sub_nonneg.mpr hle') (sub_nonneg.mpr hge)]
  exact_mod_cast goal

/-- Duplicating a bit of a balanced string attains the odd cut bound,
regardless of the value of the duplicated bit. -/
theorem balanced_duplicate_attains (xs : List Bool) (b : Bool) (t : ℕ)
    (hp : ones xs = t) (hm : zeros xs = t) :
    disagreements (b :: xs) = t*(t+1) := by
  rw [disagreements_eq_cut]
  cases b
  · simp only [ones, zeros, hp, hm]
  · simp only [ones, zeros, hp, hm]; ring

def pairDisagreement (t : ℕ) : ℝ := t / (2*(t : ℝ)-1)

def oddPairCount (t : ℕ) : ℕ := (2*t+1)*t

theorem oddPairCount_eq_choose (t : ℕ) :
    oddPairCount t = (2*t+1).choose 2 := by
  rw [Nat.choose_two_right]
  simp only [Nat.add_sub_cancel]
  rw [show (2*t+1)*(2*t) = ((2*t+1)*t)*2 by ring]
  simp [oddPairCount]

/-- Sampling two distinct coordinates of a randomly permuted balanced urn:
there are t choices of either sign on draw one, then t of the other sign. -/
theorem balanced_urn_pair_law (t : ℕ) (ht : 1 ≤ t) :
    (t : ℝ)/(2*t) * ((t : ℝ)/(2*t-1)) +
    (t : ℝ)/(2*t) * ((t : ℝ)/(2*t-1)) = pairDisagreement t := by
  have hq : (1 : ℝ) ≤ t := by exact_mod_cast ht
  have ht0 : (t : ℝ) ≠ 0 := by linarith
  have hd : 2*(t : ℝ)-1 ≠ 0 := by linarith
  unfold pairDisagreement
  field_simp
  ring

/-- All but one pair at the proposed pair probability exactly saturate the
ordinary cut bound. The full set exceeds the bound by one pair probability. -/
theorem one_missing_pair_exact (t : ℕ) (ht : 1 ≤ t) :
    ((oddPairCount t : ℝ) - 1) * pairDisagreement t = (t : ℝ)*(t+1) := by
  have hq : (1 : ℝ) ≤ t := by exact_mod_cast ht
  have hn : 2*(t : ℝ)-1 ≠ 0 := by linarith
  simp only [oddPairCount, pairDisagreement, Nat.cast_mul, Nat.cast_add, Nat.cast_one,
    Nat.cast_ofNat]
  field_simp
  ring

theorem exact_excess (t : ℕ) (ht : 1 ≤ t) :
    (oddPairCount t : ℝ) * pairDisagreement t =
      (t : ℝ)*(t+1) + pairDisagreement t := by
  have h := one_missing_pair_exact t ht
  linarith

theorem pairDisagreement_pos (t : ℕ) (ht : 1 ≤ t) : 0 < pairDisagreement t := by
  have hq : (1 : ℝ) ≤ t := by exact_mod_cast ht
  exact div_pos (by linarith) (by linarith)

abbrev Mixture := List (ℝ × List Bool)
def mass (mix : Mixture) : ℝ := (mix.map Prod.fst).sum
def expectedCut (mix : Mixture) : ℝ :=
  (mix.map (fun p => p.1 * (disagreements p.2 : ℝ))).sum

/-- The cut inequality is valid for every finite nonnegative mixture of
unrestricted sign patterns. -/
theorem mixture_cut_bound (mix : Mixture) (t : ℕ)
    (hm : ∀ p ∈ mix, 0 ≤ p.1 ∧ p.2.length = 2*t+1) :
    expectedCut mix ≤ mass mix * ((t : ℝ)*(t+1)) := by
  induction mix with
  | nil => simp [expectedCut, mass]
  | cons p ps ih =>
    obtain ⟨hp, hl⟩ := hm p (by simp)
    have hcut : (disagreements p.2 : ℝ) ≤ (t : ℝ)*(t+1) := by
      exact_mod_cast odd_cut_bound p.2 t hl
    have hh := mul_le_mul_of_nonneg_left hcut hp
    have ht := ih fun x hx => hm x (by simp [hx])
    simp only [expectedCut, mass, List.map_cons, List.sum_cons] at ht ⊢
    linarith

theorem no_real_mixture (mix : Mixture) (t : ℕ) (ht : 1 ≤ t)
    (hm : ∀ p ∈ mix, 0 ≤ p.1 ∧ p.2.length = 2*t+1) (hs : mass mix = 1) :
    expectedCut mix < (oddPairCount t : ℝ) * pairDisagreement t := by
  have h := mixture_cut_bound mix t hm
  rw [hs, one_mul] at h
  rw [exact_excess t ht]
  linarith [pairDisagreement_pos t ht]

/-- Each menu can demand the joint distribution of only one pair of
orientations. With fewer menus than pairs some pair is unqueried. -/
theorem missing_pair {M E : Type*} [DecidableEq E] (menus : Finset M)
    (pairs : Finset E) (tag : M → Option E) (h : menus.card < pairs.card) :
    ∃ e ∈ pairs, ∀ m ∈ menus, tag m ≠ some e := by
  classical
  by_contra! hcover
  have sub : pairs.image some ⊆ menus.image tag := by
    intro x hx
    obtain ⟨e, he, rfl⟩ := Finset.mem_image.mp hx
    obtain ⟨m, hm, htag⟩ := hcover e he
    exact Finset.mem_image.mpr ⟨m, hm, htag⟩
  have hle := Finset.card_le_card sub
  rw [Finset.card_image_of_injective _ (Option.some_injective E)] at hle
  have hb := Finset.card_image_le (s := menus) (f := tag)
  omega

/-- Identify two orientations to realize a table with that pair unqueried. -/
def identify {G : Type*} [DecidableEq G] (a b x : G) : G :=
  if x = b then a else x

theorem identify_collides_only_on_missing_pair {G : Type*} [DecidableEq G]
    (a b x y : G) (hxy : x ≠ y)
    (h : identify a b x = identify a b y) :
    (x = a ∧ y = b) ∨ (x = b ∧ y = a) := by
  by_cases hx : x = b <;> by_cases hy : y = b <;>
    simp [identify, hx, hy] at h <;> grind

end OddPanels

#print axioms OddPanels.no_real_mixture
#print axioms OddPanels.balanced_duplicate_attains

#print axioms OddPanels.missing_pair
#print axioms OddPanels.identify_collides_only_on_missing_pair

#print axioms OddPanels.balanced_urn_pair_law
#print axioms OddPanels.one_missing_pair_exact
#print axioms OddPanels.oddPairCount_eq_choose
