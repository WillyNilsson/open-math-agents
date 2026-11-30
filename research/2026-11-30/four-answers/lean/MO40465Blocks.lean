import Mathlib.Tactic
import Mathlib.LinearAlgebra.Dimension.Constructions

open Finset
namespace MO40465
noncomputable section

/-- The potential on the n interior vertices, extended by zero at both ends. -/
def pad {n : ℕ} (v : Fin n → ℚ) (j : ℕ) : ℚ :=
  if hj : 0 < j ∧ j ≤ n then v ⟨j-1, by omega⟩ else 0

def flux {n : ℕ} (c : ℕ → ℚ) (v : Fin n → ℚ) (j : ℕ) : ℚ :=
  c j * (pad v (j+1)-pad v j)

/-- The row indexed i of the interior tridiagonal Dirichlet operator vanishes
exactly when the flux on its left edge equals that on its right edge. -/
def IsSol {n : ℕ} (c : ℕ → ℚ) (v : Fin n → ℚ) : Prop :=
  ∀ j < n, flux c v j = flux c v (j+1)

def resistance (c : ℕ → ℚ) (j : ℕ) : ℚ :=
  ∑ i ∈ range j, (c i)⁻¹

def shape (n : ℕ) (c : ℕ → ℚ) (i : Fin n) : ℚ :=
  resistance c (i.val+1)

private theorem interior {n : ℕ} (v : Fin n → ℚ) (i : Fin n) :
    pad v (i.val+1) = v i := by
  simp [pad, i.isLt]

