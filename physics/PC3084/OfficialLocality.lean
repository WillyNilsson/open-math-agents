import Challenge
import AdmissibilityBounds

/-!
# Bridge to the actual registered support and locality definitions

This optional module imports the Challenge.lean supplied with the official task.
That task file is not redistributed here. Its original unproved target declarations
are never used; the printed axiom closures below audit that separation.
-/

open scoped BigOperators Matrix.Norms.L2Operator
open PC3084.QubitTensor PC3084.JordanWigner PC3084.AdmissibilityBounds

namespace PC3084.OfficialLocality

noncomputable section

abbrev qubitDim (N : ℕ) : Fin N → ℕ := fun _ ↦ 2

variable {N : ℕ}

/-- The concrete single-site tensor is exactly the official onSite embedding. -/
theorem official_onSite_eq (i : Fin N) (A : Local) :
    PC003084.onSite (d := qubitDim N) i A = QubitTensor.onSite i A := by
  ext x y
  rw [QubitTensor.onSite_apply]
  simp [PC003084.onSite, PC003084.embed]

/-- A tensor matrix with identity factors outside a support is its official
embedding from precisely that support. -/
theorem official_embed_tensor (s : Finset (Fin N)) (A : Fin N → Local)
    (hA : ∀ i, i ∉ s → A i = 1) :
    PC003084.embed (d := qubitDim N) s (tensor (fun i : s ↦ A i.1)) = tensor A := by
  ext x y
  classical
  change (if ∀ i, i ∉ s → x i = y i then
    (∏ i : s, A i.1 (x i.1) (y i.1)) else 0) = ∏ i, A i (x i) (y i)
  by_cases h : ∀ i, i ∉ s → x i = y i
  · rw [ite_eq_left h]
    calc
      (∏ i : s, A i.1 (x i.1) (y i.1)) = ∏ i ∈ s, A i (x i) (y i) :=
        Finset.prod_coe_sort s (fun i ↦ A i (x i) (y i))
      _ = ∏ i, A i (x i) (y i) := ?_
    apply Finset.prod_subset s.subset_univ
    intro i hi hnot
    rw [hA i hnot]
    simp [Matrix.one_apply, h i hnot]
  · rw [ite_eq_right h]
    push Not at h
    obtain ⟨i, hnot, hxy⟩ := h
    symm
    apply Finset.prod_eq_zero (Finset.mem_univ i)
    rw [hA i hnot]
    simp [hxy]

theorem official_embed_zero (s : Finset (Fin N)) :
    PC003084.embed (d := qubitDim N) s 0 = 0 := by
  ext x y
  simp [PC003084.embed]

theorem official_embed_add (s : Finset (Fin N))
    (A B : Matrix (PC003084.LocalConfiguration (qubitDim N) s)
      (PC003084.LocalConfiguration (qubitDim N) s) ℂ) :
    PC003084.embed s (A + B) = PC003084.embed s A + PC003084.embed s B := by
  ext x y
  simp only [PC003084.embed, Matrix.add_apply]
  split <;> simp

theorem official_embed_smul (s : Finset (Fin N)) (z : ℂ)
    (A : Matrix (PC003084.LocalConfiguration (qubitDim N) s)
      (PC003084.LocalConfiguration (qubitDim N) s) ℂ) :
    PC003084.embed s (z • A) = z • PC003084.embed s A := by
  ext x y
  simp only [PC003084.embed, Matrix.smul_apply, smul_eq_mul]
  split <;> simp

theorem isKLocal_zero (k : ℕ) :
    PC003084.IsKLocal (d := qubitDim N) k 0 := by
  refine ⟨fun _ ↦ 0, ?_⟩
  simp [official_embed_zero]

theorem isKLocal_add {k : ℕ} {A B : Operator (Fin N)}
    (hA : PC003084.IsKLocal (d := qubitDim N) k A)
    (hB : PC003084.IsKLocal (d := qubitDim N) k B) :
    PC003084.IsKLocal (d := qubitDim N) k (A + B) := by
  obtain ⟨a, ha⟩ := hA
  obtain ⟨b, hb⟩ := hB
  refine ⟨fun s ↦ a s + b s, ?_⟩
  simp only [official_embed_add, Finset.sum_add_distrib, ← ha, ← hb]

