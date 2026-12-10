import OfficialAssemblyBridge
import SpinNorms

/-! Private bridge to the registered definition of finite-support locality.
The official task definitions are imported, not reproduced here. -/

open scoped BigOperators

namespace PC3084.OfficialLocality
noncomputable section
attribute [local instance] Classical.propDecidable
open PC003084 PC3084.SpinTransfer PC3084.QubitConfiguration
open PC3084.OfficialAssemblyBridge

variable {N : ℕ} {d : Fin N → ℕ}

@[simp] theorem embed_zero (s : Finset (Fin N)) :
    PC003084.embed (d := d) s 0 = 0 := by
  classical
  ext x y
  simp [PC003084.embed]

theorem embed_add (s : Finset (Fin N))
    (A B : Matrix (LocalConfiguration d s) (LocalConfiguration d s) ℂ) :
    PC003084.embed s (A + B) = PC003084.embed s A + PC003084.embed s B := by
  classical
  ext x y
  simp only [PC003084.embed, Matrix.add_apply]
  split <;> simp

theorem embed_smul (s : Finset (Fin N)) (z : ℂ)
    (A : Matrix (LocalConfiguration d s) (LocalConfiguration d s) ℂ) :
    PC003084.embed s (z • A) = z • PC003084.embed s A := by
  classical
  ext x y
  simp only [PC003084.embed, Matrix.smul_apply, smul_eq_mul]
  split <;> simp

theorem isKLocal_zero (k : ℕ) : IsKLocal (d := d) k 0 := by
  classical
  refine ⟨fun _ ↦ 0, ?_⟩
  simp

theorem isKLocal_add {k : ℕ} {A B : Operator d}
    (hA : IsKLocal k A) (hB : IsKLocal k B) : IsKLocal k (A + B) := by
  classical
  rcases hA with ⟨a, rfl⟩
  rcases hB with ⟨b, rfl⟩
  refine ⟨fun s ↦ a s + b s, ?_⟩
  simp only [embed_add, Finset.sum_add_distrib]

theorem isKLocal_smul {k : ℕ} {A : Operator d}
    (hA : IsKLocal k A) (z : ℂ) : IsKLocal k (z • A) := by
  classical
  rcases hA with ⟨a, rfl⟩
  refine ⟨fun s ↦ z • a s, ?_⟩
  simp only [embed_smul, Finset.smul_sum]

theorem isKLocal_neg {k : ℕ} {A : Operator d}
    (hA : IsKLocal k A) : IsKLocal k (-A) := by
  simpa using isKLocal_smul hA (-1 : ℂ)

theorem isKLocal_sum {ι : Type*} (s : Finset ι) {k : ℕ}
    (A : ι → Operator d) (hA : ∀ i ∈ s, IsKLocal k (A i)) :
    IsKLocal k (∑ i ∈ s, A i) := by
  classical
  induction s using Finset.induction_on with
  | empty => simpa using isKLocal_zero (d := d) k
  | @insert a s ha ih =>
      rw [Finset.sum_insert ha]
      exact isKLocal_add (hA a (Finset.mem_insert_self _ _))
        (ih (fun i hi ↦ hA i (Finset.mem_insert_of_mem hi)))

