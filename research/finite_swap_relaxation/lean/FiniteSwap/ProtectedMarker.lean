import Mathlib

/-!
# Protected markers on the actual integer lattice

The Boolean recursion deletes a mark at stage `s+1` precisely when a
previous-stage mark stands `s+1` sites to its left. We prove deletion,
separation, finite causal dependence, persistence of an isolated anchor,
and global erasure of an interior discrepancy between two empty buffers.

Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

namespace FiniteSwap

abbrev IntegerConfiguration := ℤ → Bool

def protectedMarker : ℕ → IntegerConfiguration → IntegerConfiguration
  | 0, eta => eta
  | s + 1, eta => fun i =>
      protectedMarker s eta i && !(protectedMarker s eta (i - ((s+1 : ℕ) : ℤ)))

def protectedMarkerRadius : ℕ → ℕ
  | 0 => 0
  | s + 1 => protectedMarkerRadius s + (s+1)

theorem protectedMarker_radius_twice (s : ℕ) :
    2 * protectedMarkerRadius s = s * (s+1) := by
  induction s with
  | zero => rfl
  | succ s ih =>
      simp only [protectedMarkerRadius]
      nlinarith

theorem protectedMarker_radius_ge_level (s : ℕ) :
    s ≤ protectedMarkerRadius s := by
  induction s with
  | zero => rfl
  | succ s ih => simp only [protectedMarkerRadius]; omega

theorem protectedMarker_succ_true_iff (s : ℕ) (eta : IntegerConfiguration) (i : ℤ) :
    protectedMarker (s+1) eta i = true ↔
      protectedMarker s eta i = true ∧
      protectedMarker s eta (i - ((s+1 : ℕ) : ℤ)) = false := by
  simp only [protectedMarker]
  cases protectedMarker s eta i <;>
    cases protectedMarker s eta (i - ((s+1 : ℕ) : ℤ)) <;> decide

/-- Deletion is irreversible as the cutoff grows. -/
theorem protectedMarker_true_of_le (eta : IntegerConfiguration) (i : ℤ)
    {s t : ℕ} (hst : s ≤ t) (ht : protectedMarker t eta i = true) :
    protectedMarker s eta i = true := by
  induction t with
  | zero =>
      have hs : s = 0 := by omega
      subst s
      exact ht
  | succ t ih =>
      by_cases hs : s ≤ t
      · exact ih hs ((protectedMarker_succ_true_iff t eta i).mp ht).1
      · have heq : s = t+1 := by omega
        subst s
        exact ht

theorem protectedMarker_true_initial (s : ℕ) (eta : IntegerConfiguration) (i : ℤ)
    (h : protectedMarker s eta i = true) : eta i = true :=
  protectedMarker_true_of_le eta i (Nat.zero_le s) h

theorem protectedMarker_false_of_initial (s : ℕ) (eta : IntegerConfiguration) (i : ℤ)
    (h : eta i = false) : protectedMarker s eta i = false := by
  apply Bool.eq_false_iff.mpr
  intro ht
  have hi := protectedMarker_true_initial s eta i ht
  rw [h] at hi
  contradiction