private theorem reconstruct {n : ℕ} {c : ℕ → ℚ}
    (hc : ∀ i ≤ n, c i ≠ 0) {v : Fin n → ℚ} (hv : IsSol c v) :
    ∀ j ≤ n+1, pad v j = flux c v 0 * resistance c j := by
  have hconstant : ∀ j ≤ n, flux c v j = flux c v 0 := by
    intro j
    induction j with
    | zero => simp
    | succ k ih => intro hk; rw [← hv k (by omega), ih (by omega)]
  intro j
  induction j with
  | zero => simp [pad,resistance]
  | succ k ih =>
    intro hk
    have hk' : k ≤ n := by omega
    have h := hconstant k hk'
    change c k * (pad v (k+1)-pad v k) = flux c v 0 at h
    have hinc : pad v (k+1)-pad v k = flux c v 0 * (c k)⁻¹ := by
      apply (mul_left_cancel₀ (hc k hk'))
      rw [h]; field_simp [hc k hk']
    rw [resistance, sum_range_succ]
    change _ = _ * (resistance c k + _)
    rw [mul_add, ← ih (by omega)]
    linarith

private theorem padded_shape {n : ℕ} (c : ℕ → ℚ) (hs : resistance c (n+1) = 0)
    (q : ℚ) (j : ℕ) (hj : j ≤ n+1) :
    pad (q • shape n c) j = q * resistance c j := by
  by_cases hz : j = 0
  · subst j; simp [pad,resistance]
  by_cases hl : j ≤ n
  · have hp : 0 < j := by omega
    simp [pad,hp,hl,shape,Nat.sub_add_cancel (show 1 ≤ j by omega)]
  · have hh : j = n+1 := by omega
    subst j; simp [pad,hs]

private theorem isSol_shape {n : ℕ} {c : ℕ → ℚ}
    (hc : ∀ i ≤ n, c i ≠ 0) (hs : resistance c (n+1) = 0) (q : ℚ) :
    IsSol c (q • shape n c) := by
  have h (j : ℕ) (hj : j ≤ n) : flux c (q • shape n c) j = q := by
    rw [flux,padded_shape c hs _ _ (by omega),padded_shape c hs _ _ (by omega)]
    simp only [resistance, sum_range_succ, mul_add, add_sub_cancel_left]
    field_simp [hc j hj]
  intro i hi
  rw [h i (by omega), h (i+1) (by omega)]

/-- Complete parametrization, including the exact boundary obstruction on flux. -/
theorem dirichlet_kernel {n : ℕ} {c : ℕ → ℚ} (hc : ∀ i ≤ n, c i ≠ 0)
    (v : Fin n → ℚ) :
    IsSol c v ↔ ∃ q : ℚ, q * resistance c (n+1) = 0 ∧ v = q • shape n c := by
  constructor
  · intro hv
    have hrec := reconstruct hc hv
    refine ⟨flux c v 0, ?_, ?_⟩
    · rw [← hrec _ le_rfl]; simp [pad]
    · funext i
      rw [← interior v i, hrec (i.val+1) (by omega)]
      rfl
  · rintro ⟨q, hz, rfl⟩
    rcases mul_eq_zero.mp hz with h | h
    · subst q
      simp [IsSol,flux,pad]
    · exact isSol_shape hc h q

theorem shape_ne_zero {n : ℕ} (hn : 0 < n) {c : ℕ → ℚ} (hc : c 0 ≠ 0) :
    shape n c ≠ 0 := by
  intro h
  have hh := congrFun h (⟨0,hn⟩ : Fin n)
  simpa [shape,resistance] using hc (by simpa [shape,resistance] using hh)

private theorem pad_add {n : ℕ} (u v : Fin n → ℚ) (j : ℕ) :
    pad (u+v) j = pad u j + pad v j := by
  unfold pad; split <;> simp

private theorem pad_smul {n : ℕ} (q : ℚ) (v : Fin n → ℚ) (j : ℕ) :
    pad (q • v) j = q * pad v j := by
  unfold pad; split <;> simp

/-- The map with off-diagonal value −c(i+1), diagonal c(i)+c(i+1). -/
def lap (n : ℕ) (c : ℕ → ℚ) : (Fin n → ℚ) →ₗ[ℚ] (Fin n → ℚ) where
  toFun v := fun i => flux c v i.val - flux c v (i.val+1)
  map_add' u v := by
    funext i
    simp only [flux,pad_add,Pi.add_apply]
    ring
  map_smul' q v := by
    funext i
    simp only [flux,pad_smul,Pi.smul_apply,RingHom.id_apply,smul_eq_mul]
    ring

private theorem mem_ker {n : ℕ} {c : ℕ → ℚ} (v : Fin n → ℚ) :
    v ∈ LinearMap.ker (lap n c) ↔ IsSol c v := by
  rw [LinearMap.mem_ker]
  constructor
  · intro H j hj
    exact sub_eq_zero.mp (congrFun H ⟨j,hj⟩)
  · intro H
    funext i
    exact sub_eq_zero.mpr (H i.val i.isLt)

/-- The exact nullity of the n by n tridiagonal operator for all nonzero
rational conductances on the n+1 edges. -/
theorem nullity {n : ℕ} (hn : 0 < n) {c : ℕ → ℚ} (hc : ∀ i ≤ n, c i ≠ 0) :
    Module.finrank ℚ (LinearMap.ker (lap n c)) =
      if resistance c (n+1) = 0 then 1 else 0 := by
  by_cases h : resistance c (n+1) = 0
  · rw [if_pos h]
    have hk : LinearMap.ker (lap n c) = Submodule.span ℚ {shape n c} := by
      ext v
      rw [mem_ker,dirichlet_kernel hc,Submodule.mem_span_singleton]
      simp [h,eq_comm]
    rw [hk,finrank_span_singleton (shape_ne_zero hn (hc 0 (by omega)))]
  · rw [if_neg h]
    have hk : LinearMap.ker (lap n c) = ⊥ := by
      ext v
      rw [mem_ker,dirichlet_kernel hc,Submodule.mem_bot]
      simp [h]
    simp [hk]

end
end MO40465

#print axioms MO40465.dirichlet_kernel
#print axioms MO40465.shape_ne_zero

#print axioms MO40465.nullity

namespace MO40465
open Finset
noncomputable section

/-- The two edge conductances shared by all the constructions. -/
def signValue (b : Bool) : ℚ := if b then -1 else 1

/-- A positive block has m positive signs and m-2 negative signs.
A negative block has 2(m-1) negative signs. -/
def signBlock (m : ℕ) (negative : Bool) : List Bool :=
  if negative then List.replicate (2 * (m - 1)) true
  else List.replicate m false ++ List.replicate (m - 2) true

def edgeWord (m r : ℕ) (s : Finset ℕ) : List Bool :=
  (List.ofFn (fun i : Fin r => signBlock m (decide (i.val ∈ s)))).flatten

def wordConductance (w : List Bool) (i : ℕ) : ℚ :=
  signValue (w[i]?.getD false)

theorem resistance_word (w : List Bool) :
    resistance (wordConductance w) w.length = (w.map signValue).sum := by
  induction w with
  | nil => simp [resistance]
  | cons b w ih =>
    simp only [resistance] at ih ⊢
    rw [List.length_cons, sum_range_succ']
    simp only [wordConductance, List.getElem?_cons_succ] at ih ⊢
    rw [ih]
    cases b <;> simp [signValue, add_comm]

theorem block_length (m : ℕ) (hm : 2 ≤ m) (b : Bool) :
    (signBlock m b).length = 2 * (m-1) := by
  cases b <;> simp [signBlock]
  omega

theorem block_sum (m : ℕ) (hm : 2 ≤ m) (b : Bool) :
    ((signBlock m b).map signValue).sum =
        2 - (if b then 2 * (m : ℚ) else 0) := by
  cases b <;> simp [signBlock, signValue, Nat.cast_sub (by omega : 2 ≤ m),
    Nat.cast_sub (by omega : 1 ≤ m)]
  all_goals ring


theorem edgeWord_length (m r : ℕ) (hm : 2 ≤ m) (s : Finset ℕ) :
    (edgeWord m r s).length = r * (2 * (m-1)) := by
  simp [edgeWord, List.length_flatten, List.map_ofFn, Function.comp_def,
    block_length m hm]

theorem edgeWord_resistance (m r : ℕ) (hm : 2 ≤ m) (s : Finset ℕ)
    (hs : s ⊆ range r) :
    resistance (wordConductance (edgeWord m r s)) (edgeWord m r s).length =
      2 * ((r : ℚ) - m * s.card) := by
  rw [resistance_word]
  simp only [edgeWord, List.map_flatten, List.sum_flatten, List.map_ofFn, Function.comp_def,
    List.sum_ofFn, block_sum m hm, decide_eq_true_eq, Finset.sum_sub_distrib]
  rw [Fin.sum_univ_eq_sum_range (fun i => if i ∈ s then 2 * (m : ℚ) else 0) r,
    ← Finset.sum_filter]
  have hfilter : {x ∈ range r | x ∈ s} = s := by
    ext x
    constructor
    · intro h; exact (mem_filter.mp h).2
    · intro h; exact mem_filter.mpr ⟨hs h,h⟩
  rw [hfilter]
  simp
  ring


/-- Exact nullity after encoding any macro-word by the common edge alphabet {-1,+1}. -/
theorem encoded_nullity (m r : ℕ) (hm : 2 ≤ m) (hr : 0 < r)
    (s : Finset ℕ) (hs : s ⊆ range r) :
    Module.finrank ℚ (LinearMap.ker (lap ((edgeWord m r s).length-1)
      (wordConductance (edgeWord m r s)))) =
      if r = m * s.card then 1 else 0 := by
  have hlen : 2 ≤ (edgeWord m r s).length := by
    rw [edgeWord_length m r hm]
    have ha : 1 ≤ m-1 := by omega
    have hmul := Nat.mul_le_mul (show 1 ≤ r by omega) (Nat.mul_le_mul_left 2 ha)
    omega
  rw [nullity (by omega) (fun i _ => by
    simp only [wordConductance,signValue]
    split <;> norm_num)]
  rw [show (edgeWord m r s).length - 1 + 1 = (edgeWord m r s).length by omega,
    edgeWord_resistance m r hm s hs]
  congr 1
  apply propext
  rw [mul_eq_zero, sub_eq_zero]
  norm_num
  exact_mod_cast Iff.rfl

/-- Total nullity of the matrices indexed by all r-letter macro-words, with each
choice of negative-block positions represented once by its subset of range r. -/
theorem encoded_coefficient (m r : ℕ) (hm : 2 ≤ m) (hr : 0 < r) :
    ∑ s ∈ (range r).powerset, Module.finrank ℚ (LinearMap.ker
      (lap ((edgeWord m r s).length-1) (wordConductance (edgeWord m r s)))) =
      if m ∣ r then r.choose (r/m) else 0 := by
  rw [Finset.sum_congr rfl (fun s hs => encoded_nullity m r hm hr s (mem_powerset.mp hs)),
    sum_boole]
  by_cases hd : m ∣ r
  · rw [if_pos hd]
    have heq : {s ∈ (range r).powerset | r = m*s.card} =
        (range r).powersetCard (r/m) := by
      ext s
      simp [mem_powersetCard,
        Nat.eq_div_iff_mul_eq_left (show m ≠ 0 by omega) hd, mul_comm]
    simp [heq]
  · rw [if_neg hd]
    simp only [Nat.cast_id, Finset.card_eq_zero]
    apply Finset.filter_eq_empty_iff.mpr
    intro s hs h
    exact hd ⟨s.card,h⟩
end
end MO40465

#print axioms MO40465.encoded_coefficient