theorem isKLocal_embed {k : ℕ} (s : Finset (Fin N)) (hs : s.card ≤ k)
    (A : Matrix (LocalConfiguration d s) (LocalConfiguration d s) ℂ) :
    IsKLocal k (PC003084.embed s A) := by
  classical
  let f : (t : Finset (Fin N)) →
      Matrix (LocalConfiguration d t) (LocalConfiguration d t) ℂ :=
    Function.update (fun _ ↦ 0) s A
  refine ⟨f, ?_⟩
  symm
  trans PC003084.embed s (f s)
  · apply Finset.sum_eq_single s
    · intro t _ hts
      simp [f, Function.update_of_ne hts]
    · intro hs'
      exact (hs' (by simp [hs])).elim
  · simp [f]

theorem official_onSite_apply (i : Fin N) (A : OneQubit)
    (x y : Fin N → Fin 2) :
    PC003084.onSite (d := fun _ : Fin N ↦ 2) i A x y =
      if offEqual i x y then A (x i) (y i) else 0 := by
  classical
  rw [official_onSite_matches]
  rfl

/-- A concrete operator on the selected pair, with the original site labels. -/
def twoSiteTensor (i j : Fin N) (A B : OneQubit) :
    Matrix (LocalConfiguration (fun _ : Fin N ↦ 2) {i, j})
      (LocalConfiguration (fun _ : Fin N ↦ 2) {i, j}) ℂ :=
  fun x y ↦
    A (x ⟨i, by simp⟩) (y ⟨i, by simp⟩) *
    B (x ⟨j, by simp⟩) (y ⟨j, by simp⟩)

/-- Distinct one-site operators multiply to the actual registered two-site embedding. -/
theorem official_onSite_mul (i j : Fin N) (hij : i ≠ j) (A B : OneQubit) :
    PC003084.onSite (d := fun _ : Fin N ↦ 2) i A * PC003084.onSite j B =
      PC003084.embed {i, j} (twoSiteTensor i j A B) := by
  classical
  ext x y
  let z₀ : Fin N → Fin 2 := Function.update x i (y i)
  have hxz : offEqual i x z₀ := by
    intro k hk
    simp [z₀, Function.update_of_ne hk]
  have hzj : z₀ j = x j := by simp [z₀, Function.update_of_ne hij.symm]
  have hzi : z₀ i = y i := by simp [z₀]
  have hiff : offEqual j z₀ y ↔ ∀ k, k ∉ ({i, j} : Finset (Fin N)) → x k = y k := by
    constructor
    · intro h k hk
      have hki : k ≠ i := fun hki ↦ hk (by simp [hki])
      have hkj : k ≠ j := fun hkj ↦ hk (by simp [hkj])
      simpa [z₀, Function.update_of_ne hki] using h k hkj
    · intro h k hkj
      by_cases hki : k = i
      · subst k
        exact hzi
      · simpa [z₀, Function.update_of_ne hki] using h k (by simp [hki, hkj])
  have hsum :
      (∑ z, PC003084.onSite (d := fun _ : Fin N ↦ 2) i A x z *
        PC003084.onSite j B z y) =
      PC003084.onSite i A x z₀ * PC003084.onSite j B z₀ y := by
    apply Finset.sum_eq_single z₀
    · intro z _ hzz
      by_cases hxi : offEqual i x z
      · by_cases hzjy : offEqual j z y
        · exfalso
          apply hzz
          funext k
          by_cases hki : k = i
          · subst k
            exact (hzjy i hij).trans hzi.symm
          · exact (hxi k hki).symm.trans (by simp [z₀, Function.update_of_ne hki])
        · simp [official_onSite_apply, hzjy]
      · simp [official_onSite_apply, hxi]
    · simp
  rw [Matrix.mul_apply, hsum, official_onSite_apply, official_onSite_apply]
  simp only [hxz, ite_true, hzi, hzj, hiff, PC003084.embed, twoSiteTensor]
  split <;> simp

theorem official_onSite_product_isKLocal (i j : Fin N) (hij : i ≠ j)
    (A B : OneQubit) :
    IsKLocal 2 (PC003084.onSite (d := fun _ : Fin N ↦ 2) i A *
      PC003084.onSite j B) := by
  rw [official_onSite_mul i j hij A B]
  apply isKLocal_embed
  simp [Finset.card_pair hij]

/-- Every real-weighted nearest-neighbor Jordan-Wigner chain satisfies the
registered two-site locality definition in product coordinates. -/
theorem chainHamiltonian_isKLocal (n : ℕ) (w : Fin n → ℝ) :
    PC003084.IsKLocal 2 (configOperator (n + 1) (chainHamiltonian n w)) := by
  classical
  let e := Matrix.reindexAlgEquiv ℂ ℂ (configEquiv (n + 1))
  have hon (i : Fin (n + 1)) (A : OneQubit) :
      e (PC3084.SpinTransfer.onSite (n + 1) i A) = PC003084.onSite i A :=
    recursive_onSite_matches_official (n + 1) i A
  change IsKLocal 2 (e (chainHamiltonian n w))
  rw [chainHamiltonian, map_sum]
  apply isKLocal_sum
  intro i _
  rw [map_smul]
  apply isKLocal_smul
  rw [nearest_hopping_is_two_site, map_neg, map_add, map_mul, map_mul, hon, hon, hon, hon]
  apply isKLocal_neg
  apply isKLocal_add
  · apply official_onSite_product_isKLocal
    exact Fin.ne_of_val_ne (by simp)
  · apply official_onSite_product_isKLocal
    exact Fin.ne_of_val_ne (by simp)

#print axioms embed_zero
#print axioms embed_add
#print axioms embed_smul
#print axioms isKLocal_zero
#print axioms isKLocal_add
#print axioms isKLocal_smul
#print axioms isKLocal_neg
#print axioms isKLocal_sum
#print axioms isKLocal_embed
#print axioms official_onSite_apply
#print axioms official_onSite_mul
#print axioms official_onSite_product_isKLocal
#print axioms chainHamiltonian_isKLocal

end
end PC3084.OfficialLocality