/-- Distinct level-s marks have distance at least s+1. -/
theorem protectedMarker_separation (s : ℕ) (eta : IntegerConfiguration) (x y : ℤ)
    (hxy : x < y) (hx : protectedMarker s eta x = true)
    (hy : protectedMarker s eta y = true) : (s : ℤ) < y-x := by
  induction s with
  | zero => omega
  | succ s ih =>
      have hx' := ((protectedMarker_succ_true_iff s eta x).mp hx).1
      have hy' := (protectedMarker_succ_true_iff s eta y).mp hy
      have hgap := ih hx' hy'.1
      by_contra hn
      have heq : y - ((s+1 : ℕ) : ℤ) = x := by omega
      have hz := hy'.2
      rw [heq, hx'] at hz
      contradiction

/-- The exact one-sided causal window has triangular radius. -/
theorem protectedMarker_causal (s : ℕ) (eta xi : IntegerConfiguration) (i : ℤ)
    (hagree : ∀ j : ℤ, i - (protectedMarkerRadius s : ℤ) ≤ j → j ≤ i →
      eta j = xi j) :
    protectedMarker s eta i = protectedMarker s xi i := by
  induction s generalizing i with
  | zero => exact hagree i (by simp [protectedMarkerRadius]) (le_refl i)
  | succ s ih =>
      have hr : (protectedMarkerRadius (s+1) : ℤ) =
          (protectedMarkerRadius s : ℤ) + ((s+1 : ℕ) : ℤ) := by
        simp only [protectedMarkerRadius, Nat.cast_add]
      have hhere : protectedMarker s eta i = protectedMarker s xi i := by
        apply ih
        intro j hj hji
        apply hagree j _ hji
        rw [hr]
        omega
      have hprev : protectedMarker s eta (i - ((s+1 : ℕ) : ℤ)) =
          protectedMarker s xi (i - ((s+1 : ℕ) : ℤ)) := by
        apply ih
        intro j hj hji
        apply hagree j
        · rw [hr]; omega
        · omega
      simp only [protectedMarker, hhere, hprev]

theorem protectedMarker_left_agreement (s : ℕ) (eta xi : IntegerConfiguration)
    (a i : ℤ) (hi : i < a)
    (hagree : ∀ j : ℤ, j < a → eta j = xi j) :
    protectedMarker s eta i = protectedMarker s xi i := by
  apply protectedMarker_causal
  intro j _ hji
  exact hagree j (lt_of_le_of_lt hji hi)

/-- Initial differences confined to [a,b] can only reach [a,b+R_s]. -/
theorem protectedMarker_difference_range (s : ℕ) (eta xi : IntegerConfiguration)
    (a b i : ℤ)
    (hagree : ∀ j : ℤ, j < a ∨ b < j → eta j = xi j)
    (hi : i < a ∨ b + (protectedMarkerRadius s : ℤ) < i) :
    protectedMarker s eta i = protectedMarker s xi i := by
  apply protectedMarker_causal
  intro j hj hji
  apply hagree
  rcases hi with hi | hi
  · left; omega
  · right; omega

/-- A mark with no original predecessor at the first s distances survives
every deletion through stage s. -/
theorem protectedMarker_anchor (s : ℕ) (eta : IntegerConfiguration) (a : ℤ)
    (ha : eta a = true)
    (hzero : ∀ j : ℤ, a - (s : ℤ) ≤ j → j < a → eta j = false) :
    protectedMarker s eta a = true := by
  induction s with
  | zero => exact ha
  | succ s ih =>
      apply (protectedMarker_succ_true_iff s eta a).mpr
      constructor
      · apply ih
        intro j hj hja
        exact hzero j (by omega) hja
      · apply protectedMarker_false_of_initial
        apply hzero <;> omega

/-- A common zero buffer of length ell prevents an interior discrepancy
from reaching its entire right exterior during the first ell stages. -/
theorem protectedMarker_right_buffer_agreement (ell : ℕ)
    (eta xi : IntegerConfiguration) (b : ℤ)
    (hagree : ∀ i : ℤ, b < i → eta i = xi i)
    (hzero : ∀ i : ℤ, b < i → i ≤ b + (ell : ℤ) → eta i = false) :
    ∀ t : ℕ, t ≤ ell → ∀ i : ℤ, b < i →
      protectedMarker t eta i = protectedMarker t xi i := by
  intro t
  induction t with
  | zero => intro _ i hi; exact hagree i hi
  | succ t ih =>
      intro ht i hi
      by_cases hib : i ≤ b + (ell : ℤ)
      · have he := hzero i hi hib
        have hx : xi i = false := by rw [← hagree i hi]; exact he
        rw [protectedMarker_false_of_initial _ _ _ he,
          protectedMarker_false_of_initial _ _ _ hx]
      · have hti : protectedMarker t eta i = protectedMarker t xi i :=
          ih (by omega) i hi
        have htp : protectedMarker t eta (i - ((t+1 : ℕ) : ℤ)) =
            protectedMarker t xi (i - ((t+1 : ℕ) : ℤ)) :=
          ih (by omega) _ (by omega)
        simp only [protectedMarker, hti, htp]

/-- The full two-buffer isolation lemma, for arbitrary interior differences. -/
theorem protectedMarker_isolation (ell : ℕ) (eta xi : IntegerConfiguration)
    (a b : ℤ) (hspan : b-a = (ell : ℤ))
    (ha : eta a = true) (hxa : xi a = true)
    (hagree : ∀ i : ℤ, i < a ∨ b < i → eta i = xi i)
    (hzero : ∀ i : ℤ,
      (a-(ell : ℤ) ≤ i ∧ i < a) ∨ (b < i ∧ i ≤ b+(ell : ℤ)) → eta i = false) :
    protectedMarker ell eta = protectedMarker ell xi := by
  have hea : protectedMarker ell eta a = true := by
    apply protectedMarker_anchor ell eta a ha
    intro j hj hja
    exact hzero j (Or.inl ⟨hj, hja⟩)
  have hia : protectedMarker ell xi a = true := by
    apply protectedMarker_anchor ell xi a hxa
    intro j hj hja
    rw [← hagree j (Or.inl hja)]
    exact hzero j (Or.inl ⟨hj, hja⟩)
  funext i
  by_cases hil : i < a
  · exact protectedMarker_left_agreement ell eta xi a i hil
      (fun j hj => hagree j (Or.inl hj))
  by_cases hir : b < i
  · exact protectedMarker_right_buffer_agreement ell eta xi b
      (fun j hj => hagree j (Or.inr hj))
      (fun j hj hjb => hzero j (Or.inr ⟨hj, hjb⟩)) ell (le_refl ell) i hir
  by_cases hi : i = a
  · subst i; rw [hea, hia]
  have hze : protectedMarker ell eta i = false := by
    apply Bool.eq_false_iff.mpr
    intro hmark
    have hsep := protectedMarker_separation ell eta a i (by omega) hea hmark
    omega
  have hzi : protectedMarker ell xi i = false := by
    apply Bool.eq_false_iff.mpr
    intro hmark
    have hsep := protectedMarker_separation ell xi a i (by omega) hia hmark
    omega
  rw [hze, hzi]

theorem protectedMarker_equal_of_le (eta xi : IntegerConfiguration)
    {ell s : ℕ} (hls : ell ≤ s)
    (heq : protectedMarker ell eta = protectedMarker ell xi) :
    protectedMarker s eta = protectedMarker s xi := by
  induction s with
  | zero =>
      have hl : ell = 0 := by omega
      subst ell
      exact heq
  | succ s ih =>
      by_cases hs : ell ≤ s
      · have hh := ih hs
        funext i
        simp only [protectedMarker, hh]
      · have hl : ell = s+1 := by omega
        subst ell
        exact heq

/-- A discrepancy surviving beyond an interval's span forces an original
occupied seed in one of the two adjacent buffers. -/
theorem protectedMarker_discrepancy_buffer_seed (ell s : ℕ)
    (eta xi : IntegerConfiguration) (a b : ℤ)
    (hspan : b-a = (ell : ℤ)) (hls : ell ≤ s)
    (ha : eta a = true) (hxa : xi a = true)
    (hagree : ∀ i : ℤ, i < a ∨ b < i → eta i = xi i)
    (hdiff : protectedMarker s eta ≠ protectedMarker s xi) :
    ∃ i : ℤ, eta i = true ∧
      ((a-(ell : ℤ) ≤ i ∧ i < a) ∨ (b < i ∧ i ≤ b+(ell : ℤ))) := by
  classical
  by_contra hn
  apply hdiff
  apply protectedMarker_equal_of_le eta xi hls
  apply protectedMarker_isolation ell eta xi a b hspan ha hxa hagree
  intro i hi
  apply Bool.eq_false_iff.mpr
  intro hit
  exact hn ⟨i, hit, hi⟩

end FiniteSwap