theorem isKLocal_smul {k : ℕ} {A : Operator (Fin N)} (z : ℂ)
    (hA : PC003084.IsKLocal (d := qubitDim N) k A) :
    PC003084.IsKLocal (d := qubitDim N) k (z • A) := by
  obtain ⟨a, ha⟩ := hA
  refine ⟨fun s ↦ z • a s, ?_⟩
  simp only [official_embed_smul, ← Finset.smul_sum, ← ha]

theorem isKLocal_sum {κ : Type*} (s : Finset κ) {k : ℕ}
    (A : κ → Operator (Fin N))
    (hA : ∀ i ∈ s, PC003084.IsKLocal (d := qubitDim N) k (A i)) :
    PC003084.IsKLocal (d := qubitDim N) k (∑ i ∈ s, A i) := by
  classical
  induction s using Finset.induction_on with
  | empty => simpa using isKLocal_zero (N := N) k
  | @insert i s hi ih =>
    rw [Finset.sum_insert hi]
    apply isKLocal_add (hA i (Finset.mem_insert_self _ _))
    apply ih
    intro j hj
    exact hA j (Finset.mem_insert_of_mem hj)

theorem isKLocal_embed {k : ℕ} (s : Finset (Fin N)) (hs : s.card ≤ k)
    (A : Matrix (PC003084.LocalConfiguration (qubitDim N) s)
      (PC003084.LocalConfiguration (qubitDim N) s) ℂ) :
    PC003084.IsKLocal (d := qubitDim N) k (PC003084.embed s A) := by
  classical
  refine ⟨fun t ↦ if ht : t = s then ht.symm ▸ A else 0, ?_⟩
  symm
  rw [Finset.sum_eq_single s]
  · simp
  · intro t ht hts
    simp [hts, official_embed_zero]
  · intro hnot
    exact False.elim (hnot (Finset.mem_filter.mpr ⟨Finset.mem_powerset.mpr s.subset_univ, hs⟩))

/-- A product of two single-site qubit operators is 2-local in the actual
registered embedding definition. The sites need not be distinct. -/
theorem onSite_mul_isTwoLocal (i j : Fin N) (A B : Local) :
    PC003084.IsKLocal (d := qubitDim N) 2 (onSite i A * onSite j B) := by
  let f : Fin N → Local := fun l ↦
    Function.update (fun _ ↦ (1 : Local)) i A l *
      Function.update (fun _ ↦ (1 : Local)) j B l
  have hf : ∀ l, l ∉ ({i, j} : Finset (Fin N)) → f l = 1 := by
    intro l hl
    have hparts : l ≠ i ∧ l ≠ j := by simpa using hl
    have hi := hparts.1
    have hj := hparts.2
    simp [f, Function.update_of_ne hi, Function.update_of_ne hj]
  have he := official_embed_tensor {i, j} f hf
  rw [QubitTensor.onSite, QubitTensor.onSite, tensor_mul, ← he]
  exact isKLocal_embed _ Finset.card_le_two _

theorem xxEdge_isTwoLocal (i j : Fin N) (w : ℝ) :
    PC003084.IsKLocal (d := qubitDim N) 2 (xxEdge i j w) := by
  unfold xxEdge
  apply isKLocal_smul
  exact isKLocal_add (onSite_mul_isTwoLocal i j X X) (onSite_mul_isTwoLocal i j Y Y)

/-- Every concrete weighted nearest-neighbor qubit XX chain satisfies the exact
registered 2-locality predicate, including zero-weight spectator edges. -/
theorem chainHamiltonian_isTwoLocal (w : Fin N → ℝ) :
    PC003084.IsKLocal (d := qubitDim (N + 1)) 2 (chainHamiltonian w) := by
  unfold chainHamiltonian
  apply isKLocal_sum Finset.univ
  intro i hi
  exact xxEdge_isTwoLocal _ _ _

end
end PC3084.OfficialLocality

#print axioms PC3084.OfficialLocality.official_onSite_eq
#print axioms PC3084.OfficialLocality.official_embed_tensor
#print axioms PC3084.OfficialLocality.chainHamiltonian_isTwoLocal
